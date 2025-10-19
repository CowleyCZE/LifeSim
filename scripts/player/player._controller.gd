# File: res://scripts/player/player_controller.gd
# Připojit na uzel: Player (CharacterBody3D)
# Godot 4.x, kompletní a okomentovaný, bez tabulátorů

extends CharacterBody3D

# Inspector: propojení na existující uzly dle stromu scény
@export var camera_holder_path: NodePath = NodePath("CameraHolder")                        # Node3D: CameraHolder
@export var camera_path: NodePath = NodePath("CameraHolder/camera")                        # Camera3D: camera
@export var joystick_path: NodePath = NodePath("CameraHolder/camera/CanvasLayer/TouchControls/MoveJoystick")   # Control: MoveJoystick
@export var interaction_raycast_path: NodePath = NodePath("CameraHolder/camera/interactionraycast")            # RayCast3D: interactionraycast

# Pohyb
@export var walk_speed: float = 4.5
@export var run_speed: float = 7.5
@export var acceleration: float = 12.0

# Skok
@export var jump_velocity: float = 4.5

# Kamera
@export var look_sensitivity_deg_per_px: float = 0.15
@export var pitch_min_deg: float = -70.0
@export var pitch_max_deg: float = 70.0

# Pravá zóna pro rozhlížení (poměr šířky od pravého okraje)
@export var look_zone_ratio_from_right: float = 0.5

# Tap-to-interact
@export var tap_max_distance: float = 6.0  # max délka paprsku pro ťuknutí

# Interní reference
var _camera_holder: Node3D
var _camera: Camera3D
var _joystick: Control
var _raycast: RayCast3D
var _pitch_deg: float = 0.0
var _gravity: float = 9.8

# Inventář/nesené předměty (minimální implementace pro DeliveryPoint)
var _carried_items: Array[String] = []

func _ready() -> void:
	_camera_holder = get_node_or_null(camera_holder_path) as Node3D
	_camera = get_node_or_null(camera_path) as Camera3D
	_joystick = get_node_or_null(joystick_path) as Control
	_raycast = get_node_or_null(interaction_raycast_path) as RayCast3D

	if _camera_holder:
		_pitch_deg = _camera_holder.rotation_degrees.x

	if ProjectSettings.has_setting("physics/3d/default_gravity"):
		_gravity = float(ProjectSettings.get_setting("physics/3d/default_gravity"))

	if _camera:
		_camera.current = true

	if not is_in_group("player"):
		add_to_group("player")

	set_process_unhandled_input(true)

func _physics_process(delta: float) -> void:
	# 1) Čtení vektoru z joysticku (get() → Variant, explicitní kontrola typu)
	var move_vec: Vector2 = Vector2.ZERO
	if _joystick:
		var raw: Variant = _joystick.get("output")
		if typeof(raw) == TYPE_VECTOR2:
			move_vec = raw as Vector2

	# 2) Směr dle kamery (v rovině XZ), Y invertujeme (GUI +Y = dolů)
	var dir: Vector3 = Vector3.ZERO
	if _camera:
		var forward: Vector3 = -_camera.global_transform.basis.z
		forward.y = 0.0
		forward = forward.normalized()
		var right: Vector3 = _camera.global_transform.basis.x
		right.y = 0.0
		right = right.normalized()
		dir = (right * move_vec.x) + (forward * (-move_vec.y))

	# 3) Cílová rychlost, plynulé přibližování
	var target_speed: float = run_speed if Input.is_action_pressed("run") else walk_speed
	var desired: Vector3 = dir * target_speed
	velocity.x = move_toward(velocity.x, desired.x, acceleration * delta)
	velocity.z = move_toward(velocity.z, desired.z, acceleration * delta)

	# 4) Skok a gravitace
	if not is_on_floor():
		velocity.y -= _gravity * delta
	elif Input.is_action_just_pressed("jump"):
		velocity.y = jump_velocity

	move_and_slide()

func _process(_delta: float) -> void:
	# Vyhodnocení interakce z Input Action "interact" (středový RayCast3D)
	if Input.is_action_just_pressed("interact"):
		_interact_from_center()

func _unhandled_input(event: InputEvent) -> void:
	# Rozhlížení tahem po pravé části obrazovky
	if event is InputEventScreenDrag:
		var drag: InputEventScreenDrag = event as InputEventScreenDrag
		var vp: Vector2 = Vector2(get_viewport().get_visible_rect().size)  # Vector2i → Vector2
		var boundary: float = vp.x * (1.0 - look_zone_ratio_from_right)
		var is_in_look_zone: bool = drag.position.x >= boundary
		if is_in_look_zone:
			rotation_degrees.y -= drag.relative.x * look_sensitivity_deg_per_px
			_pitch_deg = clamp(_pitch_deg + drag.relative.y * look_sensitivity_deg_per_px, pitch_min_deg, pitch_max_deg)
			if _camera_holder:
				_camera_holder.rotation_degrees.x = _pitch_deg

	# Tap-to-interact: rychlý dotyk na obrazovku provede raycast z pozice dotyku
	if event is InputEventScreenTouch and event.pressed:
		_interact_from_screen(event.position)

# Interakce z centra obrazovky (stávající RayCast3D)
func _interact_from_center() -> void:
	if _raycast and _raycast.is_enabled():
		_raycast.force_raycast_update()
		if _raycast.is_colliding():
			var obj := _raycast.get_collider()
			if obj:
				if obj.has_method("interact"):
					obj.call("interact", self)
				elif obj.has_method("on_interact"):
					obj.call("on_interact", self)

# Interakce ťuknutím (ray z pozice prstu)
func _interact_from_screen(screen_pos: Vector2) -> void:
	if _camera == null:
		return
	var origin: Vector3 = _camera.project_ray_origin(screen_pos)
	var normal: Vector3 = _camera.project_ray_normal(screen_pos)
	var to: Vector3 = origin + normal * tap_max_distance

	var space_state := get_world_3d().direct_space_state
	var query := PhysicsRayQueryParameters3D.create(origin, to)
	# Použij stejnou masku jako interactionraycast; fallback 16 (Interakce vrstva)
	query.collision_mask = _raycast.collision_mask if _raycast else 16
	query.exclude = [self]

	var result: Dictionary = space_state.intersect_ray(query)
	if result.has("collider"):
		var obj: Object = result["collider"]
		if obj:
			if obj.has_method("interact"):
				obj.call("interact", self)
			elif obj.has_method("on_interact"):
				obj.call("on_interact", self)

# Inventářové metody očekávané CollectibleItem/DeliveryPoint
func can_collect_item() -> bool:
	# Případné limity nosnosti lze řešit zde
	return true

func collect_item(item: Node) -> void:
	# OPRAVA: explicitní Variant + kontrola typu, žádné has_variable()
	var id_str: String = ""
	if item != null:
		if item.has_method("get_item_id"):
			id_str = str(item.call("get_item_id"))
		elif item.has_method("get_item_name"):
			id_str = str(item.call("get_item_name"))
		else:
			var name_prop: Variant = item.get("item_name")
			if typeof(name_prop) == TYPE_STRING and name_prop != null:
				id_str = name_prop
			else:
				id_str = item.name
	_carried_items.append(id_str)

func has_collected_item() -> bool:
	return _carried_items.size() > 0

func deliver_item() -> void:
	if _carried_items.size() > 0:
		_carried_items.pop_back()
		# TODO: emitni signál pro HUD/úkolník, pokud je potřeba

# Pomocná funkce s explicitními typy
func move_toward(current: float, target: float, delta_value: float) -> float:
	if is_equal_approx(current, target):
		return current
	var diff: float = target - current
	var step: float = delta_value if diff >= 0.0 else -delta_value
	if abs(diff) <= abs(step):
		return target
	return current + step
