extends SceneTree
## 2023: how close the mockingbird comes to the whale, dolphins, speakers, scoreboard and people, and the rhombus to lights, band and gear.  godot --headless --path game -s ../tools/hendge_clearance.gd
func seg(a: Vector3, b: Vector3, c: Vector3) -> float: return Geometry3D.get_closest_point_to_segment(c, a, b).distance_to(c)
func _init() -> void:
	var H: GDScript = load("res://scripts/gamehendge.gd"); var o: Object = load("res://scripts/ocean.gd").new(); var best := {}
	var PA: Array[AABB] = [AABB(Vector3(-12, 9, -15.2), Vector3(1.4, 7, 2.2)), AABB(Vector3(10.6, 9, -15.2), Vector3(1.4, 7, 2.2)), AABB(Vector3(-18.2, 11, -18.6), Vector3(2.4, 5.4, 2)), AABB(Vector3(15.8, 11, -18.6), Vector3(2.4, 5.4, 2)), AABB(Vector3(-8.2, 4, -20), Vector3(16.4, 13, 4.9))]
	var note := func(k: String, d: float, t: float) -> void: if not best.has(k) or d < best[k][0]: best[k] = [snappedf(d, .01), snappedf(t, .1)]
	for win: Array in [[355.0, 376.5, 0.0], [430.0 + Show.LATER, 461.0 + Show.LATER, 1.0]]:
		var t: float = win[0]
		while t < win[1]:
			var bt: float = t if win[2] == 0.0 else 360.0 + t - 430.0 - Show.LATER; var b: Vector3 = H.bird_at(bt); var w: Vector3 = o.whale_at(t); var d: Vector3 = (o.whale_at(t + .2) - o.whale_at(t - .2)).normalized(); var r := d.cross(Vector3.UP).normalized()
			for i in 9: note.call("whale", (w + d * (6.0 - i * 1.5)).distance_to(b) - [.5, 1.1, 1.3, 1.3, 1.2, .9, .6, .35, .4][i] - 2.0, t)
			for s: float in [-1.0, 1.0]: note.call("whale", (w + d * 1.8 + r * s * 3.9 + Vector3(0, -1.9, 0)).distance_to(b) - 2.3, t)
			for k in 5: note.call("dolphin", (o.dolphin_at(k, t) as Vector3).distance_to(b) - 2.7, t)
			for k in 5: if k < 4 or win[2] == 1.0: note.call("speakers" if k < 4 else "ship_sail", b.clamp(PA[k].position, PA[k].end).distance_to(b) - 2.0, t)
			note.call("book_above_heads", b.y - 1.2 - 2.1, t); note.call("scoreboard", 14.9 - b.y - 1.6, t); t += .1
	var L: Array[Vector3] = []                                         # lamp positions, copied from arena.gd _rig()
	for B: Array in [[-24.0, 9.0, 10.3, 1.0, 13], [-22.5, 8.0, 10.9, 1.2, 11], [-19.0, 6.5, 12.6, 1.0, 7]]:
		for i: int in B[4]: var u: float = lerpf(-1, 1, i / (B[4] - 1.0)); L.append(Vector3(u * B[1], B[2] + B[3] * u * u, B[0] + u * u * 1.5))
	var D := Arena.DECK; var gear := {trey = [Vector3(-2.4, D + .9, -20.5), .9], mike = [Vector3(1.6, D + .9, -20.5), .9], page = [Vector3(-7, D + .9, -21.6), .9], drums = [Vector3(6, D + .7, -22.2), 1.25], organ = [Vector3(-5.6, D + .5, -22.4), .40], piano = [Vector3(-8, D + .6, -20.4), 1.25], amps = [Vector3(1.6, D + .7, -24.4), 1.0]}
	gear.erase("amps"); gear["amp1"] = [Vector3(1.0, D + .7, -24.4), .6]; gear["amp2"] = [Vector3(-1.1, D + .7, -24.4), .32]; gear.drums = [Vector3(6.1, D + .7, -22.1), 1.15]
	var hd: Node3D = H.new(); hd.build(); hd.note_spots = true; var t: float = 264.0
	while t < 376.0:
		var P: Array[Vector3] = H.corners(t); var E := []
		for k in 2: for i in 4: E.append([P[k * 4 + i], P[k * 4 + (i + 1) % 4]])
		for i in 4: E.append([P[i], P[4 + i]])
		for s: Array in E:
			for l in L: note.call("rhombus_lights", seg(s[0], s[1], l) - .21 - .25, t)
			for k: String in gear: note.call("rhombus_" + k, seg(s[0], s[1], gear[k][0]) - .25 - (gear[k][1] as float), t)
		hd.spots.clear(); hd.apply(t, 1.0); var N: Array = hd.spots.keys(); var bs: float = H.beast_s(t); var bt: Transform3D = H.path(bs)
		for i in N.size():
			var a: Vector3 = hd.spots[N[i]]; var piled: bool = t > 293.0 and t < 300.0 and (N[i] as String).begins_with("lizard")
			if a.z < -14.0 and not (N[i] == "forbin0" and t > 346.0):
				for s: Array in E: note.call("frame_to_people", minf(seg(s[0], s[1], a + Vector3(0, .3, 0)), seg(s[0], s[1], a + Vector3(0, 1.4, 0))) - .21 - .22, t)
			if t > 302.3 and bs < 26.0 and a.z < -14.0 and not (N[i] as String).begins_with("handler"): note.call("beast_to_people", seg(bt * Vector3(0, 0, 1.9), bt * Vector3(0, 0, -2.2), Vector3(a.x, bt.origin.y, a.z)) - .45 - .25, t)
			for j in range(i + 1, N.size()):
				var b: Vector3 = hd.spots[N[j]]; var both: bool = piled and ((N[j] as String).begins_with("lizard") or N[j] == "maroon0")
				if both or absf(a.y - b.y) > 1.5 or (N[i] as String).begins_with("handler") and (N[j] as String).begins_with("handler"): continue
				note.call("people %s-%s" % [(N[i] as String).rstrip("0123456789"), (N[j] as String).rstrip("0123456789")], Vector2(a.x - b.x, a.z - b.z).length(), t)
		t += .1
	hd.free()
	for k: String in best: if not k.begins_with("people") or best[k][0] < .9: print("HENDGE ", k, " ", best[k][0], " m at T=", best[k][1])
	o.free(); quit()
