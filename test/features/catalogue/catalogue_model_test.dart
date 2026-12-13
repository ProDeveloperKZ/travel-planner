import 'package:flutter_test/flutter_test.dart';
import 'package:travel_planner/core/api/api_exception.dart';
import 'package:travel_planner/features/catalogue/catalogue_model.dart';
import 'package:travel_planner/features/catalogue/fake_country_repository.dart';

void main() {
  group('CatalogueModel', () {
    test('loads seed countries and supports region filtering', () async {
      final model = CatalogueModel(FakeCountryRepository());
      await model.load();
      expect(model.loading, isFalse);
      expect(model.error, isNull);
      expect(model.items.length, FakeCountryRepository.seedCountries.length);

      await model.setRegion('Europe');
      expect(model.items.every((c) => c.region == 'Europe'), isTrue);
    });

    test('captures NoConnectionException when repository fails', () async {
      final model = CatalogueModel(FakeCountryRepository(fail: true));
      await model.load();
      expect(model.loading, isFalse);
      expect(model.error, isA<NoConnectionException>());
      expect(model.items, isEmpty);
    });
  });
}
