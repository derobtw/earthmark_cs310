# 🌍 Earthmark

*CS310 – Mobile Application Development | Sabancı University*

*Group 27 | Fall 2026*

## About the Project

Earthmark is a Flutter-based mobile application that helps users track and visualize their travel experiences on a world map.

With Earthmark, users build a personal travel map by marking the countries they have already visited (*Been*) and the ones they hope to visit in the future (*Wish*).

The application makes travel tracking easy, visual, and accessible through an interactive 2D world map, continent-based views, and personal travel notes. All data is stored locally on the device; no account is needed.

## ✨ Features

### 1. Country Tracking
- Mark any of the **195 countries** as *Been* (visited) or *Wish* (want to visit).
- A country can only be in one list at a time; saving it again replaces its previous status.
- Change a country's status or remove it at any time.
- Search countries by name (also works without special letters, e.g. `turkiye` → Türkiye, `cote` → Côte d'Ivoire).

### 2. Interactive 2D World Map
- World map with country boundaries, drawn with `countries_world_map`.
- *Been* countries are **green**, *Wish* countries are **blue**, unselected countries stay **grey**.
- Zoom with the **+ / −** buttons or with pinch gestures.
- Map colors update immediately whenever a status is added, changed, or removed.

### 3. Travel Statistics
- **Countries Visited:** number of unique *Been* countries (*Wish* is not counted).
- **World Explored:** *Been* countries ÷ 195 countries in the app's dataset, shown as a percentage.
- Statistics, filter counts and the summary strip update automatically.

### 4. Continent-Based Views
- Choose Africa, Asia, Europe, North America, South America, or Oceania from a dropdown.
- The map focuses on the selected continent and keeps the same colors as the world map.
- The selected continent is remembered between sessions (`shared_preferences`).
- A list of the continent's countries shows each country's status; a saved country opens Country Details, an unsaved one can be added as *Been* or *Wish* directly from the list.
- Home also shows **Progress by continent** (visited countries ÷ countries in each continent).

### 5. Personal Travel Notes
- Add a short note (max. **200 characters**, with a live counter) to *Been* countries.
- Edit or clear the note; the date of the last edit is shown.
- Save the **visit date** of a *Been* country with a date picker (can be changed or cleared).

### 6. Local Data Storage
- Countries, statuses, notes and dates are saved on the device with `shared_preferences` (as JSON, converted with `fromJson` / `toJson`).
- Full CRUD: add (Country Selection / Continents), read (all screens), update status, notes and visit date (Country Details), delete (My Countries / Country Details). Changes are kept after the app is closed.
- The country dataset (195 countries) is read from `assets/data/countries.json` and converted with `Country.fromJson`.
- User settings saved with `shared_preferences`: the *My Countries* filter (All / Been / Wish) and the selected continent.
- Loading, empty and error states (with *Try again*) on every data screen; SnackBar messages after every save, update and delete.

---

## 📱 Screens

| # | Screen | Main elements | File | Developer |
|---|---|---|---|---|
| 1 | Home / World Map | World map, zoom buttons, legend, statistic cards, progress by continent | `home_screen.dart` | Arda Kalyoncu |
| 2 | Country Selection | Searchable country list, Been / Wish cards, validation, save dialog | `country_selection_screen.dart` | Nil Kadakal |
| 3 | Continent Map | Continent dropdown (saved), focused map, legend, country list with quick add | `continent_map_screen.dart` | Arda Kalyoncu |
| 4 | Country Details | Country image, Wikipedia link, status buttons, visit date, notes, remove | `country_details_screen.dart` | Nil Kadakal |
| 5 | My Countries | Country cards, All / Been / Wish filter, search, summary strip | `my_countries_screen.dart` | Derin Alaçal |

**Screen states:** inline validation errors (Screen 2), save confirmation dialog (Screen 2), remove confirmation dialog (Screens 4 and 5), and the note editor bottom sheet (Screen 4).

**Navigation:** a bottom navigation bar (*World · Continents · My Countries*) is available on Screens 1, 3, 4, and 5. The *+ Add Country* buttons on Screens 1, 3, and 5 open Screen 2; tapping a country card opens Screen 4.

---

## 🛠️ Technologies

| Technology | Purpose |
|---|---|
| Flutter | Mobile application development |
| Dart | Programming language |
| [countries_world_map](https://pub.dev/packages/countries_world_map) | 2D world map rendering and country coloring |
| [shared_preferences](https://pub.dev/packages/shared_preferences) | Saving the user's countries, notes and visit dates, and user settings, on the device |
| [provider](https://pub.dev/packages/provider) | Shared app state (travel data, country dataset, settings) |
| [url_launcher](https://pub.dev/packages/url_launcher) | Opening a country's Wikipedia page from Country Details |
| Git & GitHub | Version control and team collaboration |

### Map Implementation

Earthmark uses the **[countries_world_map](https://pub.dev/packages/countries_world_map)** package to display its 2D world map. Countries are identified by their ISO two-letter codes and colored individually based on their *Been* or *Wish* status.

The package provides a world map but no separate continent maps, so the continent views use the **same world map data** and zoom the view to the selected continent's area. This keeps colors and data identical on both screens.

*No external map API, remote database, or user authentication is used (login was not required for this project, as agreed with the course staff).*

**Known limitations**
- Seven very small countries (Andorra, Kiribati, Liechtenstein, Monaco, San Marino, Singapore, Vatican City) are not drawn by the map package. They can still be saved and are counted in the statistics.
- The header image on Country Details shows the country's flag (loaded from the network) instead of a photo.

---

## 📱 Application Workflow

1. The user opens Earthmark and sees the world map with the travel statistics.
2. The user taps *+ Add Country*, searches for a country, and marks it as *Been* or *Wish*.
3. The country is highlighted on the world and continent maps, and the statistics update.
4. If the country is marked as *Been*, the user can add a short travel note.
5. In *My Countries*, the user can filter, search, open a country's details, change its status, or remove it.
6. All selections and notes are saved locally and are available the next time the app is opened.

---

## 📂 Project Structure

```
lib/
├── main.dart                     # App entry point, Providers
├── models/                       # Country, SavedCountry (fromJson / toJson)
├── services/                     # StorageService, SettingsService, CountryRepository
├── providers/                    # TravelProvider, CountryProvider, SettingsProvider
├── navigation/                   # MainShell (bottom navigation), AppNavigator
├── screens/                      # The five app screens
├── utils/                        # AppTheme / AppColors, search, continents, dates
└── widgets/                      # Map, cards, dialogs, state views…
assets/images/                    # App logo
assets/data/countries.json        # Country dataset (195 countries)
test/                             # Unit tests
```

**Data flow:** Screen → Provider (`context.watch` / `context.read`) → Service → `shared_preferences` / `assets`. Widgets never call SharedPreferences or rootBundle directly.

---

## 🚀 Getting Started

**Requirements:** Flutter SDK 3.47.5 (stable, Dart 3.13) or newer, and Android Studio with the Flutter and Dart plugins. The app was tested on an Android emulator.

```bash
git clone https://github.com/derobtw/earthmark_cs310
cd earthmark_cs310
flutter create . --project-name earthmark --org com.example
flutter pub get
flutter run
```

`flutter create .` generates the platform build files (Gradle etc.) that are not stored in this repository; it does not overwrite the existing source code, logo, or app icons.

On **Windows**, enable *Developer Mode* first (`start ms-settings:developers`); Flutter plugins need it.

Run the tests with:

```bash
flutter test
```

---

## 📌 Project Status

*Status: Step 3 — data and state management completed*

- ✅ Step 1 – Project proposal
- ✅ Step 2.1 – Wireframes and navigation flow (see `project_steps/`)
- ✅ Step 2.2 – Implementation of all five screens, dialogs, maps, and local storage
- ✅ Step 3 – JSON models and dataset, CRUD with local storage, Provider, saved settings, loading / empty / error states

---

## 👥 Team Members

*Group Number: 27*

| Name | Student ID | Contribution |
|---|---|---|
| Derin Alaçal | 35835 | My Countries screen, country cards, app theme, bottom navigation · Step 3: JSON models, StorageService, TravelProvider, filter setting, state views |
| Nil Kadakal | 33796 | Country Selection and Country Details screens, dialogs, note editor · Step 3: Country Selection and Details on Provider (create / update / delete), visit date, SnackBar feedback |
| Arda Kalyoncu | 34043 | Home / World Map and Continent Map screens, map widget · Step 3: countries.json + CountryRepository + CountryProvider, Provider-based maps, progress by continent, saved continent, continent list with quick add, README |

---

## 📌 Repository

This repository contains the source code and documentation for the Earthmark mobile application.

Developed for *CS310 – Mobile Application Development*, Sabancı University, Fall 2026.
