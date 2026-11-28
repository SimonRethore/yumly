# App icon

Icon sources (this folder is **not** bundled in the app):

- `app_icon.png`: provided icon (`1024x1024.png`), 1024 × 1024, cream
  background `#FAF7EF`, no transparency. Used for iOS and for the legacy
  Android icon.
- `app_icon_foreground.png`: same artwork with the background made
  transparent; used as the foreground of the Android adaptive icon
  (background `#FAF7EF`). The 16% margin added by the generator keeps the
  artwork inside the safe zone of round masks.
- `splash_logo.png`: vertical logo, centered on a cream `#FFF8EF` background
  on the splash screen (Android < 12 and iOS).
- `splash_android12.png`: the icon artwork scaled down to fit in the visible
  circle of the Android 12+ system splash screen.

Regenerate after a change:

```bash
dart run flutter_launcher_icons        # icons
dart run flutter_native_splash:create  # splash screen
```

Configuration: the `flutter_launcher_icons:` and `flutter_native_splash:`
sections of `pubspec.yaml`.
