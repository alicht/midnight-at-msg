extends SceneTree
## Measures how close the whale and dolphins come to seats, PA, scoreboard, hot dog and each other.  godot --headless --path game -s ../tools/clearance.gd
func _init() -> void:
	var o: Object = load("res://scripts/ocean.gd").new(); var sh: Object = load("res://scripts/show.gd").new(); var low := {}; var A: Object = load("res://scripts/arena.gd").new()
	for a in 180:
		for k in 40: var t := .02 + .78 * k / 39.0; var y := 1.3 + (t - .02) / .38 * 7.7 if t < .4 else (12.0 + (t - .45) / .35 * 10.0 if t > .45 else 12.0); var q: Vector3 = A.p3(TAU * a / 180, t, y + 1.9); var c := Vector2i(floori(q.x / 3), floori(q.z / 3)); low.get_or_add(c, []).append(q)
	var best := {hourglass = [99.0, 0.0], pod_hourglass = [99.0, 0.0], seats = [99.0, 0.0], pa = [99.0, 0.0], board = [99.0, 0.0], hotdog = [99.0, 0.0], dolphin = [99.0, 0.0], people = [99.0, 0.0], pod_seats = [99.0, 0.0], pod_people = [99.0, 0.0], pod_board = [99.0, 0.0], pod_pa = [99.0, 0.0], sail = [99.0, 0.0], pod_sail = [99.0, 0.0]}
	var note := func(k: String, d: float, t: float) -> void: if d < best[k][0]: best[k] = [snappedf(d, .01), snappedf(t, .1)]
	var t := 44.0
	while t < 464.0 + Show.LATER:
		var p: Vector3 = o.whale_at(t); var d: Vector3 = (o.whale_at(t + .2) - o.whale_at(t - .2)).normalized(); var r := d.cross(Vector3.UP).normalized(); var pts: Array = []
		for i in 9: pts.append([p + d * (6.0 - i * 1.5), [.5, 1.1, 1.3, 1.3, 1.2, .9, .6, .35, .4][i]])
		for s: float in [-1, 1]: pts.append([p + d * 1.8 + r * s * 3.9 + Vector3(0, -1.9, 0), .3]); pts.append([p + d * 2.4 + r * s * 2.4 + Vector3(0, -1.3, 0), .4]); pts.append([p - d * 5.8 + r * s * 2.2, .3])
		for x: Array in pts:
			var c: Vector3 = x[0]; note.call("people", c.y - x[1] - 2.0, t); note.call("board", Vector2(maxf(Vector2(c.x, c.z).length() - 9.6, 0), maxf(14.9 - c.y, 0)).length() - x[1], t)
			for q: Vector3 in near(low, c): note.call("seats", (Vector3(q.x, minf(c.y, q.y), q.z) - c).length() - x[1], t)
			for b: AABB in PA: note.call("pa", (c.clamp(b.position, b.end) - c).length() - x[1], t)
			if t > 376 + Show.LATER: note.call("sail", (c.clamp(SAIL.position, SAIL.end) - c).length() - x[1], t)
			if t < 76: var h: Vector3 = sh.dog_at(t); note.call("hotdog", (c.clamp(h - Vector3(1.2, 1, 3), h + Vector3(1.2, 2.4, 3)) - c).length() - x[1], t)
			note.call("hourglass", glass_gap(c, t) - x[1], t)
			for i in 5: note.call("dolphin", (o.dolphin_at(i, t) - c).length() - x[1] - .7, t)
		t += .25
	t = 41.0
	while t < 464.0 + Show.LATER:
		for i in 5:
			var c: Vector3 = o.dolphin_at(i, t); note.call("pod_people", c.y - 2.4, t); note.call("pod_board", Vector2(maxf(Vector2(c.x, c.z).length() - 9.6, 0), maxf(14.9 - c.y, 0)).length() - .7, t)
			if t > 376 + Show.LATER: note.call("pod_sail", (c.clamp(SAIL.position, SAIL.end) - c).length() - .7, t)
			note.call("pod_hourglass", glass_gap(c, t) - .7, t)
			for b in PA: note.call("pod_pa", (c.clamp(b.position, b.end) - c).length() - .7, t)
			for q: Vector3 in near(low, c): note.call("pod_seats", (Vector3(q.x, minf(c.y, q.y), q.z) - c).length() - 1.0, t)
		t += .3
	for k: String in best: print("CLEAR ", k, " ", best[k][0], " m at T=", best[k][1])
	o.free(); sh.free(); A.free(); quit()
func glass_gap(c: Vector3, t: float) -> float:                        # to the hourglass, its lighting ring, and the band's stage below
	var up := Hourglass.UP * (1.0 - Hourglass.low(t)); var r := Vector2(c.x, c.z - Hourglass.Z).length(); var a := Vector2(maxf(r - 4.4, 0), maxf(maxf(Hourglass.WAIST + up - c.y, c.y - 14.5 - up), 0)).length(); var b := Vector2(maxf(r - 3.9, 0), maxf(c.y - (Hourglass.WAIST if t > Hourglass.SHEET and t < Hourglass.LIFT + 3 else 2.8), 0)).length(); return minf(a, b)
func near(low: Dictionary, c: Vector3) -> Array:
	var out := []
	for i in 3: for j in 3: out.append_array(low.get(Vector2i(floori(c.x / 3) + i - 1, floori(c.z / 3) + j - 1), []))
	return out
var SAIL := AABB(Vector3(-8.2, 4, -20), Vector3(16.4, 13, 4.9))   # sails, yards, mast, flag
var PA: Array[AABB] = [AABB(Vector3(-12, 9, -15.2), Vector3(1.4, 7, 2.2)), AABB(Vector3(10.6, 9, -15.2), Vector3(1.4, 7, 2.2)), AABB(Vector3(-18.2, 11, -18.6), Vector3(2.4, 5.4, 2)), AABB(Vector3(15.8, 11, -18.6), Vector3(2.4, 5.4, 2))]
