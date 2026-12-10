extends SceneTree
## CI check: loads every level of a campaign and runs each for a few seconds so
## runtime errors show up in the log. Needs the ROM-generated assets.
## Usage: godot --headless --fixed-fps 60 --path . -s tools/ci/level_sweep.gd -- [SMB1|SMBLL|SMBS] [seconds]
var levels: Array[String] = []
var idx := -1
var frames := 0
var seconds := 3

func _init() -> void:
	process_frame.connect(_go, CONNECT_ONE_SHOT)

func _go() -> void:
	var args := OS.get_cmdline_user_args()
	var campaign := args[0] if args.size() > 0 else "SMB1"
	seconds = int(args[1]) if args.size() > 1 else 3
	for w in range(1, 14):
		for l in range(1, 5):
			var path := "res://Scenes/Levels/%s/World%d/%d-%d.tscn" % [campaign, w, w, l]
			if ResourceLoader.exists(path):
				levels.append(path)
	root.get_node("Global").current_campaign = campaign
	root.get_node("Global").current_game_mode = 1 # Global.GameMode.CAMPAIGN
	physics_frame.connect(_tick)

func _tick() -> void:
	frames += 1
	if idx >= 0 and frames < seconds * 60:
		return
	idx += 1
	frames = 0
	if idx >= levels.size():
		print("SWEEP DONE: %d levels" % levels.size())
		quit()
		return
	print("LEVEL ", levels[idx].get_file())
	change_scene_to_file(levels[idx])
