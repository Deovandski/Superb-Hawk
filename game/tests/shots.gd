extends Node
## Visual check, run under a display (or xvfb):
##   godot --path game --rendering-driver opengl3 res://tests/shots.tscn -- --scene=res://v1/game1.tscn --out=/tmp/shots --plan=v1
## Feeds the game pointer input on a script and saves screenshots. Not part of the export.

var out := "/tmp/shots"
var plan := "v1"
var game: Node
var t := 0.0
var steps: Array = []
var holding := false
var invulnerable := false


func _ready() -> void:
	var scene := "res://v1/game1.tscn"
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--scene="): scene = a.substr(8)
		elif a.begins_with("--out="): out = a.substr(6)
		elif a.begins_with("--plan="): plan = a.substr(7)
		elif a == "--invulnerable": invulnerable = true
	DirAccess.make_dir_recursive_absolute(out)
	game = load(scene).instantiate()
	add_child(game)
	steps = _plan(plan)


func _plan(name: String) -> Array:
	# [time, action, arg]
	match name:
		"v1":
			return [[1.0, "shot", "menu"], [1.2, "click", Vector2(250, 360)], [1.4, "release", null],
				[3.0, "shot", "play1"], [3.0, "hold", Vector2(400, 240)], [3.6, "release", null],
				[6.0, "shot", "play2"], [6.2, "hold", Vector2(400, 240)], [6.5, "release", null],
				[9.0, "shot", "play3"], [9.1, "hold", Vector2(400, 240)], [9.4, "release", null],
				[14.0, "shot", "play4"], [20.0, "shot", "play5"], [40.0, "shot", "play6"], [70.0, "shot", "play7"],
				[71.0, "key", KEY_ESCAPE], [72.0, "click", Vector2(500, 360)], [72.2, "release", null], [73.5, "shot", "tutorial"],
				[74.0, "quit", null]]
		"v1-gameover":
			var st := [[1.0, "click", Vector2(250, 360)], [1.2, "release", null]]
			for i in 30:
				st.append([10.0 + i * 10.0, "shot", "go%02d" % i])
			st.append([305.0, "quit", null])
			return st
		"v2":
			var steps := [[1.5, "shot", "menu"], [1.8, "click", Vector2(250, 360)], [1.9, "release", null], [2.6, "shot", "tut1"],
				[2.8, "click", Vector2(237, 432)], [2.9, "release", null], [3.4, "shot", "tut2"],
				[3.6, "click", Vector2(237, 432)], [3.7, "release", null], [4.2, "shot", "tut3"],
				[4.4, "click", Vector2(237, 432)], [4.5, "release", null], [5.0, "shot", "tut4"],
				[5.2, "click", Vector2(237, 432)], [5.3, "release", null]]
			var tt := 6.0
			var n := 0
			while tt < 150.0:
				tt += 3.0
				n += 1
				steps.append([tt, "shot", "fly%03d" % n])
			steps.sort_custom(func(a, b): return a[0] < b[0])
			steps.append([150.5, "shot", "end"])
			steps.append([151.0, "quit", null])
			return steps
		_:
			return [[1.0, "shot", "a"], [3.0, "click", Vector2(400, 240)], [3.2, "release", null], [5.0, "shot", "b"], [6.0, "quit", null]]


func _process(delta: float) -> void:
	t += delta
	if plan == "v2" and "world" in game and game.world != null:
		game.world.autopilot = true
		game.world.test_invulnerable = invulnerable
	while steps.size() and steps[0][0] <= t:
		var s = steps.pop_front()
		match s[1]:
			"shot":
				await RenderingServer.frame_post_draw
				get_viewport().get_texture().get_image().save_png("%s/%s.png" % [out, s[2]])
			"click", "hold":
				_mouse(s[2], true)
			"release":
				_mouse(get_viewport().get_mouse_position(), false)
			"key":
				var e := InputEventKey.new(); e.keycode = s[2]; e.pressed = true
				Input.parse_input_event(e)
			"quit":
				get_tree().quit()


func _mouse(p: Vector2, down: bool) -> void:
	var m := InputEventMouseMotion.new(); m.position = p; m.global_position = p
	Input.parse_input_event(m)
	Input.warp_mouse(p)
	var e := InputEventMouseButton.new()
	e.button_index = MOUSE_BUTTON_LEFT; e.pressed = down; e.position = p; e.global_position = p
	if down: e.button_mask = MOUSE_BUTTON_MASK_LEFT
	Input.parse_input_event(e)
