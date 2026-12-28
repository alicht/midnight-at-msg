class_name Snow extends Gag
## December 31, 2002. Stills: docs/GAGS.md #4. Seen: heavy snow through blue light, pale costumed dancers raised above the crowd, very large white and cream balloons around the band. Written accounts (phish.net, liveforlivemusic.com): a mirror ball lowered from the scoreboard; dancers in white circle the band, then go into the crowd; some on stilts, two on stepladders halfway down the floor in white gowns that reach the ground; one short dancer at each front corner of the stage popping balloons; pyrotechnics at the back of the stage at midnight; snow from the rafters; a Cast Away clip before "Wilson".
## Estimated: headdresses (from one soft still), how many walked on stilts, the lane, timing. The film clip is not reproduced: only a volleyball we drew ourselves appears.
const MID := 18.0; const SPOT := [Vector3(-1.25, 0, -4.6), Vector3(1.25, 0, -6.6), Vector3(-1.2, 0, -8.8), Vector3(1.2, 0, -10.8), Vector3(-1.45, 0, -.6), Vector3(1.45, 0, -1.4)]; var stilts: MultiMesh; var tall: MultiMesh; var steps: MultiMesh; var pops: MultiMesh; var ball: MeshInstance3D; var rays: MultiMesh; var veils: MultiMesh; var wil: MultiMesh; var wm: ShaderMaterial; var fm: ShaderMaterial
func _init() -> void: LONG = 30.0; year = "2002"; title = "Snow and pixies"; line = "The first show back after two years away. A mirror ball comes down, snow falls from the rafters, and dancers in white move through the crowd on stilts and stepladders."; see_from = Vector3(0, 0, 5.6); see_at = Vector3(0, 5.0, -14)
func hole() -> Vector4: return Vector4(0, -4.5, 2.2, 9.0)
func build() -> void:
	models("y2002"); people("pixie0", 5, 11); people("pixie1", 5, 11); stilts = mm(M("gowns"), 4, sh("prop", {shine = .3})); tall = mm(M("gownl"), 2, sh("prop", {shine = .3})); steps = mm(M("ladder"), 2, sh("prop", {shine = .6})); var ps := SphereMesh.new(); ps.radius = .32; ps.height = .66; pops = mm(ps, 2, sh("prop", {shine = .5}))
	ball = mi(M("mirror"), sh("prop", {shine = 1.4, glow = .10})); var rm := StandardMaterial3D.new(); rm.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED; rm.blend_mode = BaseMaterial3D.BLEND_MODE_ADD; rm.vertex_color_use_as_albedo = true; rm.cull_mode = BaseMaterial3D.CULL_DISABLED; rm.no_depth_test = false; rays = mm(M("ray"), 54, rm); (get_child(-1) as GeometryInstance3D).cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	fountain([Vector3(-8, Arena.DECK + .4, -26), Vector3(-4.8, Arena.DECK + .4, -26), Vector3(-1.6, Arena.DECK + .4, -26), Vector3(1.6, Arena.DECK + .4, -26), Vector3(4.8, Arena.DECK + .4, -26), Vector3(8, Arena.DECK + .4, -26)], MID, MID + 4.0, 11.0, Color(.92, .95, 1), .16, 130); rig_smoke(8); veils = mm(M("veil"), 10, sh("prop", {shine = .5, glow = .06})); wm = sh("prop", {use_art = true, art = load("res://textures/shows.png"), glow = .55, shine = .3}); wil = mm(M("wilson"), 4, wm)
	var q := QuadMesh.new(); q.size = Vector2(1, 1); fm = sh("snow"); var f := mm(q, 9000, fm); for i in 9000: f.set_instance_custom_data(i, Color(rnd(i * 1.17), rnd(i * 2.31 + 5), rnd(i * 3.73 + 9), rnd(i * 5.91 + 2))); f.set_instance_transform(i, Transform3D())
	(get_child(-1) as GeometryInstance3D).cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var b := SphereMesh.new(); b.radius = .95; b.height = 1.94; b.radial_segments = 32; b.rings = 16; balloons(b, 66, MID, [Color(.93, .93, .93), Color(.96, .90, .78), Color(.90, .92, .95)], AABB(Vector3(-13, 16.5, -23), Vector3(26, 4.5, 42)), 2.1); confetti(1600, MID, [Color(.95, .95, .95), Color(.75, .85, 1)]); glb.free(); rig_wires(6)
func tint(t: float) -> Color: return keys([[0, Color(.05, .45, 1)], [9, Color(.02, .75, .95)], [MID, Color(.8, .92, 1)], [23, Color(.15, .4, 1)]], t)
func power(t: float) -> float: return .74 + .6 * exp(-maxf(t - MID, 0)) * float(t > MID)
func room(t: float) -> float: return .32 + .55 * k(MID, MID + 1.5, t)
func hazy(_t: float) -> float: return 1.0
func at(t: float) -> void:
	fm.set_shader_parameter("amt", k(0, 2.5, t) * (1.0 - k(27, 29.8, t)))
	for i in 4:                                                           # the volleyball drifts across the scoreboard faces first
		var a := i * PI / 2; var on := k(1.2, 2.2, t) * (1.0 - k(6.0, 7.0, t)); var d := Vector3(sin(a), 0, cos(a)); wil.set_instance_transform(i, NIL if on < .02 else Transform3D((Basis(Vector3.UP, a + PI + .25 * sin(t * .8)) * Basis(Vector3.RIGHT, -.55) * Basis(Vector3.BACK, .22 * sin(t * 1.3))).scaled(Vector3.ONE * 1.25 * on), d * 5.15 + Vector3(0, 18.4 + .12 * sin(t * 1.7), 0)))
	var dn := k(7.0, 11.0, t) * (1.0 - k(27.0, 29.5, t)); ball.visible = dn > .01; ball.position = Vector3(0, lerpf(17.6, 11.2, dn), 0); ball.rotation.y = t * .45; if ball.visible: wire(ball.position + Vector3(0, 1.0, 0), Vector3(0, 18.5, 0))
	for i in 54: var h := 1.0 - 1.55 * (i + .5) / 54.0; var a := i * 2.39996 + t * .45; var r := sqrt(maxf(1.0 - h * h, 0)); var y := Vector3(r * cos(a), h, r * sin(a)); var x := y.cross(Vector3.RIGHT if absf(y.x) < .8 else Vector3.UP).normalized(); rays.set_instance_transform(i, Transform3D(Basis(x, y, x.cross(y)), ball.position) if dn > .9 else NIL)
	for i in 10:
		var n := "pixie%d" % (i % 2); var j := int(i / 2.0); var end := k(27.0, 29.6, t); var p: Vector3; var yaw := PI; var walk := .5; var size := 1.0; var s := sin(t * .9 + i * 1.7)
		if i < 6 and t < 2.5: hide_(n, j); veils.set_instance_transform(i, NIL); (stilts if i < 4 else tall).set_instance_transform(i if i < 4 else i - 4, NIL); if i > 3: steps.set_instance_transform(i - 4, Transform3D(Basis(), SPOT[i]))
		if i < 4:                                                         # stilt walkers come up the lane from the stage and turn slowly
			if t < 2.5: continue
			var u := k(7.0 + i * .7, 12.5 + i * .5, t); p = Vector3((SPOT[i] as Vector3).x * u + .12 * s, 1.05, lerpf(-14.2, (SPOT[i] as Vector3).z, u) - 6.0 * end + .4 * sin(t * .4 + i)); var up := k(5.6 + i * .7, 7.4 + i * .7, t) * (1.0 - end); p.y = lerpf(-2.4, 1.05, up); yaw = t * .35 * (1 if i % 2 else -1) + i; stilts.set_instance_transform(i, Transform3D((Basis(Vector3.UP, yaw) * Basis(Vector3.BACK, .03 * sin(t * 2.4 + i))), p))
			if up < .02: hide_(n, j); veils.set_instance_transform(i, NIL); stilts.set_instance_transform(i, NIL); continue
		elif i < 6:                                                       # two climb the stepladders, their gowns falling to the floor as they go up
			if t < 2.5: continue
			var c := k(7.5 + (i - 4) * .8, 11.0 + (i - 4) * .8, t) * (1.0 - end); steps.set_instance_transform(i - 4, Transform3D(Basis(), SPOT[i])); p = SPOT[i] as Vector3 + Vector3(0, 2.02 * c, .55 * (1.0 - c)); yaw = PI + .55 * s if c > .99 else PI; walk = .1 if c > .99 else .9; var sc := (1.02 + p.y) / 3.02; tall.set_instance_transform(i - 4, Transform3D(Basis.from_euler(Vector3(0, yaw * .3, 0)).scaled(Vector3(.45 + .55 * c, sc, .45 + .55 * c)), Vector3(p.x, p.y + 1.04 - 1.04 * sc, p.z)))
			if t < 5.0 or end > .97: hide_(n, j); veils.set_instance_transform(i, NIL); tall.set_instance_transform(i - 4, NIL); continue
		else:                                                             # four circle the band, behind the amplifiers and along the front; two go off into the house, two stay at the front corners
			var u := k(4.0 + (i - 6) * .5, 5.5 + (i - 6) * .5, t); var te: float = [13.0, 13.0, 14.3, 11.8][i - 6]; var goal: float = [0.0, 18.3, -2.2, 22.0][i - 6]; var q := goal - 4.3 * maxf(te - t, 0.0); p = lap(q) + Vector3(0, Arena.DECK + .05, 0); var ve := lap(q + .05) - lap(q - .05); yaw = atan2(-ve.x, -ve.z); walk = 1.0; var hold := k(te - .1, te + 1.6, t); if i < 8: size = .76
			p = p.lerp(Vector3((9.0 if i % 2 else -9.0) if i < 8 else (13.5 if i % 2 else -13.5), Arena.DECK + .05, -17.4 if i < 8 else -19.0), hold); yaw = lerp_angle(yaw, PI, hold); walk = lerpf(1.0, 2.0 if t > MID else .4, hold)
			if i < 8: pops.set_instance_transform(i - 6, NIL)
			if u < .02 or end > .97 or (i > 7 and hold > .97): hide_(n, j); veils.set_instance_transform(i, NIL); continue
			if i < 8:                                                       # a balloon, then a bang
				var e := fmod((t - MID) / 1.7 + (i - 6) * .5, 1.0); var b := p + Vector3(-.62 if i % 2 else .62, 1.30, .35); pops.set_instance_transform(i - 6, Transform3D(Basis.from_scale(Vector3.ONE * smoothstep(0.0, .5, e)), b) if t > MID and e < .82 else NIL); if t > MID and e >= .82: puff(b, .3 + 3.0 * (e - .82), .5 * (1.0 - (e - .82) / .18), rnd(i))
		put(n, j, p, yaw, .55 + .42 * sin(t * 1.1 + i * 2.1), walk, 0.0 if i < 6 else .35 * maxf(sin(t * .7 + i), 0), .0, size, .06 * sin(t * .8 + i)); veils.set_instance_transform(i, (cast[n] as MultiMesh).get_instance_transform(j))
static func lap(q: float) -> Vector3:                                      # round the band by distance: from the front left corner along the front, up the right side, behind the amplifiers, back down the left
	const HX := 10.6; const HZ := 4.1; const RC := 1.2; const A := 2.0 * (HX - RC); const B := 2.0 * (HZ - RC); const C := PI * .5 * RC; var s := fposmod(q, 2.0 * (A + B) + 4.0 * C); var c := Vector3(0, 0, -22.1)
	for e in 4:
		var l: float = A if e % 2 == 0 else B; var d := Vector3(1, 0, 0).rotated(Vector3.UP, e * PI * .5); var n := Vector3(0, 0, 1).rotated(Vector3.UP, e * PI * .5); var out: float = HZ if e % 2 == 0 else HX
		if s < l: return c + d * (s - l * .5) + n * out
		s -= l
		if s < C: var a := s / RC; return c + d * (l * .5 + RC * sin(a)) + n * (out - RC + RC * cos(a))
		s -= C
	return c
