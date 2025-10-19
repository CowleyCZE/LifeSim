# Filename: res://scripts/naradi_menu.gd
extends Control

signal naradi_vybrano(naradi_id: String)

@onready var socket13_button: Button = $NaradiContainer/socket13_button
@onready var socket15_button: Button = $NaradiContainer/socket15_button
@onready var socket17_button: Button = $NaradiContainer/socket17_button
@onready var socket19_button: Button = $NaradiContainer/socket19_button
@onready var prazdna2_button: Button = $NaradiContainer/prazdna2_button
@onready var prazdna_button: Button = $NaradiContainer/prazdna_button
@onready var vrtackaZel_button: Button = $NaradiContainer/vrtackaZel_button
@onready var utahovacka_button: Button = $NaradiContainer/utahovacka_button
@onready var close_button: Button = $NaradiContainer/close_button

func _ready() -> void:
	print("DEBUG [naradi_menu.gd] _ready: Inicializace menu nářadí.")

	visible = false
	Input.set_mouse_mode(Input.MOUSE_MODE_CAPTURED)

	_safe_connect_button(socket13_button, "socket_13mm")
	_safe_connect_button(socket15_button, "socket_15mm")
	_safe_connect_button(socket17_button, "socket_17mm")
	_safe_connect_button(socket19_button, "socket_19mm")
	_safe_connect_button(prazdna2_button, "empty_slot_2")
	_safe_connect_button(prazdna_button, "empty_slot_1")
	_safe_connect_button(vrtackaZel_button, "drill_iron")
	_safe_connect_button(utahovacka_button, "utahovacka")

	if close_button:
		if not close_button.pressed.is_connected(hide_menu):
			close_button.pressed.connect(hide_menu)
		print("INFO [naradi_menu.gd]: CloseButton nalezen a propojen.")
	else:
		printerr("CHYBA [naradi_menu.gd]: CloseButton nenalezen!")

func _safe_connect_button(btn: Button, tool_id: String) -> void:
	if btn == null:
		printerr("CHYBA [naradi_menu.gd]: Tlačítko pro ", tool_id, " nenalezeno!")
		return
	var cb := Callable(self, "_on_tool_button_pressed").bind(tool_id)
	if not btn.pressed.is_connected(cb):
		btn.pressed.connect(cb)

func open_menu() -> void:
	visible = true
	Input.set_mouse_mode(Input.MOUSE_MODE_VISIBLE)
	if socket13_button:
		socket13_button.grab_focus()
	print("INFO [naradi_menu.gd]: Menu nářadí zobrazeno, myš uvolněna.")

func hide_menu() -> void:
	visible = false
	Input.set_mouse_mode(Input.MOUSE_MODE_CAPTURED)
	print("INFO [naradi_menu.gd]: Menu nářadí skryto, myš zachycena.")

func _on_tool_button_pressed(tool_id: String) -> void:
	if tool_id.begins_with("empty_slot"):
		print("INFO [naradi_menu.gd]: Kliknuto na prázdný slot, žádná akce.")
	else:
		emit_signal("naradi_vybrano", tool_id)
		print("INFO [naradi_menu.gd]: Vybráno nářadí: ", tool_id)
	hide_menu()
