extends Area3D

# Tato funkce bude volána z player.gd, když hráč interaguje s touto oblastí
func interact(player_node: Node) -> void:
	var parent_node = get_parent()

	# Zkontrolujeme, zda rodič obsahuje metodu "interact"
	if parent_node and parent_node.has_method("interact"):
		parent_node.interact(player_node)
	else:
		printerr("CHYBA [enter_area.gd]: Rodičovský uzel nemá metodu 'interact'!")
