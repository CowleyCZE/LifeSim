extends RigidBody3D

# Tato funkce bude zavolána skriptem hráče, když na ni zaměří
# a stiskne tlačítko interakce.
func interact(_who_interacted: Node):
	print("Hráč interagoval s kostkou!")
	
	# Získáme odkaz na MeshInstance3D uzel
	var mesh_instance = $MeshInstance3D
	if not is_instance_valid(mesh_instance):
		return # Pokud z nějakého důvodu neexistuje, ukončíme funkci

	# Pokusíme se získat materiál z povrchu 0
	var existing_material = mesh_instance.get_surface_override_material(0)

	# OPRAVENÁ KONTROLA: Zjistíme, zda materiál existuje (není null)
	if existing_material != null:
		# Pokud materiál existuje, zduplikujeme ho, abychom neměnili sdílený zdroj
		var material_to_change = existing_material.duplicate() as StandardMaterial3D
		material_to_change.albedo_color = Color(randf(), randf(), randf())
		mesh_instance.set_surface_override_material(0, material_to_change)
	else:
		# Pokud žádný materiál neexistuje, vytvoříme zcela nový
		var new_material = StandardMaterial3D.new()
		new_material.albedo_color = Color(randf(), randf(), randf())
		mesh_instance.set_surface_override_material(0, new_material)
