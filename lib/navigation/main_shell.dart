import 'package:flutter/material.dart';

import 'package:provider/provider.dart';

import '../providers/travel_provider.dart';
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
class MainShell extends StatefulWidget {
  const MainShell({super.key});

  @override
  State<MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<MainShell> {
  int _tabIndex = AppBottomNav.worldTab;

  /// Sekme değiştirir. Alt ekranlara (Screen 2, 4) da verilir; oradan
  /// "Done" ya da alt menü ile istenen sekmeye dönülür.
  void _selectTab(int index) {
    setState(() {
      _tabIndex = index;
    });
  }

  @override
  Widget build(BuildContext context) {
    // Harita ekranları henüz veriyi parametreyle alıyor.
    final TravelProvider travel = context.watch<TravelProvider>();

    return Scaffold(
      body: IndexedStack(
        index: _tabIndex,
        children: [
          HomeScreen(
            travelData: travel,
            onTabSelected: _selectTab,
          ),
          ContinentMapScreen(
            travelData: travel,
            onTabSelected: _selectTab,
          ),
          MyCountriesScreen(onTabSelected: _selectTab),
        ],
      ),
      bottomNavigationBar: AppBottomNav(
        currentIndex: _tabIndex,
        onTap: _selectTab,
      ),
    );
  }
}
