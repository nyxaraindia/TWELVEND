class_name HUD
extends CanvasLayer
## Every overlay in the game is built here in code: title, pause, journal,
## document reader with photo zoom, dialogue, chapter cards, fades, toasts and
## the small diegetic HUD. The rest of the game only talks to it through the
## methods at the bottom of this file.

signal begin_pressed
signal continue_pressed
signal resume_pressed
signal save_quit_pressed
signal title_pressed
signal journal_closed
signal document_closed
signal dialogue_advanced
signal dialogue_choice(index)
signal ending_closed
signal ui_state_changed(open)

const INK := Color(0.87, 0.81, 0.69)
const MUTED := Color(0.55, 0.51, 0.43)
const DIM := Color(0.36, 0.33, 0.28)
const ACCENT := Color(0.66, 0.19, 0.14)
const PANEL_BG := Color(0.045, 0.045, 0.052, 0.94)

var root: Control
var crosshair: ColorRect
var prompt_label: Label
var memory_label: Label
var objective_label: Label
var subtitle_label: Label
var toast_panel: PanelContainer
var toast_label: Label
var fade_rect: ColorRect
var chapter_root: Control
var chapter_title: Label
var chapter_sub: Label

var title_root: Control
var title_continue: Button
var pause_root: Control
var journal_root: Control
var journal_left: RichTextLabel
var journal_docs: VBoxContainer
var document_root: Control
var document_title: Label
var document_kind: Label
var document_body: RichTextLabel
var document_note: Label
var document_photo_wrap: Control
var document_photo: TextureRect
var document_zoom_label: Label
var dialogue_root: Control
var dialogue_speaker: Label
var dialogue_text: RichTextLabel
var dialogue_choices: VBoxContainer
var dialogue_hint: Label
var ending_root: Control
var ending_text: RichTextLabel

var _modal_open := false
var _current_doc := ""
var _zoom := 1.0
var _typing := false
var _type_accum := 0.0
var _dialogue_arm := 0.0
var _has_choices := false
var _has_next := true
var _toast_tween: Tween

func _ready() -> void:
	layer = 20
	root = Control.new()
	root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	# PASS, not IGNORE: in Godot MOUSE_FILTER_IGNORE on a Control also stops all
	# of its children from receiving mouse events, which made every HUD button
	# (Begin, Continue, pause, journal, dialogue choices) unclickable. A PASS
	# root lets those buttons work and still lets unhandled mouse motion reach
	# the player's first-person look.
	root.mouse_filter = Control.MOUSE_FILTER_PASS
	root.theme = _build_theme()
	add_child(root)
	_build_hud()
	_build_title()
	_build_pause()
	_build_journal()
	_build_document()
	_build_dialogue()
	_build_ending()
	_build_chapter()
	_build_fade()
	set_process(true)

# ------------------------------------------------------------------ theme
func _build_theme() -> Theme:
	var t := Theme.new()
	var f := SystemFont.new()
	f.font_names = PackedStringArray(["Georgia", "Times New Roman", "DejaVu Serif", "serif"])
	t.default_font = f
	t.default_font_size = 17
	var normal := StyleBoxFlat.new()
	normal.bg_color = Color(0.07, 0.07, 0.078, 0.86)
	normal.border_color = Color(0.30, 0.26, 0.20, 0.9)
	normal.set_border_width_all(1)
	normal.set_content_margin_all(10)
	var hover := normal.duplicate() as StyleBoxFlat
	hover.bg_color = Color(0.15, 0.12, 0.10, 0.95)
	hover.border_color = Color(0.58, 0.44, 0.30, 1.0)
	var pressed := normal.duplicate() as StyleBoxFlat
	pressed.bg_color = Color(0.22, 0.09, 0.07, 0.98)
	pressed.border_color = ACCENT
	var focus := normal.duplicate() as StyleBoxFlat
	focus.bg_color = Color(0.12, 0.10, 0.085, 0.95)
	focus.border_color = Color(0.72, 0.58, 0.38, 1.0)
	var panel := StyleBoxFlat.new()
	panel.bg_color = PANEL_BG
	panel.border_color = Color(0.26, 0.22, 0.18, 0.95)
	panel.set_border_width_all(1)
	panel.set_content_margin_all(18)
	for state in ["normal", "hover", "pressed", "focus", "disabled"]:
		t.set_stylebox(state, "Button", normal)
	t.set_stylebox("hover", "Button", hover)
	t.set_stylebox("pressed", "Button", pressed)
	t.set_stylebox("focus", "Button", focus)
	t.set_stylebox("panel", "Panel", panel)
	t.set_stylebox("panel", "PanelContainer", panel)
	t.set_color("font_color", "Button", INK)
	t.set_color("font_hover_color", "Button", Color(0.98, 0.92, 0.78))
	t.set_color("font_pressed_color", "Button", Color(1.0, 0.86, 0.66))
	t.set_color("font_focus_color", "Button", INK)
	t.set_color("font_color", "Label", INK)
	t.set_color("default_color", "RichTextLabel", INK)
	return t

func _label(text: String, size := 17, color := INK) -> Label:
	var l := Label.new()
	l.text = text
	l.add_theme_font_size_override("font_size", size)
	l.add_theme_color_override("font_color", color)
	l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return l

func _button(text: String, min_width := 230.0) -> Button:
	var b := Button.new()
	b.text = text
	b.custom_minimum_size = Vector2(min_width, 38)
	b.focus_mode = Control.FOCUS_ALL
	return b

func _rich(size := 17, color := INK) -> RichTextLabel:
	var r := RichTextLabel.new()
	r.bbcode_enabled = true
	r.fit_content = false
	r.scroll_active = true
	r.custom_minimum_size = Vector2(0, 120)
	r.add_theme_font_size_override("normal_font_size", size)
	r.add_theme_font_size_override("bold_font_size", size)
	r.add_theme_font_size_override("italics_font_size", size)
	r.add_theme_color_override("default_color", color)
	r.selection_enabled = false
	return r

func _dim_background(alpha := 0.82) -> ColorRect:
	var c := ColorRect.new()
	c.color = Color(0.008, 0.009, 0.012, alpha)
	c.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	c.mouse_filter = Control.MOUSE_FILTER_STOP
	return c

func _center_panel(w: float, h: float) -> PanelContainer:
	var p := PanelContainer.new()
	p.custom_minimum_size = Vector2(w, h)
	p.set_anchors_preset(Control.PRESET_CENTER)
	p.offset_left = -w * 0.5
	p.offset_right = w * 0.5
	p.offset_top = -h * 0.5
	p.offset_bottom = h * 0.5
	return p

# ------------------------------------------------------------------ HUD
func _build_hud() -> void:
	crosshair = ColorRect.new()
	crosshair.color = Color(0.85, 0.8, 0.7, 0.42)
	crosshair.size = Vector2(3, 3)
	crosshair.set_anchors_preset(Control.PRESET_CENTER)
	crosshair.offset_left = -1.5
	crosshair.offset_top = -1.5
	crosshair.offset_right = 1.5
	crosshair.offset_bottom = 1.5
	crosshair.mouse_filter = Control.MOUSE_FILTER_IGNORE
	root.add_child(crosshair)

	prompt_label = _label("", 17, Color(0.92, 0.86, 0.72))
	prompt_label.set_anchors_preset(Control.PRESET_CENTER_BOTTOM)
	prompt_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	prompt_label.offset_left = -320
	prompt_label.offset_right = 320
	prompt_label.offset_top = -132
	prompt_label.offset_bottom = -100
	root.add_child(prompt_label)

	memory_label = _label("MEMORIES  0 / 12", 14, MUTED)
	memory_label.set_anchors_preset(Control.PRESET_TOP_RIGHT)
	memory_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	memory_label.offset_left = -300
	memory_label.offset_right = -34
	memory_label.offset_top = 28
	memory_label.offset_bottom = 54
	root.add_child(memory_label)

	objective_label = _label("", 14, MUTED)
	objective_label.set_anchors_preset(Control.PRESET_TOP_LEFT)
	objective_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	objective_label.offset_left = 34
	objective_label.offset_right = 460
	objective_label.offset_top = 28
	objective_label.offset_bottom = 86
	root.add_child(objective_label)

	subtitle_label = _label("", 16, Color(0.80, 0.74, 0.62))
	subtitle_label.set_anchors_preset(Control.PRESET_CENTER_BOTTOM)
	subtitle_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	subtitle_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	subtitle_label.offset_left = -440
	subtitle_label.offset_right = 440
	subtitle_label.offset_top = -84
	subtitle_label.offset_bottom = -46
	subtitle_label.modulate.a = 0.0
	root.add_child(subtitle_label)

	toast_panel = PanelContainer.new()
	toast_panel.set_anchors_preset(Control.PRESET_CENTER_BOTTOM)
	toast_panel.offset_left = -260
	toast_panel.offset_right = 260
	toast_panel.offset_top = -190
	toast_panel.offset_bottom = -146
	toast_panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	toast_panel.modulate.a = 0.0
	toast_label = _label("", 16, Color(0.92, 0.86, 0.72))
	toast_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	toast_panel.add_child(toast_label)
	root.add_child(toast_panel)

# ------------------------------------------------------------------ title
func _build_title() -> void:
	title_root = Control.new()
	title_root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	title_root.mouse_filter = Control.MOUSE_FILTER_STOP
	title_root.z_index = 30
	title_root.visible = false
	root.add_child(title_root)
	title_root.add_child(_dim_background(1.0))

	var box := VBoxContainer.new()
	box.set_anchors_preset(Control.PRESET_CENTER_LEFT)
	box.offset_left = 96
	box.offset_right = 640
	box.offset_top = -250
	box.offset_bottom = 250
	box.add_theme_constant_override("separation", 12)
	title_root.add_child(box)

	var over := _label("A KERALA THARAVADU REMEMBERS", 13, MUTED)
	box.add_child(over)
	var title := _label("TWELVEND", 86, Color(0.91, 0.86, 0.74))
	title.add_theme_constant_override("outline_size", 0)
	box.add_child(title)
	var sub := _label("The Thirteenth Room", 26, Color(0.66, 0.47, 0.36))
	box.add_child(sub)
	var line := ColorRect.new()
	line.color = Color(0.55, 0.18, 0.13, 1.0)
	line.custom_minimum_size = Vector2(260, 2)
	box.add_child(line)
	var spacer := Control.new()
	spacer.custom_minimum_size = Vector2(0, 28)
	box.add_child(spacer)

	var begin := _button("Begin", 260)
	begin.pressed.connect(func(): begin_pressed.emit())
	box.add_child(begin)
	title_continue = _button("Continue", 260)
	title_continue.pressed.connect(func(): continue_pressed.emit())
	box.add_child(title_continue)
	var quit := _button("Leave", 260)
	quit.pressed.connect(func(): get_tree().quit())
	box.add_child(quit)
	begin.grab_focus()
	title_root.set_meta("first_button", begin)

	var foot := _label("WASD move   ·   E interact   ·   F lantern   ·   J journal   ·   Esc pause", 13, DIM)
	foot.set_anchors_preset(Control.PRESET_BOTTOM_LEFT)
	foot.offset_left = 96
	foot.offset_right = 900
	foot.offset_top = -70
	foot.offset_bottom = -40
	title_root.add_child(foot)

# ------------------------------------------------------------------ pause
func _build_pause() -> void:
	pause_root = Control.new()
	pause_root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	pause_root.mouse_filter = Control.MOUSE_FILTER_STOP
	pause_root.z_index = 25
	pause_root.visible = false
	root.add_child(pause_root)
	pause_root.add_child(_dim_background(0.72))

	var panel := _center_panel(360, 360)
	pause_root.add_child(panel)
	var box := VBoxContainer.new()
	box.add_theme_constant_override("separation", 12)
	panel.add_child(box)
	box.add_child(_label("PAUSED", 30, INK))
	box.add_child(_label("The house waits.", 15, MUTED))
	var spacer := Control.new()
	spacer.custom_minimum_size = Vector2(0, 16)
	box.add_child(spacer)
	var resume := _button("Resume", 320)
	resume.pressed.connect(func(): resume_pressed.emit())
	box.add_child(resume)
	var journal := _button("Journal", 320)
	journal.pressed.connect(func():
		hide_pause()
		show_journal()
	)
	box.add_child(journal)
	var save := _button("Save and leave", 320)
	save.pressed.connect(func(): save_quit_pressed.emit())
	box.add_child(save)
	var title := _button("Return to title", 320)
	title.pressed.connect(func(): title_pressed.emit())
	box.add_child(title)
	resume.grab_focus()

# ------------------------------------------------------------------ journal
func _build_journal() -> void:
	journal_root = Control.new()
	journal_root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	journal_root.mouse_filter = Control.MOUSE_FILTER_STOP
	journal_root.z_index = 24
	journal_root.visible = false
	root.add_child(journal_root)
	journal_root.add_child(_dim_background(0.80))

	var panel := _center_panel(980, 640)
	journal_root.add_child(panel)
	var outer := VBoxContainer.new()
	outer.add_theme_constant_override("separation", 12)
	panel.add_child(outer)

	var head := HBoxContainer.new()
	head.add_theme_constant_override("separation", 12)
	outer.add_child(head)
	head.add_child(_label("JOURNAL", 30, INK))
	var spacer := Control.new()
	spacer.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	head.add_child(spacer)
	var close := _button("Close", 110)
	close.pressed.connect(hide_journal)
	head.add_child(close)

	var columns := HBoxContainer.new()
	columns.add_theme_constant_override("separation", 22)
	columns.size_flags_vertical = Control.SIZE_EXPAND_FILL
	outer.add_child(columns)

	journal_left = _rich(16, INK)
	journal_left.custom_minimum_size = Vector2(560, 480)
	journal_left.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	columns.add_child(journal_left)

	var right := VBoxContainer.new()
	right.custom_minimum_size = Vector2(320, 480)
	right.add_theme_constant_override("separation", 8)
	columns.add_child(right)
	right.add_child(_label("DOCUMENTS", 14, MUTED))
	var scroll := ScrollContainer.new()
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	right.add_child(scroll)
	journal_docs = VBoxContainer.new()
	journal_docs.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	journal_docs.add_theme_constant_override("separation", 4)
	scroll.add_child(journal_docs)

	var foot := _label("Memory is not proof. Read what the house kept.", 13, DIM)
	outer.add_child(foot)

# ------------------------------------------------------------------ document
func _build_document() -> void:
	document_root = Control.new()
	document_root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	document_root.mouse_filter = Control.MOUSE_FILTER_STOP
	document_root.z_index = 26
	document_root.visible = false
	root.add_child(document_root)
	document_root.add_child(_dim_background(0.86))

	var panel := _center_panel(920, 660)
	document_root.add_child(panel)
	var outer := VBoxContainer.new()
	outer.add_theme_constant_override("separation", 9)
	panel.add_child(outer)

	var head := HBoxContainer.new()
	head.add_theme_constant_override("separation", 14)
	outer.add_child(head)
	document_title = _label("", 26, INK)
	document_title.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	head.add_child(document_title)
	document_kind = _label("", 12, MUTED)
	head.add_child(document_kind)
	var close := _button("Close", 100)
	close.pressed.connect(close_document)
	head.add_child(close)

	document_photo_wrap = Control.new()
	document_photo_wrap.clip_contents = true
	document_photo_wrap.custom_minimum_size = Vector2(0, 250)
	document_photo_wrap.mouse_filter = Control.MOUSE_FILTER_IGNORE
	outer.add_child(document_photo_wrap)
	document_photo = TextureRect.new()
	document_photo.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	document_photo.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	document_photo.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	document_photo.mouse_filter = Control.MOUSE_FILTER_IGNORE
	document_photo.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	document_photo_wrap.add_child(document_photo)

	document_body = _rich(17, INK)
	document_body.size_flags_vertical = Control.SIZE_EXPAND_FILL
	document_body.custom_minimum_size = Vector2(0, 190)
	outer.add_child(document_body)

	document_note = _label("", 14, Color(0.66, 0.59, 0.48))
	document_note.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	document_note.custom_minimum_size = Vector2(0, 36)
	outer.add_child(document_note)

	var foot := HBoxContainer.new()
	foot.add_theme_constant_override("separation", 10)
	outer.add_child(foot)
	document_zoom_label = _label("", 12, DIM)
	document_zoom_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	foot.add_child(document_zoom_label)
	var zoom_out := _button("−", 46)
	zoom_out.pressed.connect(func(): _set_zoom(_zoom - 0.35))
	foot.add_child(zoom_out)
	var zoom_in := _button("+", 46)
	zoom_in.pressed.connect(func(): _set_zoom(_zoom + 0.35))
	foot.add_child(zoom_in)

# ------------------------------------------------------------------ dialogue
func _build_dialogue() -> void:
	dialogue_root = Control.new()
	dialogue_root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	dialogue_root.mouse_filter = Control.MOUSE_FILTER_STOP
	dialogue_root.z_index = 27
	dialogue_root.visible = false
	root.add_child(dialogue_root)
	dialogue_root.add_child(_dim_background(0.30))

	var panel := PanelContainer.new()
	panel.set_anchors_preset(Control.PRESET_CENTER_BOTTOM)
	panel.offset_left = -470
	panel.offset_right = 470
	panel.offset_top = -330
	panel.offset_bottom = -36
	dialogue_root.add_child(panel)
	var outer := VBoxContainer.new()
	outer.add_theme_constant_override("separation", 8)
	panel.add_child(outer)
	dialogue_speaker = _label("", 20, Color(0.78, 0.38, 0.28))
	outer.add_child(dialogue_speaker)
	dialogue_text = _rich(18, INK)
	dialogue_text.custom_minimum_size = Vector2(0, 120)
	dialogue_text.size_flags_vertical = Control.SIZE_EXPAND_FILL
	outer.add_child(dialogue_text)
	dialogue_choices = VBoxContainer.new()
	dialogue_choices.add_theme_constant_override("separation", 5)
	outer.add_child(dialogue_choices)
	dialogue_hint = _label("", 12, DIM)
	dialogue_hint.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	outer.add_child(dialogue_hint)
	dialogue_root.gui_input.connect(_on_dialogue_gui_input)

# ------------------------------------------------------------------ ending
func _build_ending() -> void:
	ending_root = Control.new()
	ending_root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	ending_root.mouse_filter = Control.MOUSE_FILTER_STOP
	ending_root.z_index = 40
	ending_root.visible = false
	root.add_child(ending_root)
	var bg := ColorRect.new()
	bg.color = Color(0.006, 0.007, 0.009, 1.0)
	bg.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	ending_root.add_child(bg)
	var box := VBoxContainer.new()
	box.set_anchors_preset(Control.PRESET_CENTER)
	box.offset_left = -400
	box.offset_right = 400
	box.offset_top = -240
	box.offset_bottom = 240
	box.add_theme_constant_override("separation", 18)
	ending_root.add_child(box)
	var title := _label("TWELVEND", 44, Color(0.86, 0.80, 0.68))
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	box.add_child(title)
	ending_text = _rich(19, Color(0.78, 0.73, 0.63))
	ending_text.custom_minimum_size = Vector2(760, 280)
	ending_text.size_flags_vertical = Control.SIZE_EXPAND_FILL
	ending_text.scroll_active = false
	box.add_child(ending_text)
	var close := _button("Let the rain close over it", 300)
	close.pressed.connect(func(): ending_closed.emit())
	box.add_child(close)
	close.grab_focus()

# ------------------------------------------------------------------ chapter / fade
func _build_chapter() -> void:
	chapter_root = Control.new()
	chapter_root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	chapter_root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	chapter_root.z_index = 15
	chapter_root.modulate.a = 0.0
	root.add_child(chapter_root)
	var box := VBoxContainer.new()
	box.set_anchors_preset(Control.PRESET_CENTER)
	box.offset_left = -400
	box.offset_right = 400
	box.offset_top = -80
	box.offset_bottom = 80
	chapter_root.add_child(box)
	chapter_title = _label("", 38, Color(0.90, 0.85, 0.73))
	chapter_title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	box.add_child(chapter_title)
	chapter_sub = _label("", 17, MUTED)
	chapter_sub.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	box.add_child(chapter_sub)

func _build_fade() -> void:
	fade_rect = ColorRect.new()
	fade_rect.color = Color(0.004, 0.005, 0.007, 0.0)
	fade_rect.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	fade_rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	fade_rect.z_index = 60
	root.add_child(fade_rect)

# ------------------------------------------------------------------ runtime
func _process(delta: float) -> void:
	if _dialogue_arm > 0.0:
		_dialogue_arm -= delta
	if not _typing:
		return
	_type_accum += delta * 46.0
	if _type_accum >= 1.0:
		var add := int(_type_accum)
		_type_accum -= float(add)
		dialogue_text.visible_characters += add
		if dialogue_text.visible_characters >= dialogue_text.get_total_character_count():
			_finish_typing()

func _unhandled_input(event: InputEvent) -> void:
	if dialogue_root.visible:
		if event is InputEventKey and event.pressed and not event.echo:
			var kc: int = event.keycode
			if kc >= KEY_1 and kc <= KEY_9 and _has_choices and not _typing:
				var idx := kc - KEY_1
				if idx < dialogue_choices.get_child_count():
					choose_dialogue(idx)
				get_viewport().set_input_as_handled()
				return
			if kc == KEY_SPACE or kc == KEY_ENTER or kc == KEY_KP_ENTER or event.is_action_pressed("interact"):
				_advance_dialogue()
				get_viewport().set_input_as_handled()
				return
		elif event.is_action_pressed("interact") or event.is_action_pressed("ui_accept"):
			_advance_dialogue()
			get_viewport().set_input_as_handled()
		return

	if document_root.visible:
		if event.is_action_pressed("pause") or event.is_action_pressed("interact") or event.is_action_pressed("ui_cancel"):
			close_document()
			get_viewport().set_input_as_handled()
		elif event is InputEventMouseButton and event.pressed:
			if event.button_index == MOUSE_BUTTON_WHEEL_UP:
				_set_zoom(_zoom + 0.18)
			elif event.button_index == MOUSE_BUTTON_WHEEL_DOWN:
				_set_zoom(_zoom - 0.18)
		elif event is InputEventKey and event.pressed and not event.echo:
			if event.keycode == KEY_EQUAL or event.keycode == KEY_PLUS or event.keycode == KEY_KP_ADD:
				_set_zoom(_zoom + 0.25)
			elif event.keycode == KEY_MINUS or event.keycode == KEY_KP_SUBTRACT:
				_set_zoom(_zoom - 0.25)
		return

	if journal_root.visible:
		if event.is_action_pressed("journal") or event.is_action_pressed("pause") or event.is_action_pressed("ui_cancel"):
			hide_journal()
			get_viewport().set_input_as_handled()
		return

	if pause_root.visible:
		if event.is_action_pressed("pause") or event.is_action_pressed("ui_cancel"):
			hide_pause()
			resume_pressed.emit()
			get_viewport().set_input_as_handled()
		return

# ------------------------------------------------------------------ public HUD
func set_prompt(text: String) -> void:
	prompt_label.text = text
	prompt_label.visible = text != "" and not _modal_open

func toast(text: String) -> void:
	toast_label.text = text
	if _toast_tween != null and _toast_tween.is_valid():
		_toast_tween.kill()
	toast_panel.modulate.a = 1.0
	_toast_tween = create_tween()
	_toast_tween.tween_interval(2.2)
	_toast_tween.tween_property(toast_panel, "modulate:a", 0.0, 0.9)

func subtitle(text: String, seconds := 4.0) -> void:
	subtitle_label.text = text
	var tw := create_tween()
	tw.tween_property(subtitle_label, "modulate:a", 1.0, 0.5)
	tw.tween_interval(seconds)
	tw.tween_property(subtitle_label, "modulate:a", 0.0, 1.0)

func set_memory(count: int) -> void:
	memory_label.text = "MEMORIES  %d / %d" % [count, GameState.TOTAL_MEMORIES]

func set_objective(text: String) -> void:
	objective_label.text = text

func show_chapter_card(title: String, sub: String) -> void:
	chapter_title.text = title
	chapter_sub.text = sub
	chapter_root.modulate.a = 0.0
	var tw := create_tween()
	tw.tween_property(chapter_root, "modulate:a", 1.0, 1.0)
	tw.tween_interval(2.6)
	tw.tween_property(chapter_root, "modulate:a", 0.0, 1.4)

func fade_to_black(time := 0.6) -> void:
	var tw := create_tween()
	tw.tween_property(fade_rect, "color:a", 1.0, maxf(0.05, time))
	await tw.finished

func fade_from_black(time := 0.8) -> void:
	var tw := create_tween()
	tw.tween_property(fade_rect, "color:a", 0.0, maxf(0.05, time))
	await tw.finished

func set_hud_visible(on: bool) -> void:
	crosshair.visible = on
	memory_label.visible = on
	objective_label.visible = on

# ------------------------------------------------------------------ title / pause / journal
func show_title(has_save: bool) -> void:
	title_root.visible = true
	title_continue.disabled = not has_save
	set_hud_visible(false)
	_refresh_modal()
	var first: Button = title_root.get_meta("first_button")
	if first != null:
		first.grab_focus()

func hide_title() -> void:
	title_root.visible = false
	set_hud_visible(true)
	_refresh_modal()

func show_pause() -> void:
	pause_root.visible = true
	_refresh_modal()

func hide_pause() -> void:
	pause_root.visible = false
	_refresh_modal()

func show_journal() -> void:
	_fill_journal()
	journal_root.visible = true
	_refresh_modal()

func hide_journal() -> void:
	journal_root.visible = false
	_refresh_modal()
	journal_closed.emit()

func toggle_journal() -> void:
	if journal_root.visible:
		hide_journal()
	else:
		show_journal()

func _fill_journal() -> void:
	var s := "[b]%s[/b]\n\n" % GameState.objective
	s += "[color=#8d816c]MEMORY %d OF %d[/color]\n" % [GameState.memory_count(), GameState.TOTAL_MEMORIES]
	if GameState.clues.is_empty():
		s += "[i]Nothing yet. The house is still deciding what to show you.[/i]\n"
	else:
		for cid in GameState.clues:
			var doc_id := Narrative.clue_doc(cid)
			s += "· [b]%s[/b]  [color=#8d816c]%s[/color]\n" % [Narrative.clue_title(cid), Narrative.doc_title(doc_id)]
	s += "\n[color=#8d816c]CARRIED[/color]\n"
	if GameState.items.is_empty():
		s += "[i]Your pockets are empty except for the lantern.[/i]\n"
	else:
		for iid in GameState.items:
			s += "· %s — [i]%s[/i]\n" % [Narrative.item_name(iid), Narrative.item_desc(iid)]
	s += "\n[color=#8d816c]ROOMS ENTERED  %d / 12[/color]\n" % GameState.visited.size()
	journal_left.text = s

	for c in journal_docs.get_children():
		c.queue_free()
	if GameState.documents.is_empty():
		var empty := _label("No pages yet.", 14, DIM)
		journal_docs.add_child(empty)
	else:
		for doc_id in GameState.documents:
			var b := _button(Narrative.doc_title(doc_id), 300)
			b.alignment = HORIZONTAL_ALIGNMENT_LEFT
			b.add_theme_font_size_override("font_size", 15)
			b.pressed.connect(func(): open_document(doc_id))
			journal_docs.add_child(b)

# ------------------------------------------------------------------ document
func open_document(doc_id: String) -> void:
	var d: Dictionary = Narrative.doc(doc_id)
	if d.is_empty():
		return
	_current_doc = doc_id
	document_title.text = str(d.get("title", "Untitled"))
	document_kind.text = str(d.get("kind", "")).to_upper()
	document_body.text = Narrative.doc_body(doc_id)
	document_note.text = Narrative.doc_note(doc_id)
	var img := Narrative.doc_image(doc_id)
	if img != "" and ResourceLoader.exists(img):
		document_photo.texture = load(img) as Texture2D
		document_photo_wrap.visible = true
		document_zoom_label.text = "Scroll or + / − to inspect.  " + str(d.get("kind", "")).to_upper()
		_zoom = 1.0
		_apply_zoom()
	else:
		document_photo_wrap.visible = false
		document_photo.texture = null
		document_zoom_label.text = ""
	document_root.visible = true
	_refresh_modal()

func close_document() -> void:
	document_root.visible = false
	_refresh_modal()
	document_closed.emit()

func _set_zoom(z: float) -> void:
	_zoom = clampf(z, 1.0, 3.2)
	_apply_zoom()

func _apply_zoom() -> void:
	document_photo.pivot_offset = document_photo.size * 0.5
	document_photo.scale = Vector2(_zoom, _zoom)
	document_zoom_label.text = "Zoom %.1fx" % _zoom

# ------------------------------------------------------------------ dialogue
func show_dialogue(speaker: String, text: String, choices: Array, has_next: bool) -> void:
	dialogue_speaker.text = speaker
	dialogue_text.text = text
	dialogue_text.visible_characters = 0
	_type_accum = 0.0
	_typing = true
	_has_next = has_next
	_has_choices = not choices.is_empty()
	dialogue_hint.text = ""
	_show_choices(choices)
	dialogue_choices.visible = false
	dialogue_root.visible = true
	_dialogue_arm = 0.22
	_refresh_modal()

func _clear_choices() -> void:
	for c in dialogue_choices.get_children():
		c.queue_free()

func _finish_typing() -> void:
	_typing = false
	dialogue_text.visible_characters = -1
	dialogue_choices.visible = _has_choices
	if _has_choices:
		dialogue_hint.text = "1–%d or arrow keys to choose" % min(9, dialogue_choices.get_child_count())
		if dialogue_choices.get_child_count() > 0:
			(dialogue_choices.get_child(0) as Button).grab_focus()
	else:
		dialogue_hint.text = "[E] continue" if _has_next else "[E] close"

func _show_choices(choices: Array) -> void:
	_clear_choices()
	for i in range(choices.size()):
		var c: Dictionary = choices[i]
		var b := _button(str(c.get("text", "...")), 840)
		b.alignment = HORIZONTAL_ALIGNMENT_LEFT
		b.add_theme_font_size_override("font_size", 16)
		b.pressed.connect(func(): choose_dialogue(i))
		dialogue_choices.add_child(b)
	if dialogue_choices.get_child_count() > 0:
		pass

func _advance_dialogue() -> void:
	if _dialogue_arm > 0.0:
		return
	if _typing:
		_finish_typing()
		return
	if _has_choices:
		return
	dialogue_advanced.emit()

func choose_dialogue(index: int) -> void:
	if not dialogue_root.visible:
		return
	dialogue_choice.emit(index)

func close_dialogue() -> void:
	dialogue_root.visible = false
	_typing = false
	_clear_choices()
	_refresh_modal()

func _on_dialogue_gui_input(event: InputEvent) -> void:
	if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
		_advance_dialogue()

# ------------------------------------------------------------------ ending
func show_ending(lines: Array) -> void:
	var s := "[center]"
	for i in range(lines.size()):
		s += str(lines[i])
		if i < lines.size() - 1:
			s += "\n\n"
	s += "[/center]"
	ending_text.text = s
	ending_root.visible = true
	ending_root.modulate.a = 0.0
	var tw := create_tween()
	tw.tween_property(ending_root, "modulate:a", 1.0, 2.5)
	_refresh_modal()

func hide_ending() -> void:
	ending_root.visible = false
	_refresh_modal()

# ------------------------------------------------------------------ modal bookkeeping
func _refresh_modal() -> void:
	var open := title_root.visible or pause_root.visible or journal_root.visible \
		or document_root.visible or dialogue_root.visible or ending_root.visible
	GameState.in_ui = open
	if open:
		Input.set_mouse_mode(Input.MOUSE_MODE_VISIBLE)
	prompt_label.visible = not open and prompt_label.text != ""
	crosshair.visible = not open
	if open != _modal_open:
		_modal_open = open
		ui_state_changed.emit(open)

func is_modal_open() -> bool:
	return _modal_open

func current_document() -> String:
	return _current_doc
