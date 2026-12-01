extends Node2D

@onready var boton_volver = $menu/volver
@onready var boton_salir = $menu/salir

func _ready():
	boton_volver.pressed.connect(_on_volver_pressed)
	boton_salir.pressed.connect(_on_salir_pressed)

func _on_volver_pressed():
	get_tree().change_scene_to_file("res://menu.tscn")

func _on_salir_pressed():
	get_tree().quit()
