extends RefCounted
## Read the repository's source PNGs. Test scenes can be run from an intact checkout.

const SURFACE_SKINS := ["scene_live", "scene_lab", "scene_store"]
const INNER_SKIN := "scene_inner"
const SKIN_NAMES := {"scene_live": "生活区", "scene_lab": "实验区", "scene_store": "仓库区", "scene_inner": "里侧"}
const PART_NAMES := {
	"lever": "拉杆", "button": "按钮", "key": "钥匙", "door_lock": "锁",
	"sliding_door": "滑门", "crate": "箱子", "pressure_plate": "压板", "bridge": "桥",
	"spikes": "尖刺", "record": "记录", "optic_emitter": "光源", "optic_mirror": "反光镜",
	"optic_prism": "棱镜", "optic_receiver": "接收器", "coupled_anchor": "耦合锚点",
	"timed_switch": "定时开关", "tuning_dial": "调谐轮", "moving_wall": "可动墙",
	"breakable_wall": "易碎墙", "fragile_floor": "易碎地板",
}
const PREVIEW_ONLY := ["coupled_anchor", "timed_switch", "tuning_dial", "moving_wall", "breakable_wall", "fragile_floor"]
const FRAME_RATES := {
	"switch_on": 20, "switch_off": 20, "press": 18, "release": 18, "collect": 16,
	"unlock": 20, "relock": 20, "opening": 20, "closing": 20, "open": 16,
	"deploy": 18, "retract": 18, "arm": 20, "disarm": 20, "glow": 10,
	"rotate_a_to_b": 24, "rotate_b_to_a": 24, "light_up": 18, "dim": 18,
	"engage": 20, "settle": 20, "trigger": 24, "step": 20, "matched": 10,
	"breaking": 18, "collapse": 18,
}
const LOOP_CLIPS := ["sliding", "glow", "strained", "matched", "moving", "warning"]

var source_root := ProjectSettings.globalize_path("res://../art").simplify_path()
var textures := {}
var frame_sets := {}


func texture(path: String) -> Texture2D:
	if not textures.has(path):
		var full_path := source_root.path_join(path)
		var image := Image.load_from_file(full_path) if FileAccess.file_exists(full_path) else null
		textures[path] = ImageTexture.create_from_image(image) if image and not image.is_empty() else null
	return textures[path]


func part_frames(part: String, skin: String) -> SpriteFrames:
	var folder := "items/%s/%s" % [part, skin]
	if frame_sets.has(folder):
		return frame_sets[folder]

	var clips := {}
	var files := DirAccess.get_files_at(source_root.path_join(folder))
	files.sort()
	for file in files:
		if not file.ends_with(".png") or file.length() < 8:
			continue
		var frame_suffix := file.get_basename().right(3)
		if not frame_suffix.begins_with("_") or not frame_suffix.right(2).is_valid_int():
			continue
		var clip := file.get_basename().left(-3)
		if not clips.has(clip):
			clips[clip] = []
		clips[clip].append(folder.path_join(file))

	var frames := SpriteFrames.new()
	frames.remove_animation(&"default")
	for clip: String in clips:
		var fps: float = 24.0 if part == "button" and clip in ["press", "release"] else FRAME_RATES.get(clip, 12.0)
		_add_clip(frames, clip, clips[clip], fps, clip in LOOP_CLIPS)
	frame_sets[folder] = frames
	return frames


func character_frames(world: String) -> SpriteFrames:
	var frames := SpriteFrames.new()
	frames.remove_animation(&"default")
	for spec: Array in [["standing", "idle", 5, true], ["running", "start", 36, false], ["running", "loop", 18, true], ["running", "stop", 36, false]]:
		var folder := "chatactors/%s/%s/%s" % [spec[0], world, spec[1]]
		var paths: Array[String] = []
		var files := DirAccess.get_files_at(source_root.path_join(folder))
		files.sort()
		for file in files:
			if file.ends_with(".png"):
				paths.append(folder.path_join(file))
		_add_clip(frames, spec[1], paths, spec[2], spec[3])
	return frames


func _add_clip(frames: SpriteFrames, clip: String, paths: Array, fps: float, loops: bool) -> void:
	frames.add_animation(clip)
	frames.set_animation_speed(clip, fps)
	frames.set_animation_loop(clip, loops)
	for path: String in paths:
		var frame_texture := texture(path)
		if frame_texture:
			frames.add_frame(clip, frame_texture)
