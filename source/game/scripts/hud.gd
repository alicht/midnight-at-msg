class_name Hud extends CanvasLayer
## Title card, control hint and an automatic quality step-down for slower laptops.
var main: Node; var card := ColorRect.new(); var hint := Label.new(); var level := 0; var acc := 0.0; var n := 0; var warm := 0.0; var live := false; var fps := 0.0; var slow := 0.0; var auto := true; var ready_ := false; var choice := HBoxContainer.new(); var go_: Label; var meter := Label.new(); var extra_: HBoxContainer
func text(s: String, size: int, col: Color) -> Label: var l := Label.new(); l.text = s; l.add_theme_font_size_override("font_size", size); l.add_theme_color_override("font_color", col); l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER; return l
func setup(m: Node, intro: bool) -> void:
	main = m; hint.text = ""; hint.add_theme_font_size_override("font_size", 16); hint.modulate = Color(1, 1, 1, 0); add_child(hint); hint.set_anchors_and_offsets_preset(Control.PRESET_CENTER_BOTTOM, Control.PRESET_MODE_MINSIZE, 24)
	if not intro: return
	get_viewport().size_changed.connect(resolution); set_level(1 if OS.has_feature("web") else 0); add_child(meter); meter.set_anchors_and_offsets_preset(Control.PRESET_TOP_RIGHT, Control.PRESET_MODE_MINSIZE, 16); meter.grow_horizontal = Control.GROW_DIRECTION_BEGIN; meter.add_theme_font_size_override("font_size", 22); var sb := StyleBoxFlat.new(); sb.bg_color = Color(0, 0, 0, .78); sb.set_content_margin_all(10); meter.add_theme_stylebox_override("normal", sb); meter.text = "measuring"; meter.visible = false
	main.player.active = false; card.color = Color(.01, .012, .02, 1.0); card.set_anchors_preset(Control.PRESET_FULL_RECT); add_child(card)
	var cc := CenterContainer.new(); cc.set_anchors_preset(Control.PRESET_FULL_RECT); card.add_child(cc); var v := VBoxContainer.new(); v.add_theme_constant_override("separation", 12); cc.add_child(v)
	v.add_child(text("“Please Play Demand at MSG” Productions presents:", 20, Color(1, .91, .69))); v.add_child(text("PHISH – MIDNIGHT AT THE GARDEN", 52, Color(1, .80, .25))); v.add_child(text("18 Phish New Year's Eve shows, rebuilt in 3D", 20, Color(1, .91, .69)))
	v.add_child(text("On New Year's Eve at Madison Square Garden, Phish stages one huge surprise:\na flying hot dog, a pirate ship, a stage full of clones.", 24, Color(.94, .95, .97)))
	v.add_child(text("See %d of those shows in 3D, one after another. About %d minutes.\nWatch it like a film, in order or shuffled. Or walk around the room yourself." % [main.tour.stops.size() - 2, main.tour.minutes()], 20, Color(.76, .82, .89))); v.add_child(text(" ", 6, Color.WHITE))
	go_ = text("Getting the shows ready", 28, Color(1, .80, .25)); go_.custom_minimum_size.y = 84; go_.vertical_alignment = VERTICAL_ALIGNMENT_CENTER; v.add_child(go_)
	choice.add_theme_constant_override("separation", 14); v.add_child(choice); choice.visible = false; choice.alignment = BoxContainer.ALIGNMENT_CENTER
	for q: Array in [["START IN ORDER, 1995 TO 2025", "walk"], ["SHUFFLE THE YEARS", "shuffle"]]: var b := button(q[0], 28, true, begin.bind(q[1])); b.custom_minimum_size = Vector2(480, 84); choice.add_child(b)
	var h := HBoxContainer.new(); h.alignment = BoxContainer.ALIGNMENT_CENTER; h.add_theme_constant_override("separation", 18); v.add_child(h)
	for q: Array in [["JUST WATCH", "The camera takes you\nto the best spots"], ["OR WALK AROUND", "Drag the picture to look,\nhold the up arrow key to walk"], ["SKIP AHEAD", "Click Next show at the bottom,\nor pick any show from the list"]]:
		var p := PanelContainer.new(); p.add_theme_stylebox_override("panel", box(Color(.10, .13, .19, .92), 14)); p.custom_minimum_size.x = 316; var c := VBoxContainer.new(); c.add_child(text(q[0], 17, Color(1, .80, .25))); c.add_child(text(q[1], 17, Color(.90, .93, .96))); p.add_child(c); h.add_child(p)
	v.add_child(text(" ", 4, Color.WHITE)); extra_ = HBoxContainer.new(); extra_.alignment = BoxContainer.ALIGNMENT_CENTER; extra_.add_theme_constant_override("separation", 14); v.add_child(extra_); extra_.visible = false
	extra_.add_child(text("     Runs badly?", 18, Color(.76, .82, .89))); extra_.add_child(button("Test my computer", 18, false, begin.bind("check")))
	v.add_child(text("Not created, endorsed by or affiliated with Phish or Madison Square Garden. There is no sound. Contains flashing lights.", 15, Color(.58, .64, .70)))
	warm_up()
static func box(c: Color, pad: float) -> StyleBoxFlat: var x := StyleBoxFlat.new(); x.bg_color = c; x.set_corner_radius_all(8); x.set_content_margin_all(pad); return x
static func button(s: String, size: int, gold: bool, f: Callable) -> Button:
	var b := Button.new(); b.text = s; b.add_theme_font_size_override("font_size", size); b.size_flags_horizontal = Control.SIZE_SHRINK_CENTER; b.size_flags_vertical = Control.SIZE_SHRINK_CENTER; b.focus_mode = Control.FOCUS_NONE; b.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND; b.pressed.connect(f)
	for st: String in ["normal", "hover", "pressed"]: var x := box((Color(1, .80, .25) if gold else Color(.20, .25, .34)).lightened(.18 if st == "hover" else 0.0), 10); x.content_margin_left = 16; x.content_margin_right = 16; b.add_theme_stylebox_override(st, x)
	for st: String in ["font_color", "font_hover_color", "font_pressed_color"]: b.add_theme_color_override(st, Color(.08, .06, .03) if gold else Color(.94, .95, .97))
	return b
func title() -> void:                                                 # back to the two choices
	card.color.a = .74; main.tour.guided = true; main.tour.roam.text = "Walk around"; main.tour.coach.visible = false; main.tour.arrow.visible = false; main.show_.last = INF; main.show_.hit = 1e9; card.mouse_filter = Control.MOUSE_FILTER_STOP; live = false; main.player.active = false; main.tour.live = false; main.tour.cap.visible = false; card.visible = true; card.modulate.a = 1.0; Input.mouse_mode = Input.MOUSE_MODE_VISIBLE; main.show_.running = true; hint.modulate.a = 0.0
func begin(mode := "walk") -> void:
	if live or not ready_: return
	live = true; main.player.active = false; card.mouse_filter = Control.MOUSE_FILTER_IGNORE; Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	if mode == "check": main.check.run()
	elif mode == "after": main.tour.begin(false, "", true)              # the first show was the film
	else: main.tour.begin(mode == "shuffle")
	var t := create_tween(); t.tween_property(card, "modulate:a", 0.0, .6); t.tween_callback(card.hide)
	t.tween_property(hint, "modulate:a", .85, .6)
# Picture levels, best first: size of the 3D picture, how early people get simpler (crowd.gd), edge smoothing, stage shadow, glow
const LEVELS := [["best", 1.0, 0, true, true, true, 14], ["high", .90, 0, true, true, true, 9], ["medium", .80, 1, false, true, true, 6], ["light", .66, 2, false, false, true, 0], ["lightest", .50, 2, false, false, false, 0]]
func resolution() -> void:                                          # Retina screens ask for four times the pixels; cap the 3D picture, keep text sharp
	var v := get_viewport().get_visible_rect().size * get_viewport().get_final_transform().get_scale(); var cap := 1.35e6 if OS.has_feature("web") else 2.6e6
	get_viewport().scaling_3d_scale = clampf(sqrt(cap / maxf(v.x * v.y, 1.0)), .3, 1.0) * LEVELS[level][1]
func set_level(q: int) -> void:
	level = clampi(q, 0, LEVELS.size() - 1); var L: Array = LEVELS[level]; main.crowd.quality(L[2]); get_viewport().msaa_3d = Viewport.MSAA_2X if L[3] else Viewport.MSAA_DISABLED; main.show_.stage_lights[0].shadow_enabled = L[4]; main.env.glow_enabled = L[5]; main.look.level(L[6], L[5]); resolution(); warm = 0.0; acc = 0.0; n = 0; slow = 0.0
func warm_up() -> void:                                              # draw every show once behind the title card: a browser prepares each material the first time it is drawn, and that would be a hitch in the middle of a walk
	if main.show_.lazy:                                                # in a browser the page itself is the title card (docs/hosted_index.html); each show is drawn once behind its own black card instead
		card.color.a = 1.0; await get_tree().process_frame; await get_tree().process_frame; ready_ = true; main.tour.opened = true; go_.visible = false; choice.visible = true; extra_.visible = true; main.show_.last = INF
		if main.web: main.web.gardenMark("ready")
		return
	var s: Show = main.show_; var t: Tour = main.tour; var cam: Camera3D = main.player.cam; var home := cam.transform; var f := cam.fov; s.running = false; s.last = INF; main.crowd.floor_(1.0); go_.text = "Getting the shows ready"
	await get_tree().process_frame; await get_tree().process_frame; var done := 0
	for q: Dictionary in t.stops:
		for u: float in [.15, .5, .8]:
			s.T = lerpf(q.a, q.b, u); s.apply(); cam.global_position = Vector3(0, 1.7, 6) if done == 0 else Vector3(0, 19, 41); cam.look_at(Vector3(0, 3, -14)); cam.fov = 72.0 if done == 0 else 105.0; await get_tree().process_frame; done += 1
		go_.text = "Getting the shows ready   %d%%" % int(done * 100.0 / (t.stops.size() * 3))
	cam.transform = home; cam.fov = f; main.crowd.floor_(Tour.FILL[t.fill][1]); s.T = 0.0; s.last = 1e9; s.apply(); s.running = true; ready_ = true; go_.visible = false; choice.visible = true; extra_.visible = true;; create_tween().tween_property(card, "color:a", .74, .8)
func _unhandled_key_input(e: InputEvent) -> void:
	if card.visible and ready_ and not live and e is InputEventKey and e.pressed and not e.echo and (e as InputEventKey).physical_keycode in [KEY_ENTER, KEY_SPACE]: get_viewport().set_input_as_handled(); begin(); return
	if not live or not (e is InputEventKey) or not e.pressed or e.echo: return
	match (e as InputEventKey).physical_keycode:
		KEY_F: meter.visible = not meter.visible
		KEY_Q: auto = false; set_level((level + 1) % LEVELS.size()); main.tour.say("picture: " + LEVELS[level][0])
# The web page plays a film of the first show the moment a button is pressed (docs/hosted_index.html), and the live room takes over with the show after it.
var want := ""; var prep := ""
func _page() -> void:
	var w := str(main.web.gardenWant)                                     # "walk:1995": the film being shown, so what comes next can be got ready
	if w != want: want = w; main.tour.deal(w.begins_with("shuffle"), w.get_slice(":", 1)); if w != "": var y: String = main.tour.stops[main.tour.order[1]].year; main.web.gardenSoon(y); _prepare(y)
	var p := str(main.web.gardenPick)                                     # the film is over (or there was none): go live
	if p != "": main.web.gardenPick = ""; RenderingServer.render_loop_enabled = true; begin(p); main.web.gardenHide()
func _prepare(year: String) -> void:                                     # build a show and draw it unseen, then stop drawing until it is wanted, so the page and its film run smoothly
	if prep == year: return
	prep = year; RenderingServer.render_loop_enabled = true; await main.bring(year); var S: Show = main.show_; var s0: Dictionary = main.tour.at_(year)
	for u: float in [.15, .5, .8]:
		if live or prep != year: return
		S.T = lerpf(s0.a, s0.b, u); S.last = INF; S.apply(); await get_tree().process_frame; await get_tree().process_frame
	if main.web and not live: RenderingServer.render_loop_enabled = false; main.web.gardenMark("next:" + year)
func _process(dt: float) -> void:
	if main.web and ready_ and not live: _page()
	if not live: return
	warm += dt
	if warm < 1.5: return
	acc += dt; n += 1; slow = maxf(slow, dt)
	if acc > 1.5:
		fps = n / acc; meter.text = "%d frames a second   slowest %d ms   picture: %s%s" % [roundi(fps), roundi(slow * 1000), LEVELS[level][0], "" if auto else " (chosen)"]; acc = 0.0; n = 0; slow = 0.0
		if auto and fps < 50.0 and level < LEVELS.size() - 1: set_level(level + (2 if fps < 28.0 else 1))
		if OS.has_feature("web"): JavaScriptBridge.eval("window.gardenStats={fps:%.1f,level:%d,t:%.1f}" % [fps, level, main.show_.T])
