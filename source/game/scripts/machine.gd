class_name Machine extends Gag
## December 31, 2022, the time machine. Stills: docs/GAGS.md #15. Seen: a hanging cage of LED faces counting years behind bars, a small matching booth in red smoke, a figure on white stairs, a choir in red robes, a marching band in pale blue with white plumes, a barbershop four, a tiered cake with a figure on top between two spark fountains, a kickline, a green flown platform, aerialists.
## Estimated: which years showed when, order, sizes. Callbacks from shows outside the Garden are not acted out here.
const MID := 27.0; const CAGE := Vector3(0, 11.0, -16.4); var big: ShaderMaterial; var small: ShaderMaterial; var cake: MeshInstance3D; var fly_: MeshInstance3D; var gt: MeshInstance3D; var horns: Array[MultiMesh] = []; var cage: Node3D
const BARB := ["barberb", "barber", "barberd", "barberc"]                 # four different singers
func _init() -> void: LONG = 42.0; year = "2022"; title = "The time machine"; line = "Forty years of Phish. The cage counts through the years while a choir, a marching band and a barbershop quartet pile onto the stage around a giant cake."; see_from = Vector3(.6, 0, -4.6); see_at = Vector3(0, 5.4, -17)
func build() -> void:
	models("y2022"); var p := sh("prop", {shine = .5}); var tex: Texture2D = load("res://textures/shows.png"); big = sh("years", {art = tex}); small = sh("years", {art = tex}); cage = Node3D.new(); add_child(cage); cage.position = CAGE; mi(M("cage"), p, cage).cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; var f := mi(M("cagescreen"), big, cage); f.position.y = .1
	var b := mi(M("booth"), p); b.position = Vector3(8.7, Arena.DECK + .05, -18.3); mi(M("boothscreen"), small, b); var st := mi(M("stairs"), p); st.position = Vector3(-8.6, Arena.DECK + .03, -18.9); cake = mi(M("cake"), sh("prop", {shine = .4, key = 1.1})); fly_ = mi(M("flyer"), p)
	for n: String in ["choirf", "choirm", "choirfb", "choirmb"]: people(n, 5, 11)
	people("march", 8, 16); people("drummer", 3, 16); for n: String in ["barber", "barberb", "barberc", "barberd"]: people(n, 1, 14)
	people("kick", 12, 19); people("green", 1, 19); people("gown", 2, 11); people("angel", 1, 19); for n: String in ["trumpet", "trombone", "sousa", "snare", "bassdrum"]: horns.append(mm(M(n), 4, sh("prop", {shine = 1.0, metal = .7 if n[0] != "s" or n == "sousa" else .1})))
	var ball := M("ball"); var g := glb; models("kitbag"); gt = mi(M("guitar"), sh("prop", {shine = .8, mats = true, tone = Color(.56, .25, .12)})); balloons(ball, 150, MID, [Color(.95, .95, .95), Color(.2, .75, .35), Color(.9, .2, .25), Color(.3, .5, .95), Color(.98, .8, .2)]); g.free(); glb.free(); confetti(2600, MID, [Color(.35, .95, .35), Color(.95, 1, .92), Color(.75, 1, .55)]); rig_wires(16); rig_smoke(60)
	fountain([Vector3(-1.75, Arena.DECK + .1, -17.5), Vector3(1.75, Arena.DECK + .1, -17.5)], MID - 1.5, MID + 5.0, 9.5, Color(1, .74, .40), .13, 130)
func tint(t: float) -> Color: return keys([[0, Color(1, .06, .10)], [6, Color(.25, .25, 1)], [13, Color(.6, .2, 1)], [20, Color(.9, .2, .75)], [MID, Color(.55, 1, .35)], [33, Color(.85, .2, 1)]], t)
func power(t: float) -> float: return .74 + .6 * exp(-maxf(t - MID, 0)) * float(t > MID)
func focus(t: float) -> Vector4: return Vector4(0, 9.0, -9.0, .85 * k(1, 4, t))
func room(t: float) -> float: return .30 + .5 * k(MID, MID + 1.5, t)
func at(t: float) -> void:
	var D := Arena.DECK + .05; var end := 1.0 - k(39.5, 41.8, t); cage.position.y = 11.0 - 2.6 * k(.5, 4, t) + 2.6 * k(12, 17, t); cage.rotation.y = .10 * sin(t * .3)
	for a: float in [-2.1, 2.1]: for b: float in [-1.5, 1.5]: wire(cage.position + Vector3(a, 3.5, b))
	var y := 1983.0 + floorf(clampf((t - 2.0) / 20.0, 0, 1) * 39.0) if t < MID else 2023.0; if t > MID - 3.0 and t < MID: y = 2022.0
	var hue: Color = [Color(1, .07, .04), Color(1, .45, .03), Color(.1, 1, .25), Color(.15, .35, 1), Color(.7, .15, 1), Color(1, .75, .05)][int(t / 3.0) % 6]
	for m: ShaderMaterial in [big, small]: m.set_shader_parameter("year", y); m.set_shader_parameter("hue", hue if m == big or t > 8 else Color(1, .07, .04)); m.set_shader_parameter("sky", k(MID + 6, MID + 8, t) if m == big else 0.0)
	for q in 20: var a := fmod(t * .35 + q / 20.0, 1.0); puff(Vector3(8.7 + 1.8 * sin(q * 5.1), D + .2 + 2.6 * a, -18.0 + 1.2 * cos(q * 3.7)), .5 + 1.2 * a, .30 * (1.0 - a) * (1.0 - k(9, 12, t)), rnd(q))
	for i in 20:                                                          # the choir sings from the back deck, files round the side and lines the front for midnight
		var j := int(i / 2.0); var n := ("choirf" if i % 2 else "choirm") + ("b" if (j + i) % 2 else ""); var ji := int(j / 2.0); var row := i % 2; var c := (j - 4.5); var s := 1.0 if c > 0 else -1.0; var back := Vector3(c * 1.15 + (.4 if row else 0.0), D + 1.42, -27.7 - .9 * row); var front := Vector3(s * (2.2 + (absf(c) - .5) * 1.62 + .72 * row), D, -17.95)
		var w := t - 13.0 - .22 * (4.5 - absf(c)) - .1 * row; var gone_ := w > 2.2 and w < 5.4; var p := back; if w > 0: p = back.lerp(Vector3(s * 9.6, back.y, back.z), k(0, 2.2, w))
		if w > 5.4: p = Vector3(s * 10.3, D, -17.95).lerp(front, k(5.4, 8.6, w))
		var walk := float((w > 0 and w < 2.2) or (w > 5.4 and w < 8.6)); if gone_: hide_(n, ji)
		else: put(n, ji, p, PI + (.0 if walk < .5 else s * (-1.2 if w < 3 else 1.2)), ((.86 + .14 * sin(t * 2.7 + row * .4)) if t > MID - .5 else .10 + .08 * sin(t * 2.7 + row * .4)) * (1.0 - walk), .5 * walk + .25, 0, 0, 1.0 if row else 1.04, .05 * sin(t * 2.7))
	for i in 11:                                                          # marching band comes in behind them
		var n := "march" if i < 8 else "drummer"; var j := i if i < 8 else i - 8; var s := 1.0 if i % 2 else -1.0; var u := k(21.5 + i * .12, 25.0 + i * .12, t); var x := s * lerpf(10.4, 2.0 + int(i / 2.0) * 1.35, u); var p := Vector3(x, D, -18.85); var on := t > 21.0
		if not on: hide_(n, j); for h in horns: if j < 4: h.set_instance_transform(j, NIL)
		if not on: continue
		put(n, j, p, PI + s * 1.3 * (1.0 - k(.85, 1.0, u)), 0, 1.0 if u < 1 else .7); var X: Transform3D = (cast[n] as MultiMesh).get_instance_transform(j)
		if i < 8: var kind: int = [0, 1, 0, 2, 0, 1, 2, 1][i]; horns[kind].set_instance_transform([0, 0, 1, 0, 2, 1, 1, 2][i], X)
		else: horns[4 if j == 1 else 3].set_instance_transform(j, X)
	for i in 4:                                                           # the singing telegram
		var u := k(3.0 + i * .2, 5.6 + i * .2, t) * (1.0 - k(17.0 + i * .2, 19.4 + i * .2, t)); if u < .01: hide_(BARB[i], 0)
		else: put(BARB[i], 0, Vector3(lerpf(-10.4, -5.0 + i * .78, u), D, -17.75 - .16 * absf(i - 1.5)), PI + (1.0 - u) * -1.1 + (.35 - .22 * i), .30 * absf(sin(t * 1.35)) + (.4 if fmod(t, 6.0) > 5.0 else 0.0), .4 if u < 1 else .15, 0, 0, 1, .08 * sin(t * 2.7))
	put("gown", 0, Vector3(-8.6, D + 1.08, -18.55), PI + .3 * sin(t * .5), .55 + .4 * sin(t * .9), 0)
	var up := k(21.5, 25.5, t); cake.visible = up > .01; cake.position = Vector3(0, Arena.DECK - 1.75 * (1.0 - up) + .02, -18.55); cake.scale = Vector3.ONE * end if end > .02 else Vector3.ONE * .02; cake.visible = cake.visible and end > .02
	if up > .5 and end > .5: put("angel", 0, cake.position + Vector3(0, 1.68, 0), PI + .5 * sin(t * .6), .5 + .5 * k(MID - .5, MID + .5, t), .5 * k(MID, MID + 1, t))
	else: hide_("angel", 0)
	var f := k(8, 11.5, t) * (1.0 - k(33, 38, t)); fly_.visible = f > .01; gt.visible = f > .01; var fp := Vector3(5.6 + .5 * sin(t * .4), lerpf(17.5, 6.2 + .3 * sin(t * .7), f), -13.0 + .5 * cos(t * .33)); fly_.position = fp
	if f > .01: put("green", 0, fp + Vector3(0, .09, 0), PI + .3 * sin(t * .5), 0, 0, 0, .05 * sin(t * 4.4)); gt.transform = (cast.green as MultiMesh).get_instance_transform(0); for a: float in [-1.1, 1.1]: for b: float in [-.75, .75]: wire(fp + Vector3(a, 4.1, b))
	else: hide_("green", 0)
	var g := k(15, 19, t) * (1.0 - k(35, 39, t)); var gp := Vector3(-6.4, lerpf(16.0, 6.6 + .4 * sin(t * .6), g), -11.5); if g < .01: hide_("gown", 1)
	else: put("gown", 1, gp, PI + t * .35, .75 + .2 * sin(t), 0, 0, .1 * sin(t * .8), 1.0, .1 * sin(t * .6)); wire(gp + Vector3(.1, 1.5, 0)); wire(gp + Vector3(-.1, 1.5, 0))
	for i in 12:                                                          # the kickline, in front of everyone
		var u := k(30.0 + i * .06, 32.6 + i * .06, t); if u < .01: hide_("kick", i); continue
		var bt := t * 1.72; var fr := fposmod(bt, 1.0); var leg := (1.0 if int(floorf(bt * .5)) % 2 == 0 else -1.0); var kc := maxf(sin(fposmod(bt * .5, 1.0) * TAU), 0.0) * 1.35 * leg if u > .98 else 0.0; put("kick", i, Vector3(lerpf(-11.0 if i < 6 else 11.0, (i - 5.5) * .82, u), D + .04 * absf(sin(fr * PI)), -17.22), PI, .5, .5 if u < .98 else 0.0, kc)
