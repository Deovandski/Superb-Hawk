extends Node2D
## One flight of Superb Hawk v2: the endless flight the 2014 design described.
## Hold (mouse, finger, Space or Up) to climb, let go to glide. Hawk stays on the left; the world scrolls in from the
## right through the forest, desert and city. Eat the small birds before Hawk starves, dodge everything else.

signal finished(result: Dictionary)
signal pause_requested

const Data := preload("res://v2/data.gd")
const Art := preload("res://v2/art.gd")

const SKY_KEY := Color8(153, 217, 234)  ## the 2014 backgrounds' sky colour, made see-through by bg_sky.gdshader
const HAWK_FRAME := Vector2(100, 100)
const HAWK_FLOOR := Data.GROUND_Y - 82.0
const PAUSE_RECT := Rect2(752, 8, 40, 40)
const HIT_GRACE := 1.3  ## seconds Hawk blinks after a hit, when nothing can hurt him

var audio: Node
var title_font: Font
var body_font: Font

# ---- the flight
var t := 0.0
var world_t := 0.0
var distance := 0.0  ## pixels flown
var score := 0.0
var food_gain := 0
var eaten := 0
var foods_seen := {}
var kinds_hit := {}
var time_since_eat := 0.0
var max_stamina := 5
var stamina := 5.0
var base_speed := 210.0
var difficulty := 0.0
var skill := 0.2
var running := true
var dying := false
var death_kind := ""
var death_t := 0.0
var cause := ""
var killer := ""  ## what took the last stamina bar (an obstacle kind), for the Game Over screen
## Test runs only: nothing hurts Hawk.
var test_invulnerable := false
## Power-ups bought in the Hawk Market for this flight (#4). They start with the flight.
var start_powerups: Array = []
## Tests only: fly in this one scenario the whole time ("" = the 2014 rule).
var test_biome := ""
## Obstacles sent so far (the boss and its dashes aren't counted). For tests and the city check (#5).
var obstacles_spawned := 0
var challenges_done: Array[String] = []
var bonus_score := 0
var shake := 0.0
var started := false

# ---- Hawk
var hawk_y := 40.0
var vy := 0.0
var hawk_frame := 0
var hawk_anim := 0.0
var grace := 0.0
var helmet := false
var effects := {}  ## power-up id -> seconds left
var lasting := 1.0

# ---- the world
var tiles: Array = []  ## {biome, x}
var biome_run := "forest"
var biome_left := 3
var hawk_biome := "forest"
var bg_textures := {}
var entities: Array = []
var shots: Array = []
var minis: Array = []
var particles: Array = []
var popups: Array = []
var clouds: Array = []
var next_obstacle := 700.0
var next_food := 350.0
var next_powerup := 2600.0
var next_boss_m := 700.0
var boss = null
var banner_text := ""
var banner_t := 0.0
var textures := {}
var rng := RandomNumberGenerator.new()

## Test runs (tests/) fly Hawk themselves with this on. Not reachable from the game's menus.
var autopilot := false
var sky_layer: Node2D
var bg_layer: Node2D
var press_latched := false


func _ready() -> void:
	rng.randomize()
	for id in Data.BIOMES:
		bg_textures[id] = load(Data.BIOMES[id].bg)
	max_stamina = 5 + Save.level("stomach")
	stamina = max_stamina
	lasting = 1.0 + 0.2 * Save.level("lasting")
	helmet = Save.level("helmet_start") > 0
	var first := test_biome if test_biome != "" else "forest"
	tiles = [{"biome": first, "x": 0.0}, {"biome": first, "x": 800.0}]
	hawk_biome = first
	biome_left = [2, 4, 6][rng.randi_range(0, 2)]
	for i in 7:
		clouds.append({"x": rng.randf_range(0, 900), "y": rng.randf_range(20, 170), "s": rng.randf_range(0.6, 1.3), "p": rng.randf_range(0.08, 0.2)})
	# The 2014 backgrounds draw on their own layer, whose shader makes their flat sky see-through, so the new sky,
	# clouds and far hills can show behind them.
	sky_layer = Node2D.new()
	sky_layer.z_index = -2
	sky_layer.draw.connect(_draw_sky)
	add_child(sky_layer)
	bg_layer = Node2D.new()
	var mat := ShaderMaterial.new()
	mat.shader = load("res://v2/bg_sky.gdshader")
	bg_layer.material = mat
	bg_layer.draw.connect(_draw_tiles)
	bg_layer.z_index = -1
	add_child(bg_layer)
	if audio:
		audio.sfx("startup")
		audio.play_music(Data.BIOMES[first].music)
	_banner(Data.BIOMES[first].name)
	for i in start_powerups.size():
		_power(start_powerups[i], Vector2(0, -50 - 28 * i))


func _tex(path: String) -> Texture2D:
	if not textures.has(path):
		textures[path] = load(path)
	return textures[path]


# ================================================================ input

func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
		if PAUSE_RECT.grow(6).has_point(get_global_mouse_position()):
			pause_requested.emit()
			get_viewport().set_input_as_handled()
		else:
			press_latched = true
	elif event is InputEventKey and event.pressed and not event.echo:
		if event.keycode in [KEY_ESCAPE, KEY_P]:
			pause_requested.emit()
			get_viewport().set_input_as_handled()


func _holding() -> bool:
	if Input.is_key_pressed(KEY_SPACE) or Input.is_key_pressed(KEY_UP) or Input.is_key_pressed(KEY_W):
		return true
	if Input.is_mouse_button_pressed(MOUSE_BUTTON_LEFT):
		return not PAUSE_RECT.grow(6).has_point(get_global_mouse_position())
	return false


func _autopilot() -> bool:
	var center := hawk_y + 51.0
	var target := 220.0
	var best := 9999.0
	for e in entities:
		if e.cat in ["food", "power"] and e.x > Data.HAWK_X and e.x < 520.0 and e.x < best:
			best = e.x
			target = e.y + e.h / 2.0
	for e in entities:
		if e.cat == "obstacle" and e.d.damage > 0 and e.x < Data.HAWK_X + 300.0 and e.x + e.w > Data.HAWK_X - 20.0:
			var r := _entity_hit_rect(e)
			if target > r.position.y - 45.0 and target < r.end.y + 45.0:
				target = r.position.y - 55.0 if (r.position.y > 110.0 or r.end.y > 330.0) else r.end.y + 55.0
	for sh in shots:
		if sh.p.x > Data.HAWK_X and sh.p.x < Data.HAWK_X + 320.0 and absf(sh.p.y - target) < 70.0:
			target = sh.p.y - 90.0 if sh.p.y > 160.0 else sh.p.y + 90.0
	if boss != null:
		var br := _boss_rect()
		if absf(target - br.get_center().y) < 90.0:
			target = br.end.y + 60.0 if br.get_center().y < 220.0 else br.position.y - 60.0
	target = clampf(target, 30.0, HAWK_FLOOR + 40.0)
	return center - target > -vy * 0.18


# ================================================================ update

func _process(delta: float) -> void:
	if get_tree().paused:
		return
	var dt := minf(delta, 1.0 / 30.0)
	t += dt
	var holding := _holding() or press_latched
	if autopilot:
		holding = _autopilot()
	press_latched = false
	if holding:
		started = true

	var time_factor := 1.0
	if effects.has("slow"):
		time_factor *= 0.5
	if effects.has("rocket"):
		time_factor *= 2.0
	if dying:
		time_factor *= clampf(1.0 - death_t / 1.6, 0.0, 1.0)
	var wdt := dt * time_factor
	world_t += wdt

	difficulty = clampf(distance / Data.PIXELS_PER_METER / 3500.0, 0.0, 1.0)
	var speed := base_speed * (1.0 + 0.65 * difficulty)
	var move := speed * wdt
	distance += move

	if not dying:
		_update_hawk(dt, holding)
		_update_flight_stats(dt, move)
	else:
		_update_death(dt)

	_scroll_tiles(move)
	for c in clouds:
		c.x -= move * c.p
		if c.x < -80:
			c.x = 880 + rng.randf_range(0, 200)
			c.y = rng.randf_range(20, 170)

	if not dying:
		_spawn(move)
	_update_entities(wdt, move, speed)
	_update_shots(wdt)
	_update_minis(dt)
	_update_particles(dt)
	if not dying:
		_collide()
	_update_loops()
	shake = maxf(0.0, shake - dt * 2.5)
	banner_t = maxf(0.0, banner_t - dt)
	queue_redraw()
	bg_layer.queue_redraw()
	sky_layer.queue_redraw()


func _update_hawk(dt: float, holding: bool) -> void:
	# Like the 2014 hawk: holding builds up lift, letting go builds up gravity, both up to a limit.
	if not started:
		vy = minf(vy + 120.0 * dt, 60.0)  # a slow glide until the first touch
	elif holding:
		vy = maxf(vy - 1700.0 * dt, -330.0)
	else:
		vy = minf(vy + 1150.0 * dt, 300.0)
	if holding and hawk_anim > 0.06 and audio and rng.randf() < 0.08:
		audio.sfx("flap", -10.0)
	hawk_y += vy * dt
	if hawk_y < 0:
		hawk_y = 0
		vy = maxf(vy, 0)
	if hawk_y > HAWK_FLOOR:  # the ground doesn't hurt, it just stops Hawk (2014 design)
		hawk_y = HAWK_FLOOR
		vy = minf(vy, 0)
	hawk_anim += dt
	var frame_time := 0.06 if holding else 0.12
	if hawk_anim > frame_time:
		hawk_anim = 0.0
		hawk_frame = (hawk_frame + 1) % 9
	grace = maxf(0.0, grace - dt)
	for k in effects.keys():
		effects[k] -= dt
		if effects[k] <= 0:
			effects.erase(k)
			if audio:
				audio.sfx("powerdown", -6.0)


func _update_flight_stats(dt: float, move: float) -> void:
	var hunger := 1.0 / (13.0 * (1.0 + 0.3 * Save.level("metabolism")))
	if not test_invulnerable:
		stamina -= hunger * dt
	if stamina <= 0.0:
		stamina = 0.0
		_die("starved")
		return
	var meters := move / Data.PIXELS_PER_METER
	score += meters * (2.0 if effects.has("rocket") else 1.0)
	time_since_eat += dt
	skill = minf(1.0, skill + dt / 70.0)
	_check_challenges(false)
	# Hawk crosses into a new scenario: say so, and change the music.
	var under := _biome_at(Data.HAWK_X + 50)
	if under != hawk_biome:
		hawk_biome = under
		_banner(Data.BIOMES[under].name)
		if audio and boss == null:
			audio.play_music(Data.BIOMES[under].music)


# ================================================================ backgrounds

func _scroll_tiles(move: float) -> void:
	for tile in tiles:
		tile.x -= move
	while tiles[0].x <= -800.0:
		tiles.pop_front()
	while tiles.size() < 3:
		var last = tiles[tiles.size() - 1]
		tiles.append({"biome": _next_biome(), "x": last.x + 800.0})


## The 2014 rule: a scenario repeats 2, 4 or 6 times, then one of the other two follows at random.
func _next_biome() -> String:
	if test_biome != "":
		return test_biome
	if biome_left <= 0:
		var others: Array = Data.BIOME_ORDER.filter(func(b): return b != biome_run)
		biome_run = others[rng.randi_range(0, others.size() - 1)]
		biome_left = [2, 4, 6][rng.randi_range(0, 2)]
	biome_left -= 1
	return biome_run


func _biome_at(x: float) -> String:
	for tile in tiles:
		if x >= tile.x and x < tile.x + 800.0:
			return tile.biome
	return tiles[tiles.size() - 1].biome


# ================================================================ spawning

func _spawn(move: float) -> void:
	next_obstacle -= move
	next_food -= move
	next_powerup -= move
	var spawn_biome := _biome_at(820)
	var m := distance / Data.PIXELS_PER_METER

	if boss == null and m >= next_boss_m:
		_start_boss()

	if next_obstacle <= 0:
		var gap := lerpf(560.0, 250.0, difficulty) * (1.0 - 0.25 * skill) * rng.randf_range(0.8, 1.3)
		gap /= float(Data.BIOMES[spawn_biome].busy)  # the city sends more (#5)
		if boss != null:
			gap *= 2.5
		next_obstacle = gap
		if boss == null or rng.randf() < 0.3:
			var table: Dictionary = Data.SPAWNS[spawn_biome].duplicate()
			for k in table.keys():
				if m < Data.MIN_METERS.get(k, 0):
					table.erase(k)
			_spawn_obstacle(_weighted(table))
	if next_food <= 0:
		next_food = rng.randf_range(260.0, 480.0)
		_spawn_food(_weighted(Data.FOOD_BY_BIOME[spawn_biome]))
	if next_powerup <= 0:
		next_powerup = rng.randf_range(2600.0, 4200.0) / (1.0 + 0.35 * Save.level("lucky"))
		_spawn_powerup()


func _weighted(table: Dictionary) -> String:
	var total := 0
	for k in table:
		total += int(table[k])
	var r := rng.randi_range(1, total)
	for k in table:
		r -= int(table[k])
		if r <= 0:
			return k
	return table.keys()[0]


func _ground_free(width: float) -> bool:
	for e in entities:
		if e.cat == "obstacle" and e.lane in ["ground", "grid"] and e.x + e.w > 800.0 - 40.0:
			return false
	return width > 0


func _spawn_obstacle(kind: String) -> void:
	var d: Dictionary = Data.OBSTACLES[kind]
	var scale: float = d.get("scale", 1.0)
	var w: float = d.frame.x * scale
	var h: float = d.frame.y * scale
	var e := {"cat": "obstacle", "kind": kind, "d": d, "x": 820.0, "y": 0.0, "w": w, "h": h, "scale": scale, "t": rng.randf() * 2.0,
		"lane": d.lane, "speed": d.get("speed", 1.0), "hit_done": false, "reload": rng.randf_range(0.8, d.get("reload", 1.0)),
		"aim": PI * 1.15, "recoil": 0.0, "bob": rng.randf() * TAU}
	match d.lane:
		"ground":
			if not _ground_free(w):
				next_obstacle = 120.0
				return
			e.y = d.y
		"grid":
			if not _ground_free(w):
				next_obstacle = 120.0
				return
			e.y = rng.randf_range(185.0, 300.0)
			e.h = Data.GROUND_Y - e.y
		"air":
			e.y = rng.randf_range(30.0, Data.GROUND_Y - h - 70.0)
	if kind == "wind":
		e.up = rng.randf() < 0.5
		e.y = rng.randf_range(40.0, 260.0)
	obstacles_spawned += 1
	entities.append(e)
	if audio and d.get("sound", "") == "screech":
		audio.sfx("screech", -6.0)


func _spawn_food(kind: String) -> void:
	var y := rng.randf_range(40.0, Data.GROUND_Y - 150.0)
	entities.append({"cat": "food", "kind": kind, "d": Data.FOOD[kind], "x": 820.0, "y": y, "base_y": y, "w": 75.0, "h": 75.0,
		"t": rng.randf() * 2.0, "bob": rng.randf() * TAU, "lane": "air"})


func _spawn_powerup() -> void:
	var kinds: Array = Data.POWERUPS.keys()
	if helmet:
		kinds.erase("helmet")
	if max_stamina >= 9:
		kinds.erase("stamina_up")
	var kind: String = kinds[rng.randi_range(0, kinds.size() - 1)]
	var y := rng.randf_range(60.0, 300.0)
	entities.append({"cat": "power", "kind": kind, "x": 820.0, "y": y, "base_y": y, "w": 48.0, "h": 48.0, "t": 0.0, "lane": "air"})


func _start_boss() -> void:
	next_boss_m += 1200.0
	boss = {"t": 0.0, "x": 900.0, "y": 140.0, "phase": "enter", "dash_x": 0.0, "hit_cool": 0.0, "frame": 0}
	_banner("RC Helicopter!")
	if audio:
		audio.play_music("res://audio/v2_boss.ogg")


# ================================================================ moving things

func _update_entities(wdt: float, move: float, speed: float) -> void:
	var hawk_c := _hawk_center()
	for e in entities:
		e.t += wdt
		match e.cat:
			"obstacle":
				if e.lane == "air":
					e.x -= move * e.speed
					if e.kind in ["drone", "rc_heli"]:
						e.y += sin(e.t * 3.0 + e.bob) * 30.0 * wdt
				else:
					e.x -= move
				if e.d.has("shoots"):
					_update_shooter(e, wdt, hawk_c)
			"food":
				e.x -= move * 1.15
				e.y = e.base_y + sin(e.t * 3.0 + e.bob) * 18.0
			"power":
				e.x -= move * 0.9
				e.y = e.base_y + sin(e.t * 2.5) * 14.0
		if e.cat == "obstacle" and not e.get("passed", false) and e.x + e.w < Data.HAWK_X and e.d.damage > 0:
			e.passed = true
			if not e.hit_done and not dying:
				score += 10  # dodged it (v0.9 gave 10 too)
	entities = entities.filter(func(e): return e.x + e.w > -60.0 and not e.get("gone", false))
	if boss != null:
		_update_boss(wdt, speed)


func _update_shooter(e: Dictionary, wdt: float, hawk_c: Vector2) -> void:
	var muzzle := Vector2(e.x + 20, e.y + 32)
	e.recoil = maxf(0.0, e.recoil - wdt * 4.0)
	if e.x > 790.0 or e.x < Data.HAWK_X + 110.0:
		return
	var want := (hawk_c - muzzle).angle()
	e.aim = lerp_angle(e.aim, want, minf(1.0, wdt * 4.0))
	e.reload -= wdt
	if e.reload <= 0.0:
		e.reload = e.d.reload * rng.randf_range(0.9, 1.3)
		var sd: Dictionary = Data.SHOTS[e.d.shoots]
		var v: Vector2
		if sd.gravity > 0.0:
			var tt := maxf(0.5, (muzzle.x - hawk_c.x) / sd.speed)
			v = Vector2((hawk_c.x - muzzle.x) / tt, (hawk_c.y - muzzle.y) / tt - 0.5 * sd.gravity * tt)
		else:
			v = Vector2.from_angle(e.aim) * sd.speed
		shots.append({"kind": e.d.shoots, "d": sd, "p": muzzle + Vector2.from_angle(e.aim) * 30.0, "v": v, "from": e.kind})
		e.recoil = 1.0
		if audio:
			audio.sfx(sd.sound, -4.0)


func _update_shots(wdt: float) -> void:
	for s in shots:
		s.v.y += s.d.gravity * wdt
		s.p += s.v * wdt
	shots = shots.filter(func(s): return s.p.x > -20 and s.p.x < 820 and s.p.y > -40 and s.p.y < Data.GROUND_Y and not s.get("gone", false))


func _update_boss(wdt: float, speed: float) -> void:
	# The 2014 design: a boss that, unlike everything else, moves up, down, left and right on a set path, then
	# leaves if Hawk survives long enough. This one dashes at Hawk's height three times, with a warning first.
	boss.t += wdt
	boss.hit_cool = maxf(0.0, boss.hit_cool - wdt)
	var bt: float = boss.t
	match boss.phase:
		"enter":
			boss.x = lerpf(boss.x, 560.0, minf(1.0, wdt * 2.0))
			if bt > 2.0:
				boss.phase = "hover"
				boss.t = 0.0
		"hover":
			boss.x = 560.0 + sin(bt * 1.3) * 90.0
			boss.y = 160.0 + sin(bt * 2.1) * 110.0
			if bt > 3.5:
				boss.phase = "warn"
				boss.t = 0.0
				boss.dashes = boss.get("dashes", 0) + 1
		"warn":
			boss.y = lerpf(boss.y, clampf(hawk_y + 20.0, 30.0, 330.0), minf(1.0, wdt * 3.0))
			if bt > 0.9:
				boss.phase = "dash"
				boss.t = 0.0
		"dash":
			boss.x -= (speed + 520.0) * wdt
			if boss.x < -260.0:
				boss.x = 860.0
				boss.phase = "hover" if boss.dashes < 3 else "leave"
				boss.t = 0.0
		"leave":
			boss.x -= 140.0 * wdt
			boss.y -= 160.0 * wdt
			if boss.y < -120.0:
				var reward := 15
				food_gain += reward
				bonus_score += 200
				score += 200
				_popup("Boss survived! +200, +%d food" % reward, Vector2(400, 150), Color("ffd43b"))
				if audio:
					audio.sfx("challenge")
					audio.play_music(Data.BIOMES[hawk_biome].music)
				boss = null


func _boss_rect() -> Rect2:
	var d: Dictionary = Data.OBSTACLES.boss
	var s: float = d.scale
	var hit: Rect2 = d.hit
	return Rect2(boss.x + hit.position.x * s, boss.y + hit.position.y * s, hit.size.x * s, hit.size.y * s)


func _update_minis(dt: float) -> void:
	# Strike Team: mini hawks fly out and catch every small bird on screen.
	if effects.has("strike_team"):
		while minis.size() < 3:
			minis.append({"p": _hawk_center(), "target": null, "t": rng.randf()})
	elif minis.size() > 0:
		minis.clear()
	for mh in minis:
		mh.t += dt
		if mh.target == null or mh.target.get("gone", false) or mh.target.x < -40.0:
			mh.target = null
			var best := 99999.0
			for e in entities:
				if e.cat == "food" and e.x < 800 and not e.get("claimed", false):
					var dd: float = mh.p.distance_to(Vector2(e.x + 37, e.y + 37))
					if dd < best:
						best = dd
						mh.target = e
			if mh.target != null:
				mh.target.claimed = true
		var goal: Vector2 = _hawk_center() + Vector2(-20, -40 + 30 * sin(mh.t * 3.0))
		if mh.target != null:
			goal = Vector2(mh.target.x + 37, mh.target.y + 37)
		mh.p = mh.p.move_toward(goal, 700.0 * dt)
		if mh.target != null and mh.p.distance_to(goal) < 18.0:
			_eat(mh.target)
			mh.target = null
			if audio:
				audio.sfx("chirp", -6.0)


func _update_particles(dt: float) -> void:
	for p in particles:
		p.t += dt
		p.v.y += p.g * dt
		p.p += p.v * dt
	particles = particles.filter(func(p): return p.t < p.life)
	for p in popups:
		p.t += dt
		p.p.y -= 30.0 * dt
	popups = popups.filter(func(p): return p.t < 1.6)


# ================================================================ collisions

func _hawk_rect() -> Rect2:
	return Rect2(Data.HAWK_X + 24, hawk_y + 32, 56, 38)


func _hawk_center() -> Vector2:
	return _hawk_rect().get_center()


func _entity_hit_rect(e: Dictionary) -> Rect2:
	if e.cat == "food":
		return Rect2(e.x + 10, e.y + 15, 55, 45)
	if e.cat == "power":
		return Rect2(e.x, e.y, 48, 48)
	var hit: Rect2 = e.d.hit
	var s: float = e.scale
	var r := Rect2(e.x + hit.position.x * s, e.y + hit.position.y * s, hit.size.x * s, hit.size.y * s)
	if e.lane == "grid":
		r.size.y = e.h
	return r


func _collide() -> void:
	var hr := _hawk_rect()
	var reach := hr.grow(16)  # food and power-ups are easier to grab
	for e in entities:
		var er := _entity_hit_rect(e)
		match e.cat:
			"food":
				if reach.intersects(er) and not e.get("gone", false):
					_eat(e)
			"power":
				if reach.intersects(er) and not e.get("gone", false):
					e.gone = true
					_power(e.kind)
			"obstacle":
				if e.kind == "wind":
					if hr.intersects(er):
						vy += (-1500.0 if e.up else 1300.0) * get_process_delta_time()
				elif hr.intersects(er) and not e.hit_done:
					if _hurt(e.d.damage, e.kind, e.d.get("death", "collision")):
						e.hit_done = true
	for s in shots:
		if hr.has_point(s.p) or hr.grow(s.d.radius).has_point(s.p):
			s.gone = true
			_hurt(s.d.damage, s.from, "collision")
	if boss != null and boss.hit_cool <= 0.0 and hr.intersects(_boss_rect()):
		boss.hit_cool = 1.0
		_hurt(1, "boss", "collision")


## Returns true if the hit counted (it didn't land during the blink after a previous hit).
func _hurt(damage: float, kind: String, death: String) -> bool:
	if damage <= 0 or grace > 0.0 or test_invulnerable:
		return false
	kinds_hit[kind] = true
	if effects.has("invincible"):
		_sparks(_hawk_center(), Color("fcc419"))
		grace = 0.3
		return true
	if effects.has("rocket"):
		effects.erase("rocket")
		grace = HIT_GRACE
		_popup("Rocket lost", _hawk_center() + Vector2(0, -40), Color.WHITE)
		if audio:
			audio.sfx("thud")
		return true
	if helmet and damage < 99:
		helmet = false
		grace = HIT_GRACE
		_popup("Helmet!", _hawk_center() + Vector2(0, -40), Color.WHITE)
		if audio:
			audio.sfx("thud", -4.0)
		return true
	skill = maxf(0.0, skill - 0.3)
	shake = 1.0
	_feathers(_hawk_center())
	if damage >= 99:
		killer = kind
		_die(death)
		return true
	stamina -= damage
	grace = HIT_GRACE
	if audio:
		audio.sfx("thud")
	if stamina <= 0.0:
		stamina = 0.0
		killer = kind
		_die(death)
	return true


func _eat(e: Dictionary) -> void:
	if e.get("gone", false):
		return
	e.gone = true
	var d: Dictionary = e.d
	var hunt := effects.has("hunt")
	stamina = minf(float(max_stamina), stamina + d.stamina * (2.0 if hunt else 1.0))
	score += d.points
	var gained: int = d.food * (2 if hunt else 1)
	food_gain += gained
	eaten += 1
	foods_seen[e.kind] = true
	time_since_eat = 0.0
	_popup("+%d" % d.points, Vector2(e.x + 37, e.y), Color.WHITE)
	_sparks(Vector2(e.x + 37, e.y + 37), Color("fff3bf"))
	if audio:
		audio.sfx("munch")


func _power(kind: String, popup_offset := Vector2(0, -50)) -> void:
	var d: Dictionary = Data.POWERUPS[kind]
	match kind:
		"helmet":
			helmet = true
		"stamina_up":
			max_stamina += 1
			stamina = minf(float(max_stamina), stamina + 1.0)
		_:
			effects[kind] = d.seconds * lasting
	_popup(d.name, _hawk_center() + popup_offset, d.color.lightened(0.4))
	if audio:
		audio.sfx("pickup")


func _die(kind: String) -> void:
	if dying:
		return
	dying = true
	death_t = 0.0
	death_kind = kind
	cause = kind
	effects.clear()
	minis.clear()
	if audio:
		audio.sfx("zap" if kind == "electric" else ("gameover" if kind == "starved" else "thud"))
	_check_challenges(true)


func _update_death(dt: float) -> void:
	death_t += dt
	if death_t > 0.8:
		vy = minf(vy + 900.0 * dt, 420.0)
		hawk_y = minf(hawk_y + vy * dt, HAWK_FLOOR + 30.0)
	if death_t > 2.4 and running:
		running = false
		if audio:
			audio.stop_loops()
		finished.emit(result())


func result() -> Dictionary:
	return {"score": int(score), "distance": int(distance / Data.PIXELS_PER_METER), "food": food_gain, "eaten": eaten,
		"cause": cause, "killer": killer, "challenges": challenges_done, "kinds_hit": kinds_hit.keys()}


# ================================================================ challenges

func _check_challenges(at_death: bool) -> void:
	var m := distance / Data.PIXELS_PER_METER
	for c in Data.CHALLENGES:
		var id: String = c.id
		var done := Save.tiers_done(id)
		while done < c.targets.size():
			var target: int = c.targets[done]
			var ok := false
			match id:
				"distance":
					ok = m >= target
				"eat":
					ok = eaten >= target
				"fasting":
					ok = time_since_eat >= target and not dying
				"die_at":
					ok = at_death and m >= target and m < target + Data.DIE_AT_WINDOW
				"every_obstacle":
					var all := {}
					for k in Save.data.obstacles_hit:
						all[k] = true
					for k in kinds_hit:
						all[k] = true
					ok = all.size() >= Data.OBSTACLE_KINDS.size()
				"every_food":
					ok = foods_seen.size() >= Data.FOOD.size()
			if not ok:
				break
			var reward: int = c.food[done]
			done += 1
			Save.data.challenges[id] = done
			food_gain += reward
			bonus_score += reward * 5
			score += reward * 5
			var text: String = _challenge_text(c, done - 1)
			challenges_done.append(text)
			_popup("Challenge: %s (+%d food)" % [text, reward], Vector2(400, 110), Color("b2f2bb"))
			if audio:
				audio.sfx("challenge")


static func _challenge_text(c: Dictionary, tier: int) -> String:
	var target: int = c.targets[mini(tier, c.targets.size() - 1)]
	if c.id == "die_at":
		return c.text % [target, target + Data.DIE_AT_WINDOW]
	if "%d" in c.text:
		return c.text % target
	return c.text


# ================================================================ effects helpers

func _banner(text: String) -> void:
	banner_text = text
	banner_t = 2.2


func _popup(text: String, p: Vector2, color: Color) -> void:
	popups.append({"text": text, "p": p, "t": 0.0, "c": color})


func _feathers(p: Vector2) -> void:
	for i in 10:
		particles.append({"p": p, "v": Vector2(rng.randf_range(-160, 160), rng.randf_range(-220, -40)), "g": 380.0, "t": 0.0,
			"life": 1.0, "c": Color("d9822b"), "s": 4.0})


func _sparks(p: Vector2, color: Color) -> void:
	for i in 8:
		particles.append({"p": p, "v": Vector2.from_angle(rng.randf() * TAU) * rng.randf_range(60, 180), "g": 0.0, "t": 0.0,
			"life": 0.45, "c": color, "s": 3.0})


func _update_loops() -> void:
	if audio == null:
		return
	var engine := boss != null
	var electric := false
	var wind := false
	for e in entities:
		if e.x < 800 and e.cat == "obstacle":
			engine = engine or e.kind in ["drone", "rc_heli"]
			electric = electric or e.kind == "power_grid"
			wind = wind or e.kind == "wind"
	audio.loop("engine", engine and not dying)
	audio.loop("electric", electric and not dying)
	audio.loop("wind", wind and not dying)
	audio.loop("rocket", effects.has("rocket"))


# ================================================================ drawing

func _sheet_src(frame: Vector2i, sheet: Vector2i, index: int) -> Rect2:
	var i := index % (sheet.x * sheet.y)
	return Rect2((i % sheet.x) * frame.x, (i / sheet.x) * frame.y, frame.x, frame.y)


func _draw() -> void:
	var off := Vector2(rng.randf_range(-1, 1), rng.randf_range(-1, 1)) * shake * 8.0
	bg_layer.position = off
	draw_set_transform(off)
	for e in entities:
		_draw_entity(e)
	if boss != null:
		_draw_boss()
	for s in shots:
		draw_circle(s.p, s.d.radius, s.d.color)
		if s.kind != "stone":
			draw_line(s.p, s.p - s.v.normalized() * 14.0, Color(s.d.color, 0.5), 2.0)
	_draw_hawk()
	for mh in minis:
		var tex := _tex("res://original/Superb Hawk/Superb Hawk Character Sprite - v3.png")
		var src := _sheet_src(Vector2i(100, 100), Vector2i(3, 3), int(mh.t * 14.0))
		draw_texture_rect_region(tex, Rect2(mh.p - Vector2(20, 20), Vector2(40, 40)), src, Color("f3d9fa"))
	for p in particles:
		draw_circle(p.p, p.s, Color(p.c, 1.0 - p.t / p.life))
	draw_set_transform(Vector2.ZERO)
	_draw_hud()


func _draw_sky() -> void:
	var ci := sky_layer
	var a: Color = Data.BIOMES[hawk_biome].sky
	ci.draw_rect(Rect2(0, 0, 800, 480), a.lightened(0.15))
	ci.draw_rect(Rect2(0, 240, 800, 240), a)
	ci.draw_circle(Vector2(660, 70), 34, Color(1, 0.97, 0.75, 0.9))
	for c in clouds:
		Art.cloud(ci, Vector2(c.x, c.y), c.s, 0.85)
	# Far hills, slow parallax, tinted by scenario.
	var far := fmod(distance * 0.15, 400.0)
	var col := Color("b7e4c7") if hawk_biome == "forest" else (Color("ffe8a3") if hawk_biome == "desert" else Color("c5d3e0"))
	for i in 4:
		var x := i * 400.0 - far
		if hawk_biome == "city":
			for k in 6:
				var hh := 60.0 + float((k * 37 + i * 13) % 70)
				ci.draw_rect(Rect2(x + k * 66, Data.GROUND_Y - 60 - hh, 52, hh + 60), col)
		else:
			var pts := PackedVector2Array([Vector2(x, Data.GROUND_Y), Vector2(x + 90, Data.GROUND_Y - 110), Vector2(x + 200, Data.GROUND_Y - 60),
				Vector2(x + 310, Data.GROUND_Y - 140), Vector2(x + 400, Data.GROUND_Y)])
			ci.draw_colored_polygon(pts, col)


func _draw_tiles() -> void:
	for tile in tiles:
		bg_layer.draw_texture_rect(bg_textures[tile.biome], Rect2(tile.x, 0, 801, 500), false)


func _draw_entity(e: Dictionary) -> void:
	match e.cat:
		"food":
			var tex := _tex(e.d.tex)
			var src := _sheet_src(Vector2i(75, 75), Vector2i(3, 3), int(e.t / 0.09))
			draw_texture_rect_region(tex, Rect2(e.x, e.y, 75, 75), src)
		"power":
			var d: Dictionary = Data.POWERUPS[e.kind]
			Art.powerup(self, Vector2(e.x + 24, e.y + 24), e.kind, d.color, e.t, title_font)
		"obstacle":
			var d: Dictionary = e.d
			if d.has("tex"):
				var tex := _tex(d.tex)
				var idx := int(e.t * 1000.0 / d.ms)
				var src := _sheet_src(d.frame, d.sheet, idx)
				var dest := Rect2(e.x, e.y, e.w, e.h)
				if e.lane == "grid":
					src.size.y = e.h
				draw_texture_rect_region(tex, dest, src)
			else:
				match d.art:
					"fence":
						Art.fence(self, Vector2(e.x, e.y))
					"drone":
						Art.drone(self, Vector2(e.x, e.y), e.t)
					"hunter":
						Art.hunter(self, Vector2(e.x, e.y), d.shirt, e.aim, e.recoil)
						if e.kind == "pro_hunter" and e.x < 790 and e.x > Data.HAWK_X + 110:
							var muzzle := Vector2(e.x + 20, e.y + 32)
							draw_dashed_line(muzzle, muzzle + Vector2.from_angle(e.aim) * 600.0, Color(1, 0.2, 0.2, 0.35), 1.5, 8.0)
					"kid":
						Art.kid(self, Vector2(e.x, e.y), e.recoil)
					"wind":
						Art.wind(self, Rect2(e.x, e.y, e.w, e.h), e.t, e.up)


func _draw_boss() -> void:
	var d: Dictionary = Data.OBSTACLES.boss
	var s: float = d.scale
	var tex := _tex(d.tex)
	var src := _sheet_src(d.frame, d.sheet, int(boss.t * 1000.0 / d.ms))
	var tint := Color.WHITE
	if boss.phase == "warn" and fmod(boss.t, 0.2) < 0.1:
		tint = Color(1, 0.5, 0.5)
		draw_line(Vector2(0, boss.y + 40), Vector2(boss.x, boss.y + 40), Color(1, 0.2, 0.2, 0.3), 3.0)
	draw_texture_rect_region(tex, Rect2(boss.x, boss.y, d.frame.x * s, d.frame.y * s), src, tint)


func _draw_hawk() -> void:
	var pos := Vector2(Data.HAWK_X, hawk_y)
	if dying:
		var electric := death_kind == "electric"
		var body := _tex("res://original/Superb Hawk/Dying by Electrical current -Superb Hawk Sprite - v1.png" if electric else
			"res://original/Superb Hawk/Dying by hitting Obstacles -Superb Hawk Sprite - v1.png")
		var burst := _tex("res://original/Superb Hawk/Electric death animation -- v2.png" if electric else
			"res://original/Superb Hawk/Collision death animation  -- v2.png")
		var idx := int(death_t / 0.09)
		draw_texture_rect_region(body, Rect2(pos, HAWK_FRAME), _sheet_src(Vector2i(100, 100), Vector2i(3, 3), mini(idx, 8) if death_kind != "starved" else idx))
		if idx < 9 and death_kind != "starved":
			draw_texture_rect_region(burst, Rect2(pos, HAWK_FRAME), _sheet_src(Vector2i(100, 100), Vector2i(3, 3), idx), Color(1, 1, 1, 0.85))
		return
	var tex := _tex("res://original/Superb Hawk/Superb Hawk Character Sprite - v3.png")
	var alpha := 1.0
	if grace > 0.0 and fmod(grace, 0.16) < 0.08:
		alpha = 0.35
	if effects.has("invincible"):
		draw_circle(pos + Vector2(52, 52), 46 + sin(t * 10.0) * 3.0, Color(1, 0.85, 0.2, 0.28))
	if effects.has("rocket"):
		var back := pos + Vector2(18, 58)
		draw_rect(Rect2(back.x - 6, back.y - 7, 30, 14), Color("e9ecef"))
		for i in 3:
			var fl := 14.0 + rng.randf_range(0, 16)
			draw_colored_polygon(PackedVector2Array([back + Vector2(-6, -6 + i * 2), back + Vector2(-6 - fl, 0), back + Vector2(-6, 6 - i * 2)]),
				Color("ffa94d") if i == 0 else Color("ffe066"))
	draw_texture_rect_region(tex, Rect2(pos, HAWK_FRAME), _sheet_src(Vector2i(100, 100), Vector2i(3, 3), hawk_frame), Color(1, 1, 1, alpha))
	if helmet:
		Art.helmet(self, pos + Vector2(70, 40))


func _draw_hud() -> void:
	var white := Color.WHITE
	var shadow := Color(0, 0, 0, 0.55)
	_label(title_font, 26, "%d" % int(score), Vector2(14, 34), white, shadow)
	_label(body_font, 15, "%d m" % int(distance / Data.PIXELS_PER_METER), Vector2(16, 54), white, shadow)
	# Food bank for this flight, with a small bird.
	var bird := _tex(Data.FOOD.light_blue.tex)
	draw_texture_rect_region(bird, Rect2(14, 58, 30, 30), Rect2(0, 0, 75, 75))
	_label(title_font, 18, "%d" % food_gain, Vector2(46, 82), Color("fff3bf"), shadow)
	var bar_w := max_stamina * 26.0 + 4.0
	Art.stamina_bar(self, Vector2(400 - bar_w / 2.0, 10), stamina, max_stamina, fmod(t, 0.5) < 0.25)
	if stamina < 1.5 and not dying:
		_label(body_font, 14, "Hungry! Eat small birds", Vector2(400 - 80, 50), Color("ffe3e3"), shadow)
	# Power-ups running, with time left.
	var x := 250.0
	if helmet:
		Art.icon(self, Vector2(x, 66), "helmet", title_font)
		x += 34
	for k in effects:
		var d: Dictionary = Data.POWERUPS[k]
		draw_circle(Vector2(x, 66), 14, d.color)
		Art.icon(self, Vector2(x, 66), k, title_font)
		var frac: float = effects[k] / (d.seconds * lasting)
		draw_arc(Vector2(x, 66), 16, -PI / 2, -PI / 2 + TAU * frac, 24, Color.WHITE, 2.5)
		x += 38
	# Pause button.
	draw_rect(PAUSE_RECT, Color(0, 0, 0, 0.35))
	draw_rect(Rect2(PAUSE_RECT.position + Vector2(12, 10), Vector2(6, 20)), white)
	draw_rect(Rect2(PAUSE_RECT.position + Vector2(23, 10), Vector2(6, 20)), white)
	if banner_t > 0.0:
		var a := clampf(banner_t / 0.4, 0.0, 1.0)
		var size := title_font.get_string_size(banner_text, HORIZONTAL_ALIGNMENT_LEFT, -1, 34)
		_label(title_font, 34, banner_text, Vector2(400 - size.x / 2.0, 150), Color(1, 1, 1, a), Color(0, 0, 0, 0.5 * a))
	for p in popups:
		var a2 := clampf(1.6 - p.t, 0.0, 1.0)
		var size2 := body_font.get_string_size(p.text, HORIZONTAL_ALIGNMENT_LEFT, -1, 16)
		_label(body_font, 16, p.text, p.p - Vector2(size2.x / 2.0, 0), Color(p.c, a2), Color(0, 0, 0, 0.6 * a2))
	if not started:
		var hint := "Hold to fly up, let go to glide"
		var s3 := title_font.get_string_size(hint, HORIZONTAL_ALIGNMENT_LEFT, -1, 22)
		_label(title_font, 22, hint, Vector2(400 - s3.x / 2.0, 260), white, shadow)


func _label(font: Font, size: int, text: String, pos: Vector2, color: Color, shadow: Color) -> void:
	draw_string(font, pos + Vector2(2, 2), text, HORIZONTAL_ALIGNMENT_LEFT, -1, size, shadow)
	draw_string(font, pos, text, HORIZONTAL_ALIGNMENT_LEFT, -1, size, color)
