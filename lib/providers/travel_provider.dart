import 'package:flutter/foundation.dart';

import '../models/country.dart';
import '../models/saved_country.dart';
import '../services/storage_service.dart';
import '../utils/country_status.dart';

/// Kullanıcının ülkelerini tutan ortak durum (Provider ile paylaşılır).
///
/// Ekranlar veriyi buradan okur (`context.watch<TravelProvider>()`) ve
/// değişiklikleri buradan yapar (`context.read<TravelProvider>()`). Her
/// değişiklikten sonra notifyListeners() çağrılır; bu provider'ı dinleyen
/// bütün ekranlar (harita, istatistikler, liste) kendiliğinden güncellenir.
/// Kalıcı kayıt StorageService üzerinden Hive veritabanına yapılır; her
/// değişiklikte sadece değişen ülkenin kaydı yazılır ya da silinir.
class TravelProvider extends ChangeNotifier {
  /// Giriş sistemi eklenene kadar bütün veriler bu kullanıcıya kaydedilir.
  static const String localUserId = 'local';

  final StorageService _storage;

  TravelProvider(this._storage);

  String? _userId;
  bool _isLoading = false;
  String? _errorMessage;
  List<SavedCountry> _saved = [];

  String? get userId => _userId;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  bool get hasError => _errorMessage != null;

  List<SavedCountry> get savedCountries => List.unmodifiable(_saved);

  int get totalCount => _saved.length;

  int get beenCount =>
      _saved.where((saved) => saved.status == CountryStatus.been).length;

  int get wishCount =>
      _saved.where((saved) => saved.status == CountryStatus.wish).length;

  /// Gidilen ülkelerin, uygulamadaki toplam ülke sayısına oranı (%).
  double worldPercent(int totalCountries) {
    if (totalCountries == 0) return 0;
    return beenCount / totalCountries * 100;
  }

  /// Bir kıtada gidilen (Been) ülke sayısı. Home'daki kıta ilerlemesi
  /// bu sayıyı kıtadaki toplam ülke sayısına böler.
  int beenCountIn(String continent) => _saved
      .where((saved) => saved.isBeen && saved.country.continent == continent)
      .length;

  SavedCountry? findSaved(String code) {
    for (final saved in _saved) {
      if (saved.country.code == code) {
        return saved;
      }
    }
    return null;
  }

  /// Ülkenin mevcut durumu; kayıtlı değilse null.
  String? statusOf(String code) => findSaved(code)?.status;

  // ---------------------------------------------------------------- okuma

  /// Kullanıcının kayıtlarını cihazdan yükler. Yüklenirken isLoading true,
  /// hata olursa errorMessage dolu olur; ekranlar buna göre durum gösterir.
  Future<void> loadForUser(String userId) async {
    _userId = userId;
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final List<SavedCountry> loaded = await _storage.loadCountries(userId);
      if (_userId != userId) return; // bu arada kullanıcı değiştiyse
      _saved = loaded;
    } catch (_) {
      _saved = [];
      _errorMessage = 'Your countries could not be loaded.';
    }
    _isLoading = false;
    notifyListeners();
  }

  /// Hata durumundaki "Try again" butonu.
  Future<void> retry() async {
    final String? id = _userId;
    if (id != null) {
      await loadForUser(id);
    }
  }

  // --------------------------------------------------- ekleme / güncelleme

  /// Ülkeyi kaydeder. Ülke zaten kayıtlıysa durumu değiştirilir, böylece bir
  /// ülke iki listede birden olamaz. Önceki durumu döndürür (yeni ise null).
  /// Cihaza yazılamazsa hata fırlatır (ekran SnackBar ile gösterir).
  Future<String?> saveCountry(Country country, String status) async {
    final SavedCountry? existing = findSaved(country.code);
    String? previousStatus;
    final SavedCountry saved;
    if (existing == null) {
      saved = SavedCountry(country: country, status: status);
      _saved.add(saved);
    } else {
      previousStatus = existing.status;
      existing.status = status;
      saved = existing;
    }
    notifyListeners();
    await _storage.putCountry(_requireUser(), saved);
    return previousStatus;
  }

  /// Notu günceller (en fazla 200 karakter, sınırı not editörü koyar).
  Future<void> updateNote(String code, String note) async {
    final SavedCountry? saved = findSaved(code);
    if (saved == null) return;
    saved.note = note;
    saved.noteUpdatedAt = DateTime.now();
    notifyListeners();
    await _storage.putCountry(_requireUser(), saved);
  }

  /// Ziyaret tarihini kaydeder; null verilirse tarih silinir.
  Future<void> updateVisitDate(String code, DateTime? date) async {
    final SavedCountry? saved = findSaved(code);
    if (saved == null) return;
    saved.visitedOn = date;
    notifyListeners();
    await _storage.putCountry(_requireUser(), saved);
  }

  // ---------------------------------------------------------------- silme

  /// Ülkeyi listeden çıkarır; durumu ve notu birlikte silinir.
  Future<void> removeCountry(String code) async {
    _saved.removeWhere((saved) => saved.country.code == code);
    notifyListeners();
    await _storage.deleteCountry(_requireUser(), code);
  }

  /// Kayıtların ait olduğu kullanıcı; henüz yüklenmediyse hata fırlatır.
  String _requireUser() {
    final String? id = _userId;
    if (id == null) {
      throw StateError('No user is loaded.');
    }
    return id;
  }
}
