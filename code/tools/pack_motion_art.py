"""打包关卡使用的像素动作、机关与对应的一次性音效。"""
from pathlib import Path
from shutil import copyfile
from PIL import Image

ROOT = Path(__file__).resolve().parents[2]
ART = ROOT / "art"
OUT = ROOT / "code/assets/art"
CLIPS = ["standing/idle", "running/loop", "squatting/enter", "squatting/hold",
         "squatting/walk", "squatting/exit", "pull_push/push_start", "pull_push/push_loop",
         "pull_push/push_hold", "pull_push/push_end", "jumping/rise", "jumping/apex",
         "jumping/fall", "dashing/burst", "squatting/walk_start", "squatting/walk_stop",
         "pull_push/push_once", "pull_push/pull_once", "pressing/tap", "climbing/loop"]

def actors():
    atlas = Image.new("RGBA", (64 * 9, 64 * len(CLIPS) * 2))
    for side, world in enumerate(["outer", "inner"]):
        for row, clip in enumerate(CLIPS):
            group, motion = clip.split("/")
            frames = sorted((ART / "chatactors" / group / world / motion).glob("*.png"))
            assert 0 < len(frames) <= 9
            for col, frame in enumerate(frames):
                img = Image.open(frame).convert("RGBA")
                if side:
                    img.putalpha(img.getchannel("A").point(lambda a: min(255, round(a * 1.65))))
                atlas.paste(img, (col * 64, (side * len(CLIPS) + row) * 64))
    atlas.save(OUT / "actor_motion.png", optimize=True)

DEVICES = {
    "crate": ("idle sliding", 12),
    "lever": ("off on switch_on switch_off", 20),
    "button": ("up used press release", 24),
    "pressure_plate": ("up down press release", 18),
    "sliding_door": ("closed open opening closing", 20),
    "bridge": ("retracted extended deploy retract", 18),
    "spikes": ("armed safe arm disarm", 20),
    "optic_emitter": ("glow", 10),
    "optic_prism": ("angle_a angle_b rotate_a_to_b rotate_b_to_a", 24),
    "optic_mirror": ("angle_a angle_b rotate_a_to_b rotate_b_to_a", 24),
    "optic_receiver": ("dark lit light_up dim", 18),
}

def device(name, clips, fps, world, aliases=None):
    dest = OUT / "mechanisms"
    dest.mkdir(exist_ok=True)
    base = name + "_" + world
    source = ART / "items" / name / ("scene_" + world)
    aliases = aliases or {}
    clips = [(clip, sorted(source.glob(aliases.get(clip, clip) + "_[0-9][0-9].png"))) for clip in clips.split()]
    w, h = Image.open(clips[0][1][0]).size
    atlas = Image.new("RGBA", (max(len(files) for _, files in clips) * w, len(clips) * h))
    res = ['[gd_resource type="SpriteFrames" format=3]', '',
           f'[ext_resource type="Texture2D" path="res://assets/art/mechanisms/{base}.png" id="atlas"]', '']
    anims = []
    for row, (clip, files) in enumerate(clips):
        assert files, (name, clip)
        entries = []
        for col, path in enumerate(files):
            img = Image.open(path).convert("RGBA")
            assert img.size == (w,h)
            atlas.paste(img, (w*col,h*row))
            ref = f"{clip}_{col}"
            res += [f'[sub_resource type="AtlasTexture" id="{ref}"]', 'atlas = ExtResource("atlas")',
                    f'region = Rect2({w*col}, {h*row}, {w}, {h})', '']
            entries.append(f'{{"duration": 1.0, "texture": SubResource("{ref}")}}')
        loop = "true" if clip in ["glow", "sliding", "moving", "strained", "matched"] else "false"
        anims.append(f'{{"frames": [{", ".join(entries)}], "loop": {loop}, "name": &"{clip}", "speed": {fps}.0}}')
    atlas.save(dest / (base+".png"), optimize=True)
    res += ['[resource]', 'animations = [' + ',\n'.join(anims) + ']']
    (dest / (base+".tres")).write_text('\n'.join(res)+'\n', encoding='utf-8')

def room_tiles():
    # Each row is one world. Columns follow the sequence used by the room device.
    sheets = {
        "wall": ("items/breakable_wall/scene_{}", ["tile_00"] + [f"breaking_{i:02}" for i in range(5)]),
        "floor": ("items/fragile_floor/scene_{}", ["tile_solo_00", "tile_left_00", "tile_center_00", "tile_right_00"]
                  + [f"warning_{i:02}" for i in range(4)] + [f"collapse_{i:02}" for i in range(5)]),
        "ladder": ("scenes/scene_{}/architecture/ladders", ["top_00", "middle_00", "foot_00"]),
        "one_way": ("scenes/scene_{}/terrain/one_way_platform", ["left_00", "center_00", "right_00"]),
        "rack": ("scenes/scene_{}/architecture", ["grates/left_00", "grates/center_00",
                 "grates/right_00", "support_beams/joint_00"]),
    }
    for name, (folder, columns) in sheets.items():
        sheet = Image.new("RGBA", (32 * len(columns), 128))
        for row, world in enumerate(("lab", "live", "store", "inner")):
            for column, frame in enumerate(columns):
                with Image.open(ART / folder.format(world) / (frame + ".png")) as image:
                    assert image.size == (32, 32), frame
                    sheet.paste(image.convert("RGBA"), (32 * column, 32 * row))
        sheet.save(OUT / "mechanisms/grid" / (name + "_tiles.png"), optimize=True)

def strip(folder, states, destination):
    frames = [Image.open(folder / (state + "_00.png")).convert("RGBA") for state in states.split()]
    width, height = frames[0].size
    sheet = Image.new("RGBA", (width * len(frames), height))
    for i, frame in enumerate(frames):
        assert frame.size == (width, height)
        sheet.paste(frame, (i * width, 0))
    sheet.save(destination, optimize=True)

def warehouse():
    dest = OUT / "mechanisms/warehouse"
    dest.mkdir(exist_ok=True, parents=True)
    for world in ["inner", "store"]:
        device("freight_scale", "up down press release", 18, world, {"press":"down", "release":"up"})
        device("receipt_window", "up used press release", 18, world,
               {"up":"blank", "used":"stamped", "press":"stamped", "release":"blank"})
    device("receipt_press", "up used press release", 18, "store",
           {"up":"ready", "used":"stamped", "press":"stamped", "release":"ready"})
    strips = {
        "scale_dial": ("zero load", ["store", "inner"]),
        "watch_indicator": ("vacant occupied", ["store", "inner"]),
        "freight_carriage": ("docked moving", ["store"]),
        "docking_pin": ("inserted withdrawn", ["store"]),
        "spring_pad": ("rest compressed rebound", ["inner", "store"]),
        "inspection_counter": ("empty one two", ["store"]),
        "transfer_hatch": ("locked ready occupied", ["store"]),
        "hook_tag": ("idle", ["store"]), "lead_seal": ("idle", ["inner"]), "stock_tag": ("idle", ["inner", "store"]),
    }
    for name, (states, worlds) in strips.items():
        for world in worlds:
            source = ART / "items" / name / ("scene_" + world)
            strip(source, states, dest / f"{name}_{world}.png")
    copyfile(ART / "items/rail_pin/scene_store/loose_00.png", dest / "rail_pin_store.png")
    for name, world in [("upper_berth_sign","store"), ("lower_berth_sign","store"),
                        ("toolbox_packet","store"), ("wheel_note","inner"), ("dispatch_terminal","store")]:
        copyfile(ART / "scenes" / ("scene_" + world) / "props" / name / "idle_00.png", dest / (name + ".png"))

def basins():
    source = ART / "items/basin"
    dest = OUT / "mechanisms/basin"
    dest.mkdir(exist_ok=True, parents=True)
    for name, zone in (("tank", "scene_live"), ("furnace", "scene_inner")):
        copyfile(source / zone / f"{name}_00.png", dest / f"{name}.png")
    for name, zone, height in (("water", "scene_live", 44), ("flame", "scene_inner", 64), ("steam", "scene_inner", 32)):
        sheet = Image.new("RGBA", (64 * 8, height))
        for index in range(8):
            frame = source / zone / f"{name}_{index:02}.png"
            with Image.open(frame) as image:
                assert image.size == (64, height), frame
                sheet.paste(image.convert("RGBA"), (64 * index, 0))
        sheet.save(dest / f"{name}.png", optimize=True)

if __name__ == "__main__":
    for family, clips, fps, worlds in [
        ("tuning_dial", "notch_0 notch_1 notch_2 step matched", 20, ["lab", "inner"]),
        ("timed_switch", "ready trigger countdown expired", 24, ["lab"]),
        ("coupled_anchor", "idle engage strained settle", 20, ["lab", "inner"]),
        ("moving_wall", "idle moving", 12, ["store", "inner"]),
        ("key", "available collect collected", 20, ["live"]),
    ]:
        for world in worlds:
            device(family, clips, fps, world)
    device("door_lock", "up press used release", 20, "live",
           {"up": "locked", "press": "unlock", "used": "unlocked", "release": "relock"})
    device("rail_pin", "up press used release", 20, "store",
           {"up": "empty", "press": "inserted", "used": "inserted", "release": "empty"})
    gravity = ART / "items/gravity_field/scene_inner"
    strip(gravity, "dark powered", OUT / "mechanisms/gravity_field_inner.png")
    copyfile(gravity / "rise_00.png", OUT / "mechanisms/gravity_particle_inner.png")
    for family in ("projection_head", "filter_holder", "diffraction_grating"):
        copyfile(ART / "items" / family / "scene_lab/idle_00.png", OUT / f"mechanisms/{family}_lab.png")
    for folder, tile, filename in [("grates", "solo_00", "start_grille"), ("windows", "frame_solo_00", "observation_window")]:
        copyfile(ART / "scenes/scene_lab/architecture" / folder / (tile + ".png"),
                 OUT / "mechanisms/grid" / (filename + ".png"))
    warehouse()
    basins()
    room_tiles()
    actors()
    frames = ART / "scenes/scene_lab/architecture/doorway/frame"
    portal = Image.new("RGBA", (96, 96))
    for col, cap in enumerate(["left", "middle", "right"]):
        portal.paste(Image.open(frames/f"lintel_{cap}_00.png"), (col * 32, 0))
    for row, part in enumerate(["middle", "bottom"], start=1):
        jamb = Image.open(frames/f"jamb_{part}_00.png")
        portal.paste(jamb, (0, row * 32))
        portal.paste(jamb.transpose(Image.Transpose.FLIP_LEFT_RIGHT), (64, row * 32))
    portal.save(OUT/"reference/portal.png")
    copyfile(ART/"scenes/scene_inner/architecture/lift_shafts/bumper_00.png", OUT/"reference/lift_bumper.png")
    for name, (clips, fps) in DEVICES.items():
        for world in ["lab", "inner", "live", "store"]:
            device(name, clips, fps, world)
    sounds = ROOT / "code/assets/audio/sfx/mechanisms"
    sounds.mkdir(exist_ok=True, parents=True)
    for name, states in {"crate":"slide_start slide_stop", "lever":"switch_off switch_on", "button":"press release", "pressure_plate":"press release",
                         "sliding_door":"opening closing", "bridge":"deploy retract", "spikes":"arm disarm",
                         "optic_mirror":"rotate", "optic_receiver":"light_up dim", "record":"open close"}.items():
        for state in states.split():
            folder = ROOT/"music/sfx/mechanisms"/name/state
            dest = sounds/name/state
            dest.mkdir(exist_ok=True, parents=True)
            copyfile(sorted(folder.glob("*.wav"))[0], dest/"cue.wav")
    (OUT / "interface").mkdir(exist_ok=True)
    copyfile(ART/"interface/archive_paper.png", OUT/"interface/archive_paper.png")

