extends StaticBody3D

# Tato funkce bude volána, když hráč interaguje s objektem
func interact(_player_node):
	print("Interagoval jsi s ", self.name)
	# Zde můžeš později přidat kód pro otevření dveří, sebrání předmětu atd.

	# Jen pro ukázku - změníme barvu materiálu
	var mesh_instance = $MeshInstance3D
	if mesh_instance:
		# Získáme materiál pro povrch 0 (u kostky je jen jeden)
		var current_material = mesh_instance.get_surface_override_material(0)

		if current_material != null:
			# Pokud už má override materiál, zduplikujeme ho a změníme barvu
			# Používáme .duplicate(), abychom neovlivnili jiné objekty se stejným materiálem
			var mat = current_material.duplicate() as StandardMaterial3D
			if mat: # Ověření, zda je materiál typu StandardMaterial3D
				mat.albedo_color = Color(randf(), randf(), randf()) # Náhodná barva
				mesh_instance.set_surface_override_material(0, mat)
		else:
			# Pokud nemá override materiál, vytvoříme nový StandardMaterial3D
			var mat = StandardMaterial3D.new()
			mat.albedo_color = Color(randf(), randf(), randf()) # Náhodná barva
			mesh_instance.set_surface_override_material(0, mat)
	else:
		 # Pokud nemá, vytvoříme nový
		var mat = StandardMaterial3D.new()
		mat.albedo_color = Color(randf(), randf(), randf()) # Náhodná barva
		mesh_instance.set_surface_override_material(0, mat)
