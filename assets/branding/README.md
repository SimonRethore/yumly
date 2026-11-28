# Brand assets

Files provided with the brand guidelines:

- `logo_horizontal.png`: horizontal logo (chef's hat left of the lettering,
  transparent background, 724 × 230 px). Shown in the home page header
  (`lib/core/widgets/brand_title.dart`).
- `logo.png`: vertical logo (transparent background, 418 × 355 px). Not shown
  in the app; its copy `assets/app_icon/splash_logo.png` is used on the splash
  screen.

The app icon is in `assets/app_icon/` (not bundled, see its README).

The provided `logo.svg` and `logo_horizontal.svg` files are not used: they
only contain embedded PNGs (418 × 355, and 298 × 180 + 314 × 125), with no
vector paths, so they are no sharper than the PNGs. Nice to have: a real
vector SVG, or a PNG of the horizontal logo at least ~1,500 px wide (at 40 px
high on a 3× screen, the display uses ~380 × 120 px).
