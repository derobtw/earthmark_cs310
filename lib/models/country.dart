/// Uygulamadaki sabit ülke bilgisi (veri setinden gelir, değişmez).
class Country {
  final String code; // ISO alpha-2, örn. 'DE'
  final String name;
  final String continent;
  final String flag; // bayrak emojisi

  const Country({
    required this.code,
    required this.name,
    required this.continent,
    required this.flag,
  });

  /// JSON'dan Country üretir. Eksik ya da null alanlar uygulamayı çökertmez:
  /// isim yoksa kod, kıta yoksa 'Unknown', bayrak yoksa koddan hesaplanır.
  factory Country.fromJson(Map<String, dynamic> json) {
    final String code = (_text(json['code']) ?? '').trim().toUpperCase();
    final String? name = _text(json['name']);
    final String? continent = _text(json['continent']);
    final String? flag = _text(json['flag']);
    return Country(
      code: code,
      name: (name == null || name.trim().isEmpty) ? code : name.trim(),
      continent: (continent == null || continent.trim().isEmpty)
          ? 'Unknown'
          : continent.trim(),
      flag: (flag == null || flag.isEmpty) ? flagFromCode(code) : flag,
    );
  }

  /// JSON değeri String değilse (null ya da yanlış tip) null döner.
  /// "as String" cast'i yanlış tipte hata fırlatacağı için bunu kullanıyoruz.
  static String? _text(Object? value) => value is String ? value : null;

  Map<String, dynamic> toJson() {
    return {
      'code': code,
      'name': name,
      'continent': continent,
      'flag': flag,
    };
  }

  /// İki harfli ülke kodundan bayrak emojisi üretir ('DE' → 🇩🇪).
  /// Kod geçersizse beyaz bayrak döner.
  static String flagFromCode(String code) {
    if (code.length != 2) {
      return '🏳️';
    }
    const int base = 0x1F1E6; // 🇦
    final int first = code.codeUnitAt(0) - 65; // 'A'
    final int second = code.codeUnitAt(1) - 65;
    if (first < 0 || first > 25 || second < 0 || second > 25) {
      return '🏳️';
    }
    return String.fromCharCodes([base + first, base + second]);
  }
}
