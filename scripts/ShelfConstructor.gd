extends Node3D
# ShelfConstructor – výběr, držení a „snap“ montážních dílů v souladu s TDD.

# 3D Physics vrstvy (Layer bits)
const LAYER_ENVIRONMENT_BIT: int = 1 << (2 - 1) # Layer 2
const LAYER_SNAP_PARTS_BIT: int = 1 << (7 - 1)  # Layer 7
const LAYER_SNAP_SOCKETS_BIT: int = 1 << (8 - 1) # Layer 8

# Odkazy a stav
var camera: Camera3D = null
var held_part: RigidBody3D = null
var snap_target: Area3D = null

const RAY_LENGTH: float = 1000.0
var held_part_distance: float = 0.0

# Multi‑touch stav
var part_touch_id: int = -1
var current_screen_pos: Vector2 = Vector2.ZERO

# UI prvky blokující pick
var ui_blockers: Array[Control] = []

@export var mount_offset: Transform3D = Transform3D.IDENTITY

# Registrace kamery a HUD kontejneru (pro UI blokery)
func register_camera(cam: Camera3D, hud_controls: Control) -> void:
	if is_instance_valid(cam):
		camera = cam
		print("INFO [ShelfConstructor]: Kamera úspěšně zaregistrována.")
	else:
		printerr("CHYBA [ShelfConstructor]: Hráč se pokusil zaregistrovat neplatnou kameru!")

	if is_instance_valid(hud_controls):
		var move_joystick: Control = hud_controls.get_node_or_null("MoveJoystick") as Control
		if move_joystick != null:
			ui_blockers.append(move_joystick)
		var bottom_right: Control = hud_controls.get_node_or_null("BottomRight") as Control
		if bottom_right != null:
			ui_blockers.append(bottom_right)
			for child in bottom_right.get_children():
				var c: Control = child as Control
				if c != null:
					ui_blockers.append(c)
		print("INFO [ShelfConstructor]: UI prvky pro blokování dotyku zaregistrovány.")

func _is_over_ui(pos: Vector2) -> bool:
	for c in ui_blockers:
		if is_instance_valid(c) and c.visible:
			if c.get_global_rect().has_point(pos):
				return true
	return false

func _input(event: InputEvent) -> void:
	if camera == null:
		return

	var handled: bool = false

	# PC myš
	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT:
		var mb: InputEventMouseButton = event
		if mb.pressed:
			if not _is_over_ui(mb.position):
				current_screen_pos = mb.position
				handled = _try_pick_part(mb.position)
		else:
			handled = _try_drop_part()

	elif event is InputEventMouseMotion and held_part != null and Input.is_mouse_button_pressed(MOUSE_BUTTON_LEFT):
		var mm: InputEventMouseMotion = event
		current_screen_pos = mm.position
		handled = true

	# Dotyk
	elif event is InputEventScreenTouch:
		var st: InputEventScreenTouch = event
		if st.pressed:
			if part_touch_id == -1 and not _is_over_ui(st.position):
				current_screen_pos = st.position
				if _try_pick_part(st.position):
					part_touch_id = st.index
					handled = true
		else:
			if st.index == part_touch_id:
				handled = _try_drop_part()
				part_touch_id = -1

	elif event is InputEventScreenDrag and held_part != null:
		var sd: InputEventScreenDrag = event
		if sd.index == part_touch_id:
			current_screen_pos = sd.position
			handled = true

	if handled:
		get_viewport().set_input_as_handled()

func _physics_process(_dt: float) -> void:
	if held_part != null and camera != null:
		_update_held_part_position(current_screen_pos)

func _update_held_part_position(screen_position: Vector2) -> void:
	var from: Vector3 = camera.project_ray_origin(screen_position)
	var dir: Vector3 = camera.project_ray_normal(screen_position)
	held_part.global_position = from + dir * held_part_distance
	# Udržíme lokální natočení kolem Y stejné jako kamera (snadnější manipulace)
	held_part.global_rotation.y = camera.global_rotation.y

func _try_pick_part(screen_position: Vector2) -> bool:
	if held_part != null:
		return false

	var from: Vector3 = camera.project_ray_origin(screen_position)
	var to: Vector3 = from + camera.project_ray_normal(screen_position) * RAY_LENGTH
	var q: PhysicsRayQueryParameters3D = PhysicsRayQueryParameters3D.create(from, to, LAYER_SNAP_PARTS_BIT)
	var hit: Dictionary = get_world_3d().direct_space_state.intersect_ray(q)

	if not hit.is_empty() and hit.has("collider") and hit["collider"] is RigidBody3D:
		held_part = hit["collider"] as RigidBody3D
		if held_part != null:
			held_part.freeze_mode = RigidBody3D.FREEZE_MODE_KINEMATIC
			held_part.freeze = true
			held_part_distance = camera.global_position.distance_to(held_part.global_position)
			print("SNAP: Díl zachycen: ", held_part.name)
			return true
	return false

func _try_drop_part() -> bool:
	if held_part == null:
		return false

	if snap_target == null:
		snap_target = _probe_socket_under_part()

	if snap_target != null and held_part != null:
		_snap_to_socket()
		print("SNAP: Díl zacvaknut do: ", snap_target.name)
	else:
		held_part.freeze = false
		held_part.freeze_mode = RigidBody3D.FREEZE_MODE_STATIC
		print("SNAP: Žádný socket - díl volný")

	part_touch_id = -1
	current_screen_pos = Vector2.ZERO
	held_part = null
	snap_target = null
	return true

func _snap_to_socket() -> void:
	if held_part != null and snap_target != null:
		var target_xform: Transform3D = snap_target.global_transform * mount_offset
		target_xform.basis = target_xform.basis.orthonormalized()
		held_part.global_transform = target_xform
		held_part.freeze_mode = RigidBody3D.FREEZE_MODE_KINEMATIC
		held_part.freeze = true

func _probe_socket_under_part() -> Area3D:
	if held_part == null:
		return null

	var shape: SphereShape3D = SphereShape3D.new()
	shape.radius = 0.25

	var params: PhysicsShapeQueryParameters3D = PhysicsShapeQueryParameters3D.new()
	params.shape = shape
	params.transform = Transform3D(Basis.IDENTITY, held_part.global_position)
	params.collision_mask = LAYER_SNAP_SOCKETS_BIT
	params.collide_with_areas = true
	params.collide_with_bodies = false

	var space: PhysicsDirectSpaceState3D = get_world_3d().direct_space_state
	var hits: Array[Dictionary] = space.intersect_shape(params, 8)

	for h in hits:
		if h.has("collider") and h["collider"] is Area3D:
			return h["collider"] as Area3D
	return null
