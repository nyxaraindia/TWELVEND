class_name HouseBuilder
extends Node3D
## Builds the whole playable tharavadu from primitives and shared materials.
## The plan is deliberately simple: a courtyard ringed by a veranda, with the
## twelve rooms pushed into four wings, an upper archive over the east wing,
## a thirteenth room in a separate coordinate space, and a rainy yard beyond
## the kitchen's rear door.

signal chapter5_loop
signal oldman_near

const H := 4.2          # ground-floor wall height
const T := 0.3          # wall thickness
const UP_Y := 4.4       # upper floor height

const SPAWN := Vector3(0.0, 0.08, 17.0)
const THIRTEENTH_SPAWN := Vector3(304.5, 0.08, 3.4)
const CORRIDOR_SPAWN := Vector3(0.0, 0.08, -10.5)
const YARD_SPAWN := Vector3(26.0, 0.08, 14.7)
const BOAT_POS := Vector3(46.5, 0.0, 8.0)

var interactables: Array = []
var room_areas: Dictionary = {}
var flicker_lights: Array = []

var door13_wall: Node3D
var door13_node: Node3D
var door13_interact: Interactable
var door13_light: OmniLight3D
var front_door_mesh: Node3D
var front_brick: Node3D
var front_interact: Interactable
var chair_interact: Interactable
var chair_key: Node3D
var photo_interact: Interactable
var rear_interact: Interactable
var upper_door_mesh: Node3D
var upper_door_body: StaticBody3D
var upper_door_interact: Interactable
var oldman_root: Node3D
var oldman_area: Area3D
var oldman_interact: Interactable
var silhouettes: Array = []
var water_mesh: MeshInstance3D
var stair_light: OmniLight3D

var _rng := RandomNumberGenerator.new()

func _ready() -> void:
	_rng.seed = 1932

# ------------------------------------------------------------------ helpers
func _mat(n: String) -> Material:
	return Mats.get_material(n)

func _box(size: Vector3, pos: Vector3, mat: Material, collide := true, rot := Vector3.ZERO, parent: Node3D = null, mesh_visible := true) -> Node3D:
	var root: Node3D
	if collide:
		var body := StaticBody3D.new()
		body.collision_layer = 1
		body.collision_mask = 0
		var cs := CollisionShape3D.new()
		var sh := BoxShape3D.new()
		sh.size = size
		cs.shape = sh
		body.add_child(cs)
		root = body
	else:
		root = Node3D.new()
	var mi := MeshInstance3D.new()
	var bm := BoxMesh.new()
	bm.size = size
	mi.mesh = bm
	mi.material_override = mat
	mi.visible = mesh_visible
	root.add_child(mi)
	root.position = pos
	root.rotation = rot
	if parent == null:
		add_child(root)
	else:
		parent.add_child(root)
	return root

func _mesh(mesh: Mesh, pos: Vector3, mat: Material, rot := Vector3.ZERO, parent: Node3D = null) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	mi.mesh = mesh
	mi.material_override = mat
	mi.position = pos
	mi.rotation = rot
	if parent == null:
		add_child(mi)
	else:
		parent.add_child(mi)
	return mi

func _cyl(r: float, h: float, pos: Vector3, mat: Material, parent: Node3D = null, top_r := -1.0, rot := Vector3.ZERO) -> MeshInstance3D:
	var m := CylinderMesh.new()
	m.bottom_radius = r
	m.top_radius = r if top_r < 0.0 else top_r
	m.height = h
	m.radial_segments = 14
	m.rings = 1
	return _mesh(m, pos, mat, rot, parent)

func _sphere(r: float, pos: Vector3, mat: Material, parent: Node3D = null) -> MeshInstance3D:
	var m := SphereMesh.new()
	m.radius = r
	m.height = r * 2.0
	m.radial_segments = 14
	m.rings = 8
	return _mesh(m, pos, mat, Vector3.ZERO, parent)

func _label(text: String, pos: Vector3, rot: Vector3, size := 28, color := Color(0.75, 0.65, 0.5)) -> Label3D:
	var l := Label3D.new()
	l.text = text
	l.font_size = size
	l.modulate = color
	l.outline_size = 0
	l.pixel_size = 0.0042
	l.position = pos
	l.rotation = rot
	l.no_depth_test = false
	add_child(l)
	return l

func _floor_rect(x0: float, x1: float, z0: float, z1: float, mat: String, y := 0.0, thick := 0.2) -> void:
	_box(Vector3(absf(x1 - x0), thick, absf(z1 - z0)),
		Vector3((x0 + x1) * 0.5, y - thick * 0.5, (z0 + z1) * 0.5), _mat(mat))

func _ceil_rect(x0: float, x1: float, z0: float, z1: float, y := H, mat := "darkwood") -> void:
	_box(Vector3(absf(x1 - x0), 0.14, absf(z1 - z0)),
		Vector3((x0 + x1) * 0.5, y + 0.07, (z0 + z1) * 0.5), _mat(mat), false)

func _wall_x(x: float, z0: float, z1: float, openings: Array = [], mat := "plaster", h := H, y0 := 0.0) -> void:
	var ops := openings.duplicate()
	ops.sort_custom(func(a, b): return float(a[0]) < float(b[0]))
	var z := z0
	for op in ops:
		var a: float = float(op[0])
		var b: float = float(op[1])
		var top: float = float(op[2]) if op.size() > 2 else 2.4
		if a - z > 0.01:
			_box(Vector3(T, h, a - z), Vector3(x, y0 + h * 0.5, (z + a) * 0.5), _mat(mat))
		if b - a > 0.01 and top < h:
			_box(Vector3(T, h - top, b - a), Vector3(x, y0 + top + (h - top) * 0.5, (a + b) * 0.5), _mat(mat))
		z = b
	if z1 - z > 0.01:
		_box(Vector3(T, h, z1 - z), Vector3(x, y0 + h * 0.5, (z + z1) * 0.5), _mat(mat))

func _wall_z(z: float, x0: float, x1: float, openings: Array = [], mat := "plaster", h := H, y0 := 0.0) -> void:
	var ops := openings.duplicate()
	ops.sort_custom(func(a, b): return float(a[0]) < float(b[0]))
	var x := x0
	for op in ops:
		var a: float = float(op[0])
		var b: float = float(op[1])
		var top: float = float(op[2]) if op.size() > 2 else 2.4
		if a - x > 0.01:
			_box(Vector3(a - x, h, T), Vector3((x + a) * 0.5, y0 + h * 0.5, z), _mat(mat))
		if b - a > 0.01 and top < h:
			_box(Vector3(b - a, h - top, T), Vector3((a + b) * 0.5, y0 + top + (h - top) * 0.5, z), _mat(mat))
		x = b
	if x1 - x > 0.01:
		_box(Vector3(x1 - x, h, T), Vector3((x + x1) * 0.5, y0 + h * 0.5, z), _mat(mat))

func _interact(pos: Vector3, size: Vector3, prompt: String, kind: String, payload := "", opts := {}) -> Interactable:
	var i := Interactable.new()
	i.prompt = prompt
	i.kind = kind
	i.payload = payload
	i.position = pos
	i.requires_item = str(opts.get("requires", ""))
	i.locked_text = str(opts.get("locked", "It is locked."))
	i.one_shot = bool(opts.get("one_shot", false))
	i.disabled = bool(opts.get("disabled", false))
	var cs := CollisionShape3D.new()
	var sh := BoxShape3D.new()
	sh.size = size
	cs.shape = sh
	i.add_child(cs)
	add_child(i)
	interactables.append(i)
	return i

func _room(id: String, x0: float, x1: float, z0: float, z1: float, y0 := 0.0, y1 := 3.4) -> void:
	var area := Area3D.new()
	area.collision_layer = 0
	area.collision_mask = 2
	area.monitoring = true
	var cs := CollisionShape3D.new()
	var sh := BoxShape3D.new()
	sh.size = Vector3(absf(x1 - x0), y1 - y0, absf(z1 - z0))
	cs.shape = sh
	area.add_child(cs)
	area.position = Vector3((x0 + x1) * 0.5, (y0 + y1) * 0.5, (z0 + z1) * 0.5)
	add_child(area)
	area.body_entered.connect(_on_room_body.bind(id))
	room_areas[id] = area

func _on_room_body(body: Node, id: String) -> void:
	if body.is_in_group("player"):
		GameState.visit_room(id)

# ------------------------------------------------------------------ build
func build() -> void:
	_rng.seed = 1932
	_floors()
	_walls()
	_ceilings()
	_courtyard()
	_stairs()
	_upper_shell()
	_doors()
	_furnish_public()
	_furnish_east()
	_furnish_north()
	_furnish_west()
	_furnish_upper()
	_lights()
	_rooms()
	_thirteenth_room()
	_exterior()
	_make_silhouettes()

func _floors() -> void:
	# south wing
	_floor_rect(-3, 3, 9, 20, "floor")
	_floor_rect(-9, -3, 9, 20, "woodfloor")
	_floor_rect(3, 9, 9, 20, "floor")
	# east wing
	_floor_rect(9, 24, 10, 20, "floor")
	_floor_rect(9, 24, 0, 10, "woodfloor")
	_floor_rect(9, 24, -20, 0, "woodfloor")
	# north wing
	_floor_rect(-9, -2, -20, -9, "woodfloor")
	_floor_rect(-2, 2, -20, -9, "floor")
	_floor_rect(2, 9, -20, -9, "floor")
	# west wing
	_floor_rect(-24, -9, -20, -10, "woodfloor")
	_floor_rect(-24, -9, -10, 0, "floor")
	_floor_rect(-24, -9, 0, 10, "floor")
	_floor_rect(-24, -9, 10, 20, "woodfloor")
	# veranda ring
	_floor_rect(-9, 9, -9, -6, "floor")
	_floor_rect(-9, 9, 6, 9, "floor")
	_floor_rect(-9, -6, -6, 6, "floor")
	_floor_rect(6, 9, -6, 6, "floor")
	# courtyard, a palm's width lower than the veranda
	_box(Vector3(12.0, 0.18, 12.0), Vector3(0.0, -0.09, 0.0), _mat("courtyard"), true)

func _walls() -> void:
	# outer shell
	_wall_x(-24, -20, 20, [], "plaster")
	_wall_z(20, -24, 24, [[-1.6, 1.6, 2.8]], "plaster")
	_wall_z(-20, -24, -1.6, [], "plaster")
	_wall_z(-20, 1.6, 24, [], "plaster")
	_wall_x(24, -20, 20, [[14.0, 15.6, 2.4]], "plaster")
	# the thirteenth doorway: a separate segment so it can vanish
	door13_wall = _box(Vector3(3.2, H, T), Vector3(0.0, H * 0.5, -20.0), _mat("plaster"))
	# inner west / east bands
	_wall_x(-9, -20, 20, [[-15.0, -13.4, 2.4], [-6.0, -4.4, 2.4], [4.0, 5.6, 2.4], [13.0, 14.6, 2.4]], "plaster")
	_wall_x(9, -20, 20, [[-5.0, -3.4, 2.4], [3.0, 4.6, 2.4], [14.0, 15.6, 2.4]], "plaster")
	# south band between rooms
	_wall_x(-3, 9, 20, [[13.0, 14.6, 2.4]], "plaster")
	_wall_x(3, 9, 20, [], "plaster")
	_wall_z(9, -9, 9, [[-7.0, -5.4, 2.4], [-2.2, 2.2, 2.8], [5.4, 7.0, 2.4]], "plaster")
	# north wing
	_wall_x(-2, -20, -9, [[-12.0, -10.4, 2.4]], "plaster")
	_wall_x(2, -20, -9, [], "plaster")
	_wall_z(-9, -9, -2, [[-7.0, -5.4, 2.4]], "plaster")
	_wall_z(-9, 2, 9, [], "plaster")
	# band dividers
	_wall_z(10, 9, 24, [[14.0, 15.6, 2.4]], "plaster")
	_wall_z(0, 9, 24, [], "plaster")
	_wall_z(10, -24, -9, [], "plaster")
	_wall_z(0, -24, -9, [], "plaster")
	_wall_z(-10, -24, -9, [], "plaster")

func _ceilings() -> void:
	_ceil_rect(-3, 3, 9, 20)
	_ceil_rect(-9, -3, 9, 20)
	_ceil_rect(3, 9, 9, 20)
	_ceil_rect(9, 24, 10, 20)
	_ceil_rect(9, 24, 0, 10)
	_ceil_rect(9, 24, -20, 0)
	_ceil_rect(-9, -2, -20, -9)
	_ceil_rect(-2, 2, -20, -9)
	_ceil_rect(2, 9, -20, -9)
	_ceil_rect(-24, -9, -20, -10)
	_ceil_rect(-24, -9, -10, 0)
	_ceil_rect(-24, -9, 0, 10)
	_ceil_rect(-24, -9, 10, 20)
	# veranda, leaving the stairwell open up to its high roof
	_ceil_rect(-9, 9, -9, -6)
	_ceil_rect(-9, 9, 6, 9)
	_ceil_rect(-9, -6, -6, 6)
	_ceil_rect(6, 7.2, -6, 6)
	_ceil_rect(7.2, 9, -6, -1)
	_ceil_rect(6, 9, -2, 9, 8.2, "darkwood")

# ------------------------------------------------------------------ courtyard
func _courtyard() -> void:
	# shallow monsoon water, reflective and almost black
	var wm := PlaneMesh.new()
	wm.size = Vector2(11.7, 11.7)
	water_mesh = MeshInstance3D.new()
	water_mesh.mesh = wm
	water_mesh.material_override = _mat("water")
	water_mesh.position = Vector3(0.0, 0.02, 0.0)
	add_child(water_mesh)
	# low curb, segmented so the player never has to step over it
	var curb_mat := _mat("stone")
	for seg in [[-6.0, -2.0], [2.0, 6.0]]:
		_box(Vector3(seg[1] - seg[0], 0.16, 0.22), Vector3((seg[0] + seg[1]) * 0.5, 0.08, 6.0), curb_mat, true)
		_box(Vector3(seg[1] - seg[0], 0.16, 0.22), Vector3((seg[0] + seg[1]) * 0.5, 0.08, -6.0), curb_mat, true)
		_box(Vector3(0.22, 0.16, seg[1] - seg[0]), Vector3(6.0, 0.08, (seg[0] + seg[1]) * 0.5), curb_mat, true)
		_box(Vector3(0.22, 0.16, seg[1] - seg[0]), Vector3(-6.0, 0.08, (seg[0] + seg[1]) * 0.5), curb_mat, true)
	# twelve pillars around the courtyard
	var posts := [
		Vector3(-6, 0, -6), Vector3(0, 0, -6), Vector3(6, 0, -6),
		Vector3(-6, 0, 0), Vector3(6, 0, 0),
		Vector3(-6, 0, 6), Vector3(0, 0, 6), Vector3(6, 0, 6),
		Vector3(-3, 0, -6), Vector3(3, 0, -6), Vector3(-3, 0, 6), Vector3(3, 0, 6),
	]
	for p in posts:
		_pillar(Vector3(p.x, 0.0, p.z))
	# tulsi planter in the centre
	_box(Vector3(1.4, 0.7, 1.4), Vector3(0, 0.35, 0), _mat("stone"))
	_box(Vector3(1.15, 0.12, 1.15), Vector3(0, 0.72, 0), _mat("mud"), false)
	for i in range(7):
		var a := TAU * float(i) / 7.0
		_sphere(0.24, Vector3(cos(a) * 0.3, 0.95 + sin(a * 2.0) * 0.1, sin(a) * 0.3), _mat("leaf"))
	# brass lamp at the north edge of the courtyard
	_cyl(0.03, 1.5, Vector3(0, 0.75, -5.4), _mat("brass"))
	_cyl(0.18, 0.06, Vector3(0, 1.5, -5.4), _mat("brass"))
	for i in range(5):
		var a := TAU * float(i) / 5.0
		_sphere(0.035, Vector3(cos(a) * 0.13, 1.58, -5.4 + sin(a) * 0.13), _mat("flame"))
	var l := OmniLight3D.new()
	l.position = Vector3(0, 1.9, -5.4)
	l.light_color = Color(1.0, 0.62, 0.28)
	l.light_energy = 1.2
	l.omni_range = 8.0
	add_child(l)
	flicker_lights.append(l)

func _pillar(p: Vector3) -> void:
	_box(Vector3(0.42, 0.22, 0.42), p + Vector3(0, 0.11, 0), _mat("stone"))
	_cyl(0.15, 3.8, p + Vector3(0, 2.0, 0), _mat("teak"), null, 0.13)
	_box(Vector3(0.4, 0.18, 0.4), p + Vector3(0, 3.95, 0), _mat("teak"))

# ------------------------------------------------------------------ stairs / upper shell
func _stairs() -> void:
	var steps := 22
	var rise := 4.4 / float(steps)
	var run := 9.0 / float(steps)
	for i in range(steps):
		var top := float(i + 1) * rise
		var z := 8.0 - (float(i) + 0.5) * run
		_box(Vector3(1.8, rise, run), Vector3(8.1, top - rise * 0.5, z), _mat("teak"), false)
		_box(Vector3(1.8, 0.03, run * 0.9), Vector3(8.1, top + 0.015, z), _mat("darkwood"), false)
	# invisible ramp collider, aligned with the average of the treads
	var ramp := StaticBody3D.new()
	ramp.collision_layer = 1
	ramp.collision_mask = 0
	var cs := CollisionShape3D.new()
	var sh := BoxShape3D.new()
	var angle := atan2(4.4, 9.0)
	sh.size = Vector3(1.8, 0.25, sqrt(4.4 * 4.4 + 9.0 * 9.0))
	cs.shape = sh
	ramp.add_child(cs)
	ramp.position = Vector3(8.1, 2.14, 3.5)
	ramp.rotation = Vector3(angle, 0, 0)
	add_child(ramp)
	# solid balustrade on the open west side of the flight, so a player cannot
	# walk off the edge onto the veranda four metres below
	var guard := StaticBody3D.new()
	guard.collision_layer = 1
	guard.collision_mask = 0
	var gcs := CollisionShape3D.new()
	var gsh := BoxShape3D.new()
	gsh.size = Vector3(0.12, 1.0, sqrt(4.4 * 4.4 + 9.0 * 9.0))
	gcs.shape = gsh
	guard.add_child(gcs)
	guard.position = Vector3(7.16, 2.14, 3.5) + Vector3(0, cos(angle), sin(angle)) * 0.5
	guard.rotation = Vector3(angle, 0, 0)
	add_child(guard)
	# landing at the top of the stairs
	_box(Vector3(1.8, 0.2, 1.3), Vector3(8.1, UP_Y - 0.1, -1.65), _mat("woodfloor"))
	# parapets around the landing: north drop and the west corner
	_box(Vector3(1.9, 1.05, 0.12), Vector3(8.1, UP_Y + 0.52, -2.3), _mat("darkwood"))
	_box(Vector3(0.12, 1.05, 1.35), Vector3(7.16, UP_Y + 0.52, -1.62), _mat("darkwood"))
	# rails
	for side: float in [-1.0, 1.0]:
		var x: float = 8.1 + side * 0.95
		var prev := Vector3(x, 0.9, 8.0)
		for i in range(12):
			var z := 8.0 - float(i) * 0.75
			var y := (8.0 - z) / 9.0 * 4.4
			_box(Vector3(0.07, 0.95, 0.07), Vector3(x, y + 0.48, z), _mat("darkwood"), false)
			if i > 0:
				var mid := (prev + Vector3(x, y + 0.98, z)) * 0.5
				var len := prev.distance_to(Vector3(x, y + 0.98, z))
				var ang := atan2(4.4 / 12.0, 0.75)
				_box(Vector3(0.06, 0.06, len), mid, _mat("darkwood"), false, Vector3(ang, 0, 0))
			prev = Vector3(x, y + 0.98, z)
	# high roof above the stairwell
	_box(Vector3(3.0, 0.16, 11.5), Vector3(7.5, 8.4, 3.0), _mat("roof"), false)
	_cyl(0.02, 1.2, Vector3(8.1, 7.4, 3.0), _mat("iron"))
	_flame(Vector3(8.1, 6.8, 3.0), 7.0)
	stair_light = OmniLight3D.new()
	stair_light.position = Vector3(8.1, 6.7, 3.0)
	stair_light.light_color = Color(1.0, 0.6, 0.28)
	stair_light.light_energy = 1.0
	stair_light.omni_range = 7.0
	add_child(stair_light)
	flicker_lights.append(stair_light)

func _upper_shell() -> void:
	# floor / lid
	_floor_rect(9, 24, -10, 10, "woodfloor", UP_Y, 0.22)
	_ceil_rect(9, 24, -10, 10, 8.2, "darkwood")
	_wall_x(9, -10, 10, [[-2.0, -0.5, 2.4]], "plaster", 3.8, UP_Y)
	_wall_x(24, -10, 10, [], "plaster", 3.8, UP_Y)
	_wall_z(-10, 9, 24, [], "plaster", 3.8, UP_Y)
	_wall_z(10, 9, 24, [], "plaster", 3.8, UP_Y)
	# upper door
	upper_door_mesh = _box(Vector3(0.12, 2.4, 1.5), Vector3(8.98, UP_Y + 1.2, -1.25), _mat("teak"), false)
	var body := StaticBody3D.new()
	body.collision_layer = 1
	body.collision_mask = 0
	var cs := CollisionShape3D.new()
	var sh := BoxShape3D.new()
	sh.size = Vector3(0.25, 2.45, 1.55)
	cs.shape = sh
	body.add_child(cs)
	body.position = Vector3(8.98, UP_Y + 1.2, -1.25)
	add_child(body)
	upper_door_body = body
	_cyl(0.035, 0.2, Vector3(8.9, UP_Y + 1.1, -0.65), _mat("brass"), null, -1.0, Vector3(0, 0, PI * 0.5))
	upper_door_interact = _interact(Vector3(8.65, UP_Y + 1.2, -1.25), Vector3(0.6, 2.4, 1.7),
		"Unlock the upper room", "door", "upper", {
			"requires": "item_iron_key",
			"locked": "The upper door is locked. The keyhole is old and green.",
		})
	# a plaque by the stairs
	_label("UPPER ROOM", Vector3(8.72, UP_Y + 2.7, -1.25), Vector3(0, -PI * 0.5, 0), 20, Color(0.62, 0.52, 0.38))

# ------------------------------------------------------------------ doors
func _doors() -> void:
	# front double door
	front_door_mesh = Node3D.new()
	front_door_mesh.position = Vector3(0, 0, 19.78)
	add_child(front_door_mesh)
	for sx in [-0.79, 0.79]:
		_box(Vector3(1.55, 2.72, 0.1), Vector3(sx, 1.36, 0), _mat("teak"), false, Vector3.ZERO, front_door_mesh)
		_box(Vector3(0.06, 2.5, 0.14), Vector3(sx + (0.6 if sx < 0 else -0.6), 1.35, 0.0), _mat("darkwood"), false, Vector3.ZERO, front_door_mesh)
		_sphere(0.045, Vector3(sx + (0.55 if sx < 0 else -0.55), 1.3, 0.09), _mat("brass"), front_door_mesh)
	# front collider stays even when the door is bricked over
	_box(Vector3(3.3, 2.9, 0.2), Vector3(0, 1.45, 19.9), _mat("teak"), true, Vector3.ZERO, null, false)
	# hide the duplicate visible body of the collider? the box above is the visual too.
	front_interact = _interact(Vector3(0, 1.4, 19.35), Vector3(3.4, 2.9, 0.7),
		"Try the front door", "front_door")
	# brick fill, hidden until chapter five
	front_brick = Node3D.new()
	front_brick.position = Vector3(0, 0, 19.82)
	front_brick.visible = false
	add_child(front_brick)
	for r in range(9):
		for c in range(5):
			var off := 0.0 if r % 2 == 0 else 0.16
			var b := _box(Vector3(0.62, 0.26, 0.1), Vector3(-1.28 + c * 0.64 + off, 0.22 + r * 0.28, 0), _mat("brick"), false)
			reparent_node(b, front_brick)
	# rear service door
	_box(Vector3(0.12, 2.3, 1.5), Vector3(23.94, 1.15, 14.8), _mat("darkwood"))
	for y in [0.5, 1.8]:
		_box(Vector3(0.15, 0.08, 1.58), Vector3(23.93, y, 14.8), _mat("iron"), false)
	rear_interact = _interact(Vector3(23.62, 1.2, 14.8), Vector3(0.55, 2.4, 1.75),
		"Open the rear door", "rear_door", "", {
			"requires": "item_rear_key",
			"locked": "The rear door is locked. The keyhole is worn bright.",
		})
	_label("SERVICE", Vector3(23.75, 2.55, 14.8), Vector3(0, -PI * 0.5, 0), 14, Color(0.55, 0.45, 0.3))
	# the thirteenth door, hidden at first
	door13_node = Node3D.new()
	door13_node.position = Vector3(0, 0, -20.05)
	door13_node.visible = false
	add_child(door13_node)
	var tall := _box(Vector3(2.9, 3.5, 0.16), Vector3(0, 1.75, 0), _mat("black"), false, Vector3.ZERO, door13_node)
	var frame_m := _mat("darkwood")
	_box(Vector3(3.4, 0.18, 0.3), Vector3(0, 3.62, 0.02), frame_m, false, Vector3.ZERO, door13_node)
	_box(Vector3(0.22, 3.7, 0.32), Vector3(-1.55, 1.85, 0.02), frame_m, false, Vector3.ZERO, door13_node)
	_box(Vector3(0.22, 3.7, 0.32), Vector3(1.55, 1.85, 0.02), frame_m, false, Vector3.ZERO, door13_node)
	_sphere(0.05, Vector3(0.85, 1.55, 0.12), _mat("brass"), door13_node)
	for i in range(5):
		_sphere(0.025, Vector3(-0.9 + i * 0.45, 2.6, 0.1), _mat("brass"), door13_node)
	var dc := StaticBody3D.new()
	dc.collision_layer = 1
	dc.collision_mask = 0
	var dcs := CollisionShape3D.new()
	var dsh := BoxShape3D.new()
	dsh.size = Vector3(3.0, 3.5, 0.3)
	dcs.shape = dsh
	dc.add_child(dcs)
	dc.position = Vector3(0, 1.75, 0)
	door13_node.add_child(dc)
	door13_interact = _interact(Vector3(0, 1.7, -19.6), Vector3(3.2, 3.5, 0.8),
		"Open the thirteenth door", "thirteenth", "", {"disabled": true})
	door13_light = OmniLight3D.new()
	door13_light.position = Vector3(0, 2.2, -18.9)
	door13_light.light_color = Color(0.65, 0.09, 0.06)
	door13_light.light_energy = 0.0
	door13_light.omni_range = 5.0
	add_child(door13_light)

func reparent_node(n: Node, p: Node) -> void:
	if n.get_parent() != null:
		n.get_parent().remove_child(n)
	p.add_child(n)

# ------------------------------------------------------------------ furniture
func _chair(pos: Vector3, rot_y := 0.0, mat := "teak") -> void:
	var root := Node3D.new()
	root.position = pos
	root.rotation.y = rot_y
	add_child(root)
	_box(Vector3(0.46, 0.06, 0.46), Vector3(0, 0.45, 0), _mat(mat), false)
	for sx in [-0.19, 0.19]:
		for sz in [-0.19, 0.19]:
			_box(Vector3(0.05, 0.45, 0.05), Vector3(sx, 0.225, sz), _mat(mat), false)
	_box(Vector3(0.46, 0.55, 0.05), Vector3(0, 0.75, 0.21), _mat(mat), false)
	for i in range(2):
		_box(Vector3(0.05, 0.5, 0.04), Vector3(-0.12 + i * 0.24, 0.76, 0.235), _mat(mat), false)

func _table(pos: Vector3, sx: float, sz: float, rot_y := 0.0, mat := "teak") -> void:
	var root := Node3D.new()
	root.position = pos
	root.rotation.y = rot_y
	add_child(root)
	_box(Vector3(sx, 0.08, sz), Vector3(0, 0.78, 0), _mat(mat), false)
	for x in [-sx * 0.42, sx * 0.42]:
		for z in [-sz * 0.38, sz * 0.38]:
			_box(Vector3(0.09, 0.76, 0.09), Vector3(x, 0.38, z), _mat(mat), false)

func _shelf(pos: Vector3, rot_y: float, w: float, h: float, d: float, shelves: int, books := true, parent: Node3D = null) -> void:
	var root := Node3D.new()
	root.position = pos
	root.rotation.y = rot_y
	if parent == null:
		add_child(root)
	else:
		parent.add_child(root)
	_box(Vector3(w, h, d), Vector3(0, h * 0.5, -d * 0.5 + 0.02), _mat("darkwood"), false)
	for i in range(shelves + 1):
		var y := 0.08 + float(i) * (h - 0.16) / float(shelves)
		_box(Vector3(w - 0.06, 0.04, d), Vector3(0, y, 0), _mat("teak"), false)
	if books:
		for i in range(shelves):
			var y := 0.12 + float(i) * (h - 0.16) / float(shelves)
			var x := -w * 0.5 + 0.12
			while x < w * 0.5 - 0.12:
				var bw := _rng.randf_range(0.05, 0.11)
				var bh := _rng.randf_range(0.17, 0.27)
				var bm: String = "book_" + str(["a", "b", "c", "d", "e"][_rng.randi_range(0, 4)])
				_box(Vector3(bw, bh, d * 0.7), Vector3(x, y + bh * 0.5, 0.02), _mat(bm), false, Vector3(0, 0, _rng.randf_range(-0.04, 0.04)))
				x += bw + 0.012

func _bed(pos: Vector3) -> void:
	var root := Node3D.new()
	root.position = pos
	add_child(root)
	_box(Vector3(2.35, 0.25, 4.6), Vector3(0, 0.3, 0), _mat("darkwood"), false)
	_box(Vector3(2.15, 0.28, 4.2), Vector3(0, 0.55, -0.08), _mat("fabric_cream"), false)
	_box(Vector3(2.2, 0.12, 2.9), Vector3(0, 0.72, 0.45), _mat("fabric_red"), false)
	_box(Vector3(1.75, 0.18, 0.85), Vector3(0, 0.78, -1.55), _mat("white_cloth"), false)
	_box(Vector3(2.5, 1.5, 0.14), Vector3(0, 1.0, -2.32), _mat("darkwood"), false)
	for sx in [-1.15, 1.15]:
		_box(Vector3(0.16, 1.0, 0.16), Vector3(sx, 0.5, -2.3), _mat("darkwood"), false)
	# carved headboard squares
	for i in range(5):
		_box(Vector3(0.3, 0.3, 0.05), Vector3(-0.8 + i * 0.4, 1.1, -2.24), _mat("teak"), false)

func _lamp_hang(pos: Vector3, energy := 0.9, color := Color(1.0, 0.62, 0.3), range_m := 7.0) -> OmniLight3D:
	_cyl(0.012, 0.9, pos + Vector3(0, 0.45, 0), _mat("iron"))
	_cyl(0.25, 0.18, pos, _mat("brass"), null, 0.08)
	_sphere(0.09, pos + Vector3(0, -0.16, 0), _mat("flame"))
	var l := OmniLight3D.new()
	l.position = pos + Vector3(0, -0.18, 0)
	l.light_color = color
	l.light_energy = energy
	l.omni_range = range_m
	add_child(l)
	flicker_lights.append(l)
	return l

func _flame(pos: Vector3, energy := 4.0) -> void:
	_sphere(0.035, pos, _mat("flame"))
	var l := OmniLight3D.new()
	l.position = pos + Vector3(0, 0.12, 0)
	l.light_color = Color(1.0, 0.56, 0.2)
	l.light_energy = energy
	l.omni_range = 3.2
	add_child(l)
	flicker_lights.append(l)

func _pot(pos: Vector3, r := 0.22, h := 0.35) -> void:
	_cyl(r, h, pos + Vector3(0, h * 0.5, 0), _mat("clay"), null, r * 0.7)

func _trunk(pos: Vector3, sx := 1.3, sy := 0.6, sz := 0.75) -> void:
	_box(Vector3(sx, sy, sz), pos + Vector3(0, sy * 0.5, 0), _mat("darkwood"))
	for x in [-sx * 0.36, sx * 0.36]:
		_box(Vector3(0.05, sy + 0.04, sz + 0.04), pos + Vector3(x, sy * 0.5, 0), _mat("iron"), false)
	_box(Vector3(0.1, 0.14, 0.1), pos + Vector3(0, sy * 0.5, sz * 0.5 + 0.02), _mat("brass"), false)

func _rug(pos: Vector3, sx: float, sz: float, mat := "fabric_red") -> void:
	_box(Vector3(sx, 0.012, sz), pos + Vector3(0, 0.012, 0), _mat(mat), false)

func _window(pos: Vector3, rot_y: float, sx := 1.4, sy := 1.6) -> void:
	var root := Node3D.new()
	root.position = pos
	root.rotation.y = rot_y
	add_child(root)
	_box(Vector3(sx, sy, 0.08), Vector3(0, 0, 0.02), _mat("window"), false)
	_box(Vector3(sx + 0.14, 0.08, 0.12), Vector3(0, sy * 0.5, 0), _mat("darkwood"), false)
	_box(Vector3(sx + 0.14, 0.08, 0.12), Vector3(0, -sy * 0.5, 0), _mat("darkwood"), false)
	_box(Vector3(0.08, sy, 0.12), Vector3(-sx * 0.5, 0, 0), _mat("darkwood"), false)
	_box(Vector3(0.08, sy, 0.12), Vector3(sx * 0.5, 0, 0), _mat("darkwood"), false)
	_box(Vector3(0.05, sy, 0.09), Vector3(0, 0, 0.03), _mat("darkwood"), false)
	_box(Vector3(sx, 0.05, 0.09), Vector3(0, 0, 0.03), _mat("darkwood"), false)

func _portrait(pos: Vector3, rot_y: float, tex_path: String, sx := 1.5, sy := 1.9) -> void:
	var root := Node3D.new()
	root.position = pos
	root.rotation.y = rot_y
	add_child(root)
	var pm := MeshInstance3D.new()
	var q := PlaneMesh.new()
	q.size = Vector2(sx, sy)
	pm.mesh = q
	pm.material_override = Mats.photo(tex_path, 0.12)
	pm.position = Vector3(0, 0, 0.035)
	root.add_child(pm)
	var fm := _mat("darkwood")
	_box(Vector3(sx + 0.16, 0.08, 0.08), Vector3(0, sy * 0.5 + 0.04, 0), fm, false, Vector3.ZERO, root)
	_box(Vector3(sx + 0.16, 0.08, 0.08), Vector3(0, -sy * 0.5 - 0.04, 0), fm, false, Vector3.ZERO, root)
	_box(Vector3(0.08, sy, 0.08), Vector3(-sx * 0.5 - 0.04, 0, 0), fm, false, Vector3.ZERO, root)
	_box(Vector3(0.08, sy, 0.08), Vector3(sx * 0.5 + 0.04, 0, 0), fm, false, Vector3.ZERO, root)

func _clock(pos: Vector3, rot_y: float) -> void:
	var root := Node3D.new()
	root.position = pos
	root.rotation.y = rot_y
	add_child(root)
	_box(Vector3(0.7, 2.5, 0.42), Vector3(0, 1.25, 0), _mat("darkwood"), false, Vector3.ZERO, root)
	_box(Vector3(0.78, 0.16, 0.5), Vector3(0, 2.55, 0), _mat("darkwood"), false, Vector3.ZERO, root)
	_cyl(0.24, 0.05, Vector3(0, 2.05, 0.24), _mat("brass"), root, -1.0, Vector3(PI * 0.5, 0, 0))
	_box(Vector3(0.03, 0.19, 0.02), Vector3(0, 2.1, 0.28), _mat("black"), false, Vector3(0, 0, -0.5), root)
	_box(Vector3(0.02, 0.13, 0.02), Vector3(0.05, 2.0, 0.28), _mat("black"), false, Vector3(0, 0, 1.1), root)
	_box(Vector3(0.42, 0.85, 0.05), Vector3(0, 1.25, 0.22), _mat("black"), false, Vector3.ZERO, root)
	_cyl(0.03, 0.55, Vector3(0, 1.15, 0.22), _mat("brass"), root)

func _covered_mirror(pos: Vector3, rot_y: float) -> void:
	var root := Node3D.new()
	root.position = pos
	root.rotation.y = rot_y
	add_child(root)
	_box(Vector3(1.1, 2.2, 0.08), Vector3(0, 0, 0), _mat("darkwood"), false, Vector3.ZERO, root)
	_box(Vector3(0.95, 2.0, 0.06), Vector3(0, 0, 0.06), _mat("mirror"), false, Vector3.ZERO, root)
	_box(Vector3(1.12, 1.4, 0.05), Vector3(0, 0.35, 0.1), _mat("white_cloth"), false, Vector3.ZERO, root)

func _shrine(pos: Vector3) -> void:
	_box(Vector3(2.4, 0.35, 1.1), pos + Vector3(0, 0.18, 0), _mat("stone"))
	_box(Vector3(1.6, 0.9, 0.6), pos + Vector3(0, 0.7, -0.2), _mat("darkwood"))
	_cyl(0.16, 0.5, pos + Vector3(0, 1.3, 0.15), _mat("brass"), null, 0.05)
	for i in range(3):
		_flame(pos + Vector3(-0.1 + i * 0.1, 1.6, 0.15), 4.0)
	for i in range(4):
		_pot(pos + Vector3(-0.7 + i * 0.25, 0.35, 0.35), 0.1, 0.2)

# ------------------------------------------------------------------ public wing
func _furnish_public() -> void:
	# Entrance: the letter has been set out for you.
	_rug(Vector3(0, 0, 16.2), 3.4, 5.2, "fabric_red")
	_table(Vector3(-2.15, 0, 13.0), 1.7, 0.6, 0.0, "teak")
	_interact(Vector3(-2.15, 1.0, 13.0), Vector3(1.9, 1.4, 0.95),
		"Read the letter", "document", "doc_letter")
	_pot(Vector3(2.55, 0, 19.2), 0.24, 0.4)
	_cyl(0.03, 1.75, Vector3(2.4, 0.88, 18.0), _mat("bamboo"))
	for i in range(4):
		_cyl(0.018, 1.5, Vector3(2.25 + i * 0.09, 1.0, 18.0), _mat("bamboo"),
			null, 0.014, Vector3(0, 0, 0.05 * float(i - 2)))
	_label("ENTRANCE", Vector3(-2.9, 2.55, 15.6), Vector3(0, -PI * 0.5, 0), 16,
		Color(0.55, 0.45, 0.32))

	# Family Hall: the photograph and the clock that will not stay stopped.
	_rug(Vector3(-6.0, 0, 14.5), 4.6, 5.0, "fabric_teal")
	_portrait(Vector3(-8.82, 2.05, 14.5), PI * 0.5,
		"res://assets/generated/photos/family_portrait.png", 1.75, 2.15)
	_interact(Vector3(-8.45, 1.95, 14.5), Vector3(0.5, 2.4, 2.3),
		"Study the family portrait", "document", "doc_family_portrait")
	_clock(Vector3(-8.55, 0, 18.3), PI * 0.5)
	_interact(Vector3(-8.2, 1.3, 18.3), Vector3(0.55, 2.6, 1.0),
		"Look at the clock", "document", "doc_clock")
	_table(Vector3(-6.0, 0, 14.2), 2.7, 1.25, 0.0, "teak")
	_chair(Vector3(-6.0, 0, 16.1), PI)
	_chair(Vector3(-6.0, 0, 12.3), 0.0)
	_chair(Vector3(-7.6, 0, 14.2), -PI * 0.5)
	_chair(Vector3(-4.4, 0, 14.2), PI * 0.5)
	_lamp_hang(Vector3(-6.0, 3.15, 14.3), 0.75, Color(1.0, 0.64, 0.32), 6.5)
	_window(Vector3(-8.86, 1.9, 11.2), PI * 0.5, 1.2, 1.5)

	# Empty Room: one chair, turned to the wall.
	_rug(Vector3(6.0, 0, 14.6), 3.6, 4.4, "fabric_cream")
	_chair(Vector3(6.0, 0, 14.6), PI * 0.5, "darkwood")
	_box(Vector3(0.02, 1.35, 1.0), Vector3(3.04, 1.55, 14.6), _mat("plaster_dark"), false)
	_interact(Vector3(6.0, 1.05, 14.4), Vector3(1.5, 1.7, 1.6),
		"Examine the chair", "chair")
	chair_key = Node3D.new()
	chair_key.position = Vector3(6.0, 0.03, 14.95)
	chair_key.visible = false
	add_child(chair_key)
	_box(Vector3(0.24, 0.02, 0.035), Vector3.ZERO, _mat("brass"), false, Vector3.ZERO, chair_key)
	_box(Vector3(0.06, 0.02, 0.09), Vector3(0.12, 0.0, 0.0), _mat("brass"), false, Vector3.ZERO, chair_key)
	_cyl(0.035, 0.015, Vector3(-0.13, 0.0, 0.0), _mat("brass"), chair_key, -1.0, Vector3.ZERO)
	_window(Vector3(8.86, 1.95, 11.0), -PI * 0.5, 1.2, 1.5)
	_table(Vector3(7.7, 0, 18.8), 1.15, 0.8, 0.0, "darkwood")
	_pot(Vector3(4.0, 0, 18.6), 0.2, 0.32)
	_label("THE EMPTY ROOM", Vector3(5.9, 2.7, 9.25), Vector3(0, 0, 0), 16,
		Color(0.52, 0.44, 0.34))

# ------------------------------------------------------------------ east wing
func _furnish_east() -> void:
	# Kitchen
	_box(Vector3(8.6, 0.9, 0.72), Vector3(13.6, 0.45, 19.52), _mat("darkwood"))
	_box(Vector3(8.8, 0.08, 0.82), Vector3(13.6, 0.94, 19.52), _mat("stone"), false)
	_box(Vector3(2.6, 1.5, 1.1), Vector3(20.8, 0.75, 19.4), _mat("laterite"))
	_box(Vector3(1.4, 0.7, 0.8), Vector3(20.8, 0.4, 19.2), _mat("black"), false)
	_flame(Vector3(20.8, 0.42, 19.2), 2.6)
	_pot(Vector3(20.8, 0.85, 19.2), 0.3, 0.26)
	_cyl(0.19, 0.06, Vector3(20.8, 1.14, 19.2), _mat("brass"), null, 0.22)
	for i in range(4):
		_cyl(0.14, 0.24, Vector3(22.2 - i * 0.34, 1.5, 19.7), _mat("clay"),
			null, 0.1, Vector3(PI * 0.5, 0, 0))
	_cyl(0.16, 0.4, Vector3(14.0, 1.14, 19.3), _mat("clay"), null, 0.13)
	_cyl(0.17, 0.05, Vector3(14.0, 1.36, 19.3), _mat("clay_dark"), null, 0.16)
	_interact(Vector3(14.0, 1.2, 19.05), Vector3(0.6, 0.7, 0.6),
		"Open the rice jar", "rice_jar")
	_table(Vector3(12.4, 0, 13.6), 2.3, 1.2, 0.0, "teak")
	_chair(Vector3(12.4, 0, 12.2), 0.0)
	_chair(Vector3(12.4, 0, 15.0), PI)
	_box(Vector3(0.9, 1.3, 0.45), Vector3(22.9, 0.65, 12.0), _mat("darkwood"))
	_label("KITCHEN", Vector3(9.3, 2.75, 17.0), Vector3(0, PI * 0.5, 0), 16,
		Color(0.52, 0.43, 0.31))

	# Dining: thirteen places.
	_rug(Vector3(16.5, 0, 5.0), 9.0, 7.0, "fabric_red")
	_table(Vector3(16.5, 0, 5.0), 8.6, 2.05, 0.0, "darkwood")
	for i in range(13):
		var side := 1.0 if i < 7 else -1.0
		var idx := i if i < 7 else i - 7
		var count := 7 if i < 7 else 6
		var x := 12.9 + float(idx) * (7.2 / float(count - 1))
		var z := 5.0 + side * 1.0
		_cyl(0.23, 0.025, Vector3(x, 0.825, z), _mat("leaf"), null, 0.23)
		_cyl(0.075, 0.14, Vector3(x + 0.34, 0.9, z), _mat("brass"), null, 0.055)
		_box(Vector3(0.26, 0.02, 0.3), Vector3(x + 0.68, 0.84, z), _mat("fabric_cream"), false)
		_chair(Vector3(x, 0, 5.0 + side * 2.15), PI if side > 0.0 else 0.0)
	_interact(Vector3(16.5, 1.0, 5.0), Vector3(8.4, 1.4, 3.0),
		"Count the places", "document", "doc_thirteen_places")
	_cyl(0.22, 0.42, Vector3(16.5, 1.06, 5.0), _mat("brass"), null, 0.16)
	for i in range(3):
		_cyl(0.03, 0.6, Vector3(16.5, 1.55, 5.0), _mat("white_cloth"), null, 0.03,
			Vector3(0.2 * float(i - 1), 0, 0.2 * float(i - 1)))
	_lamp_hang(Vector3(16.5, 3.2, 5.0), 0.8, Color(1.0, 0.6, 0.28), 9.0)
	_box(Vector3(0.9, 1.2, 3.4), Vector3(23.4, 0.6, 5.0), _mat("darkwood"))
	_label("DINING", Vector3(9.28, 2.8, 7.0), Vector3(0, PI * 0.5, 0), 16,
		Color(0.54, 0.44, 0.32))

	# Study: the locked drawer and the sealed door.
	_table(Vector3(13.6, 0, -5.3), 2.8, 1.3, 0.0, "darkwood")
	_chair(Vector3(13.6, 0, -3.7), PI)
	_box(Vector3(0.9, 0.5, 1.35), Vector3(13.6, 0.5, -5.3), _mat("darkwood"))
	_interact(Vector3(13.6, 0.62, -4.62), Vector3(1.0, 0.55, 0.35),
		"Open the desk drawer", "study_drawer", "", {
			"requires": "item_brass_key",
			"locked": "The drawer is locked. The brass keyhole is tiny and bright.",
		})
	_shelf(Vector3(21.4, 0, -19.45), 0.0, 4.4, 2.7, 0.45, 5)
	_shelf(Vector3(23.35, 0, -12.0), -PI * 0.5, 5.2, 2.7, 0.45, 5)
	_box(Vector3(1.2, 0.9, 0.7), Vector3(19.2, 0.45, -7.5), _mat("darkwood"))
	_cyl(0.22, 0.35, Vector3(19.2, 1.0, -7.5), _mat("brass"), null, 0.1)
	_chair(Vector3(19.2, 0, -6.2), PI)
	_lamp_hang(Vector3(13.6, 3.0, -5.3), 0.85, Color(1.0, 0.66, 0.34), 7.5)
	# the sealed room, bricked from this side too
	_box(Vector3(0.1, 2.5, 1.5), Vector3(9.18, 1.25, -13.0), _mat("brick"), false)
	_box(Vector3(0.14, 0.12, 1.7), Vector3(9.14, 2.55, -13.0), _mat("darkwood"), false)
	_interact(Vector3(9.45, 1.3, -13.0), Vector3(0.45, 2.5, 1.7),
		"Try the other door", "document", "doc_brickdoor")
	_label("STUDY", Vector3(9.3, 2.8, -8.0), Vector3(0, PI * 0.5, 0), 16,
		Color(0.52, 0.43, 0.31))

# ------------------------------------------------------------------ north wing
func _furnish_north() -> void:
	# Library
	_rug(Vector3(-5.4, 0, -14.2), 4.4, 4.2, "fabric_teal")
	for i in range(3):
		_shelf(Vector3(-8.62, 0, -18.0 + i * 3.2), PI * 0.5, 3.0, 2.8, 0.45, 5)
	_shelf(Vector3(-5.2, 0, -19.45), 0.0, 5.4, 2.8, 0.45, 5)
	_table(Vector3(-5.2, 0, -14.0), 2.6, 1.3, 0.0, "darkwood")
	_chair(Vector3(-5.2, 0, -12.4), 0.0)
	_chair(Vector3(-5.2, 0, -15.6), PI)
	_interact(Vector3(-5.2, 0.95, -14.0), Vector3(2.8, 1.1, 1.5),
		"Open the house register", "document", "doc_register")
	_box(Vector3(0.6, 0.18, 0.46), Vector3(-5.9, 0.86, -13.9), _mat("book_a"), false)
	_box(Vector3(0.55, 0.14, 0.42), Vector3(-5.8, 1.02, -13.95), _mat("book_c"), false, Vector3(0, 0.2, 0))
	_lamp_hang(Vector3(-5.2, 3.05, -14.0), 0.7, Color(1.0, 0.68, 0.36), 6.5)
	_label("LIBRARY", Vector3(-2.35, 2.7, -10.8), Vector3(0, -PI * 0.5, 0), 16,
		Color(0.54, 0.44, 0.32))

	# North corridor: the blank wall that will become a door.
	for z in [-12.0, -17.0]:
		_cyl(0.02, 0.5, Vector3(-1.86, 2.5, z), _mat("iron"))
		_flame(Vector3(-1.78, 2.28, z), 3.0)
	_box(Vector3(0.08, 2.45, 1.45), Vector3(1.94, 1.22, -13.2), _mat("brick"), false)
	_box(Vector3(0.1, 0.14, 1.6), Vector3(1.9, 2.5, -13.2), _mat("darkwood"), false)
	_box(Vector3(0.1, 0.14, 1.6), Vector3(1.9, 2.5, -13.2), _mat("darkwood"), false)
	_interact(Vector3(1.65, 1.3, -13.2), Vector3(0.45, 2.45, 1.6),
		"Try the sealed door", "document", "doc_brickdoor")
	_label("SEALED", Vector3(1.68, 2.85, -13.2), Vector3(0, PI * 0.5, 0), 13,
		Color(0.42, 0.33, 0.24))
	# faint chalk circle where the thirteenth door is not
	_box(Vector3(3.0, 0.02, 0.02), Vector3(0, 0.012, -19.86), _mat("white_cloth"), false)
	_box(Vector3(0.02, 0.02, 0.02), Vector3(0, 0.012, -19.86), _mat("white_cloth"), false)

# ------------------------------------------------------------------ west wing
func _furnish_west() -> void:
	# Bedroom
	_rug(Vector3(-18.0, 0, -16.0), 5.4, 5.4, "fabric_red")
	_bed(Vector3(-18.2, 0, -17.1))
	_box(Vector3(0.7, 0.62, 0.7), Vector3(-15.9, 0.31, -19.25), _mat("teak"))
	_box(Vector3(0.32, 0.24, 0.32), Vector3(-15.9, 0.72, -19.25), _mat("iron"), false)
	_interact(Vector3(-15.9, 0.85, -18.9), Vector3(0.8, 0.8, 0.8),
		"Examine the nightstand", "document", "doc_watch")
	_interact(Vector3(-18.2, 1.0, -16.4), Vector3(2.5, 1.2, 2.2),
		"Touch the bed", "document", "doc_bedroom")
	_covered_mirror(Vector3(-23.6, 1.25, -13.4), PI * 0.5)
	_interact(Vector3(-23.15, 1.3, -13.4), Vector3(0.6, 2.4, 1.4),
		"Study the covered mirror", "document", "doc_mirror")
	_box(Vector3(0.34, 0.12, 0.7), Vector3(-18.4, 0.07, -13.2), _mat("teak"), false)
	_box(Vector3(0.04, 0.5, 0.04), Vector3(-18.4, 0.35, -13.2), _mat("teak"), false)
	_box(Vector3(0.26, 0.2, 0.05), Vector3(-18.4, 0.5, -13.0), _mat("white_cloth"), false)
	_interact(Vector3(-18.4, 0.5, -13.2), Vector3(0.6, 0.7, 0.9),
		"Pick up the wooden boat", "document", "doc_toy")
	_box(Vector3(0.9, 2.2, 1.6), Vector3(-23.5, 1.1, -18.0), _mat("darkwood"))
	_window(Vector3(-23.86, 2.0, -15.0), PI * 0.5, 1.0, 1.4)
	_label("BEDROOM", Vector3(-9.3, 2.75, -17.0), Vector3(0, -PI * 0.5, 0), 16,
		Color(0.54, 0.44, 0.32))

	# Prayer room
	_shrine(Vector3(-20.0, 0, -5.0))
	_box(Vector3(0.06, 2.2, 2.6), Vector3(-23.9, 1.2, -5.0), _mat("laterite"), false)
	_interact(Vector3(-23.55, 1.35, -5.0), Vector3(0.55, 2.4, 2.8),
		"Study the markings", "document", "doc_markings")
	_pot(Vector3(-22.6, 0, -8.3), 0.26, 0.4)
	_pot(Vector3(-17.2, 0, -8.6), 0.22, 0.34)
	_lamp_hang(Vector3(-20.0, 3.0, -5.0), 0.6, Color(1.0, 0.55, 0.2), 6.0)
	_label("PRAYER", Vector3(-9.3, 2.75, -2.0), Vector3(0, -PI * 0.5, 0), 16,
		Color(0.5, 0.4, 0.29))

	# Storeroom
	_trunk(Vector3(-16.4, 0, 4.0), 1.5, 0.7, 0.85)
	_trunk(Vector3(-16.4, 0, 6.1), 1.2, 0.55, 0.7)
	_trunk(Vector3(-12.0, 0, 8.5), 1.1, 0.6, 0.7)
	_interact(Vector3(-16.4, 0.95, 4.0), Vector3(1.6, 0.9, 1.0),
		"Open the iron-bound trunk", "storeroom_trunk")
	for i in range(16):
		var x := -23.85
		var z := 1.2 + float(i % 8) * 1.05
		var y := 1.1 + float(i / 8) * 0.55
		_cyl(0.018, 0.24, Vector3(x, y, z), _mat("iron"))
		_cyl(0.05, 0.02, Vector3(x + 0.1, y - 0.1, z), _mat("brass"), null, -1.0,
			Vector3(0, 0, PI * 0.5))
	_interact(Vector3(-23.5, 1.25, 5.0), Vector3(0.55, 2.6, 8.2),
		"Study the wall of keys", "document", "doc_keys")
	_label("THE ROOM THAT IS NOT DRAWN", Vector3(-23.8, 2.5, 5.0), Vector3(0, PI * 0.5, 0), 12,
		Color(0.55, 0.45, 0.3))
	for i in range(5):
		_cyl(0.2, 0.5, Vector3(-11.4 + i * 0.55, 0.25, 1.0), _mat("clay"), null, 0.15)
	_shelf(Vector3(-10.4, 0, 9.6), 0.0, 2.6, 2.4, 0.4, 4, false)
	_label("STOREROOM", Vector3(-9.3, 2.75, 7.0), Vector3(0, -PI * 0.5, 0), 16,
		Color(0.5, 0.4, 0.29))

	# Portrait room
	_rug(Vector3(-16.5, 0, 15.0), 5.2, 4.8, "fabric_cream")
	var years := ["1932", "1948", "1961", "1979", "1994"]
	for i in range(5):
		var z := 11.5 + float(i) * 1.55
		_portrait(Vector3(-23.82, 2.1, z), PI * 0.5,
			"res://assets/generated/photos/portrait_%s.png" % years[i], 1.1, 1.45)
	# the sixth, empty frame
	_box(Vector3(0.1, 1.55, 1.2), Vector3(-23.82, 2.1, 19.1), _mat("darkwood"), false)
	_box(Vector3(0.06, 1.3, 0.95), Vector3(-23.75, 2.1, 19.1), _mat("mirror"), false)
	_interact(Vector3(-23.4, 2.0, 15.0), Vector3(0.6, 2.2, 8.0),
		"Study the portraits", "document", "doc_portraits")
	_table(Vector3(-17.0, 0, 15.0), 2.5, 1.2, 0.0, "darkwood")
	_chair(Vector3(-17.0, 0, 16.9), PI)
	_box(Vector3(0.55, 0.1, 0.42), Vector3(-17.2, 0.9, 15.0), _mat("paper"), false)
	_lamp_hang(Vector3(-18.6, 3.0, 15.0), 0.55, Color(1.0, 0.66, 0.36), 6.0)
	_label("PORTRAIT ROOM", Vector3(-9.3, 2.75, 17.0), Vector3(0, -PI * 0.5, 0), 16,
		Color(0.54, 0.44, 0.32))

# ------------------------------------------------------------------ upper floor
func _furnish_upper() -> void:
	_rug(Vector3(17.0, UP_Y, 0.0), 9.0, 8.0, "fabric_teal")
	for i in range(3):
		_shelf(Vector3(11.4 + i * 3.4, UP_Y, -9.45), 0.0, 3.0, 2.6, 0.45, 5)
		_shelf(Vector3(11.4 + i * 3.4, UP_Y, 9.45), PI, 3.0, 2.6, 0.45, 5)
	_table(Vector3(14.2, UP_Y, -5.4), 3.0, 1.3, 0.0, "darkwood")
	_chair(Vector3(14.2, UP_Y, -3.7), PI)
	_box(Vector3(0.7, 0.2, 0.5), Vector3(14.0, UP_Y + 0.9, -5.2), _mat("book_b"), false)
	_box(Vector3(0.62, 0.16, 0.46), Vector3(14.0, UP_Y + 1.06, -5.25), _mat("book_d"), false, Vector3(0, 0.18, 0))
	for i in range(6):
		_box(Vector3(0.5, 0.22, 0.34), Vector3(17.0 + float(i % 3) * 0.6, UP_Y + 0.11, -8.2 + floorf(float(i) / 3.0) * 0.5),
			_mat("paper"), false, Vector3(0, 0.12 * float(i), 0))
	_trunk(Vector3(20.6, UP_Y, 4.6), 1.4, 0.65, 0.8)
	_interact(Vector3(20.6, UP_Y + 0.9, 4.6), Vector3(1.5, 0.9, 0.9),
		"Open the archive chest", "upper_chest", "", {
			"requires": "item_iron_key",
			"locked": "The chest is bound in iron. The keyhole is old and green.",
		})
	# thirteen marks cut into the east wall
	for i in range(13):
		var z := -1.8 + float(i) * 0.3
		var h := 0.44 + 0.08 * float(i % 3)
		_box(Vector3(0.025, h, 0.035), Vector3(23.84, 5.7, z), _mat("black"), false)
	_interact(Vector3(23.5, 5.7, 0.0), Vector3(0.5, 2.6, 4.6),
		"Read the names", "document", "doc_names")
	_lamp_hang(Vector3(17.0, 7.35, 0.0), 0.55, Color(1.0, 0.62, 0.3), 10.0)
	_lamp_hang(Vector3(14.2, 7.2, -5.4), 0.7, Color(1.0, 0.68, 0.36), 6.0)
	_window(Vector3(23.86, UP_Y + 2.0, 6.8), -PI * 0.5, 1.6, 1.4)
	_label("ARCHIVE", Vector3(9.3, UP_Y + 2.6, 2.0), Vector3(0, PI * 0.5, 0), 15,
		Color(0.54, 0.44, 0.32))

# ------------------------------------------------------------------ practical light
func _lights() -> void:
	_lamp_hang(Vector3(0, 3.25, 16.0), 0.55, Color(1.0, 0.64, 0.32), 7.0)
	_lamp_hang(Vector3(6.0, 3.2, 15.0), 0.42, Color(1.0, 0.62, 0.3), 6.0)
	_lamp_hang(Vector3(13.2, 3.1, 17.4), 0.6, Color(1.0, 0.56, 0.24), 7.0)
	_lamp_hang(Vector3(-18.0, 3.15, -15.0), 0.5, Color(1.0, 0.62, 0.3), 7.0)
	_lamp_hang(Vector3(-16.0, 3.0, 5.5), 0.35, Color(1.0, 0.6, 0.28), 5.5)
	# cold fill from the courtyard so the veranda never goes fully black
	var moon := OmniLight3D.new()
	moon.position = Vector3(0, 3.6, 0)
	moon.light_color = Color(0.42, 0.55, 0.7)
	moon.light_energy = 0.55
	moon.omni_range = 20.0
	add_child(moon)

# ------------------------------------------------------------------ room sensors
func _rooms() -> void:
	_room("01", -3, 3, 9, 20)
	_room("02", -9, -3, 9, 20)
	_room("03", 9, 24, 10, 20)
	_room("04", 9, 24, 0, 10)
	_room("05", -9, -2, -20, -9)
	_room("06", 9, 24, -20, 0)
	_room("07", -24, -9, -20, -10)
	_room("08", -24, -9, 10, 20)
	_room("09", -24, -9, 0, 10)
	_room("10", -24, -9, -10, 0)
	_room("11", 9, 24, -10, 10, UP_Y, 8.0)
	_room("12", 3, 9, 9, 20)

# ------------------------------------------------------------------ thirteenth room
func _thirteenth_room() -> void:
	var cx := 304.5
	var cz := 4.0
	_floor_rect(300, 309, 0, 8, "floor")
	_ceil_rect(300, 309, 0, 8, 3.6, "darkwood")
	_wall_x(300, 0, 8, [], "plaster", 3.6)
	_wall_x(309, 0, 8, [], "plaster", 3.6)
	# the way you came in is only a door-shaped scar in the plaster: solid
	_wall_z(0, 300, 309, [], "plaster", 3.6)
	_wall_z(8, 300, 309, [], "plaster", 3.6)
	# a door that will not open from this side
	_box(Vector3(1.95, 2.45, 0.12), Vector3(cx, 1.22, 0.1), _mat("black"), false)
	_interact(Vector3(cx, 1.2, 0.42), Vector3(2.1, 2.5, 0.6),
		"Open the door you came through", "thirteenth_exit")
	_rug(Vector3(cx, 0, cz), 5.0, 4.6, "fabric_red")
	_table(Vector3(cx, 0, 5.15), 1.8, 1.0, 0.0, "darkwood")
	_chair(Vector3(cx, 0, 3.85), 0.0, "darkwood")
	_box(Vector3(0.5, 0.02, 0.36), Vector3(cx, 0.86, 5.0), _mat("paper"), false)
	photo_interact = _interact(Vector3(cx, 0.94, 5.0), Vector3(0.8, 0.45, 0.7),
		"Look at the photograph", "table_photo", "", {"disabled": true})
	_lamp_hang(Vector3(cx, 3.0, cz), 0.85, Color(1.0, 0.55, 0.22), 6.5)
	# an old man, seated on the far side of the table
	oldman_root = Node3D.new()
	oldman_root.position = Vector3(cx, 0, 6.55)
	add_child(oldman_root)
	_box(Vector3(0.62, 0.07, 0.56), Vector3(0, 0.46, 0.04), _mat("darkwood"), false, Vector3.ZERO, oldman_root)
	_box(Vector3(0.62, 0.95, 0.07), Vector3(0, 0.95, 0.28), _mat("darkwood"), false, Vector3.ZERO, oldman_root)
	for sx in [-0.26, 0.26]:
		_box(Vector3(0.06, 0.46, 0.06), Vector3(sx, 0.23, 0.24), _mat("darkwood"), false, Vector3.ZERO, oldman_root)
		_box(Vector3(0.06, 0.46, 0.06), Vector3(sx, 0.23, -0.2), _mat("darkwood"), false, Vector3.ZERO, oldman_root)
	_box(Vector3(0.48, 0.42, 0.5), Vector3(0, 0.72, -0.12), _mat("white_cloth"), false, Vector3.ZERO, oldman_root)
	_box(Vector3(0.5, 0.58, 0.3), Vector3(0, 1.2, 0.05), _mat("white_cloth"), false, Vector3.ZERO, oldman_root)
	_box(Vector3(0.56, 0.14, 0.3), Vector3(0, 1.46, 0.05), _mat("white_cloth"), false, Vector3.ZERO, oldman_root)
	_cyl(0.06, 0.12, Vector3(0, 1.55, 0.04), _mat("skin_pale"), oldman_root)
	_sphere(0.15, Vector3(0, 1.68, 0.02), _mat("grey_hair"), oldman_root)
	_sphere(0.135, Vector3(0, 1.66, -0.04), _mat("skin_pale"), oldman_root)
	_box(Vector3(0.13, 0.025, 0.03), Vector3(0, 1.61, -0.17), _mat("grey_hair"), false, Vector3.ZERO, oldman_root)
	for sx in [-0.31, 0.31]:
		_box(Vector3(0.11, 0.5, 0.11), Vector3(sx, 1.16, -0.02), _mat("white_cloth"), false,
			Vector3(0.18, 0, 0), oldman_root)
		_sphere(0.065, Vector3(sx * 0.78, 0.9, -0.14), _mat("skin_pale"), oldman_root)
	_box(Vector3(0.12, 0.05, 0.3), Vector3(-0.16, 0.03, -0.4), _mat("skin_pale"), false, Vector3.ZERO, oldman_root)
	_box(Vector3(0.12, 0.05, 0.3), Vector3(0.16, 0.03, -0.4), _mat("skin_pale"), false, Vector3.ZERO, oldman_root)
	_cyl(0.018, 1.4, Vector3(0.42, 0.7, -0.1), _mat("bark"), oldman_root)
	oldman_interact = _interact(Vector3(cx, 1.2, 6.2), Vector3(1.4, 2.0, 1.2),
		"Speak to the old man", "oldman")
	oldman_area = Area3D.new()
	oldman_area.collision_layer = 0
	oldman_area.collision_mask = 2
	var ocs := CollisionShape3D.new()
	var osh := BoxShape3D.new()
	osh.size = Vector3(5.0, 2.4, 5.0)
	ocs.shape = osh
	oldman_area.add_child(ocs)
	oldman_area.position = Vector3(cx, 1.2, 5.5)
	add_child(oldman_area)
	oldman_area.body_entered.connect(_on_oldman_body)
	# a covered mirror and a spare chair: the room has been used
	_covered_mirror(Vector3(308.6, 1.35, 4.0), -PI * 0.5)
	_chair(Vector3(307.9, 0, 1.6), PI * 0.4, "darkwood")
	_pot(Vector3(300.8, 0, 1.2), 0.2, 0.34)
	_label("THE THIRTEENTH ROOM", Vector3(cx, 2.9, 0.3), Vector3(0, 0, 0), 15,
		Color(0.5, 0.35, 0.3))

func _on_oldman_body(body: Node) -> void:
	if body.is_in_group("player"):
		oldman_near.emit()

# ------------------------------------------------------------------ exterior
func _exterior() -> void:
	# muddy yard east of the kitchen
	_box(Vector3(21.0, 0.2, 34.0), Vector3(34.5, -0.1, 12.0), _mat("mud"), true)
	_box(Vector3(1.4, 0.3, 34.0), Vector3(44.6, 0.03, 12.0), _mat("stone"), true)
	_box(Vector3(40.0, 0.04, 60.0), Vector3(64.0, -0.3, 12.0), _mat("water"), false)
	# rear step and path
	_box(Vector3(2.0, 0.18, 1.6), Vector3(24.8, 0.02, 14.8), _mat("stone"), true)
	for i in range(12):
		var t := float(i) / 11.0
		var p := Vector3(26.0, 0.02, 14.4).lerp(Vector3(34.6, 0.02, 8.8), t)
		_box(Vector3(0.9, 0.08, 0.7), p, _mat("floor"), true, Vector3(0, 0.2 * float(i), 0))
	# jetty
	for i in range(23):
		_box(Vector3(0.5, 0.09, 2.0), Vector3(35.0 + float(i) * 0.52, 0.04, 8.0), _mat("woodfloor"), true)
	for i in range(6):
		_cyl(0.08, 1.0, Vector3(36.0 + float(i) * 1.9, -0.35, 7.0), _mat("bark"))
		_cyl(0.08, 1.0, Vector3(36.0 + float(i) * 1.9, -0.35, 9.0), _mat("bark"))
	_cyl(0.05, 1.7, Vector3(45.0, 0.85, 8.9), _mat("iron"))
	_flame(Vector3(45.0, 1.75, 8.9), 5.0)
	# fence along the yard
	for i in range(9):
		_cyl(0.06, 1.2, Vector3(26.0, 0.6, -4.0 + float(i) * 4.0), _mat("bark"))
		_box(Vector3(0.05, 0.08, 4.0), Vector3(26.0, 0.95, -2.0 + float(i) * 4.0), _mat("bark"), false)
	# trees
	for p in [Vector3(27.5, 0, 24.5), Vector3(33.0, 0, 27.0), Vector3(43.0, 0, 1.5), Vector3(42.0, 0, 24.0), Vector3(30.0, 0, -2.0)]:
		_tree(p)
	# the boat
	_boat(Vector3(46.5, 0, 8.0))
	_interact(Vector3(46.5, 0.9, 8.0), Vector3(4.4, 1.5, 2.0),
		"Push the boat out", "boat")
	_label("KAYAL", Vector3(47.5, 1.4, 12.0), Vector3(0, 0.4, 0), 18, Color(0.45, 0.55, 0.6))
	# invisible bounds: the yard, jetty and water have no floor beyond their
	# meshes, so keep the player from walking off the edge into the void
	_box(Vector3(0.2, 2.4, 12.0), Vector3(45.2, 1.2, 1.0), _mat("mud"), true,
		Vector3.ZERO, null, false)
	_box(Vector3(0.2, 2.4, 20.0), Vector3(45.2, 1.2, 19.0), _mat("mud"), true,
		Vector3.ZERO, null, false)
	_box(Vector3(21.0, 2.4, 0.2), Vector3(34.5, 1.2, -5.2), _mat("mud"), true,
		Vector3.ZERO, null, false)
	_box(Vector3(21.0, 2.4, 0.2), Vector3(34.5, 1.2, 29.2), _mat("mud"), true,
		Vector3.ZERO, null, false)
	_box(Vector3(0.2, 2.4, 9.2), Vector3(23.9, 1.2, 24.6), _mat("mud"), true,
		Vector3.ZERO, null, false)
	# low rails on the short stretch of jetty past the yard edge, and a stop
	_box(Vector3(1.7, 1.1, 0.14), Vector3(46.05, 0.6, 6.92), _mat("bark"), true,
		Vector3.ZERO, null, false)
	_box(Vector3(1.7, 1.1, 0.14), Vector3(46.05, 0.6, 9.08), _mat("bark"), true,
		Vector3.ZERO, null, false)
	_box(Vector3(0.14, 1.1, 2.3), Vector3(46.78, 0.6, 8.0), _mat("bark"), true,
		Vector3.ZERO, null, false)

func _tree(pos: Vector3) -> void:
	_cyl(0.22, 3.4, pos + Vector3(0, 1.7, 0), _mat("bark"), null, 0.14)
	_sphere(1.4, pos + Vector3(0, 4.0, 0), _mat("leaf"))
	_sphere(1.0, pos + Vector3(0.9, 3.5, 0.4), _mat("leaf"))
	_sphere(1.1, pos + Vector3(-0.8, 3.7, -0.3), _mat("leaf"))

func _boat(pos: Vector3) -> void:
	var root := Node3D.new()
	root.position = pos
	add_child(root)
	_box(Vector3(3.9, 0.22, 1.15), Vector3(0, 0.1, 0), _mat("darkwood"), false, Vector3.ZERO, root)
	_box(Vector3(3.7, 0.5, 0.12), Vector3(0, 0.32, 0.62), _mat("teak"), false, Vector3(0.22, 0, 0), root)
	_box(Vector3(3.7, 0.5, 0.12), Vector3(0, 0.32, -0.62), _mat("teak"), false, Vector3(-0.22, 0, 0), root)
	_box(Vector3(0.12, 0.12, 1.2), Vector3(-1.95, 0.34, 0), _mat("teak"), false, Vector3.ZERO, root)
	_box(Vector3(0.12, 0.18, 0.5), Vector3(2.0, 0.36, 0), _mat("teak"), false, Vector3(0, 0.7, 0), root)
	for x in [-0.8, 0.45, 1.4]:
		_box(Vector3(0.12, 0.06, 1.1), Vector3(x, 0.42, 0), _mat("darkwood"), false, Vector3.ZERO, root)
	_cyl(0.025, 1.3, Vector3(1.7, 0.9, -0.35), _mat("iron"), root)
	_sphere(0.08, Vector3(1.7, 1.62, -0.35), _mat("flame"), root)
	var l := OmniLight3D.new()
	l.position = Vector3(1.7, 1.5, -0.35)
	l.light_color = Color(1.0, 0.6, 0.25)
	l.light_energy = 0.7
	l.omni_range = 4.0
	root.add_child(l)
	flicker_lights.append(l)
	# an oar lying across the seats
	_box(Vector3(2.6, 0.06, 0.14), Vector3(0.3, 0.5, 0.2), _mat("bark"), false, Vector3(0, 0.15, 0), root)

# ------------------------------------------------------------------ chapter phases
func reveal_thirteenth_door() -> void:
	if door13_wall != null:
		door13_wall.visible = false
		if door13_wall is StaticBody3D:
			(door13_wall as StaticBody3D).collision_layer = 0
	if door13_node != null:
		door13_node.visible = true
	if door13_interact != null:
		door13_interact.set_enabled(true)
	if door13_light != null:
		var tw := create_tween()
		tw.tween_property(door13_light, "light_energy", 1.35, 2.4)

func conceal_thirteenth_door() -> void:
	if door13_wall != null:
		door13_wall.visible = true
		if door13_wall is StaticBody3D:
			(door13_wall as StaticBody3D).collision_layer = 1
	if door13_node != null:
		door13_node.visible = false
	if door13_interact != null:
		door13_interact.set_enabled(false)
	if door13_light != null:
		door13_light.light_energy = 0.0

func set_phase_b() -> void:
	if front_brick != null:
		front_brick.visible = true
	if front_door_mesh != null:
		front_door_mesh.visible = false
	conceal_thirteenth_door()
	if water_mesh != null:
		water_mesh.material_override = _mat("water_red")
	if chair_key != null:
		chair_key.visible = true
	for s in silhouettes:
		(s as Node3D).visible = true

func set_phase_a() -> void:
	if front_brick != null:
		front_brick.visible = false
	if front_door_mesh != null:
		front_door_mesh.visible = true
	if water_mesh != null:
		water_mesh.material_override = _mat("water")
	if chair_key != null:
		chair_key.visible = false
	for s in silhouettes:
		(s as Node3D).visible = false

func open_door(id: String) -> void:
	match id:
		"upper":
			if upper_door_mesh != null:
				upper_door_mesh.visible = false
			if upper_door_body != null:
				(upper_door_body as StaticBody3D).collision_layer = 0
			if upper_door_interact != null:
				upper_door_interact.set_enabled(false)
		"rear":
			if rear_interact != null:
				rear_interact.set_enabled(false)

func reset_doors() -> void:
	if upper_door_mesh != null:
		upper_door_mesh.visible = true
	if upper_door_body != null:
		(upper_door_body as StaticBody3D).collision_layer = 1
	if upper_door_interact != null:
		upper_door_interact.disabled = false
		upper_door_interact.used = false
	if rear_interact != null:
		rear_interact.disabled = false
		rear_interact.used = false
	if door13_interact != null:
		door13_interact.set_enabled(false)

func reset_interactables() -> void:
	for i in interactables:
		var it: Interactable = i
		it.disabled = false
		it.used = false
	if door13_interact != null:
		door13_interact.set_enabled(false)
	if photo_interact != null:
		photo_interact.set_enabled(false)
	if upper_door_interact != null:
		upper_door_interact.set_enabled(true)

func sync_from_state() -> void:
	if GameState.get_flag("door13_revealed", false):
		reveal_thirteenth_door()
	if GameState.get_flag("upper_open", false):
		open_door("upper")
	if GameState.get_flag("oldman_done", false) and photo_interact != null:
		photo_interact.set_enabled(true)
	if GameState.chapter >= 5:
		set_phase_b()

# ------------------------------------------------------------------ silhouettes
func _make_silhouettes() -> void:
	var spots := [
		Vector3(0, 0, -15.5), Vector3(-6.4, 0, -11.2), Vector3(17.0, 0, 7.2),
		Vector3(6.0, 0, 18.2), Vector3(17.0, UP_Y, 0.0), Vector3(-16.0, 0, 15.2),
	]
	for p in spots:
		var root := Node3D.new()
		root.position = p
		root.visible = false
		add_child(root)
		_cyl(0.19, 1.15, Vector3(0, 0.95, 0), _mat("silhouette"), root, 0.16)
		_sphere(0.14, Vector3(0, 1.68, 0), _mat("silhouette"), root)
		_box(Vector3(0.52, 0.14, 0.18), Vector3(0, 1.42, 0), _mat("silhouette"), false, Vector3.ZERO, root)
		_box(Vector3(0.11, 0.8, 0.11), Vector3(-0.33, 1.0, 0), _mat("silhouette"), false, Vector3.ZERO, root)
		_box(Vector3(0.11, 0.8, 0.11), Vector3(0.33, 1.0, 0), _mat("silhouette"), false, Vector3.ZERO, root)
		_sphere(0.018, Vector3(-0.045, 1.69, -0.12), _mat("glow_red"), root)
		_sphere(0.018, Vector3(0.045, 1.69, -0.12), _mat("glow_red"), root)
		silhouettes.append(root)
