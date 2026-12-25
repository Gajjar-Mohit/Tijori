import 'dart:convert';

import '../units/units.dart';
import 'voice_command.dart';

/// Request and response mapping for the Sarvam 105B bill-item fallback.

Map<String, Object?> sarvamBillRequest(String transcript) => {
  'model': 'sarvam-105b-conversations',
  'temperature': 0,
  'messages': [
    {
      'role': 'system',
      'content':
          'You read one spoken order from an Indian shop, in any Indian '
          'language. Call add_items with every item the speaker named. Write '
          'item names in Roman script. Use only quantities that were spoken. '
          'If there is no item with a quantity, do not call any tool.',
    },
    {'role': 'user', 'content': transcript},
  ],
  'tools': [
    {
      'type': 'function',
      'function': {
        'name': 'add_items',
        'description': 'Add the spoken items to the bill draft.',
        'parameters': {
          'type': 'object',
          'properties': {
            'items': {
              'type': 'array',
              'items': {
                'type': 'object',
                'properties': {
                  'name': {'type': 'string'},
                  'quantity': {'type': 'number'},
                  'unit': {
                    'type': 'string',
                    'enum': ['kg', 'g', 'l', 'ml', 'pc'],
                  },
                },
                'required': ['name', 'quantity', 'unit'],
              },
            },
          },
          'required': ['items'],
        },
      },
    },
  ],
};

/// Validates the model's tool call. Returns null unless every item is usable,
/// so a half-read order is never added silently. Prices are never accepted.
CreateBillCommand? sarvamBillCommand(String responseBody, String transcript) {
  try {
    final json = jsonDecode(responseBody) as Map<String, dynamic>;
    final message = (json['choices'] as List).first['message'] as Map;
    final call = (message['tool_calls'] as List).first['function'] as Map;
    if (call['name'] != 'add_items') return null;
    final args = jsonDecode(call['arguments'] as String) as Map;

    final items = <ParsedItemInput>[];
    for (final raw in args['items'] as List) {
      final name = ((raw as Map)['name'] as String).trim();
      final quantity = raw['quantity'] as num;
      final (unit, factor) = switch (raw['unit']) {
        'kg' => (MeasureUnit.weight, 1000),
        'g' => (MeasureUnit.weight, 1),
        'l' => (MeasureUnit.volume, 1000),
        'ml' => (MeasureUnit.volume, 1),
        'pc' => (MeasureUnit.count, 1),
        _ => throw const FormatException('unit'),
      };
      final base = (quantity * factor).round();
      if (name.isEmpty || base <= 0 || base > 1000000) return null;
      items.add(ParsedItemInput(rawName: name, baseQuantity: base, unit: unit));
    }
    if (items.isEmpty) return null;
    return CreateBillCommand(rawTranscript: transcript, items: items);
  } catch (_) {
    // Any malformed or missing field means "not understood".
    return null;
  }
}
