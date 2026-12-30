import 'package:flutter_test/flutter_test.dart';
import 'package:pars_abzar/features/unit_converter/domain/unit_converter.dart';

void main() {
  group('UnitConverter', () {
    test('converts metric and imperial length units', () {
      expect(UnitConverter.convert(value: 1, categoryId: 'length', fromUnitId: 'km', toUnitId: 'mi'), closeTo(0.6213711922, 1e-9));
      expect(UnitConverter.convert(value: 12, categoryId: 'length', fromUnitId: 'in', toUnitId: 'cm'), closeTo(30.48, 1e-9));
    });
    test('converts mass and volume', () {
      expect(UnitConverter.convert(value: 1, categoryId: 'mass', fromUnitId: 'kg', toUnitId: 'g'), 1000);
      expect(UnitConverter.convert(value: 1, categoryId: 'volume', fromUnitId: 'l', toUnitId: 'ml'), 1000);
    });
    test('converts temperature using affine formulas', () {
      expect(UnitConverter.convert(value: 0, categoryId: 'temperature', fromUnitId: 'c', toUnitId: 'f'), closeTo(32, 1e-10));
      expect(UnitConverter.convert(value: 32, categoryId: 'temperature', fromUnitId: 'f', toUnitId: 'c'), closeTo(0, 1e-10));
      expect(UnitConverter.convert(value: 300, categoryId: 'temperature', fromUnitId: 'k', toUnitId: 'c'), closeTo(26.85, 1e-10));
    });
    test('converts speed', () {
      expect(UnitConverter.convert(value: 36, categoryId: 'speed', fromUnitId: 'kph', toUnitId: 'mps'), closeTo(10, 1e-10));
    });
    test('converts area and pressure units', () {
      expect(UnitConverter.convert(value: 1, categoryId: 'area', fromUnitId: 'hectare', toUnitId: 'm2'), 10000);
      expect(UnitConverter.convert(value: 1, categoryId: 'area', fromUnitId: 'acre', toUnitId: 'm2'), closeTo(4046.8564224, 1e-7));
      expect(UnitConverter.convert(value: 1, categoryId: 'pressure', fromUnitId: 'atm', toUnitId: 'pa'), 101325);
      expect(UnitConverter.convert(value: 1, categoryId: 'pressure', fromUnitId: 'bar', toUnitId: 'kpa'), 100);
    });

    test('converts time and energy units', () {
      expect(UnitConverter.convert(value: 2, categoryId: 'time', fromUnitId: 'h', toUnitId: 'min'), 120);
      expect(UnitConverter.convert(value: 1, categoryId: 'time', fromUnitId: 'week', toUnitId: 'day'), 7);
      expect(UnitConverter.convert(value: 1, categoryId: 'energy', fromUnitId: 'kwh', toUnitId: 'wh'), 1000);
      expect(UnitConverter.convert(value: 1, categoryId: 'energy', fromUnitId: 'kcal', toUnitId: 'j'), 4184);
    });

    test('converts power, force and density units', () {
      expect(UnitConverter.convert(value: 1, categoryId: 'power', fromUnitId: 'kw', toUnitId: 'w'), 1000);
      expect(UnitConverter.convert(value: 1, categoryId: 'power', fromUnitId: 'hp', toUnitId: 'w'), closeTo(745.699871582, 1e-8));
      expect(UnitConverter.convert(value: 1, categoryId: 'force', fromUnitId: 'kgf', toUnitId: 'n'), closeTo(9.80665, 1e-10));
      expect(UnitConverter.convert(value: 1, categoryId: 'density', fromUnitId: 'gcm3', toUnitId: 'kgm3'), 1000);
      expect(UnitConverter.convert(value: 1000, categoryId: 'density', fromUnitId: 'gl', toUnitId: 'kgm3'), 1000);
    });

    test('parses Persian and Arabic-Indic decimals', () {
      expect(UnitConverter.parse('۱۲٫۵'), 12.5);
      expect(UnitConverter.parse('١٢,٥'), 12.5);
      expect(UnitConverter.parse('invalid'), isNull);
    });
    test('rejects invalid Kelvin and non-finite values', () {
      expect(() => UnitConverter.convert(value: -1, categoryId: 'temperature', fromUnitId: 'k', toUnitId: 'c'), throwsArgumentError);
      expect(() => UnitConverter.convert(value: -274, categoryId: 'temperature', fromUnitId: 'c', toUnitId: 'k'), throwsArgumentError);
      expect(() => UnitConverter.convert(value: double.infinity, categoryId: 'length', fromUnitId: 'm', toUnitId: 'km'), throwsArgumentError);
    });
  });
}
