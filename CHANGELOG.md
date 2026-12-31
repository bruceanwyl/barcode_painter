## Unreleased — modernization and complete linear formats

- Add Code 128 (ASCII A/B/C), EAN-8, EAN-13, UPC-A and UPC-E encoders and painters.
- Validate retail check digits and UPC-E zero suppression; preserve quiet zones and centred human-readable labels.
- Add all seven formats to the workbench; verify independent decoding of eight rendered PNG vectors.
- Keep the narrow-screen preview fixed while configuration scrolls independently; use proportionate logical canvas width and height with a stable viewport and scale readout.

- Migrate the existing Code 39 and Code 93 package and example to null-safe Dart and modern Flutter.
- Preserve upstream attribution and both applicable BSD licences.
- Fix checksum symbol handling and repaint changes; expand encoding, geometry and example regressions.
- Centre human-readable text beneath the full painted barcode, including checksum and terminal bars.
- Replace placeholder tabs with an interactive web workbench.
- Document SDK requirements, API changes and limitations; no package publication yet.

## [0.0.1] - TODO: Add release date.

* TODO: Describe initial release.
