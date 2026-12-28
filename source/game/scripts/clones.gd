class_name Clones extends Gag
## December 31, 2019, "Send in the Clones". Stills: docs/GAGS.md #13. Seen: four coloured platforms (blue, green, red, yellow from house left), matching clones in rows, edge lights, lamps under the decks, the green one stuck near the truss afterwards.
## Estimated: heights, choreography, timing.
const COL := [Color(.12, .30, .85), Color(.10, .70, .25), Color(.80, .08, .12), Color(.98, .76, .05)]; const X := [-7.2, -2.5, 2.5, 7.2]; const HI := [7.4, 9.2, 8.2, 7.0]; const MID := 22.0
const NAMES := ["P", "T", "F", "M"]; var deck: MultiMesh; var gear := {}
func _init() -> void: LONG = 38.0; year = "2019"; title = "Send in the Clones"; line = "Each player flies on his own colour while clones dance below. Trey's platform really did get stuck up there at the end; that part was not planned."; hides_band = true; hides_gear = true; see_from = Vector3(.6, 0, -9.5); see_at = Vector3(0, 6.2, -20)
func build() -> void:
	models("y2019"); for n: String in NAMES: people("clone" + n, 8, 13 if n == "F" else 18); people("band" + n, 1, 13 if n == "F" else 18)
	var p := sh("prop", {shine = .6}); deck = mm(M("platform"), 4, p); var g := glb; models("kitbag"); for n: String in ["keys", "guitar", "bass", "drums", "kit", "amp", "mic"]: gear[n] = mm(M(n), 4, sh("prop", {shine = .6, mats = true}))
	for i in 4: deck.set_instance_color(i, COL[i])
	gear.keys.set_instance_color(0, COL[0]); gear.guitar.set_instance_color(0, COL[1]); gear.drums.set_instance_color(0, COL[2]); gear.bass.set_instance_color(0, COL[3]); for i in 4: gear.amp.set_instance_color(i, COL[[1, 3, 1, 3][i]])
	balloons(M("ball"), 130, MID, COL + [Color(.95, .4, .7), Color(.95, .95, .95)]); glb.free(); g.free(); var cap := CapsuleMesh.new(); cap.radius = .16; cap.height = 1.9; cap.radial_segments = 10; cap.rings = 2; balloons(cap, 90, MID, COL); rig_wires(16); confetti(1500, MID, COL)
func tint(t: float) -> Color: return keys([[0, Color(.35, .45, 1)], [9, Color(.95, .92, 1)], [14, Color(1, .3, .35)], [18, Color(.35, 1, .5)], [MID, Color(1, .95, .85)], [27, Color(1, .8, .2)], [31, Color(.4, .5, 1)]], t)
func power(t: float) -> float: return .74 + .7 * exp(-maxf(t - MID, 0)) * float(t > MID)
func room(t: float) -> float: return .32 + .5 * k(MID, MID + 1.5, t)
func rise(i: int, t: float) -> float:                                      # deck height
	var stuck := i == 1; var u := k(3.0 + i * .5, 10.5 + i * .5, t); var y: float = lerpf(.45, HI[i], u) + u * (1.0 - (k(27, 28, t) if stuck else 0.0)) * .9 * sin(t * .55 + i * 1.4); return y if stuck else lerpf(y, .45, k(28.0, 35.0, t))
func at(t: float) -> void:
	for i in 4:
		var y := Arena.DECK + rise(i, t); var c := Vector3(X[i], y, -20.6); var ti := Basis(Vector3.RIGHT, .02 * sin(t * .8 + i)) * Basis(Vector3.BACK, .025 * sin(t * .6 + i * 2.0)); deck.set_instance_transform(i, Transform3D(ti, c))
		for a: float in [-1, 1]: for b: float in [-1, 1]: wire(c + Vector3(a * 1.6, .1, b * 1.3))
		var f := c + Vector3(0, .09, 0); var n: String = NAMES[i]; var u := Basis(Vector3.UP, PI); var fade := .2 * absf(sin(t * 4.4 + i))
		put("band" + n, 0, f + [Vector3(0, 0, -.55), Vector3(.2, 0, .3), Vector3(0, -.40, -.42), Vector3(-.2, 0, .3)][i], PI + (.1 * sin(t * 1.1 + i) if i in [1, 3] else 0.0), 0, 0, 0, .05 * sin(t * 4.4 + i) if i in [1, 3] else 0.0)
		var P: Transform3D = (cast["band" + n] as MultiMesh).get_instance_transform(0)
		match i:
			0: gear.keys.set_instance_transform(0, Transform3D(u, f + Vector3(0, 0, -.05)))
			1: gear.guitar.set_instance_transform(0, P)
			2: for g2: String in ["drums", "kit"]: gear[g2].set_instance_transform(0, Transform3D(u, f + Vector3(0, 0, -.14)))
			3: gear.bass.set_instance_transform(0, P)
		if i in [1, 3]: var j := int(i / 2.0); gear.amp.set_instance_transform(j, Transform3D(u, f + Vector3(-.75, 0, -.95))); gear.amp.set_instance_transform(j + 2, Transform3D(u, f + Vector3(.75, 0, -.95)))
		gear.mic.set_instance_transform(i, Transform3D(Basis(), f + Vector3(.2 if i == 1 else -.2 if i == 3 else .55, 0, .85)))
		for j in 8:                                                      # clones: blocks of eight under their own colour, all together
			var x: float = lerpf((X[i] as float) * .30, X[i], k(1, 5, t)) + ((j % 4) - 1.5) * .98; var z := -17.7 - 1.25 * (j / 4); var inn := k(.6 + j * .12 + i * .2, 2.2 + j * .12 + i * .2, t) * (1.0 - k(35.5, 37.3, t)); if inn < .02: hide_("clone" + n, j); continue
			var bar := int(t / 3.6) % 4; var s := sin(t * 4.4 * .5); var lean := .42 if bar == 1 else 0.0; var arms := [.12, .5, .55 + .4 * absf(s), .30][bar] as float; var kick := maxf(0, s) * .9 if bar == 3 else 0.0; var yaw := PI + (.55 * signf(s) if bar == 0 else 0.0); if t > MID: yaw = PI
			put("clone" + n, j, Vector3(x, Arena.DECK + .05 - 2.6 * (1.0 - inn), z), yaw, arms * k(4, 5, t), 2.0 if t > MID else 1.0, kick, -lean)
