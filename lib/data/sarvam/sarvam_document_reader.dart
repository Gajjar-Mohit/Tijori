import 'dart:async';
import 'dart:convert';
import 'dart:typed_data';

import 'package:http/http.dart' as http;
import 'package:uuid/uuid.dart';

import '../../core/stock/scanned_document.dart';

class DocumentReadException implements Exception {
  const DocumentReadException(this.message);
  final String message;
  @override
  String toString() => message;
}

/// Sarvam Document AI Extract processing tier.
enum ExtractMode {
  /// Fast, single-pass reading for printed bills (about ₹1.00/page).
  basic('basic'),

  /// Deep second-pass reading for handwritten, mixed-script or dense lists
  /// (about ₹2.50/page pay-as-you-go).
  advanced('advanced');

  const ExtractMode(this.apiValue);
  final String apiValue;
}

/// Reads bill photos, PDFs and Word files with Sarvam Extract
/// (`POST /doc-ai/v1/job/extract`), billed per page.
class SarvamDocumentReader {
  SarvamDocumentReader({
    required this.apiKey,
    http.Client? client,
    this.pollInterval = const Duration(seconds: 3),
    this.maxPolls = 60,
  }) : _client = client ?? http.Client();

  final String apiKey;
  final Duration pollInterval;
  final int maxPolls;
  final http.Client _client;

  static const _base = 'https://api.sarvam.ai/doc-ai/v1/job';
  static const _timeout = Duration(seconds: 45);

  static const Map<String, Object?> _schema = {
    'type': 'object',
    'properties': {
      'supplier_name': {
        'type': 'string',
        'description':
            'Supplier, shop, or sender name, including a handwritten name or '
            'signature at the top or bottom of the page. Leave null if absent.',
      },
      'bill_number': {
        'type': 'string',
        'description': 'Bill or invoice number, only if printed or written',
      },
      'bill_total': {
        'type': 'number',
        'description':
            'Explicitly written grand total in rupees. Do NOT calculate or sum '
            'individual line amounts yourself; leave null if no total is written.',
      },
      'items': {
        'type': 'array',
        'description':
            'Every single goods item mentioned on the page, one entry per item. '
            'Split lines joined by "and", "aur", "और", "ane", "અને", or "&" into '
            'separate entries without dropping either item.',
        'items': {
          'type': 'object',
          'properties': {
            'name': {
              'type': 'string',
              'description':
                  'Item name in its exact original script (Gujarati stays '
                  'Gujarati e.g. ચોખા, Hindi stays Devanagari e.g. तुवर दाल, '
                  'English stays English e.g. Tata Salt). Never transliterate.',
            },
            'quantity': {
              'type': 'number',
              'description':
                  'Written quantity for this item, or null if missing or '
                  'ambiguous across two items.',
            },
            'unit': {
              'type': 'string',
              'description':
                  'Unit as written: kg, g, L, ml, pc, dozen, bag, box. '
                  'Keep container pack sizes together, e.g. "1 dabba / 5L" -> '
                  'quantity 1, unit "dabba 5L".',
            },
            'rate': {
              'type': 'number',
              'description':
                  'Per-unit price in rupees only when explicitly written as a '
                  'rate (e.g. "₹70/kg"). Leading prices like "350/-" are line '
                  'totals, not rates.',
            },
            'amount': {
              'type': 'number',
              'description':
                  'Line total in rupees (for example "350/-" written before or '
                  'after the item). Leave null if missing or shared across two '
                  'items without a split.',
            },
            'raw_text': {
              'type': 'string',
              'description':
                  'Exact original line text as read from the paper, keeping '
                  'original scripts and numbers.',
            },
          },
        },
      },
    },
  };

  static const _instructions =
      'This is an Indian kirana store supplier bill or a handwritten parchi, '
      'often mixing Gujarati, Hindi (Devanagari), and English on the same page. '
      'Follow these rules strictly:\n'
      '1. Handwritten prices frequently appear BEFORE the item name, written '
      'like "350/- 5kg ચોખા" or "420/- तुवर दाल 10kg". That leading number is '
      'the line amount (total rupees for that line), NOT the per-unit rate.\n'
      '2. Preserve each word in its exact original script: Gujarati script '
      '(ચ, ખ, સ, ગ, ડ, લ, ત) must remain Gujarati, NOT Devanagari. Do not '
      'transliterate Gujarati words into Hindi.\n'
      '3. If one line mentions two items joined by "और", "and", "aur", "ane", '
      '"અને", or "&" (for example "5000/- पोहा और रवा = 500g" or '
      '"3874/- देसी घी और Amul Butter"), emit TWO separate item entries and '
      'never drop the first item. Leave quantity, unit, rate, and amount null '
      'whenever it is unclear how a shared value applies to each item.\n'
      '4. Never invent or guess missing quantities, units, or prices.\n'
      '5. Do NOT sum line amounts into bill_total. Leave bill_total null '
      'unless an explicit total line is written on the page.\n'
      '6. Check the bottom or top margin for a handwritten supplier name or '
      'signature and put it in supplier_name.';

  Future<ScannedDocument> read({
    required Uint8List bytes,
    required String filename,
    ExtractMode mode = ExtractMode.basic,
    String language = 'indic',
  }) async {
    final jobId = await _create(
      bytes,
      filename,
      mode: mode,
      language: language,
    );
    for (var attempt = 0; attempt < maxPolls; attempt++) {
      await Future<void>.delayed(pollInterval);
      final status = await _get('$_base/$jobId/status');
      final state = (status['status'] ?? status['job_state'] ?? '')
          .toString()
          .toLowerCase()
          .replaceAll('_', '');
      if (state == 'completed' || state == 'partiallycompleted') {
        final body = await _get('$_base/$jobId/results');
        final result = body['result'];
        if (result is! Map<String, dynamic>) {
          throw const DocumentReadException('Nothing readable was found.');
        }
        return ScannedDocument.fromExtractResult(result);
      }
      if (state == 'failed' || state == 'rejected') {
        throw const DocumentReadException(
          'Could not read this file. Try a clearer, straighter photo.',
        );
      }
    }
    throw const DocumentReadException('Reading took too long. Try again.');
  }

  Future<String> _create(
    Uint8List bytes,
    String filename, {
    required ExtractMode mode,
    required String language,
  }) async {
    final request = http.MultipartRequest('POST', Uri.parse('$_base/extract'))
      ..headers['api-subscription-key'] = apiKey
      ..headers['Idempotency-Key'] = const Uuid().v4()
      ..fields['schema'] = jsonEncode(_schema)
      ..fields['instructions'] = _instructions
      ..fields['language'] = language
      ..fields['mode'] = mode.apiValue
      ..fields['auto_orient'] = 'true'
      ..fields['output_format'] = 'json'
      ..files.add(
        http.MultipartFile.fromBytes('file', bytes, filename: filename),
      );
    final body = await _decode(
      () async => http.Response.fromStream(await _client.send(request)),
    );
    final jobId = body['job_id']?.toString() ?? '';
    if (jobId.isEmpty) {
      throw const DocumentReadException('Sarvam did not accept the file.');
    }
    return jobId;
  }

  Future<Map<String, dynamic>> _get(String url) => _decode(
    () =>
        _client.get(Uri.parse(url), headers: {'api-subscription-key': apiKey}),
  );

  Future<Map<String, dynamic>> _decode(
    Future<http.Response> Function() send,
  ) async {
    final http.Response response;
    try {
      response = await send().timeout(_timeout);
    } on TimeoutException {
      throw const DocumentReadException('The network is too slow. Try again.');
    } catch (_) {
      throw const DocumentReadException('No internet connection.');
    }
    final code = response.statusCode;
    if (code == 401 || code == 403) {
      throw const DocumentReadException('Check your Sarvam key in Settings.');
    }
    if (code == 429) {
      throw const DocumentReadException(
        'Sarvam limit or credits reached. Try again later.',
      );
    }
    if (code < 200 || code >= 300) {
      throw DocumentReadException('Sarvam could not read this file ($code).');
    }
    try {
      return jsonDecode(utf8.decode(response.bodyBytes))
          as Map<String, dynamic>;
    } catch (_) {
      throw const DocumentReadException('Unexpected reply from Sarvam.');
    }
  }

  void dispose() => _client.close();
}
