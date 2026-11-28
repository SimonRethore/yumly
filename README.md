<div align="center"><img align="center" src="./assets/app_icon/app_icon.png" width="100" alt="App logo"/></div>
<h1 align="center">Yumly</h1>

<br/>

French mobile app (iOS and Android) to discover recipes, scale quantities to
the number of guests, keep favorites and build a consolidated shopping list.
The app's interface is in French.

Fully **offline**: no account, no backend, no API. The catalog and photos are
bundled at build time; favorites, the shopping list and checked items stay on
the device.

Product reference: [`assets/INITIAL_SPEC.md`](assets/INITIAL_SPEC.md) (in
French). Brand guidelines:
[`assets/charte_graphique.png`](assets/charte_graphique.png).

## Preview

<table>
  <tr>
    <td align="center"><img src="docs/screenshots/1-accueil.png" width="250" alt="Home"/></td>
    <td align="center"><img src="docs/screenshots/2-recette.png" width="250" alt="Recipe page"/></td>
    <td align="center"><img src="docs/screenshots/3-ingredients.png" width="250" alt="Ingredients"/></td>
  </tr>
  <tr>
    <td align="center"><img src="docs/screenshots/4-preparation.png" width="250" alt="Steps"/></td>
    <td align="center"><img src="docs/screenshots/5-liste-de-courses.png" width="250" alt="Shopping list"/></td>
    <td align="center"><img src="docs/screenshots/6-ingredients-a-acheter.png" width="250" alt="Ingredients to buy"/></td>
  </tr>
</table>

## Requirements

- Flutter **stable 3.47** or later (Dart 3.13), tested with Flutter 3.47.7.
- Android: Android SDK (via Android Studio) and an emulator or device.
- iOS: macOS with Xcode and CocoaPods.

Check the environment with `flutter doctor`.

## Setup and running

```bash
flutter pub get
flutter run                     # default device / emulator
flutter run -d <device-id>      # list devices: flutter devices
```

Builds:

```bash
flutter build apk --release     # Android
flutter build ios --release     # iOS (on macOS)
```

## Quality

```bash
dart format .                   # formatting
flutter analyze                 # static analysis
flutter test                    # unit, widget and journey tests (no device)
flutter test integration_test   # core journey on a device / emulator
```

| Folder                 | Contents                                                             |
| ---------------------- | -------------------------------------------------------------------- |
| `test/unit/`           | Catalog, search, filters, formatting, conversions, merging, copied text, persistence |
| `test/widget/`         | Catalog, filters, recipe page, servings, favorites, list, ingredients, copy, 2× text scale |
| `test/integration/`    | Full core journey, run by `flutter test` without a device            |
| `integration_test/`    | Same journey on a real device (shared `journey.dart`)                |

Test names are in French.

### Screenshots

The preview screenshots (`docs/screenshots/`) are regenerated from a plugged-in
Android phone with the release app installed:

```bash
flutter build apk --release
adb install -r build/app/outputs/flutter-apk/app-release.apk   # keeps the data
python3 tool/screenshots.py                                    # --device <id> if several devices
```

The phone must be unlocked, set to French, with a shopping list containing a
few checked items; don't touch it during the capture. The script (Python 3 and
Pillow) doesn't modify any data: it finds elements by their accessibility
label, scrolls, captures, then crops out the system bars. The recipe shown is set
at the top of the script (`RECIPE_QUERY`, `RECIPE_TITLE`).

## Architecture

```
lib/
  app/            application, routes (go_router), navigation shell, theme
  core/           formatting (quantities, text), local storage, shared widgets
  features/
    recipes/      catalog: loading/validation, models, filters, screens
    favorites/    persisted favorites
    shopping_list/ active list, ingredient consolidation, checked items
    settings/     app information
```

Technical choices:

- **Riverpod 3** (`flutter_riverpod`): the catalog, filters, favorites, active
  list, consolidated ingredients and checked items are providers; the logic
  (filters, aggregation, formatting) lives in pure functions tested without UI.
- **go_router** (`StatefulShellRoute`): four tabs, each with its own navigation
  stack; the recipe page opens in the current tab and the system back button
  returns to the previous screen.
- **shared_preferences**: each state (favorites, active list, checked items)
  is stored separately as JSON in a versioned envelope. Corrupt data or data
  from an unknown version resets only the affected state, with a message to
  the user.
- **No duplication**: the active list stores only `recipeId` + servings; the
  ingredients are recomputed from the catalog. Checked items are keyed by
  `ingredientId|dimension`, and orphaned keys are removed as soon as an
  ingredient disappears.
- Clipboard through the standard Flutter API (`Clipboard`), no permission
  needed.
- **url_launcher**: the « Source » link on the recipe page opens in the
  browser; the app itself makes no network requests.
- French interface (`flutter_localizations`, `fr_FR` locale). Code comments
  are in French as well.

## Catalog, recipes and photos

- Catalog: `assets/data/recipes.json`. Full format, units, categories and
  identifier conventions in [`docs/RECIPE_FORMAT.md`](docs/RECIPE_FORMAT.md).
- Photos: `assets/recipes/` (folder already declared in `pubspec.yaml`).

The bundled catalog holds the personal recipes. The 8 demo recipes are used
only by tests (`test/helpers/demo_catalog.dart`).

### Adding a recipe

1. Choose a unique, stable `id` (e.g. `soupe-poireaux-009`).
2. Fill in the metadata and times.
3. Map each ingredient to a canonical `ingredientId` (reuse existing ones:
   `oignon`, `ail`, `huile-olive`…).
4. Use only the normalized units.
5. Define the steps with unique `order` values.
6. Add the photo (see below) and set `imageAsset`.
7. If `sourceUrl` points to a new site, fetch its favicon (see below).
8. Validate: `flutter test test/unit/catalog_parser_test.dart`.
9. Run the app and check the recipe page.

### Source site favicons

The recipe page's « Source » section shows the site's favicon, bundled with
the app (no network request). `tool/favicons.py` downloads the icon of every
site referenced by a `sourceUrl` that has no icon yet, and saves it as
`assets/favicons/<domain>.png` (without `www.`):

```bash
python3 tool/favicons.py           # --force to download everything again
```

Check the resulting icon. A site without a usable icon keeps the default link
icon.

### Adding an image

1. Put the file in `assets/recipes/` (JPEG 16:10, ~1600 × 1000 px, < 300 KB,
   usage rights checked).
2. Name it `<number>-<slug>.jpg` after the recipe id
   (`soupe-poireaux-009` → `9-soupe-poireaux.jpg`) and reference its path in
   `imageAsset` (e.g. `assets/recipes/9-soupe-poireaux.jpg`).
3. Rebuild (`flutter run`): nothing else needs to be declared. A missing image
   is replaced by a placeholder and reported in the console
   (`[Yumly] Catalogue : …`).

## Known limitations and missing assets

- **Logo and icon**: bundled (horizontal logo in the header; iOS icons and
  the Android adaptive icon, generated by `dart run flutter_launcher_icons`). See
  [`assets/branding/README.md`](assets/branding/README.md) and
  [`assets/app_icon/README.md`](assets/app_icon/README.md).
- **Splash screen**: cream background and logo, generated by
  `dart run flutter_native_splash:create` (see `assets/app_icon/README.md`).
- **Vector logo**: the provided SVGs only embed PNGs; a real SVG or a larger
  PNG would make the header sharper.
- **Fonts**: Fredoka and Inter bundled (OFL 1.1), see
  [`assets/fonts/README.md`](assets/fonts/README.md).
- **Colors**: codes read from the brand guidelines image, to be confirmed with
  the source files. A darker green (`#0B4D3A`) is used for text on Jaune
  Soleil, since Vert Forêt `#0F5D46` only reaches a 4.4:1 contrast ratio
  (WCAG AA threshold: 4.5:1).
- Adding a recipe from a **card** when it is already in the list keeps its
  servings (no number is chosen on the card); from the **recipe page**, the
  servings are updated to the displayed value.
- The version shown in « Paramètres » (Settings, `lib/app/app_info.dart`) must be kept in sync
  with `pubspec.yaml`.
- App limitations found while entering recipes, and data-entry decisions
  waiting for review, are listed in [`TODO_REVIEW.md`](TODO_REVIEW.md) (in
  French). The recipes still to add are in
  [`TODO_RECIPES.md`](TODO_RECIPES.md).
