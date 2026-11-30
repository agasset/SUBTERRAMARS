"""Create review-only biome recolors of approved Oxidized sprite sources.

This keeps the source canvas, silhouette, pixel placement and alpha untouched.
It is a local art-preparation tool; it does not connect candidates to runtime.
"""

from __future__ import annotations

import argparse
import colorsys
from pathlib import Path
import random

from PIL import Image, ImageDraw


ROOT = Path(__file__).resolve().parents[1]
SOURCE_ROOT = ROOT / "assets/sprites"
MIRROR_ROOT = SOURCE_ROOT / "crystalline_mirror_v2"
CANDIDATE_ROOT = SOURCE_ROOT / "biome_mirror_candidates_v1"
PALETTES = {
    "glacial": (0.59, 0.57, 0.55, 0.30, (0.70, 0.90, 1.00)),
    "gardens": (0.27, 0.34, 0.30, 0.31, (0.63, 0.82, 0.49)),
    "geothermal": (0.08, 0.10, 0.06, 0.38, (1.00, 0.51, 0.16)),
    "biological": (0.83, 0.86, 0.91, 0.34, (0.96, 0.45, 0.76)),
    "threshold": (0.10, 0.12, 0.10, 0.28, (0.84, 0.65, 0.34)),
    "core": (0.49, 0.47, 0.44, 0.34, (0.30, 0.92, 0.85)),
}


def recolor(source: Image.Image, name: str, biome: str) -> Image.Image:
    shadow_hue, mid_hue, high_hue, saturation_base, accent_rgb = PALETTES[biome]
    src = source.convert("RGBA")
    pixels = src.load()
    out = Image.new("RGBA", src.size, (0, 0, 0, 0))
    dst = out.load()
    seed = sum((index + 1) * ord(char) for index, char in enumerate(name + biome))
    rng = random.Random(seed)
    width, height = src.size

    for y in range(height):
        for x in range(width):
            red, green, blue, alpha = pixels[x, y]
            if alpha == 0:
                continue
            luminance = (0.2126 * red + 0.7152 * green + 0.0722 * blue) / 255.0
            t = max(0.0, min(1.0, (luminance - 0.025) / 0.88))
            t = t * t * (3.0 - 2.0 * t)
            hue = shadow_hue + (high_hue - shadow_hue) * t
            if t > 0.45:
                hue = mid_hue + (high_hue - mid_hue) * ((t - 0.45) / 0.55)
            value = max(0.035, min(0.99, 0.035 + (luminance ** 0.88) * 0.97))
            source_saturation = (max(red, green, blue) - min(red, green, blue)) / 255.0
            sat = max(0.20, min(0.64, saturation_base + source_saturation * 0.24))

            left = pixels[max(0, x - 1), y]
            upper = pixels[x, max(0, y - 1)]
            left_lum = (0.2126 * left[0] + 0.7152 * left[1] + 0.0722 * left[2]) / 255.0
            upper_lum = (0.2126 * upper[0] + 0.7152 * upper[1] + 0.0722 * upper[2]) / 255.0
            edge_glint = max(luminance - left_lum, luminance - upper_lum)
            if luminance > 0.20 and edge_glint > 0.105:
                accent = colorsys.rgb_to_hsv(*(channel / 255 for channel in accent_rgb))
                hue = accent[0]
                sat = min(sat, 0.62)
                value = min(1.0, value + min(0.16, edge_glint * 0.52))
            elif luminance > 0.10 and rng.randrange(173) == 0:
                sat *= 0.72
                value = min(0.82, value + 0.13)

            rr, gg, bb = colorsys.hsv_to_rgb(hue % 1.0, sat, value)
            dst[x, y] = (round(rr * 255), round(gg * 255), round(bb * 255), alpha)
    return out


def discover_sources(group: str) -> list[Path]:
    paths = sorted(MIRROR_ROOT.rglob("*.png"))
    result: list[Path] = []
    for mirror in paths:
        relative = mirror.relative_to(MIRROR_ROOT)
        if relative.name == "landmark_crystalline.png" or relative.parts[0] == "_sheets":
            continue
        if group != "all" and group not in relative.parts:
            continue
        source = SOURCE_ROOT / relative
        if source.is_file() and "/oxidized/landmark_" not in source.as_posix():
            result.append(source)
    return result


def main() -> None:
    parser = argparse.ArgumentParser()
    parser.add_argument("--biome", choices=sorted(PALETTES), required=True)
    parser.add_argument("--group", default="all")
    parser.add_argument("--start", type=int, default=0)
    parser.add_argument("--limit", type=int, default=10)
    args = parser.parse_args()

    sources = discover_sources(args.group)[args.start : args.start + args.limit]
    if not sources:
        raise SystemExit("No matching approved Oxidized sprite sources found")

    batch_dir = CANDIDATE_ROOT / args.biome / args.group
    batch_dir.mkdir(parents=True, exist_ok=True)
    previews: list[tuple[Path, Image.Image]] = []
    for source_path in sources:
        relative = source_path.relative_to(SOURCE_ROOT)
        output_path = batch_dir / relative
        output_path.parent.mkdir(parents=True, exist_ok=True)
        rendered = recolor(Image.open(source_path), source_path.as_posix(), args.biome)
        rendered.save(output_path, "PNG", optimize=True)
        previews.append((source_path, rendered))

    cell_w, cell_h, columns = 360, 300, 5
    rows = (len(previews) + columns - 1) // columns
    sheet = Image.new("RGBA", (columns * cell_w, rows * cell_h), (7, 17, 22, 255))
    draw = ImageDraw.Draw(sheet)
    for index, (source_path, sprite) in enumerate(previews):
        x, y = (index % columns) * cell_w, (index // columns) * cell_h
        thumb = sprite.copy()
        thumb.thumbnail((cell_w - 28, cell_h - 54), Image.Resampling.LANCZOS)
        px = x + (cell_w - thumb.width) // 2
        py = y + 8 + (cell_h - 54 - thumb.height) // 2
        sheet.alpha_composite(thumb, (px, py))
        draw.text((x + 8, y + cell_h - 38), source_path.stem, fill=(210, 233, 239, 255))
        draw.rectangle((x, y, x + cell_w - 1, y + cell_h - 1), outline=(62, 113, 127, 255), width=2)

    preview_path = batch_dir / "review_10.png"
    sheet.convert("RGB").save(preview_path, "PNG", optimize=True)
    print(f"BIOME={args.biome} GROUP={args.group} GENERATED={len(previews)}")
    print(f"CANDIDATES={batch_dir}")
    print(f"PREVIEW={preview_path}")
    for source_path, _ in previews:
        print(source_path.relative_to(SOURCE_ROOT).as_posix())


if __name__ == "__main__":
    main()
