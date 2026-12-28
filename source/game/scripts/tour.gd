class_name Tour extends CanvasLayer
## The walk-through. One production is in the room at a time; it plays, then the next year begins. Each show leads to the next by itself.
var main: Node; var show_: Show; var player: Player; var crowd: Crowd
var stops: Array[Dictionary] = []; var now := -1; var view := 0; var fill := 2; var veil := ColorRect.new(); var ps := ColorRect.new(); var cap := PanelContainer.new(); var words := VBoxContainer.new(); var board := CenterContainer.new(); var coach := PanelContainer.new(); var tip: Label; var step := 0; var pause_: Button; var next_: Button; var arrow := Control.new(); var where := Label.new(); var side := 1.0; var yaw0 := 0.0; var pos0 := Vector3.ZERO; var turned := 0.0; var walked := 0.0; var guided := true; var tips := 0.0; var since := 0.0; var opened := false; var opening := false; var skip := false; var big := Label.new(); var small := Label.new(); var roam: Button; var test := not OS.get_cmdline_user_args().is_empty(); var menu := PanelContainer.new(); var rows: Array[Button] = []; var note := Label.new(); var busy := false; var live := false; var tw: Tween
const FILL := [["open floor", 0.0], ["a few people", .38], ["full house", 1.0]]
const VIEWS := [["the floor", Vector3.ZERO, Vector3.ZERO], ["the stage", Vector3(0.6, 1.85, -18.2), Vector3(0, 6, 8)], ["the lower seats", Vector3(-22.5, 5.4, 3.0), Vector3(1, 4, -15)], ["the upper seats", Vector3(-34.0, 17.6, 20.0), Vector3(2, 5, -10)], ["the catwalk", Vector3(9.5, 18.9, 12.9), Vector3(-1, 3, -13)]]
func stop(year: String, title: String, line: String, a: float, b: float, from: Vector3, at: Vector3) -> void: stops.append({year = year, title = title, line = line, a = a, b = b, from = from, at = at})
func setup(m: Node) -> void:
	main = m; show_ = m.show_; player = m.player; crowd = m.crowd; layer = 2
	stop("2010", "The flying hot dog", "The band climbs into a giant hot dog and flies over the crowd, from the far end of the floor to the stage.", 0.0, Show.BACK, Vector3(-3.5, 0, 9), Vector3(9.5, 5.5, -7))
	stop("April 2022", "The ocean", "The New Year's shows were postponed to April that year. A whale and dolphins swim through the air above you.", Show.BACK + .1, Ocean.OVER + 3.8, Vector3(3, 0, 7), Vector3(0, 8, -4))
	stop("2012", "The golf carts", "The stage turns into a golf course, and golf carts race around the band while they play.", Golf.START + 1.2, Hourglass.START, Vector3(1, 0, -9.5), Vector3(0, 3.4, -20))
	stop("2015", "The hourglass", "The lights go out, and the band turns up behind you, inside a giant hourglass of light.", Hourglass.START, Petrichor.START, Vector3(-5.5, 0, 13.2), Vector3(0, 6.5, 25.6))
	stop("2016", "The flying umbrellas", "Dancers in masks let go of their umbrellas, and the umbrellas light up and dance in the air above a falling rain.", Petrichor.START, Gamehendge.START, Vector3(.6, 0, -9.0), Vector3(0, 4.2, -20))
	stop("2023", "Gamehendge", "Phish acts out its own fairy tale: lizards, an evil king called Wilson, and a famous bird that steals a book.", Gamehendge.START, Gamehendge.OVER, Vector3(.6, 0, -11.0), Vector3(-.4, 4.6, -19))
	stop("2017", "The ship", "A pirate ship is built around the band, and the glowing wristbands in the crowd become the sea.", Ship.DARK + 8.0, Show.COUNT, Vector3(1.5, 0, -2), Vector3(0, 8, -17))
	for x in show_.extra: stop(x.year, x.title, x.line, x.START + (3.0 if x.year == "2002" else 0.0), x.OVER, x.see_from, x.see_at)
	stop("Midnight", "Every year at once", "This one never happened. It is every midnight at once: ten, nine, eight...", Show.COUNT, Show.END - .2, Vector3(-3, 0, 11), Vector3(1, 10, -10))
	stops.sort_custom(func(p: Dictionary, q: Dictionary) -> bool: return key(p) < key(q))
	veil.color = Color(0, 0, 0, 0); veil.mouse_filter = Control.MOUSE_FILTER_IGNORE; veil.set_anchors_preset(Control.PRESET_FULL_RECT); add_child(veil)
	add_child(board); board.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT); board.mouse_filter = Control.MOUSE_FILTER_IGNORE; board.modulate.a = 0.0; var bv := VBoxContainer.new(); bv.add_theme_constant_override("separation", 14); board.add_child(bv); bv.mouse_filter = Control.MOUSE_FILTER_IGNORE
	for q: Array in [[24, Color(1, .80, .25)], [64, Color(1, .95, .86)], [27, Color(.90, .93, .96)]]: var l := main.hud_text("", q[0], q[1]) as Label; l.custom_minimum_size.x = 900; l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART; bv.add_child(l)
	wait_.text = "Bringing this one in"; wait_.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER; wait_.add_theme_font_size_override("font_size", 20); wait_.add_theme_color_override("font_color", Color(1, .80, .25)); wait_.visible = false; bv.add_child(wait_)
	add_child(cap); cap.add_theme_stylebox_override("panel", Hud.box(Color(.02, .03, .05, .80), 16)); cap.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_WIDE, Control.PRESET_MODE_MINSIZE, 14); cap.grow_vertical = Control.GROW_DIRECTION_BEGIN; cap.visible = false
	var ch := HBoxContainer.new(); ch.add_theme_constant_override("separation", 10); cap.add_child(ch); words.size_flags_horizontal = Control.SIZE_EXPAND_FILL; words.add_theme_constant_override("separation", 0); ch.add_child(words)
	for q: Array in [[15, Color(1, .80, .25)], [28, Color(1, .95, .86)], [18, Color(.88, .91, .95)]]: var l := Label.new(); l.add_theme_font_size_override("font_size", q[0]); l.add_theme_color_override("font_color", q[1]); l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART; words.add_child(l)
	ch.add_child(Hud.button("Back", 18, false, back)); pause_ = Hud.button("Pause", 18, false, pause); pause_.custom_minimum_size.x = 84; ch.add_child(pause_); roam = Hud.button("Walk around", 18, false, func() -> void: if not busy: walk(guided)); ch.add_child(roam); ch.add_child(Hud.button("Change seat", 18, false, view_)); ch.add_child(Hud.button("All shows", 18, false, func() -> void: open(true))); next_ = Hud.button("Next show", 24, true, next); ch.add_child(next_)
	add_child(coach); coach.add_theme_stylebox_override("panel", Hud.box(Color(1, .80, .25, .96), 16)); coach.set_anchors_and_offsets_preset(Control.PRESET_CENTER_TOP, Control.PRESET_MODE_MINSIZE, 26); coach.grow_horizontal = Control.GROW_DIRECTION_BOTH; coach.mouse_filter = Control.MOUSE_FILTER_IGNORE; coach.visible = false; tip = main.hud_text("", 25, Color(.08, .06, .03)); coach.add_child(tip)
	for l: Label in [big, small]: add_child(l); l.mouse_filter = Control.MOUSE_FILTER_IGNORE; l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER; l.add_theme_color_override("font_outline_color", Color(0, 0, 0, .8)); l.visible = false; l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART; l.grow_vertical = Control.GROW_DIRECTION_BEGIN
	big.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_WIDE, Control.PRESET_MODE_MINSIZE, 110); big.add_theme_font_size_override("font_size", 62); big.add_theme_constant_override("outline_size", 16); big.add_theme_color_override("font_color", Color(1, .95, .86)); small.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_WIDE, Control.PRESET_MODE_MINSIZE, 24); small.add_theme_font_size_override("font_size", 18); small.add_theme_constant_override("outline_size", 6); small.text = "Click to skip"
	add_child(arrow); arrow.mouse_filter = Control.MOUSE_FILTER_IGNORE; arrow.visible = false; arrow.draw.connect(func() -> void: arrow.draw_colored_polygon(PackedVector2Array([Vector2(side * 34, 0), Vector2(side * -14, -30), Vector2(side * -14, 30)]), Color(0, 0, 0, .7)); arrow.draw_colored_polygon(PackedVector2Array([Vector2(side * 27, 0), Vector2(side * -9, -22), Vector2(side * -9, 22)]), Color(1, .80, .25)))
	arrow.add_child(where)
	where.text = "The show is this way"; where.add_theme_font_size_override("font_size", 19); where.add_theme_color_override("font_outline_color", Color(0, 0, 0, .85)); where.add_theme_constant_override("outline_size", 8)
	add_child(note); note.set_anchors_and_offsets_preset(Control.PRESET_CENTER_TOP, Control.PRESET_MODE_MINSIZE, 100); note.grow_horizontal = Control.GROW_DIRECTION_BOTH; note.add_theme_font_size_override("font_size", 24); note.add_theme_color_override("font_shadow_color", Color(0, 0, 0, .8)); note.modulate.a = 0.0
	_menu(); _postscript(); crowd.floor_(FILL[fill][1])
func key(p: Dictionary) -> float: var y: String = p.year; return 9999.0 if y == "Midnight" else 0.0 if y == "The Garden" else y.right(4).to_float() + (-.5 if y.begins_with("April") else 0.0)
func _menu() -> void:
	var sb := StyleBoxFlat.new(); sb.bg_color = Color(.015, .02, .035, .86); sb.set_content_margin_all(22); menu.add_theme_stylebox_override("panel", sb); add_child(menu); menu.set_anchors_and_offsets_preset(Control.PRESET_LEFT_WIDE); menu.custom_minimum_size.x = 330; menu.visible = false
	var col := HBoxContainer.new(); col.add_theme_constant_override("separation", 34); menu.add_child(col); var v := VBoxContainer.new(); v.add_theme_constant_override("separation", -7); col.add_child(v)
	var top := HBoxContainer.new(); top.add_theme_constant_override("separation", 24); var th := Label.new(); th.text = "Pick a show"; th.add_theme_font_size_override("font_size", 26); top.add_child(th); top.add_child(Hud.button("Close", 16, false, func() -> void: open(false))); v.add_child(top)
	for q: Array in [["Start over, in order", false], ["Start over, years shuffled", true]]:
		var ob := Button.new(); ob.flat = true; ob.alignment = HORIZONTAL_ALIGNMENT_LEFT; ob.text = q[0]; ob.add_theme_font_size_override("font_size", 16); ob.add_theme_color_override("font_color", Color(1, .80, .25)); ob.focus_mode = Control.FOCUS_NONE; ob.pressed.connect(func() -> void: if not busy: open(false); deal(q[1]); go(order[0])); v.add_child(ob)
	for i in stops.size():
		var b := Button.new(); b.flat = true; b.alignment = HORIZONTAL_ALIGNMENT_LEFT; b.text = "%s   %s" % [stops[i].year, stops[i].title]; b.add_theme_font_size_override("font_size", 16); b.focus_mode = Control.FOCUS_NONE; b.pressed.connect(func() -> void: open(false); go(i)); v.add_child(b); rows.append(b)
	var h := Label.new(); h.text = "KEYBOARD, IF YOU LIKE\n\nN   next show\nB   back\nSpace   pause\nR   start this show again\nV   change view\nC   more or fewer people\nQ   picture quality\nF   frames a second\nTab   this list\nShift   walk faster"; h.add_theme_font_size_override("font_size", 14); h.add_theme_color_override("font_color", Color(.62, .68, .76)); col.add_child(h)
func _postscript() -> void:                                              # the last card
	add_child(ps); ps.color = Color(.01, .012, .02, .93); ps.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT); ps.visible = false; var c := CenterContainer.new(); ps.add_child(c); c.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT); var v := VBoxContainer.new(); v.add_theme_constant_override("separation", 26); c.add_child(v)
	for q: Array in [["That was all 18.", 34, Color(1, .95, .86)], ["An unofficial fan project. Phish and Madison Square Garden did not make it, endorse it or have any part in it.", 14, Color(.55, .60, .68)], ["Press any key", 14, Color(.55, .60, .68)]]:
		var l := Label.new(); l.text = q[0]; l.custom_minimum_size.x = 760; l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART; l.add_theme_font_size_override("font_size", q[1]); l.add_theme_color_override("font_color", q[2]); v.add_child(l)
var shown := 0
func postscript(on: bool) -> void: shown = Time.get_ticks_msec(); ps.visible = on; live = false if on else live; cap.visible = not on; show_.running = not on
func open(on: bool) -> void:
	menu.visible = on; cap.visible = not on; Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	for i in rows.size(): rows[i].add_theme_color_override("font_color", Color(1, .80, .25) if i == now else Color(.86, .88, .92))
func say(s: String) -> void: note.text = s; var t := create_tween(); t.tween_property(note, "modulate:a", 1.0, .2); t.tween_interval(1.8); t.tween_property(note, "modulate:a", 0.0, .8)
func when(s: Dictionary) -> String: return {"April 2022": "APRIL 22, 2022", "The Garden": "THE EMPTY ROOM", "Midnight": "THE FINALE"}.get(s.year, "NEW YEAR'S EVE " + s.year)
func minutes() -> int:
	var t := 0.0
	for i in range(1, stops.size()): t += stops[i].b - stops[i].a + 4.0
	return roundi(t / 60.0)
func caption() -> void:
	var s := stops[now]; var no := "SHOW %d OF %d   " % [order.find(now) + 1, stops.size() - 2] if now > 0 and now < stops.size() - 1 else ""; pause_.text = "Pause"; next_.text = "Finish" if now == stops.size() - 1 else "Next show"
	for v: Node in [words, board.get_child(0)]: (v.get_child(0) as Label).text = no + when(s); (v.get_child(1) as Label).text = s.title; (v.get_child(2) as Label).text = s.line
var order: Array = []                                                  # the shows still to be played, as places in the list; the finale is always last
func deal(shuffled: bool, first := "") -> void:
	order = range(1, stops.size() - 1); if shuffled: seed(int(Time.get_unix_time_from_system() * 1000.0)); order.shuffle()      # a browser otherwise deals the same order every visit
	order.append(stops.size() - 1)
	if first != "": var f := stops.find(at_(first)); order.erase(f); order.push_front(f)
func back() -> void: var i := order.find(now); go(order[i - 1] if i > 0 else 0)
func begin(shuffled := false, first := "", second := false) -> void:    # open on the first show; the empty Garden stays in the list. second: the first one was a film, go on to the next
	if not second: deal(shuffled, first)
	live = true; now = -1; busy = false; cap.visible = true; cap.modulate.a = 1.0; people_(); step = 0; turned = 0.0; walked = 0.0
	if test: set_(1); main.bring(stops[1].year)
	elif opened: veil.color.a = 1.0; go(order[1 if second else 0])
	else: _opening()
func set_(i: int) -> void:
	now = i; show_.T = stops[i].a + .02; show_.running = true; show_.last = stops[i].b; show_.hit = stops[i].a + Cuts.HIT[stops[i].year] if stops[i].year in Cuts.HIT and not test else 1e9; since = 0.0; place(0); if guided and not test: player.active = false
	caption()
var shown_ := false; var into := .02; var wait_ := Label.new()
func go(i: int) -> void:                                             # to black, a card that says what is coming, then the show
	if busy: return
	busy = true; cap.visible = test; i = posmod(i, stops.size()); main.ask(stops[i].year); var t := create_tween(); t.tween_property(veil, "color:a", 1.0, .45); await t.finished
	set_(i); show_.running = test; t = create_tween(); t.tween_property(board, "modulate:a", 1.0, .3); await t.finished; var t0 := Time.get_ticks_msec()
	if not show_.has(stops[i].year): await _bring(stops[i])
	var left := (.1 if test else 3.4) - (Time.get_ticks_msec() - t0) / 1000.0; if left > 0.0: await get_tree().create_timer(left).timeout
	if into > .02: show_.T = stops[i].a + into; into = .02
	t = create_tween(); t.tween_property(board, "modulate:a", 0.0, .3)
	t.tween_callback(func() -> void: show_.running = true); t.tween_property(veil, "color:a", 0.0, .9); t.tween_callback(func() -> void: busy = false; cap.visible = live; since = 0.0; yaw0 = player.yaw; pos0 = player.position)
	if main.web and not shown_: shown_ = true; t.tween_callback(func() -> void: main.web.gardenMark("show"))
	var k := order.find(i); if k >= 0 and k + 1 < order.size(): main.ask(stops[order[k + 1]].year)
func _bring(s: Dictionary) -> void:                                    # build it behind the card, and draw it a few times there: the first drawing of anything new is slow
	get_tree().create_timer(1.5).timeout.connect(func() -> void: wait_.visible = not show_.has(s.year)); await main.bring(s.year); wait_.visible = false
	for u: float in [.15, .5, .8]: show_.T = lerpf(s.a, s.b, u); await get_tree().process_frame; await get_tree().process_frame
	show_.T = s.a + .02
func pause() -> void:
	if busy: return
	show_.running = not show_.running; pause_.text = "Pause" if show_.running else "Play"; say("Playing" if show_.running else "Paused. You can still look and walk around.")
func view_() -> void:
	if busy: return
	if guided and not test: walk(true)
	place((view + 1) % VIEWS.size()); say("You are now " + ["on the floor, in the crowd", "on the stage, looking out", "in the lower seats", "in the upper seats", "up on the catwalk"][view])
func film_() -> void:                                                 # puts the film camera where this moment wants it
	var s := stops[now]; if not show_.has(s.year): return
	aim(Cuts.shot(s.year, show_.T - s.a, s.b - s.a, show_))
func aim(q: Array) -> void:
	var c: Vector3 = q[0]; player.position = Vector3(c.x, 0, c.z); player.cam.global_position = c; player.cam.look_at(q[1]); var z := get_viewport().get_visible_rect().size; player.cam.fov = q[2] if z.x >= z.y else minf(rad_to_deg(2.0 * atan(tan(deg_to_rad(q[2]) * .5) * 1.5)), 80.0); main.look.aim(c.distance_to(q[1]), clampf(1.0 * 50.0 / q[2], .5, 1.8)); RenderingServer.global_shader_parameter_set("player_pos", Vector3(c.x, 0.0 if c.y < 3.0 else -20.0, c.z))
func people_() -> void: crowd.floor_(1.0 if guided and not test else FILL[fill][1])      # the film has a packed floor; on foot it starts full too, and people step aside; C thins it out
func walk(on: bool) -> void:                                          # leave the film and stand on the floor yourself, or go back to it
	guided = not on; roam.text = "Back to the film" if on else "Walk around"; player.active = on; people_(); main.look.aim(6.0, 0.0); place(0); yaw0 = player.yaw; pos0 = player.position; turned = 0.0
	if on and step >= 3: say("You're on the floor. Drag to look, hold the up arrow key to walk.")
func at_(year: String) -> Dictionary:
	for q in stops: if q.year == year: return q
	return stops[0]
func _opening() -> void:                                              # half a minute's worth of evenings in ten seconds, before anything is asked of the visitor
	opened = true; opening = true; skip = false; busy = true; cap.visible = false; player.active = false; veil.color.a = 1.0; small.visible = true
	for q: Array in Cuts.OPEN:
		var s := at_(q[0]); show_.last = INF; show_.hit = 1e9; show_.running = true; show_.T = s.a + q[1]; big.text = q[8]; big.visible = true; var t := 0.0; var long := 2.5 if q == Cuts.OPEN[-1] or q == Cuts.OPEN[-2] else 1.9
		while t < long and not skip:
			aim(Cuts.pose(q.slice(2), t / long, show_, t)); var a := smoothstep(0.0, .16, t) * (1.0 - smoothstep(long - .14, long, t)); veil.color.a = 1.0 - a; big.modulate.a = a; await get_tree().process_frame; t += minf(get_process_delta_time(), .1)
		if skip: break
	veil.color.a = 1.0; big.visible = false; small.visible = false; opening = false; busy = false; if live: go(order[0])
func _coach() -> void:                                                # one line at a time, and each goes away by itself or when you have done it
	coach.visible = live and not busy and not test and not menu.visible and view == 0 and (tips < 12.0 if guided else step < 3); if not coach.visible: return
	var dt := get_process_delta_time()
	if guided: tips += dt; tip.text = "Sit back and watch. The camera follows the show." if tips < 6.0 else "Want to explore? Click Walk around, or just drag the picture."
	elif step == 0:
		tip.text = "You're on the floor now. Drag the picture to look around"; turned += absf(player.yaw - yaw0); yaw0 = player.yaw; if turned > .45: step = 1; pos0 = player.position
	elif step == 1:
		tip.text = "Good. Now hold the up arrow key (or W) to walk"; if player.position.distance_to(pos0) > 1.5: step = 2; walked = 0.0
	else:
		tip.text = "That's all there is to it. Click Back to the film whenever you like."; walked += dt; if walked > 6.0: step = 3
func _where() -> void:                                                # points back to the show when you have turned away from it
	var on := live and not busy and not guided and view == 0 and not menu.visible and not ps.visible and not test; if on: var d: Vector3 = stops[now].at - player.position; var a := wrapf(atan2(-d.x, -d.z) - player.yaw, -PI, PI); on = absf(a) > .95; side = -signf(a)
	arrow.visible = on; if not on: return
	var z := get_viewport().get_visible_rect().size; arrow.position = Vector2(z.x - 60 if side > 0 else 60.0, z.y * .45); where.position = Vector2(-where.size.x - 34 if side > 0 else 34.0, -14); arrow.queue_redraw()
func place(v: int) -> void:
	player.cam.position = Vector3(0, 1.68, 0); player.cam.fov = Player.FOV; view = v; var p: Vector3 = VIEWS[v][1]; var q: Vector3 = VIEWS[v][2]
	if v == 0: p = stops[now].from; q = stops[now].at
	player.zone = v; player.position = p; player.vel = Vector3.ZERO; var d := q - p - Vector3(0, 1.68, 0); player.face(atan2(-d.x, -d.z), atan2(d.y, Vector2(d.x, d.z).length()) * .9)
func _process(_dt: float) -> void:
	since += _dt; (words.get_child(2) as Label).visible = since < 11.0; _coach(); _where()
	if live and guided and not test and now >= 0 and not ps.visible and not opening: film_()
	elif main.hud.card.visible and main.hud.ready_ and not live and not test:                             # behind the title: the film, running on
		for q in stops: if show_.T >= q.a and show_.T < q.b and q.year in Cuts.V and show_.has(q.year): aim(Cuts.shot(q.year, show_.T - q.a, q.b - q.a, show_)); break
	if live and now >= 0 and not busy and show_.T >= stops[now].b - .1: next()
func next() -> void:
	if now == stops.size() - 1: postscript(true)
	else: go(order[order.find(now) + 1])                               # from the empty Garden this is the first show
func leave_note() -> void: postscript(false); main.hud.title()
func _unhandled_input(e: InputEvent) -> void:                           # take hold of the picture during the film and you are on the floor
	if live and guided and not busy and not test and not menu.visible and now >= 0 and (e is InputEventMouseMotion and e.button_mask & MOUSE_BUTTON_MASK_LEFT and e.screen_relative.length() > 1.5 or e is InputEventKey and e.pressed and (e as InputEventKey).physical_keycode in [KEY_UP, KEY_DOWN, KEY_LEFT, KEY_RIGHT, KEY_W, KEY_A, KEY_S, KEY_D]): walk(true)
func _input(e: InputEvent) -> void:
	if opening and (e is InputEventKey and e.pressed and not e.echo or e is InputEventMouseButton and e.pressed): skip = true; get_viewport().set_input_as_handled(); return
	if ps.visible and Time.get_ticks_msec() > shown + 1500 and (e is InputEventKey and e.pressed and not e.echo or e is InputEventMouseButton and e.pressed): get_viewport().set_input_as_handled(); leave_note()
func _unhandled_key_input(e: InputEvent) -> void:
	if not (e is InputEventKey) or not e.pressed or e.echo: return
	if not live: return
	match (e as InputEventKey).physical_keycode:
		KEY_N:
			next()
		KEY_B: back()
		KEY_R: go(now)
		KEY_TAB, KEY_M: open(not menu.visible)
		KEY_SPACE, KEY_P: pause()
		KEY_V: view_()
		KEY_C: fill = (fill + 1) % 3; people_(); say(FILL[fill][0])
