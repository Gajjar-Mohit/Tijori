import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tijori/core/l10n/catalog_localizer.dart';
import 'package:tijori/core/l10n/supported_languages.dart';
import 'package:tijori/l10n/app_localizations.dart';

void main() {
  test('translates aliases, starter items, and khata notes offline', () async {
    final en = await AppLocalizations.delegate.load(const Locale('en'));
    expect(CatalogLocalizer.productName(en, 'Custom Masala'), 'Custom Masala');
    expect(CatalogLocalizer.shopName(en, 'Mahavir store'), 'Mahavir store');

    final hi = await AppLocalizations.delegate.load(const Locale('hi'));
    expect(CatalogLocalizer.productName(hi, 'atta'), hi.prodAata);
    expect(CatalogLocalizer.productName(hi, 'tuar daal'), hi.prodToorDal);
    expect(CatalogLocalizer.productName(hi, 'Notebook'), 'नोटबुक');
    // Custom English names are transliterated offline into the active script.
    expect(
      RegExp(r'[\u0900-\u097F]')
          .hasMatch(CatalogLocalizer.productName(hi, 'Custom Masala')),
      isTrue,
    );
    expect(
      CatalogLocalizer.khataNote(hi, 'Opening balance', 'udhaar'),
      'प्रारंभिक शेष',
    );
    expect(CatalogLocalizer.khataNote(hi, 'Bill T-001', 'udhaar'), 'बिल T-001');
    expect(
      CatalogLocalizer.khataNote(hi, 'Reversal of T-001', 'reversal'),
      'बिल वापसी T-001',
    );

    final or = await AppLocalizations.delegate.load(const Locale('or'));
    expect(or.todaysBills, isNot("Today's bills"));
    expect(or.navProfile, isNot('Profile'));
    expect(CatalogLocalizer.shopName(or, 'Mahavir store'), 'ମହାବୀର ଷ୍ଟୋର');
    expect(CatalogLocalizer.customerName(or, 'Sureshbhai'), 'ସୁରେଶଭାଇ');
    expect(
      CatalogLocalizer.customerName(or, 'Sureshbhai Patel'),
      'ସୁରେଶଭାଇ ପଟେଲ',
    );

    final gu = await AppLocalizations.delegate.load(const Locale('gu'));
    expect(CatalogLocalizer.productName(gu, 'shakkar'), gu.prodCheeni);
    expect(CatalogLocalizer.productName(gu, 'Soap bar'), 'સાબુ');
    expect(
      CatalogLocalizer.khataNote(gu, 'Opening balance', 'udhaar'),
      'શરૂઆતની બાકી',
    );
    expect(CatalogLocalizer.khataNote(gu, 'Bill T-002', 'udhaar'), 'બિલ T-002');

    // Every supported locale has non-empty khata, nav, and dynamic data output.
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
      if (lang.code != 'en') {
        expect(
          l10n.todaysBills,
          isNot("Today's bills"),
          reason: 'Untranslated todaysBills for ${lang.code}',
        );
        expect(
          l10n.navProfile,
          isNot('Profile'),
          reason: 'Untranslated navProfile for ${lang.code}',
        );
        expect(
          CatalogLocalizer.shopName(l10n, 'Mahavir store'),
          isNot('Mahavir store'),
          reason: 'Shop name not transliterated for ${lang.code}',
        );
        expect(
          CatalogLocalizer.customerName(l10n, 'Sureshbhai Patel'),
          isNot('Sureshbhai Patel'),
          reason: 'Customer name not transliterated for ${lang.code}',
        );
      }
    }
  });
}
