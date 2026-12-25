import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:provider/provider.dart';

import 'navigation/main_shell.dart';
import 'providers/country_provider.dart';
import 'providers/settings_provider.dart';
import 'providers/travel_provider.dart';
import 'services/country_repository.dart';
import 'services/settings_service.dart';
import 'services/storage_service.dart';
import 'utils/app_theme.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  // Hive veritabanını uygulamanın kendi klasöründe başlatır.
  await Hive.initFlutter();
  runApp(const EarthmarkApp());
}

class EarthmarkApp extends StatelessWidget {
  const EarthmarkApp({super.key});

  @override
  Widget build(BuildContext context) {
    // Uygulamanın ortak durumu Provider ile bütün ekranlara veriliyor.
    // TravelProvider oluşturulurken kullanıcının kayıtları cihazdan yükleniyor.
    return MultiProvider(
      providers: [
        ChangeNotifierProvider<TravelProvider>(
          create: (_) => TravelProvider(StorageService())
            ..loadForUser(TravelProvider.localUserId),
        ),
        ChangeNotifierProvider<SettingsProvider>(
          create: (_) => SettingsProvider(SettingsService())..load(),
        ),
        // Ülke veri seti (assets/data/countries.json, 195 ülke).
        ChangeNotifierProvider<CountryProvider>(
          create: (_) => CountryProvider(CountryRepository())..load(),
        ),
      ],
      child: MaterialApp(
        title: 'Earthmark',
        debugShowCheckedModeBanner: false,
        theme: AppTheme.light,
        home: const MainShell(),
      ),
    );
  }
}
