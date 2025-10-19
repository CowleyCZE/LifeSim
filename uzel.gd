extends Node

# Konstanty pro cesty k výstupním souborům
const OUTPUT_TREE_PATH = "res://node_tree.txt"
const OUTPUT_SCRIPTS_SCAN_PATH = "res://scanned_scripts_list.txt"
const OUTPUT_PROPERTIES_PATH = "res://node_properties.txt"

# Pole pro ukládání nasbíraných dat
var found_scripts_data: Array = []
var found_properties_data: Array = []

# ======================================================================
# 1. FUNKCE PRO ZÍSKÁNÍ A ULOŽENÍ HIERARCHIE STROMU
# ======================================================================

# Rekurzivní funkce pro sběr dat o hierarchii uzlů
func get_all_nodes(node: Node, node_list: Array, level: int = 0) -> Array:
	var indent = ""
	for i in range(level):
		indent += "    "

	var node_type = node.get_class()
	var display_name = indent + node.name + " (" + node_type + ")"

	# Zvýraznění kořene instancované scény
	if node.owner != null and node.owner != self:
		display_name += " [INSTANCE ROOT]"

	node_list.append(display_name)

	# V této fázi sbíráme data o vlastnostech uzlu
	collect_property_data(node)

	# Rekurzivní volání pro potomky
	for child in node.get_children():
		get_all_nodes(child, node_list, level + 1)

	return node_list

# Funkce pro uložení hierarchie do souboru
func save_node_list_to_file(node_list: Array):
	var file = FileAccess.open(OUTPUT_TREE_PATH, FileAccess.WRITE)

	if file:
		file.store_line("--- Hierarchický výpis uzlů (Generováno: %s) ---" % Time.get_date_string_from_system())
		for line in node_list:
			file.store_line(line)

		print("✅ Výpis uzlů (strom scény) úspěšně uložen do: %s" % OUTPUT_TREE_PATH)
		file.close()
	else:
		print("CHYBA PŘI ZÁPISU HIERARCHIE: Nelze otevřít soubor.")

# ======================================================================
# 2. FUNKCE PRO ZÍSKÁNÍ A ULOŽENÍ VLASTNOSTÍ UZLŮ
# ======================================================================

# Funkce pro sběr klíčových vlastností každého uzlu
func collect_property_data(node: Node):
	var node_info = "UZEL: %s (%s)\n" % [node.name, node.get_class()]

	# Pozice a rotace
	if node is Node2D:
		node_info += "  position: %s\n" % str(node.position)
		node_info += "  rotation: %s\n" % str(rad_to_deg(node.rotation)) + " (ve stupních)\n"
	elif node is Node3D:
		node_info += "  position: %s\n" % str(node.position)
		node_info += "  rotation: %s\n" % str(node.rotation_degrees)

	# Viditelnost
	if node.has_method("is_visible_in_tree"):
		node_info += "  visible: %s\n" % str(node.is_visible_in_tree())

	# Skupiny (OPRAVENÝ BLOK ŘEŠÍCÍ CHYBU 'JOIN')
	var groups = node.get_groups()
	if not groups.is_empty():
		var string_groups = []
		for group_name in groups:
			string_groups.append(String(group_name))

		var joined_groups = ""
		for i in range(string_groups.size()):
			if i > 0:
				joined_groups += ", "
			joined_groups += string_groups[i]

		node_info += "  groups: " + joined_groups + "\n"

	# Uživatelsky definované (exportované) proměnné
	var custom_properties = node.get_property_list()
	for prop in custom_properties:
		if prop.usage & PROPERTY_USAGE_EDITOR:
			# Přeskočení interních proměnných
			if prop.name.begins_with("script_") or prop.name.begins_with("_"):
				continue

			var prop_name = prop.name
			var prop_value = node.get(prop_name)

			# Vynucené převedení hodnoty na string pomocí str()
			node_info += "  %s: %s\n" % [prop_name, str(prop_value)]

	node_info += "--------------------------------------------------------\n"

	found_properties_data.append(node_info)

# Funkce pro uložení dat vlastností do souboru
func write_property_data_to_file():
	var file = FileAccess.open(OUTPUT_PROPERTIES_PATH, FileAccess.WRITE)

	if file:
		var header = "--- Seznam vlastností uzlů (Generováno: %s) ---\n\n" % Time.get_date_string_from_system()
		file.store_string(header)

		var all_properties_info = "".join(found_properties_data)
		file.store_string(all_properties_info)

		print("✅ Data o vlastnostech úspěšně uložena do: %s" % OUTPUT_PROPERTIES_PATH)
		file.close()
	else:
		print("CHYBA: Nelze vytvořit soubor pro vlastnosti uzlů.")

# ======================================================================
# 3. FUNKCE PRO ZÍSKÁNÍ A ULOŽENÍ KÓDŮ SKRIPTŮ
# ======================================================================

# Funkce pro rekurzivní sběr dat o skriptech
func collect_script_data(node: Node):
	var script_resource = node.get_script()
	if script_resource is Script:
		var node_name = node.name
		var node_class = node.get_class()
		var script_path = script_resource.resource_path

		var script_content = FileAccess.get_file_as_string(script_path)

		var output_text = "\n========================================================\n"
		output_text += "UZEL: %s (%s)\n" % [node_name, node_class]
		output_text += "CESTA KE SKRIPTU: %s\n" % script_path
		output_text += "--------------------------------------------------------\n"
		output_text += script_content
		output_text += "\n========================================================\n"

		found_scripts_data.append(output_text)
		print("💾 Nalezen skript: %s na uzlu: %s" % [script_path, node_name])

	# Rekurzivní volání pro potomky
	for child in node.get_children():
		collect_script_data(child)

# Funkce pro uložení dat o skriptech do souboru
func write_script_data_to_file():
	var file = FileAccess.open(OUTPUT_SCRIPTS_SCAN_PATH, FileAccess.WRITE)

	if file:
		var header = "--- Seznam uzlů se skripty (Generováno: %s) ---\n" % Time.get_date_string_from_system()
		file.store_string(header)

		var all_script_info = "".join(found_scripts_data)
		file.store_string(all_script_info)

		print("✅ Data o skriptech úspěšně uložena do: %s" % OUTPUT_SCRIPTS_SCAN_PATH)
		file.close()
	else:
		print("CHYBA: Nelze vytvořit soubor pro skenování skriptů.")

# ======================================================================
# HLAVNÍ FUNKCE (SPUŠTĚNÍ)
# ======================================================================

func _ready():
	print("--- Spouštím kompletní skenování scény Godot ---")

	# 1. ZÍSKÁNÍ A ULOŽENÍ HIERARCHIE STROMU
	found_properties_data.clear()
	var all_nodes_display = get_all_nodes(self, [], 0)
	save_node_list_to_file(all_nodes_display)

	# 2. ULOŽENÍ VLASTNOSTÍ
	if found_properties_data.size() > 0:
		write_property_data_to_file()
	else:
		print("ℹ️ Vlastnosti nebyly nalezeny k uložení.")

	# 3. ZÍSKÁNÍ A ULOŽENÍ SKRIPTŮ
	print("\n--- Spouštím skenování skriptů ---")

	found_scripts_data.clear()
	collect_script_data(self)

	if found_scripts_data.size() > 0:
		write_script_data_to_file()
	else:
		print("ℹ️ Skenování skriptů dokončeno, nebyly nalezeny žádné připojené skripty.")

	print("\n--- Skenování dokončeno! ---")
