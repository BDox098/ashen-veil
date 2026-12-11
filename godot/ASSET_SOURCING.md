# ASHEN VEIL — Asset sourcing and integration

## Non-negotiable art filter

The project uses a moderately elevated 2.5D/isometric camera and a restrained, grim dark-fantasy palette. Do not import assets merely because they are free. Reject toy-like low-poly blocks, bright cozy village art, mismatched camera angles, and tiny sprites that become visibly blurry or crude when enlarged.

## Candidate reviewed

### Dark Fantasy Isometric — Medieval Village (Levi Santana / kyndrael)
- Source: https://kyndrael.itch.io/dark-fantasy-isometric-medieval-village
- License/terms stated on the listing: unlimited personal and commercial projects; no resale or redistribution of the raw asset pack; credit appreciated.
- Technical fit: isometric 2:1, 64x32 tile basis, transparent PNG sprites, separate orientations and JSON anchor/footprint metadata.
- Environment coverage described by the author: medieval houses, ruined church, mausoleum, walls, pillars, fences, lamps, graves and village props.
- Price shown when reviewed: $12.90 USD.
- Status: candidate only. Not purchased, downloaded, or integrated. Do not represent it as part of the game until the project owner supplies the files and confirms the purchase.

## Free pack reviewed and rejected for the main world

### Kenney Isometric Tiles Buildings / Isometric Blocks
- Source: https://kenney.nl/assets/isometric-tiles-buildings
- License: CC0.
- Status: visually reviewed; rejected for the main world because its clean, toy-like low-poly miniature style conflicts with ASHEN VEIL's grim, weathered art direction. It may be useful for rough blockout only, not final art.

## Free pack reviewed; limited potential

### PtDesigns — Medieval Village
- Source: https://ptdesigns.itch.io/medieval-village-pixel-art-props-tiles
- License: CC0 1.0.
- Technical details stated by author: PNG sprites, atlas, manifest, CSV index, example scenes and Godot 4 notes; 128x64 isometric tile basis.
- Status: not integrated. Review actual downloaded previews and sample scenes before adoption. Pixel-art style may not match the current painterly/illustrative direction without a deliberate style pivot.

## Integration rules

1. Keep source files and license text together under `godot/art/third_party/<pack-slug>/`.
2. Record creator, source URL, license, download date, and any restrictions in this file before adding assets.
3. Preserve original files; create adapted copies rather than destructively editing source assets.
4. Use supplied pivots/anchors/footprints where available. Place sprites by their ground-contact point and depth-sort them.
5. Apply a restrained cool palette and local contrast adjustments only after confirming that the source license permits modification.
6. Prefer a small coherent set of environment assets over mixing unrelated packs.
7. Test the imported assets at the actual mobile camera scale before replacing existing SVG placeholders.

## Current implementation status

The existing house, chapel, gravestone, dead-tree and ground illustrations are still project-authored placeholders. No third-party art pack has been imported yet. The next valid step is to obtain a suitable pack's files, inspect its actual sprite sheets and metadata, then integrate a small environment slice and verify the Godot web export.


## Free dark-fantasy sample reviewed (December 2026)

### Mythryl Studio — 2D Pixel Dark Fantasy (free Godot 4 edition)
- Source: https://mythrylstudio.itch.io/pixel-dark-fantasy
- Free sample contents: 45 images, including a chapel in several states, headstones, iron railings, lantern post, gnarled tree, candle, blighted ground and paths.
- Godot 4 sample archive is listed at 449 kB; sprite/Tiled sample at 403 kB.
- License terms on the listing permit use in commercial and non-commercial projects and editing/recolouring; redistribution of the raw pack is prohibited.
- Fit assessment: strong thematic match and native Godot 4 sample, but pixel-art rendering differs from the current painterly SVG placeholders. Integrate only as a coherent location/biome slice after testing actual image scale and palette; do not mix individual pieces indiscriminately.
- Status: reviewed and selected for a future free-sample integration pass; archive not yet imported into the repository.
