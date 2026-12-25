import 'package:flutter_test/flutter_test.dart';
import 'package:tijori/core/money/money.dart';
import 'package:tijori/core/units/units.dart';

void main() {
  group('Money utilities (paise & half-up rounding)', () {
    test('formats Indian grouping cleanly', () {
      expect(formatInr(0), '₹0');
      expect(formatInr(111100), '₹1,111');
      expect(formatInr(1845000), '₹18,450');
      expect(formatInr(12345600), '₹1,23,456');
      expect(formatInr(12345650), '₹1,23,456.50');
      expect(formatInr(-8900), '-₹89');
      expect(formatInr(500, alwaysShowPaise: true), '₹5.00');
    });

    test('parses user rupee inputs to integer paise', () {
      expect(parseRupeesToPaise('1200'), 120000);
      expect(parseRupeesToPaise('₹1,111'), 111100);
      expect(parseRupeesToPaise('42.5'), 4250);
      expect(parseRupeesToPaise('42.75'), 4275);
      expect(parseRupeesToPaise('abc'), isNull);
    });

    test('uses single half-up rounding rule', () {
      expect(roundHalfUpDiv(5, 2), 3);
      expect(roundHalfUpDiv(4, 2), 2);
      expect(roundHalfUpDiv(-5, 2), -3);
      expect(() => roundHalfUpDiv(10, 0), throwsArgumentError);
    });

    test('computes change accurately', () {
      expect(
        computeChangePaise(totalPaise: 111100, receivedPaise: 120000),
        8900,
      );
    });
  });

  group('Units & matching utilities', () {
    test('computes 5 seed bill items totaling ₹1,111', () {
      final aata = calculateLinePaise(
        baseQuantity: 3000,
        ratePaise: 4200,
        unit: MeasureUnit.weight,
      );
      final dal = calculateLinePaise(
        baseQuantity: 4000,
        ratePaise: 14000,
        unit: MeasureUnit.weight,
      );
      final jeera = calculateLinePaise(
        baseQuantity: 500,
        ratePaise: 36000,
        unit: MeasureUnit.weight,
      );
      final cheeni = calculateLinePaise(
        baseQuantity: 2000,
        ratePaise: 4500,
        unit: MeasureUnit.weight,
      );
      final tel = calculateLinePaise(
        baseQuantity: 1000,
        ratePaise: 15500,
        unit: MeasureUnit.volume,
      );

      expect(aata, 12600);
      expect(dal, 56000);
      expect(jeera, 18000);
      expect(cheeni, 9000);
      expect(tel, 15500);
      expect(aata + dal + jeera + cheeni + tel, 111100);
    });

    test('rounds fractional weights half-up', () {
      // 335 g * ₹101/kg = 3383.5 paise -> 3384 paise
      final paise = calculateLinePaise(
        baseQuantity: 335,
        ratePaise: 10100,
        unit: MeasureUnit.weight,
      );
      expect(paise, 3384);
    });

    test('formats quantities and parses human input', () {
      expect(formatQuantity(3000, MeasureUnit.weight), '3 kg');
      expect(formatQuantity(500, MeasureUnit.weight), '500 g');
      expect(formatQuantity(1500, MeasureUnit.volume), '1.5 L');
      expect(formatQuantity(4, MeasureUnit.count), '4 pc');

      expect(parseQuantityToBase('500 g', MeasureUnit.weight), 500);
      expect(parseQuantityToBase('2.5 kg', MeasureUnit.weight), 2500);
      expect(parseQuantityToBase('1 L', MeasureUnit.volume), 1000);
      expect(parseQuantityToBase('3', MeasureUnit.weight), 3000);
    });

    test('matches exact and alias product names', () {
      const items = ['Aata', 'Toor dal', 'Jeera', 'Cheeni'];
      final res = matchByName<String>(
        query: 'toor',
        items: items,
        termsOf: (s) => [s],
      );
      expect(res, ['Toor dal']);
    });
  });
}
