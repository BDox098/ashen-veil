# ASHEN VEIL — Pixel Art Direction

## Core identity
ASHEN VEIL is a grim isometric dark-fantasy RPG rendered as deliberate, high-detail pixel art. The target is a bleak, atmospheric world with strong silhouettes and carefully clustered pixels — never a bright, toy-like or cute retro style.

## Visual target
- Isometric 2.5D world with a grounded, readable camera.
- A restrained palette: charcoal, cold slate, soot, dead olive, dirty umber, aged bone and tarnished iron.
- Rare ember-orange light and muted crimson accents.
- Dense environmental storytelling: broken chapels, graveyards, dead forests, collapsed homes, old roads, ruined walls and scattered debris.
- Pixel clusters should describe material and form; avoid noisy single-pixel texture everywhere.
- Strong dark silhouettes, readable character scale and clear separation between ground, props and background.

## Pixel rendering rules
- Render the game at a 640×360 logical resolution and scale by integer multiples where the display allows.
- Use nearest-neighbour texture filtering throughout the world.
- Disable 2D MSAA and screen-space antialiasing so sprite edges stay crisp.
- Author or import assets at native pixel-art sizes (32px/64px families); do not enlarge smooth vector art and call it pixel art.
- Keep shadows, fog and lighting subtle and pixel-conscious. Avoid smooth gradients that erase the pixel-art look.
- Use a consistent pixel grid and shared palette across characters, architecture, props and terrain.

## Character direction
The knight should be a clearly readable human-scale sprite with grounded feet, a dark silhouette, restrained steel highlights and a heavy cloak. Animation should use consistent frame dimensions and pivots. Idle, walk and combat motion must feel deliberate, not floaty or rubbery.

## World and camera
- Preserve the isometric 2.5D camera and smooth camera follow.
- The world should feel broad and explorable, with distinct landmarks and paths.
- Props sort by ground-contact point; tall structures may use separate visual and sorting anchors.
- Mobile controls remain compact and readable after the lower logical render resolution.

## Asset policy
- Prefer cohesive, licensed pixel-art asset families over mixing unrelated packs.
- Use free samples first and record each asset's author, source, licence and modifications.
- Keep raw third-party packs out of public redistribution unless their licence explicitly allows it.
- Do not integrate assets that conflict with the palette or perspective.
- SVG placeholder art may remain temporarily for layout testing, but it must be replaced with actual pixel sprites before calling the visual conversion complete.

## Quality bar
The result should feel like a cohesive, bleak pixel-art action RPG — not a vector prototype with a pixel filter. Every major asset family must share scale, perspective, palette and lighting.
