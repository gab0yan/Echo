class_name Hud
extends CanvasLayer

var level: Level
var root: Control
var _title: Label
var _life: Label
var _pips: HBoxContainer
var _toast: PanelContainer
var _toast_label: Label
var _flash: ColorRect
var _intro: Control
var _pause: Control
var _win: Control
var _keys: Control
var _toast_tween: Tween
var _flash_tween: Tween
var _status: Label
var _shown_echoes := 0
var _shown_lives := -1
var _par: Label


func setup(l: Level) -> void:
	level = l
	layer = 10
	process_mode = Node.PROCESS_MODE_ALWAYS
	root = Control.new()
	root.theme = Game.ui_theme
	root.set_anchors_preset(Control.PRESET_FULL_RECT)
	root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(root)
	_flash = ColorRect.new()
	_flash.set_anchors_preset(Control.PRESET_FULL_RECT)
	_flash.color = Color(1, 1, 1, 0)
	_flash.mouse_filter = Control.MOUSE_FILTER_IGNORE
	root.add_child(_flash)
	# On High the level's PostFX pass already grades the screen; the cheap overlay covers Low.
	var overlay := UiKit.overlay()
	overlay.visible = not Game.high_quality()
	root.add_child(overlay)
	_build_info_card()
	_build_pause_button()
	_build_key_hints()
	_touch_sync()
	Game.settings_changed.connect(func() -> void:
		overlay.visible = not Game.high_quality()
		if is_instance_valid(_keys) and not level.finished:
			_keys.visible = _want_keys()
		_touch_sync())
	_toast = PanelContainer.new()
	var tsb := UiKit.glass(UiKit.CYAN, 0.8, 26, "bottom", 2)
	tsb.content_margin_left = 26
	tsb.content_margin_right = 26
	tsb.content_margin_top = 8
	tsb.content_margin_bottom = 8
	_toast.add_theme_stylebox_override("panel", tsb)
	_toast.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_toast_label = UiKit.label("", 22, Color(0.75, 1.0, 1.0), Game.font_title)
	_toast_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_toast.add_child(_toast_label)
	var toast_holder := CenterContainer.new()
	toast_holder.set_anchors_preset(Control.PRESET_CENTER_TOP)
	toast_holder.offset_left = -500
	toast_holder.offset_right = 500
	toast_holder.offset_top = 96
	toast_holder.offset_bottom = 150
	toast_holder.mouse_filter = Control.MOUSE_FILTER_IGNORE
	toast_holder.add_child(_toast)
	root.add_child(toast_holder)
	_toast.modulate.a = 0.0
	refresh()


func _build_info_card() -> void:
	var card := PanelContainer.new()
	var sb := UiKit.glass(UiKit.CYAN, 0.62, 14, "left", 4)
	sb.content_margin_left = 20
	sb.content_margin_right = 22
	sb.content_margin_top = 12
	sb.content_margin_bottom = 14
	card.add_theme_stylebox_override("panel", sb)
	card.position = Vector2(22, 18)
	card.mouse_filter = Control.MOUSE_FILTER_IGNORE
	root.add_child(card)
	var box := VBoxContainer.new()
	box.add_theme_constant_override("separation", 4)
	box.mouse_filter = Control.MOUSE_FILTER_IGNORE
	card.add_child(box)
	var tags := HBoxContainer.new()
	tags.add_theme_constant_override("separation", 6)
	tags.mouse_filter = Control.MOUSE_FILTER_IGNORE
	box.add_child(tags)
	tags.add_child(UiKit.chip(_level_tag(), UiKit.CYAN, 13))
	if level.dark:
		tags.add_child(UiKit.chip("DARK", Color(0.7, 0.6, 1.0), 13))
	if level.coop:
		tags.add_child(UiKit.chip("CO-OP", Color(1.0, 0.65, 0.3), 13))
	_title = UiKit.label(String(level.data.name).to_upper(), 28, Color(1, 1, 1), Game.font_title)
	box.add_child(_title)
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 12)
	row.mouse_filter = Control.MOUSE_FILTER_IGNORE
	box.add_child(row)
	_life = UiKit.label("LIFE 1", 18, Color(1.0, 0.85, 0.6), Game.font_title)
	row.add_child(_life)
	_par = UiKit.label("PAR %d" % int(level.data.par), 14, Color(0.75, 0.85, 1.0, 0.65), Game.font_title)
	_par.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	row.add_child(_par)
	_pips = HBoxContainer.new()
	_pips.add_theme_constant_override("separation", 2)
	_pips.alignment = BoxContainer.ALIGNMENT_CENTER
	_pips.mouse_filter = Control.MOUSE_FILTER_IGNORE
	row.add_child(_pips)
	for i in level.max_echoes:
		_pips.add_child(UiKit.Pip.new())
	_status = UiKit.label("", 16, Color(1.0, 0.8, 0.55, 0.95), Game.font_title)
	_status.visible = level.coop
	box.add_child(_status)


func _build_pause_button() -> void:
	var pause_btn := Button.new()
	var pause_icon := TextureRect.new()
	pause_icon.texture = load("res://assets/icons/pause.png")
	pause_icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	pause_icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	pause_icon.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	pause_icon.offset_left = 15
	pause_icon.offset_top = 15
	pause_icon.offset_right = -15
	pause_icon.offset_bottom = -15
	pause_icon.mouse_filter = Control.MOUSE_FILTER_IGNORE
	pause_btn.add_child(pause_icon)
	for st in ["normal", "hover", "pressed", "focus"]:
		var sb := UiKit.glass(UiKit.CYAN, 0.5 if st == "normal" else 0.85, 28, "none", 1)
		if st == "hover" or st == "pressed":
			sb.border_color = Color(UiKit.CYAN, 0.9)
			sb.shadow_color = Color(UiKit.CYAN, 0.3)
		if st == "focus":
			sb.draw_center = false
			sb.border_color = Color(0, 0, 0, 0)
			sb.shadow_size = 0
		pause_btn.add_theme_stylebox_override(st, sb)
	pause_btn.custom_minimum_size = Vector2(56, 56)
	pause_btn.anchor_left = 1.0
	pause_btn.anchor_right = 1.0
	pause_btn.offset_left = -80
	pause_btn.offset_right = -24
	pause_btn.offset_top = 22
	pause_btn.offset_bottom = 78
	pause_btn.focus_mode = Control.FOCUS_NONE
	pause_btn.tooltip_text = "Pause"
	pause_btn.pressed.connect(toggle_pause)
	root.add_child(pause_btn)


func _build_key_hints() -> void:
	var holder := CenterContainer.new()
	holder.set_anchors_preset(Control.PRESET_CENTER_BOTTOM)
	holder.offset_left = -640
	holder.offset_right = 640
	holder.offset_top = -62
	holder.offset_bottom = -14
	holder.mouse_filter = Control.MOUSE_FILTER_IGNORE
	root.add_child(holder)
	var pill := PanelContainer.new()
	var sb := UiKit.glass(UiKit.CYAN, 0.45, 22, "none", 1)
	sb.border_color = Color(1, 1, 1, 0.08)
	sb.shadow_size = 0
	sb.content_margin_left = 18
	sb.content_margin_right = 18
	sb.content_margin_top = 6
	sb.content_margin_bottom = 6
	pill.add_theme_stylebox_override("panel", sb)
	pill.mouse_filter = Control.MOUSE_FILTER_IGNORE
	holder.add_child(pill)
	var pairs := [[["A", "D"], "move"], [["SPACE"], "jump"], [["Q"], "leave an echo"], [["R"], "clear echoes"]]
	if level.coop:
		pairs.append([[], "both of you must reach a beacon"])
	pill.add_child(UiKit.key_row(pairs))
	_keys = holder
	_keys.visible = _want_keys()


func _want_keys() -> bool:
	return bool(Game.settings.key_hints) and not Game.touch_enabled()


var _touch: TouchControls


func _touch_sync() -> void:
	var want := Game.touch_enabled()
	if want and _touch == null:
		_touch = TouchControls.new()
		add_child(_touch)
	elif not want and _touch:
		_touch.queue_free()
		_touch = null


func refresh() -> void:
	if not _life:
		return
	var lives := level.lives_used + 1
	_life.text = "LIFE %d" % lives
	if _shown_lives >= 0 and lives != _shown_lives:
		_pop(_life)
	_shown_lives = lives
	# Par turns red once this run can no longer get three stars.
	var over := lives > int(level.data.par)
	_par.add_theme_color_override("font_color", Color(1.0, 0.45, 0.45, 0.9) if over else Color(0.75, 0.85, 1.0, 0.65))
	var n := mini(level.echoes.size(), _pips.get_child_count())
	for i in _pips.get_child_count():
		var p := _pips.get_child(i) as UiKit.Pip
		p.filled = i < n
		if p.filled:
			p.col = level.echoes[i].tint
		p.queue_redraw()
	if n > _shown_echoes and n > 0:
		(_pips.get_child(n - 1) as UiKit.Pip).pulse = 1.0
	_shown_echoes = n


func _pop(c: Control, amount := 1.35) -> void:
	c.pivot_offset = c.size * 0.5
	c.scale = Vector2(amount, amount)
	c.create_tween().tween_property(c, "scale", Vector2.ONE, 0.35).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)


func toast(text: String) -> void:
	_toast_label.text = text
	if _toast_tween:
		_toast_tween.kill()
	_toast.modulate.a = 0.0
	_toast.position.y = -14.0
	_toast_tween = create_tween()
	_toast_tween.tween_property(_toast, "modulate:a", 1.0, 0.18)
	_toast_tween.parallel().tween_property(_toast, "position:y", 0.0, 0.25).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	_toast_tween.tween_interval(1.5)
	_toast_tween.tween_property(_toast, "modulate:a", 0.0, 0.45)


func flash(c: Color) -> void:
	if _flash_tween:
		_flash_tween.kill()
	_flash.color = c
	_flash_tween = create_tween()
	_flash_tween.tween_property(_flash, "color:a", 0.0, 0.45)


func show_intro() -> void:
	_intro = Control.new()
	_intro.set_anchors_preset(Control.PRESET_FULL_RECT)
	_intro.mouse_filter = Control.MOUSE_FILTER_IGNORE
	root.add_child(_intro)
	var shade := ColorRect.new()
	shade.color = Color(0.02, 0.01, 0.05, 0.45)
	shade.set_anchors_preset(Control.PRESET_FULL_RECT)
	shade.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_intro.add_child(shade)
	# Cinematic letterbox bars slide in from the top and bottom.
	var bars: Array[ColorRect] = []
	for top in [true, false]:
		var bar := ColorRect.new()
		bar.color = Color(0.0, 0.0, 0.02, 0.92)
		bar.mouse_filter = Control.MOUSE_FILTER_IGNORE
		bar.anchor_right = 1.0
		if not top:
			bar.anchor_top = 1.0
			bar.anchor_bottom = 1.0
		_intro.add_child(bar)
		bars.append(bar)
	var v := VBoxContainer.new()
	v.set_anchors_preset(Control.PRESET_CENTER)
	v.offset_left = -560
	v.offset_right = 560
	v.offset_top = -130
	v.offset_bottom = 130
	v.alignment = BoxContainer.ALIGNMENT_CENTER
	v.add_theme_constant_override("separation", 12)
	v.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_intro.add_child(v)
	var a := UiKit.label(_spaced(_level_tag()), 18, UiKit.CYAN, Game.font_title)
	a.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	v.add_child(a)
	var b := UiKit.label(String(level.data.name).to_upper(), 62, Color(1, 1, 1), Game.font_title)
	b.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	b.add_theme_constant_override("outline_size", 10)
	v.add_child(b)
	var line_box := CenterContainer.new()
	line_box.mouse_filter = Control.MOUSE_FILTER_IGNORE
	v.add_child(line_box)
	var line := UiKit.divider(UiKit.CYAN, 0.0)
	line_box.add_child(line)
	var c := UiKit.label(level.data.get("log", ""), 22, Color(0.9, 0.82, 1.0, 0.88), Game.font_body)
	c.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	c.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	v.add_child(c)
	var par_n := int(level.data.par)
	var par := UiKit.label("PAR  %d  %s" % [par_n, "LIFE" if par_n == 1 else "LIVES"], 16, Color(1.0, 0.85, 0.55, 0.85), Game.font_title)
	par.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	v.add_child(par)
	_intro.modulate.a = 0.0
	b.modulate.a = 0.0
	c.modulate.a = 0.0
	var t := create_tween()
	t.tween_property(_intro, "modulate:a", 1.0, 0.3)
	t.parallel().tween_method(func(h: float) -> void:
		bars[0].offset_bottom = h
		bars[1].offset_top = -h, 0.0, 64.0, 0.45).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	t.parallel().tween_property(line, "custom_minimum_size:x", 420.0, 0.6).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	t.parallel().tween_property(b, "modulate:a", 1.0, 0.45).set_delay(0.1)
	t.parallel().tween_property(c, "modulate:a", 1.0, 0.5).set_delay(0.35)
	t.tween_interval(2.0)
	t.tween_property(_intro, "modulate:a", 0.0, 0.7)
	t.tween_callback(_intro.queue_free)


func _spaced(s: String) -> String:
	return " ".join(s.split(""))


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("pause") and not (_win and _win.visible) and not root.get_children().any(func(c: Node) -> bool: return c is SettingsPanel):
		toggle_pause()
		get_viewport().set_input_as_handled()


func _level_tag() -> String:
	return ("CO-OP %d" if level.coop else "LEVEL %d") % (level.level_index + 1)


func set_status(t: String) -> void:
	if _status:
		_status.text = t


func toggle_pause() -> void:
	if level.finished:
		return
	if level.coop:
		_toggle_coop_pause()
		return
	var tree := get_tree()
	if tree.paused:
		tree.paused = false
		if _pause:
			_pause.queue_free()
			_pause = null
		return
	tree.paused = true
	Sfx.play("click", -6.0)
	_pause = _panel("PAUSED", "Subject 712 is waiting.")
	var box: VBoxContainer = _pause.get_meta("box")
	var resume := _button(box, "Resume", toggle_pause)
	_button(box, "Clear echoes", func() -> void:
		toggle_pause()
		level.full_restart())
	var settings_btn := _button(box, "Settings", func() -> void: pass)
	settings_btn.pressed.connect(func() -> void:
		var sp := SettingsPanel.new()
		root.add_child(sp)
		sp.closed.connect(func() -> void: settings_btn.grab_focus()))
	_button(box, "Levels", Game.go_level_select)
	_button(box, "Main menu", Game.go_menu)
	resume.call_deferred("grab_focus")


func _toggle_coop_pause() -> void:
	if _pause:
		_pause.queue_free()
		_pause = null
		return
	Sfx.play("click", -6.0)
	_pause = _panel("MENU", "The game keeps running for your partner.")
	var box: VBoxContainer = _pause.get_meta("box")
	var resume := _button(box, "Resume", _toggle_coop_pause)
	_button(box, "Clear echoes", func() -> void:
		_toggle_coop_pause()
		if level.net_role == "client":
			Net.request_reset()
		else:
			level.full_restart())
	var settings_btn := _button(box, "Settings", func() -> void: pass)
	settings_btn.pressed.connect(func() -> void:
		var sp := SettingsPanel.new()
		root.add_child(sp)
		sp.closed.connect(func() -> void: settings_btn.grab_focus()))
	_button(box, "Leave session" if Net.is_online else "Co-op menu", func() -> void:
		if Net.is_online:
			Net.request_leave()
		else:
			Game.go_coop_menu())
	resume.call_deferred("grab_focus")


func _panel(title: String, subtitle: String) -> Control:
	var wrap := Control.new()
	wrap.set_anchors_preset(Control.PRESET_FULL_RECT)
	root.add_child(wrap)
	var shade := ColorRect.new()
	shade.color = Color(0.02, 0.01, 0.06, 0.62)
	shade.set_anchors_preset(Control.PRESET_FULL_RECT)
	wrap.add_child(shade)
	var center := CenterContainer.new()
	center.set_anchors_preset(Control.PRESET_FULL_RECT)
	wrap.add_child(center)
	var panel := PanelContainer.new()
	panel.custom_minimum_size = Vector2(460, 0)
	center.add_child(panel)
	var box := VBoxContainer.new()
	box.add_theme_constant_override("separation", 12)
	panel.add_child(box)
	var t := UiKit.label(title, 42, Color(1, 1, 1), Game.font_title)
	t.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	box.add_child(t)
	var line_box := CenterContainer.new()
	box.add_child(line_box)
	line_box.add_child(UiKit.divider(UiKit.CYAN, 120.0))
	var s := UiKit.label(subtitle, 20, Color(0.8, 0.85, 1.0, 0.8), Game.font_body)
	s.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	s.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	box.add_child(s)
	wrap.set_meta("box", box)
	wrap.set_meta("panel", panel)
	shade.modulate.a = 0.0
	panel.modulate.a = 0.0
	panel.scale = Vector2(0.94, 0.94)
	panel.resized.connect(func() -> void: panel.pivot_offset = panel.size * 0.5)
	var tw := wrap.create_tween().set_parallel()
	tw.tween_property(shade, "modulate:a", 1.0, 0.2)
	tw.tween_property(panel, "scale", Vector2.ONE, 0.28).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	tw.tween_property(panel, "modulate:a", 1.0, 0.2)
	return wrap


func _button(box: Container, text: String, cb: Callable) -> Button:
	var b := Button.new()
	b.text = text
	b.custom_minimum_size = Vector2(0, 50)
	b.pressed.connect(func() -> void: Sfx.play("click", -4.0))
	b.pressed.connect(cb)
	b.focus_entered.connect(func() -> void: Sfx.play("hover", -14.0))
	b.mouse_entered.connect(func() -> void: b.grab_focus())
	box.add_child(b)
	return b


func show_win(stars: int, lives: int) -> void:
	var last := level.level_index >= Levels.count() - 1
	var par := int(level.data.par)
	_win = _panel("BEACON REACHED", _win_line(stars))
	var box: VBoxContainer = _win.get_meta("box")
	var star_row := HBoxContainer.new()
	star_row.alignment = BoxContainer.ALIGNMENT_CENTER
	star_row.add_theme_constant_override("separation", 16)
	box.add_child(star_row)
	box.move_child(star_row, 2)
	for i in 3:
		var s := StarIcon.new()
		s.custom_minimum_size = Vector2(62, 62)
		s.lit = i < stars
		star_row.add_child(s)
		s.pivot_offset = Vector2(31, 31)
		s.scale = Vector2.ZERO
		var tw := s.create_tween()
		tw.tween_interval(0.25 + i * 0.18)
		if s.lit:
			tw.tween_callback(func() -> void: Sfx.play("lock", -8.0, 1.0 + i * 0.15))
		tw.tween_property(s, "scale", Vector2.ONE * 1.15, 0.22).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
		tw.tween_property(s, "scale", Vector2.ONE, 0.12)
	var stats := HBoxContainer.new()
	stats.alignment = BoxContainer.ALIGNMENT_CENTER
	stats.add_theme_constant_override("separation", 10)
	box.add_child(stats)
	box.move_child(stats, 3)
	stats.add_child(UiKit.chip("LIVES USED  %d" % lives, Color(1.0, 0.8, 0.45) if lives <= par else Color(0.75, 0.8, 1.0), 15))
	stats.add_child(UiKit.chip("PAR  %d" % par, UiKit.CYAN, 15))
	var gap := Control.new()
	gap.custom_minimum_size = Vector2(0, 4)
	box.add_child(gap)
	if level.coop:
		_coop_win_buttons(box)
		return
	var first: Button
	if last:
		first = _button(box, "Epilogue", func() -> void: Game.change_scene("res://scenes/ending.tscn"))
	else:
		first = _button(box, "Next level", func() -> void: Game.play_level(level.level_index + 1))
	_button(box, "Retry", func() -> void: Game.play_level(level.level_index))
	_button(box, "Levels", Game.go_level_select)
	first.call_deferred("grab_focus")
	_keys.visible = false


func _coop_win_buttons(box: VBoxContainer) -> void:
	_keys.visible = false
	if _pause:
		_pause.queue_free()
		_pause = null
	var i := level.level_index
	if level.net_role == "client":
		var w := UiKit.label("Waiting for the host to choose what is next...", 18, Color(1.0, 0.85, 0.55), Game.font_body)
		w.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		box.add_child(w)
		_button(box, "Leave session", Net.request_leave).call_deferred("grab_focus")
		return
	var go := func(n: int) -> void:
		if Net.is_online:
			Net.start_level(n)
		else:
			Game.play_coop(n)
	var first: Button
	if i < Levels.coop_count() - 1:
		first = _button(box, "Next co-op level", func() -> void: go.call(i + 1))
		_button(box, "Retry", func() -> void: go.call(i))
	else:
		var fin := UiKit.label("You finished every co-op level together!", 18, Color(1.0, 0.85, 0.55), Game.font_body)
		fin.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		box.add_child(fin)
		first = _button(box, "Play again", func() -> void: go.call(0))
	_button(box, "Co-op menu", func() -> void: Game.go_coop_menu())
	first.call_deferred("grab_focus")


func _win_line(stars: int) -> String:
	match stars:
		3:
			return "Perfect. Not a single wasted life."
		2:
			return "Good. Can you do it with fewer echoes?"
	return "You made it. The Echo remembers."
