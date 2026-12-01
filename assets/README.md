# Spooky LED identity

The ghost is the project mark: a small friendly ghost with a pulse trace and orange warning dot. Dark navy, ice blue, white and amber are the visual palette. The icons represent styles, not hardware features. Original vector assets are covered by the repository MIT license.

- `logo.svg`: primary mark and favicon.
- `banner.svg`: README / social preview artwork (1280×640).
- `presets/*.svg`: six preset icons.

The offline configurator and LuCI embed the same SVG strings as local data URIs, with no external image requests. Edit both embedded blocks and the matching source assets together; CI verifies exact parity. GitHub social preview still needs to be set in repository settings (GitHub may require PNG/JPEG rather than SVG).
