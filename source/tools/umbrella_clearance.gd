extends SceneTree
## Closest the 2016 umbrellas come to each other, the whale, dolphins, PA and front lighting rows.  godot --headless --path game -s ../tools/umbrella_clearance.gd
func gap(a: Vector3, r: float, c: Vector3, s: float) -> float:       # canopy as a flat disc of radius r, animal as a ball of radius s
	return Vector2(maxf(Vector2(c.x - a.x, c.z - a.z).length() - r, 0), c.y - a.y).length() - s
func _init() -> void:
	var p: Object = load("res://scripts/petrichor.gd").new(); var o: Object = load("res://scripts/ocean.gd").new(); var best := {}
	for i in 16: p.seedy.append(fposmod(i * .618 + .21, 1.0))
	var note := func(k: String, d: float, t: float) -> void: if not best.has(k) or d < best[k][0]: best[k] = [snappedf(d, .01), snappedf(t, .1)]
	var t: float = 222.0
	while t < 264.5:
		var w: Vector3 = o.whale_at(t); var d: Vector3 = (o.whale_at(t + .2) - o.whale_at(t - .2)).normalized(); var r := d.cross(Vector3.UP).normalized(); var pts: Array = []
		for i in 9: pts.append([w + d * (6.0 - i * 1.5), [.5, 1.1, 1.3, 1.3, 1.2, .9, .6, .35, .4][i]])
		for s: float in [-1.0, 1.0]: pts.append([w + d * 1.8 + r * s * 3.9 + Vector3(0, -1.9, 0), .3]); pts.append([w - d * 5.8 + r * s * 2.2, .3])
		for i in 16:
			var u := Vector3(p.ux(i), float(p.fly(i, t)) + 1.1, p.uz(i)); if u.y < 16.0: note.call("lowest_handle_above_deck", u.y - 1.1 - 1.8, t)
			for x: Array in pts: note.call("whale", gap(u, .66, x[0], x[1]), t); note.call("whale_line", Vector2((x[0] as Vector3).x - u.x, (x[0] as Vector3).z - u.z).length() - x[1] if (x[0] as Vector3).y > u.y else 99.0, t)
			for k in 5: var c: Vector3 = o.dolphin_at(k, t); note.call("dolphin", gap(u, .66, c, .7), t); note.call("dolphin_line", Vector2(c.x - u.x, c.z - u.z).length() - .7 if c.y > u.y else 99.0, t)
			for j in range(i + 1, 16): var h := Vector2(p.ux(i) - p.ux(j), p.uz(i) - p.uz(j)).length(); note.call("each_other", h - 1.32, t)
		t += .1
	for k: String in best: print("UMBRELLA ", k, " ", best[k][0], " m at T=", best[k][1])
	p.free(); o.free(); quit()
