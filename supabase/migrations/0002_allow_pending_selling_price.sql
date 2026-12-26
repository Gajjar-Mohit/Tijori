-- Allow new stock items to be saved before a selling price is decided.
-- `selling_price_paise = 0` means "price pending"; bill_items still strictly
-- requires `unit_price_paise_snapshot > 0` so a bill can never save at ₹0.

alter table public.products
  drop constraint if exists products_selling_price_paise_check;

alter table public.products
  add constraint products_selling_price_paise_check
  check (selling_price_paise >= 0);
