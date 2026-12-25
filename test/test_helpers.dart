// Widget testleri için sahte (fake) servisler ve ortak yardımcılar.
// Testler internete, gerçek veritabanına ya da asset dosyalarına bağlı
// kalmasın diye StorageService ve CountryRepository'nin sahteleri kullanılır.
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'package:earthmark/models/country.dart';
import 'package:earthmark/models/saved_country.dart';
import 'package:earthmark/providers/country_provider.dart';
import 'package:earthmark/providers/settings_provider.dart';
import 'package:earthmark/providers/travel_provider.dart';
import 'package:earthmark/services/country_repository.dart';
import 'package:earthmark/services/settings_service.dart';
import 'package:earthmark/services/storage_service.dart';
import 'package:earthmark/utils/app_theme.dart';

const Country testSpain =
    Country(code: 'ES', name: 'Spain', continent: 'Europe', flag: '🇪🇸');
const Country testJapan =
    Country(code: 'JP', name: 'Japan', continent: 'Asia', flag: '🇯🇵');

/// Hive yerine bellekte çalışan sahte kayıt servisi.
class FakeStorageService extends StorageService {
  FakeStorageService([List<SavedCountry> initial = const []])
      : _items = List.of(initial);

  final List<SavedCountry> _items;

  @override
  Future<List<SavedCountry>> loadCountries(String userId) async =>
      List.of(_items);

  @override
  Future<void> putCountry(String userId, SavedCountry saved) async {
    _items.removeWhere((item) => item.country.code == saved.country.code);
    _items.add(saved);
  }

  @override
  Future<void> deleteCountry(String userId, String code) async {
    _items.removeWhere((item) => item.country.code == code);
  }
}

/// countries.json yerine verilen küçük listeyi döndüren sahte veri seti.
class FakeCountryRepository extends CountryRepository {
  FakeCountryRepository(this.countries);

  final List<Country> countries;

  @override
  Future<List<Country>> loadCountries() async => countries;
}

/// Test edilen ekranı uygulamadaki gibi Provider'lar ve tema ile sarar.
Widget wrapWithProviders(
  Widget child, {
  required TravelProvider travel,
  CountryProvider? countries,
}) {
  return MultiProvider(
    providers: [
      ChangeNotifierProvider<TravelProvider>.value(value: travel),
      ChangeNotifierProvider<CountryProvider>.value(
        value: countries ?? CountryProvider(FakeCountryRepository(const [])),
      ),
      ChangeNotifierProvider<SettingsProvider>(
        create: (_) => SettingsProvider(SettingsService()),
      ),
    ],
    child: MaterialApp(theme: AppTheme.light, home: child),
  );
}
