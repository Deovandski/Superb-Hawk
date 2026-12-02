extends RefCounted
## v2 game data in one place: scenarios, what appears in each, obstacles, food, power-ups, Hawk Market upgrades and
## challenges. Everything here comes from the 2014 design document (Final Superb Hawk Game Design, v3.0) unless it
## says otherwise; the numbers (speeds, costs, targets) are new tuning.

## Scenarios. The 2014 backgrounds are used as they were.
## busy: how many more obstacles the scenario sends (the gap between them is divided by it). The 2014 design:
## "Harder scenarios (the city) bring more obstacles" (#5). The numbers are new tuning. The city's is a little higher
## than it looks: a building or pole is skipped when the last one is still in the way, and the city has the most of them.
const BIOMES := {
	"forest": {"name": "Forest", "bg": "res://original/Backgrounds/FlorestBackground - V2.png", "music": "res://audio/v2_forest.ogg",
		"sky": Color("9dd9ea"), "busy": 1.0},
	"desert": {"name": "Desert", "bg": "res://original/Backgrounds/DesertBackground - V2.png", "music": "res://audio/v2_desert.ogg",
		"sky": Color("b9e2ea"), "busy": 1.1},
	"city": {"name": "City", "bg": "res://original/Backgrounds/CityBackground - V2.png", "music": "res://audio/v2_city.ogg",
		"sky": Color("a9cfe0"), "busy": 1.4},
}
const BIOME_ORDER := ["forest", "desert", "city"]

## What can appear in each scenario, with weights. v0.9 already split obstacles by scenario (forest: bigger birds;
## desert: birds, telephone poles, helicopters; city: windmills, buildings, helicopters); v2 adds the rest of the
## design's list where it fits.
const SPAWNS := {
	"forest": {"yellow_bird": 4, "red_bird": 3, "fence": 3, "kid": 2, "hunter": 2, "pro_hunter": 1, "wind": 1},
	"desert": {"yellow_bird": 2, "red_bird": 2, "pole": 4, "power_grid": 2, "rc_heli": 2, "fence": 2, "hunter": 1, "pro_hunter": 1, "wind": 2},
	"city": {"windmill": 3, "building": 4, "rc_heli": 3, "drone": 3, "power_grid": 1, "pole": 1, "red_bird": 1, "wind": 1},
}
const FOOD_BY_BIOME := {
	"forest": {"light_blue": 4, "green": 3, "dark_blue": 1},
	"desert": {"green": 4, "light_blue": 2, "dark_blue": 2},
	"city": {"dark_blue": 4, "light_blue": 3, "green": 1},
}

## Obstacles. damage: stamina bars lost (99 = instant death, as the design says for the power grid and pro hunters).
## sheet/frame/ms: the 2014 sprite sheets. art: drawn in code for things the 2014 game never got art for.
## hit: the hitbox inside the frame (x, y, w, h).
const OBSTACLES := {
	"yellow_bird": {"name": "Yellow bigger bird", "tex": "res://original/Obstacles/Yellow Bigger bird -- v3.png", "frame": Vector2i(150, 150),
		"sheet": Vector2i(3, 3), "ms": 90, "damage": 1, "hit": Rect2(30, 40, 95, 70), "lane": "air", "speed": 1.25, "sound": "screech"},
	"red_bird": {"name": "Red bigger bird", "tex": "res://original/Obstacles/Red Bigger bird -- v3.png", "frame": Vector2i(150, 150),
		"sheet": Vector2i(3, 3), "ms": 80, "damage": 1, "hit": Rect2(30, 40, 95, 70), "lane": "air", "speed": 1.6, "sound": "screech"},
	"pole": {"name": "Telephone pole", "tex": "res://original/Obstacles/Telephone Pole -- V2.png", "frame": Vector2i(130, 150),
		"sheet": Vector2i(2, 1), "ms": 600, "damage": 1, "hit": Rect2(45, 0, 40, 150), "lane": "ground", "y": 317},
	"windmill": {"name": "Windmill", "tex": "res://original/Obstacles/Windmill -- V2.png", "frame": Vector2i(35, 150),
		"sheet": Vector2i(4, 1), "ms": 80, "damage": 1, "hit": Rect2(2, 0, 31, 150), "lane": "ground", "y": 317, "scale": 1.6},
	"building": {"name": "Building", "tex": "res://original/Obstacles/Building Sprite -- V2.png", "frame": Vector2i(125, 250),
		"sheet": Vector2i(2, 1), "ms": 500, "damage": 1, "hit": Rect2(4, 8, 117, 242), "lane": "ground", "y": 217},
	"rc_heli": {"name": "Remote control helicopter", "tex": "res://original/Obstacles/Helicopter -- V1.png", "frame": Vector2i(111, 37),
		"sheet": Vector2i(4, 1), "ms": 60, "damage": 1, "hit": Rect2(2, 4, 106, 30), "lane": "air", "speed": 1.35, "sound": "engine"},
	"power_grid": {"name": "Power grid", "tex": "res://original/Obstacles/Power Grid  -- V2.png", "frame": Vector2i(100, 400),
		"sheet": Vector2i(2, 1), "ms": 200, "damage": 99, "death": "electric", "hit": Rect2(4, 0, 92, 400), "lane": "grid", "sound": "electric"},
	"fence": {"name": "Fence", "art": "fence", "frame": Vector2i(150, 60), "damage": 1, "hit": Rect2(0, 6, 150, 54), "lane": "ground", "y": 407},
	"drone": {"name": "Small drone", "art": "drone", "frame": Vector2i(70, 30), "damage": 1, "hit": Rect2(4, 4, 62, 22), "lane": "air", "speed": 1.5, "sound": "engine"},
	"hunter": {"name": "Bird hunter (green shirt)", "art": "hunter", "shirt": Color("2f9e44"), "frame": Vector2i(40, 80), "damage": 1,
		"hit": Rect2(8, 0, 24, 80), "lane": "ground", "y": 387, "shoots": "bullet", "reload": 1.6},
	"pro_hunter": {"name": "Pro hunter (red shirt)", "art": "hunter", "shirt": Color("d6336c"), "frame": Vector2i(40, 80), "damage": 1,
		"hit": Rect2(8, 0, 24, 80), "lane": "ground", "y": 387, "shoots": "pro_bullet", "reload": 2.8},
	"kid": {"name": "Kid with a slingshot", "art": "kid", "frame": Vector2i(30, 56), "damage": 1, "hit": Rect2(5, 0, 20, 56),
		"lane": "ground", "y": 411, "shoots": "stone", "reload": 1.3},
	"wind": {"name": "Wind current", "art": "wind", "frame": Vector2i(170, 150), "damage": 0, "hit": Rect2(0, 0, 170, 150), "lane": "air"},
	"boss": {"name": "RC helicopter (boss)", "tex": "res://original/Obstacles/Helicopter -- V1.png", "frame": Vector2i(111, 37),
		"sheet": Vector2i(4, 1), "ms": 40, "damage": 1, "hit": Rect2(2, 4, 106, 30), "lane": "boss", "scale": 2.2, "sound": "engine"},
}

## Shots fired by hunters and kids. damage 99 = instant death.
const SHOTS := {
	"bullet": {"name": "Hunter's shot", "damage": 1, "speed": 520.0, "gravity": 0.0, "radius": 4.0, "sound": "shot", "color": Color("343a40")},
	"pro_bullet": {"name": "Pro hunter's shot", "damage": 99, "speed": 430.0, "gravity": 0.0, "radius": 4.0, "sound": "shot", "color": Color("c92a2a")},
	"stone": {"name": "Slingshot stone", "damage": 0.5, "speed": 430.0, "gravity": 420.0, "radius": 5.0, "sound": "sling", "color": Color("868e96")},
}

## Food: the small birds. stamina: bars restored. points: score. food: what goes into the food bank (the currency).
const FOOD := {
	"light_blue": {"name": "Light blue bird", "tex": "res://original/Food/Light Blue Smaller Bird Sprite - v2.png", "stamina": 0.75, "points": 20, "food": 1},
	"green": {"name": "Green bird", "tex": "res://original/Food/Green Small Bird Sprite - v2.png", "stamina": 0.5, "points": 15, "food": 1},
	"dark_blue": {"name": "Dark blue bird", "tex": "res://original/Food/Dark Blue Small Bird Sprite - v2.png", "stamina": 1.0, "points": 30, "food": 2},
}

## Power-ups (2014 design, section 2.5). Picked up during the flight and used at once; seconds are before upgrades.
const POWERUPS := {
	"helmet": {"name": "Helmet", "desc": "One hit without losing stamina.", "color": Color("adb5bd"), "seconds": 0.0},
	"rocket": {"name": "Rocket", "desc": "Fly twice as fast. A hit only ends the rocket.", "color": Color("f76707"), "seconds": 5.0},
	"invincible": {"name": "Invincibility", "desc": "Hits cost nothing.", "color": Color("fcc419"), "seconds": 7.0},
	"slow": {"name": "Slow Time", "desc": "Everything slows down.", "color": Color("4dabf7"), "seconds": 5.0},
	"stamina_up": {"name": "Increase Stamina", "desc": "One more stamina bar for this flight.", "color": Color("51cf66"), "seconds": 0.0},
	"strike_team": {"name": "Strike Team", "desc": "Mini hawks catch all the food.", "color": Color("e599f7"), "seconds": 6.0},
	"hunt": {"name": "Hunt Mode", "desc": "Food gives twice the stamina and food.", "color": Color("ff8787"), "seconds": 10.0},
}

## The Hawk Market (2014 design: "the Hawk market, where the player buys power-ups", with food as the currency,
## like Jetpack Joyride). Each upgrade has levels; costs are in food.
const UPGRADES := {
	"stomach": {"name": "Bigger Stomach", "desc": "Start with one more stamina bar.", "costs": [40, 120]},
	"metabolism": {"name": "Slow Metabolism", "desc": "Get hungry more slowly.", "costs": [30, 80, 160]},
	"lasting": {"name": "Lasting Power-ups", "desc": "Power-ups last 20% longer per level.", "costs": [25, 70, 140]},
	"lucky": {"name": "Lucky Feathers", "desc": "Power-ups show up more often.", "costs": [35, 90, 180]},
	"helmet_start": {"name": "Hard Head", "desc": "Start every flight wearing a helmet.", "costs": [150]},
}

## Power-ups sold in the Hawk Market for the next flight (#4; the 2014 design: "a Hawk Market where the player buys
## power-ups"). Bought before a flight, they start when it starts and are used up. Prices in food are new tuning.
const POWERUP_PRICES := {"helmet": 12, "stamina_up": 18, "slow": 20, "rocket": 25, "hunt": 25, "invincible": 30, "strike_team": 30}

## Challenges (2014 design, "Player Rewards"): "Fly X amount of distance in 1 game", "Eat X amount of Birds",
## "Fly for 30 seconds without eating a single bird", "Die at X distance", "Fly into every single obstacle once",
## "Collect every type of food once". Numbered ones have tiers; each tier pays food and adds to the flight's score.
const CHALLENGES := [
	{"id": "distance", "text": "Fly %d m in one flight", "targets": [500, 1500, 3000, 6000], "food": [10, 25, 50, 100]},
	{"id": "eat", "text": "Eat %d birds in one flight", "targets": [10, 25, 50, 90], "food": [10, 25, 50, 100]},
	{"id": "fasting", "text": "Fly %d seconds without eating a bird", "targets": [30, 45, 60], "food": [15, 30, 60]},
	{"id": "die_at", "text": "Run out of stamina between %d and %d m", "targets": [300, 1000, 2500], "food": [15, 30, 60]},
	{"id": "every_obstacle", "text": "Fly into every kind of obstacle once (any flights)", "targets": [1], "food": [80]},
	{"id": "every_food", "text": "Eat every kind of small bird in one flight", "targets": [1], "food": [20]},
]
const DIE_AT_WINDOW := 100  ## "die at X": X to X + 100 m

## Every kind of obstacle counted by "Fly into every kind of obstacle once" (the wind current isn't one).
const OBSTACLE_KINDS := ["yellow_bird", "red_bird", "pole", "windmill", "building", "rc_heli", "power_grid", "fence", "drone",
	"hunter", "pro_hunter", "kid", "boss"]

## The first distance (m) each can appear at, so the deadly ones come after Hawk has warmed up.
const MIN_METERS := {"hunter": 120, "kid": 60, "pro_hunter": 450, "power_grid": 250, "drone": 150, "wind": 200}

const PIXELS_PER_METER := 10.0
const GROUND_Y := 467.0
const HAWK_X := 110.0
