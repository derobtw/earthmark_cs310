import 'package:flutter/foundation.dart';

import '../models/country.dart';
import '../services/country_repository.dart';

/// Ülke veri seti (195 ülke), Provider ile bütün ekranlara verilir.
/// Add Country listesi, istatistikler ve kıta ekranı buradan okur.
class CountryProvider extends ChangeNotifier {
  final CountryRepository _repository;

  CountryProvider(this._repository);

  bool _isLoading = false;
  String? _errorMessage;
  List<Country> _countries = [];

  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  bool get hasError => _errorMessage != null;

  List<Country> get countries => List.unmodifiable(_countries);

  /// Veri setindeki ülke sayısı ("World Explored" yüzdesinin paydası).
  int get totalCount => _countries.length;

  Future<void> load() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();
    try {
      _countries = await _repository.loadCountries();
    } catch (error) {
      debugPrint('Could not load countries.json: $error');
      _countries = [];
      _errorMessage = 'The country list could not be loaded.';
    }
    _isLoading = false;
    notifyListeners();
  }

  Country? findByCode(String code) {
    for (final country in _countries) {
      if (country.code == code) {
        return country;
      }
    }
    return null;
  }

  /// Bir kıtadaki ülkeler (isim sırasıyla).
  List<Country> countriesIn(String continent) {
    return _countries.where((country) => country.continent == continent).toList();
  }
}
