import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/country_provider.dart';
import '../providers/travel_provider.dart';
import '../navigation/app_navigator.dart';
import '../utils/app_theme.dart';
import '../utils/continents.dart';
import '../widgets/add_country_button.dart';
import '../widgets/map_legend.dart';
import '../widgets/stat_card.dart';
import '../widgets/state_views.dart';
import '../widgets/travel_map.dart';

/// SCREEN 1 · Home / World Map
/// Açılış ekranı: dünya haritası, renk açıklaması ve iki istatistik kartı.
/// Alt menü MainShell'de. Veri Provider'dan okunur (TravelProvider:
/// kullanıcının ülkeleri, CountryProvider: 195 ülkelik veri seti).
class HomeScreen extends StatelessWidget {
  final void Function(int tabIndex) onTabSelected;

  const HomeScreen({super.key, required this.onTabSelected});

  void _openAddCountry(BuildContext context) {
    AppNavigator.openAddCountry(
      context,
      onTabSelected: onTabSelected,
    );
  }

  @override
  Widget build(BuildContext context) {
    final TravelProvider travel = context.watch<TravelProvider>();
    final CountryProvider countryData = context.watch<CountryProvider>();

    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // 1 · Başlık ve Add Country butonu
              Row(
                children: [
                  Image.asset('assets/images/earthmark_logo.png', height: 30),
                  const SizedBox(width: 8),
                  const Expanded(
                    child: Text(
                      'earthmark',
                      style: TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                        color: AppColors.logoGreen,
                      ),
                    ),
                  ),
                  AddCountryButton(onPressed: () => _openAddCountry(context)),
                ],
              ),
              const SizedBox(height: 20),
              const Text(
                'My World Map',
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: AppColors.textDark,
                ),
              ),
              const SizedBox(height: 2),
              const Text(
                'Your travel memories, on one map',
                style: TextStyle(fontSize: 12, color: AppColors.textMuted),
              ),
              const SizedBox(height: 14),

              // Veri yüklenirken / hata olursa harita yerine durum gösterilir.
              if (travel.isLoading || countryData.isLoading)
                const SizedBox(
                  height: 260,
                  child: LoadingView(message: 'Loading your travel map...'),
                )
              else if (travel.hasError || countryData.hasError)
                SizedBox(
                  height: 260,
                  child: ErrorView(
                    message: travel.errorMessage ??
                        countryData.errorMessage ??
                        'Something went wrong.',
                    onRetry: () {
                      if (travel.hasError) travel.retry();
                      if (countryData.hasError) countryData.load();
                    },
                  ),
                )
              else
                _MapAndStats(travel: travel, countryData: countryData),
            ],
          ),
        ),
      ),
    );
  }
}

/// Harita, renk açıklaması, istatistik kartları ve kıtalara göre ilerleme.
class _MapAndStats extends StatelessWidget {
  final TravelProvider travel;
  final CountryProvider countryData;

  const _MapAndStats({required this.travel, required this.countryData});

  @override
  Widget build(BuildContext context) {
    // Countries Visited = farklı Been ülke sayısı (Wish dahil değil).
    // World Explored = Been / veri setindeki ülke sayısı (195).
    final String explored =
        '${travel.worldPercent(countryData.totalCount).toStringAsFixed(1)}%';

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // 2-3 · Dünya haritası ve zoom butonları
        const TravelMap(
          label: 'World',
          focusArea: Continents.worldArea,
          height: 230,
        ),
        const SizedBox(height: 10),

        // 4 · Renk açıklaması
        const MapLegend(),
        const SizedBox(height: 16),

        // 5 · İstatistik kartları
        Row(
          children: [
            Expanded(
              child: StatCard(
                title: 'Countries Visited',
                value: '${travel.beenCount}',
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: StatCard(title: 'World Explored', value: explored),
            ),
          ],
        ),
        const SizedBox(height: 20),

        // 6 · Kıtalara göre ilerleme (Been / kıtadaki ülke sayısı)
        const Text(
          'Progress by continent',
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.bold,
            color: AppColors.textDark,
          ),
        ),
        const SizedBox(height: 10),
        for (final continent in Continents.all)
          _ContinentProgress(
            continent: continent,
            been: travel.savedCountries
                .where((s) => s.isBeen && s.country.continent == continent)
                .length,
            total: countryData.countriesIn(continent).length,
          ),
      ],
    );
  }
}

class _ContinentProgress extends StatelessWidget {
  final String continent;
  final int been;
  final int total;

  const _ContinentProgress({
    required this.continent,
    required this.been,
    required this.total,
  });

  @override
  Widget build(BuildContext context) {
    final double ratio = total == 0 ? 0 : been / total;
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  continent,
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: AppColors.textDark,
                  ),
                ),
              ),
              Text(
                '$been / $total',
                style: const TextStyle(fontSize: 12, color: AppColors.textMuted),
              ),
            ],
          ),
          const SizedBox(height: 4),
          ClipRRect(
            borderRadius: BorderRadius.circular(6),
            child: LinearProgressIndicator(
              value: ratio,
              minHeight: 8,
              backgroundColor: AppColors.unselected,
              color: AppColors.been,
            ),
          ),
        ],
      ),
    );
  }
}
