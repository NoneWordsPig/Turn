extends AudioStreamPlayer2D

const CUES := {
	"step": preload("res://assets/audio/sfx/character/running/footstep.wav"),
	"jump": preload("res://assets/audio/sfx/character/jumping/takeoff.wav"),
	"land": preload("res://assets/audio/sfx/character/jumping/land.wav"),
	"dash": preload("res://assets/audio/sfx/character/dashing/start.wav"),
	"recover": preload("res://assets/audio/sfx/character/dashing/recover.wav"),
	"wall": preload("res://assets/audio/sfx/character/dashing/wall_hit.wav"),
	"grip": preload("res://assets/audio/sfx/character/pull_push/grip.wav"),
	"effort": preload("res://assets/audio/sfx/character/pull_push/effort.wav"),
	"release": preload("res://assets/audio/sfx/character/pull_push/release.wav"),
	"inner": preload("res://assets/audio/sfx/character/control_handoff/to_inner.wav"),
	"outer": preload("res://assets/audio/sfx/character/control_handoff/to_outer.wav"),
	"respawn": preload("res://assets/audio/sfx/character/respawn/return.wav"),
	"ladder": preload("res://assets/audio/sfx/character/climbing/ladder_step.wav")
}
var stride := 0.0
var pushing := false
var braced := false

func reset_stride() -> void:
	stride = 0.0
	pushing = false
	braced = false

func cue(id: String, quiet := false) -> void:
	if not is_visible_in_tree():
		return
	stream = CUES[id]
	volume_db = -18.0 if quiet else -11.0
	play()

func ground_motion(distance: float, grounded: bool, crouching: bool, contact: bool, moving: bool) -> void:
	if contact != pushing:
		cue("grip" if contact else "release")
		pushing = contact
	if contact and not moving and not braced:
		cue("effort")
	braced = contact and not moving
	if grounded and distance > 0.05:
		stride += distance
		if stride >= (34.0 if crouching else 54.0):
			stride = 0
			cue("step", crouching or pushing)
	else:
		stride = 0
