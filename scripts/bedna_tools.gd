# Filename: bedna_tools.gd
extends StaticBody3D

# Signály
signal menu_zobrazeno # Tento signál bude emitován, když se má menu zobrazit

# Odkazy na uzly (ujisti se, že názvy odpovídají tvé scéně)
@onready var closed_mesh: MeshInstance3D = $BednaZ
@onready var open_mesh: MeshInstance3D = $BednaO
@onready var detection_area: Area3D = $detection_area
@onready var naradi_menu: Control = $NaradiMenu # Předpokládáme, že NaradiMenu je přímý potomek bedny

# Proměnné
var player_in_range: bool = false

func _ready() -> void:
	print("DEBUG [bedna_tools.gd] _ready: Inicializace bedny s nářadím.")

	if closed_mesh:
		closed_mesh.show()
	else:
		printerr("CHYBA [bedna_tools.gd]: Uzel 'BednaZ' (model zavřené bedny) nenalezen!")

	if open_mesh:
		open_mesh.hide()
	else:
		printerr("CHYBA [bedna_tools.gd]: Uzel 'BednaO' (model otevřené bedny) nenalezen!")

	if detection_area:
		detection_area.body_entered.connect(_on_area_body_entered)
		detection_area.body_exited.connect(_on_area_body_exited)
		print("INFO [bedna_tools.gd]: Detekční oblast nastavena.")
	else:
		printerr("CHYBA [bedna_tools.gd]: detection_area nenalezena!")

	if naradi_menu:
		# naradi_menu.hide() # Menu se skryje samo ve svém _ready nebo hide_menu
		if naradi_menu.has_method("open_menu"):
			menu_zobrazeno.connect(naradi_menu.open_menu)
			print("INFO [bedna_tools.gd]: NaradiMenu nalezeno a signál 'menu_zobrazeno' propojen s 'open_menu'.")
		else:
			printerr("CHYBA [bedna_tools.gd]: NaradiMenu nemá metodu 'open_menu'!")
		# Počáteční skrytí by mělo být řešeno v naradi_menu.gd's _ready nebo hide_menu voláním
		# Pokud je naradi_menu Control uzel, bude jeho 'visible' vlastnost respektována.
		# Pro jistotu zde můžeme zavolat hide_menu, pokud je to žádoucí chování při startu bedny.
		if naradi_menu.has_method("hide_menu"):
			naradi_menu.hide_menu() # Ujistí se, že je skryté a myš je zachycena
		
	else:
		printerr("CHYBA [bedna_tools.gd]: NaradiMenu nenalezeno!")

func interact(interacting_node: Node) -> void:
	if interacting_node.is_in_group("player") and player_in_range:
		print("DEBUG [bedna_tools.gd]: Interakce s bednou provedena hráčem v dosahu.")
		_zobraz_menu_naradi()
	elif not player_in_range:
		print("DEBUG [bedna_tools.gd]: Pokus o interakci, ale hráč není v dosahu.")

func _on_area_body_entered(body: Node) -> void:
	if body.is_in_group("player"):
		player_in_range = true
		print("DEBUG [bedna_tools.gd]: Hráč vstoupil do detekční oblasti. Bedna se otevírá.")
		if closed_mesh: closed_mesh.hide()
		if open_mesh: open_mesh.show()

func _on_area_body_exited(body: Node) -> void:
	if body.is_in_group("player"):
		player_in_range = false
		print("DEBUG [bedna_tools.gd]: Hráč opustil detekční oblast. Bedna se zavírá.")
		if open_mesh: open_mesh.hide()
		if closed_mesh: closed_mesh.show()
		
		if naradi_menu and naradi_menu.visible:
			if naradi_menu.has_method("hide_menu"):
				naradi_menu.hide_menu() # Použij metodu z naradi_menu pro korektní skrytí a správu myši
				print("INFO [bedna_tools.gd]: Menu nářadí skryto, protože hráč opustil dosah.")
			else:
				naradi_menu.hide() # Fallback, pokud metoda neexistuje (méně ideální)
				Input.set_mouse_mode(Input.MOUSE_MODE_CAPTURED) # Manuální správa myši
				print("VAROVÁNÍ [bedna_tools.gd]: NaradiMenu nemá metodu 'hide_menu', použito naradi_menu.hide().")

func _zobraz_menu_naradi() -> void:
	if is_instance_valid(naradi_menu):
		if not naradi_menu.visible:
			emit_signal("menu_zobrazeno") # Toto zavolá naradi_menu.open_menu()
			print("INFO [bedna_tools.gd]: Signál 'menu_zobrazeno' emitován pro NaradiMenu.")
		else:
			# Pokud je menu již viditelné, můžeme ho například skrýt (toggle efekt)
			if naradi_menu.has_method("hide_menu"):
				naradi_menu.hide_menu()
			else:
				naradi_menu.hide()
				Input.set_mouse_mode(Input.MOUSE_MODE_CAPTURED)
			print("INFO [bedna_tools.gd]: Menu nářadí je již zobrazeno (nebo byl pokus o toggle - aktuálně nedělá nic).")
	else:
		printerr("CHYBA [bedna_tools.gd]: Menu nářadí nenalezeno při pokusu o zobrazení!")
