# Third-party art assets

## Isometric Ruins

- Original author: nicubunu
- Original source: https://opengameart.org/content/ruins
- License: CC0 / public domain
- Source mirror and catalog record: https://github.com/Tiddybub/2d-assets/tree/main/fantasy/oga-ruins
- Local file: `godot/art/imported_ruins_cc0.svg`
- Adaptation: imported as a Godot SVG texture; used at multiple scales, with one mirrored and slightly rotated instance. Cool tint and scene placement are set in `godot/scripts/world.gd`.
- The original SVG artwork is preserved; no external image is fetched at runtime.

CC0 allows reuse and modification, including commercial projects. Credit is not required; author credit is retained here as a courtesy.

## Reviewed and rejected

- Kenney Isometric Landscape: CC0, but its bright toy-like palette and miniature terrain blocks do not match ASHEN VEIL's grounded, bleak art direction. It is not included in the game.
- Dark Fantasy Isometric Trees & Bushes by kyndrael: promising visual match and Godot 4 scenes, but paid; not included.


## Pixel-art direction update — 2026-12-11

The project is moving to a cohesive isometric pixel-art presentation. Existing SVG placeholders are temporary and are not represented as final pixel assets. The rendering baseline now uses a 640×360 logical viewport, integer scaling where supported, nearest-neighbour filtering and disabled 2D antialiasing. Replace the SVG placeholder families with a consistent licensed 32px/64px pixel-art set during the asset integration pass.

### Candidate environment family
- Mythryl Studio, 2D Pixel Dark Fantasy: https://mythrylstudio.itch.io/pixel-dark-fantasy
- Free sample includes 45 images and a Godot 4 edition; its standard licence permits commercial/non-commercial project use and editing, but prohibits redistributing the raw asset pack.
- Candidate terrain companion: Mythryl Studio, 2D Pixel Terrain: https://mythrylstudio.itch.io/pixel-terrain
- The two packs are visually and technically designed as isometric 32px/64px families. Check the actual downloaded sample files and import settings before integrating; neither pack is yet copied into this repository.


## Additional environment research

- Kipperfalcon, "[FREE] Forest Isometric Pixel art" — CC0, 115 assets including 88 tiles, 17 foliage pieces, 5 tree types and 5 rocks. Source: https://opengameart.org/content/free-forest-isometric-pixel-art
- The pack is a strong candidate for the forest pass. Its archive download was not available to the current build environment, so no unverified sprite files were copied into the game.
