# Brand fonts

Bundled fonts (SIL Open Font License 1.1, licenses included):

- **Fredoka** (headings): `Fredoka-Regular`, `-Medium`, `-SemiBold`, `-Bold`.
  License: `OFL-Fredoka.txt`.
- **Inter** (body text): static "18pt" version (optical size suited to body
  text), renamed `Inter-Regular`, `-Medium`, `-SemiBold`, `-Bold`.
  License: `OFL-Inter.txt`.

Source: font files provided with the brand guidelines. The families are
declared in the `fonts:` section of `pubspec.yaml` and used by
`lib/app/theme/app_typography.dart`. The licenses are shown in « Paramètres » →
« Licences des composants » (Settings → Component licenses).

To add a weight, copy the matching static file, then declare it with its
`weight` in `pubspec.yaml`.
