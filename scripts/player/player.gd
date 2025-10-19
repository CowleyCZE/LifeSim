# res://scripts/player/player.gd
extends CharacterBody3D
# Player controller s HandMount a vozidlovým API pro main/mustang_controller.

signal taskupdated(desc: String)
signal entered_vehicle(vehicle: VehicleBody3D)
signal exited_vehicle

enum State { GROUND, AIR, INVEHICLE }

@export var move_speed: float = 4.0
@export var run_multiplier: float = 1.6
@export var jump_velocity: float = 4.5

var currentstate: State = State.GROUND
var currenttaskdescription: String = "Prozkoumej okolí."
var gravity: float = float(ProjectSettings.get_setting("physics/3d/default_gravity"))

@onready var camera: Camera3D = $CameraHolder/camera as Camera3D
@onready var interaction_raycast: RayCast3D = $CameraHolder/camera/interaction_raycast as RayCast3D
@onready var hand_mount: HandMount = $CameraHolder/camera/HandMount as HandMount

var current_vehicle: VehicleBody3D = null

var helditem: Node3D:
	set(value):
		if hand_mount != null:
			if value == null:
				hand_mount.detach_part()
			else:
				hand_mount.attach_part(value)
	get:
		if hand_mount != null and hand_mount.has_part():
			return hand_mount.held_part
		return null

func _ready() -> void:
	var gm: Node = get_node_or_null("/root/GameManager")
	if gm != null and gm.has_method("register_player"):
		gm.call("register_player", self)
	_emit_task_text(currenttaskdescription)

func _physics_process(delta: float) -> void:
	match currentstate:
		State.GROUND, State.AIR:
			_handle_walk_and_jump(delta)
		State.INVEHICLE:
			pass

func _unhandled_input(event: InputEvent) -> void:
	if currentstate == State.INVEHICLE:
		return
	if event.is_action_pressed("interact"):
		_try_interact()
	if event.is_action_pressed("switch"):
		_try_deliver_or_drop()

func _handle_walk_and_jump(delta: float) -> void:
	if not is_on_floor():
		velocity.y -= gravity * delta

	var input_dir: Vector2 = Vector2.ZERO
	input_dir.x = int(Input.is_action_pressed("move_right")) - int(Input.is_action_pressed("move_left"))
	input_dir.y = int(Input.is_action_pressed("move_backward")) - int(Input.is_action_pressed("move_forward"))
	input_dir = input_dir.normalized()

	var xf_basis: Basis = global_transform.basis
	var dir3: Vector3 = (xf_basis.x * input_dir.x + xf_basis.z * input_dir.y)
	dir3.y = 0.0
	dir3 = dir3.normalized()

	var speed: float = move_speed * (run_multiplier if Input.is_action_pressed("run") else 1.0)
	velocity.x = dir3.x * speed
	velocity.z = dir3.z * speed

	if Input.is_action_just_pressed("jump") and is_on_floor():
		velocity.y = jump_velocity

	move_and_slide()

func _try_interact() -> void:
	if hand_mount != null and hand_mount.has_part():
		return
	if interaction_raycast == null:
		return
	interaction_raycast.force_raycast_update()
	if not interaction_raycast.is_colliding():
		return
	var collider: Object = interaction_raycast.get_collider()
	var node3d: Node3D = collider as Node3D
	if node3d == null:
		return
	helditem = node3d
	currenttaskdescription = "Doruč to na cílové místo."
	_emit_task_text(currenttaskdescription)

func _try_deliver_or_drop() -> void:
	if hand_mount != null and hand_mount.has_part():
		var dropped: Node3D = hand_mount.detach_part()
		if dropped != null:
			var forward: Vector3 = -global_transform.basis.z
			dropped.global_transform.origin = global_transform.origin + forward * 1.0
		currenttaskdescription = "Úkol splněn! Pokračuj."
		_emit_task_text(currenttaskdescription)

# Vozidlové API volané z mustang_controller.gd
func enter_vehicle(vehicle: VehicleBody3D) -> void:
	current_vehicle = vehicle
	currentstate = State.INVEHICLE
	emit_signal("entered_vehicle", vehicle)

func exit_vehicle(exit_pos: Vector3, exit_rot_euler: Vector3) -> void:
	currentstate = State.GROUND
	current_vehicle = null
	global_transform.origin = exit_pos
	rotation = exit_rot_euler
	emit_signal("exited_vehicle")

# Vstup pro vozidlo – sdílený s mobilním ovládáním
func get_vehicle_controls() -> Vector2:
	var steer: float = 0.0
	steer -= 1.0 if Input.is_action_pressed("steer_left") else 0.0
	steer += 1.0 if Input.is_action_pressed("steer_right") else 0.0
	var throttle: float = 0.0
	throttle += 1.0 if Input.is_action_pressed("gas") else 0.0
	throttle -= 1.0 if Input.is_action_pressed("brake") else 0.0
	return Vector2(steer, throttle)

func _emit_task_text(text: String) -> void:
	emit_signal("taskupdated", text)
