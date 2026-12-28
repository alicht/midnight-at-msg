class_name Creatures extends Gag
## December 31, 1998. Stills: docs/GAGS.md #3. Seen (dcwSVQHd7RM, Bcy63RJxqrw): a red devil with big curved horns, a white furry figure with a long white mane and a horn, a big round furry white hood with dark glasses, a lilac curly wig with purple feathers, all onstage with the band; white-gold spark fountains at midnight, pink light, clear, white and dark round balloons. Written accounts: phish.net lists a devil, a prostitute and a pimp; elf, bee, fairy, butterfly, spider come from the project brief; performers handed out glowrings.
## Estimated: the pimp's suit and hat, the five creatures known only from the brief, routes, timing. There was no central prop, so there is none here. The giant grass and flowers are described for December 28 and are left out.
const MID := 14.0; const NAMES := ["devil", "unicorn", "suit", "orb", "glam", "elf", "bee", "fairy", "fly", "spider"]; var wings: Array[MultiMesh] = []; var held: MultiMesh; var tossed: MultiMesh; var bits := {}
func _init() -> void: LONG = 27.0; year = "1998"; title = "Creatures and glowrings"; line = "No giant prop this year. A devil, a unicorn and other costumed dancers come out among the crowd, handing out glowrings before a midnight of sparks and balloons."; see_from = Vector3(0, 0, 5.4); see_at = Vector3(0, 3.6, -16)
func hole() -> Vector4: return Vector4(0, -4.5, 1.7, 9.0)
func build() -> void:
	models("y1998"); for n: String in NAMES: people(n, 2, 21 if n in ["unicorn", "orb"] else 19)
	for wn: String in ["beewing", "fairywing", "flywing"]: wings.append(mm(M(wn), 2, sh("prop", {shine = .9, glow = .12})))
	for q: Array in [["orb", "fringe"], ["orb", "shades"], ["glam", "boa"]]: bits[q[1]] = [q[0], mm(M(q[1]), 2, sh("prop", {shine = .3}))]
	var gl := sh("prop", {glow = .62, key = .12, shine = 0.0}); held = mm(M("ring"), 80, gl); tossed = mm(M("ring"), 420, gl)
	for i in 80: held.set_instance_color(i, _c(i))
	for i in 420: tossed.set_instance_color(i, _c(i))
	var s := SphereMesh.new(); s.radius = .32; s.height = .66; s.radial_segments = 20; s.rings = 10; balloons(s, 170, MID, [Color(.95, .95, .95), Color(.62, .66, .74), Color(.09, .08, .14), Color(.95, .95, .95), Color(.20, .16, .42)]); glb.free(); fountain([Vector3(-9.4, Arena.DECK + .1, -17.4), Vector3(-6.2, Arena.DECK + .1, -17.4), Vector3(-3.1, Arena.DECK + .1, -17.4), Vector3(3.1, Arena.DECK + .1, -17.4), Vector3(6.2, Arena.DECK + .1, -17.4), Vector3(9.4, Arena.DECK + .1, -17.4)], MID, MID + 7.0, 10.0, Color(1, .84, .58), .24, 150); confetti(1200, MID, [Color(.95, .95, .95), Color(1, .5, .8)]); rig_smoke(40)
func _c(i: int) -> Color: return [Color(.15, 1, .35), Color(1, .20, .65), Color(.20, .55, 1), Color(1, .85, .12), Color(1, .35, .08)][i % 5]
func tint(t: float) -> Color: return keys([[0, Color(.2, .35, 1)], [6, Color(.1, .8, .55)], [11, Color(.55, .2, 1)], [MID, Color(1, .16, .55)], [22, Color(.5, .3, 1)]], t)
func power(t: float) -> float: return 1.12 + .3 * exp(-maxf(t - MID, 0)) * float(t > MID)
func room(t: float) -> float: return .34 + .45 * k(MID, MID + 1.5, t)
func at(t: float) -> void:
	for i in 20:                                                          # ten onstage with the band, ten along the lane through the floor
		var n: String = NAMES[i % 10]; var j := int(i / 10.0); var q0 := i % 10; var s := 1.0 if i % 2 else -1.0; var p: Vector3; var yaw := PI; var go := .8; var arms := .55 + .4 * sin(t * 2.2 + i * 1.3); var on := true
		if j == 0: var u := k(.6 + i * .25, 3.6 + i * .25, t) * (1.0 - k(24.5, 26.8, t)); p = Vector3(lerpf(s * 12.5, [-7.6, -2.9, -5.2, 2.9, 5.2, 7.6, .9, -.9, -9.6, 9.6][q0], u), Arena.DECK + .05, -17.75 + .3 * sin(t * .7 + i * 2)); yaw = PI + .5 * sin(t * .8 + i * 1.9); go = 2.0 if t > MID else .9; on = u > .01
		else: var u := k(2.0 + q0 * .35, 7.0 + q0 * .35, t) * (1.0 - k(22.0, 26.6, t)); p = Vector3(s * 1.15 + .15 * sin(t + i), 0, lerpf(-13.6, 3.4 - q0 * 1.6, u)); yaw = (-s * PI / 2 if u > .98 else PI) + .5 * sin(t * .9 + i) + (PI * .35 * -s if u > .98 else 0.0); arms = .5 + .5 * absf(sin(t * 1.4 + i * .9)); on = t > 2.0 + q0 * .35
		if on: put(n, j, p, yaw, arms, go)
		else: hide_(n, j)
		var X: Transform3D = (cast[n] as MultiMesh).get_instance_transform(j); var w := ["bee", "fairy", "fly"].find(n); if w >= 0: wings[w].set_instance_transform(j, X * Transform3D(Basis(Vector3.UP, .06 * sin(t * 7.0 + i)), Vector3(0, .03 * sin(t * 3.0), 0)) if on else NIL)
		for b: String in bits: if bits[b][0] == n: (bits[b][1] as MultiMesh).set_instance_transform(j, X)
		for q in 4: held.set_instance_transform(i * 4 + q, X * Transform3D(Basis(Vector3.RIGHT, .16 + .05 * q) * Basis(Vector3.BACK, .5 * q), Vector3(.02 * (q % 2), 1.27 - .03 * q, -.150 - .012 * q)).scaled_local(Vector3.ONE * 1.35) if on and n != "glam" else NIL)      # a stack of rings round the neck
	for i in 420:                                                         # rings go out by hand and end up on raised wrists
		var t0 := 5.0 + 9.0 * rnd(i * 1.9); var q := (t - t0) / 1.1; if q < 0: tossed.set_instance_transform(i, NIL); continue
		var s := 1.0 if i % 2 else -1.0; var a := Vector3(s * 1.2, 1.5, -13.0 + 17.0 * rnd(i * 3.3)) if i % 5 else Vector3(-9 + 18 * rnd(i * 2.7), Arena.DECK + 1.5, -17.6); var b := Vector3(s * (2.3 + 10.5 * rnd(i * 5.1)), 1.86 + .22 * rnd(i * 6.7), a.z + 5.0 * (rnd(i * 8.3) - .5)) if i % 5 else Vector3(-12 + 24 * rnd(i * 5.1), 1.86 + .22 * rnd(i * 6.7), -12.5 + 14 * rnd(i * 4.4)); var u := minf(q, 1.0); var p := a.lerp(b, u) + Vector3(0, 7.0 * u * (1.0 - u), 0)
		if u >= 1: p += Vector3(.12 * sin(t * 2.7 + i), .13 * absf(sin(t * 5.4 + i * .3)), 0)
		tossed.set_instance_transform(i, Transform3D(Basis.from_euler(Vector3(t * 6.0 * (1.0 - floorf(u)) + rnd(i) * .8, rnd(i * 2.0) * TAU, 0)), p))
