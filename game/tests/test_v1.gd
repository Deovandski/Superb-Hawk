extends SceneTree
## Headless check of the v1 port's game logic (no drawing):
##   godot --headless --path game -s res://tests/test_v1.gd
## Runs 20,000 ticks (20 minutes of 2014 game time) with random input and checks the 2014 rules still hold.

const Statics := preload("res://v1/statics.gd")
const SpriteManagerScript := preload("res://v1/sprite_manager.gd")
const BackgroundManagerScript := preload("res://v1/background_manager.gd")
const HUDManagerScript := preload("res://v1/hud_manager.gd")

var failures := 0


func check(ok: bool, what: String) -> void:
	if not ok:
		failures += 1
		printerr("FAIL: ", what)


func _init() -> void:
	var g := Statics.new()
	g.rnd.seed = 2014
	var sm := SpriteManagerScript.new(g)
	var bm := BackgroundManagerScript.new(g)
	var hud := HUDManagerScript.new(g)
	var seen_biomes := {}
	var seen_types := {}
	var games := 0
	var pressed := false
	for tick in 20000:
		if tick % 7 == 0:
			pressed = g.rnd.randf() < 0.45
		sm.update(60, hud.current_pixels_traveled(), pressed, 480)
		bm.update(hud.current_pixels_traveled())
		hud.update()
		hud.update()  # base.Update() ran it a second time, as in 2014
		hud.check_end_game()
		for b in g.background_used_0_list:
			seen_biomes[b] = true
		for s in sm.sprite_list:
			seen_types[s.obstacle_type] = true
		check(g.background_used_0_list.size() >= 2 and g.background_used_800_list.size() >= 2, "background lists never run short (tick %d: %d, %d)" % [tick, g.background_used_0_list.size(), g.background_used_800_list.size()])
		check(bm.list_0.size() >= 2 and bm.list_800.size() >= 2, "background queues never run short")
		check(sm.player.sprite_position.y >= 0 and sm.player.sprite_position.y <= 380, "Hawk stays on screen")
		if g.end_game:
			# Game Over, then Play again, as Game1 did it.
			sm.update(60, 0, false, 480)  # the tick that clears the sprites
			check(sm.sprite_list.is_empty(), "sprites cleared at game over")
			hud.stamina_level = hud.stamina_limit
			hud.score = 0
			g.end_game = false
			games += 1
	check(seen_biomes.size() == 3, "all three scenarios appear (saw %s)" % [seen_biomes.keys()])
	for t in [4, 5, 6, 19, 20, 21]:
		check(seen_types.has(t), "obstacle type %d appears" % t)
	check(sm.current_difficulty == 9, "difficulty reaches 9 (got %d)" % sm.current_difficulty)
	check(games > 0, "at least one game ended")
	print("v1: %d ticks, %d games over, biomes %s, difficulty %d" % [20000, games, seen_biomes.keys(), sm.current_difficulty])
	# Port extra (#7): the "Experimental stuff!" banner sits above the menu buttons (the top row starts at y = 150).
	var banner: Rect2 = load("res://v1/game1.gd").BANNER_RECT
	check(banner.end.y <= 150.0 and banner.position.y >= 60.0, "the menu banner stays clear of the buttons and the mute button (%s)" % banner)

	print("v1 tests: ", "OK" if failures == 0 else "%d FAILED" % failures)
	quit(1 if failures else 0)
