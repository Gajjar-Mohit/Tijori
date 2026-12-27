/// The shop's single voice "brain": one request to Sarvam 105B turns any spoken
/// sentence into typed actions.
///
/// The model only says what was asked. It never does arithmetic, never reads the
/// database and never writes to it: the app validates every field, computes
/// every number and asks for a tap before money or stock changes.
library;

import 'dart:convert';

import '../hisaab/period_report.dart';
import '../units/units.dart';

/// One item as spoken. [baseQuantity] is grams, millilitres or pieces.
class SpokenItem {
  const SpokenItem({
    required this.name,
    this.baseQuantity,
    this.unit,
    this.pricePaise,
    this.totalPaise,
  });

  final String name;
  final int? baseQuantity;
  final MeasureUnit? unit;

  /// Price per kg, litre or piece.
  final int? pricePaise;

  /// Price of the whole quantity.
  final int? totalPaise;
}

sealed class AgentAction {
  const AgentAction();
}

final class AddBillItems extends AgentAction {
  const AddBillItems(this.items);
  final List<SpokenItem> items;
}

final class ChangeBillItem extends AgentAction {
  const ChangeBillItem(this.item, {this.remove = false});
  final SpokenItem item;
  final bool remove;
}

final class SetBillPayment extends AgentAction {
  const SetBillPayment({this.mode, this.customerName, this.cashReceivedPaise});
  final String? mode;
  final String? customerName;
  final int? cashReceivedPaise;
}

final class ReviewBill extends AgentAction {
  const ReviewBill();
}

final class ClearBill extends AgentAction {
  const ClearBill();
}

final class KhataChange extends AgentAction {
  const KhataChange({
    required this.customerName,
    required this.amountPaise,
    required this.isPayment,
  });
  final String customerName;
  final int amountPaise;
  final bool isPayment;
}

final class NewExpense extends AgentAction {
  const NewExpense({required this.title, required this.amountPaise});
  final String title;
  final int amountPaise;
}

final class StockIn extends AgentAction {
  const StockIn(this.items, {this.supplierName});
  final List<SpokenItem> items;
  final String? supplierName;
}

/// Empty [names] means "what is running low?".
final class AskStock extends AgentAction {
  const AskStock(this.names);
  final List<String> names;
}

/// Null [customerName] means "who owes the most?".
final class AskKhata extends AgentAction {
  const AskKhata(this.customerName);
  final String? customerName;
}

final class AskTodaySummary extends AgentAction {
  const AskTodaySummary();
}

final class AskReport extends AgentAction {
  const AskReport({
    this.metric = ReportMetric.overview,
    this.preset = ReportPreset.today,
    this.customStart,
    this.customEnd,
    this.allStores = false,
    this.sortByQuantity = false,
    this.limit = 5,
  });

  final ReportMetric metric;
  final ReportPreset preset;
  final DateTime? customStart;
  final DateTime? customEnd;
  final bool allStores;
  final bool sortByQuantity;
  final int limit;
}

final class MakeOrderList extends AgentAction {
  const MakeOrderList(this.items);
  final List<SpokenItem> items;
}

final class AskBack extends AgentAction {
  const AskBack(this.question);
  final String question;
}

final class CancelPending extends AgentAction {
  const CancelPending();
}

/// What the model may know about the shop when reading a sentence.
class AgentContext {
  const AgentContext({
    this.products = const [],
    this.customers = const [],
    this.billLines = const [],
    this.pending = const [],
    this.history = const [],
    this.stores = const [],
    this.todayIso = '',
  });

  final List<String> products;
  final List<String> customers;
  final List<String> billLines;
  final List<String> pending;
  final List<String> stores;
  final String todayIso;

  /// Earlier turns of this session, oldest first: ("said", "app did").
  final List<(String, String)> history;
}

const _system = '''
You are the experienced helper at an Indian kirana shop counter. The shopkeeper talks to you in any Indian language or a mix, often in Roman script. Work out what they want done and call the matching tool or tools. One sentence may need several.

Rules:
- Database data is ALWAYS stored in English. Whatever Indian language the shopkeeper speaks (Gujarati, Hindi, Marathi, Tamil, Telugu, Kannada, Malayalam, Bengali, Punjabi, Odia, Assamese, Urdu — Roman or native script), translate every spoken product name, new item name, and expense title into canonical English before calling any tool. Always pick the exact matching English name from the Products list whenever it means the same item (e.g. "marchu"/"mirchi"/"લાલ મરચું" -> chili powder, "chokha"/"chawal"/"ચોખા" -> rice, "khand"/"cheeni"/"ખાંડ" -> sugar, "mithu"/"namak"/"મીઠું" -> salt, "haldar"/"haldi" -> turmeric, "singtel" -> groundnut oil, "lot"/"aata" -> wheat flour, "tuver"/"tuvar" -> toor dal). Never return empty tool calls for a clear item + quantity request in any language.
- Use only quantities, prices and amounts that were actually said. Never guess, never calculate.
- A customer ordering goods ("2 kilo cheeni, 1 litre tel", "tran kilo marchu") is add_bill_items. Goods arriving from a supplier ("maal aaya", "stock me daalo") is stock_in.
- "udhaar", "khate mein likho" add to what a customer owes. "jama", "diye", "chukaya" from a customer is a payment.
- Shop spending (bijli, chai, kiraya, delivery) is add_expense.
- Use today_summary ONLY when they explicitly ask to hear today's overall sales summary/hisaab ("aaj ka hisaab sunao", "today's summary"). NEVER use today_summary for udhaar/credit/dues questions.
- Use khata_query for ANY udhaar/credit balance question: one customer's due, total pending udhaar ("kitne ka udhaar baaki hai", "udhaar kitna hai", "total udhaar", "ketlu udhar baki che"), or who owes the most ("sabse zyada udhaar kiska hai"). Omit customer when no specific person is named.
- Use report_query for any period or ranking question: yesterday, this week ("is hafte"), last week ("pichle hafte"), this month ("is mahine"), last month ("pichle mahine"), custom dates (YYYY-MM-DD using Today's date), best sellers ("sabse zyada kya bika"), top expenses, top udhaar across shops, trend comparisons, or combined all-shops reports ("sab dukaano ka hisaab", all_stores=true).
- Give a customer's name exactly as much as was said, in Roman script. Never add a surname or choose between similar customers; the app asks the shopkeeper.
- Use earlier turns and the current bill to understand "usko", "same", "woh wala", "ek aur".
- If a needed name or amount is missing or unclear, call ask_back with one short question in the shopkeeper's language, Roman script.
- Filler, greetings, random/incomplete fragments without an item (like "do cartoon"), or talk not meant for you: call nothing.''';

Map<String, Object?> _tool(
  String name,
  String description, [
  Map<String, Object?> properties = const {},
  List<String> required = const [],
]) => {
  'type': 'function',
  'function': {
    'name': name,
    'description': description,
    'parameters': {
      'type': 'object',
      'properties': properties,
      'required': required,
    },
  },
};

const _text = {'type': 'string'};
const _number = {'type': 'number'};
const _unit = {
  'type': 'string',
  'enum': ['kg', 'g', 'l', 'ml', 'pc'],
};
const _item = {
  'type': 'object',
  'properties': {
    'name': _text,
    'quantity': _number,
    'unit': _unit,
    'price_per_unit': {
      'type': 'number',
      'description': 'Rupees per kg, litre or piece, only if said',
    },
    'total_price': {
      'type': 'number',
      'description': 'Rupees for the whole quantity, only if said',
    },
  },
  'required': ['name'],
};
const _items = {'type': 'array', 'items': _item};

final List<Map<String, Object?>> _tools = [
  _tool(
    'add_bill_items',
    'Add goods a customer is buying to the bill.',
    {'items': _items},
    ['items'],
  ),
  _tool(
    'change_bill_item',
    'Change or remove an item already on the bill.',
    {
      'name': _text,
      'quantity': _number,
      'unit': _unit,
      'price_per_unit': _number,
      'remove': {'type': 'boolean'},
    },
    ['name'],
  ),
  _tool('set_bill_payment', 'How the current bill is paid, or for whom.', {
    'mode': {
      'type': 'string',
      'enum': ['cash', 'upi', 'udhaar'],
    },
    'customer': _text,
    'cash_received': _number,
  }),
  _tool('review_bill', 'The bill is complete; show it for saving.'),
  _tool('clear_bill', 'Throw away the whole current bill.'),
  _tool(
    'khata_entry',
    'Udhaar given to, or payment received from, a customer '
        'that is not part of the current bill.',
    {
      'customer': _text,
      'amount': _number,
      'kind': {
        'type': 'string',
        'enum': ['udhaar', 'payment'],
      },
    },
    ['customer', 'amount', 'kind'],
  ),
  _tool(
    'add_expense',
    'Money the shop spent.',
    {'title': _text, 'amount': _number},
    ['title', 'amount'],
  ),
  _tool(
    'stock_in',
    'Goods received into the shop.',
    {'items': _items, 'supplier': _text},
    ['items'],
  ),
  _tool('stock_query', 'How much stock is left. No names means low stock.', {
    'names': {'type': 'array', 'items': _text},
  }),
  _tool(
    'khata_query',
    'How much udhaar is owed: one customer balance, total pending udhaar '
        '("kitne ka udhaar baaki hai", "udhaar kitna hai", "total udhaar"), '
        'or who owes the most. Leave customer empty when none is named.',
    {'customer': _text},
  ),
  _tool(
    'today_summary',
    "Today's spoken overall sales and accounts summary (aaj ka hisaab). "
        'Do NOT use for udhaar balance questions (use khata_query).',
  ),
  _tool(
    'report_query',
    'Sales, profit, expense, best-seller, udhaar, trend, or all-store reports '
        'for any period. The app calculates every number.',
    {
      'metric': {
        'type': 'string',
        'enum': [
          'overview',
          'sales',
          'profit',
          'expenses',
          'top_items',
          'top_expenses',
          'top_udhaar',
          'store_breakdown',
          'compare_previous',
        ],
      },
      'preset': {
        'type': 'string',
        'enum': [
          'today',
          'yesterday',
          'this_week',
          'last_week',
          'this_month',
          'last_month',
          'last_7_days',
          'last_30_days',
          'custom',
        ],
      },
      'start_date': {
        'type': 'string',
        'description': 'YYYY-MM-DD when preset is custom',
      },
      'end_date': {
        'type': 'string',
        'description': 'YYYY-MM-DD inclusive when preset is custom',
      },
      'all_stores': {
        'type': 'boolean',
        'description': 'True for combined/all shops reports',
      },
      'sort_by_quantity': {
        'type': 'boolean',
        'description': 'True when asking which item sold the most units/kg',
      },
      'limit': {'type': 'number'},
    },
  ),
  _tool('order_list', 'List of goods to order from the supplier.', {
    'items': _items,
  }),
  _tool(
    'ask_back',
    'Ask the shopkeeper one short question.',
    {'question': _text},
    ['question'],
  ),
  _tool('cancel', 'Cancel the change waiting for confirmation.'),
];

Map<String, Object?> shopAgentRequest(String transcript, AgentContext context) {
  String list(List<String> values, int max) =>
      values.isEmpty ? '(none)' : values.take(max).join(', ');
  return {
    'model': 'sarvam-105b-conversations',
    'temperature': 0,
    'messages': [
      {
        'role': 'system',
        'content':
            '$_system\n\nToday: ${context.todayIso.isEmpty ? 'unknown' : context.todayIso}\n'
            'Stores: ${list(context.stores, 20)}\n'
            'Products: ${list(context.products, 250)}\n'
            'Customers: ${list(context.customers, 150)}\n'
            'Current bill: ${list(context.billLines, 60)}\n'
            'Waiting for a tap to confirm: ${list(context.pending, 10)}',
      },
      for (final (said, did) in context.history) ...[
        {'role': 'user', 'content': said},
        {'role': 'assistant', 'content': did},
      ],
      {'role': 'user', 'content': transcript},
    ],
    'tools': _tools,
  };
}

/// Returns the actions in a chat response. An empty list means "nothing to do";
/// null means the reply was unusable, so nothing may be applied.
List<AgentAction>? parseAgentResponse(String body) {
  try {
    final json = jsonDecode(body) as Map<String, dynamic>;
    final message = (json['choices'] as List).first['message'] as Map;
    final calls = message['tool_calls'] as List?;
    if (calls == null) return const [];
    return [
      for (final call in calls)
        _action(
          (call as Map)['function']['name'] as String,
          jsonDecode(call['function']['arguments'] as String? ?? '{}') as Map,
        ),
    ];
  } catch (_) {
    // One bad call rejects the whole reply, so an order is never half applied.
    return null;
  }
}

String? _string(Object? value) {
  final text = value is String ? value.trim() : '';
  return text.isEmpty ? null : text;
}

String _required(Object? value) =>
    _string(value) ?? (throw const FormatException('missing text'));

int? _paise(Object? value) {
  if (value == null) return null;
  final rupees = value is num ? value : num.parse(value.toString());
  if (rupees == 0) return null;
  if (rupees < 0 || rupees > 10000000) throw const FormatException('amount');
  return (rupees * 100).round();
}

SpokenItem _spoken(Map<dynamic, dynamic> raw) {
  final (unit, factor) = switch (raw['unit']) {
    'kg' => (MeasureUnit.weight, 1000),
    'g' => (MeasureUnit.weight, 1),
    'l' => (MeasureUnit.volume, 1000),
    'ml' => (MeasureUnit.volume, 1),
    'pc' => (MeasureUnit.count, 1),
    null => (null, 1),
    _ => throw const FormatException('unit'),
  };
  final quantity = raw['quantity'] as num?;
  int? base;
  if (quantity != null && quantity != 0) {
    base = (quantity * factor).round();
    if (base <= 0 || base > 100000000) {
      throw const FormatException('quantity');
    }
  }
  return SpokenItem(
    name: _required(raw['name']),
    // A number without a unit cannot be scaled safely.
    baseQuantity: unit == null ? quantity?.round() : base,
    unit: unit,
    pricePaise: _paise(raw['price_per_unit']),
    totalPaise: _paise(raw['total_price']),
  );
}

List<SpokenItem> _spokenList(Object? raw) => [
  for (final item in (raw as List? ?? const [])) _spoken(item as Map),
];

AgentAction _action(String name, Map<dynamic, dynamic> args) {
  switch (name) {
    case 'add_bill_items':
      final items = _spokenList(args['items']);
      if (items.isEmpty) throw const FormatException('items');
      return AddBillItems(items);
    case 'change_bill_item':
      return ChangeBillItem(_spoken(args), remove: args['remove'] == true);
    case 'set_bill_payment':
      final mode = _string(args['mode']);
      if (mode != null && !const {'cash', 'upi', 'udhaar'}.contains(mode)) {
        throw const FormatException('mode');
      }
      return SetBillPayment(
        mode: mode,
        customerName: _string(args['customer']),
        cashReceivedPaise: _paise(args['cash_received']),
      );
    case 'review_bill':
      return const ReviewBill();
    case 'clear_bill':
      return const ClearBill();
    case 'khata_entry':
      final kind = args['kind'];
      if (kind != 'udhaar' && kind != 'payment') {
        throw const FormatException('kind');
      }
      return KhataChange(
        customerName: _required(args['customer']),
        amountPaise: _paise(args['amount']) ?? (throw const FormatException()),
        isPayment: kind == 'payment',
      );
    case 'add_expense':
      return NewExpense(
        title: _required(args['title']),
        amountPaise: _paise(args['amount']) ?? (throw const FormatException()),
      );
    case 'stock_in':
      final items = _spokenList(args['items']);
      if (items.isEmpty) throw const FormatException('items');
      return StockIn(items, supplierName: _string(args['supplier']));
    case 'stock_query':
      return AskStock([
        for (final n in (args['names'] as List? ?? const [])) ?_string(n),
      ]);
    case 'khata_query':
      return AskKhata(_string(args['customer']));
    case 'today_summary':
      return const AskTodaySummary();
    case 'report_query':
      return _parseReportAction(args);
    case 'order_list':
      return MakeOrderList(_spokenList(args['items']));
    case 'ask_back':
      return AskBack(_required(args['question']));
    case 'cancel':
      return const CancelPending();
    default:
      throw const FormatException('unknown tool');
  }
}

DateTime? _isoDate(Object? value) {
  final text = _string(value);
  if (text == null) return null;
  final m = RegExp(r'^(\d{4})-(\d{2})-(\d{2})$').firstMatch(text);
  if (m == null) return null;
  return DateTime(
    int.parse(m.group(1)!),
    int.parse(m.group(2)!),
    int.parse(m.group(3)!),
  );
}

AskReport _parseReportAction(Map<dynamic, dynamic> args) {
  final metric = switch (_string(args['metric'])) {
    'sales' => ReportMetric.sales,
    'profit' => ReportMetric.profit,
    'expenses' => ReportMetric.expenses,
    'top_items' => ReportMetric.topItems,
    'top_expenses' => ReportMetric.topExpenses,
    'top_udhaar' => ReportMetric.topUdhaar,
    'store_breakdown' => ReportMetric.storeBreakdown,
    'compare_previous' => ReportMetric.comparePrevious,
    null || 'overview' => ReportMetric.overview,
    _ => throw const FormatException('metric'),
  };
  final preset = switch (_string(args['preset'])) {
    'yesterday' => ReportPreset.yesterday,
    'this_week' => ReportPreset.thisWeek,
    'last_week' => ReportPreset.lastWeek,
    'this_month' => ReportPreset.thisMonth,
    'last_month' => ReportPreset.lastMonth,
    'last_7_days' => ReportPreset.last7Days,
    'last_30_days' => ReportPreset.last30Days,
    'custom' => ReportPreset.custom,
    null || 'today' => ReportPreset.today,
    _ => throw const FormatException('preset'),
  };
  final rawLimit = args['limit'];
  final limit = rawLimit is num ? rawLimit.round().clamp(1, 10) : 5;
  return AskReport(
    metric: metric,
    preset: preset,
    customStart: _isoDate(args['start_date']),
    customEnd: _isoDate(args['end_date']),
    allStores: args['all_stores'] == true,
    sortByQuantity: args['sort_by_quantity'] == true,
    limit: limit,
  );
}
