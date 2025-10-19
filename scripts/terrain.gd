extends MeshInstance3D

# Parametry terénu
var terrain_size = 128  # Velikost terénu (počet vrcholů na stranu)
var terrain_scale = 1.0  # Vzdálenost mezi vrcholy
var height_scale = 5.0  # Maximální výška terénu

func _ready():
	# Vytvoření šumu
	var noise = FastNoiseLite.new()
	noise.noise_type = FastNoiseLite.TYPE_SIMPLEX  # Typ šumu (Simplex je plynulý)
	noise.seed = randi()  # Náhodné semínko pro různé terény
	noise.frequency = 0.02  # Frekvence šumu (ovlivňuje "hustotu" kopců)

	# Vytvoření povrchu
	var surface_tool = SurfaceTool.new()
	surface_tool.begin(Mesh.PRIMITIVE_TRIANGLES)

	# Generování vrcholů
	var vertices = []
	for z in range(terrain_size):
		for x in range(terrain_size):
			# Výpočet výšky pomocí šumu
			var height = noise.get_noise_2d(x * terrain_scale, z * terrain_scale) * height_scale
			vertices.append(Vector3(x * terrain_scale, height, z * terrain_scale))

	# Generování trojúhelníků
	for z in range(terrain_size - 1):
		for x in range(terrain_size - 1):
			var i = x + z * terrain_size
			# První trojúhelník
			surface_tool.add_vertex(vertices[i])
			surface_tool.add_vertex(vertices[i + terrain_size])
			surface_tool.add_vertex(vertices[i + 1])
			# Druhý trojúhelník
			surface_tool.add_vertex(vertices[i + 1])
			surface_tool.add_vertex(vertices[i + terrain_size])
			surface_tool.add_vertex(vertices[i + terrain_size + 1])

	# Normaly pro osvětlení
	surface_tool.generate_normals()

	# Vytvoření kolizního tvaru
	var collision_shape = CollisionShape3D.new()
	var heightmap_shape = HeightMapShape3D.new()
	heightmap_shape.map_width = terrain_size
	heightmap_shape.map_depth = terrain_size
	var height_data = []
	for z in range(terrain_size):
		for x in range(terrain_size):
			height_data.append(noise.get_noise_2d(x * terrain_scale, z * terrain_scale) * height_scale)
	heightmap_shape.map_data = height_data
	collision_shape.shape = heightmap_shape
	add_child(collision_shape)

	# Vytvoření meshe
	mesh = surface_tool.commit()

	# Přidání materiálu
	var material = StandardMaterial3D.new()
	material.albedo_texture = load("res://Assets/textures/Grass.png")
	mesh.surface_set_material(0, material)
