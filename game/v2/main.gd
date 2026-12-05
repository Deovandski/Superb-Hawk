extends Control
## Superb Hawk v2: menus around the flight. The main menu keeps the 2014 picture and buttons; behind them now are the
## things the 2014 design planned: Challenges, Credits, the Hawk Market, music and sound switches, and sharing a score.

const ExperimentalBanner := preload("res://experimental_banner.gd")
const Data := preload("res://v2/data.gd")
const Art := preload("res://v2/art.gd")
const WorldScript := preload("res://v2/world.gd")
const AudioScript := preload("res://v2/audio.gd")

var title_font: Font = preload("res://fonts/ArchivoBlack-Regular.ttf")
var body_font: Font = preload("res://fonts/FiraSans-Regular.ttf")
var bold_font: Font = preload("res://fonts/FiraSans-Bold.ttf")

var audio: Node
var screen: Control
var world: Node2D
var pause_layer: Control
var last_result := {}
## Textures drawn by hand must be kept referenced: one loaded inside a draw call and dropped right away is freed before
## the frame is shown, and draws as a white box.
var tex_cache := {}
var shared_this_result := false
## Which screen is showing ("menu", "market", "challenges", "tutorial", "credits", "game_over", "flight"), and what Esc
## or Backspace does there. v0.9 added "Back button in every state" for the phone's Back button (#6).
var screen_name := ""
var back_action := Callable()


func _ready() -> void:
	_fill(self)
	process_mode = Node.PROCESS_MODE_ALWAYS
	# Fira Sans and Archivo Black have no ● ○ ✓ (the market's level dots, finished challenges). On a desktop the
	# system fills them in, but a browser has no system fonts for Godot, so they showed as boxes. DejaVu Sans Mono has them.
	var symbols: Font = preload("res://fonts/DejaVuSansMono-Bold.ttf")
	for f in [title_font, body_font, bold_font]:
		f.fallbacks = [symbols]
	theme = _make_theme()
	audio = AudioScript.new()
	audio.process_mode = Node.PROCESS_MODE_ALWAYS
	add_child(audio)
	show_menu()


# ================================================================ theme and widgets

## Make a control cover the whole 800x480 game, whatever its parent is.
func _fill(c: Control) -> void:
	c.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	c.position = Vector2.ZERO
	c.size = Vector2(800, 480)

func _make_theme() -> Theme:
	var th := Theme.new()
	th.default_font = body_font
	th.default_font_size = 17
	var normal := _box(Color("e8df4e"), Color("8a8420"))
	var hover := _box(Color("f5ee7a"), Color("8a8420"))
	var pressed := _box(Color("c9bf2c"), Color("6b6618"))
	var disabled := _box(Color("b8b49a"), Color("7d7a66"))
	for k in ["normal", "focus"]:
		th.set_stylebox(k, "Button", normal)
	th.set_stylebox("hover", "Button", hover)
	th.set_stylebox("pressed", "Button", pressed)
	th.set_stylebox("disabled", "Button", disabled)
	var focus := normal.duplicate()
	focus.border_color = Color.WHITE
	th.set_stylebox("focus", "Button", focus)
	for k in ["font_color", "font_hover_color", "font_pressed_color", "font_focus_color"]:
		th.set_color(k, "Button", Color("1b1a10"))
	th.set_color("font_disabled_color", "Button", Color("55533f"))
	th.set_font("font", "Button", bold_font)
	th.set_color("font_color", "Label", Color.WHITE)
	var panel := StyleBoxFlat.new()
	panel.bg_color = Color(0.05, 0.08, 0.13, 0.86)
	panel.set_corner_radius_all(14)
	panel.set_border_width_all(2)
	panel.border_color = Color(1, 1, 1, 0.18)
	panel.content_margin_left = 18
	panel.content_margin_right = 18
	panel.content_margin_top = 14
	panel.content_margin_bottom = 14
	th.set_stylebox("panel", "PanelContainer", panel)
	return th


func _box(bg: Color, border: Color) -> StyleBoxFlat:
	var b := StyleBoxFlat.new()
	b.bg_color = bg
	b.border_color = border
	b.set_border_width_all(3)
	b.set_corner_radius_all(40)
	b.content_margin_left = 18
	b.content_margin_right = 18
	b.content_margin_top = 6
	b.content_margin_bottom = 6
	b.shadow_color = Color(0, 0, 0, 0.35)
	b.shadow_size = 3
	return b


func _button(text: String, cb: Callable, min_size := Vector2(160, 44)) -> Button:
	var b := Button.new()
	b.text = text
	b.custom_minimum_size = min_size
	b.pressed.connect(func():
		audio.sfx("click")
		cb.call())
	return b


func _label(text: String, size := 17, font: Font = null, color := Color.WHITE) -> Label:
	var l := Label.new()
	l.text = text
	l.add_theme_font_size_override("font_size", size)
	if font:
		l.add_theme_font_override("font", font)
	l.add_theme_color_override("font_color", color)
	l.add_theme_color_override("font_shadow_color", Color(0, 0, 0, 0.6))
	l.add_theme_constant_override("shadow_offset_x", 2)
	l.add_theme_constant_override("shadow_offset_y", 2)
	return l


func _clear() -> void:
	if screen:
		screen.queue_free()
		screen = null
	if world:
		world.queue_free()
		world = null
	if pause_layer:
		pause_layer.queue_free()
		pause_layer = null
	get_tree().paused = false


func _new_screen(bg_path := "res://original/Menu Images/MainMenu -- V2.png", dim := 0.0) -> Control:
	_clear()
	back_action = Callable()
	screen = Control.new()
	add_child(screen)
	_fill(screen)
	var bg := TextureRect.new()
	bg.texture = load(bg_path)
	bg.position = Vector2.ZERO
	bg.size = Vector2(800, 500)
	bg.stretch_mode = TextureRect.STRETCH_SCALE
	screen.add_child(bg)
	if dim > 0.0:
		var shade := ColorRect.new()
		shade.color = Color(0, 0, 0, dim)
		screen.add_child(shade)
		_fill(shade)
	return screen


## A 2014 menu button picture as a button, pulsing while the pointer is over it (like cButton did).
func _picture_button(path: String, pos: Vector2, label: String, cb: Callable) -> TextureButton:
	var b := TextureButton.new()
	b.texture_normal = load(path)
	b.ignore_texture_size = true
	b.stretch_mode = TextureButton.STRETCH_SCALE
	b.position = pos
	b.size = Vector2(200, 120)
	b.tooltip_text = label
	b.focus_mode = Control.FOCUS_ALL
	b.pressed.connect(func():
		audio.sfx("click")
		cb.call())
	var tw: Array = [null]
	var start_pulse := func():
		tw[0] = b.create_tween().set_loops()
		tw[0].tween_property(b, "modulate", Color(1.35, 1.35, 1.2), 0.45)
		tw[0].tween_property(b, "modulate", Color.WHITE, 0.45)
	var stop_pulse := func():
		if tw[0]:
			tw[0].kill()
		b.modulate = Color.WHITE
	b.mouse_entered.connect(start_pulse)
	b.focus_entered.connect(start_pulse)
	b.mouse_exited.connect(stop_pulse)
	b.focus_exited.connect(stop_pulse)
	return b


# ================================================================ main menu

func show_menu() -> void:
	var s := _new_screen()
	screen_name = "menu"  # Esc does nothing here: it's the top
	audio.play_music("res://audio/v2_menu.ogg")
	var title := _label("Superb Hawk", 40, title_font, Color("fff9db"))
	title.position = Vector2(0, 14)
	title.size = Vector2(800, 50)
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	s.add_child(title)
	var phrase := _label("Hawk! Hawk! Superb Hawk", 16, bold_font, Color("fff3bf"))
	phrase.position = Vector2(0, 70)
	phrase.size = Vector2(800, 24)
	phrase.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	s.add_child(phrase)
	# "Experimental stuff!" (#7), between the title and the buttons; it takes no clicks.
	var banner := Control.new()
	banner.position = Vector2(110, 98)
	banner.size = Vector2(580, 46)
	banner.mouse_filter = Control.MOUSE_FILTER_IGNORE
	banner.tooltip_text = ExperimentalBanner.TITLE + " " + ExperimentalBanner.LINE
	banner.draw.connect(func(): ExperimentalBanner.draw(banner, Rect2(Vector2.ZERO, banner.size)))
	s.add_child(banner)
	var mi := "res://original/Menu Images/"
	var credits := _picture_button(mi + "CreditButton.png", Vector2(150, 150), "Credits", show_credits)
	var challenges := _picture_button(mi + "ChallengesButton.png", Vector2(425, 150), "Challenges", show_challenges)
	var play := _picture_button(mi + "PlayButton.png", Vector2(150, 300), "Tap to Fly", start_flight)
	var tutorial := _picture_button(mi + "TutorialButton.png", Vector2(425, 300), "Tutorial", show_tutorial)
	for b in [credits, challenges, play, tutorial]:
		s.add_child(b)
	var market := _button("Hawk Market", show_market, Vector2(150, 50))
	market.position = Vector2(638, 400)
	s.add_child(market)
	# Music on/off with the 2014 speaker picture, and a sound switch next to it.
	var mute := TextureButton.new()
	mute.texture_normal = load(mi + ("MuteButton_OFF.png" if Save.data.music else "MuteButton_ON.png"))
	mute.ignore_texture_size = true
	mute.stretch_mode = TextureButton.STRETCH_SCALE
	mute.size = Vector2(100, 60)
	mute.tooltip_text = "Music on/off"
	mute.pressed.connect(func():
		Save.data.music = not Save.data.music
		Save.save()
		audio.refresh_music()
		mute.texture_normal = load(mi + ("MuteButton_OFF.png" if Save.data.music else "MuteButton_ON.png")))
	s.add_child(mute)
	var sound := _button("Sound: on" if Save.data.sound else "Sound: off", func(): pass, Vector2(120, 36))
	sound.position = Vector2(104, 12)
	sound.pressed.connect(func():
		Save.data.sound = not Save.data.sound
		Save.save()
		sound.text = "Sound: on" if Save.data.sound else "Sound: off")
	s.add_child(sound)
	var stats := _label("Best %d  ·  %d m  ·  Food %d" % [Save.data.best_score, Save.data.best_distance, Save.data.food], 16, bold_font)
	stats.position = Vector2(14, 440)
	s.add_child(stats)
	if not Save.data.next_flight.is_empty():
		var names: Array = Save.data.next_flight.map(func(k): return Data.POWERUPS[k].name)
		var ready := _label("Next flight: " + ", ".join(names), 15, bold_font, Color("ffe066"))
		ready.position = Vector2(14, 414)
		s.add_child(ready)
	var v1 := _label("v2 · 2026", 13, body_font, Color(1, 1, 1, 0.7))
	v1.position = Vector2(690, 14)
	s.add_child(v1)
	play.grab_focus()


func start_flight() -> void:
	if not Save.data.seen_tutorial:
		Save.data.seen_tutorial = true
		Save.save()
		show_tutorial(true)
		return
	_clear()
	world = WorldScript.new()
	world.audio = audio
	world.title_font = title_font
	world.body_font = body_font
	world.process_mode = Node.PROCESS_MODE_PAUSABLE
	# Power-ups bought for this flight start with it and are used up (#4).
	world.start_powerups = Save.data.next_flight.duplicate()
	if not Save.data.next_flight.is_empty():
		Save.data.next_flight = []
		Save.save()
	world.finished.connect(_on_finished)
	world.pause_requested.connect(_toggle_pause)
	add_child(world)
	screen_name = "flight"


## Esc or Backspace goes back from every screen (#6; the 2014 v0.9 "Back button in every state"). During a flight the
## world gets the key first and pauses; on the pause screen it resumes.
func _unhandled_input(event: InputEvent) -> void:
	if not (event is InputEventKey and event.pressed and not event.echo):
		return
	if not (event.is_action("ui_cancel") or event.keycode == KEY_BACKSPACE):
		return
	if pause_layer:
		_toggle_pause()
	elif world == null and back_action.is_valid():
		audio.sfx("click", -8.0)
		back_action.call()
	else:
		return
	get_viewport().set_input_as_handled()


func _notification(what: int) -> void:
	if what == NOTIFICATION_APPLICATION_FOCUS_OUT and world and world.running and not get_tree().paused:
		_toggle_pause()


func _toggle_pause() -> void:
	if world == null or not world.running:
		return
	if get_tree().paused:
		get_tree().paused = false
		if pause_layer:
			pause_layer.queue_free()
			pause_layer = null
		return
	get_tree().paused = true
	pause_layer = Control.new()
	add_child(pause_layer)
	_fill(pause_layer)
	var shade := ColorRect.new()
	shade.color = Color(0, 0, 0, 0.5)
	pause_layer.add_child(shade)
	_fill(shade)
	var box := VBoxContainer.new()
	box.position = Vector2(300, 130)
	box.custom_minimum_size = Vector2(200, 0)
	box.add_theme_constant_override("separation", 12)
	pause_layer.add_child(box)
	var l := _label("Paused", 32, title_font)
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	box.add_child(l)
	var resume := _button("Resume", _toggle_pause)
	box.add_child(resume)
	box.add_child(_button("Music: on" if Save.data.music else "Music: off", func():
		Save.data.music = not Save.data.music
		Save.save()
		audio.refresh_music()
		_toggle_pause()
		_toggle_pause()))
	box.add_child(_button("Sound: on" if Save.data.sound else "Sound: off", func():
		Save.data.sound = not Save.data.sound
		Save.save()
		if not Save.data.sound:
			audio.stop_loops()
		_toggle_pause()
		_toggle_pause()))
	box.add_child(_button("Quit to menu", func():
		audio.stop_loops()
		show_menu()))
	resume.grab_focus()


func _on_finished(result: Dictionary) -> void:
	last_result = result
	shared_this_result = false
	var best: bool = int(result.score) > int(Save.data.best_score)
	Save.data.flights = int(Save.data.flights) + 1
	Save.data.food = int(Save.data.food) + int(result.food)
	Save.data.best_score = maxi(int(Save.data.best_score), int(result.score))
	Save.data.best_distance = maxi(int(Save.data.best_distance), int(result.distance))
	var hit: Array = Save.data.obstacles_hit
	for k in result.kinds_hit:
		if not hit.has(k):
			hit.append(k)
	Save.save()
	show_game_over(best)


func show_game_over(new_best: bool) -> void:
	var r := last_result
	var s := _new_screen("res://original/Menu Images/MainMenu -- V2.png", 0.45)
	screen_name = "game_over"
	back_action = show_menu
	audio.play_music("res://audio/v2_menu.ogg")
	var panel := PanelContainer.new()
	panel.position = Vector2(170, 40)
	panel.custom_minimum_size = Vector2(460, 0)
	s.add_child(panel)
	var box := VBoxContainer.new()
	box.add_theme_constant_override("separation", 6)
	panel.add_child(box)
	var head := _label("Game Over!", 34, title_font, Color("fff9db"))
	head.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	box.add_child(head)
	var why := "Hawk starved: catch more small birds." if r.cause == "starved" else "Hawk ran out of stamina."
	if r.killer == "power_grid":
		why = "Zapped by a power grid!"
	elif r.killer == "pro_hunter":
		why = "Shot by a pro hunter (red shirt)!"
	elif r.killer != "" and Data.OBSTACLES.has(r.killer):
		why = "The last hit: %s." % Data.OBSTACLES[r.killer].name.to_lower()
	var cause := _label(why, 16, body_font, Color("ffe3e3"))
	cause.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	box.add_child(cause)
	var score := _label("Your Score: %d%s" % [r.score, "   New best!" if new_best else ""], 24, title_font)
	score.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	box.add_child(score)
	var line := _label("%d m flown  ·  %d birds eaten  ·  +%d food (bank: %d)" % [r.distance, r.eaten, r.food, Save.data.food], 16, bold_font)
	line.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	box.add_child(line)
	for c in r.challenges:
		var cl := _label("Challenge done: " + c, 15, body_font, Color("b2f2bb"))
		cl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		box.add_child(cl)
	var row := HBoxContainer.new()
	row.alignment = BoxContainer.ALIGNMENT_CENTER
	row.add_theme_constant_override("separation", 10)
	box.add_child(row)
	var again := _button("Fly again", start_flight, Vector2(130, 44))
	row.add_child(again)
	row.add_child(_button("Menu", show_menu, Vector2(110, 44)))
	var share := _button("Share", func(): pass, Vector2(110, 44))
	share.pressed.connect(func(): _share(share))
	row.add_child(share)
	var note := _label("Share your score for 5 extra food (once per flight).", 13, body_font, Color(1, 1, 1, 0.75))
	note.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	box.add_child(note)
	again.grab_focus()


## The 2014 design: "share his/her score on selected social networks for extra food". On the web this opens the
## device's own share sheet (or copies the text when there isn't one); the game itself sends nothing anywhere.
func _share(button: Button) -> void:
	var text := "I scored %d in Superb Hawk and flew %d m. Hawk! Hawk! Superb Hawk!" % [last_result.score, last_result.distance]
	var done := false
	if OS.has_feature("web"):
		var js := "(function(t){var u=new URL('../v2/', location.href).href;" + \
			"if(navigator.share){navigator.share({title:'Superb Hawk',text:t,url:u}).catch(function(){});return 'shared';}" + \
			"if(navigator.clipboard){navigator.clipboard.writeText(t+' '+u);return 'copied';}return '';})(%s)" % JSON.stringify(text)
		var how = JavaScriptBridge.eval(js, true)
		done = str(how) != ""
		button.text = "Copied!" if str(how) == "copied" else "Shared!"
	else:
		DisplayServer.clipboard_set(text)
		done = true
		button.text = "Copied!"
	if done and not shared_this_result:
		shared_this_result = true
		Save.data.food = int(Save.data.food) + 5
		Save.save()
		audio.sfx("pickup")


# ================================================================ market

## The Hawk Market has two parts: upgrades that last for every flight, and power-ups for the next flight only (#4).
func show_market(part := "upgrades") -> void:
	var s := _new_screen("res://original/Menu Images/MainMenu -- V2.png", 0.55)
	screen_name = "market"
	back_action = show_menu
	var panel := PanelContainer.new()
	panel.position = Vector2(60, 18)
	panel.custom_minimum_size = Vector2(680, 444)
	s.add_child(panel)
	var box := VBoxContainer.new()
	box.add_theme_constant_override("separation", 6)
	panel.add_child(box)
	var head := HBoxContainer.new()
	head.add_theme_constant_override("separation", 10)
	box.add_child(head)
	head.add_child(_label("Hawk Market", 28, title_font, Color("fff9db")))
	var spacer := Control.new()
	spacer.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	head.add_child(spacer)
	head.add_child(_label("Food: %d" % Save.data.food, 22, title_font, Color("fff3bf")))
	var tabs := HBoxContainer.new()
	tabs.add_theme_constant_override("separation", 8)
	box.add_child(tabs)
	var tab_up := _button("Upgrades", func(): show_market("upgrades"), Vector2(150, 36))
	var tab_next := _button("For the next flight", func(): show_market("next"), Vector2(200, 36))
	tab_up.toggle_mode = true
	tab_next.toggle_mode = true
	tab_up.button_pressed = part == "upgrades"
	tab_next.button_pressed = part == "next"
	(tab_next if part == "upgrades" else tab_up).modulate = Color(1, 1, 1, 0.6)  # the part not showing is dimmed
	tabs.add_child(tab_up)
	tabs.add_child(tab_next)
	if part == "next":
		_market_next(box)
	else:
		_market_upgrades(box)
	var back := _button("Back", show_menu, Vector2(120, 40))
	box.add_child(back)
	(tab_next if part == "next" else tab_up).grab_focus()


func _market_upgrades(box: VBoxContainer) -> void:
	box.add_child(_label("Spend the food Hawk catches on upgrades that last for every flight.", 15, body_font, Color(1, 1, 1, 0.8)))
	for id in Data.UPGRADES:
		var u: Dictionary = Data.UPGRADES[id]
		var lvl := Save.level(id)
		var row := HBoxContainer.new()
		row.add_theme_constant_override("separation", 12)
		box.add_child(row)
		var info := VBoxContainer.new()
		info.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		info.add_theme_constant_override("separation", 0)
		row.add_child(info)
		var pips := ""
		for i in u.costs.size():
			pips += "●" if i < lvl else "○"
		info.add_child(_label("%s  %s" % [u.name, pips], 18, bold_font))
		info.add_child(_label(u.desc, 14, body_font, Color(1, 1, 1, 0.75)))
		var b: Button
		if lvl >= u.costs.size():
			b = _button("Done", func(): pass, Vector2(150, 40))
			b.disabled = true
		else:
			var cost: int = u.costs[lvl]
			b = _button("Buy: %d food" % cost, func():
				if int(Save.data.food) >= cost:
					Save.data.food = int(Save.data.food) - cost
					Save.data.upgrades[id] = lvl + 1
					Save.save()
					audio.sfx("pickup")
					show_market(), Vector2(150, 40))
			b.disabled = int(Save.data.food) < cost
		row.add_child(b)


func _market_next(box: VBoxContainer) -> void:
	box.add_child(_label("Power-ups that start with your next flight, then they're used up. One of each.", 15, body_font, Color(1, 1, 1, 0.8)))
	for id in Data.POWERUP_PRICES:
		var d: Dictionary = Data.POWERUPS[id]
		var row := HBoxContainer.new()
		row.add_theme_constant_override("separation", 12)
		box.add_child(row)
		var badge := Control.new()
		badge.custom_minimum_size = Vector2(30, 30)
		badge.draw.connect(func(): badge.draw_circle(Vector2(15, 15), 12.0, d.color))
		row.add_child(badge)
		var l := _label("%s: %s" % [d.name, d.desc], 15, body_font)
		l.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		row.add_child(l)
		var b := _button("", func(): _buy_powerup(id), Vector2(150, 34))
		var reason := _cant_buy_powerup(id)
		b.text = "Ready" if reason == "ready" else ("Have it" if reason == "have" else "Buy: %d food" % Data.POWERUP_PRICES[id])
		b.disabled = reason != ""
		if reason == "have":
			b.tooltip_text = "Hard Head already starts every flight with a helmet."
		row.add_child(b)


## Why a power-up can't be bought for the next flight: "ready" (already bought), "have" (the Hard Head upgrade gives a
## helmet anyway), "food" (not enough food), or "" when it can.
func _cant_buy_powerup(id: String) -> String:
	if Save.data.next_flight.has(id):
		return "ready"
	if id == "helmet" and Save.level("helmet_start") > 0:
		return "have"
	if int(Save.data.food) < int(Data.POWERUP_PRICES[id]):
		return "food"
	return ""


func _buy_powerup(id: String) -> void:
	if _cant_buy_powerup(id) != "":
		return
	Save.data.food = int(Save.data.food) - int(Data.POWERUP_PRICES[id])
	Save.data.next_flight.append(id)
	Save.save()
	audio.sfx("pickup")
	show_market("next")


# ================================================================ challenges

func show_challenges() -> void:
	var s := _new_screen("res://original/Menu Images/MainMenu -- V2.png", 0.55)
	screen_name = "challenges"
	back_action = show_menu
	var panel := PanelContainer.new()
	panel.position = Vector2(60, 24)
	panel.custom_minimum_size = Vector2(680, 430)
	s.add_child(panel)
	var box := VBoxContainer.new()
	box.add_theme_constant_override("separation", 8)
	panel.add_child(box)
	box.add_child(_label("Challenges", 28, title_font, Color("fff9db")))
	box.add_child(_label("Finish one during a flight to earn food and score.", 15, body_font, Color(1, 1, 1, 0.8)))
	for c in Data.CHALLENGES:
		var done := Save.tiers_done(c.id)
		var total: int = c.targets.size()
		var row := HBoxContainer.new()
		box.add_child(row)
		var text: String
		var color := Color.WHITE
		if done >= total:
			text = "✓ " + WorldScript._challenge_text(c, total - 1)
			color = Color("b2f2bb")
		else:
			text = WorldScript._challenge_text(c, done)
		var l := _label(text, 17, bold_font, color)
		l.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		row.add_child(l)
		var reward := "all done" if done >= total else "+%d food" % c.food[done]
		row.add_child(_label("%s   %d/%d" % [reward, done, total], 15, body_font, Color(1, 1, 1, 0.75)))
	if Save.tiers_done("every_obstacle") < 1:
		var have: Array = Save.data.obstacles_hit
		var missing: Array = []
		for k in Data.OBSTACLE_KINDS:
			if not have.has(k):
				missing.append(Data.OBSTACLES[k].name.to_lower())
		var m := _label("Still to fly into: " + ", ".join(missing), 13, body_font, Color(1, 1, 1, 0.65))
		m.autowrap_mode = TextServer.AUTOWRAP_WORD
		m.custom_minimum_size = Vector2(640, 0)
		box.add_child(m)
	var back := _button("Back", show_menu, Vector2(120, 40))
	box.add_child(back)
	back.grab_focus()


# ================================================================ tutorial

func show_tutorial(then_fly := false) -> void:
	_tutorial_page(0, then_fly)


func _tutorial_page(page: int, then_fly: bool) -> void:
	var s := _new_screen("res://original/Menu Images/MainMenu -- V2.png", 0.6)
	screen_name = "tutorial"
	back_action = (func(): _tutorial_page(page - 1, then_fly)) if page > 0 else show_menu
	var pages := [
		["Fly", "Hold anywhere (or Space) and Hawk climbs. Let go and he glides down. The ground stops him but never hurts him."],
		["Eat", "Hawk gets hungry as he flies: the stamina bar at the top slowly empties. Catch small birds to fill it up. Every bird also goes into your food bank for the Hawk Market."],
		["Dodge", "Bigger birds, poles, windmills, buildings, fences, drones and helicopters each cost a stamina bar. Power grids and the pro hunters' red shots are deadly. Wind currents push you up or down. Every 1,200 m an RC helicopter boss dives at you three times."],
		["Power-ups", ""],
	]
	var draw := Control.new()
	draw.mouse_filter = Control.MOUSE_FILTER_IGNORE
	s.add_child(draw)
	_fill(draw)
	var p: Array = pages[page]
	var title := _label(p[0], 34, title_font, Color("fff9db"))
	title.position = Vector2(60, 30)
	s.add_child(title)
	if p[1] != "":
		var body := _label(p[1], 19, body_font)
		body.autowrap_mode = TextServer.AUTOWRAP_WORD
		body.position = Vector2(60, 86)
		body.size = Vector2(380, 300)
		s.add_child(body)
	var tm := [0.0]
	draw.draw.connect(func(): _draw_tutorial_art(draw, page, tm[0]))
	var tick := Timer.new()
	tick.wait_time = 1.0 / 30.0
	tick.autostart = true
	tick.timeout.connect(func():
		tm[0] += tick.wait_time
		draw.queue_redraw())
	s.add_child(tick)
	if page == 3:
		var y := 90.0
		for k in Data.POWERUPS:
			var d: Dictionary = Data.POWERUPS[k]
			var l := _label("%s: %s" % [d.name, d.desc], 16, body_font)
			l.position = Vector2(110, y - 12)
			s.add_child(l)
			y += 44.0
	var row := HBoxContainer.new()
	row.position = Vector2(60, 410)
	row.add_theme_constant_override("separation", 12)
	s.add_child(row)
	if page > 0:
		row.add_child(_button("Back", func(): _tutorial_page(page - 1, then_fly), Vector2(110, 44)))
	else:
		row.add_child(_button("Menu", show_menu, Vector2(110, 44)))
	var next: Button
	if page < pages.size() - 1:
		next = _button("Next", func(): _tutorial_page(page + 1, then_fly), Vector2(110, 44))
	else:
		next = _button("Fly!" if then_fly else "Done", start_flight if then_fly else show_menu, Vector2(110, 44))
	row.add_child(next)
	var count := _label("%d / %d" % [page + 1, pages.size()], 15, body_font, Color(1, 1, 1, 0.7))
	row.add_child(count)
	next.grab_focus()


func _t(path: String) -> Texture2D:
	if not tex_cache.has(path):
		tex_cache[path] = load(path)
	return tex_cache[path]


func _draw_tutorial_art(ci: Control, page: int, t: float) -> void:
	var hawk: Texture2D = _t("res://original/Superb Hawk/Superb Hawk Character Sprite - v3.png")
	var frame := int(t * 10.0) % 9
	var src := Rect2((frame % 3) * 100, (frame / 3) * 100, 100, 100)
	match page:
		0:
			var y := 230.0 + sin(t * 1.6) * 90.0
			var up := cos(t * 1.6) < 0.0
			ci.draw_texture_rect_region(hawk, Rect2(540, y - 50, 100, 100), src)
			ci.draw_string(title_font, Vector2(660, y + 8), "hold" if up else "let go", HORIZONTAL_ALIGNMENT_LEFT, -1, 20, Color.WHITE)
			ci.draw_line(Vector2(480, 380), Vector2(760, 380), Color(1, 1, 1, 0.5), 2)
		1:
			Art.stamina_bar(ci, Vector2(500, 120), 2.0 + fmod(t, 3.0), 5, false)
			for i in 3:
				var tex: Texture2D = _t(Data.FOOD.values()[i].tex)
				ci.draw_texture_rect_region(tex, Rect2(490 + i * 85, 200, 75, 75), Rect2((frame % 3) * 75, (frame / 3) * 75, 75, 75))
			ci.draw_texture_rect_region(hawk, Rect2(520, 290, 100, 100), src)
		2:
			var red: Texture2D = _t("res://original/Obstacles/Red Bigger bird -- v3.png")
			ci.draw_texture_rect_region(red, Rect2(470, 70, 150, 150), Rect2((frame % 3) * 150, (frame / 3) * 150, 150, 150))
			var grid: Texture2D = _t("res://original/Obstacles/Power Grid  -- V2.png")
			ci.draw_texture_rect_region(grid, Rect2(660, 200, 100, 200), Rect2(0, 0, 100, 200))
			Art.hunter(ci, Vector2(560, 320), Color("d6336c"), PI * 1.2, 0.0)
			Art.fence(ci, Vector2(470, 340))
		3:
			var y2 := 90.0
			for k in Data.POWERUPS:
				Art.powerup(ci, Vector2(80, y2), k, Data.POWERUPS[k].color, t, title_font)
				y2 += 44.0


# ================================================================ credits

func show_credits() -> void:
	var s := _new_screen("res://original/Menu Images/MainMenu -- V2.png", 0.6)
	screen_name = "credits"
	back_action = show_menu
	var panel := PanelContainer.new()
	panel.position = Vector2(90, 30)
	panel.custom_minimum_size = Vector2(620, 0)
	s.add_child(panel)
	var box := VBoxContainer.new()
	box.add_theme_constant_override("separation", 8)
	panel.add_child(box)
	box.add_child(_label("Credits", 28, title_font, Color("fff9db")))
	var lines := [
		"Superb Hawk began in spring 2014 as a group project (\"The C Team\") for the CSCI 313 game programming class at North Dakota State University, made with XNA for Windows Phone.",
		"Deovandski led the team and took full ownership of the game at the end of the class.",
		"v2 (2026): directed by Deovandski and built with Claude (Anthropic) in Godot, following the 2014 design document.",
		"Art: the 2014 sprites and backgrounds, as they were. New things the 2014 game never drew (fence, drone, hunters, kids, wind, power-ups) are drawn in code for v2.",
		"Music and sound: new for this version, made in code. Fonts: Archivo Black and Fira Sans (SIL Open Font License).",
	]
	for t in lines:
		var l := _label(t, 16, body_font)
		l.autowrap_mode = TextServer.AUTOWRAP_WORD
		l.custom_minimum_size = Vector2(580, 0)
		box.add_child(l)
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 12)
	box.add_child(row)
	var back := _button("Back", show_menu, Vector2(120, 40))
	row.add_child(back)
	row.add_child(_button("Reset saved progress", func(): _confirm_reset(row), Vector2(220, 40)))
	back.grab_focus()


func _confirm_reset(row: HBoxContainer) -> void:
	back_action = show_credits  # Esc means "Keep"
	for c in row.get_children():
		c.queue_free()
	row.add_child(_label("Erase best scores, food, upgrades and challenges?", 15, bold_font))
	row.add_child(_button("Erase", func():
		Save.reset()
		audio.refresh_music()
		show_menu(), Vector2(100, 40)))
	row.add_child(_button("Keep", show_credits, Vector2(100, 40)))
