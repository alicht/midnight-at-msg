class_name Steam extends Gag
## December 31, 2011, "Steam". Stills: docs/GAGS.md #6. Seen: aerialists in street clothes with smoking lit packs, dense steam, three flower-shaped light fixtures, black lift columns, round and long balloons.
## From written accounts only: kettle and hot plate, levitating amp, keytar, bass and vacuum, the fan rising with barricade and guard. Their looks are generic. Estimated: counts, paths, timing.
const LIFTS := 21.0; const MID := 25.0; var kettle: MeshInstance3D; var flowers: Array[MeshInstance3D] = []; var fl: Array[ShaderMaterial] = []; var float_: Array[MeshInstance3D] = []; var fence: MeshInstance3D; var lifts: Array[MeshInstance3D] = []; var packs: MultiMesh
func _init() -> void: LONG = 36.0; year = "2011"; title = "Steam"; line = "A kettle boils, and things start to float: an amp, a vacuum, a fan with his piece of barricade, then half the room."; see_from = Vector3(-1.0, 0, -8.5); see_at = Vector3(0, 6, -17)
func build() -> void:
	models("y2011"); for i in 3: people("fly%d" % i, 4, 0)
	people("fan", 1, 0); people("guard", 1, 0); var p := sh("prop", {shine = .7}); kettle = mi(M("kettle"), p); kettle.position = Vector3(-.4, Arena.DECK + .05, -18.1); kettle.rotation.y = PI; packs = mm(M("packs"), 12, sh("prop", {glow = .5}))
	for i in 3: var m := sh("prop", {glow = .9}); fl.append(m); flowers.append(mi(M("flower"), m)); flowers[i].position = Vector3([-6.6, 0, 6.6][i], [9.2, 11.2, 9.2][i], -21.0); flowers[i].scale = Vector3.ONE * (2.5 if i == 1 else 1.7)
	fence = mi(M("fence"), p); for i in 2: lifts.append(mi(M("lift"), p)); lifts[i].visible = false
	for n: String in ["vacuum", "keytar"]: float_.append(mi(M(n), p))
	var g := glb; models("kitbag"); for n: String in ["amp", "bass"]: float_.append(mi(M(n), sh("prop", {shine = .5, mats = true, tone = Color(.45, .30, .18)})))
	balloons(M("ball"), 150, MID, [Color(.9, .15, .15), Color(.15, .4, .9), Color(.95, .8, .1), Color(.2, .7, .3), Color(.6, .25, .8), Color(.95, .95, .95)]); var cap := CapsuleMesh.new(); cap.radius = .15; cap.height = 2.0; cap.radial_segments = 10; cap.rings = 2; balloons(cap, 90, MID, [Color(.92, .95, .98)]); glb.free(); g.free(); rig_wires(34); rig_smoke(130)
func tint(t: float) -> Color: return keys([[0, Color(.30, .75, .85)], [7, Color(.55, .95, .95)], [13, Color(.35, .9, .75)], [LIFTS, Color(.9, .5, 1)], [MID, Color(1, .95, .95)], [29, Color(1, .35, .6)], [32, Color(.4, .8, 1)]], t)
func power(t: float) -> float: return .66 + .8 * exp(-maxf(t - MID, 0)) * float(t > MID)
func room(t: float) -> float: return .30 + .5 * k(MID, MID + 1.5, t)
func shift(i: int, t: float) -> Vector3: return Vector3(0, 3.1 * k(LIFTS + i * .4, LIFTS + 4.5 + i * .4, t) * (1.0 - k(31.0, 35.0, t)), 0) if i == 1 or i == 2 else Vector3.ZERO
func at(t: float) -> void:
	var D := Arena.DECK + .05; var boil := k(1, 5, t); kettle.rotation.z = .025 * sin(t * 31.0) * boil; kettle.position.y = D + .02 * absf(sin(t * 23.0)) * boil; var end := 1.0 - k(32, 35.5, t)
	for i in 46:                                                         # the spout, then the floor of the stage
		var life := 4.6; var a := fmod(t + i * life / 46, life) / life; if t - a * life < 1.0: continue
		puff(Vector3(-1.25 - 1.5 * a + .6 * sin(i * 3.1 + a * 4.0) * a, D + 1.15 + 5.5 * a, -18.1 + 1.3 * a * sin(i * 1.7)), .25 + 1.9 * a, .52 * (1.0 - a) * smoothstep(0, .08, a) * end * boil, rnd(i))
	for i in 34:
		var life := 6.0; var a := fmod(t + i * life / 34, life) / life; puff(Vector3(-10 + 20 * rnd(i) + a, D + .3 + a * 1.2, -18.0 - 6.0 * rnd(i + 60)), 1.2 + a * 1.4, .26 * sin(a * PI) * k(3, 8, t) * end, rnd(i + 5))
	for i in 3: flowers[i].rotation = Vector3(.25, 0, t * [.5, -.35, .5][i] * 1.6); (fl[i] as ShaderMaterial).set_shader_parameter("tone", Color(.95, .22, .42) if i == 1 else Color(.55, .25, .98)); fl[i].set_shader_parameter("glow", .35 + .8 * k(5, 8, t))
	for i in 4:                                                          # vacuum, keytar, amp, bass
		var u := k(5.0 + i * 1.3, 10.5 + i * 1.3, t) * end; var p := Vector3([5.0, -5.2, 2.7, 7.6][i], D + [.1, .9, .02, -.3][i] + [4.6, 5.0, 5.6, 5.3][i] * u, [-18.0, -18.0, -19.0, -18.4][i]); float_[i].position = p + Vector3(.2 * sin(t * .7 + i), .18 * sin(t * 1.1 + i * 2.0), 0) * u; float_[i].rotation = Vector3(.15 * sin(t * .8 + i) * u, PI + .5 * sin(t * .4 + i) * u, .30 * sin(t * .6 + i * 1.3) * u); wire(float_[i].to_global(Vector3(0, [.4, .15, 1.15, 1.2][i], 0)))
	var fu := k(8, 14, t) * (1.0 - k(29, 34, t)); fence.position = Vector3(-3.6, 4.8 * fu + .02 * sin(t * 2.0), -13.9 + .0 * fu); fence.rotation = Vector3(0, PI + .10 * sin(t * .5) * fu, .05 * sin(t * .9) * fu); for s: float in [-1, 1]: wire(fence.to_global(Vector3(s * 1.05, 1.15, 0)))
	fence.visible = fu > .001; if fu > .001: place("fan", 0, fence.global_transform * Transform3D(Basis(), Vector3(.35, .07, .5)), .6 + .3 * sin(t * 5.0) * fu); place("guard", 0, fence.global_transform * Transform3D(Basis(Vector3.UP, PI), Vector3(-.45, .0, -.45)), .25 + .15 * sin(t * 2.0))
	else: hide_("fan", 0); hide_("guard", 0)
	for i in 12:                                                         # flyers over the floor and the stage front
		var u := k(11.0 + i * .5, 16.0 + i * .5, t) * end; var n := "fly%d" % (i % 3); var j := int(i / 3.0); if u < .01: hide_(n, j); packs.set_instance_transform(i, NIL); continue
		var a := t * .16 + i * TAU / 12.0; var p := Vector3(8.6 * cos(a), .2 + (5.6 + 1.7 * sin(i * 2.4)) * u + .6 * sin(t * .8 + i), -3.5 + 11.0 * sin(a)); if i % 4 == 0: p = Vector3([-5.4, 0, 5.4][j % 3], D + 4.4 * u + .5 * sin(t + i), -17.2)
		var X := Transform3D(Basis(Vector3.UP, a + sin(t * .5 + i)) * Basis(Vector3.RIGHT, -.55 + .3 * sin(t * .7 + i)), p); place(n, j, X, .5 + .22 * sin(t * 1.3 + i), .4, .5 * sin(t * 1.1 + i)); packs.set_instance_transform(i, X); packs.set_instance_color(i, Color(.4, 1, .55) if i % 2 else Color(.75, .4, 1)); wire(X * Vector3(0, 1.45, .12))
		for q in 4: var b := fmod(t * .5 + q * .25 + i * .1, 1.0); puff(X * Vector3(0, 1.1, .40) + Vector3(.4 * sin(i + q), -b * 1.6, .5 * b), .22 + .75 * b, .36 * (1.0 - b), rnd(i * 5 + q))
	for i in 2: var y := shift(i + 1, t).y; lifts[i].visible = y > .01; lifts[i].position = Vector3([-2.4, 1.6][i], D + y, -20.5)
