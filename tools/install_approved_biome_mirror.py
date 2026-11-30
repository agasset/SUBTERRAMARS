"""Install recolored copies of the approved Oxidized-derived sprite set.

The source list is the reviewed mirror set in crystalline_mirror_v2; biome
exclusives and shared equipment are deliberately not included.
"""

from __future__ import annotations

import argparse
from pathlib import Path
import sys

from PIL import Image

ROOT = Path(__file__).resolve().parents[1]
sys.path.insert(0, str(ROOT / "tools"))
from generate_biome_mirror_batch import discover_sources, recolor  # noqa: E402


def main() -> None:
    parser = argparse.ArgumentParser()
    parser.add_argument("--biome", choices=["glacial", "gardens", "geothermal", "biological", "threshold", "core"], required=True)
    parser.add_argument("--output", default=None)
    args = parser.parse_args()

    output_root = Path(args.output) if args.output else ROOT / "assets" / "sprites" / f"{args.biome}_mirror_v1"
    sources = discover_sources("all")
    if not sources:
        raise SystemExit("No reviewed Oxidized-derived sprite sources found")

    installed = 0
    for source_path in sources:
        relative = source_path.relative_to(ROOT / "assets" / "sprites")
        # R1 is the duplicated reference sample; the approved wall set starts at R2.
        if relative.as_posix() == "walls/oxidized_hd/R1_basica.png":
            continue
        # This ambient pit set was explicitly excluded from the approved mirrors.
        if relative.as_posix().startswith("ambient_variants/oxidized/pit_"):
            continue
        destination = output_root / relative
        destination.parent.mkdir(parents=True, exist_ok=True)
        recolor(Image.open(source_path), source_path.as_posix(), args.biome).save(destination, "PNG", optimize=True)
        installed += 1
    duplicate_reference = output_root / "walls" / "oxidized_hd" / "R1_basica.png"
    if duplicate_reference.exists():
        duplicate_reference.unlink()
    for rejected_pit in (output_root / "ambient_variants" / "oxidized").glob("pit_*.png"):
        rejected_pit.unlink()
    print(f"BIOME={args.biome} INSTALLED={installed}")
    print(f"OUTPUT={output_root}")


if __name__ == "__main__":
    main()
