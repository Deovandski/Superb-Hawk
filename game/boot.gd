extends Control
## Picks which game to run. One Godot export holds both, so the website loads one engine and one pack:
##   game.html?v=1  -> v1, the 2014 game ported as it was
##   game.html?v=2  -> v2, the game the 2014 design asked for
## On a desktop run, pass `-- --v=1` or `-- --v=2`; with neither, a small chooser shows.

const V1 := "res://v1/game1.tscn"
const V2 := "res://v2/main.tscn"


func _ready() -> void:
	var which := _requested()
	if which == "1":
		get_tree().change_scene_to_file.call_deferred(V1)
	elif which == "2":
		get_tree().change_scene_to_file.call_deferred(V2)
	else:
		_build_chooser()


func _requested() -> String:
	for arg in OS.get_cmdline_user_args():
		if arg.begins_with("--v="):
			return arg.substr(4)
	if OS.has_feature("web"):
		var v = JavaScriptBridge.eval("new URLSearchParams(window.location.search).get('v') || ''", true)
		return str(v)
	return ""


func _build_chooser() -> void:
	var bg := ColorRect.new()
	bg.color = Color("0e131c")
	bg.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(bg)
	var box := VBoxContainer.new()
	box.set_anchors_preset(Control.PRESET_CENTER)
	box.position = Vector2(300, 150)
	box.custom_minimum_size = Vector2(200, 0)
	box.add_theme_constant_override("separation", 16)
	add_child(box)
	var title := Label.new()
	title.text = "Superb Hawk"
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title.add_theme_font_size_override("font_size", 28)
	box.add_child(title)
	for pair in [["v1 (2014 port)", V1], ["v2 (full game)", V2]]:
		var b := Button.new()
		b.text = pair[0]
		b.custom_minimum_size = Vector2(200, 48)
		var path: String = pair[1]
		b.pressed.connect(func(): get_tree().change_scene_to_file(path))
		box.add_child(b)
