# res://scripts/autoloads/event_bus.gd
extends Node
# EventBus – globální signálový hub dle TDD (bez class_name, aby nekolidoval s Autoload Name).
# Pozn.: @warning_ignore("UNUSED_SIGNAL") potlačí dočasně varování, než budou signály reálně používány.

# Economy
@warning_ignore("UNUSED_SIGNAL")
signal money_changed(new_amount: int)
@warning_ignore("UNUSED_SIGNAL")
signal reputation_changed(new_reputation: int)

# Player
@warning_ignore("UNUSED_SIGNAL")
signal player_needs_critical(need_type: String)
@warning_ignore("UNUSED_SIGNAL")
signal player_leveled_up(new_level: int)

# Work
@warning_ignore("UNUSED_SIGNAL")
signal contract_accepted(contract)
@warning_ignore("UNUSED_SIGNAL")
signal contract_completed(contract, rating: float)
@warning_ignore("UNUSED_SIGNAL")
signal task_completed(task)

# World
@warning_ignore("UNUSED_SIGNAL")
signal region_loaded(region_coords: Vector2i)
@warning_ignore("UNUSED_SIGNAL")
signal region_unloaded(region_coords: Vector2i)

# UI
@warning_ignore("UNUSED_SIGNAL")
signal notification_requested(title: String, message: String, icon: Texture2D)
@warning_ignore("UNUSED_SIGNAL")
signal dialog_opened(dialog_type: String)
@warning_ignore("UNUSED_SIGNAL")
signal dialog_closed
