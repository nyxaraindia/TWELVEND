extends Control
## Minimal headless GUI click probe: does a plain Control + Button respond to
## viewport GUI input at all in this environment?

var button: Button
var pressed_count := 0

func _ready() -> void:
	anchor_mode = Control.ANCHOR_TOP_LEFT
	anchor_left = 0.0
	anchor_top = 0.0
	anchor_right = 1.0
	anchor_bottom = 1.0
	offset_left = 0.0
	offset_top = 0.0
	offset_right = 0.0
	offset_bottom = 0.0
	mouse_filter = Control.MOUSE_FILTER_PASS
	var box := VBoxContainer.new()
	box.set_anchors_and_offsets_preset(Control.PRESET_CENTER)
	box.mouse_filter = Control.MOUSE_FILTER_PASS
	add_child(box)
	button = Button.new()
	button.text = "Begin"
	button.custom_minimum_size = Vector2(260, 38)
	button.mouse_filter = Control.MOUSE_FILTER_STOP
	box.add_child(button)
	button.pressed.connect(func(): pressed_count += 1)
	await get_tree().process_frame
	var rect: Rect2 = button.get_global_rect()
	print("GUI button rect=", rect, " hovered=", get_viewport().gui_get_hovered_control())
	button.grab_focus()
	print("GUI focus owner=", get_viewport().gui_get_focus_owner(), " mouse_mode=", Input.get_mouse_mode(),
		" viewport=", get_viewport().get_visible_rect().size)

	var motion := InputEventMouseMotion.new()
	motion.position = rect.get_center()
	motion.global_position = rect.get_center()
	motion.device = 0
	motion.relative = Vector2.ZERO
	get_viewport().push_input(motion)
	await get_tree().process_frame
	await get_tree().process_frame
	print("GUI hovered after motion=", get_viewport().gui_get_hovered_control())

	var down := InputEventMouseButton.new()
	down.button_index = MOUSE_BUTTON_LEFT
	down.button_mask = MOUSE_BUTTON_MASK_LEFT
	down.pressed = true
	down.position = rect.get_center()
	down.global_position = rect.get_center()
	down.device = 0
	get_viewport().push_input(down)
	await get_tree().process_frame
	await get_tree().process_frame
	var up := InputEventMouseButton.new()
	up.button_index = MOUSE_BUTTON_LEFT
	up.button_mask = 0
	up.pressed = false
	up.position = rect.get_center()
	up.global_position = rect.get_center()
	up.device = 0
	get_viewport().push_input(up)
	await get_tree().process_frame
	await get_tree().process_frame
	print("GUI pressed_count=", pressed_count)

	var act := InputEventAction.new()
	act.action = "ui_accept"
	act.pressed = true
	act.strength = 1.0
	act.device = 0
	get_viewport().push_input(act)
	await get_tree().process_frame
	await get_tree().process_frame
	print("GUI after action pressed_count=", pressed_count, " action_strength=", Input.get_action_strength("ui_accept"))

	var key := InputEventKey.new()
	key.keycode = KEY_ENTER
	key.pressed = true
	key.device = 0
	get_viewport().push_input(key)
	await get_tree().process_frame
	await get_tree().process_frame
	print("GUI after key pressed_count=", pressed_count)
	get_tree().quit()
