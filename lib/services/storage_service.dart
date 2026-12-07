import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../models/saved_country.dart';

/// Kullanıcının ülkelerini cihazda saklayan servis (Shared Preferences).
/// Widget'lar bu sınıfı doğrudan kullanmaz; TravelProvider üzerinden erişilir.
///
/// Her kullanıcının listesi ayrı bir anahtarda tutulur:
///   saved_countries_<userId>  →  JSON listesi
class StorageService {
  static const String _keyPrefix = 'saved_countries_';

  String _keyFor(String userId) => '$_keyPrefix$userId';

  /// Kullanıcının kayıtlı ülkelerini okur. Kayıt yoksa boş liste döner.
  /// Kayıt bozuksa FormatException fırlatır (ekranda hata durumu gösterilir).
  Future<List<SavedCountry>> loadCountries(String userId) async {
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    final String? jsonText = prefs.getString(_keyFor(userId));
    if (jsonText == null || jsonText.isEmpty) {
      return [];
    }

    final Object? decoded = jsonDecode(jsonText);
    if (decoded is! List) {
      throw const FormatException('Saved countries are not a list.');
    }

    final List<SavedCountry> result = [];
    for (final item in decoded) {
      if (item is Map<String, dynamic>) {
        final SavedCountry? saved = SavedCountry.fromJson(item);
        if (saved != null) {
          result.add(saved);
        }
      }
    }
    return result;
  }

  /// Bütün listeyi JSON olarak kaydeder.
  Future<void> saveCountries(String userId, List<SavedCountry> countries) async {
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    final String jsonText =
        jsonEncode(countries.map((saved) => saved.toJson()).toList());
    final bool ok = await prefs.setString(_keyFor(userId), jsonText);
    if (!ok) {
      throw Exception('Could not write to device storage.');
    }
  }
}
