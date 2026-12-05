extends Node2D
## Port of Game1.cs, the main game of Superb Hawk v0.9 (May 2014), from XNA 4.0 to Godot.
##
## The aim is the 2014 game as it was, so the numbers and the order of every step are copied from the C# code:
## - The game ticks every 60 ms (TargetElapsedTime in the original), and every value moves once per tick.
## - Menus: Play, Tutorial, and a mute button. Credits and Challenges were never wired up in v0.9 and do nothing.
## - Escape (the phone's Back key) leaves the tutorial, the game and Game Over for the menu.
## What differs, and why:
## - Drawing glides between ticks so the picture isn't choppy at 16 frames a second. The game itself still ticks at
##   60 ms, so it plays the same.
## - A small "Back" key in the top-right corner stands in for the phone's hardware Back key on touch screens.
## - Fonts are free look-alikes, and the two songs are new stand-ins (see game/audio/README.md).
## - The game window was 800x480; Game Over is laid out like the 2014 phone screenshots.

const Statics := preload("res://v1/statics.gd")
const CButton := preload("res://v1/c_button.gd")
const ExperimentalBanner := preload("res://experimental_banner.gd")  ## port extra (#7), not in 2014
## Port extra (#7): the "Experimental stuff!" banner on the main menu, between the top and the buttons (which start at
## y = 150). Not in the 2014 game; it draws on top and takes no clicks, so the 2014 menu works exactly as before.
const BANNER_RECT := Rect2(110, 90, 580, 50)
const SpriteManagerScript := preload("res://v1/sprite_manager.gd")
const BackgroundManagerScript := preload("res://v1/background_manager.gd")
const HUDManagerScript := preload("res://v1/hud_manager.gd")

const TICK := 0.06  ## TargetElapsedTime = 60 ms
const TICK_MS := 60
const VIEWPORT := Vector2i(800, 480)
const CLIENT_HEIGHT := 480  ## Window.ClientBounds.Height of the Windows version
const PHONE_CLIENT := Vector2i(480, 800)  ## what the phone reported, which placed the Game Over text and button
const BACK_KEY := Rect2(744, 6, 50, 30)

enum GameState { MAIN_MENU, CHALLENGES, TUTORIAL, CREDITS, PLAYING, GAME_OVER }

var g := Statics.new()
var sprite_manager: SpriteManagerScript
var background_manager: BackgroundManagerScript
var hud: HUDManagerScript
var sprites_enabled := false

var current_game_state := GameState.MAIN_MENU
var main_menu_song_start := true
var in_game_song := false
var mute_sound := false

var btn_play: CButton
var btn_credits: CButton
var btn_challenges: CButton
var btn_tutorial: CButton
var btn_play_end_game: CButton
var sound_mute_on: CButton
var sound_mute_off: CButton
var button_delay := 200
var button_delay_counter := 0
var can_button_answer_input := true

var main_menu_texture: Texture2D
var tutorial_texture: Texture2D
var score_font: Font
var debug_font: Font
var game_over_font: Font
const SCORE_SIZE := 19  ## Segoe UI Mono 14 pt
const DEBUG_SIZE := 19  ## Arial 14 pt
const GAME_OVER_SIZE := 27  ## Segoe UI Mono 20 pt bold
var show_debug := true

var music: AudioStreamPlayer
var menu_song: AudioStream
var game_song: AudioStream

var accumulator := 0.0
var press_latched := false
var back_latched := false
var additive: Node2D


func _ready() -> void:
	sprite_manager = SpriteManagerScript.new(g)
	background_manager = BackgroundManagerScript.new(g)
	hud = HUDManagerScript.new(g)

	var t := func(p: String) -> Texture2D: return load("res://original/Menu Images/%s" % p)
	btn_play = CButton.new(t.call("PlayButton.png"), VIEWPORT, 4, 4)
	btn_play_end_game = CButton.new(t.call("PlayButton.png"), VIEWPORT, 4, 4)
	btn_challenges = CButton.new(t.call("ChallengesButton.png"), VIEWPORT, 4, 4)
	btn_credits = CButton.new(t.call("CreditButton.png"), VIEWPORT, 4, 4)
	btn_tutorial = CButton.new(t.call("TutorialButton.png"), VIEWPORT, 4, 4)
	sound_mute_on = CButton.new(t.call("MuteButton_ON.png"), VIEWPORT, 8, 8)
	sound_mute_off = CButton.new(t.call("MuteButton_OFF.png"), VIEWPORT, 8, 8)
	btn_credits.set_position(Vector2(150, 150))
	btn_challenges.set_position(Vector2(425, 150))
	btn_play.set_position(Vector2(150, 300))
	btn_play_end_game.set_position(Vector2(PHONE_CLIENT.x / 2 + 60, PHONE_CLIENT.y / 4))
	btn_tutorial.set_position(Vector2(425, 300))
	main_menu_texture = t.call("MainMenu -- V2.png")
	tutorial_texture = t.call("Tutorial.jpg")

	score_font = load("res://fonts/DejaVuSansMono.ttf")
	debug_font = load("res://fonts/LiberationSans-Regular.ttf")
	game_over_font = load("res://fonts/DejaVuSansMono-Bold.ttf")

	music = AudioStreamPlayer.new()
	add_child(music)
	menu_song = load("res://audio/v1_menu.ogg")
	game_song = load("res://audio/v1_game.ogg")
	for s in [menu_song, game_song]:
		s.loop = true  # MediaPlayer.IsRepeating = true

	# Second drawing layer, added on top: the brighter half of a pulsing button (premultiplied alpha in XNA).
	additive = Node2D.new()
	var mat := CanvasItemMaterial.new()
	mat.blend_mode = CanvasItemMaterial.BLEND_MODE_ADD
	additive.material = mat
	additive.draw.connect(_draw_additive)
	add_child(additive)


func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
		if BACK_KEY.has_point(get_global_mouse_position()):
			back_latched = true
		else:
			press_latched = true
	elif event is InputEventKey and event.pressed and not event.echo:
		if event.keycode == KEY_ESCAPE:
			back_latched = true
		elif event.keycode == KEY_D:
			show_debug = not show_debug


func _process(delta: float) -> void:
	accumulator += minf(delta, 0.25)
	while accumulator >= TICK:
		accumulator -= TICK
		_tick()
	queue_redraw()
	additive.queue_redraw()


## One XNA Update(): the game state switch, then base.Update() (which ran HUDManager.Update again).
func _tick() -> void:
	var mouse := Vector2i(get_global_mouse_position().floor())
	var pressed := Input.is_mouse_button_pressed(MOUSE_BUTTON_LEFT) or press_latched
	if BACK_KEY.has_point(get_global_mouse_position()):
		pressed = false
	press_latched = false
	var back := back_latched
	back_latched = false

	match current_game_state:
		GameState.MAIN_MENU:
			if main_menu_song_start and not mute_sound:
				_play(menu_song)
				main_menu_song_start = false
				in_game_song = true
			sprites_enabled = false

			btn_play.update(mouse, pressed)
			if btn_play.is_clicked:
				current_game_state = GameState.PLAYING
				btn_play.is_clicked = false
			btn_challenges.update(mouse, pressed)  # never implemented in v0.9
			btn_credits.update(mouse, pressed)  # never implemented in v0.9
			btn_tutorial.update(mouse, pressed)
			if btn_tutorial.is_clicked:
				current_game_state = GameState.TUTORIAL
				btn_tutorial.is_clicked = false
			sound_mute_on.update(mouse, pressed)
			if sound_mute_on.is_clicked and not mute_sound:
				if can_button_answer_input:
					music.stop()
					mute_sound = true
					can_button_answer_input = false
			sound_mute_off.update(mouse, pressed)
			if sound_mute_off.is_clicked and mute_sound:
				if can_button_answer_input:
					mute_sound = false
					main_menu_song_start = true
					can_button_answer_input = false
			if back and not OS.has_feature("web"):
				get_tree().quit()  # Back on the menu closed the game (a web page can't close itself)

		GameState.PLAYING:
			if in_game_song and not mute_sound:
				_play(game_song)
				in_game_song = false
				main_menu_song_start = true
			sprites_enabled = true
			sprite_manager.update(TICK_MS, hud.current_pixels_traveled(), pressed, CLIENT_HEIGHT)
			background_manager.update(hud.current_pixels_traveled())
			hud.update()
			if g.end_game:
				current_game_state = GameState.GAME_OVER
			if back:
				current_game_state = GameState.MAIN_MENU

		GameState.TUTORIAL:
			sprites_enabled = false
			if back:
				current_game_state = GameState.MAIN_MENU

		GameState.GAME_OVER:
			if hud.stamina_level == 0:
				hud.stamina_level = hud.stamina_limit
			btn_play_end_game.update(mouse, pressed)
			if btn_play_end_game.is_clicked:
				current_game_state = GameState.PLAYING
				g.end_game = false
				hud.score = 0
				btn_play_end_game.is_clicked = false
			if back:
				current_game_state = GameState.MAIN_MENU

	if not can_button_answer_input:
		button_delay_counter += 1
		if button_delay == button_delay_counter:
			button_delay_counter = 0
			can_button_answer_input = true

	hud.update()  # base.Update(): HUDManager was a game component, so it updated here too, in every state

	# HUDManager.Draw ran right after, while playing: an empty stamina bar ends the game.
	if current_game_state == GameState.PLAYING:
		hud.check_end_game()


func _play(stream: AudioStream) -> void:
	music.stream = stream
	music.play()


# ---------------------------------------------------------------- drawing (Game1.Draw)

func _alpha() -> float:
	return clampf(accumulator / TICK, 0.0, 1.0)


func _lerp_pos(prev: Vector2, now: Vector2) -> Vector2:
	if prev.distance_to(now) > 60.0:
		return now
	return prev.lerp(now, _alpha())


func _draw() -> void:
	match current_game_state:
		GameState.MAIN_MENU:
			draw_rect(Rect2(Vector2.ZERO, VIEWPORT), Color.BLACK)
			draw_texture_rect(main_menu_texture, Rect2(0, 0, 800, 500), false)
			_draw_button(sound_mute_off if not mute_sound else sound_mute_on)
			for b in [btn_play, btn_challenges, btn_credits, btn_tutorial]:
				_draw_button(b)
			ExperimentalBanner.draw(self, BANNER_RECT)  # port extra (#7)
		GameState.PLAYING:
			draw_rect(Rect2(Vector2.ZERO, VIEWPORT), Color.BLACK)
			_draw_backgrounds()
			_draw_hud()
			_draw_sprites()
		GameState.TUTORIAL:
			draw_rect(Rect2(Vector2.ZERO, VIEWPORT), Color.BLACK)
			draw_texture_rect(tutorial_texture, Rect2(0, 0, 800, 500), false)
		GameState.GAME_OVER:
			draw_rect(Rect2(Vector2.ZERO, VIEWPORT), Color.WHITE)
			_draw_backgrounds()
			var line := "Game Over!"
			var size := game_over_font.get_string_size(line, HORIZONTAL_ALIGNMENT_LEFT, -1, GAME_OVER_SIZE)
			var y := PHONE_CLIENT.y / 8.0 - size.y / 8.0
			_text(game_over_font, GAME_OVER_SIZE, line, Vector2(PHONE_CLIENT.x - size.x, y))
			line = "Your Score: %d" % hud.score
			size = game_over_font.get_string_size(line, HORIZONTAL_ALIGNMENT_LEFT, -1, GAME_OVER_SIZE)
			_text(game_over_font, GAME_OVER_SIZE, line, Vector2(PHONE_CLIENT.x - size.x, PHONE_CLIENT.y / 8.0 - size.y / 8.0 + 30))
			_draw_button(btn_play_end_game)
			_draw_sprites()
	_draw_back_key()


func _draw_backgrounds() -> void:
	for s in background_manager.visible():
		var x := float(s.x)
		if absf(s.previous_x - s.x) <= 60:
			x = lerpf(s.previous_x, s.x, _alpha())
		draw_texture_rect(s.texture, Rect2(x, 0, 800, 500), false)


func _draw_sprites() -> void:
	var p = sprite_manager.player
	draw_texture_rect_region(p.texture, Rect2(_lerp_pos(p.previous_position, p.sprite_position), p.frame_size), p.source_rect())
	for s in sprite_manager.sprite_list:
		draw_texture_rect_region(s.texture, Rect2(_lerp_pos(s.previous_position, s.sprite_position), s.frame_size), s.source_rect())


func _draw_hud() -> void:
	var bar := hud.stamina_texture()
	if bar:
		draw_texture_rect(bar, Rect2(320, 10, 134, 23), false)
	_text(score_font, SCORE_SIZE, "Score: %d" % hud.score, Vector2(10, 10))
	if show_debug:
		var lines := hud.debug_lines()
		for i in lines.size():
			_text(debug_font, DEBUG_SIZE, lines[i], Vector2(20, 40 + 20 * i))


## XNA's DrawString puts the top of the line at y; Godot's draw_string wants the baseline.
func _text(font: Font, size: int, text: String, top_left: Vector2, color := Color.BLACK) -> void:
	draw_string(font, top_left + Vector2(0, font.get_ascent(size)), text, HORIZONTAL_ALIGNMENT_LEFT, -1, size, color)


func _draw_button(b: CButton) -> void:
	if b.rectangle.size == Vector2i.ZERO:
		return  # a button is only drawn where its last Update() put it
	var a: float = b.alpha / 255.0
	draw_texture_rect(b.texture, Rect2(b.rectangle), false, Color(1, 1, 1, a))


func _draw_additive() -> void:
	var buttons: Array = []
	match current_game_state:
		GameState.MAIN_MENU:
			buttons = [sound_mute_off if not mute_sound else sound_mute_on, btn_play, btn_challenges, btn_credits, btn_tutorial]
		GameState.GAME_OVER:
			buttons = [btn_play_end_game]
	for b in buttons:
		if b.rectangle.size == Vector2i.ZERO or b.alpha == 255:
			continue
		var glow: float = 1.0 - b.alpha / 255.0
		additive.draw_texture_rect(b.texture, Rect2(b.rectangle), false, Color(glow, glow, glow, 1))


func _draw_back_key() -> void:
	if current_game_state == GameState.MAIN_MENU:
		return
	draw_rect(BACK_KEY, Color(0, 0, 0, 0.35))
	draw_rect(BACK_KEY, Color(1, 1, 1, 0.6), false, 1.0)
	var label := "Back"
	var w := debug_font.get_string_size(label, HORIZONTAL_ALIGNMENT_LEFT, -1, 14).x
	draw_string(debug_font, BACK_KEY.position + Vector2((BACK_KEY.size.x - w) / 2, 20), label, HORIZONTAL_ALIGNMENT_LEFT, -1, 14, Color.WHITE)
