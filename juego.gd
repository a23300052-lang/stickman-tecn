extends Node2D

@onready var boton_opciones = $buttons/opciones
@onready var boton_terminal = $buttons/terminal
func _ready():
	boton_opciones.pressed.connect(_on_opciones_pressed)
	boton_terminal.pressed.connect(_on_terminal_pressed)
	
func _on_opciones_pressed():
	get_tree().change_scene_to_file("res://opciones.tscn")
func _on_terminal_pressed():
	get_tree().change_scene_to_file("res://terminal.tscn")
	
