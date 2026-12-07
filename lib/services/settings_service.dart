import 'package:shared_preferences/shared_preferences.dart';

import '../utils/continents.dart';

/// Kullanıcı ayarlarını Shared Preferences'ta saklayan servis.
/// Uygulama kapanıp açılınca ayarlar aynen geri yüklenir.
class SettingsService {
  static const String _filterKey = 'my_countries_filter';
  static const String _continentKey = 'selected_continent';

  /// My Countries filtresi için geçerli değerler.
  static const String filterAll = 'All';
  static const String filterBeen = 'Been';
  static const String filterWish = 'Wish';
  static const List<String> filters = [filterAll, filterBeen, filterWish];

  /// Kayıtlı filtreyi okur; yoksa ya da geçersizse 'All'.
  Future<String> loadMyCountriesFilter() async {
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    final String? value = prefs.getString(_filterKey);
    return filters.contains(value) ? value! : filterAll;
  }

  Future<void> saveMyCountriesFilter(String filter) async {
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    await prefs.setString(_filterKey, filter);
  }

  /// Continents ekranında en son seçilen kıta; yoksa ya da geçersizse Europe.
  Future<String> loadSelectedContinent() async {
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    final String? value = prefs.getString(_continentKey);
    return Continents.all.contains(value) ? value! : Continents.europe;
  }

  Future<void> saveSelectedContinent(String continent) async {
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    await prefs.setString(_continentKey, continent);
  }
}
