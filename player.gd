extends CharacterBody2D

const SPEED = 200.0
const JUMP_VELOCITY = -400.0

func _ready():
	collision_layer = 1
	collision_mask = 1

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
