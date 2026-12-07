import 'dart:convert';

import 'package:flutter/services.dart';

import '../models/country.dart';
import '../utils/search_utils.dart';

/// Uygulamanın ülke veri setini (195 ülke) JSON dosyasından okur:
/// assets/data/countries.json → jsonDecode → Country.fromJson.
/// Widget'lar bu sınıfı doğrudan kullanmaz; CountryProvider üzerinden erişilir.
class CountryRepository {
  static const String assetPath = 'assets/data/countries.json';

  /// Ülkeleri yükler ve isme göre sıralar. Hatalı kayıtlar (kodu olmayan)
  /// atlanır; dosya okunamazsa ya da JSON bozuksa hata fırlatılır.
  Future<List<Country>> loadCountries() async {
    final String jsonText = await rootBundle.loadString(assetPath);
    final Object? decoded = jsonDecode(jsonText);
    if (decoded is! List) {
      throw const FormatException('countries.json must contain a list.');
    }

    final List<Country> countries = [];
    for (final item in decoded) {
      if (item is Map<String, dynamic>) {
        final Country country = Country.fromJson(item);
        if (country.code.length == 2) {
          countries.add(country);
        }
      }
    }

    // "Türkiye" gibi özel harfli isimler de doğru yerde dursun.
    countries.sort(
      (a, b) =>
          SearchUtils.normalize(a.name).compareTo(SearchUtils.normalize(b.name)),
    );
    return countries;
  }
}
