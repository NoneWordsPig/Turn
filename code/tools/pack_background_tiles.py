"""Pack TURN's 96 px wall tiles and transparent decorations into Godot atlases."""

from pathlib import Path

from PIL import Image

ROOT = Path(__file__).resolve().parents[2]
SOURCE = ROOT / "art/scenes"
OUTPUT = ROOT / "code/assets/art/background/modules"
TILE = 96

# Keep this order: saved TileMapLayer cells refer to these atlas coordinates.
REGIONS = {
    "live": (
        "oak_slats", "enamel_panel", "acoustic_fabric", "wood_batten",
        "pothos", "cup_rail", "work_towel", "crew_porthole",
    ),
    "lab": (
        "instrument_bay", "smoked_glass", "acoustic_ribs", "ceramic_lid",
        "sample_rack", "calibration_disk", "tied_curtain", "paper_trace",
    ),
    "store": (
        "rolled_steel", "ribbed_iron", "service_recess", "vent_mesh",
        "cargo_webbing", "cable_reel", "hook_rail", "fuse_bank",
    ),
    "inner": (
        "basalt_slabs", "cleft_column", "stone_hollow", "slate_strata",
        "chipped_torus", "crystal_filaments", "slate_fan", "echo_disk",
    ),
}


def pack(region, names):
    source = SOURCE / f"scene_{region}" / "background/modules"
    atlas = Image.new("RGBA", (TILE * 4, TILE * 2))
    for index, name in enumerate(names):
        path = source / f"{name}.png"
        with Image.open(path) as image:
            if image.size != (TILE, TILE):
                raise ValueError(f"{path}: expected {TILE} × {TILE} pixels")
            tile = image.convert("RGBA")
            low, high = tile.getchannel("A").getextrema()
            if index < 4 and low != 255:
                raise ValueError(f"{path}: wall panels must cover the entire cell")
            if index >= 4 and (low != 0 or high == 0):
                raise ValueError(f"{path}: decorations need a cutout on transparent pixels")
            atlas.paste(tile, (index % 4 * TILE, index // 4 * TILE))
    atlas.save(OUTPUT / f"{region}.png", optimize=True)


if __name__ == "__main__":
    OUTPUT.mkdir(parents=True, exist_ok=True)
    for region, names in REGIONS.items():
        pack(region, names)
