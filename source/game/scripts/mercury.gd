class_name Mercury extends Gag
## December 31, 2018, "Mercury". Stills: docs/GAGS.md #12. Seen: ten aerialists in gold and white teardrop nets across the front, fire-coloured light and smoke jets below, Trey and Mike in silver suits on lines, long silver streamers, mirrored and clear balls, inflatables (dinosaur, pizza, donut).
## Estimated: net pattern, inflatable shapes, flight paths, timing.
const FLYB := 15.0; const MID := 22.0; var nets: MultiMesh; var gt: MeshInstance3D; var bs: MeshInstance3D; var toys: Array[MeshInstance3D] = []
func _init() -> void: LONG = 36.0; year = "2018"; title = "Mercury"; line = "Aerialists rise in golden nets, then Trey and Mike fly out over the crowd in silver suits, still playing."; see_from = Vector3(.6, 0, -8.0); see_at = Vector3(0, 6.6, -17)
func build() -> void:
	models("y2018"); people("aerial", 10, 19); people("aerialsit", 10, 19); people("spaceT", 1, 17); people("spaceM", 1, 17); nets = mm(M("net"), 10, sh("prop", {shine = .6, glow = .12})); for n: String in ["dino", "pizza", "donut"]: toys.append(mi(M(n), sh("prop", {shine = .8})))
	var rib := M("ribbon"); var g := glb; models("kitbag"); var w := sh("prop", {shine = 1.0, mats = true}); gt = mi(M("guitar"), w); bs = mi(M("bass"), w); balloons(M("ball"), 70, MID, [Color(.55, .58, .64), Color(.92, .94, .98), Color(.75, .78, .84)]); var big := SphereMesh.new(); big.radius = .85; big.height = 1.7; big.radial_segments = 24; big.rings = 12; balloons(big, 34, MID, [Color(.42, .45, .52), Color(.85, .9, .96), Color(.2, .22, .27)]); glb.free(); g.free()
	_fall(rib, 420, MID - .4, [Color(.86, .88, .94), Color(.62, .65, .72)], AABB(Vector3(-13, 19, -17), Vector3(26, 5, 40)), {speed = 1.1, spread = 3.0, ribbon = true}); rig_wires(16); rig_smoke(110)
func tint(t: float) -> Color: return keys([[0, Color(.15, .9, .85)], [6, Color(1, .42, .06)], [12, Color(1, .16, .05)], [FLYB, Color(.8, .3, 1)], [MID, Color(1, .98, 1)], [26, Color(.95, .2, .45)], [30, Color(.5, .5, 1)]], t)
func power(t: float) -> float: return .74 + .8 * exp(-maxf(t - MID, 0)) * float(t > MID)
func room(t: float) -> float: return .28 + .6 * k(MID, MID + 1.5, t)
func away(i: int, t: float) -> bool: return (i == 1 or i == 2) and t > FLYB - 1.0
func at(t: float) -> void:
	var D := Arena.DECK; var end := 1.0 - k(32, 35.4, t)
	for i in 10:
		var x := (i - 4.5) * 2.02; var hi := (4.6 + 1.0 * sin(i * 1.9)) * k(4.5 + i * .25, 11 + i * .25, t) * end + 2.0 * k(15, 19, t) * end; var sw := .10 * sin(t * 1.1 + i * .8) * k(6, 9, t); var top := Vector3(x, D + 3.6 + hi, -17.45); var B := Basis(Vector3.BACK, sw) * Basis(Vector3.UP, t * .35 * (1 if i % 2 else -1) * k(6, 10, t) + PI); nets.set_instance_transform(i, Transform3D(B, top) if t > 2.5 + i * .12 else NIL); wire(top)
		var inside := k(3.6 + i * .1, 4.4 + i * .1, t)
		if inside < .5: hide_("aerialsit", i); put("aerial", i, Vector3(x, D + .05 - 2.4 * (1.0 - k(.5 + i * .1, 2.0 + i * .1, t)), -17.45), PI, .5 + .45 * sin(t * 1.8 + i * .4), .5)
		else: hide_("aerial", i); place("aerialsit", i, Transform3D(B * Basis(Vector3.RIGHT, .12 * sin(t + i)), top + B * Vector3(0, -3.05, 0)))
		for q in 7: var a := fmod(t * 1.1 + q / 7.0 + i * .13, 1.0); puff(Vector3(x + .16 * sin(q * 9.0 + i), D + .1 + a * 3.0, -17.4), .16 + .55 * a, .55 * (1.0 - a) * k(5, 6, t) * (1.0 - k(18, 20, t)), rnd(i * 7 + q))
	for i in 2:                                                          # the two of them leave the stage and come back
		var n: String = ["spaceT", "spaceM"][i]; if t < FLYB - 1.0: hide_(n, 0); (gt if i == 0 else bs).visible = false; continue
		var home := Vector3([-2.4, 1.6][i], D + .05, -20.5 if t < 30 else -20.5); var q := t - FLYB; var u := k(0, 2.5, q) * (1.0 - k(16.0, 20.0, q)); var go := k(1.5, 6.0, q) * (1.0 - k(11.5, 17.0, q)); var c := Vector3((-4.6 if i == 0 else 4.6) + 2.2 * sin(q * .45 + i * 2.0), D + 5.2 + .7 * sin(q * .8 + i), -5.0 + 6.0 * sin(q * .33 + i * .8)); var p := Vector3(lerpf(home.x, c.x, go), lerpf(home.y, c.y, u), lerpf(home.z, c.z, go))
		var X := Transform3D(Basis(Vector3.UP, PI + .8 * sin(q * .5 + i) * go) * Basis(Vector3.RIGHT, -.30 * go + .12 * sin(q * 1.2)), p); place(n, 0, X); var m := gt if i == 0 else bs; m.visible = true; m.transform = X; wire(X * Vector3(.12, 1.45, .2)); wire(X * Vector3(-.12, 1.45, .2))
	for i in 3: var f := k(MID + .5 + i * .4, MID + 3.5 + i * .4, t); toys[i].visible = f > .01 and t < 35.6; toys[i].position = Vector3([-6.5, 5.5, .5][i] + 1.5 * sin(t * .4 + i), lerpf(20, 3.7 + 1.0 * absf(sin(t * 1.2 + i * 1.3)), f), [-6.0, -3.0, 4.0][i]); toys[i].rotation = Vector3(.5 * sin(t * .8 + i), t * .4 + i * 2.0, .4 * sin(t * .7 + i)); toys[i].scale = Vector3.ONE * 1.25
