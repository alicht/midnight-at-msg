class_name IceCream extends Gag
## December 31, 2025, "It's Ice Cream". Stills: docs/GAGS.md #18. Seen: carton dancers, the hanging MISSING / Spock's Brain carton, white flood, carts, freezer, spotted cow, ice cream men, helmeted Fishman.
## Freezer, ramps, lettering layout, bomb pop, astronaut helmet and donut print follow Andrew Blackstein's photos for Live For Live Music (nothing copied from them). Its rider was a dummy in a donut cowboy hat, as here. Estimated: sizes, counts, timing, shapes of the other treats.
const POUR := 14.0; const FROZEN := 28.5; const LAUNCH := 31.0; const HANG := 8.6
var big: MeshInstance3D; var milk: MeshInstance3D; var flood: MeshInstance3D; var lids: Array[MeshInstance3D] = []; var rocket: Node3D; var treats: Array[MeshInstance3D] = []; var fm: ShaderMaterial; var mm_: ShaderMaterial; var cows: Array[MeshInstance3D] = []; var cs: Array[MultiMesh] = []
func _init() -> void: LONG = 44.0; year = "2025"; title = "It's Ice Cream"; line = "Milk cartons dance under a giant MISSING carton for the song Spock's Brain. It tips and pours, and a giant bomb pop blasts out of the freezer at midnight. The rider is a dummy, as it was on the night."; see_from = Vector3(.6, 0, -10.5); see_at = Vector3(0, 5.8, -19)
func build() -> void:
	models("y2025"); var art := sh("prop", {art = load("res://textures/shows.png"), use_art = true, shine = .25}); var p := sh("prop", {shine = .4})
	people("icecream", 3, 12); people("milk", 18); people("milkm", 18); people("fish", 1, 20); people("standin", 1, 20)
	for i in 6: cs.append(mm(M("carton%d" % i), 3, art))
	for x: float in [-9.0, 9.2]: var c := mi(M("pushcart"), p); c.position = Vector3(x, Arena.DECK + .05, -18.3); c.rotation.y = PI + signf(x) * .35
	var fz := Node3D.new(); add_child(fz); fz.position = Vector3(0, Arena.DECK + .05, -18.3); fz.rotation.y = PI; mi(M("freezer"), p, fz); mi(M("sign"), art, fz)
	for x: float in [1, -1]: var l := mi(M("lid"), p, fz); l.position = Vector3(x * 1.5, 1.05, 0); l.scale.x = x; lids.append(l)
	for x: float in [-10.4, 10.4]: var c := mi(M("cow"), p); c.position = Vector3(x, Arena.DECK + .05, -21.6); c.rotation.y = PI + signf(x) * .5; c.scale = Vector3.ONE * 1.5; cows.append(c)
	big = mi(_carton(), sh("prop", {art = load("res://textures/spock_2025.png"), use_art = true, shine = .15, glow = .04, key = .80})); fm = sh("look24", {kind = 3}); mm_ = sh("look24", {kind = 4}); var pl := PlaneMesh.new(); pl.size = Vector2(21.0, 2.9); pl.subdivide_width = 160; pl.subdivide_depth = 20; flood = mi(pl, fm); flood.position = Vector3(0, Arena.DECK + .1, -18.2); var pq := QuadMesh.new(); pq.size = Vector2(1, 1); pq.subdivide_width = 14; pq.subdivide_depth = 40; milk = mi(pq, mm_)
	rocket = Node3D.new(); add_child(rocket); mi(M("rocket"), sh("prop", {shine = 1.0, glow = .12}), rocket); for n: String in ["sandwich", "cone", "bar"]: treats.append(mi(M(n), p))
	var g := glb; models("crowd"); for n: String in ["cos2", "cos6", "cos0", "cos4"]: people(n, 1)
	glb.free(); g.free(); rig_wires(8); rig_smoke(46); fountain([Vector3(-1.2, Arena.DECK + .9, -18.6), Vector3(-.4, Arena.DECK + .9, -18.7), Vector3(.4, Arena.DECK + .9, -18.7), Vector3(1.2, Arena.DECK + .9, -18.6)], LAUNCH, LAUNCH + 3.5, 9.0, Color(1, .84, .55), .34, 130); confetti(1500, LAUNCH, [Color(.95, .1, .12), Color(.95, .95, .95), Color(.15, .3, .9)])
## The hanging carton, from the visitor's own photo of it (docs/ASSETS.md): MISSING panel to the house, red MILK sides, spout folded open to the front. Size from pykppN6cVoc: about twice a dancer's carton.
func _carton() -> ArrayMesh:
	var st := SurfaceTool.new(); st.begin(Mesh.PRIMITIVE_TRIANGLES); var w := 1.1; var d := 1.02; var b := -1.85; var e := 1.80; var top := 2.85; var f := .36
	var paper := Vector2(.39, .71); var red := Vector2(.74, .66); var white := Color.WHITE; var shade := Color(.80, .83, .80); var inside := Color(.72, .66, .54)
	var face := func(P: Array, U: Array, c: Color) -> void:
		var n: Vector3 = (P[2] - P[0]).cross(P[1] - P[0]).normalized()
		for i in range(1, P.size() - 1): for q: int in [0, i, i + 1]: st.set_normal(n); st.set_color(c); st.set_uv(U[q] if U.size() > 1 else U[0]); st.add_vertex(P[q])
	var FL := Vector3(-w, e, d); var FR := Vector3(w, e, d); var BL := Vector3(-w, e, -d); var BR := Vector3(w, e, -d); var TL := Vector3(-w * .94, top, -.05); var TR := Vector3(w * .94, top, -.05); var SP := Vector3(0, top, d * .72); var dn := Vector3(0, b - e, 0); var up := Vector3(0, f, 0)
	face.call([FL, FR, FR + dn, FL + dn], [Vector2(.002, .002), Vector2(.498, .002), Vector2(.498, .998), Vector2(.002, .998)], white)
	var side := [Vector2(.504, .002), Vector2(.990, .002), Vector2(.990, .998), Vector2(.504, .998)]; face.call([BL, FL, FL + dn, BL + dn], side, white); face.call([FR, BR, BR + dn, FR + dn], side, white)
	face.call([BR, BL, BL + dn, BR + dn], [paper], white); face.call([FL + dn, FR + dn, BR + dn, BL + dn], [paper], shade)
	face.call([FL, SP, FR], [paper], shade); face.call([FL, TL, SP], [paper], white); face.call([FR, SP, TR], [paper], white); face.call([BL, TL, FL], [red], white); face.call([FR, TR, BR], [red], white); face.call([BR, TR, TL, BL], [paper], white)
	for q: Array in [[TL, SP], [SP, TR], [TR, TL]]:                       # the fin round the open spout: white outside, bare board inside
		var n: Vector3 = up.cross(q[1] - q[0]).normalized() * .03; face.call([q[0], q[0] + up, q[1] + up, q[1]], [paper], white); face.call([q[0] + n, q[1] + n, q[1] + up + n, q[0] + up + n], [paper], inside); face.call([q[0] + up, q[0] + up + n, q[1] + up + n, q[1] + up], [paper], white)
	return st.commit()
func tint(t: float) -> Color: return keys([[0, Color(1, .45, .55)], [7, Color(.95, .25, .85)], [POUR, Color(.55, .75, 1)], [24, Color(.75, .90, 1)], [FROZEN, Color(.35, .60, 1)], [LAUNCH, Color(1, .92, .86)], [35, Color(1, .22, .25)], [39, Color(.30, .45, 1)]], t)
func power(t: float) -> float: return .72 + .8 * exp(-maxf(t - LAUNCH, 0) * 1.2) * float(t > LAUNCH)
func room(t: float) -> float: return .34 + .5 * k(LAUNCH, LAUNCH + 1.5, t)
func at(t: float) -> void:
	var D := Arena.DECK + .05; var out := 1.0 - k(12.5, 15.5, t)
	for i in 18:                                                         # cartons: a front row and a back row, swapping sides
		var row := i % 2; var u := (i - 8.5) * 1.02; var x := u + 1.4 * sin(t * .55 + row * PI) * k(4, 7, t); var c := k(.4 + i * .18, 2.2 + i * .18, t) * out; if absf(x) < 2.0 and row == 0: x = signf(x + .01) * 2.0
		var p := Vector3(x, D, -17.55) if row == 0 else Vector3(x * .98, Arena.DECK + 1.47, -27.6); var hop := absf(sin(t * 4.4 + row)) * .09; p.y += hop - 2.9 * (1.0 - c); var yaw := PI + .5 * sin(t * 2.2 + i) + TAU * k(8.0 + row, 10.0 + row, t); var n := "milk" if i % 3 else "milkm"; var j := i
		if c < .02: hide_("milk", j); hide_("milkm", j); cs[i % 6].set_instance_transform(int(i / 6.0), NIL); continue
		hide_("milkm" if n == "milk" else "milk", j); put(n, j, p, yaw, 0.0, 1.0); cs[i % 6].set_instance_transform(int(i / 6.0), Transform3D(Basis(Vector3.UP, yaw) * Basis(Vector3.BACK, .10 * sin(t * 4.4 + i)), p + Vector3(0, -.03, 0)))
	put("icecream", 0, Vector3(lerpf(-7.4, -3.5, k(1, 5, t)), D, -17.6), PI + .5 * sin(t * .8), .35 + .25 * sin(t * 9.0) * (1.0 - k(6, 7, t)), float(t < 5.0)); put("icecream", 1, Vector3(7.6, D, -17.7), PI + .3, .30 + .2 * sin(t * 3.0)); put("icecream", 2, Vector3(3.6, D, -18.7), PI + .7, .42 * k(24, 25, t) * (1.0 - k(29, 30, t)))
	# the big carton comes in, tips and pours
	var y := HANG + 15.0 * (1.0 - k(2.0, 6.0, t)) + 15.0 * k(26.5, 30.5, t) * (1.0 - k(35.5, 39.0, t)); var tip := 1.25 * k(POUR - 1.6, POUR + .6, t) * (1.0 - k(22, 24, t)); big.position = Vector3(0, y, -21.4); big.basis = Basis(Vector3.UP, .035 * sin(t * .7)) * Basis(Vector3.BACK, .012 * sin(t)) * Basis(Vector3.RIGHT, tip); big.visible = t < 30.5 or t > 35.5
	if big.visible: for q in 2: wire(big.to_global(Vector3((q * 2 - 1) * 1.0, 3.2, -.05)))
	var lip := big.to_global(Vector3(0, 2.95, .75)); var fl := k(POUR, POUR + 1.6, t); var base := D + .9; var a := k(21.0, 22.6, t); milk.visible = t > POUR and t < 22.6; var ytop := lerpf(lip.y, base, a); var ybot := lerpf(lip.y, base, fl); milk.position = Vector3(lip.x, (ytop + ybot) * .5, lip.z + .15); milk.scale = Vector3(1.5, maxf(ytop - ybot, .01), 1)
	var full := k(POUR + 1.2, POUR + 5, t) * (1.0 - k(22.0, 24.0, t)); flood.visible = full > .01; fm.set_shader_parameter("level", full); fm.set_shader_parameter("look", 10.6 * k(POUR + 1.2, POUR + 5, t))
	for i in 18:                                                         # the dancers who carry the flood, one of them lifted high
		if t < 15.8: continue
		var x := (i - 8.5) * 1.12; var c := k(15.8 + absf(x) * .25, 17.0 + absf(x) * .25, t) * (1.0 - k(22.6, 24.2, t)); var lift := k(19, 20.6, t) * (1.0 - k(21.4, 22.6, t)) if i == 6 else 0.0; var n := "milk" if i % 3 else "milkm"; hide_("milkm" if n == "milk" else "milk", i)
		if c < .02: hide_(n, i)
		else: put(n, i, Vector3(x * (1.0 - .55 * k(24.5, 27, t)), D - 2.0 * (1.0 - c) - .25 + .16 * sin(t * 1.8 + i * .9) + lift * 1.7, -18.75 + .25 * (i % 2)), PI + .2 * sin(t + i), .55 + .35 * sin(t * 1.8 + i * .9), 0.0, .7 * lift)
	# the lids fold out into ramps, the treats climb out one by one, the bomb pop last; Fishman salutes, climbs in, waves and goes down with it
	var op := k(23.6, 25.0, t); for q in 2: lids[q].rotation.z = (-1.0 if q == 0 else 1.0) * op * deg_to_rad(219.0)
	for i in 3: var c := k(25.0 + i * .7, 26.6 + i * .7, t) * (1.0 - k(42, 43.5, t)); treats[i].visible = c > .01; treats[i].position = Vector3([-4.6, 4.7, -6.4][i] * smoothstep(.35, 1.0, c), D - 1.5 * (1.0 - smoothstep(0, .4, c)) + 2.0 * sin(c * PI) * float(c < 1) + .1 * absf(sin(t * 3.0 + i)), lerpf(-18.3, -17.5, c)); treats[i].rotation = Vector3(0, .4 * sin(t * 1.5 + i), .08 * sin(t * 3.0 + i)); treats[i].scale = Vector3.ONE * (.6 + .65 * c)
	var w := k(25.4, 28.0, t); var ins := k(FROZEN - .3, FROZEN + .4, t); var down := k(LAUNCH - 1.3, LAUNCH - .5, t); var show_pop := k(27.0, 28.4, t) * (1.0 - down)
	if t > 25 and t < LAUNCH - .4: put("fish", 0, Vector3(lerpf(6.8, -.62, w), D + 1.15 * k(27.0, 27.9, t) * (1.0 - ins) + .22 * ins - 1.9 * down, lerpf(-17.2, -18.25, k(26.6, 27.6, t))), PI + .9 * (1.0 - w) + .25, .15 + .75 * k(28.6, 29.0, t) + .10 * sin(t * 9.0) * float(t > 29.0), 1.0 - k(27.6, 28.2, t))
	else: hide_("fish", 0)
	rocket.visible = show_pop > .01 or t > LAUNCH; var q := t - LAUNCH
	if t < LAUNCH: rocket.position = Vector3(.42, D - 2.75 + 2.45 * show_pop, -18.3); rocket.basis = Basis()
	else: var up := smoothstep(0.0, 4.0, q); var over := smoothstep(3.0, 11.0, q); rocket.position = Vector3(lerpf(.42, 0, minf(q, 1)) + 1.2 * sin(over * 3.0), D - .9 + 7.0 * up + .5 * sin(q * .9), lerpf(-18.3, 7.5, over)); rocket.basis = Basis(Vector3.UP, sin(q * .5) * .5) * Basis(Vector3.RIGHT, .42 * smoothstep(1.0, 5.0, q))
	if t > LAUNCH: place("standin", 0, rocket.global_transform * Transform3D(Basis(Vector3.UP, PI), Vector3(0, .55, .30)), 0); for s: float in [-1, 1]: wire(rocket.to_global(Vector3(s * .22, 2.3, 0)))
	else: hide_("standin", 0)
	for i in 4:
		var c := k(36.0 + i * .8, 37.2 + i * .8, t) * (1.0 - k(42.5, 43.6, t)); var n: String = ["cos2", "cos6", "cos0", "cos4"][i]
		if c > .02: put(n, 0, Vector3(lerpf(0, [-6.8, 5.4, -2.2, 2.2][i], k(37 + i * .8, 38.5 + i * .8, t)), D + 1.7 * sin(c * PI), lerpf(-18.3, -17.3, c)), PI, .6, 2.0)
		else: hide_(n, 0)      # guests from 2010 climb out
	if t > LAUNCH and q < 7.0:                                             # the mushroom cloud: a stem and a rolling cap
		for i in 14: var e := fmod(q * .8 + rnd(i), 1.0); puff(Vector3((rnd(i * 3.0) - .5) * 1.6, D + .9 + e * 3.6, -18.4 + (rnd(i * 5.0) - .5)), .7 + .5 * e, .42 * (1.0 - q / 7.0), rnd(i))
		for i in 30: var ang := i * 2.4; var r := (.7 + 2.1 * smoothstep(0, 4, q)) * (.45 + .55 * rnd(i * 7.0)); puff(Vector3(cos(ang) * r, D + 1.2 + 3.7 * smoothstep(0, 2.2, q) + .7 * rnd(i * 2.0), -18.4 + sin(ang) * r * .7), .9 + .9 * smoothstep(0, 3, q), .46 * (1.0 - q / 7.0), rnd(i * 3.0))
