extends RigidBody3D
class_name ImpactWrench
# Utahovák – interaktivní nástroj, který lze sebrat do ruky hráče (HandMount).

# Volitelné: skupiny pro filtrování (např. "pickup")
@export var group_pickup: StringName = &"pickup"

# Při připojení do ruky chceme dočasně vypnout fyziku
@export var freeze_on_pickup: bool = true

func _ready() -> void:
	if String(group_pickup) != "":
		add_to_group(group_pickup)

# Hlavní vstupní bod volaný hráčem při interakci.
# Použijeme CharacterBody3D (bez nutnosti class_name Player).
func interact(player_node: CharacterBody3D) -> void:
	if player_node == null:
		return

	# Zkus najít komponentu HandMount na hráči
	var hand: Node = player_node.get_node_or_null("./HandMount")
	var hand_mount: HandMount = hand as HandMount
	if hand_mount == null:
		push_warning("Player has no HandMount; cannot attach ImpactWrench.")
		return

	# Pokud už něco drží, nedělej nic
	if hand_mount.has_part():
		print("Hráč už něco drží v ruce, nelze sebrat.")
		return

	# Odpoj se z původního parenta a připoj se do mountu
	if get_parent() != null:
		get_parent().remove_child(self)

	# Zmraz fyziku při držen í (stabilita na mobilu)
	if freeze_on_pickup:
		freeze = true
		sleeping = true
		contact_monitor = false
		continuous_cd = false

	# Připoj do HandMount přes jeho API (sjednocení s TDD komponentou)
	hand_mount.attach_part(self)

	# Reset lokální transformace vůči kotvě (nulová ofset pozice/rotace)
	transform = Transform3D.IDENTITY

	# Volitelně pošli událost do UI/Quest systému (HUD reaguje na taskupdated z Playera)
	if player_node.has_method("_emit_task_text"):
		player_node.call("_emit_task_text", "Doruč nástroj na místo určení.")
