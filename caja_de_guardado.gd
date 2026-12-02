extends Node2D

signal objeto_elegido(datos: Dictionary)

const COLUMNAS := 5
const FILAS := 4

# Posicion de las casillas como fraccion del tamano de la caja
# (medidas de tu imagen; si no calzan, ajusta estos numeros)
const X0 := 0.076
const Y0 := 0.138
const ANCHO := 0.152
const ALTO := 0.187
const PASO_X := 0.173
const PASO_Y := 0.193

var slots: Array[TextureRect] = []
@onready var base: TextureRect = $TextureRect


func _ready():
	for i in COLUMNAS * FILAS:
		var s = TextureRect.new()
		s.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		s.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		s.mouse_filter = Control.MOUSE_FILTER_STOP
		s.gui_input.connect(_on_slot_input.bind(i))
		base.add_child(s)
		slots.append(s)

	base.resized.connect(posicionar_slots)
	posicionar_slots()
	Inventario.cambio.connect(refrescar)
	refrescar()


func posicionar_slots():
	var t = base.size
	for i in slots.size():
		var col = i % COLUMNAS
		var fila = i / COLUMNAS
		slots[i].position = Vector2((X0 + col * PASO_X) * t.x, (Y0 + fila * PASO_Y) * t.y)
		slots[i].size = Vector2(ANCHO * t.x, ALTO * t.y)


func refrescar():
	for i in slots.size():
		if i < Inventario.objetos.size():
			slots[i].texture = Inventario.textura_de(i)
			slots[i].tooltip_text = Inventario.objetos[i]["nombre"]
		else:
			slots[i].texture = null
			slots[i].tooltip_text = ""


func _on_slot_input(event: InputEvent, i: int):
	if event is InputEventMouseButton and event.pressed and i < Inventario.objetos.size():
		if event.button_index == MOUSE_BUTTON_LEFT:
			objeto_elegido.emit(Inventario.objetos[i])
		elif event.button_index == MOUSE_BUTTON_RIGHT:
			Inventario.borrar_objeto(i)
