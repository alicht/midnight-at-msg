extends SceneTree
## Drives a cart (and a person standing on its roof) round the whole 2012 track and lists any stage gear, speaker, rail or hot dog it touches.
## timeout 60 godot --headless --path game -s $PWD/tools/cart_clearance.gd
func _init() -> void:
	var a: Arena = Arena.new(); a.build(); var g := Golf.new(); g.LEN = 2 * (2 * (g.X - g.R) + g.ZF - g.ZB - 2 * g.R) + TAU * g.R; var sh: Object = load("res://scripts/show.gd").new(); var L := []; var lo := Vector3(-14, 1.5, -31); var hi := Vector3(14, 9, -15)
	for q: Array in [["box", a.boxes, .5], ["gear", a.gear, .5], ["cyl", a.cyls, .5]]:
		for e: Array in q[1]:
			var t: Transform3D = e[0]; if absf(t.basis.determinant()) < 1e-9: continue
			var c := t.origin; if c.x > lo.x and c.x < hi.x and c.z > lo.z and c.z < hi.z and c.y < hi.y and c.y > lo.y: L.append([q[0], t.affine_inverse(), t])
	var pts := []; for x in 5: for y in 8: for z in 9: pts.append(Vector3(lerpf(-.61, .61, x / 4.0), .12 + y * .25, lerpf(-1.19, 1.19, z / 8.0)))
	for x in 3: for y in 9: for z in 3: pts.append(Vector3((x - 1) * .45, 1.95 + y * .22, .1 + (z - 1) * .2))
	var hits := {}; var dog := 99.0; var n := 0; var h: Vector3 = sh.dog_at(140.0); var t := 134.0
	while t < 134.0 + g.LEN / g.SLOW and n < 400:
		var f: Transform3D = g.pose(0, 134.0 + n * .08); n += 1; t += .08
		for p: Vector3 in pts:
			var w := f * p; dog = minf(dog, (w.clamp(h - Vector3(1.2, 1, 3), h + Vector3(1.2, 2.4, 3)) - w).length())
			for e: Array in L:
				var k: Vector3 = e[1] * w; if absf(k.x) < .5 and absf(k.y) < .5 and absf(k.z) < .5: hits[str(e[0], " ", (e[2] as Transform3D).origin.snappedf(.1))] = w.snappedf(.1)
	print("CART pieces checked ", L.size(), " poses ", n, " track ", snappedf(g.LEN, .1), " m; hot dog gap ", snappedf(dog, .01), " m; touching: ", hits); a.free(); g.free(); sh.free(); quit()
