extends Node
## Central game state: progress, clues, items, flags and the save file.
## Everything narrative-facing lives here so scenes and UI stay decoupled.

signal room_entered(room_id: String)
signal clue_found(clue_id: String)
signal item_changed(item_id: String, added: bool)
signal document_seen(doc_id: String)
signal objective_changed(text: String)
signal chapter_changed(chapter: int)
signal interaction(kind: String, payload: String, source: Node)
signal toast(text: String)
signal flow(event: String)
signal photo_changed(state: String)
signal game_loaded()
signal save_changed()

const SAVE_VERSION := 1
const SAVE_PATH := "user://twelvend_save.json"
const TOTAL_MEMORIES := 12

var chapter: int = 3
var objective: String = ""
var visited: Dictionary = {}
var clues: Array[String] = []
var documents: Array[String] = []
var items: Array[String] = []
var flags: Dictionary = {}
var photo_state: String = "original"
var player_position := Vector3.ZERO
var player_yaw := 0.0
var ending_seen := false

var input_locked := false
var game_started := false
var in_ui := false

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS

func reset() -> void:
	chapter = 3
	visited.clear()
	clues.clear()
	documents.clear()
	items.clear()
	flags.clear()
	photo_state = "original"
	player_position = Vector3.ZERO
	player_yaw = 0.0
	ending_seen = false
	input_locked = false
	game_started = true
	set_objective(Narrative.objective_for("ch3"))
	chapter_changed.emit(chapter)
	photo_changed.emit(photo_state)

# ---------------------------------------------------------------- progress
func visit_room(room_id: String) -> void:
	if visited.has(room_id):
		return
	visited[room_id] = true
	room_entered.emit(room_id)

func room_visited(room_id: String) -> bool:
	return visited.has(room_id)

func add_clue(clue_id: String) -> bool:
	if clue_id == "" or clues.has(clue_id):
		return false
	clues.append(clue_id)
	clue_found.emit(clue_id)
	Audio.play_sfx("pickup", -10.0)
	if clues.size() >= TOTAL_MEMORIES:
		flow.emit("all_memories")
	return true

func has_clue(clue_id: String) -> bool:
	return clues.has(clue_id)

func memory_count() -> int:
	return clues.size()

func mark_document(doc_id: String) -> void:
	if doc_id != "" and not documents.has(doc_id):
		documents.append(doc_id)
		document_seen.emit(doc_id)

func add_item(item_id: String) -> void:
	if item_id == "" or items.has(item_id):
		return
	items.append(item_id)
	item_changed.emit(item_id, true)
	Audio.play_sfx("pickup", -8.0)
	toast.emit("Taken: " + Narrative.item_name(item_id))

func remove_item(item_id: String) -> void:
	if items.has(item_id):
		items.erase(item_id)
		item_changed.emit(item_id, false)

func has_item(item_id: String) -> bool:
	return items.has(item_id)

func set_flag(key: String, value: Variant = true) -> void:
	flags[key] = value

func get_flag(key: String, fallback: Variant = false) -> Variant:
	return flags.get(key, fallback)

func set_objective(text: String) -> void:
	objective = text
	objective_changed.emit(text)

func set_chapter(n: int) -> void:
	if chapter == n:
		return
	chapter = n
	chapter_changed.emit(n)

func set_photo_state(state: String) -> void:
	photo_state = state
	photo_changed.emit(state)

func interact(kind: String, payload: String, source: Node) -> void:
	interaction.emit(kind, payload, source)

func notify(text: String) -> void:
	toast.emit(text)

# ---------------------------------------------------------------- save / load
func has_save() -> bool:
	return FileAccess.file_exists(SAVE_PATH)

func save_game() -> bool:
	var data := {
		"version": SAVE_VERSION,
		"chapter": chapter,
		"objective": objective,
		"visited": visited,
		"clues": clues,
		"documents": documents,
		"items": items,
		"flags": flags,
		"photo_state": photo_state,
		"player_position": [player_position.x, player_position.y, player_position.z],
		"player_yaw": player_yaw,
		"ending_seen": ending_seen,
		"timestamp": Time.get_datetime_string_from_system(),
	}
	var tmp := SAVE_PATH + ".tmp"
	var f := FileAccess.open(tmp, FileAccess.WRITE)
	if f == null:
		push_error("Could not write save file: %s" % FileAccess.get_open_error())
		return false
	f.store_string(JSON.stringify(data, "\t"))
	f.close()
	var abs_save := ProjectSettings.globalize_path(SAVE_PATH)
	var abs_bak := ProjectSettings.globalize_path(SAVE_PATH + ".bak")
	var abs_tmp := ProjectSettings.globalize_path(tmp)
	if FileAccess.file_exists(SAVE_PATH + ".bak"):
		DirAccess.remove_absolute(abs_bak)
	if FileAccess.file_exists(SAVE_PATH):
		DirAccess.rename_absolute(abs_save, abs_bak)
	var err := DirAccess.rename_absolute(abs_tmp, abs_save)
	if err != OK:
		push_error("Could not finalise save: %s" % error_string(err))
		return false
	save_changed.emit()
	return true

func load_game() -> bool:
	if not has_save():
		return false
	var f := FileAccess.open(SAVE_PATH, FileAccess.READ)
	if f == null:
		return false
	var parsed: Variant = JSON.parse_string(f.get_as_text())
	f.close()
	if typeof(parsed) != TYPE_DICTIONARY:
		return false
	var d: Dictionary = parsed
	if int(d.get("version", 0)) != SAVE_VERSION:
		return false
	chapter = int(d.get("chapter", 3))
	objective = str(d.get("objective", Narrative.objective_for("ch3")))
	visited = d.get("visited", {})
	clues = _to_string_array(d.get("clues", []))
	documents = _to_string_array(d.get("documents", []))
	items = _to_string_array(d.get("items", []))
	flags = d.get("flags", {})
	photo_state = str(d.get("photo_state", "original"))
	var p: Variant = d.get("player_position", [0.0, 0.0, 0.0])
	if typeof(p) == TYPE_ARRAY and (p as Array).size() == 3:
		player_position = Vector3(float(p[0]), float(p[1]), float(p[2]))
	player_yaw = float(d.get("player_yaw", 0.0))
	ending_seen = bool(d.get("ending_seen", false))
	game_started = true
	input_locked = false
	game_loaded.emit()
	chapter_changed.emit(chapter)
	objective_changed.emit(objective)
	photo_changed.emit(photo_state)
	return true

func delete_save() -> void:
	for suffix in ["", ".bak", ".tmp"]:
		var p := ProjectSettings.globalize_path(SAVE_PATH + suffix)
		if FileAccess.file_exists(SAVE_PATH + suffix):
			DirAccess.remove_absolute(p)
	save_changed.emit()

func _to_string_array(v: Variant) -> Array[String]:
	var out: Array[String] = []
	if typeof(v) == TYPE_ARRAY:
		for e in (v as Array):
			out.append(str(e))
	return out
