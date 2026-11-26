extends RefCounted
## Art drawn in code for the things the 2014 design listed but never got sprites for: the fence, small drone, bird
## hunters, kids with slingshots, wind currents, power-up icons, the helmet and mini hawks. Flat shapes with dark
## outlines, to sit next to the 2014 sprites.

const OUTLINE := Color(0.12, 0.12, 0.14)


static func fence(ci: CanvasItem, pos: Vector2) -> void:
	var wood := Color("b07a48")
	var dark := Color("7a5230")
	for i in 5:
		var x := pos.x + 6 + i * 34
		var pts := PackedVector2Array([Vector2(x, pos.y + 60), Vector2(x, pos.y + 10), Vector2(x + 7, pos.y), Vector2(x + 14, pos.y + 10), Vector2(x + 14, pos.y + 60)])
		ci.draw_colored_polygon(pts, wood)
		ci.draw_polyline(pts, OUTLINE, 1.5)
	for yy in [pos.y + 20, pos.y + 42]:
		ci.draw_rect(Rect2(pos.x, yy, 150, 8), dark)
		ci.draw_rect(Rect2(pos.x, yy, 150, 8), OUTLINE, false, 1.5)


static func drone(ci: CanvasItem, pos: Vector2, t: float) -> void:
	var body := Rect2(pos.x + 18, pos.y + 12, 34, 12)
	ci.draw_rect(body, Color("495057"))
	ci.draw_rect(body, OUTLINE, false, 1.5)
	ci.draw_circle(pos + Vector2(35, 18), 4, Color("ff6b6b") if fmod(t, 0.6) < 0.3 else Color("c92a2a"))
	for side in [-1, 1]:
		var hub := pos + Vector2(35 + side * 24, 8)
		ci.draw_line(pos + Vector2(35 + side * 14, 14), hub, OUTLINE, 2)
		var w := 14.0 * absf(sin(t * 40.0 + side))
		ci.draw_line(hub - Vector2(w, 0), hub + Vector2(w, 0), Color(0.2, 0.2, 0.25, 0.8), 3)
	ci.draw_line(pos + Vector2(26, 24), pos + Vector2(22, 30), OUTLINE, 2)
	ci.draw_line(pos + Vector2(44, 24), pos + Vector2(48, 30), OUTLINE, 2)


## A hunter standing on the ground, aiming up-left. aim: angle of the gun in radians (PI = straight left).
static func hunter(ci: CanvasItem, pos: Vector2, shirt: Color, aim: float, recoil: float) -> void:
	var skin := Color("f1c27d")
	ci.draw_rect(Rect2(pos.x + 11, pos.y + 52, 7, 28), Color("5c4033"))  # legs
	ci.draw_rect(Rect2(pos.x + 22, pos.y + 52, 7, 28), Color("5c4033"))
	ci.draw_rect(Rect2(pos.x + 8, pos.y + 24, 24, 30), shirt)  # shirt
	ci.draw_rect(Rect2(pos.x + 8, pos.y + 24, 24, 30), OUTLINE, false, 1.5)
	ci.draw_circle(pos + Vector2(20, 15), 9, skin)  # head
	ci.draw_arc(pos + Vector2(20, 15), 9, 0, TAU, 20, OUTLINE, 1.5)
	ci.draw_rect(Rect2(pos.x + 8, pos.y + 2, 24, 6), Color("6b4f2a"))  # hat
	ci.draw_rect(Rect2(pos.x + 4, pos.y + 7, 32, 3), Color("6b4f2a"))
	var shoulder := pos + Vector2(20, 32)
	var dir := Vector2.from_angle(aim)
	var start := shoulder - dir * (4.0 + recoil * 6.0)
	ci.draw_line(start, start + dir * 34, Color("343a40"), 4)  # rifle
	ci.draw_line(start - dir * 6, start, Color("8d5524"), 6)


static func kid(ci: CanvasItem, pos: Vector2, pull: float) -> void:
	var skin := Color("e0ac69")
	ci.draw_rect(Rect2(pos.x + 8, pos.y + 38, 5, 18), Color("1c7ed6"))
	ci.draw_rect(Rect2(pos.x + 17, pos.y + 38, 5, 18), Color("1c7ed6"))
	ci.draw_rect(Rect2(pos.x + 6, pos.y + 18, 18, 22), Color("fab005"))
	ci.draw_rect(Rect2(pos.x + 6, pos.y + 18, 18, 22), OUTLINE, false, 1.5)
	ci.draw_circle(pos + Vector2(15, 10), 8, skin)
	ci.draw_arc(pos + Vector2(15, 10), 8, 0, TAU, 20, OUTLINE, 1.5)
	ci.draw_arc(pos + Vector2(15, 7), 8, PI, TAU, 12, Color("5c3d2e"), 4)  # hair
	var fork := pos + Vector2(2, 14)
	ci.draw_line(pos + Vector2(10, 26), fork, Color("8d5524"), 3)
	ci.draw_line(fork, fork + Vector2(-5, -8), Color("8d5524"), 2)
	ci.draw_line(fork, fork + Vector2(4, -8), Color("8d5524"), 2)
	var pouch := fork + Vector2(6 + pull * 8, 2)
	ci.draw_line(fork + Vector2(-5, -8), pouch, Color("212529"), 1)
	ci.draw_line(fork + Vector2(4, -8), pouch, Color("212529"), 1)


## A wind current: swirling streaks. up = true pushes up.
static func wind(ci: CanvasItem, rect: Rect2, t: float, up: bool) -> void:
	ci.draw_rect(rect, Color(1, 1, 1, 0.12))
	for i in 7:
		var phase := fmod(t * 1.6 + i * 0.37, 1.0)
		var x := rect.position.x + 12 + (i * 23) % int(rect.size.x - 24)
		var y := rect.position.y + (rect.size.y * (1.0 - phase) if up else rect.size.y * phase)
		var pts := PackedVector2Array()
		for k in 6:
			var yy := y + (k * 6 if up else -k * 6)
			pts.append(Vector2(x + sin(t * 6 + k * 0.8 + i) * 6, clampf(yy, rect.position.y, rect.end.y)))
		ci.draw_polyline(pts, Color(1, 1, 1, 0.75 * sin(phase * PI)), 2.0)
	var arrow := rect.get_center()
	var d := -1.0 if up else 1.0
	ci.draw_colored_polygon(PackedVector2Array([arrow + Vector2(-10, 0), arrow + Vector2(10, 0), arrow + Vector2(0, 14 * d)]), Color(1, 1, 1, 0.5))


## The round badge a power-up flies in, with its symbol.
static func powerup(ci: CanvasItem, c: Vector2, kind: String, color: Color, t: float, font: Font) -> void:
	var r := 20.0 + sin(t * 5.0) * 1.5
	ci.draw_circle(c, r + 4, Color(1, 1, 1, 0.35))
	ci.draw_circle(c, r, color)
	ci.draw_arc(c, r, 0, TAU, 28, OUTLINE, 2)
	icon(ci, c, kind, font)


static func icon(ci: CanvasItem, c: Vector2, kind: String, font: Font) -> void:
	match kind:
		"helmet":
			ci.draw_colored_polygon(_arc_poly(c + Vector2(0, 4), 12, PI, TAU), Color("e9ecef"))
			ci.draw_rect(Rect2(c.x - 14, c.y + 3, 28, 4), Color("495057"))
		"rocket":
			ci.draw_colored_polygon(PackedVector2Array([c + Vector2(-12, -5), c + Vector2(6, -5), c + Vector2(14, 0), c + Vector2(6, 5), c + Vector2(-12, 5)]), Color("f1f3f5"))
			ci.draw_colored_polygon(PackedVector2Array([c + Vector2(-12, -5), c + Vector2(-18, 0), c + Vector2(-12, 5)]), Color("ffd43b"))
		"invincible":
			ci.draw_colored_polygon(_star(c, 13, 6), Color("fff3bf"))
		"slow":
			ci.draw_colored_polygon(PackedVector2Array([c + Vector2(-9, -12), c + Vector2(9, -12), c + Vector2(0, 0)]), Color("e7f5ff"))
			ci.draw_colored_polygon(PackedVector2Array([c + Vector2(-9, 12), c + Vector2(9, 12), c + Vector2(0, 0)]), Color("e7f5ff"))
		"stamina_up":
			ci.draw_rect(Rect2(c.x - 3, c.y - 11, 6, 22), Color.WHITE)
			ci.draw_rect(Rect2(c.x - 11, c.y - 3, 22, 6), Color.WHITE)
		"strike_team":
			for o in [Vector2(-8, -4), Vector2(6, -8), Vector2(0, 6)]:
				_mini_bird(ci, c + o, 0.5)
		"hunt":
			ci.draw_string(font, c + Vector2(-6, 8), "!", HORIZONTAL_ALIGNMENT_LEFT, -1, 22, Color.WHITE)


static func _mini_bird(ci: CanvasItem, c: Vector2, flap: float) -> void:
	var w := 6.0 + flap * 4.0
	ci.draw_polyline(PackedVector2Array([c + Vector2(-w, -w * 0.5), c, c + Vector2(w, -w * 0.5)]), Color("5c3d2e"), 2)


static func _star(c: Vector2, outer: float, inner: float) -> PackedVector2Array:
	var pts := PackedVector2Array()
	for i in 10:
		var r := outer if i % 2 == 0 else inner
		pts.append(c + Vector2.from_angle(-PI / 2 + i * PI / 5) * r)
	return pts


static func _arc_poly(c: Vector2, r: float, a0: float, a1: float) -> PackedVector2Array:
	var pts := PackedVector2Array()
	for i in 13:
		pts.append(c + Vector2.from_angle(lerpf(a0, a1, i / 12.0)) * r)
	return pts


static func helmet(ci: CanvasItem, head: Vector2) -> void:
	ci.draw_colored_polygon(_arc_poly(head, 13, PI, TAU), Color("ced4da"))
	ci.draw_arc(head, 13, PI, TAU, 12, OUTLINE, 1.5)
	ci.draw_rect(Rect2(head.x - 15, head.y - 1, 30, 4), Color("495057"))


## A soft cloud for the far sky layer.
static func cloud(ci: CanvasItem, c: Vector2, s: float, alpha: float) -> void:
	var col := Color(1, 1, 1, alpha)
	for o in [Vector2(-28, 4), Vector2(0, -8), Vector2(26, 2), Vector2(-6, 8), Vector2(14, 10)]:
		ci.draw_circle(c + o * s, 20 * s, col)


## The stamina bar, drawn like the 2014 one (green blocks in a black frame) but for any number of bars and halves.
static func stamina_bar(ci: CanvasItem, pos: Vector2, value: float, max_bars: int, flash: bool) -> void:
	var w := 26.0
	var total := Rect2(pos, Vector2(max_bars * w + 4, 23))
	ci.draw_rect(total, Color.BLACK)
	ci.draw_rect(total.grow(-2), Color.WHITE)
	for i in max_bars:
		var fill := clampf(value - i, 0.0, 1.0)
		if fill <= 0.0:
			continue
		var col := Color("94d82d") if value > 1.5 else (Color("ff6b6b") if flash else Color("ffa94d"))
		ci.draw_rect(Rect2(pos.x + 3 + i * w, pos.y + 3, (w - 2) * fill, 17), col)
	for i in range(1, max_bars):
		ci.draw_line(Vector2(pos.x + 2 + i * w, pos.y + 2), Vector2(pos.x + 2 + i * w, pos.y + 21), Color.BLACK, 2)
