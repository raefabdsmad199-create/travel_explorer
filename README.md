# Travel Explorer ✈️

Application Flutter pour explorer les pays du monde, consulter la météo et les
taux de change en direct, et planifier ses voyages.

Projet Atelier Flutter, Polytech INTL 2026/2027, Licence Informatique 3.

## Captures d'écran

> À compléter : ajoutez vos captures dans `docs/screenshots/` puis référencez-les ici.
>
> `![Explorer](docs/screenshots/explore.png)` · `![Détail](docs/screenshots/detail.png)` · `![Mes voyages](docs/screenshots/trips.png)` · `![Budget](docs/screenshots/budget.png)`

## Fonctionnalités

| Exigence | Où dans le code |
|---|---|
| PS-01 Dossiers `models/ services/ providers/ screens/ widgets/` | `lib/` |
| PS-03 Aucun appel HTTP dans `build()` | tous les appels sont dans `lib/services/`, déclenchés par les providers |
| DH-01 Modèle `Country` + `fromJson` | `lib/models/country.dart` |
| DH-02 Package `http` + async/await | `lib/services/*.dart` |
| DH-03 Erreurs : pas d'internet, API en panne, résultat vide, clé invalide, quota | `lib/services/api_exception.dart`, `lib/widgets/error_view.dart` (message + bouton Réessayer) |
| DH-04 Indicateur de chargement | `explore_screen.dart`, `weather_card.dart`, `currency_converter.dart` |
| DH-05 API chaînée | météo **Open-Meteo** depuis les coordonnées, taux **Frankfurter** depuis la monnaie |
| MS-01 Grille + carte réutilisable | `lib/widgets/country_card.dart` |
| MS-02 Recherche pendant la saisie | `lib/widgets/explore_filters.dart` |
| MS-03 Filtre par région, tri par nom ou population | `CountriesProvider` + `ExploreFilters` |
| MS-04 Pull-to-refresh | `RefreshIndicator` dans `explore_screen.dart` |
| NV-01/02/03 Explorer, Détail, Mes voyages | `lib/screens/` |
| SM-01/02/03 Provider en haut de l'arbre, favoris synchronisés partout | `lib/main.dart`, `lib/providers/` |
| PE-01/02 Favoris + voyages (destination, dates, notes) persistés | `TripsProvider`, `FavoritesProvider`, `StorageService` (shared_preferences) |

### Bonus réalisés
- Mode clair / sombre (mémorisé) : `ThemeProvider`
- Animation Hero sur le drapeau (grille → détail)
- Cache hors-ligne de la dernière liste de pays : bannière « Mode hors-ligne » si le réseau échoue
- Tests unitaires du modèle, des services (avec `MockClient`), du provider, et un test de widget du parcours principal
- Design personnalisé (palette océan / sable, Material 3), interface en français

## Twist personnel : Trip budget 💰

Sur chaque voyage de « Mes voyages », le bouton **Budget** ouvre un écran où
l'on saisit un budget quotidien dans sa propre monnaie (EUR par défaut). L'app :
1. récupère le taux du jour avec **Frankfurter** vers la monnaie de la destination ;
2. affiche le budget par jour et le total du séjour (nombre de jours calculé
   à partir des dates du voyage) dans les deux monnaies ;
3. enregistre le budget avec le voyage (persisté).

Si la monnaie de la destination n'est pas prise en charge par Frankfurter
(ex. TND), un message clair s'affiche et le total reste donné dans la monnaie
de départ. Code : `lib/screens/trip_budget_screen.dart`.

> ⚠️ Le twist doit être validé avec l'enseignant en cours.

## APIs utilisées

| API | Usage | Clé |
|---|---|---|
| [REST Countries v5](https://restcountries.com) | liste des pays (3 pages de 100 : offset 0, 100, 200) | **oui** |
| [Open-Meteo](https://open-meteo.com) | météo actuelle à partir de `coordinates.lat/lng` | non |
| [Frankfurter](https://frankfurter.dev) | convertisseur de devises + budget voyage | non |
| flags.restcountries.com | drapeaux de secours | non |

Économie du quota REST Countries (1 000 requêtes/mois) :
- la liste est chargée **une seule fois dans `CountriesProvider`**, puis mise en cache ;
- au démarrage (et après un hot restart), si le cache a moins de 24 h, **aucun appel réseau** n'est fait ;
- le pull-to-refresh force un rechargement ;
- sans clé, aucune requête n'est envoyée (évite des 401 inutiles), et une 400/401 n'est jamais relancée automatiquement ;
- `response_fields` limite la réponse aux champs utilisés.

## Lancer l'application

Prérequis : Flutter 3.24 ou plus récent (testé avec Flutter 3.50.2 / Dart 3.14).

```bash
flutter pub get
flutter run --dart-define=RC_API_KEY=VOTRE_CLE
```

La clé est lue avec `const String.fromEnvironment('RC_API_KEY')` dans
`lib/config.dart`. **Ne jamais la committer.**

- **Chrome** : `flutter run -d chrome --dart-define=RC_API_KEY=VOTRE_CLE`.
  Ajoutez `localhost` aux origines autorisées de votre clé sur la page *API Keys*
  de restcountries.com, sinon le navigateur bloque la requête.
- **VS Code** : ajoutez `"args": ["--dart-define=RC_API_KEY=VOTRE_CLE"]` dans
  `.vscode/launch.json` (dossier ignoré par git).
- Sans clé, l'app démarre quand même et affiche un message expliquant comment la fournir.

### Tests

```bash
flutter test
```

16 tests : modèle `Country`/`Trip`/`Weather`, `CountriesService` (pagination,
401, 429, 5xx, liste vide, pas de réseau), `CurrencyService` (monnaie non
supportée), `CountriesProvider` (recherche/filtre/tri) et un test de widget
Explorer → Détail → Favoris.

## Architecture

```
lib/
├── main.dart                 # MultiProvider en haut de l'arbre
├── config.dart               # URLs, champs demandés, clé via --dart-define
├── theme.dart                # thèmes clair / sombre
├── models/                   # Country, Trip, Weather (fromJson / toJson)
├── services/                 # tout le code HTTP + shared_preferences
│   ├── api_exception.dart    # types d'erreurs et messages
│   ├── http_helper.dart      # GET + traduction des codes HTTP
│   ├── countries_service.dart
│   ├── weather_service.dart
│   ├── currency_service.dart
│   └── storage_service.dart
├── providers/                # état de l'app (ChangeNotifier)
│   ├── countries_provider.dart   # liste, recherche, région, tri, cache
│   ├── favorites_provider.dart
│   ├── trips_provider.dart
│   ├── travel_info_provider.dart # météo + taux (mis en mémoire)
│   └── theme_provider.dart
├── screens/                  # Explore, Détail, Mes voyages, formulaire, budget
├── widgets/                  # CountryCard, ErrorView, WeatherCard, ...
└── utils/format.dart         # formatage nombres / dates
```

Flux de données : `Screen` → lit/écoute un `Provider` → le provider appelle un
`Service` → le service fait l'appel HTTP et renvoie des modèles ou lève une
`ApiException` → le provider expose `isLoading` / `error` / données → l'écran
affiche chargement, erreur + Réessayer, ou contenu.

## Note sur les versions de Flutter

Avec Flutter ≥ 3.47, `flutter analyze` affiche des *infos* indiquant que
`package:flutter/material.dart` est déprécié au profit de `material_ui`. Ce ne
sont pas des erreurs : le code compile et fonctionne. On garde
`flutter/material.dart` pour rester compatible avec les versions de Flutter
utilisées en cours.
