// Kıta ilerlemesi ve Home ekranı testleri.
// Çalıştırmak için: flutter test
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:earthmark/models/saved_country.dart';
import 'package:earthmark/providers/country_provider.dart';
import 'package:earthmark/providers/travel_provider.dart';
import 'package:earthmark/screens/home_screen.dart';
import 'package:earthmark/utils/continents.dart';
import 'package:earthmark/utils/country_status.dart';

import 'test_helpers.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  test('Only Been countries count for continent progress', () async {
    final TravelProvider travel = TravelProvider(FakeStorageService());
    await travel.loadForUser('test-user');
    await travel.saveCountry(testSpain, CountryStatus.been);
    await travel.saveCountry(testJapan, CountryStatus.wish);

    expect(travel.beenCountIn('Europe'), 1);
    expect(travel.beenCountIn('Asia'), 0); // Wish sayılmaz
    expect(travel.worldPercent(195), closeTo(0.51, 0.01));
  });

  test('CountryProvider groups the data set by continent', () async {
    final CountryProvider countries =
        CountryProvider(FakeCountryRepository(const [testSpain, testJapan]));
    await countries.load();

    expect(countries.isLoading, isFalse);
    expect(countries.hasError, isFalse);
    expect(countries.totalCount, 2);
    expect(countries.countriesIn('Europe').map((c) => c.code), ['ES']);
    expect(countries.countriesIn('Oceania'), isEmpty);
  });

  testWidgets('Home shows a progress bar for every continent', (tester) async {
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 3.0;
    addTearDown(tester.view.reset);

    final TravelProvider travel = TravelProvider(
      FakeStorageService([
        SavedCountry(country: testSpain, status: CountryStatus.been),
      ]),
    );
    final CountryProvider countries =
        CountryProvider(FakeCountryRepository(const [testSpain, testJapan]));
    await tester.runAsync(() async {
      await travel.loadForUser('test-user');
      await countries.load();
    });

    await tester.pumpWidget(
      wrapWithProviders(
        HomeScreen(onTabSelected: (_) {}),
        travel: travel,
        countries: countries,
      ),
    );
    await tester.pump();

    expect(find.text('Progress by continent'), findsOneWidget);
    expect(
      find.byType(LinearProgressIndicator),
      findsNWidgets(Continents.all.length),
    );
    expect(find.text('1 / 1'), findsOneWidget); // Europe: Spain
    expect(find.text('0 / 1'), findsOneWidget); // Asia: Japan kayıtlı değil
  });
}
