"""Writes src/lib/hawkSprite.ts: the Hawk as 32 x 32 pixel art, for the loading screen (PixelLoader, #3).

It shrinks one frame of the 2014 sprite sheet (game/original/Superb Hawk/Superb Hawk Character Sprite - v3.png, the
last frame: wings up) and keeps the drawing's own colours: the orange body, the yellow head and the darker feather
lines (the orange feet are too small to survive the shrink). Nothing is drawn by hand. Run it again if the frame or the size should change:

    python3 tools/game/hawk_sprite.py           # needs numpy and Pillow

The output is PixelLoader's "px" shapes: one list of pixels per colour, coordinates 0-31.
"""
from __future__ import annotations

import json
import os

import numpy as np
from PIL import Image

ROOT = os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
SHEET = os.path.join(ROOT, 'game', 'original', 'Superb Hawk', 'Superb Hawk Character Sprite - v3.png')
OUT = os.path.join(ROOT, 'src', 'lib', 'hawkSprite.ts')
FRAME = (200, 200)   # top-left of the frame on the sheet (3 x 3 frames of 100 x 100 px)
SIZE = 30            # the longest side, in pixels, inside the 32 x 32 grid

BODY, HEAD, LINES, FEET = '#db9100', '#ffe600', '#8f5a00', '#ff6800'
PALETTE = {BODY: (219, 145, 0), HEAD: (255, 230, 0), LINES: (143, 90, 0), FEET: (255, 104, 0)}


def main() -> None:
    sheet = Image.open(SHEET).convert('RGBA')
    frame = sheet.crop((*FRAME, FRAME[0] + 100, FRAME[1] + 100))
    frame = frame.crop(frame.getchannel('A').point(lambda a: 255 if a > 100 else 0).getbbox())
    w, h = frame.size
    scale = SIZE / max(w, h)
    W, H = max(1, round(w * scale)), max(1, round(h * scale))

    # Shrink with the colours weighted by how opaque they are, so the see-through edge doesn't wash them out.
    rgba = np.asarray(frame).astype(float) / 255
    rgba[..., :3] *= rgba[..., 3:4]
    small = np.asarray(Image.fromarray((rgba * 255).astype('uint8'), 'RGBA').resize((W, H), Image.BOX)).astype(float) / 255

    grid: list[list[str | None]] = [[None] * W for _ in range(H)]
    for y in range(H):
        for x in range(W):
            alpha = small[y, x, 3]
            if alpha < 0.35:
                continue
            rgb = small[y, x, :3] / alpha * 255
            colour = min(PALETTE, key=lambda k: sum((rgb[i] - PALETTE[k][i]) ** 2 for i in range(3)))
            if max(rgb) < 150:
                colour = LINES                                  # the drawing's dark lines
            elif rgb[2] > 70:
                colour = BODY if max(rgb) > 200 else LINES      # grey lines blended into the body
            grid[y][x] = colour

    # Yellow belongs to the head only: keep the biggest yellow patch; smaller ones are blends of the lines.
    seen: set[tuple[int, int]] = set()
    patches: list[list[tuple[int, int]]] = []
    for y in range(H):
        for x in range(W):
            if grid[y][x] != HEAD or (x, y) in seen:
                continue
            stack, patch = [(x, y)], []
            seen.add((x, y))
            while stack:
                cx, cy = stack.pop()
                patch.append((cx, cy))
                for nx, ny in ((cx + 1, cy), (cx - 1, cy), (cx, cy + 1), (cx, cy - 1)):
                    if 0 <= nx < W and 0 <= ny < H and (nx, ny) not in seen and grid[ny][nx] == HEAD:
                        seen.add((nx, ny))
                        stack.append((nx, ny))
            patches.append(patch)
    for patch in sorted(patches, key=len)[:-1]:
        for x, y in patch:
            grid[y][x] = BODY

    ox, oy = (32 - W) // 2, (32 - H) // 2
    by_colour: dict[str, list[list[int]]] = {}
    for y in range(H):
        for x in range(W):
            if grid[y][x]:
                by_colour.setdefault(grid[y][x], []).append([x + ox, y + oy])
    shapes = [{'t': 'px', 'c': c, 'pts': pts} for c, pts in by_colour.items()]

    body = ',\n'.join(f"  {{ t: 'px', c: '{s['c']}', pts: {json.dumps(s['pts'], separators=(',', ':'))} }}" for s in shapes)
    with open(OUT, 'w', encoding='utf-8', newline='\n') as f:
        f.write(
            '// The Hawk as 32 x 32 pixel art, for the loading screen (src/components/reusable/PixelLoader.astro, #3).\n'
            '// Written by tools/game/hawk_sprite.py from the 2014 sprite sheet (the wings-up frame). Don\'t edit by hand:\n'
            '// change the script and run it again.\n'
            "type Pt = [number, number];\n"
            f"export const HAWK_SPRITE: {{ t: 'px'; c: string; pts: Pt[] }}[] = [\n{body},\n];\n"
        )
    print(f'{os.path.relpath(OUT, ROOT)}: {W} x {H} px, {sum(len(s["pts"]) for s in shapes)} pixels in {len(shapes)} colours')


if __name__ == '__main__':
    main()
