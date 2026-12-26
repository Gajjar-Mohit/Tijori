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
        'description': 'Supplier or shop name, only if written',
      },
      'bill_number': {'type': 'string', 'description': 'Bill or invoice number'},
      'bill_total': {'type': 'number', 'description': 'Grand total in rupees'},
      'items': {
        'type': 'array',
        'description': 'Every goods line, one entry per item',
        'items': {
          'type': 'object',
          'properties': {
            'name': {
              'type': 'string',
              'description': 'Item name exactly as written, in its own script',
            },
            'quantity': {'type': 'number', 'description': 'Written quantity'},
            'unit': {
              'type': 'string',
              'description':
                  'Unit as written: kg, g, L, ml, pc, dozen, bag, box. '
                  'Keep a pack size with it, e.g. "dabba 5L"',
            },
            'rate': {'type': 'number', 'description': 'Price per unit, rupees'},
            'amount': {'type': 'number', 'description': 'Line total, rupees'},
          },
        },
      },
    },
  };

  static const _instructions =
      'This is an Indian kirana store supplier bill or a handwritten list, '
      'possibly mixing Gujarati, Hindi and English. Never invent a quantity, '
      'unit or price; leave it empty if not written. If one line names two '
      'items (joined by "and", "aur", "ane"), return them as two entries.';

  Future<ScannedDocument> read({
    required Uint8List bytes,
    required String filename,
  }) async {
    final jobId = await _create(bytes, filename);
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

  Future<String> _create(Uint8List bytes, String filename) async {
    final request = http.MultipartRequest('POST', Uri.parse('$_base/extract'))
      ..headers['api-subscription-key'] = apiKey
      ..headers['Idempotency-Key'] = const Uuid().v4()
      ..fields['schema'] = jsonEncode(_schema)
      ..fields['instructions'] = _instructions
      ..fields['language'] = 'indic'
      ..fields['mode'] = 'basic'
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
    () => _client.get(
      Uri.parse(url),
      headers: {'api-subscription-key': apiKey},
    ),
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
