import 'dart:convert';

import 'package:hive/hive.dart';

import '../models/saved_country.dart';

/// Kullanıcının ülkelerini cihazdaki Hive veritabanında saklayan servis.
/// Widget'lar bu sınıfı doğrudan kullanmaz; TravelProvider üzerinden erişilir.
///
/// Her kullanıcının ülkeleri ayrı bir Hive kutusunda (box) durur:
///   box adı: `saved_countries_<userId>`
///   anahtar: ülke kodu ('TR'), değer: o ülkenin JSON metni
/// Bir ülke eklenince, değişince ya da silinince sadece o kayıt yazılır;
/// bütün liste baştan yazılmaz.
///
/// Not: Hive, main() içinde Hive.initFlutter() ile başlatılır
/// (testlerde Hive.init(geçici klasör)).
class StorageService {
  static const String _boxPrefix = 'saved_countries_';

  String _boxNameFor(String userId) => '$_boxPrefix$userId';

  /// Kullanıcının kutusunu açar (zaten açıksa onu döndürür).
  Future<Box<String>> _openBox(String userId) async {
    final String name = _boxNameFor(userId);
    if (Hive.isBoxOpen(name)) {
      return Hive.box<String>(name);
    }
    return Hive.openBox<String>(name);
  }

  /// Kullanıcının kayıtlı ülkelerini okur. Kayıt yoksa boş liste döner.
  Future<List<SavedCountry>> loadCountries(String userId) async {
    final Box<String> box = await _openBox(userId);
    final List<SavedCountry> result = [];
    for (final String jsonText in box.values) {
      final Object? decoded = jsonDecode(jsonText);
      if (decoded is Map<String, dynamic>) {
        final SavedCountry? saved = SavedCountry.fromJson(decoded);
        if (saved != null) {
          result.add(saved);
        }
      }
    }
    // Eklenme sırasına göre (Hive anahtarları alfabetik tutar).
    result.sort((a, b) => a.addedAt.compareTo(b.addedAt));
    return result;
  }

  /// Bir ülkeyi ekler ya da günceller (CREATE / UPDATE).
  Future<void> putCountry(String userId, SavedCountry saved) async {
    final Box<String> box = await _openBox(userId);
    await box.put(saved.country.code, jsonEncode(saved.toJson()));
  }

  /// Bir ülkeyi siler (DELETE).
  Future<void> deleteCountry(String userId, String code) async {
    final Box<String> box = await _openBox(userId);
    await box.delete(code);
  }
}
