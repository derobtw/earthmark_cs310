import '../utils/country_status.dart';
import 'country.dart';

/// Kullanıcının kaydettiği bir ülke: hangi ülke, durumu (Been/Wish) ve notu.
class SavedCountry {
  final Country country;
  String status; // CountryStatus.been veya CountryStatus.wish
  String note; // sadece Been ülkelerde gösterilir (Screen 4)
  DateTime? noteUpdatedAt;
  DateTime? visitedOn; // ziyaret tarihi (sadece Been ülkelerde, isteğe bağlı)
  final DateTime addedAt;

  SavedCountry({
    required this.country,
    required this.status,
    this.note = '',
    this.noteUpdatedAt,
    this.visitedOn,
    DateTime? addedAt,
  }) : addedAt = addedAt ?? DateTime.now();

  bool get isBeen => status == CountryStatus.been;

  /// JSON'dan SavedCountry üretir. Ülke kodu yoksa null döner (o kayıt
  /// atlanır); diğer eksik alanlar için varsayılan değer kullanılır.
  static SavedCountry? fromJson(Map<String, dynamic> json) {
    final Object? countryJson = json['country'];
    if (countryJson is! Map<String, dynamic>) {
      return null;
    }
    final Country country = Country.fromJson(countryJson);
    if (country.code.isEmpty) {
      return null;
    }
    final String? status = _text(json['status']);
    final String? noteUpdatedAt = _text(json['noteUpdatedAt']);
    final String? addedAt = _text(json['addedAt']);
    final String? visitedOn = _text(json['visitedOn']);
    return SavedCountry(
      country: country,
      status: status == CountryStatus.been ? CountryStatus.been : CountryStatus.wish,
      note: _text(json['note']) ?? '',
      noteUpdatedAt:
          noteUpdatedAt == null ? null : DateTime.tryParse(noteUpdatedAt),
      visitedOn: visitedOn == null ? null : DateTime.tryParse(visitedOn),
      addedAt: addedAt == null ? null : DateTime.tryParse(addedAt),
    );
  }

  /// JSON değeri String değilse (null ya da yanlış tip) null döner.
  /// "as String" cast'i yanlış tipte hata fırlatacağı için bunu kullanıyoruz.
  static String? _text(Object? value) => value is String ? value : null;

  Map<String, dynamic> toJson() {
    return {
      'country': country.toJson(),
      'status': status,
      'note': note,
      'noteUpdatedAt': noteUpdatedAt?.toIso8601String(),
      'visitedOn': visitedOn?.toIso8601String(),
      'addedAt': addedAt.toIso8601String(),
    };
  }
}
