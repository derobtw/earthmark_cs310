// Widget testleri: kullanıcının ekranda gördüğü mesajlar.
// Çalıştırmak için: flutter test
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:earthmark/providers/country_provider.dart';
import 'package:earthmark/providers/travel_provider.dart';
import 'package:earthmark/screens/country_selection_screen.dart';
import 'package:earthmark/screens/my_countries_screen.dart';

import 'test_helpers.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  testWidgets('My Countries shows the empty message when nothing is saved',
      (tester) async {
    final TravelProvider travel = TravelProvider(FakeStorageService());
    await tester.runAsync(() => travel.loadForUser('test-user'));

    await tester.pumpWidget(
      wrapWithProviders(
        MyCountriesScreen(onTabSelected: (_) {}),
        travel: travel,
      ),
    );
    await tester.pump();

    expect(find.textContaining('No countries yet'), findsOneWidget);
  });

  testWidgets('Add Country shows errors when Save is tapped with an empty form',
      (tester) async {
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 3.0;
    addTearDown(tester.view.reset);

    final TravelProvider travel = TravelProvider(FakeStorageService());
    final CountryProvider countries =
        CountryProvider(FakeCountryRepository(const [testSpain, testJapan]));
    await tester.runAsync(() async {
      await travel.loadForUser('test-user');
      await countries.load();
    });

    await tester.pumpWidget(
      wrapWithProviders(
        CountrySelectionScreen(onTabSelected: (_) {}),
        travel: travel,
        countries: countries,
      ),
    );
    await tester.pump();

    await tester.ensureVisible(find.text('Save Country'));
    await tester.tap(find.text('Save Country'));
    await tester.pump();

    expect(find.text('Please choose a country.'), findsOneWidget);
    expect(find.text('Please choose a travel status.'), findsOneWidget);
    expect(travel.totalCount, 0); // hiçbir şey kaydedilmedi
  });
}
