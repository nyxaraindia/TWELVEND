extends Node
## Diagnostic: is the Begin button actually clickable and does the click start
## the game?

var main: Node

func _ready() -> void:
	_run.call_deferred()

func _run() -> void:
	Engine.time_scale = 1.0
	GameState.delete_save()
	main = load("res://game/main.tscn").instantiate()
	add_child(main)
	for i in range(6):
		await get_tree().process_frame

	var hud: HUD = main.hud
	print("viewport=", get_viewport().get_visible_rect().size)
	print("title visible=", hud.title_root.visible, " modal=", hud.is_modal_open())
	print("mouse mode=", Input.get_mouse_mode())

	for c in hud.title_root.get_children():
		var ctrl := c as Control
		print("  child %s %s visible=%s rect=%s filter=%s" % [
			c.name, c.get_class(), ctrl.visible, ctrl.get_global_rect(), ctrl.mouse_filter])

	var box: Control = null
	for c in hud.title_root.get_children():
		if c is VBoxContainer:
			box = c
	if box == null:
		print("NO VBOX FOUND")
		get_tree().quit()
		return
	for b in box.get_children():
		if b is Button:
			var btn := b as Button
			print("button '%s' rect=%s visible=%s disabled=%s" % [
				btn.text, btn.get_global_rect(), btn.visible, btn.disabled])

	# find Begin
	var begin: Button = null
	for b in box.get_children():
		if b is Button and (b as Button).text == "Begin":
			begin = b
	if begin == null:
		print("NO BEGIN")
		get_tree().quit()
		return

	var center := begin.get_global_rect().get_center()
	print("begin center=", center)
	var hovered := get_viewport().gui_get_hovered_control()
	print("hovered before=", hovered)

	var motion := InputEventMouseMotion.new()
	motion.position = center
	motion.global_position = center
	get_viewport().push_input(motion)
	await get_tree().process_frame
	print("hovered after motion=", get_viewport().gui_get_hovered_control())

	var down := InputEventMouseButton.new()
	down.button_index = MOUSE_BUTTON_LEFT
	down.pressed = true
	down.position = center
	down.global_position = center
	get_viewport().push_input(down)
	await get_tree().process_frame
	var up := InputEventMouseButton.new()
	up.button_index = MOUSE_BUTTON_LEFT
	up.pressed = false
	up.position = center
	up.global_position = center
	get_viewport().push_input(up)
	await get_tree().process_frame
	await get_tree().process_frame

	print("after click: game_started=", GameState.game_started,
		" title_visible=", hud.title_root.visible,
		" player_controls=", main.player.controls_enabled,
		" player_pos=", main.player.global_position,
		" chapter=", GameState.chapter)

	# also try pressing the button directly, to separate signal from input
	if not GameState.game_started:
		begin.pressed.emit()
		await get_tree().process_frame
		print("after direct emit: started=", GameState.game_started,
			" title_visible=", hud.title_root.visible)

	get_tree().quit()
