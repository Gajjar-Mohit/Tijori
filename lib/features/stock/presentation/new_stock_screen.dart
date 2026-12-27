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
import '../../../core/l10n/catalog_localizer.dart';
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

const _scanLanguages = <(String code, String label)>[
  ('indic', 'Mixed'),
  ('gu-IN', 'ગુજરાતી'),
  ('hi-IN', 'हिन्दी'),
  ('en-IN', 'English'),
];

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
  ExtractMode _mode = ExtractMode.basic;
  String _language = 'indic';
  ExtractMode? _lastMode;
  String? _lastFilename;
  Uint8List? _lastBytes;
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
      maxWidth: 2400,
      maxHeight: 2400,
      imageQuality: 92,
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

  Future<void> _read(
    String filename,
    Uint8List bytes, {
    ExtractMode? modeOverride,
  }) async {
    if (!mounted) return;
    final mode = modeOverride ?? _mode;
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      final extension = filename.split('.').last.toLowerCase();
      final ScannedDocument? document;
      final bool usedSarvam;
      if (extension == 'csv' || extension == 'xlsx') {
        usedSarvam = false;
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
      } else if (const {
        'pdf',
        'docx',
        'jpg',
        'jpeg',
        'png',
      }.contains(extension)) {
        usedSarvam = true;
        final key = ref.read(sarvamApiKeyProvider);
        if (key == null || key.isEmpty) {
          throw const DocumentReadException(
            'Add your Sarvam key in Settings to read photos and documents.',
          );
        }
        final reader = SarvamDocumentReader(apiKey: key);
        try {
          document = await reader.read(
            bytes: bytes,
            filename: filename,
            mode: mode,
            language: _language,
          );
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
        if (usedSarvam) {
          _lastMode = mode;
          _lastFilename = filename;
          _lastBytes = bytes;
        } else {
          _lastMode = null;
          _lastFilename = null;
          _lastBytes = null;
        }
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

  void _splitRow(int index) {
    final row = _rows[index];
    final parts = row.splitCompound(_catalog);
    if (parts.length < 2) return;
    setState(() {
      _rows.replaceRange(index, index + 1, parts);
    });
  }

  /// Approves every active row that already has a valid quantity and is not
  /// compound. Rows missing quantity or needing split stay flagged so nothing
  /// invalid is ever saved silently.
  void _confirmAll() {
    var approved = 0;
    var remaining = 0;
    setState(() {
      for (final row in _rows) {
        if (row.skipped) continue;
        if (!row.looksCompound && row.baseQuantity != null) {
          if (!row.confirmed) approved++;
          row
            ..confirmed = true
            ..assumedUnit = false;
        } else if (row.problem != null) {
          remaining++;
        }
      }
    });
    if (!mounted) return;
    final message = remaining == 0
        ? 'Approved $approved item${approved == 1 ? '' : 's'}. Ready to add to stock.'
        : 'Approved $approved item${approved == 1 ? '' : 's'}. $remaining still need quantity or splitting.';
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: remaining == 0
            ? TijoriColors.success
            : TijoriColors.primary,
      ),
    );
  }

  Future<void> _edit(int index) async {
    final row = _rows[index];
    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (_) => IntakeRowEditor(
        row: row,
        catalog: _catalog,
        onSplit: row.looksCompound ? () => _splitRow(index) : null,
      ),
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
            final name = row.name.trim();
            final key = name.toLowerCase();
            product =
                created[key] ??
                catalog.where((p) => p.name.toLowerCase() == key).firstOrNull;
            product ??= await repo.upsertProduct(
              storeId: storeId,
              name: name,
              unit: row.unit,
              sellingPricePaise: row.sellingPricePaise ?? 0,
              isDemo: isDemo,
            );
            created[key] = product;
            if (product.unitKey != row.unit.key) {
              throw ValidationError(
                '$name already exists with a different unit',
              );
            }
          } else {
            await repo.addProductAlias(product.id, row.name);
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
      const SizedBox(height: TijoriSpacing.md),
      SegmentedButton<ExtractMode>(
        segments: const [
          ButtonSegment(
            value: ExtractMode.basic,
            label: Text('Printed (₹1/pg)'),
          ),
          ButtonSegment(
            value: ExtractMode.advanced,
            label: Text('Handwritten (₹2.50)'),
          ),
        ],
        selected: {_mode},
        onSelectionChanged: _busy
            ? null
            : (selected) => setState(() => _mode = selected.first),
      ),
      const SizedBox(height: TijoriSpacing.sm),
      Wrap(
        spacing: TijoriSpacing.xs,
        runSpacing: TijoriSpacing.xs,
        alignment: WrapAlignment.center,
        children: [
          for (final lang in _scanLanguages)
            ChoiceChip(
              label: Text(lang.$2),
              selected: _language == lang.$1,
              onSelected: _busy
                  ? null
                  : (selected) {
                      if (selected) setState(() => _language = lang.$1);
                    },
            ),
        ],
      ),
      const SizedBox(height: TijoriSpacing.sm),
      Text(
        'Photos and documents are sent to Sarvam (charged per page). '
        'Use Handwritten for mixed-script parchis. Excel and CSV stay on '
        'this phone.',
        style: TijoriText.labelSm(context),
        textAlign: TextAlign.center,
      ),
    ],
  );

  Widget _rowTile(int index) {
    final l10n = AppLocalizations.of(context)!;
    final row = _rows[index];
    final problem = row.problem;
    final details = [
      if (row.baseQuantity != null) formatQuantity(row.baseQuantity!, row.unit),
      if (row.unitCostPaise != null)
        '${formatInr(row.unitCostPaise!)}/${row.unit.rateLabel}'
            '${row.fromLastPrice ? ' (last price)' : ''}'
      else
        'price not known',
    ].join(' · ');
    final notes = [
      if (row.skipped) 'Skipped' else ?problem,
      if (!row.skipped && row.sellingPricePending)
        'Selling price can be set later',
      if (!row.skipped && row.lowConfidence) 'Low confidence — check carefully',
      if (!row.skipped && row.assumedUnit) 'Unit assumed',
      if (!row.skipped && row.amountMismatch) 'Bill amount ≠ rate × quantity',
      if (!row.skipped && row.suspiciousCost) 'High price — double check',
    ].join(' · ');
    final name = row.product?.name ?? '${row.name} (new)';
    final hint =
        row.line.hint ??
        (row.line.rawText != null && row.line.rawText != row.name
            ? 'Read: ${row.line.rawText}'
            : null);
    return ListTile(
      leading: Icon(
        row.skipped
            ? Icons.block_rounded
            : problem == null
            ? (row.suspiciousCost
                  ? Icons.warning_amber_rounded
                  : Icons.check_circle_rounded)
            : Icons.error_outline_rounded,
        color: row.skipped
            ? TijoriColors.muted
            : problem == null
            ? (row.suspiciousCost
                  ? TijoriColors.tertiary
                  : TijoriColors.success)
            : TijoriColors.danger,
      ),
      title: Text(
        CatalogLocalizer.productName(l10n, name),
        style: TijoriText.titleMd(context),
      ),
      subtitle: Text(
        [
          if (row.product != null && row.product!.name != row.name)
            'Written: ${row.name}',
          ?hint,
          details,
          if (notes.isNotEmpty) notes,
        ].join('\n'),
      ),
      trailing: row.looksCompound && !row.skipped
          ? TextButton.icon(
              onPressed: _busy ? null : () => _splitRow(index),
              icon: const Icon(Icons.call_split_rounded, size: 18),
              label: const Text('Split'),
            )
          : (row.isPriced ? Text(formatInr(row.totalPaise)) : null),
      onTap: _busy ? null : () => _edit(index),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final active = _rows.where((r) => !r.skipped).toList();
    final waiting = active.where((r) => r.problem != null).length;
    final confirmable = active
        .where(
          (r) => !r.confirmed && !r.looksCompound && r.baseQuantity != null,
        )
        .length;
    final total = active.fold(0, (s, r) => s + r.totalPaise);
    final billTotal = _document?.totalPaise;
    final diff = billTotal == null ? 0 : billTotal - total;
    final canUpgradeToAdvanced =
        _lastMode == ExtractMode.basic &&
        _lastBytes != null &&
        _lastFilename != null;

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
              if (canUpgradeToAdvanced)
                Padding(
                  padding: const EdgeInsets.only(bottom: TijoriSpacing.sm),
                  child: Container(
                    padding: const EdgeInsets.all(TijoriSpacing.sm),
                    decoration: BoxDecoration(
                      color: TijoriColors.warningSurface,
                      borderRadius: TijoriRadius.mdAll,
                      border: Border.all(color: TijoriColors.warningBorder),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Text(
                          'Handwritten or mixed Gujarati/Hindi/English items '
                          'look wrong?',
                          style: TijoriText.labelMd(context),
                        ),
                        const SizedBox(height: TijoriSpacing.xs),
                        OutlinedButton.icon(
                          onPressed: _busy
                              ? null
                              : () => _read(
                                  _lastFilename!,
                                  _lastBytes!,
                                  modeOverride: ExtractMode.advanced,
                                ),
                          icon: const Icon(Icons.auto_fix_high_rounded),
                          label: const Text(
                            'Re-read in Handwritten mode (₹2.50/pg)',
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              TextField(
                controller: _supplier,
                decoration: const InputDecoration(labelText: 'Supplier'),
              ),
              const SizedBox(height: TijoriSpacing.sm),
              Row(
                children: [
                  Expanded(
                    child: Text(
                      '${_rows.length} items read · $waiting need attention · '
                      '${formatInr(total)}',
                      style: TijoriText.labelMd(context),
                    ),
                  ),
                  if (confirmable > 0)
                    TextButton.icon(
                      onPressed: _busy ? null : _confirmAll,
                      icon: const Icon(Icons.done_all_rounded, size: 18),
                      label: Text('Confirm all ($confirmable)'),
                    ),
                ],
              ),
              if (billTotal != null && diff.abs() > 100)
                Text(
                  'Bill total is ${formatInr(billTotal)} '
                  '(${formatInr(diff.abs())} ${diff > 0 ? 'higher' : 'lower'} '
                  'than listed items). Check for tax, discounts or a missed '
                  'line.',
                  style: TijoriText.labelMd(context)
                      .copyWith(color: TijoriColors.danger),
                ),
              if (_alreadySaved)
                Text(
                  'This file or bill number was added before.',
                  style: TijoriText.labelMd(context)
                      .copyWith(color: TijoriColors.danger),
                ),
              Card(
                clipBehavior: Clip.antiAlias,
                child: Column(
                  children: [
                    for (var i = 0; i < _rows.length; i++) _rowTile(i),
                  ],
                ),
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
