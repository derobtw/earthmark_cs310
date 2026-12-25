import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/country.dart';
import '../models/saved_country.dart';
import '../providers/country_provider.dart';
import '../providers/settings_provider.dart';
import '../providers/travel_provider.dart';
import '../navigation/app_navigator.dart';
import '../utils/app_theme.dart';
import '../utils/continents.dart';
import '../utils/country_status.dart';
import '../widgets/map_legend.dart';
import '../widgets/state_views.dart';
import '../widgets/travel_map.dart';

/// SCREEN 3 · Continent Map
/// Bir kıtayı seçip haritada o kıtaya odaklanma. Renkler ve veri dünya
/// haritasıyla aynı. Seçili kıta Shared Preferences'ta saklanır.
/// Haritanın altında o kıtanın ülkeleri listelenir: kayıtlı ülkeye dokununca
/// Details açılır, kayıtlı olmayana dokununca hızlıca Been / Wish eklenir.
/// Alt menü MainShell'de.
class ContinentMapScreen extends StatefulWidget {
  final void Function(int tabIndex) onTabSelected;

  const ContinentMapScreen({super.key, required this.onTabSelected});

  @override
  State<ContinentMapScreen> createState() => _ContinentMapScreenState();
}

class _ContinentMapScreenState extends State<ContinentMapScreen> {
  // Hızlı ekleme menüsü açıkken ya da kayıt sürerken true. Listeye art arda
  // dokununca aynı menünün iki kez açılmasını engeller.
  bool _isQuickAdding = false;

  void _openAddCountry() {
    AppNavigator.openAddCountry(
      context,
      onTabSelected: widget.onTabSelected,
    );
  }

  void _openDetails(SavedCountry saved) {
    AppNavigator.openCountryDetails(
      context,
      savedCountry: saved,
      onTabSelected: widget.onTabSelected,
    );
  }

  /// Kayıtlı olmayan ülke: alttan açılan menüden Been ya da Wish seçilir,
  /// TravelProvider'a kaydedilir (CREATE) ve sonuç SnackBar ile gösterilir.
  Future<void> _quickAdd(Country country) async {
    if (_isQuickAdding) return;
    _isQuickAdding = true;
    try {
      await _showQuickAddSheet(country);
    } finally {
      _isQuickAdding = false;
    }
  }

  Future<void> _showQuickAddSheet(Country country) async {
    final String? status = await showModalBottomSheet<String>(
      context: context,
      showDragHandle: true,
      builder: (sheetContext) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Padding(
              // Uzun ülke isimleri kenara yapışmasın, ortalı alt satıra geçsin.
              padding: const EdgeInsets.fromLTRB(20, 0, 20, 8),
              child: Text(
                '${country.flag}  Add ${country.name}',
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 17,
                  fontWeight: FontWeight.bold,
                  color: AppColors.textDark,
                ),
              ),
            ),
            ListTile(
              leading: const Icon(Icons.check_circle, color: AppColors.been),
              title: const Text('Been'),
              subtitle: const Text('I have visited this country'),
              onTap: () => Navigator.pop(sheetContext, CountryStatus.been),
            ),
            ListTile(
              leading: const Icon(Icons.star, color: AppColors.wish),
              title: const Text('Wish'),
              subtitle: const Text('I want to visit this country'),
              onTap: () => Navigator.pop(sheetContext, CountryStatus.wish),
            ),
            const SizedBox(height: 8),
          ],
        ),
      ),
    );
    if (status == null || !mounted) return;

    final ScaffoldMessengerState messenger = ScaffoldMessenger.of(context);
    try {
      await context.read<TravelProvider>().saveCountry(country, status);
      messenger.showSnackBar(
        SnackBar(content: Text('${country.name} was added to $status.')),
      );
    } catch (error) {
      messenger.showSnackBar(
        SnackBar(
          content: Text('Could not save ${country.name}. Please try again.'),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final TravelProvider travel = context.watch<TravelProvider>();
    final CountryProvider countryData = context.watch<CountryProvider>();
    final String continent = context.watch<SettingsProvider>().selectedContinent;
    final List<Country> countries = countryData.countriesIn(continent);

    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // 1 · Başlık ve + butonu (Screen 2'yi açar)
              Row(
                children: [
                  const Expanded(
                    child: Text(
                      'Continents',
                      style: TextStyle(
                        fontSize: 26,
                        fontWeight: FontWeight.bold,
                        color: AppColors.textDark,
                      ),
                    ),
                  ),
                  IconButton(
                    onPressed: _openAddCountry,
                    tooltip: 'Add Country',
                    icon: const Icon(Icons.add_circle_outline, size: 28),
                    color: AppColors.textDark,
                  ),
                ],
              ),
              const Divider(height: 20),

              // 2 · Kıta seçimi
              const Text(
                'Select a continent',
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: AppColors.textDark,
                ),
              ),
              const SizedBox(height: 8),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 12),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: AppColors.border),
                ),
                child: DropdownButton<String>(
                  value: continent,
                  isExpanded: true,
                  underline: const SizedBox(),
                  borderRadius: BorderRadius.circular(10),
                  items: Continents.all
                      .map(
                        (continent) => DropdownMenuItem<String>(
                          value: continent,
                          child: Text(continent),
                        ),
                      )
                      .toList(),
                  onChanged: (value) {
                    if (value == null) return;
                    context.read<SettingsProvider>().setSelectedContinent(value);
                  },
                ),
              ),
              const SizedBox(height: 14),

              // 3-4 · Kıtaya odaklanmış harita ve zoom butonları.
              // key: kıta değişince harita (ve zoom'u) sıfırdan oluşsun.
              if (travel.isLoading)
                const SizedBox(
                  height: 290,
                  child: LoadingView(message: 'Loading your countries...'),
                )
              else if (travel.hasError)
                SizedBox(
                  height: 290,
                  child: ErrorView(
                    message: travel.errorMessage ?? 'Something went wrong.',
                    onRetry: travel.retry,
                  ),
                )
              else
                TravelMap(
                  key: ValueKey(continent),
                  label: '$continent Map',
                  focusArea: Continents.areaOf(continent),
                  height: 290,
                  showPinchHint: true,
                ),
              const SizedBox(height: 16),

              // 5 · Renk açıklaması ve not
              const Text(
                'Country status',
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.bold,
                  color: AppColors.textDark,
                ),
              ),
              const SizedBox(height: 8),
              const MapLegend(unselectedLabel: 'Unselected'),
              const SizedBox(height: 10),
              const Text(
                'Countries keep the same colors as the world map.',
                style: TextStyle(fontSize: 12, color: AppColors.textMuted),
              ),
              const SizedBox(height: 20),

              // 6 · Kıtadaki ülkeler ve özet
              Text(
                'Countries in $continent',
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: AppColors.textDark,
                ),
              ),
              const SizedBox(height: 4),
              if (!countryData.isLoading && !countryData.hasError)
                Text(
                  '${_countWith(travel, countries, CountryStatus.been)} Been · '
                  '${_countWith(travel, countries, CountryStatus.wish)} Wish · '
                  '${countries.length} countries',
                  style:
                      const TextStyle(fontSize: 12, color: AppColors.textMuted),
                ),
              const SizedBox(height: 8),
              if (countryData.isLoading)
                const SizedBox(
                  height: 120,
                  child: LoadingView(message: 'Loading countries...'),
                )
              else if (countryData.hasError)
                SizedBox(
                  height: 160,
                  child: ErrorView(
                    message:
                        countryData.errorMessage ?? 'Something went wrong.',
                    onRetry: countryData.load,
                  ),
                )
              else if (countries.isEmpty)
                const SizedBox(
                  height: 140,
                  child: EmptyView(
                    message: 'No countries found for this continent.',
                    icon: Icons.public_off,
                  ),
                )
              else
                Container(
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: AppColors.border),
                  ),
                  child: Column(
                    children: [
                      for (final country in countries)
                        _ContinentCountryTile(
                          key: ValueKey(country.code),
                          country: country,
                          saved: travel.findSaved(country.code),
                          onTap: () {
                            final SavedCountry? saved =
                                travel.findSaved(country.code);
                            if (saved != null) {
                              _openDetails(saved);
                            } else {
                              _quickAdd(country);
                            }
                          },
                        ),
                    ],
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

int _countWith(TravelProvider travel, List<Country> countries, String status) {
  return countries.where((c) => travel.statusOf(c.code) == status).length;
}

/// Kıta listesindeki bir satır: bayrak, isim ve (varsa) Been / Wish etiketi.
class _ContinentCountryTile extends StatelessWidget {
  final Country country;
  final SavedCountry? saved;
  final VoidCallback onTap;

  const _ContinentCountryTile({
    super.key,
    required this.country,
    required this.saved,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final SavedCountry? current = saved;
    return ListTile(
      dense: true,
      onTap: onTap,
      leading: Text(country.flag, style: const TextStyle(fontSize: 22)),
      title: Text(
        country.name,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: const TextStyle(fontSize: 14, color: AppColors.textDark),
      ),
      trailing: current == null
          ? const Icon(Icons.add, size: 20, color: AppColors.textMuted)
          : Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
              decoration: BoxDecoration(
                color: current.isBeen ? AppColors.beenChip : AppColors.wishChip,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Text(
                current.status,
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: current.isBeen ? AppColors.been : AppColors.wish,
                ),
              ),
            ),
    );
  }
}
