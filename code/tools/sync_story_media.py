"""Sync the story soundtrack, character cues, chapter plates and memory stills."""
from pathlib import Path
from shutil import copyfile
from sync_cutscene_art import sync as sync_cutscene_art

ROOT = Path(__file__).resolve().parents[2]
ASSETS = ROOT / "code/assets"
ZONES = {"生活区": "living", "实验区1": "lab", "仓库区": "storage", "实验区2": "return_lab"}
SHOTS = {
    "living_to_lab": ["03_k14_survey", "07_suspended_probe"],
    "lab_to_warehouse": ["03_hydraulic_clamp", "08_blank_identity"],
    "warehouse_to_lab_return": ["05_network_return", "12_independent_lamp"],
}

def copy(source, dest):
    dest.parent.mkdir(exist_ok=True, parents=True)
    copyfile(source, dest)

if __name__ == "__main__":
    sync_cutscene_art()
    for plate in (ROOT/"art/story_backgrounds").glob("*.png"):
        copy(plate, ASSETS/"art/story"/plate.name)
    for folder, zone in ZONES.items():
        for track in sorted((ROOT/"music/bgm"/folder).glob("*.mp3")):
            copy(track, ASSETS/"audio/bgm"/zone/track.name)
    ending = "Beneath_the_Wooden_Bough.mp3"
    copy(ROOT/"music/bgm/片尾曲"/ending, ASSETS/"audio/bgm/ending"/ending)
    for event in (ROOT/"music/sfx/character").glob("*/*"):
        choices = sorted(event.glob("*.wav"))
        if choices:
            # Metal / hard flooring uses the existing stone take.
            selected = choices[2] if event.name in ("footstep", "land") else choices[0]
            copy(selected, ASSETS/"audio/sfx/character"/event.parent.name/(event.name+".wav"))
    props = {
        "glass": "items/optic_mirror/scene_live/angle_a_00.png",
        "switchboard": "items/tuning_dial/scene_inner/notch_0_00.png",
        "probe": "cutscenes/shared/sprites/measurement_probe.png",
        "clamp": "cutscenes/shared/sprites/hydraulic_clamp.png",
        "independent_lamp": "cutscenes/shared/sprites/green_indicator.png",
    }
    for name, relative in props.items():
        copy(ROOT/"art"/relative, ASSETS/"art/story/props"/(name+".png"))
    for sequence, stills in SHOTS.items():
        for still in stills:
            copy(ROOT/"art/cutscenes"/sequence/"shots"/(still+".png"), ASSETS/"art/story/memories"/(still+".png"))
