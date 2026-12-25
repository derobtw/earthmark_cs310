import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/settings_provider.dart';
import '../screens/continent_map_screen.dart';
import '../screens/home_screen.dart';
import '../screens/my_countries_screen.dart';
import '../widgets/app_bottom_nav.dart';

/// Alt menüyü ve üç sekmeyi (World, Continents, My Countries) tutan ana ekran.
///
/// IndexedStack sayesinde sekmeler arasında geçince her sekmenin durumu
/// korunur (ör. My Countries'teki arama, seçili kıta).
/// Veri TravelProvider'da (Provider). Ekranlar onu kendileri dinler;
/// veri değişince ilgili bütün ekranlar kendiliğinden yeniden çizilir.
///
/// Açık sekme SettingsProvider'da tutulur ve Shared Preferences'a kaydedilir;
/// uygulama yeniden açılınca kullanıcı kaldığı sekmeden devam eder.
class MainShell extends StatelessWidget {
  const MainShell({super.key});

  @override
  Widget build(BuildContext context) {
    final int tabIndex = context.watch<SettingsProvider>().lastTab;

    // Sekme değiştirir. Alt ekranlara (Screen 2, 4) da verilir; oradan
    // "Done" ya da alt menü ile istenen sekmeye dönülür.
    void selectTab(int index) {
      context.read<SettingsProvider>().setLastTab(index);
    }

    return Scaffold(
      body: IndexedStack(
        index: tabIndex,
        children: [
          HomeScreen(onTabSelected: selectTab),
          ContinentMapScreen(onTabSelected: selectTab),
          MyCountriesScreen(onTabSelected: selectTab),
        ],
      ),
      bottomNavigationBar: AppBottomNav(
        currentIndex: tabIndex,
        onTap: selectTab,
      ),
    );
  }
}
