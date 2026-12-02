class_name Interactable
extends StaticBody3D
## A raycast target. The house builder attaches one to every readable object,
## door and prop that the player can use. Keep logic here small: GameState and
## main.gd own the consequences.

signal triggered(by)

@export var prompt := "Interact"
@export var kind := "document"
@export var payload := ""
@export var requires_item := ""
@export var locked_text := "It is locked."
@export var one_shot := false
@export var disabled := false

var used := false

func _ready() -> void:
	collision_layer = 4
	collision_mask = 0
	add_to_group("interactable")

func get_prompt() -> String:
	if disabled or (one_shot and used):
		return ""
	if requires_item != "" and not GameState.has_item(requires_item):
		return prompt + "  (locked)"
	return prompt

func interact(by: Node) -> void:
	if disabled or (one_shot and used):
		return
	if requires_item != "" and not GameState.has_item(requires_item):
		Audio.play_sfx("door_creak", -10.0, 0.72)
		GameState.notify(locked_text)
		return
	if one_shot:
		used = true
	triggered.emit(by)
	GameState.interact(kind, payload, self)

func set_enabled(on: bool) -> void:
	disabled = not on
