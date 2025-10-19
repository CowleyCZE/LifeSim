extends CharacterBody3D

@export var speed = 3.0

var navigation_agent: NavigationAgent3D
var destination_point: Vector3

func _ready():
	# Najdi NavigationAgent3D a inicializuj ho
	navigation_agent = $NavigationAgent3D
	
	# P\u0159i\u0159ad\u00e4 si callback pro to, co se stane po dosa\u017een\u00ed c\u00edle
	navigation_agent.velocity_computed.connect(_on_velocity_computed)
	
	# Z\u00e1kladn\u00ed nastaven\u00ed, abysme nem\u011bli chyby, pokud n\u011bco chyb\u00ed
	if not navigation_agent:
		push_error("Missing a NavigationAgent3D child node.")
		return
	
	# Nastav c\u00edlov\u00fd bod hned na za\u010d\u00e1tku
	set_new_destination()


func _physics_process(delta):
	if not navigation_agent or navigation_agent.is_navigation_finished():
		set_new_destination()
		
	# Z\u00edskej sm\u011br k n\u00e1sleduj\u00edc\u00edmu bodu na cest\u011b
	var next_point = navigation_agent.get_next_path_position()
	var direction = global_transform.origin.direction_to(next_point)
	
	# Spo\u010d\u00edtej sm\u011br pohybu, aby se postava ot\u00e1\u010dela
	if direction:
		velocity.x = direction.x * speed
		velocity.z = direction.z * speed
	else:
		velocity.x = 0
		velocity.z = 0
		
	# Pohyb postavy
	navigation_agent.set_velocity(velocity)
	
	move_and_slide()
	
	# Rotace postavy sm\u011brem pohybu (vynech\u00e1v\u00e1me Y-osu, aby postava neklesala)
	if direction.length_squared() > 0:
		var target_rotation = -direction.angle_to(Vector3(1, 0, 0)) + deg_to_rad(90)
		rotation.y = lerp_angle(rotation.y, target_rotation, delta * 5.0)

# Tato funkce je vol\u00e1na navigation_agentem
func _on_velocity_computed(safe_velocity):
	velocity = safe_velocity


func set_new_destination():
	# Z\u00edsk\u00e1me naviga\u010dn\u00ed mapu
	var navigation_map = get_world_3d().get_navigation_map()
	if not navigation_map:
		push_error("No navigation map found in the world.")
		return
		
	# Z\u00edsk\u00e1me n\u00e1hodn\u00fd bod na navigac\u00ed s\u00edti
	var random_point = Vector3(randf_range(-10, 10), 0, randf_range(-10, 10))
	destination_point = NavigationServer3D.map_get_closest_point(navigation_map, random_point)
	
	navigation_agent.set_target_position(destination_point)
	
	print("New destination set to: ", destination_point)
