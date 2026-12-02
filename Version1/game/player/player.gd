class_name Player
extends CharacterBody3D
## First-person walker. Deliberately slow and heavy: this is a house you are
## meant to feel your way through, not a shooter. The lantern is the only
## source of light you control.

signal prompt_changed(text: String)

const WALK_SPEED := 2.35
const RUN_SPEED := 4.15
const ACCEL := 11.0
const AIR_ACCEL := 2.5
const MOUSE_SENS := 0.0021
const PAD_LOOK := 2.4
const HEAD_Y := 1.62
const STRIDE := 1.85

var head: Node3D
var camera: Camera3D
var ray: RayCast3D
var lantern_spot: SpotLight3D
var lantern_omni: OmniLight3D

var yaw := 0.0
var pitch := 0.0
var controls_enabled := false
var lantern_on := true
var in_yard := false

var _bob := 0.0
var _step_dist := 0.0
var _target: Interactable = null
var _prompt := ""
var _flicker_t := 0.0

func _ready() -> void:
	collision_layer = 2
	collision_mask = 1
	floor_max_angle = deg_to_rad(52.0)
	floor_snap_length = 0.4
	slide_on_ceiling = true
	add_to_group("player")

	var shape := CollisionShape3D.new()
	var cap := CapsuleShape3D.new()
	cap.radius = 0.31
	cap.height = 1.74
	shape.shape = cap
	shape.position = Vector3(0, 0.87, 0)
	add_child(shape)

	head = Node3D.new()
	head.position = Vector3(0, HEAD_Y, 0)
	add_child(head)

	camera = Camera3D.new()
	camera.fov = 72.0
	camera.near = 0.04
	camera.far = 180.0
	camera.current = true
	head.add_child(camera)

	ray = RayCast3D.new()
	ray.target_position = Vector3(0, 0, -3.0)
	ray.collision_mask = 4
	ray.collide_with_areas = false
	ray.collide_with_bodies = true
	ray.enabled = true
	camera.add_child(ray)

	lantern_spot = SpotLight3D.new()
	lantern_spot.position = Vector3(0.2, -0.16, -0.1)
	lantern_spot.light_color = Color(1.0, 0.71, 0.43)
	lantern_spot.light_energy = 3.1
	lantern_spot.spot_range = 17.0
	lantern_spot.spot_angle = 43.0
	lantern_spot.spot_angle_attenuation = 1.4
	lantern_spot.shadow_enabled = false
	camera.add_child(lantern_spot)

	lantern_omni = OmniLight3D.new()
	lantern_omni.position = Vector3(0.22, -0.22, -0.2)
	lantern_omni.light_color = Color(1.0, 0.62, 0.34)
	lantern_omni.light_energy = 0.55
	lantern_omni.omni_range = 4.2
	camera.add_child(lantern_omni)

func _unhandled_input(event: InputEvent) -> void:
	if not controls_enabled or GameState.input_locked or GameState.in_ui:
		return
	if event is InputEventMouseMotion and Input.mouse_mode == Input.MOUSE_MODE_CAPTURED:
		yaw -= event.relative.x * MOUSE_SENS
		pitch = clampf(pitch - event.relative.y * MOUSE_SENS, -1.32, 1.32)

func _process(delta: float) -> void:
	if not controls_enabled or GameState.input_locked or GameState.in_ui:
		_set_prompt("")
		_target = null
		return
	if Input.is_action_just_pressed("lantern"):
		toggle_lantern()
	_flicker_t += delta
	if lantern_on:
		var f := 1.0
		if GameState.chapter >= 5:
			f = 1.0 + sin(_flicker_t * 13.0) * 0.05 + sin(_flicker_t * 3.1) * 0.04
		lantern_spot.light_energy = 3.1 * f
		lantern_omni.light_energy = 0.55 * f
	ray.force_raycast_update()
	var col := ray.get_collider()
	var t: Interactable = col as Interactable
	_target = t
	if t != null:
		_set_prompt(t.get_prompt())
	else:
		_set_prompt("")
	if _target != null and Input.is_action_just_pressed("interact"):
		_target.interact(self)
		ray.force_raycast_update()

func _physics_process(delta: float) -> void:
	if not controls_enabled or GameState.input_locked or GameState.in_ui:
		velocity.x = move_toward(velocity.x, 0.0, ACCEL * delta)
		velocity.z = move_toward(velocity.z, 0.0, ACCEL * delta)
		if not is_on_floor():
			velocity.y -= 18.0 * delta
		move_and_slide()
		_update_head(0.0, delta)
		return

	# gamepad look
	var lx := Input.get_action_strength("look_left") - Input.get_action_strength("look_right")
	var ly := Input.get_action_strength("look_up") - Input.get_action_strength("look_down")
	if absf(lx) > 0.08 or absf(ly) > 0.08:
		yaw -= -lx * PAD_LOOK * delta
		pitch = clampf(pitch - ly * PAD_LOOK * delta, -1.32, 1.32)
	rotation.y = yaw
	head.rotation.x = pitch

	var input := Input.get_vector("move_left", "move_right", "move_forward", "move_back")
	var dir := (transform.basis * Vector3(input.x, 0.0, input.y))
	if dir.length() > 1.0:
		dir = dir.normalized()
	var running := Input.is_action_pressed("sprint")
	var speed := RUN_SPEED if running else WALK_SPEED
	var accel := ACCEL if is_on_floor() else AIR_ACCEL
	velocity.x = move_toward(velocity.x, dir.x * speed, accel * delta)
	velocity.z = move_toward(velocity.z, dir.z * speed, accel * delta)
	if not is_on_floor():
		velocity.y -= 18.0 * delta
	elif velocity.y < 0.0:
		velocity.y = -0.15
	move_and_slide()

	var hspeed := Vector2(velocity.x, velocity.z).length()
	if is_on_floor() and hspeed > 0.35:
		_step_dist += hspeed * delta
		if _step_dist >= STRIDE:
			_step_dist = 0.0
			Audio.play_3d("footstep_%d" % randi_range(1, 5), global_position,
				-17.0 if not running else -13.0, 14.0)
	_update_head(hspeed, delta)

func _update_head(hspeed: float, delta: float) -> void:
	if is_on_floor() and hspeed > 0.2:
		_bob += delta * (5.4 if hspeed < 3.0 else 7.2)
	else:
		_bob = lerpf(_bob, 0.0, delta * 4.0)
	var bob_y := sin(_bob) * 0.028
	var bob_x := cos(_bob * 0.5) * 0.012
	head.position.y = lerpf(head.position.y, HEAD_Y + bob_y, delta * 12.0)
	head.position.x = lerpf(head.position.x, bob_x, delta * 8.0)

func toggle_lantern() -> void:
	lantern_on = not lantern_on
	lantern_spot.visible = lantern_on
	lantern_omni.visible = lantern_on
	Audio.play_sfx("page", -13.0, 1.35, "UI")

func _set_prompt(text: String) -> void:
	if text == _prompt:
		return
	_prompt = text
	prompt_changed.emit(text)

func set_controls_enabled(on: bool) -> void:
	controls_enabled = on
	if on:
		Input.set_mouse_mode(Input.MOUSE_MODE_CAPTURED)
	else:
		Input.set_mouse_mode(Input.MOUSE_MODE_VISIBLE)
	_set_prompt("")

func teleport(pos: Vector3, new_yaw: float, new_pitch := 0.0) -> void:
	global_position = pos
	yaw = new_yaw
	pitch = clampf(new_pitch, -1.32, 1.32)
	rotation.y = yaw
	head.rotation.x = pitch
	velocity = Vector3.ZERO
	_bob = 0.0
	_step_dist = 0.0

func save_pose() -> void:
	GameState.player_position = global_position
	GameState.player_yaw = yaw

func restore_pose() -> void:
	if GameState.player_position != Vector3.ZERO:
		teleport(GameState.player_position, GameState.player_yaw)
	else:
		teleport(HouseBuilder.SPAWN, 0.0)
