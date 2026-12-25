// Earthmark için basit testler: modeller, JSON dönüşümü, arama ve veri mantığı.
// Çalıştırmak için: flutter test
import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:hive/hive.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:earthmark/models/country.dart';
import 'package:earthmark/models/saved_country.dart';
import 'package:earthmark/providers/travel_provider.dart';
import 'package:earthmark/services/country_repository.dart';
import 'package:earthmark/services/settings_service.dart';
import 'package:earthmark/services/storage_service.dart';
import 'package:earthmark/utils/country_status.dart';
import 'package:earthmark/utils/search_utils.dart';

const Country spain =
    Country(code: 'ES', name: 'Spain', continent: 'Europe', flag: '🇪🇸');
const Country japan =
    Country(code: 'JP', name: 'Japan', continent: 'Asia', flag: '🇯🇵');

void main() {
  // Her test boş bir Hive veritabanıyla (geçici klasörde) başlar.
  setUp(() async {
    final Directory dir = await Directory.systemTemp.createTemp('earthmark_');
    Hive.init(dir.path);
  });

  tearDown(() async {
    await Hive.deleteFromDisk();
  });

  test('Country JSON with missing fields does not crash', () {
    final Country country = Country.fromJson({'code': 'de'});
    expect(country.code, 'DE');
    expect(country.name, 'DE');
    expect(country.continent, 'Unknown');
    expect(country.flag, '🇩🇪');
  });

  test('Country JSON with wrong types does not crash', () {
    final Country c = Country.fromJson({'code': 'fr', 'name': 42, 'continent': null});
    expect(c.code, 'FR');
    expect(c.name, 'FR');
    expect(c.continent, 'Unknown');
  });

  test('SavedCountry survives a JSON round trip', () {
    final SavedCountry original =
        SavedCountry(country: spain, status: CountryStatus.been, note: 'Tapas');
    final SavedCountry? copy = SavedCountry.fromJson(original.toJson());
    expect(copy?.country.code, 'ES');
    expect(copy?.status, CountryStatus.been);
    expect(copy?.note, 'Tapas');
  });

  test('SavedCountry without a country is skipped', () {
    expect(SavedCountry.fromJson({'status': 'Been'}), isNull);
  });

  test('Search matches the start of a word and special letters', () {
    expect(SearchUtils.matchesCountryName('Germany', 'ge'), isTrue);
    expect(SearchUtils.matchesCountryName('Algeria', 'ge'), isFalse);
    expect(SearchUtils.matchesCountryName('South Korea', 'kor'), isTrue);
    expect(SearchUtils.matchesCountryName('Türkiye', 'turkiye'), isTrue);
  });

  test('A country is never in both lists', () async {
    SharedPreferences.setMockInitialValues({});
    final TravelProvider travel = TravelProvider(StorageService());
    await travel.loadForUser('test-user');

    await travel.saveCountry(spain, CountryStatus.wish);
    await travel.saveCountry(spain, CountryStatus.been);

    expect(travel.totalCount, 1);
    expect(travel.beenCount, 1);
    expect(travel.wishCount, 0);
  });

  test('Saved countries are still there after reloading', () async {
    SharedPreferences.setMockInitialValues({});
    final TravelProvider first = TravelProvider(StorageService());
    await first.loadForUser('test-user');
    await first.saveCountry(japan, CountryStatus.been);
    await first.updateNote('JP', 'Cherry blossoms!');

    final TravelProvider second = TravelProvider(StorageService());
    await second.loadForUser('test-user');
    expect(second.totalCount, 1);
    expect(second.findSaved('JP')?.note, 'Cherry blossoms!');

    await second.removeCountry('JP');
    final TravelProvider third = TravelProvider(StorageService());
    await third.loadForUser('test-user');
    expect(third.totalCount, 0);
  });

  test('countries.json has 195 valid countries', () async {
    TestWidgetsFlutterBinding.ensureInitialized();
    final List<Country> countries = await CountryRepository().loadCountries();
    expect(countries.length, 195);
    expect(countries.any((c) => c.code == 'TR' && c.name == 'Türkiye'), isTrue);
    expect(countries.every((c) => c.flag.isNotEmpty), isTrue);
  });

  test('Selected continent is remembered with SharedPreferences', () async {
    SharedPreferences.setMockInitialValues({});
    final SettingsService service = SettingsService();
    expect(await service.loadSelectedContinent(), 'Europe');
    await service.saveSelectedContinent('Asia');
    expect(await SettingsService().loadSelectedContinent(), 'Asia');
  });

  test('Visit date is saved in JSON and read back', () {
    final SavedCountry saved = SavedCountry(
      country: spain,
      status: CountryStatus.been,
      visitedOn: DateTime(2024, 7, 15),
    );
    final SavedCountry? back = SavedCountry.fromJson(saved.toJson());
    expect(back?.visitedOn, DateTime(2024, 7, 15));
    expect(SavedCountry.fromJson({'country': spain.toJson()})?.visitedOn, isNull);
  });

  // ------------------------------------------------ Hive veritabanı (Step 5)

  test('Broken saved records are skipped instead of crashing', () async {
    SharedPreferences.setMockInitialValues({});
    final Box<String> box = await Hive.openBox<String>('saved_countries_test-user');
    await box.put('ES', jsonEncode(SavedCountry(country: spain, status: CountryStatus.been).toJson()));
    await box.put('XX', 'this is not json');
    await box.put('YY', jsonEncode({'status': 'Been'})); // ülkesi yok

    final TravelProvider travel = TravelProvider(StorageService());
    await travel.loadForUser('test-user');

    expect(travel.hasError, isFalse);
    expect(travel.totalCount, 1);
    expect(travel.findSaved('ES'), isNotNull);
    expect(box.containsKey('XX'), isFalse); // bozuk kayıt temizlendi
  });

  test('Step 3 data in SharedPreferences is moved into Hive', () async {
    final String oldList = jsonEncode([
      SavedCountry(country: japan, status: CountryStatus.wish, note: 'Kyoto').toJson(),
    ]);
    SharedPreferences.setMockInitialValues({'saved_countries_test-user': oldList});

    final TravelProvider travel = TravelProvider(StorageService());
    await travel.loadForUser('test-user');

    expect(travel.totalCount, 1);
    expect(travel.findSaved('JP')?.note, 'Kyoto');
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    expect(prefs.getString('saved_countries_test-user'), isNull);
  });

  test('Each change writes only its own record to Hive', () async {
    SharedPreferences.setMockInitialValues({});
    final TravelProvider travel = TravelProvider(StorageService());
    await travel.loadForUser('test-user');
    await travel.saveCountry(spain, CountryStatus.been);
    await travel.saveCountry(japan, CountryStatus.wish);
    await travel.updateVisitDate('ES', DateTime(2025, 5, 1));
    await travel.removeCountry('JP');

    final Box<String> box = Hive.box<String>('saved_countries_test-user');
    expect(box.keys.toList(), ['ES']);
    final SavedCountry? stored =
        SavedCountry.fromJson(jsonDecode(box.get('ES')!) as Map<String, dynamic>);
    expect(stored?.visitedOn, DateTime(2025, 5, 1));
  });
}
