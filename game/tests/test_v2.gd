extends Node
## Headless check of v2 (run as a scene, so the Save autoload exists):
##   godot --headless --path game res://tests/test_v2.tscn
## Flies two flights on autopilot, frame by frame and faster than real time, and checks the main rules.

const WorldScript := preload("res://v2/world.gd")

var failures := 0


func check(ok: bool, what: String) -> void:
	if not ok:
		failures += 1
		printerr("FAIL: ", what)


func _ready() -> void:
	Save.data = Save.defaults()  # never touches the saved file until a flight ends
	var font: Font = load("res://fonts/FiraSans-Regular.ttf")

	# 1. Ten minutes where nothing can hurt Hawk: the world keeps going and everything shows up.
	var w = WorldScript.new()
	w.title_font = font
	w.body_font = font
	w.autopilot = true
	w.test_invulnerable = true
	add_child(w)
	var biomes := {}
	var kinds := {}
	var boss_seen := false
	var most := 0
	for frame in 60 * 600:
		w._process(1.0 / 60.0)
		biomes[w.hawk_biome] = true
		for e in w.entities:
			kinds[e.kind] = true
		boss_seen = boss_seen or w.boss != null
		most = maxi(most, w.entities.size())
	var meters: int = int(w.distance / 10.0)
	check(meters > 3000, "Hawk flies more than 3,000 m in ten minutes (%d)" % meters)
	check(biomes.size() == 3, "all three scenarios appear (%s)" % [biomes.keys()])
	check(boss_seen, "the RC helicopter boss appears")
	check(most < 80, "things on screen stay few (most %d)" % most)
	for k in ["yellow_bird", "red_bird", "pole", "windmill", "building", "rc_heli", "power_grid", "fence", "drone", "hunter", "pro_hunter", "kid", "wind"]:
		check(kinds.has(k), "%s appears" % k)
	check(Save.tiers_done("distance") >= 3, "distance challenges are reached")
	check(w.eaten > 20, "the autopilot eats (%d)" % w.eaten)
	w.queue_free()

	# 2. The city sends more obstacles than the forest (#5): six minutes in each, nothing can hurt Hawk.
	var per_100m := {}
	for biome in ["forest", "city"]:
		var wb = WorldScript.new()
		wb.title_font = font
		wb.body_font = font
		wb.autopilot = true
		wb.test_invulnerable = true
		wb.test_biome = biome
		add_child(wb)
		wb.rng.seed = 313
		for frame in 60 * 360:
			wb._process(1.0 / 60.0)
		per_100m[biome] = wb.obstacles_spawned / (wb.distance / 1000.0)
		check(wb.hawk_biome == biome, "a %s-only test flight stays in the %s (%s)" % [biome, biome, wb.hawk_biome])
		wb.queue_free()
	check(per_100m.city > per_100m.forest * 1.15, "the city sends more obstacles per 100 m than the forest (%.2f vs %.2f)" % [per_100m.city, per_100m.forest])

	# 3. A flight with nobody holding: Hawk glides to the ground, gets hit and hungry, and the flight ends.
	var w2 = WorldScript.new()
	w2.title_font = font
	w2.body_font = font
	add_child(w2)
	var result := {}
	w2.finished.connect(func(r): result.merge(r))  # lambdas can't reassign a local, but can fill it
	for frame in 60 * 1200:
		w2._process(1.0 / 60.0)
		if not result.is_empty():
			break
	check(not result.is_empty(), "a flight ends")
	for key in ["score", "distance", "food", "eaten", "cause", "killer", "challenges", "kinds_hit"]:
		check(result.has(key), "the result has %s" % key)
	# 4. Esc goes back from every screen (#6), and Backspace does the same.
	Save.data.music = false  # headless: a sound still playing at exit is reported as a leak
	Save.data.sound = false
	var main = load("res://v2/main.tscn").instantiate()
	add_child(main)
	await get_tree().process_frame
	var banners: Array = main.find_children("*", "Control", true, false).filter(func(c): return c.tooltip_text.begins_with("Experimental stuff!"))
	check(banners.size() == 1 and banners[0].mouse_filter == Control.MOUSE_FILTER_IGNORE and banners[0].get_rect().end.y <= 150.0,
		"the menu has the Experimental stuff! banner (#7), above the buttons, taking no clicks")
	var lands := {}
	for start in ["market", "challenges", "credits", "game_over"]:
		match start:
			"market": main.show_market()
			"challenges": main.show_challenges()
			"credits": main.show_credits()
			"game_over":
				main.last_result = result
				main.show_game_over(false)
		await _press(KEY_ESCAPE)
		lands[start] = main.screen_name
		check(main.screen_name == "menu", "Esc on %s goes to the menu (got %s)" % [start, main.screen_name])
	main._tutorial_page(2, false)
	await _press(KEY_BACKSPACE)
	check(main.screen_name == "tutorial", "Backspace on a tutorial page goes to the page before")
	await _press(KEY_ESCAPE)
	await _press(KEY_ESCAPE)
	check(main.screen_name == "menu", "Esc from the first tutorial page goes to the menu")
	await _press(KEY_ESCAPE)
	check(main.screen_name == "menu", "Esc on the menu stays there")
	# 5. Power-ups bought for the next flight (#4): paid for, waiting, started with the flight, then used up.
	Save.data.food = 60
	main.show_market("next")
	check(main.screen_name == "market", "the market's next-flight part opens")
	main._buy_powerup("rocket")
	main._buy_powerup("rocket")
	main._buy_powerup("stamina_up")
	main._buy_powerup("invincible")  # 60 - 25 - 18 = 17 left, not enough
	check(int(Save.data.food) == 17, "food pays for a rocket and more stamina, once each (food left %d)" % Save.data.food)
	check(Save.data.next_flight == ["rocket", "stamina_up"], "they wait for the next flight (%s)" % [Save.data.next_flight])
	Save.data.upgrades["helmet_start"] = 1
	check(main._cant_buy_powerup("helmet") == "have", "no helmet for sale with Hard Head")
	Save.data.upgrades.erase("helmet_start")
	Save.data.seen_tutorial = true
	main.start_flight()
	check(main.world.effects.has("rocket"), "the bought rocket starts with the flight")
	check(main.world.max_stamina == 6, "the bought stamina bar is there (%d)" % main.world.max_stamina)
	check(Save.data.next_flight.is_empty(), "and they're used up")
	main.start_flight()
	check(not main.world.effects.has("rocket"), "the flight after has none")
	main._toggle_pause()
	check(main.pause_layer != null, "a flight can pause")
	await _press(KEY_ESCAPE)
	check(main.pause_layer == null and not get_tree().paused, "Esc on the pause screen resumes")
	check(main.screen_name == "flight", "and the flight goes on")
	main.queue_free()
	for i in 3:
		await get_tree().process_frame  # let the menus go before quitting

	print("v2: ten minutes = %d m, biomes %s, %d kinds; obstacles per 100 m %s; the normal flight: %s" % [meters, biomes.keys(), kinds.size(), per_100m, result])
	print("v2 tests: ", "OK" if failures == 0 else "%d FAILED" % failures)
	get_tree().quit(1 if failures else 0)


## Press and let go of a key through Godot's own input, as a player would, and wait for the screens to react.
func _press(key: Key) -> void:
	for down in [true, false]:
		var ev := InputEventKey.new()
		ev.keycode = key
		ev.physical_keycode = key
		ev.pressed = down
		Input.parse_input_event(ev)
	for i in 2:
		await get_tree().process_frame
