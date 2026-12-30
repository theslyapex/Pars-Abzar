# Estedad font asset

The project uses the Estedad typeface under the SIL Open Font License 1.1. The license is stored in this directory as `OFL.txt`.

The upstream variable TTF is available at:

- https://github.com/aminabedi68/Estedad/tree/master/fonts/variable
- `Estedad[wght].ttf` (variable weight axis 100–900)

**Pending:** the binary TTF has not yet been copied into this repository. The Flutter theme declares the `Estedad` family, but until `assets/fonts/Estedad[wght].ttf` is added and registered in `pubspec.yaml`, the operating system fallback font will be used. Do not mark the font as embedded or visually verified until that file is present and the app is run.
