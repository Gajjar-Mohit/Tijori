import 'package:crypto/crypto.dart';
import 'package:file_selector/file_selector.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';
import 'package:material_ui/material_ui.dart';
import 'package:uuid/uuid.dart';

import '../../../app/app_providers.dart';
import '../../../app/theme.dart';
import '../../../core/errors/app_error.dart';
import '../../../core/money/money.dart';
import '../../../core/stock/scanned_document.dart';
import '../../../core/stock/table_import.dart';
import '../../../core/units/units.dart';
import '../../../data/database/app_database.dart';
import '../../../data/repositories/shop_repository.dart';
import '../../../data/sarvam/sarvam_document_reader.dart';
import '../../../data/sarvam/sarvam_key_storage.dart';
import '../../../l10n/app_localizations.dart';
import 'column_picker.dart';
import 'intake_row.dart';
import 'intake_row_editor.dart';

const _maxFileBytes = 10 * 1024 * 1024;

/// Adds incoming stock from a photo, handwritten list or file. Nothing is
/// saved until the shopkeeper has reviewed every row.
class NewStockScreen extends ConsumerStatefulWidget {
  const NewStockScreen({super.key});

  @override
  ConsumerState<NewStockScreen> createState() => _NewStockScreenState();
}

class _NewStockScreenState extends ConsumerState<NewStockScreen> {
  final _supplier = TextEditingController();
  List<IntakeRow> _rows = [];
  List<Product> _catalog = [];
  ScannedDocument? _document;
  String _importKey = '';
  bool _busy = false;
  bool _alreadySaved = false;
  String? _error;

  @override
  void dispose() {
    _supplier.dispose();
    super.dispose();
  }

  Future<void> _takePhoto(ImageSource source) async {
    final image = await ImagePicker().pickImage(
      source: source,
      maxWidth: 2200,
      maxHeight: 2200,
      imageQuality: 85,
    );
    if (image == null) return;
    await _read(image.name, await image.readAsBytes());
  }

  Future<void> _pickFile() async {
    const group = XTypeGroup(
      label: 'Bills and lists',
      extensions: ['pdf', 'docx', 'xlsx', 'csv', 'jpg', 'jpeg', 'png'],
      mimeTypes: [
        'application/pdf',
        'application/vnd.openxmlformats-officedocument.wordprocessingml.document',
        'application/vnd.openxmlformats-officedocument.spreadsheetml.sheet',
        'application/vnd.ms-excel',
        'text/csv',
        'text/comma-separated-values',
        'image/jpeg',
        'image/png',
      ],
      uniformTypeIdentifiers: ['public.data'],
    );
    final file = await openFile(acceptedTypeGroups: [group]);
    if (file == null) return;
    if (await file.length() > _maxFileBytes) {
      setState(() => _error = 'File is larger than 10 MB.');
      return;
    }
    await _read(file.name, await file.readAsBytes());
  }

  Future<void> _read(String filename, Uint8List bytes) async {
    if (!mounted) return;
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      final extension = filename.split('.').last.toLowerCase();
      final ScannedDocument? document;
      if (extension == 'csv' || extension == 'xlsx') {
        final table = extension == 'csv' ? parseCsv(bytes) : parseXlsx(bytes);
        if (table.isEmpty) {
          throw const TableImportException('This file is empty.');
        }
        var mapping = guessMapping(table);
        if (mapping == null) {
          if (!mounted) return;
          mapping = await pickColumns(context, table);
        }
        document = mapping == null ? null : documentFromTable(table, mapping);
      } else if (const {'pdf', 'docx', 'jpg', 'jpeg', 'png'}
          .contains(extension)) {
        final key = ref.read(sarvamApiKeyProvider);
        if (key == null || key.isEmpty) {
          throw const DocumentReadException(
            'Add your Sarvam key in Settings to read photos and documents.',
          );
        }
        final reader = SarvamDocumentReader(apiKey: key);
        try {
          document = await reader.read(bytes: bytes, filename: filename);
        } finally {
          reader.dispose();
        }
      } else {
        throw const DocumentReadException(
          'Unsupported file. Use a photo, PDF, Word, .xlsx or CSV.',
        );
      }
      if (document == null) return;
      if (document.lines.isEmpty) {
        throw const DocumentReadException('No items were found.');
      }

      final repo = ref.read(shopRepositoryProvider);
      final settings = await repo.getSettings();
      final storeId =
          settings?.activeStoreId ?? (await repo.getStores()).first.id;
      final catalog = await repo.getProducts(storeId: storeId);
      final hash = sha256.convert(bytes).toString().substring(0, 24);
      final saved = await repo.wasStockImported(
        storeId: storeId,
        keyPrefix: 'doc-$hash',
        supplierName: document.supplierName,
        billRef: document.billRef,
      );
      if (!mounted) return;
      setState(() {
        _document = document;
        _catalog = catalog;
        _rows = [for (final l in document!.lines) IntakeRow.from(l, catalog)];
        _supplier.text = document.supplierName ?? '';
        _importKey = 'doc-$hash-${const Uuid().v4()}';
        _alreadySaved = saved;
      });
    } catch (e) {
      if (!mounted) return;
      setState(
        () => _error = e is DocumentReadException || e is TableImportException
            ? e.toString()
            : 'Could not read this file.',
      );
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _edit(IntakeRow row) async {
    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (_) => IntakeRowEditor(row: row, catalog: _catalog),
    );
    if (mounted) setState(() {});
  }

  Future<bool> _confirmDuplicate() async =>
      await showDialog<bool>(
        context: context,
        builder: (context) => AlertDialog(
          title: const Text('Already added?'),
          content: const Text(
            'This file or bill number was saved before. Saving again will add '
            'the stock twice.',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: const Text('Cancel'),
            ),
            TextButton(
              onPressed: () => Navigator.pop(context, true),
              child: const Text('Add again'),
            ),
          ],
        ),
      ) ??
      false;

  Future<void> _save(AppLocalizations l10n) async {
    final rows = _rows.where((r) => !r.skipped).toList();
    if (_busy || rows.isEmpty) return;
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      if (_alreadySaved && !await _confirmDuplicate()) return;
      final repo = ref.read(shopRepositoryProvider);
      final db = ref.read(appDatabaseProvider);
      final settings = await repo.getSettings();
      final storeId =
          settings?.activeStoreId ?? (await repo.getStores()).first.id;
      final isDemo = settings?.demoMode ?? false;

      // All or nothing: new products, stock and aliases commit together.
      await db.transaction(() async {
        final priced = <StockItemInput>[];
        final unpriced = <UnpricedStockInput>[];
        final created = <String, Product>{};
        final catalog = await repo.getProducts(storeId: storeId);
        for (final row in rows) {
          var product = row.product;
          if (product == null) {
            final name = row.line.name.trim();
            final key = name.toLowerCase();
            product =
                created[key] ??
                catalog.where((p) => p.name.toLowerCase() == key).firstOrNull;
            product ??= await repo.upsertProduct(
              storeId: storeId,
              name: name,
              unit: row.unit,
              sellingPricePaise: row.sellingPricePaise!,
              isDemo: isDemo,
            );
            created[key] = product;
            if (product.unitKey != row.unit.key) {
              throw ValidationError(
                '$name already exists with a different unit',
              );
            }
          } else {
            await repo.addProductAlias(product.id, row.line.name);
          }
          if (row.isPriced) {
            priced.add(
              StockItemInput(
                productId: product.id,
                productName: product.name,
                unit: row.unit,
                baseQuantity: row.baseQuantity!,
                unitCostPaise: row.unitCostPaise!,
              ),
            );
          } else {
            unpriced.add(
              UnpricedStockInput(
                productId: product.id,
                baseQuantity: row.baseQuantity!,
              ),
            );
          }
        }
        await repo.receiveStock(
          storeId: storeId,
          idempotencyKey: _importKey,
          supplierName: _supplier.text,
          billRef: _document?.billRef,
          priced: priced,
          unpriced: unpriced,
          isDemo: isDemo,
        );
      });
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(l10n.addedToStockMsg(rows.length)),
          backgroundColor: TijoriColors.success,
        ),
      );
      context.go('/stock');
    } catch (e) {
      if (!mounted) return;
      setState(
        () => _error = e is ValidationError
            ? e.message
            : 'Could not save. Nothing was added.',
      );
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Widget _sources() => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      ElevatedButton.icon(
        onPressed: _busy ? null : () => _takePhoto(ImageSource.camera),
        icon: const Icon(Icons.photo_camera_rounded),
        label: const Text('Take a photo'),
      ),
      const SizedBox(height: TijoriSpacing.sm),
      OutlinedButton.icon(
        onPressed: _busy ? null : () => _takePhoto(ImageSource.gallery),
        icon: const Icon(Icons.photo_library_outlined),
        label: const Text('Choose from gallery'),
      ),
      const SizedBox(height: TijoriSpacing.sm),
      OutlinedButton.icon(
        onPressed: _busy ? null : _pickFile,
        icon: const Icon(Icons.upload_file_rounded),
        label: const Text('PDF, Excel, CSV or Word'),
      ),
      const SizedBox(height: TijoriSpacing.sm),
      Text(
        'Photos and documents are sent to Sarvam to be read (charged per '
        'page). Excel and CSV stay on this phone.',
        style: TijoriText.labelSm(context),
        textAlign: TextAlign.center,
      ),
    ],
  );

  Widget _rowTile(IntakeRow row) {
    final problem = row.problem;
    final details = [
      if (row.baseQuantity != null)
        formatQuantity(row.baseQuantity!, row.unit),
      if (row.unitCostPaise != null)
        '${formatInr(row.unitCostPaise!)}/${row.unit.rateLabel}'
            '${row.fromLastPrice ? ' (last price)' : ''}'
      else
        'price not known',
    ].join(' · ');
    final notes = [
      if (row.skipped) 'Skipped' else ?problem,
      if (!row.skipped && row.assumedUnit) 'Unit assumed',
      if (!row.skipped && row.amountMismatch) 'Bill amount ≠ rate × quantity',
    ].join(' · ');
    final name = row.product?.name ?? '${row.line.name} (new)';
    return ListTile(
      leading: Icon(
        row.skipped
            ? Icons.block_rounded
            : problem == null
            ? Icons.check_circle_rounded
            : Icons.error_outline_rounded,
        color: row.skipped
            ? TijoriColors.muted
            : problem == null
            ? TijoriColors.success
            : TijoriColors.danger,
      ),
      title: Text(name, style: TijoriText.titleMd(context)),
      subtitle: Text(
        [
          if (row.product != null && row.product!.name != row.line.name)
            'Written: ${row.line.name}',
          details,
          if (notes.isNotEmpty) notes,
        ].join('\n'),
      ),
      trailing: row.isPriced ? Text(formatInr(row.totalPaise)) : null,
      onTap: _busy ? null : () => _edit(row),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final active = _rows.where((r) => !r.skipped).toList();
    final waiting = active.where((r) => r.problem != null).length;
    final total = active.fold(0, (s, r) => s + r.totalPaise);
    final billTotal = _document?.totalPaise;

    return Scaffold(
      appBar: AppBar(title: Text(l10n.newStock)),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(TijoriSpacing.md),
          children: [
            if (_busy) const LinearProgressIndicator(),
            if (_error != null)
              Padding(
                padding: const EdgeInsets.only(bottom: TijoriSpacing.sm),
                child: Text(
                  _error!,
                  style: TijoriText.labelMd(context)
                      .copyWith(color: TijoriColors.danger),
                ),
              ),
            _sources(),
            if (_rows.isNotEmpty) ...[
              const SizedBox(height: TijoriSpacing.md),
              TextField(
                controller: _supplier,
                decoration: const InputDecoration(labelText: 'Supplier'),
              ),
              const SizedBox(height: TijoriSpacing.sm),
              Text(
                '${_rows.length} items read · $waiting need attention · '
                '${formatInr(total)}',
                style: TijoriText.labelMd(context),
              ),
              if (billTotal != null && (billTotal - total).abs() > 100)
                Text(
                  'Bill total is ${formatInr(billTotal)}. Check for tax, '
                  'discounts or a missed line.',
                  style: TijoriText.labelMd(context),
                ),
              if (_alreadySaved)
                Text(
                  'This file or bill number was added before.',
                  style: TijoriText.labelMd(context)
                      .copyWith(color: TijoriColors.danger),
                ),
              Card(
                clipBehavior: Clip.antiAlias,
                child: Column(children: _rows.map(_rowTile).toList()),
              ),
              const SizedBox(height: TijoriSpacing.sm),
              ElevatedButton.icon(
                onPressed: (_busy || active.isEmpty || waiting > 0)
                    ? null
                    : () => _save(l10n),
                icon: const Icon(Icons.check_circle_outline_rounded),
                label: Text(l10n.yesAddToStock),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
