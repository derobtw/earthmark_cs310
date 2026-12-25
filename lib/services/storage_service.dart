import 'dart:convert';

import 'package:hive/hive.dart';
import 'package:shared_preferences/shared_preferences.dart';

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

  /// Step 3'te liste Shared Preferences'ta bu anahtarla duruyordu.
  /// İlk açılışta oradan Hive'a taşınır, sonra silinir.
  static const String _oldPrefsPrefix = 'saved_countries_';

  String _boxNameFor(String userId) => '$_boxPrefix$userId';

  /// Kullanıcının kutusunu açar (zaten açıksa onu döndürür).
  /// Kutu dosyası okunamayacak kadar bozuksa silinir ve boş kutu açılır;
  /// böylece uygulama çökmeden boş liste gösterir.
  Future<Box<String>> _openBox(String userId) async {
    final String name = _boxNameFor(userId);
    if (Hive.isBoxOpen(name)) {
      return Hive.box<String>(name);
    }
    try {
      return await Hive.openBox<String>(name);
    } catch (_) {
      await Hive.deleteBoxFromDisk(name);
      return Hive.openBox<String>(name);
    }
  }

  /// Kullanıcının kayıtlı ülkelerini okur. Kayıt yoksa boş liste döner.
  /// Bozuk ya da eksik kayıtlar atlanır ve veritabanından temizlenir.
  Future<List<SavedCountry>> loadCountries(String userId) async {
    final Box<String> box = await _openBox(userId);
    if (box.isEmpty) {
      await _moveOldPrefsData(userId, box);
    }

    final List<SavedCountry> result = [];
    final List<dynamic> badKeys = [];
    for (final dynamic key in box.keys) {
      final SavedCountry? saved = _parse(box.get(key));
      if (saved == null) {
        badKeys.add(key);
      } else {
        result.add(saved);
      }
    }
    if (badKeys.isNotEmpty) {
      await box.deleteAll(badKeys);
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

  /// Tek bir kaydın JSON metnini modele çevirir; bozuksa null döner.
  SavedCountry? _parse(String? jsonText) {
    if (jsonText == null || jsonText.isEmpty) return null;
    try {
      final Object? decoded = jsonDecode(jsonText);
      if (decoded is Map<String, dynamic>) {
        return SavedCountry.fromJson(decoded);
      }
    } on FormatException {
      return null;
    }
    return null;
  }

  /// Step 3 sürümünden kalan Shared Preferences listesini Hive'a taşır.
  /// Eski veri bozuksa sessizce atlanır; taşıma bitince eski anahtar silinir.
  Future<void> _moveOldPrefsData(String userId, Box<String> box) async {
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    final String oldKey = '$_oldPrefsPrefix$userId';
    final String? jsonText = prefs.getString(oldKey);
    if (jsonText == null) return;

    try {
      final Object? decoded = jsonDecode(jsonText);
      if (decoded is List) {
        for (final item in decoded) {
          if (item is Map<String, dynamic>) {
            final SavedCountry? saved = SavedCountry.fromJson(item);
            if (saved != null) {
              await box.put(saved.country.code, jsonEncode(saved.toJson()));
            }
          }
        }
      }
    } on FormatException {
      // Eski kayıt okunamıyor: taşınacak bir şey yok.
    }
    await prefs.remove(oldKey);
  }
}
