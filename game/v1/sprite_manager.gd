extends RefCounted
## Port of Managers/SpriteManager.cs: spawns obstacles and food by scenario, moves them, checks collisions.
##
## Obstacle summary (from the 2014 code):
##   0 Yellow Bigger Bird, 1 Red Bigger Bird, 4 Telephone Pole, 5 WindMill, 6 Building, 7 Helicopter,
##   19 Dark Blue Bird (food), 20 Green Bird (food), 21 Light Blue Bird (food). 2, 3, 8-18 and 22 were reserved.
##
## Kept on purpose, as in v0.9:
## - The red bigger bird was added to the list twice, so it moves twice as fast (and is drawn twice).
## - Difficulty never resets between games; it climbs one level every 900 ticks up to 9.

const Statics := preload("res://v1/statics.gd")
const Sprites := preload("res://v1/sprites.gd")

var g: Statics
var sprite_list: Array = []
var player: Sprites.UserControlledSprite

var obstacles_forest: Array[int] = [0, 1, 21]
var obstacles_desert: Array[int] = [0, 1, 4, 7, 20, 21]
var obstacles_city: Array[int] = [5, 6, 7, 19, 21]

var difficulty_scalator := 900
var difficulty_counter := 0
var current_difficulty := 0
var max_difficulty := 9
var enemy_min_time_spawn: Array[int] = [20, 20, 30, 25, 30, 25, 20, 15, 5, 0]
var enemy_max_time_spawn: Array[int] = [50, 80, 100, 80, 52, 75, 65, 55, 40, 50]
var next_spawn_time := 0
var disable_difficulty := false

var textures := {}
const BACK_BUFFER_WIDTH := 800


func _init(statics: Statics) -> void:
	g = statics
	player = Sprites.UserControlledSprite.new(_tex("Superb Hawk/Superb Hawk Character Sprite - v3"))


func _tex(path: String) -> Texture2D:
	if not textures.has(path):
		textures[path] = load("res://original/%s.png" % path)
	return textures[path]


func _add(tex_path: String, frame: Vector2i, sheet: Vector2i, ms: int, type: int, pos: Vector2, twice := false) -> void:
	var s := Sprites.AutomatedSprite.new(_tex(tex_path), frame, 10, sheet, ms, type)
	s.sprite_position = pos
	s.previous_position = pos
	s.sprite_speed = Vector2(-5, 0)
	sprite_list.append(s)
	if twice:
		sprite_list.append(s)


func spawn_enemy() -> void:
	var selection := -1
	if g.background_used_0_list[1] == 0 or g.background_used_800_list[1] == 0:
		selection = obstacles_forest[g.next(0, obstacles_forest.size())]
	if g.background_used_0_list[1] == 1 or g.background_used_800_list[1] == 1:
		selection = obstacles_desert[g.next(0, obstacles_desert.size())]
	if g.background_used_0_list[1] == 2 or g.background_used_800_list[1] == 2:
		selection = obstacles_city[g.next(0, obstacles_city.size())]
	var w := BACK_BUFFER_WIDTH
	match selection:
		0:
			_add("Obstacles/Yellow Bigger bird -- v3", Vector2i(150, 150), Vector2i(3, 3), 100, 5, Vector2(w, g.next(50, 300)))
		1:
			_add("Obstacles/Red Bigger bird -- v3", Vector2i(150, 150), Vector2i(3, 3), 100, 5, Vector2(w, g.next(50, 300)), true)
		4:
			_add("Obstacles/Telephone Pole -- V2", Vector2i(130, 150), Vector2i(2, 1), 1000, 4, Vector2(w, 317))
		5:
			_add("Obstacles/Windmill -- V2", Vector2i(35, 150), Vector2i(4, 1), 100, 5, Vector2(w, 317))
		6:
			_add("Obstacles/Building Sprite -- V2", Vector2i(125, 250), Vector2i(2, 1), 500, 6, Vector2(w, 215))
		7:
			_add("Obstacles/Helicopter -- V1", Vector2i(111, 37), Vector2i(4, 1), 100, 6, Vector2(w, 72))
		19:
			_add("Food/Dark Blue Small Bird Sprite - v2", Vector2i(75, 75), Vector2i(3, 3), 100, 19, Vector2(w, g.next(50, 300)))
		20:
			_add("Food/Green Small Bird Sprite - v2", Vector2i(75, 75), Vector2i(3, 3), 100, 20, Vector2(w, g.next(50, 300)))
		21:
			_add("Food/Light Blue Smaller Bird Sprite - v2", Vector2i(75, 75), Vector2i(3, 3), 100, 21, Vector2(w, g.next(50, 300)))


## Note: the original gave the yellow and red birds obstacle type 5 (the windmill's number) and the helicopter 6
## (the building's), through the constructor's last argument. Scoring treats them all as obstacles, so it doesn't
## change the game, but the numbers above are copied as they were.


func update_sprites(elapsed_ms: int, pressed_now: bool, client_height: int) -> void:
	player.previous_position = player.sprite_position
	player.update_player(elapsed_ms, pressed_now, client_height)
	var seen := {}
	var i := 0
	while i < sprite_list.size():
		var s = sprite_list[i]
		if not seen.has(s):
			s.previous_position = s.sprite_position
			seen[s] = true
		s.update(elapsed_ms)
		if s.is_out_of_bounds():
			g.obstacle_out_of_bounds = true
			g.type_of_obstacle_out_of_bounds = s.obstacle_type
			sprite_list.remove_at(i)
			i -= 1
		if g.end_game:
			if i >= 0:
				sprite_list.remove_at(i)
				i -= 1
		i += 1


func update(elapsed_ms: int, _dist_traveled: int, pressed_now: bool, client_height: int) -> void:
	g.next_enemy_spawn = next_spawn_time
	sprite_spawn_randomizer()
	if next_spawn_time < 0:
		spawn_enemy()
	update_sprites(elapsed_ms, pressed_now, client_height)
	var i := 0
	while i < sprite_list.size():
		if sprite_list[i].collision_rect().intersects(player.collision_rect()):
			if g.wait_time_between_collision <= 0:
				g.collision = true
				g.type_of_obstacle_collision = sprite_list[i].obstacle_type
				var t: int = sprite_list[i].obstacle_type
				if t == 19 or t == 20 or t == 21:
					sprite_list.remove_at(i)
				g.wait_time_between_collision = 120
		i += 1


func sprite_spawn_randomizer() -> void:
	if next_spawn_time == 0:
		spawn_enemy()
		next_spawn_time = g.next(enemy_min_time_spawn[current_difficulty], enemy_max_time_spawn[current_difficulty])
	else:
		next_spawn_time -= 1
	if not disable_difficulty:
		if difficulty_counter == difficulty_scalator:
			difficulty_counter = 0
			if current_difficulty < max_difficulty:
				current_difficulty += 1
			else:
				disable_difficulty = true
		else:
			difficulty_counter += 1
