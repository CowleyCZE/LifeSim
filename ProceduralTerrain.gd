# Skript pro procedurální generování 3D terénu
# Připojte tento skript k uzlu MeshInstance3D

@tool # Umožňuje spuštění kódu i v editoru pro náhled
extends MeshInstance3D

# --- Exportované proměnné (nastavitelné v Inspektoru) ---

# Velikost terénu v počtu vrcholů (ne v jednotkách světa)
@export var terrain_size = Vector2i(100, 100)
# Velikost jednoho čtverce terénu ve světových jednotkách
@export var quad_size = 1.0

# Objekt pro generování šumu (FastNoiseLite)
# Musíte vytvořit nový FastNoiseLite resource v inspektoru!
# Klikněte na "<empty>" vedle "Noise" a vyberte "New FastNoiseLite"
# Poté na něj znovu klikněte a nastavte parametry (Type: Perlin/Simplex, Frequency atd.)
@export var noise : FastNoiseLite = null

# Jak moc šum ovlivní výšku terénu
@export var height_scale = 10.0

# Zda se má automaticky vygenerovat i kolizní tvar
@export var generate_collision = true

# Materiál, který se má aplikovat na terén (volitelné)
# Přiřaďte materiál v inspektoru (např. StandardMaterial3D)
@export var terrain_material : Material = null


func _ready():
	# Pokud není přiřazen noise resource, vytvoříme výchozí
	if noise == null:
		print("WARN: Noise resource not assigned. Creating default Perlin noise.")
		noise = FastNoiseLite.new()
		noise.noise_type = FastNoiseLite.TYPE_PERLIN
		noise.frequency = 0.02 # Experimentujte s touto hodnotou
		noise.fractal_octaves = 4 # Přidá detail
		noise.fractal_lacunarity = 2.0
		noise.fractal_gain = 0.5

	# Vygenerujeme terén při startu (nebo když se změní parametry v editoru díky @tool)
	generate_terrain()


# Hlavní funkce pro generování terénu
func generate_terrain():
	if noise == null:
		printerr("Noise resource is not set!")
		return

	# Inicializace SurfaceTool pro tvorbu meshe
	var st = SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES) # Budeme tvořit mesh z trojúhelníků

	# --- Generování vrcholů (Vertices) ---
	var vertex_count_x = terrain_size.x + 1
	var vertex_count_z = terrain_size.y + 1

	for z in range(vertex_count_z):
		for x in range(vertex_count_x):
			# Výpočet pozice vrcholu ve světě
			var world_x = float(x) * quad_size
			var world_z = float(z) * quad_size

			# Získání hodnoty šumu pro danou pozici
			var height = noise.get_noise_2d(world_x, world_z) * height_scale

			# Finální pozice vrcholu
			var vertex_pos = Vector3(world_x, height, world_z)

			# Výpočet UV souřadnic pro texturování (normalizované 0-1)
			var uv = Vector2(float(x) / terrain_size.x, float(z) / terrain_size.y)

			# Nastavení atributů vrcholu
			st.set_uv(uv)
			st.set_normal(Vector3.UP) # Normálu zatím nastavíme nahoru, později ji SurfaceTool přepočítá
			st.add_vertex(vertex_pos)

	# --- Generování Indexů (propojení vrcholů do trojúhelníků) ---
	for z in range(terrain_size.y):
		for x in range(terrain_size.x):
			# Výpočet indexů vrcholů tvořících čtverec v mřížce
			var top_left    = z * vertex_count_x + x
			var top_right   = top_left + 1
			var bottom_left = (z + 1) * vertex_count_x + x
			var bottom_right= bottom_left + 1

			# Vytvoření dvou trojúhelníků tvořících čtverec (quad)
			# Trojúhelník 1: horní levý -> dolní levý -> dolní pravý
			st.add_index(top_left)
			st.add_index(bottom_left)
			st.add_index(bottom_right)

			# Trojúhelník 2: horní levý -> dolní pravý -> horní pravý
			st.add_index(top_left)
			st.add_index(bottom_right)
			st.add_index(top_right)

	# --- Finalizace Meshe ---
	# Vygeneruje hladké normály pro správné osvětlení
	st.generate_normals()

	# Vytvoří ArrayMesh z dat v SurfaceTool
	var new_mesh : ArrayMesh = st.commit()

	# Přiřadí vygenerovaný mesh tomuto MeshInstance3D uzlu
	self.mesh = new_mesh

	# Přiřadí materiál, pokud je definován
	if terrain_material:
		self.material_override = terrain_material # V Godot 4 se materiál přiřazuje takto


	# --- Generování Kolize (Volitelné) ---
	if generate_collision:
		# Nejprve odstraníme případnou starou kolizi, abychom ji neduplikovali
		var old_collision = find_child("StaticBody", false) # false = nehledat rekurzivně
		if old_collision:
			old_collision.queue_free()

		# Vytvoříme StaticBody3D jako potomka tohoto uzlu
		var static_body = StaticBody3D.new()
		static_body.name = "StaticBody" # Pro snadnější identifikaci
		add_child(static_body)

		# Vytvoříme kolizní tvar z meshe
		# create_trimesh_shape je vhodný pro statické komplexní tvary jako terén
		var collision_shape = CollisionShape3D.new()
		var shape = new_mesh.create_trimesh_shape()
		if shape:
			collision_shape.shape = shape
			static_body.add_child(collision_shape)
		else:
			printerr("Failed to create trimesh collision shape for terrain.")
