extends SceneTree
## Do the 2012 carts, the 2023 frame, or any later performer run into the band's instruments? Uses the instruments' real vertices.
## timeout 100 godot --headless --path game -s $PWD/tools/gear_clearance.gd      (GEAR_TEST=1 puts a fake performer inside the drums, which must be reported)
func _init() -> void: start.call_deferred()
func start() -> void:
	var a := Arena.new(); root.add_child(a); a.build(); var V := {}; var cells := {}
	for m: Node in a.back.get_children():
		var x := m as MeshInstance3D
		if x == null or not (x.material_override is ShaderMaterial) or not x.mesh.surface_get_arrays(0)[Mesh.ARRAY_TEX_UV]: continue
		if not (x.material_override as ShaderMaterial).get_shader_parameter("mats"): continue
		for p: Vector3 in x.mesh.surface_get_arrays(0)[Mesh.ARRAY_VERTEX]: var w: Vector3 = x.transform * p; if w.y > Arena.DECK + .14: V[w.snappedf(.06)] = true      # cables and paper lie flat
	for p: Vector3 in V: var c := Vector2i(floori(p.x), floori(p.z)); if not cells.has(c): cells[c] = []
	for p: Vector3 in V: (cells[Vector2i(floori(p.x), floori(p.z))] as Array).append(p)
	var g := Golf.new(); g.LEN = 2 * (2 * (g.X - g.R) + g.ZF - g.ZB - 2 * g.R) + TAU * g.R; var hits := 0
	for n in 200:
		var f: Transform3D = g.pose(0, 134.0 + n * .16).affine_inverse(); var o: Vector3 = f.affine_inverse().origin
		for i in range(-2, 3): for j in range(-2, 3): for p: Vector3 in cells.get(Vector2i(floori(o.x) + i, floori(o.z) + j), []): var q: Vector3 = f * p; if absf(q.x) < .65 and absf(q.z) < 1.25 and q.y > .05 and q.y < 3.7: hits += 1
	g.free(); print("GEAR points ", V.size(), "; cart touches ", hits)
	var H: GDScript = load("res://scripts/gamehendge.gd"); var best := 9.0; var bt := 0.0; var t := 264.0; var P: Array[Vector3]
	while t < 376.0:
		P = H.corners(t); var E := []
		for k in 2: for i in 4: E.append([P[k * 4 + i], P[k * 4 + (i + 1) % 4]])
		for i in 4: E.append([P[i], P[4 + i]])
		for s: Array in E: for p: Vector3 in V: var d := Geometry3D.get_closest_point_to_segment(p, s[0], s[1]).distance_to(p) - .25; if d < best: best = d; bt = t
		t += 4.0
	print("GEAR rhombus gap ", snappedf(best, .01), " at T=", bt); var sh := Show.new(); sh.crowd = Crowd.new(); root.add_child(sh.crowd); root.add_child(sh); sh.build(a); var bad := {}; var all: Array = sh.extra.duplicate(); all.append(sh.hendge); var seen := 0
	for x: Gag in all:
		x.note_spots = true; var from: float = 264.0 if x == sh.hendge else x.START; var to_: float = 376.0 if x == sh.hendge else x.OVER; t = from + .3
		while t < to_ - .3:
			x.spots.clear(); x.apply(t, 1.0); if OS.get_environment("GEAR_TEST"): x.spots["fake0"] = Vector3(6.1, Arena.DECK, -22.5)
			if not x.hides_gear:
				for k: String in x.spots:
					var p: Vector3 = x.spots[k]; seen += 1; if k.begins_with("band"): continue
					for i in range(-1, 2): for j in range(-1, 2): for w: Vector3 in cells.get(Vector2i(floori(p.x) + i, floori(p.z) + j), []): if Vector2(w.x - p.x, w.z - p.z).length() < .20 and w.y > p.y + .1 and w.y < p.y + 1.7: bad[x.year + " " + k] = [snappedf(t - from, .1), p.snappedf(.1)]
			t += .5
	print("GEAR performer poses ", seen, "; touching: ", bad); quit()
