# ASHEN VEIL — Art Direction

## Core visual identity
ASHEN VEIL is a grim isometric dark-fantasy action RPG. Its visual language combines the oppressive gothic mood and painterly environmental storytelling associated with classic Diablo-era action RPGs with a more readable, elevated isometric camera.

The world should feel old, exhausted, damp, inhabited by memory, and slowly collapsing. Beauty comes from composition, material detail, lighting, and silhouette — never from bright saturation or cartoon proportions.

## Reference principles
- **Classic Diablo mood:** gothic silhouettes, heavy stonework, oppressive darkness, restrained warm highlights, threatening negative space, weathered medieval objects.
- **ASHEN VEIL camera and readability:** moderately elevated 2.5D/isometric view — not a bird's-eye view — with a grounded perspective, clear ground plane, readable player silhouette, and strong separation between foreground and background.
- **Environmental storytelling:** broken fences, collapsed roofs, grave markers, abandoned tools, worn paths, ruined chapels, dead trees, old wells, scattered rubble.

## Palette
- Cold charcoal, slate, soot, and blue-grey for night, stone, and distance.
- Dirty umber, dead olive, and muted brown for soil, wood, weeds, and cloth.
- Tarnished iron and aged bone for metal and pale details.
- Restrained ember orange and dark blood-red only for fire, windows, relics, and rare focal points.
- Avoid clean primary colours, candy saturation, and bright green grass.

## Lighting and atmosphere
- Cool ambient darkness with local warm light sources.
- Torches and braziers should illuminate nearby stone and ground rather than act as flat orange decorations.
- Use low-contrast drifting ground fog, especially around graveyards, roads, and low terrain.
- Preserve enough value contrast to read the knight and interactable objects on mobile screens.
- Shadows should anchor objects to the ground and reinforce the direction of light.

## Shape language and materials
- Architecture: narrow gothic arches, steep damaged roofs, uneven masonry, deep black openings, broken silhouettes.
- Wood: warped, splintered, wet, dark, and irregular.
- Stone: chipped edges, varied block sizes, cracks, soot, moss, and grime.
- Vegetation: sparse dead grass, thorny scrub, leafless trees; never lush decorative lawns.
- Props should have believable scale and contact shadows.

## Character direction
The knight is a grounded human-scale figure, not a floating icon. Armour is battered, dark, and readable through silhouette and selective steel highlights. The cloak should have weight and a clear outline. Feet must visually meet the ground. Animation must preserve consistent proportions and avoid sliding or bobbing without cause.

## Interface
A restrained gothic interface: dark iron frames, worn parchment or bone accents, muted red health indicators, subtle bevels, and clear mobile touch targets. UI must remain legible without covering the world.

## Technical priorities
1. Keep the 2.5D world readable at phone resolution.
2. Use lightweight textures, atlases, and restrained transparent effects.
3. Prefer authored environment sprites over primitive placeholder polygons for important objects.
4. Sort actors and props by their ground contact point.
5. Keep the web build and Android performance in mind.
6. Do not claim a visual feature is complete until it is integrated and the build succeeds.

## Quality bar
Every major location should have a distinct silhouette, lighting identity, and environmental story. Repeated props should be varied in scale, rotation, damage, and placement. The target is a cohesive, atmospheric game world — not a collection of unrelated decorations.
