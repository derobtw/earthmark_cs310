import 'package:flutter/foundation.dart';

import '../services/settings_service.dart';
import '../utils/continents.dart';

/// Kullanıcı ayarları (Provider ile paylaşılır).
/// Değer değişince hem ekran güncellenir hem cihaza kaydedilir.
class SettingsProvider extends ChangeNotifier {
  final SettingsService _service;

  SettingsProvider(this._service);

  String _myCountriesFilter = SettingsService.filterAll;

  /// My Countries ekranında seçili filtre: 'All', 'Been' ya da 'Wish'.
  String get myCountriesFilter => _myCountriesFilter;

  String _selectedContinent = Continents.europe;

  /// Continents ekranında seçili kıta (uygulama yeniden açılınca hatırlanır).
  String get selectedContinent => _selectedContinent;

  int _lastTab = 0;

  /// Alt menüde açık olan sekme (0 World, 1 Continents, 2 My Countries).
  /// Uygulama yeniden açılınca aynı sekmeden devam edilir.
  int get lastTab => _lastTab;

  /// Uygulama açılırken kayıtlı ayarları yükler.
  Future<void> load() async {
    try {
      _myCountriesFilter = await _service.loadMyCountriesFilter();
      _selectedContinent = await _service.loadSelectedContinent();
      _lastTab = await _service.loadLastTab();
    } catch (_) {
      // Okunamazsa varsayılan ayarlarla devam edilir.
    }
    notifyListeners();
  }

  Future<void> setMyCountriesFilter(String filter) async {
    if (filter == _myCountriesFilter) return;
    _myCountriesFilter = filter;
    notifyListeners();
    try {
      await _service.saveMyCountriesFilter(filter);
    } catch (_) {
      // Kaydedilemezse filtre sadece bu oturumda geçerli olur.
    }
  }

  Future<void> setLastTab(int tab) async {
    if (tab == _lastTab || tab < 0 || tab >= SettingsService.tabCount) return;
    _lastTab = tab;
    notifyListeners();
    try {
      await _service.saveLastTab(tab);
    } catch (_) {
      // Kaydedilemezse sekme sadece bu oturumda geçerli olur.
    }
  }

  Future<void> setSelectedContinent(String continent) async {
    if (continent == _selectedContinent) return;
    _selectedContinent = continent;
    notifyListeners();
    try {
      await _service.saveSelectedContinent(continent);
    } catch (_) {
      // Kaydedilemezse kıta sadece bu oturumda geçerli olur.
    }
  }
}
