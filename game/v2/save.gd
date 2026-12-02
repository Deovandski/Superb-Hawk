extends Node
## v2 save data, kept on this device only (user://, which is the browser's IndexedDB on the web). Nothing is sent
## anywhere. PRIVACY.md lists every field.

const PATH := "user://superb_hawk_v2.json"
const VERSION := 1

var data := {}


func _ready() -> void:
	load_data()


func defaults() -> Dictionary:
	return {
		"version": VERSION,
		"best_score": 0,
		"best_distance": 0,
		"food": 0,
		"flights": 0,
		"upgrades": {},  # id -> level bought
		"next_flight": [],  # power-ups bought for the next flight (#4), used up when it starts
		"challenges": {},  # id -> tiers done
		"obstacles_hit": [],  # kinds flown into, for "every kind of obstacle"
		"music": true,
		"sound": true,
		"seen_tutorial": false,
	}


func load_data() -> void:
	data = defaults()
	if FileAccess.file_exists(PATH):
		var f := FileAccess.open(PATH, FileAccess.READ)
		if f:
			var parsed = JSON.parse_string(f.get_as_text())
			if parsed is Dictionary:
				for k in parsed:
					if data.has(k):
						data[k] = parsed[k]


func save() -> void:
	var f := FileAccess.open(PATH, FileAccess.WRITE)
	if f:
		f.store_string(JSON.stringify(data, " "))


func level(upgrade: String) -> int:
	return int(data.upgrades.get(upgrade, 0))


func tiers_done(challenge: String) -> int:
	return int(data.challenges.get(challenge, 0))


func reset() -> void:
	data = defaults()
	save()
