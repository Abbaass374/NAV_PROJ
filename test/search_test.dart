import 'package:campus_nav/core/arabic_normalize.dart';
import 'package:campus_nav/features/campus/campus_data.dart';
import 'package:campus_nav/features/campus/campus_providers.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('normalizeForSearch', () {
    test('unifies alef, taa marbuta and alef maqsura', () {
      expect(normalizeForSearch('أحمد'), normalizeForSearch('احمد'));
      expect(normalizeForSearch('مكتبة'), normalizeForSearch('مكتبه'));
      expect(normalizeForSearch('مبنى'), normalizeForSearch('مبني'));
    });

    test('drops diacritics and the definite article', () {
      expect(normalizeForSearch('المَكْتَبَة'), normalizeForSearch('مكتبه'));
    });

    test('lower-cases Latin text', () {
      expect(normalizeForSearch('  Main LIBRARY '), 'main library');
    });
  });

  group('searchPlaces', () {
    const places = CampusData.places;
    List<String> codes(String q) =>
        searchPlaces(places, q).map((p) => p.code).toList();

    test('matches English and Arabic names', () {
      expect(codes('library'), contains('LIB'));
      expect(codes('المكتبة'), contains('LIB'));
      expect(codes('red hall'), ['RED']);
      expect(codes('القاعة الحمراء'), ['RED']);
      expect(codes('hall'), containsAll(['RED', 'GREEN', 'YELLOW']));
      expect(codes('b10'), ['B10']);
    });

    test('empty query returns everything', () {
      expect(searchPlaces(places, '').length, places.length);
    });

    test('no match returns nothing', () {
      expect(codes('swimming pool'), isEmpty);
    });
  });
}
