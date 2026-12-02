extends Node
## Headless end-to-end smoke test for the playable slice.
##   godot --headless --path . res://tests/smoke.tscn
## Exits non-zero if any check fails.

var fails := 0
var checks := 0
var main: Node

func _ready() -> void:
	_run.call_deferred()

func check(cond: bool, msg: String) -> void:
	checks += 1
	if cond:
		print("PASS  ", msg)
	else:
		fails += 1
		printerr("FAIL  ", msg)

func frames(n: int) -> void:
	for i in range(n):
		await get_tree().process_frame

func wait_until(pred: Callable, max_sec: float) -> bool:
	var waited := 0.0
	while waited < max_sec:
		if bool(pred.call()):
			return true
		await get_tree().create_timer(0.05).timeout
		waited += 0.05
	return bool(pred.call())

func settle_y(pos: Vector3) -> float:
	main.player.teleport(pos, 0.0)
	main.player.velocity = Vector3.ZERO
	for i in range(45):
		await get_tree().physics_frame
	return main.player.global_position.y

func clear_path(a: Vector3, b: Vector3) -> bool:
	var space: PhysicsDirectSpaceState3D = main.get_world_3d().direct_space_state
	var q := PhysicsRayQueryParameters3D.create(a, b)
	q.collision_mask = 1
	var hit: Dictionary = space.intersect_ray(q)
	return hit.is_empty()

func capsule_clear(x: float, z: float, floor_y := 0.0) -> bool:
	var space: PhysicsDirectSpaceState3D = main.get_world_3d().direct_space_state
	var cap := CapsuleShape3D.new()
	cap.radius = 0.31
	cap.height = 1.74
	var q := PhysicsShapeQueryParameters3D.new()
	q.shape = cap
	q.transform = Transform3D(Basis.IDENTITY, Vector3(x, floor_y + 0.9, z))
	q.collision_mask = 1
	return space.intersect_shape(q, 1).is_empty()

## True when the player's 3 m interaction ray can hit this node from a spot
## where they can actually stand (ground, upper floor or jetty).
func interactable_reachable(it) -> bool:
	var space: PhysicsDirectSpaceState3D = main.get_world_3d().direct_space_state
	var target: Vector3 = it.global_position
	for radius in [0.75, 1.05, 1.35, 1.7, 2.1, 2.5]:
		var r := float(radius)
		for a in range(16):
			var ang := TAU * float(a) / 16.0
			var sx: float = target.x + cos(ang) * r
			var sz: float = target.z + sin(ang) * r
			var fq := PhysicsRayQueryParameters3D.create(
				Vector3(sx, target.y + 2.0, sz), Vector3(sx, target.y - 2.2, sz))
			fq.collision_mask = 1
			var fh: Dictionary = space.intersect_ray(fq)
			if fh.is_empty():
				continue
			var fy: float = fh.position.y
			if fy < target.y - 2.0 or fy > target.y + 0.15:
				continue
			if not ((fy > -0.2 and fy < 0.25) or (fy > 4.3 and fy < 4.5)):
				continue
			if not capsule_clear(sx, sz, fy):
				continue
			var eye := Vector3(sx, fy + 1.62, sz)
			if eye.distance_to(target) > 3.0:
				continue
			var tq := PhysicsRayQueryParameters3D.create(eye, target)
			tq.collision_mask = 4
			var th: Dictionary = space.intersect_ray(tq)
			if th.is_empty() or th.collider != it:
				continue
			return true
	return false

func _run() -> void:
	Engine.time_scale = 8.0
	GameState.delete_save()

	main = load("res://game/main.tscn").instantiate()
	add_child(main)
	await frames(5)

	check(main.house != null, "house builder created")
	check(main.player != null, "player created")
	check(main.hud != null, "HUD created")
	check(main.house.room_areas.size() == 12, "twelve room trigger areas")
	check(main.house.interactables.size() >= 24, "interactables registered (%d)" % main.house.interactables.size())
	check(main.hud.title_root.visible, "title screen visible")
	check(main.house.door13_interact != null and main.house.door13_interact.disabled, "thirteenth door sealed at start")

	# ---------------------------------------------------------- begin
	main._on_begin()
	await frames(3)
	check(GameState.game_started, "game started")
	check(main.player.controls_enabled, "player controls enabled")
	check(not main.hud.title_root.visible, "title hidden after begin")
	check(GameState.chapter == 3, "chapter 3")

	# save round-trip
	main.player.save_pose()
	check(GameState.save_game(), "save written")
	check(GameState.has_save(), "save file exists")
	check(GameState.load_game(), "save loaded")
	check(GameState.chapter == 3, "loaded chapter is 3")

	# ---------------------------------------------------------- world probes
	var probes := [
		["01", Vector3(0.0, 0.6, 11.0), -0.3, 0.5],
		["02", Vector3(-6.0, 0.6, 10.0), -0.3, 0.5],
		["03", Vector3(17.5, 0.6, 16.0), -0.3, 0.5],
		["04", Vector3(20.5, 0.6, 8.5), -0.3, 0.5],
		["05", Vector3(-5.2, 0.6, -17.6), -0.3, 0.5],
		["06", Vector3(18.0, 0.6, -15.0), -0.3, 0.5],
		["07", Vector3(-20.0, 0.6, -14.5), -0.3, 0.5],
		["08", Vector3(-19.5, 0.6, 17.5), -0.3, 0.5],
		["09", Vector3(-19.0, 0.6, 2.5), -0.3, 0.5],
		["10", Vector3(-18.5, 0.6, -3.0), -0.3, 0.5],
		["11", Vector3(17.0, 5.0, 2.0), 4.0, 5.0],
		["12", Vector3(6.0, 0.6, 11.5), -0.3, 0.5],
	]
	for p in probes:
		var y := await settle_y(p[1])
		check(y > float(p[2]) and y < float(p[3]), "floor holds in room %s (y=%.2f)" % [p[0], y])
		check(GameState.room_visited(p[0]), "room %s trigger fired" % p[0])
	var cy := await settle_y(Vector3(3.0, 0.6, 3.0))
	check(cy > -0.3 and cy < 0.3, "courtyard floor holds (y=%.2f)" % cy)

	# doorways must be physically open
	var doors := [
		[Vector3(0.0, 1.2, 8.1), Vector3(0.0, 1.2, 10.1), "entrance / veranda"],
		[Vector3(-8.0, 1.2, 13.8), Vector3(-10.0, 1.2, 13.8), "entrance / family hall"],
		[Vector3(-2.0, 1.2, 13.8), Vector3(-4.0, 1.2, 13.8), "family hall / west wing"],
		[Vector3(8.0, 1.2, 3.8), Vector3(10.0, 1.2, 3.8), "dining / veranda"],
		[Vector3(14.8, 1.2, 9.1), Vector3(14.8, 1.2, 10.9), "dining / kitchen"],
		[Vector3(-6.2, 1.2, -8.1), Vector3(-6.2, 1.2, -9.9), "library / veranda"],
		[Vector3(-1.0, 1.2, -11.2), Vector3(-3.0, 1.2, -11.2), "north corridor / sealed room"],
		[Vector3(-10.0, 1.2, 4.8), Vector3(-9.0, 1.2, 4.8), "west wing door"],
	]
	for d in doors:
		var a: Vector3 = d[0]
		var b: Vector3 = d[1]
		var mid := (a + b) * 0.5
		var open := clear_path(a, b) \
			and capsule_clear(mid.x, mid.z) \
			and capsule_clear(lerpf(a.x, b.x, 0.25), lerpf(a.z, b.z, 0.25)) \
			and capsule_clear(lerpf(a.x, b.x, 0.75), lerpf(a.z, b.z, 0.75))
		check(open, "doorway walkable: " + str(d[2]))

	# every interactable must be usable from a spot the player can stand on
	var unreachable: Array = []
	for it in main.house.interactables:
		if not interactable_reachable(it):
			unreachable.append(it.prompt)
	check(unreachable.is_empty(),
		"all interactables reachable from the floor (%d unreachable %s)" % [
			unreachable.size(), str(unreachable)])

	# stairs are walkable. Run this at real time: the global 8x time scale
	# makes the walker vault over the landing and fall to the veranda.
	var saved_scale := Engine.time_scale
	Engine.time_scale = 1.0
	main.player.teleport(Vector3(8.1, 0.4, 8.6), 0.0)
	await frames(4)
	Input.action_press("move_forward")
	Input.action_press("sprint")
	var top_reached := false
	for i in range(420):
		await get_tree().physics_frame
		if main.player.global_position.y > 4.2:
			top_reached = true
			break
	Input.action_release("move_forward")
	Input.action_release("sprint")
	await frames(3)
	var stair_y: float = main.player.global_position.y
	check(top_reached and stair_y > 4.2,
		"player climbs the stairs to the upper floor (y=%.2f)" % stair_y)
	Engine.time_scale = saved_scale

	main.player.teleport(HouseBuilder.SPAWN, 0.0)
	await frames(4)

	# ---------------------------------------------------------- puzzle chain
	main._rice_jar(null)
	check(GameState.has_item("item_brass_key"), "rice jar gives brass key")
	await frames(2)
	main.hud.close_document()
	await frames(2)

	main._study_drawer(null)
	check(GameState.has_item("item_photo"), "study drawer gives photo")
	check(GameState.has_clue("mem_1932"), "study drawer gives 1932 memory")
	await frames(2)
	main.hud.close_document()
	await frames(2)

	main._storeroom_trunk(null)
	check(GameState.has_item("item_iron_key"), "storeroom trunk gives iron key")
	await frames(2)

	main._open_upper_door(null)
	check(bool(GameState.get_flag("upper_open", false)), "upper door unlocked with iron key")
	check(not main.house.upper_door_mesh.visible, "upper door mesh opened")

	# physically walk from the landing through the opened door
	Engine.time_scale = 1.0
	main.player.teleport(Vector3(8.1, 4.5, -1.4), -PI * 0.5)
	await frames(4)
	Input.action_press("move_forward")
	for i in range(70):
		await get_tree().physics_frame
	Input.action_release("move_forward")
	await frames(3)
	check(main.player.global_position.x > 9.5 and main.player.global_position.y > 4.3,
		"player walks through the upper door (x=%.2f)" % main.player.global_position.x)
	Engine.time_scale = saved_scale

	main._upper_chest(null)
	check(GameState.has_item("item_diary"), "upper chest gives diary")
	await frames(2)
	main.hud.close_document()
	await frames(2)

	# ---------------------------------------------------------- all memories
	var docs := [
		"doc_letter", "doc_family_portrait", "doc_still_warm", "doc_thirteen_places",
		"doc_register", "doc_bedroom", "doc_portraits", "doc_keys",
		"doc_markings", "doc_names", "doc_chair",
	]
	for d in docs:
		main._read_document(d)
		await frames(2)
		check(GameState.documents.has(d), "document collected: " + d)
		main.hud.close_document()
		await frames(2)
	check(GameState.memory_count() == 12, "all twelve memories collected (%d)" % GameState.memory_count())

	var midnight_ok := await wait_until(func(): return bool(GameState.get_flag("door13_revealed", false)), 25.0)
	check(midnight_ok, "midnight reveals the thirteenth door")
	var midnight_done := await wait_until(func(): return not main._midnight_running and not main._transitioning and not GameState.input_locked, 25.0)
	check(midnight_done, "midnight transition finished")
	check(GameState.chapter == 4, "chapter advanced to 4")
	check(not main.house.door13_interact.disabled, "thirteenth door now interactable")

	# ---------------------------------------------------------- thirteenth room
	main._enter_thirteenth()
	var in_room := await wait_until(func(): return main.player.global_position.x > 200.0, 20.0)
	check(in_room, "teleported into the thirteenth room")
	check(main.player.global_position.distance_to(HouseBuilder.THIRTEENTH_SPAWN) < 2.0, "spawn is inside the thirteenth room")
	check(not clear_path(Vector3(304.5, 1.2, 0.5), Vector3(304.5, 1.2, -0.5)),
		"the way back is a solid door-shaped scar")

	# ---------------------------------------------------------- old man
	main._start_oldman()
	await frames(3)
	check(main.hud.dialogue_root.visible, "old man dialogue opened")
	main._on_dialogue_advanced()  # start -> menu
	await frames(2)
	main._on_dialogue_choice(0)   # who
	await frames(2)
	main._on_dialogue_advanced()  # who -> menu2
	await frames(2)
	main._on_dialogue_choice(2)   # want
	await frames(2)
	main._on_dialogue_advanced()  # want -> finish
	await frames(2)
	main._on_dialogue_advanced()  # finish -> picture
	await frames(2)
	main._on_dialogue_advanced()  # picture -> end
	await frames(3)
	check(bool(GameState.get_flag("oldman_done", false)), "old man dialogue completed")
	check(not main.hud.dialogue_root.visible, "dialogue closed after end")
	check(not main.house.photo_interact.disabled, "table photograph unlocked")

	# ---------------------------------------------------------- chapter five
	main._look_at_table_photo()
	await frames(3)
	check(GameState.documents.has("doc_1932_revealed"), "revealed photograph collected")
	main.hud.close_document()
	var ch5_ok := await wait_until(func(): return GameState.chapter >= 5 and not main._chapter5_running and not main._transitioning, 30.0)
	check(ch5_ok, "chapter five started")
	check(main.house.front_brick.visible, "front door bricked over")
	check(not main.house.front_door_mesh.visible, "front door mesh removed")
	check(main.house.chair_key.visible, "rear key visible under the chair")
	check(not main.house.rear_interact.disabled, "rear door interactable in chapter five")

	# ---------------------------------------------------------- escape
	main._chair(main.house.chair_interact)
	await frames(3)
	check(GameState.has_item("item_rear_key"), "chair gives rear door key")
	check(GameState.documents.has("doc_final_letter"), "letter under the chair collected")
	main.hud.close_document()
	await frames(2)

	main._try_rear_door()
	var out := await wait_until(func(): return bool(GameState.get_flag("escaped", false)) and not main._transitioning, 20.0)
	check(out, "escaped through the rear door")
	await frames(3)
	check(main.player.global_position.x > 20.0, "player is in the east yard")
	check(not clear_path(Vector3(44.4, 1.2, 0.0), Vector3(46.2, 1.2, 0.0)),
		"yard edge is bounded before the water")
	check(clear_path(Vector3(44.6, 0.6, 8.0), Vector3(46.2, 0.6, 8.0)),
		"jetty approach to the boat is open")

	# ---------------------------------------------------------- ending
	check(main.house.door13_interact.disabled, "thirteenth door concealed in chapter five")
	main._take_boat()
	var ended := await wait_until(func(): return main.hud.ending_root.visible, 25.0)
	check(ended, "boat ending shown")
	check(GameState.ending_seen, "ending flagged")
	check(main.hud.ending_text.text.length() > 40, "ending text present")

	GameState.delete_save()
	Engine.time_scale = 1.0
	print("\n%d checks, %d failed" % [checks, fails])
	get_tree().quit(0 if fails == 0 else 1)
