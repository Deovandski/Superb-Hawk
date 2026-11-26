extends Node
## Music and sound effects for v2 (the 2014 design's "Audio & Sound F/X" list). Every file is in res://audio/, made by
## tools/game/make_audio.py. Music and sound can each be turned off in the menu (saved with the game).

const SFX := ["munch", "thud", "screech", "zap", "startup", "pickup", "powerdown", "click", "chirp", "sling", "shot",
	"flap", "gameover", "challenge"]
const LOOPS := ["engine", "electric", "rocket", "wind"]

var music: AudioStreamPlayer
var current_music := ""
var streams := {}
var players: Array[AudioStreamPlayer] = []
var loops := {}


func _ready() -> void:
	music = AudioStreamPlayer.new()
	music.volume_db = -6.0
	add_child(music)
	for n in SFX:
		streams[n] = load("res://audio/sfx_%s.ogg" % n)
	for i in 8:
		var p := AudioStreamPlayer.new()
		p.volume_db = -4.0
		add_child(p)
		players.append(p)
	for n in LOOPS:
		var s: AudioStreamOggVorbis = load("res://audio/sfx_%s.ogg" % n)
		s.loop = true
		var p := AudioStreamPlayer.new()
		p.stream = s
		p.volume_db = -12.0
		add_child(p)
		loops[n] = p


func play_music(path: String) -> void:
	if path == current_music and music.playing:
		return
	current_music = path
	if not Save.data.music:
		music.stop()
		return
	var s: AudioStreamOggVorbis = load(path)
	s.loop = true
	music.stream = s
	music.play()


func refresh_music() -> void:
	if Save.data.music:
		var p := current_music
		current_music = ""
		if p != "":
			play_music(p)
	else:
		music.stop()


func sfx(name: String, volume_db := 0.0) -> void:
	if not Save.data.sound or not streams.has(name):
		return
	for p in players:
		if not p.playing:
			p.stream = streams[name]
			p.volume_db = -4.0 + volume_db
			p.play()
			return


## Turn a looping sound (engine, electric, rocket, wind) on or off.
func loop(name: String, on: bool) -> void:
	var p: AudioStreamPlayer = loops.get(name)
	if p == null:
		return
	on = on and Save.data.sound
	if on and not p.playing:
		p.play()
	elif not on and p.playing:
		p.stop()


func stop_loops() -> void:
	for n in loops:
		loops[n].stop()
