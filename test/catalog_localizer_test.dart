import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tijori/core/l10n/catalog_localizer.dart';
import 'package:tijori/core/l10n/supported_languages.dart';
import 'package:tijori/l10n/app_localizations.dart';

void main() {
  test('translates aliases, starter items, and khata notes offline', () async {
    final hi = await AppLocalizations.delegate.load(const Locale('hi'));
    expect(CatalogLocalizer.productName(hi, 'atta'), hi.prodAata);
    expect(CatalogLocalizer.productName(hi, 'tuar daal'), hi.prodToorDal);
    expect(CatalogLocalizer.productName(hi, 'Notebook'), 'नोटबुक');
    expect(CatalogLocalizer.productName(hi, 'Custom Masala'), 'Custom Masala');
    expect(
      CatalogLocalizer.khataNote(hi, 'Opening balance', 'udhaar'),
      'प्रारंभिक शेष',
    );
    expect(CatalogLocalizer.khataNote(hi, 'Bill T-001', 'udhaar'), 'बिल T-001');
    expect(
      CatalogLocalizer.khataNote(hi, 'Reversal of T-001', 'reversal'),
      'बिल वापसी T-001',
    );

    final gu = await AppLocalizations.delegate.load(const Locale('gu'));
    expect(CatalogLocalizer.productName(gu, 'shakkar'), gu.prodCheeni);
    expect(CatalogLocalizer.productName(gu, 'Soap bar'), 'સાબુ');
    expect(
      CatalogLocalizer.khataNote(gu, 'Opening balance', 'udhaar'),
      'શરૂઆતની બાકી',
    );
    expect(CatalogLocalizer.khataNote(gu, 'Bill T-002', 'udhaar'), 'બિલ T-002');

    // Every supported locale has non-empty khata & starter translations.
    for (final lang in kSupportedLanguages) {
      final l10n = await AppLocalizations.delegate.load(lang.locale);
      expect(
        CatalogLocalizer.khataNote(l10n, 'Opening balance', 'udhaar'),
        isNotEmpty,
        reason: 'Missing opening balance translation for ${lang.code}',
      );
      expect(
        CatalogLocalizer.khataNote(l10n, 'Bill T-001', 'udhaar'),
        contains('T-001'),
        reason: 'Bill number lost for ${lang.code}',
      );
    }
  });
}
