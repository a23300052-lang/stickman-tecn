extends CharacterBody2D

const ESCENA_OPCIONES := "res://opciones.tscn"
const ESCENA_TERMINAL := "res://terminal.tscn"
const SPEED = 200.0
const JUMP_VELOCITY = -400.0


func _ready():
	collision_layer = 1
	collision_mask = 1
	_preparar_hud()


func _physics_process(delta):

	# Gravedad
	if not is_on_floor():
		velocity += get_gravity() * delta

	# Salto
	if Input.is_action_just_pressed("arriba") and is_on_floor():
		velocity.y = JUMP_VELOCITY

	# Movimiento horizontal
	var direccion = Input.get_axis("izquierda", "derecha")
	velocity.x = direccion * SPEED

	# Movimiento y colisiones
	move_and_slide()


func _preparar_hud():
	var cajas = get_node_or_null("buttons")
	if cajas == null:
		push_warning("No encuentro el nodo 'buttons' dentro de player")
		return

	# Capa de pantalla: se queda fija en la camara
	var capa = CanvasLayer.new()
	capa.layer = 50
	add_child(capa)
	cajas.reparent(capa, false)
	cajas.position = Vector2(16, 16)
	cajas.rotation = 0
	cajas.scale = Vector2.ONE
	cajas.size = Vector2.ZERO          # que se ajuste al contenido

	# Tamano uniforme para los iconos
	for b in cajas.get_children():
		if b is TextureButton:
			b.ignore_texture_size = true
			b.stretch_mode = TextureButton.STRETCH_KEEP_ASPECT_CENTERED
			b.custom_minimum_size = Vector2(64, 64)
			b.focus_mode = Control.FOCUS_NONE   # no roba las flechas del teclado

	_conectar(cajas.get_node_or_null("opciones"), ESCENA_OPCIONES)
	_conectar(cajas.get_node_or_null("terminal"), ESCENA_TERMINAL)


func _conectar(boton: BaseButton, escena: String):
	if boton == null:
		return
	# Si ya lo conectaste desde el editor, no lo duplica
	if boton.pressed.get_connections().is_empty():
		boton.pressed.connect(func(): get_tree().change_scene_to_file(escena))
