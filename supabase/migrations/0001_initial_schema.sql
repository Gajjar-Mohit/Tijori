-- Tijori Part 2A — Initial Multi-Store Offline-First Schema
-- Target: Postgres 17 (Supabase)
-- Rules:
--   - UUID PKs, snake_case, bigint paise, integer base units (g / mL / pc)
--   - Composite FKs (store_id, id) prevent cross-store references
--   - RLS enabled on every table (to authenticated, zero anon access)
--   - Append-only ledgers (bills, bill_items, stock_entries, stock_entry_items,
--     stock_movements, khata_entries) are SELECT-only via Data API; writes go
--     strictly through validated, idempotent, owner-checked atomic RPCs.

-- 1. Helper trigger for server-managed UTC updated_at
create or replace function public.set_updated_at()
returns trigger
language plpgsql
set search_path = ''
as $$
begin
  new.updated_at := timezone('utc', now());
  return new;
end;
$$;

revoke execute on function public.set_updated_at() from public, anon, authenticated;

-- 2. Stores (ownership root)
create table public.stores (
  id uuid primary key default gen_random_uuid(),
  owner_id uuid not null default auth.uid() references auth.users (id) on delete cascade,
  idempotency_key text not null,
  name text not null check (char_length(trim(name)) between 1 and 120),
  category text not null default 'kirana'
    check (category in ('kirana', 'stationery', 'general', 'medical')),
  area text check (area is null or char_length(area) <= 120),
  is_demo boolean not null default false,
  created_at timestamptz not null default timezone('utc', now()),
  updated_at timestamptz not null default timezone('utc', now()),
  deleted_at timestamptz,
  unique (owner_id, idempotency_key)
);

create index stores_owner_id_idx on public.stores (owner_id);
create index stores_sync_idx on public.stores (owner_id, updated_at, id);

create trigger stores_set_updated_at
  before update on public.stores
  for each row execute function public.set_updated_at();

-- 3. Products
create table public.products (
  id uuid primary key default gen_random_uuid(),
  store_id uuid not null references public.stores (id) on delete cascade,
  idempotency_key text not null,
  name text not null check (char_length(trim(name)) between 1 and 120),
  aliases text not null default '',
  unit_key text not null check (unit_key in ('weight', 'volume', 'count')),
  selling_price_paise bigint not null check (selling_price_paise > 0),
  cost_price_paise bigint check (cost_price_paise is null or cost_price_paise >= 0),
  low_stock_threshold_base_qty integer not null default 5000 check (low_stock_threshold_base_qty >= 0),
  is_demo boolean not null default false,
  created_at timestamptz not null default timezone('utc', now()),
  updated_at timestamptz not null default timezone('utc', now()),
  deleted_at timestamptz,
  unique (store_id, id),
  unique (store_id, idempotency_key)
);

create index products_store_sync_idx on public.products (store_id, updated_at, id);
create unique index products_store_active_name_idx
  on public.products (store_id, lower(name))
  where deleted_at is null;

create trigger products_set_updated_at
  before update on public.products
  for each row execute function public.set_updated_at();

-- 4. Customers
create table public.customers (
  id uuid primary key default gen_random_uuid(),
  store_id uuid not null references public.stores (id) on delete cascade,
  idempotency_key text not null,
  name text not null check (char_length(trim(name)) between 1 and 120),
  phone text check (phone is null or char_length(phone) <= 24),
  is_demo boolean not null default false,
  created_at timestamptz not null default timezone('utc', now()),
  updated_at timestamptz not null default timezone('utc', now()),
  deleted_at timestamptz,
  unique (store_id, id),
  unique (store_id, idempotency_key)
);

create index customers_store_sync_idx on public.customers (store_id, updated_at, id);
create unique index customers_store_active_name_idx
  on public.customers (store_id, lower(name))
  where deleted_at is null;

create trigger customers_set_updated_at
  before update on public.customers
  for each row execute function public.set_updated_at();

-- 5. Bills (append-only; corrections are reversals)
create table public.bills (
  id uuid primary key default gen_random_uuid(),
  store_id uuid not null references public.stores (id) on delete cascade,
  idempotency_key text not null,
  bill_number text not null check (char_length(trim(bill_number)) between 1 and 40),
  status text not null default 'completed' check (status in ('completed', 'reversal')),
  reverses_bill_id uuid,
  payment_mode text not null check (payment_mode in ('cash', 'upi', 'udhaar')),
  customer_id uuid,
  total_paise bigint not null,
  cash_received_paise bigint not null default 0,
  change_paise bigint not null default 0,
  notes text check (notes is null or char_length(notes) <= 500),
  is_demo boolean not null default false,
  created_at timestamptz not null default timezone('utc', now()),
  updated_at timestamptz not null default timezone('utc', now()),
  deleted_at timestamptz,
  unique (store_id, id),
  unique (store_id, idempotency_key),
  check (
    (status = 'completed' and total_paise > 0 and cash_received_paise >= 0 and change_paise >= 0)
    or (status = 'reversal' and total_paise < 0 and reverses_bill_id is not null)
  ),
  foreign key (store_id, customer_id) references public.customers (store_id, id) on delete restrict,
  foreign key (store_id, reverses_bill_id) references public.bills (store_id, id) on delete restrict
);

create index bills_store_sync_idx on public.bills (store_id, updated_at, id);
create index bills_customer_fk_idx on public.bills (store_id, customer_id) where customer_id is not null;
create unique index bills_unique_reversal_idx
  on public.bills (store_id, reverses_bill_id)
  where reverses_bill_id is not null;

create trigger bills_set_updated_at
  before update on public.bills
  for each row execute function public.set_updated_at();

-- 6. Bill Items (price & cost snapshots at time of sale)
create table public.bill_items (
  id uuid primary key default gen_random_uuid(),
  store_id uuid not null references public.stores (id) on delete cascade,
  bill_id uuid not null,
  product_id uuid,
  product_name_snapshot text not null check (char_length(trim(product_name_snapshot)) between 1 and 120),
  unit_key text not null check (unit_key in ('weight', 'volume', 'count')),
  base_quantity integer not null check (base_quantity <> 0),
  unit_price_paise_snapshot bigint not null check (unit_price_paise_snapshot > 0),
  cost_price_paise_snapshot bigint check (cost_price_paise_snapshot is null or cost_price_paise_snapshot >= 0),
  line_total_paise bigint not null check (line_total_paise <> 0),
  created_at timestamptz not null default timezone('utc', now()),
  updated_at timestamptz not null default timezone('utc', now()),
  deleted_at timestamptz,
  foreign key (store_id, bill_id) references public.bills (store_id, id) on delete cascade,
  foreign key (store_id, product_id) references public.products (store_id, id) on delete restrict
);

create index bill_items_bill_idx on public.bill_items (store_id, bill_id);
create index bill_items_product_idx on public.bill_items (store_id, product_id) where product_id is not null;
create index bill_items_sync_idx on public.bill_items (store_id, updated_at, id);

create trigger bill_items_set_updated_at
  before update on public.bill_items
  for each row execute function public.set_updated_at();

-- 7. Stock Entries (supplier bills)
create table public.stock_entries (
  id uuid primary key default gen_random_uuid(),
  store_id uuid not null references public.stores (id) on delete cascade,
  idempotency_key text not null,
  supplier_name text not null check (char_length(trim(supplier_name)) between 1 and 120),
  bill_ref text check (bill_ref is null or char_length(bill_ref) <= 80),
  total_cost_paise bigint not null check (total_cost_paise > 0),
  is_demo boolean not null default false,
  created_at timestamptz not null default timezone('utc', now()),
  updated_at timestamptz not null default timezone('utc', now()),
  deleted_at timestamptz,
  unique (store_id, id),
  unique (store_id, idempotency_key)
);

create index stock_entries_store_sync_idx on public.stock_entries (store_id, updated_at, id);

create trigger stock_entries_set_updated_at
  before update on public.stock_entries
  for each row execute function public.set_updated_at();

create table public.stock_entry_items (
  id uuid primary key default gen_random_uuid(),
  store_id uuid not null references public.stores (id) on delete cascade,
  stock_entry_id uuid not null,
  product_id uuid not null,
  product_name_snapshot text not null check (char_length(trim(product_name_snapshot)) between 1 and 120),
  unit_key text not null check (unit_key in ('weight', 'volume', 'count')),
  base_quantity integer not null check (base_quantity > 0),
  unit_cost_paise bigint not null check (unit_cost_paise > 0),
  line_total_paise bigint not null check (line_total_paise > 0),
  created_at timestamptz not null default timezone('utc', now()),
  updated_at timestamptz not null default timezone('utc', now()),
  deleted_at timestamptz,
  foreign key (store_id, stock_entry_id) references public.stock_entries (store_id, id) on delete cascade,
  foreign key (store_id, product_id) references public.products (store_id, id) on delete restrict
);

create index stock_entry_items_entry_idx on public.stock_entry_items (store_id, stock_entry_id);
create index stock_entry_items_product_idx on public.stock_entry_items (store_id, product_id);
create index stock_entry_items_sync_idx on public.stock_entry_items (store_id, updated_at, id);

create trigger stock_entry_items_set_updated_at
  before update on public.stock_entry_items
  for each row execute function public.set_updated_at();

-- 8. Stock Movements (append-only delta ledger; stock = SUM(delta_base_qty))
create table public.stock_movements (
  id uuid primary key default gen_random_uuid(),
  store_id uuid not null references public.stores (id) on delete cascade,
  product_id uuid not null,
  idempotency_key text not null,
  reason text not null check (reason in ('opening', 'sale', 'reversal', 'restock', 'adjustment')),
  delta_base_qty integer not null check (delta_base_qty <> 0),
  ref_bill_id uuid,
  ref_stock_entry_id uuid,
  created_at timestamptz not null default timezone('utc', now()),
  updated_at timestamptz not null default timezone('utc', now()),
  deleted_at timestamptz,
  unique (store_id, idempotency_key),
  foreign key (store_id, product_id) references public.products (store_id, id) on delete restrict,
  foreign key (store_id, ref_bill_id) references public.bills (store_id, id) on delete restrict,
  foreign key (store_id, ref_stock_entry_id) references public.stock_entries (store_id, id) on delete restrict
);

create index stock_movements_product_idx on public.stock_movements (store_id, product_id);
create index stock_movements_bill_fk_idx on public.stock_movements (store_id, ref_bill_id) where ref_bill_id is not null;
create index stock_movements_entry_fk_idx on public.stock_movements (store_id, ref_stock_entry_id) where ref_stock_entry_id is not null;
create index stock_movements_sync_idx on public.stock_movements (store_id, updated_at, id);

create trigger stock_movements_set_updated_at
  before update on public.stock_movements
  for each row execute function public.set_updated_at();

-- 9. Expenses
create table public.expenses (
  id uuid primary key default gen_random_uuid(),
  store_id uuid not null references public.stores (id) on delete cascade,
  idempotency_key text not null,
  title text not null check (char_length(trim(title)) between 1 and 120),
  category text not null default 'Shop' check (char_length(trim(category)) between 1 and 60),
  amount_paise bigint not null check (amount_paise > 0),
  is_demo boolean not null default false,
  created_at timestamptz not null default timezone('utc', now()),
  updated_at timestamptz not null default timezone('utc', now()),
  deleted_at timestamptz,
  unique (store_id, idempotency_key)
);

create index expenses_store_sync_idx on public.expenses (store_id, updated_at, id);

create trigger expenses_set_updated_at
  before update on public.expenses
  for each row execute function public.set_updated_at();

-- 10. Khata Entries (append-only credit/payment ledger)
create table public.khata_entries (
  id uuid primary key default gen_random_uuid(),
  store_id uuid not null references public.stores (id) on delete cascade,
  idempotency_key text not null,
  customer_id uuid not null,
  bill_id uuid,
  entry_type text not null check (entry_type in ('udhaar', 'payment', 'reversal')),
  amount_delta_paise bigint not null check (amount_delta_paise <> 0),
  note text check (note is null or char_length(note) <= 240),
  is_demo boolean not null default false,
  created_at timestamptz not null default timezone('utc', now()),
  updated_at timestamptz not null default timezone('utc', now()),
  deleted_at timestamptz,
  unique (store_id, idempotency_key),
  foreign key (store_id, customer_id) references public.customers (store_id, id) on delete restrict,
  foreign key (store_id, bill_id) references public.bills (store_id, id) on delete restrict
);

create index khata_entries_customer_idx on public.khata_entries (store_id, customer_id);
create index khata_entries_bill_fk_idx on public.khata_entries (store_id, bill_id) where bill_id is not null;
create index khata_entries_sync_idx on public.khata_entries (store_id, updated_at, id);

create trigger khata_entries_set_updated_at
  before update on public.khata_entries
  for each row execute function public.set_updated_at();

-- 11. Derived views (security_invoker = true so RLS always applies)
create view public.product_stock_balances
with (security_invoker = true) as
select
  p.store_id,
  p.id as product_id,
  coalesce(sum(m.delta_base_qty), 0)::integer as stock_base_qty
from public.products p
left join public.stock_movements m
  on m.store_id = p.store_id
 and m.product_id = p.id
 and m.deleted_at is null
where p.deleted_at is null
group by p.store_id, p.id;

create view public.customer_balances
with (security_invoker = true) as
select
  c.store_id,
  c.id as customer_id,
  coalesce(sum(k.amount_delta_paise), 0)::bigint as balance_due_paise
from public.customers c
left join public.khata_entries k
  on k.store_id = c.store_id
 and k.customer_id = c.id
 and k.deleted_at is null
where c.deleted_at is null
group by c.store_id, c.id;

-- 12. RLS policies (zero anon access; strict ownership by auth.uid())
alter table public.stores enable row level security;
alter table public.products enable row level security;
alter table public.customers enable row level security;
alter table public.bills enable row level security;
alter table public.bill_items enable row level security;
alter table public.stock_entries enable row level security;
alter table public.stock_entry_items enable row level security;
alter table public.stock_movements enable row level security;
alter table public.expenses enable row level security;
alter table public.khata_entries enable row level security;

create policy stores_select_own on public.stores
  for select to authenticated
  using (owner_id = (select auth.uid()));
create policy stores_insert_own on public.stores
  for insert to authenticated
  with check (owner_id = (select auth.uid()));
create policy stores_update_own on public.stores
  for update to authenticated
  using (owner_id = (select auth.uid()))
  with check (owner_id = (select auth.uid()));

-- Direct read/write master tables (products, customers, expenses)
do $$
declare
  tbl text;
begin
  foreach tbl in array array['products', 'customers', 'expenses'] loop
    execute format(
      'create policy %I on public.%I for select to authenticated '
      'using (exists (select 1 from public.stores s where s.id = %I.store_id and s.owner_id = (select auth.uid())))',
      tbl || '_select_own', tbl, tbl
    );
    execute format(
      'create policy %I on public.%I for insert to authenticated '
      'with check (exists (select 1 from public.stores s where s.id = %I.store_id and s.owner_id = (select auth.uid())))',
      tbl || '_insert_own', tbl, tbl
    );
    execute format(
      'create policy %I on public.%I for update to authenticated '
      'using (exists (select 1 from public.stores s where s.id = %I.store_id and s.owner_id = (select auth.uid()))) '
      'with check (exists (select 1 from public.stores s where s.id = %I.store_id and s.owner_id = (select auth.uid())))',
      tbl || '_update_own', tbl, tbl, tbl
    );
  end loop;
end $$;

-- Append-only ledger tables: SELECT only via Data API (writes via atomic RPCs)
do $$
declare
  tbl text;
begin
  foreach tbl in array array[
    'bills', 'bill_items', 'stock_entries', 'stock_entry_items',
    'stock_movements', 'khata_entries'
  ] loop
    execute format(
      'create policy %I on public.%I for select to authenticated '
      'using (exists (select 1 from public.stores s where s.id = %I.store_id and s.owner_id = (select auth.uid())))',
      tbl || '_select_own', tbl, tbl
    );
  end loop;
end $$;

-- Explicit grants: zero anon access; direct writes revoked on all ledger tables
revoke all on all tables in schema public from anon;
revoke all on all functions in schema public from anon;
revoke all on all sequences in schema public from anon;
revoke insert, update, delete on public.bills, public.bill_items,
  public.stock_entries, public.stock_entry_items,
  public.stock_movements, public.khata_entries from authenticated;
revoke delete on public.stores, public.products, public.customers, public.expenses from authenticated;

grant select, insert, update on public.stores, public.products, public.customers, public.expenses to authenticated;
grant select on public.bills, public.bill_items, public.stock_entries, public.stock_entry_items, public.stock_movements, public.khata_entries to authenticated;
grant select on public.product_stock_balances, public.customer_balances to authenticated;

-- 13. Transactional, idempotent RPCs
-- Uses SECURITY DEFINER strictly so direct table INSERT/UPDATE stay revoked on
-- ledger tables. Every function uses empty search_path, verifies auth.uid(),
-- verifies store ownership, and revokes EXECUTE from public & anon.

create or replace function public.upsert_bill_atomic(
  p_bill_id uuid,
  p_store_id uuid,
  p_idempotency_key text,
  p_bill_number text,
  p_payment_mode text,
  p_customer_id uuid,
  p_total_paise bigint,
  p_cash_received_paise bigint,
  p_change_paise bigint,
  p_notes text,
  p_is_demo boolean,
  p_created_at timestamptz,
  p_items jsonb
)
returns uuid
language plpgsql
security definer
set search_path = ''
as $$
declare
  v_uid uuid := auth.uid();
  v_existing_id uuid;
  v_item jsonb;
  v_sum bigint := 0;
  v_qty integer;
  v_rate bigint;
  v_line_total bigint;
  v_expected_line bigint;
  v_unit text;
  v_product_id uuid;
  v_idx integer := 0;
begin
  if v_uid is null then
    raise exception 'Authentication required';
  end if;

  if not exists (
    select 1 from public.stores s
    where s.id = p_store_id and s.owner_id = v_uid
  ) then
    raise exception 'Forbidden: store does not belong to user';
  end if;

  if p_idempotency_key is null or char_length(trim(p_idempotency_key)) = 0 then
    raise exception 'idempotency_key is required';
  end if;

  select id into v_existing_id
  from public.bills
  where store_id = p_store_id and idempotency_key = p_idempotency_key;
  if v_existing_id is not null then
    return v_existing_id;
  end if;

  if p_items is null or jsonb_typeof(p_items) <> 'array' or jsonb_array_length(p_items) = 0 then
    raise exception 'Bill must include at least one item';
  end if;
  if p_payment_mode not in ('cash', 'upi', 'udhaar') then
    raise exception 'Invalid payment mode: %', p_payment_mode;
  end if;
  if p_payment_mode = 'udhaar' and p_customer_id is null then
    raise exception 'Customer is required for udhaar bills';
  end if;
  if p_payment_mode = 'cash' and coalesce(p_cash_received_paise, 0) > 0 and p_cash_received_paise < p_total_paise then
    raise exception 'Cash received is less than bill total';
  end if;

  for v_item in select * from jsonb_array_elements(p_items) loop
    v_qty := (v_item->>'base_quantity')::integer;
    v_rate := (v_item->>'unit_price_paise_snapshot')::bigint;
    v_unit := v_item->>'unit_key';
    v_line_total := (v_item->>'line_total_paise')::bigint;
    if v_qty <= 0 or v_rate <= 0 then
      raise exception 'Item quantity and rate must be positive';
    end if;
    if v_unit not in ('weight', 'volume', 'count') then
      raise exception 'Invalid unit_key: %', v_unit;
    end if;
    if v_unit = 'count' then
      v_expected_line := v_qty * v_rate;
    else
      v_expected_line := ((v_qty * v_rate) + 500) / 1000;
    end if;
    if v_line_total <> v_expected_line then
      raise exception 'Line total mismatch: expected %, got %', v_expected_line, v_line_total;
    end if;
    v_sum := v_sum + v_line_total;
  end loop;

  if v_sum <> p_total_paise then
    raise exception 'Bill total mismatch: expected %, got %', v_sum, p_total_paise;
  end if;

  insert into public.bills (
    id, store_id, idempotency_key, bill_number, status, payment_mode,
    customer_id, total_paise, cash_received_paise, change_paise,
    notes, is_demo, created_at
  ) values (
    p_bill_id, p_store_id, p_idempotency_key, trim(p_bill_number), 'completed', p_payment_mode,
    p_customer_id, p_total_paise, coalesce(p_cash_received_paise, 0), coalesce(p_change_paise, 0),
    p_notes, coalesce(p_is_demo, false), coalesce(p_created_at, timezone('utc', now()))
  );

  for v_item in select * from jsonb_array_elements(p_items) loop
    v_idx := v_idx + 1;
    v_product_id := nullif(v_item->>'product_id', '')::uuid;
    v_qty := (v_item->>'base_quantity')::integer;

    insert into public.bill_items (
      id, store_id, bill_id, product_id, product_name_snapshot, unit_key,
      base_quantity, unit_price_paise_snapshot, cost_price_paise_snapshot,
      line_total_paise, created_at
    ) values (
      coalesce(nullif(v_item->>'id', '')::uuid, gen_random_uuid()),
      p_store_id,
      p_bill_id,
      v_product_id,
      trim(v_item->>'product_name_snapshot'),
      v_item->>'unit_key',
      v_qty,
      (v_item->>'unit_price_paise_snapshot')::bigint,
      nullif(v_item->>'cost_price_paise_snapshot', '')::bigint,
      (v_item->>'line_total_paise')::bigint,
      coalesce(p_created_at, timezone('utc', now()))
    );

    if v_product_id is not null then
      insert into public.stock_movements (
        id, store_id, product_id, idempotency_key, reason, delta_base_qty,
        ref_bill_id, created_at
      ) values (
        coalesce(nullif(v_item->>'stock_movement_id', '')::uuid, gen_random_uuid()),
        p_store_id, v_product_id, p_idempotency_key || '-sm-' || v_idx,
        'sale', -v_qty, p_bill_id, coalesce(p_created_at, timezone('utc', now()))
      );
    end if;
  end loop;

  if p_payment_mode = 'udhaar' then
    insert into public.khata_entries (
      store_id, idempotency_key, customer_id, bill_id, entry_type,
      amount_delta_paise, note, is_demo, created_at
    ) values (
      p_store_id, 'bill-udhaar-' || p_idempotency_key, p_customer_id, p_bill_id,
      'udhaar', p_total_paise, 'Bill ' || trim(p_bill_number), coalesce(p_is_demo, false),
      coalesce(p_created_at, timezone('utc', now()))
    );
  end if;

  return p_bill_id;
end;
$$;

create or replace function public.reverse_bill_atomic(
  p_store_id uuid,
  p_original_bill_id uuid,
  p_reversal_id uuid,
  p_idempotency_key text,
  p_reason text default null,
  p_created_at timestamptz default null
)
returns uuid
language plpgsql
security definer
set search_path = ''
as $$
declare
  v_uid uuid := auth.uid();
  v_existing_id uuid;
  v_orig public.bills%rowtype;
  v_item public.bill_items%rowtype;
  v_idx integer := 0;
  v_ts timestamptz := coalesce(p_created_at, timezone('utc', now()));
begin
  if v_uid is null then
    raise exception 'Authentication required';
  end if;

  if not exists (
    select 1 from public.stores s
    where s.id = p_store_id and s.owner_id = v_uid
  ) then
    raise exception 'Forbidden: store does not belong to user';
  end if;

  select id into v_existing_id
  from public.bills
  where store_id = p_store_id and (idempotency_key = p_idempotency_key or reverses_bill_id = p_original_bill_id);
  if v_existing_id is not null then
    return v_existing_id;
  end if;

  select * into v_orig
  from public.bills
  where store_id = p_store_id and id = p_original_bill_id and status = 'completed';
  if not found then
    raise exception 'Original bill not found';
  end if;

  insert into public.bills (
    id, store_id, idempotency_key, bill_number, status, reverses_bill_id,
    payment_mode, customer_id, total_paise, cash_received_paise, change_paise,
    notes, is_demo, created_at
  ) values (
    p_reversal_id, p_store_id, p_idempotency_key, 'R-' || v_orig.bill_number,
    'reversal', v_orig.id, v_orig.payment_mode, v_orig.customer_id,
    -v_orig.total_paise, -v_orig.cash_received_paise, -v_orig.change_paise,
    coalesce(p_reason, 'Reversal of ' || v_orig.bill_number), v_orig.is_demo, v_ts
  );

  for v_item in
    select * from public.bill_items where store_id = p_store_id and bill_id = v_orig.id
  loop
    v_idx := v_idx + 1;
    insert into public.bill_items (
      store_id, bill_id, product_id, product_name_snapshot, unit_key,
      base_quantity, unit_price_paise_snapshot, cost_price_paise_snapshot,
      line_total_paise, created_at
    ) values (
      p_store_id, p_reversal_id, v_item.product_id, v_item.product_name_snapshot,
      v_item.unit_key, -v_item.base_quantity, v_item.unit_price_paise_snapshot,
      v_item.cost_price_paise_snapshot, -v_item.line_total_paise, v_ts
    );

    if v_item.product_id is not null then
      insert into public.stock_movements (
        store_id, product_id, idempotency_key, reason, delta_base_qty,
        ref_bill_id, created_at
      ) values (
        p_store_id, v_item.product_id, p_idempotency_key || '-rsm-' || v_idx,
        'reversal', v_item.base_quantity, p_reversal_id, v_ts
      );
    end if;
  end loop;

  if v_orig.payment_mode = 'udhaar' and v_orig.customer_id is not null then
    insert into public.khata_entries (
      store_id, idempotency_key, customer_id, bill_id, entry_type,
      amount_delta_paise, note, is_demo, created_at
    ) values (
      p_store_id, 'khata-' || p_idempotency_key, v_orig.customer_id, p_reversal_id,
      'reversal', -v_orig.total_paise, 'Reversal of ' || v_orig.bill_number,
      v_orig.is_demo, v_ts
    );
  end if;

  return p_reversal_id;
end;
$$;

create or replace function public.save_stock_entry_atomic(
  p_entry_id uuid,
  p_store_id uuid,
  p_idempotency_key text,
  p_supplier_name text,
  p_bill_ref text,
  p_total_cost_paise bigint,
  p_is_demo boolean,
  p_items jsonb,
  p_created_at timestamptz default null
)
returns uuid
language plpgsql
security definer
set search_path = ''
as $$
declare
  v_uid uuid := auth.uid();
  v_existing_id uuid;
  v_item jsonb;
  v_sum bigint := 0;
  v_qty integer;
  v_cost bigint;
  v_line bigint;
  v_expected_line bigint;
  v_unit text;
  v_prod uuid;
  v_idx integer := 0;
  v_ts timestamptz := coalesce(p_created_at, timezone('utc', now()));
begin
  if v_uid is null then
    raise exception 'Authentication required';
  end if;

  if not exists (
    select 1 from public.stores s
    where s.id = p_store_id and s.owner_id = v_uid
  ) then
    raise exception 'Forbidden: store does not belong to user';
  end if;

  select id into v_existing_id
  from public.stock_entries
  where store_id = p_store_id and idempotency_key = p_idempotency_key;
  if v_existing_id is not null then
    return v_existing_id;
  end if;

  if p_items is null or jsonb_typeof(p_items) <> 'array' or jsonb_array_length(p_items) = 0 then
    raise exception 'Stock entry must include at least one item';
  end if;

  for v_item in select * from jsonb_array_elements(p_items) loop
    v_qty := (v_item->>'base_quantity')::integer;
    v_cost := (v_item->>'unit_cost_paise')::bigint;
    v_line := (v_item->>'line_total_paise')::bigint;
    v_unit := v_item->>'unit_key';
    if v_qty <= 0 or v_cost <= 0 or v_line <= 0 then
      raise exception 'Stock quantity and cost must be positive';
    end if;
    if v_unit not in ('weight', 'volume', 'count') then
      raise exception 'Invalid unit_key: %', v_unit;
    end if;
    if v_unit = 'count' then
      v_expected_line := v_qty * v_cost;
    else
      v_expected_line := ((v_qty * v_cost) + 500) / 1000;
    end if;
    if v_line <> v_expected_line then
      raise exception 'Stock line total mismatch: expected %, got %', v_expected_line, v_line;
    end if;
    v_sum := v_sum + v_line;
  end loop;
  if v_sum <> p_total_cost_paise then
    raise exception 'Stock entry total mismatch: expected %, got %', v_sum, p_total_cost_paise;
  end if;

  insert into public.stock_entries (
    id, store_id, idempotency_key, supplier_name, bill_ref, total_cost_paise,
    is_demo, created_at
  ) values (
    p_entry_id, p_store_id, p_idempotency_key, trim(p_supplier_name), p_bill_ref,
    p_total_cost_paise, coalesce(p_is_demo, false), v_ts
  );

  for v_item in select * from jsonb_array_elements(p_items) loop
    v_idx := v_idx + 1;
    v_prod := (v_item->>'product_id')::uuid;
    v_qty := (v_item->>'base_quantity')::integer;
    v_cost := (v_item->>'unit_cost_paise')::bigint;

    insert into public.stock_entry_items (
      id, store_id, stock_entry_id, product_id, product_name_snapshot,
      unit_key, base_quantity, unit_cost_paise, line_total_paise, created_at
    ) values (
      coalesce(nullif(v_item->>'id', '')::uuid, gen_random_uuid()),
      p_store_id, p_entry_id, v_prod, trim(v_item->>'product_name_snapshot'),
      v_item->>'unit_key', v_qty, v_cost, (v_item->>'line_total_paise')::bigint, v_ts
    );

    insert into public.stock_movements (
      id, store_id, product_id, idempotency_key, reason, delta_base_qty,
      ref_stock_entry_id, created_at
    ) values (
      coalesce(nullif(v_item->>'stock_movement_id', '')::uuid, gen_random_uuid()),
      p_store_id, v_prod, p_idempotency_key || '-rsm-' || v_idx,
      'restock', v_qty, p_entry_id, v_ts
    );

    update public.products
    set cost_price_paise = v_cost
    where store_id = p_store_id and id = v_prod;
  end loop;

  return p_entry_id;
end;
$$;

create or replace function public.record_khata_entry_atomic(
  p_entry_id uuid,
  p_store_id uuid,
  p_idempotency_key text,
  p_customer_id uuid,
  p_entry_type text,
  p_amount_delta_paise bigint,
  p_note text default null,
  p_is_demo boolean default false,
  p_created_at timestamptz default null
)
returns uuid
language plpgsql
security definer
set search_path = ''
as $$
declare
  v_uid uuid := auth.uid();
  v_existing_id uuid;
begin
  if v_uid is null then
    raise exception 'Authentication required';
  end if;

  if not exists (
    select 1 from public.stores s
    where s.id = p_store_id and s.owner_id = v_uid
  ) then
    raise exception 'Forbidden: store does not belong to user';
  end if;

  select id into v_existing_id
  from public.khata_entries
  where store_id = p_store_id and idempotency_key = p_idempotency_key;
  if v_existing_id is not null then
    return v_existing_id;
  end if;

  if p_entry_type not in ('udhaar', 'payment', 'reversal') then
    raise exception 'Invalid khata entry type: %', p_entry_type;
  end if;
  if p_entry_type = 'payment' and p_amount_delta_paise >= 0 then
    raise exception 'Payment delta must be negative';
  end if;
  if p_entry_type = 'udhaar' and p_amount_delta_paise <= 0 then
    raise exception 'Udhaar delta must be positive';
  end if;

  insert into public.khata_entries (
    id, store_id, idempotency_key, customer_id, entry_type,
    amount_delta_paise, note, is_demo, created_at
  ) values (
    p_entry_id, p_store_id, p_idempotency_key, p_customer_id, p_entry_type,
    p_amount_delta_paise, p_note, coalesce(p_is_demo, false),
    coalesce(p_created_at, timezone('utc', now()))
  );

  return p_entry_id;
end;
$$;

create or replace function public.record_stock_movement_atomic(
  p_movement_id uuid,
  p_store_id uuid,
  p_product_id uuid,
  p_idempotency_key text,
  p_reason text,
  p_delta_base_qty integer,
  p_created_at timestamptz default null
)
returns uuid
language plpgsql
security definer
set search_path = ''
as $$
declare
  v_uid uuid := auth.uid();
  v_existing_id uuid;
begin
  if v_uid is null then
    raise exception 'Authentication required';
  end if;

  if not exists (
    select 1 from public.stores s
    where s.id = p_store_id and s.owner_id = v_uid
  ) then
    raise exception 'Forbidden: store does not belong to user';
  end if;

  select id into v_existing_id
  from public.stock_movements
  where store_id = p_store_id and idempotency_key = p_idempotency_key;
  if v_existing_id is not null then
    return v_existing_id;
  end if;

  if p_reason not in ('opening', 'adjustment') then
    raise exception 'Only opening or adjustment movements allowed here';
  end if;
  if p_delta_base_qty = 0 then
    raise exception 'Stock delta must be non-zero';
  end if;

  insert into public.stock_movements (
    id, store_id, product_id, idempotency_key, reason, delta_base_qty, created_at
  ) values (
    p_movement_id, p_store_id, p_product_id, p_idempotency_key, p_reason,
    p_delta_base_qty, coalesce(p_created_at, timezone('utc', now()))
  );

  return p_movement_id;
end;
$$;

revoke execute on function public.upsert_bill_atomic from public, anon;
revoke execute on function public.reverse_bill_atomic from public, anon;
revoke execute on function public.save_stock_entry_atomic from public, anon;
revoke execute on function public.record_khata_entry_atomic from public, anon;
revoke execute on function public.record_stock_movement_atomic from public, anon;

grant execute on function public.upsert_bill_atomic to authenticated;
grant execute on function public.reverse_bill_atomic to authenticated;
grant execute on function public.save_stock_entry_atomic to authenticated;
grant execute on function public.record_khata_entry_atomic to authenticated;
grant execute on function public.record_stock_movement_atomic to authenticated;
