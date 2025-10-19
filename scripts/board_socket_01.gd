extends Area3D

# Exportovaná proměnná pro materiál, který se použije pro zvýraznění v editoru.
@export var highlight_material: Material

# Reference na hlavní skript pro stavění.
@onready var constructor: ShelfConstructor = null
# Reference na vizuální síť (mesh) tohoto socketu.
@onready var mesh: MeshInstance3D = $MeshInstance3D
# Zde si uložíme původní materiál, abychom ho mohli po zrušení zvýraznění vrátit.
var original_material: Material

func _ready():
	# Najde v celé scéně uzel se skupinou "shelf_constructor".
	constructor = get_tree().get_first_node_in_group("shelf_constructor")
	if not constructor:
		printerr("KRITICKÁ CHYBA [board_socket_01.gd]: Uzel se skupinou 'shelf_constructor' nenalezen!")
		return
	
	# Uloží původní materiál pro pozdější obnovení.
	if mesh:
		original_material = mesh.get_surface_override_material(0)
	else:
		printerr("CHYBA [board_socket_01.gd]: V uzlu '", name, "' chybí potomek MeshInstance3D pro zvýraznění.")
	
	# Připojí se k signálům, které detekují vstup a výstup fyzikálních těles.
	body_entered.connect(_on_body_entered)
	body_exited.connect(_on_body_exited)
	
	print("INFO [board_socket_01.gd]: ", name, " inicializován.")

func _on_body_entered(body: Node3D):
	if not constructor: return
		
	# Zkontroluje, zda do oblasti vstoupil díl, který hráč právě drží.
	if body is RigidBody3D and body == constructor.held_part:
		# Pokud ano, nastaví tento socket jako aktivní cíl pro zacvaknutí.
		constructor.snap_target = self
		print("Socket aktivní: ", name)
		_show_highlight(true)

func _on_body_exited(body: Node3D):
	if not constructor: return
		
	# Zkontroluje, zda oblast opustil držený díl A ZÁROVEŇ tento socket byl cíl.
	if body is RigidBody3D and body == constructor.held_part and constructor.snap_target == self:
		# Zruší tento socket jako cíl a vypne zvýraznění.
		constructor.snap_target = null
		print("Socket neaktivní: ", name)
		_show_highlight(false)

# Funkce pro zapnutí/vypnutí vizuálního zvýraznění.
func _show_highlight(_show: bool):
	if not mesh: return
	
	if _show and highlight_material:
		# Pokud se má zvýraznit a máme materiál, použije ho.
		mesh.set_surface_override_material(0, highlight_material)
	else:
		# Jinak vrátí původní materiál.
		mesh.set_surface_override_material(0, original_material)
