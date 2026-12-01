extends Control

@onready var boton_play = $buttons/Play
@onready var boton_opciones = $buttons/opciones
@onready var boton_salir = $buttons/salir

func _ready():
	boton_play.pressed.connect(_on_play_pressed)
	boton_opciones.pressed.connect(_on_opciones_pressed)
	boton_salir.pressed.connect(_on_salir_pressed)

func _on_play_pressed():
	get_tree().change_scene_to_file("res://juego.tscn")

func _on_opciones_pressed():
	get_tree().change_scene_to_file("res://opciones.tscn")

func _on_salir_pressed():
	get_tree().quit()
