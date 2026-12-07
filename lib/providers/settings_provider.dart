import 'package:flutter/foundation.dart';

import '../services/settings_service.dart';

/// Kullanıcı ayarları (Provider ile paylaşılır).
/// Değer değişince hem ekran güncellenir hem cihaza kaydedilir.
class SettingsProvider extends ChangeNotifier {
  final SettingsService _service;

  SettingsProvider(this._service);

  String _myCountriesFilter = SettingsService.filterAll;

  /// My Countries ekranında seçili filtre: 'All', 'Been' ya da 'Wish'.
  String get myCountriesFilter => _myCountriesFilter;

  /// Uygulama açılırken kayıtlı ayarları yükler.
  Future<void> load() async {
    try {
      _myCountriesFilter = await _service.loadMyCountriesFilter();
    } catch (error) {
      debugPrint('Could not load settings: $error');
    }
    notifyListeners();
  }

  Future<void> setMyCountriesFilter(String filter) async {
    if (filter == _myCountriesFilter) return;
    _myCountriesFilter = filter;
    notifyListeners();
    try {
      await _service.saveMyCountriesFilter(filter);
    } catch (error) {
      debugPrint('Could not save the filter: $error');
    }
  }
}
