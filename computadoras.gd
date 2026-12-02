class_name Computadora
extends Area2D

const MAX_PASOS := 5000
const MAX_REPETICIONES := 500

const EJEMPLOS := [
"""# EJEMPLO 1: variables, repetir y si
x = 40
repetir 5
  circulo x 100 20
  decir "circulo en x = " + str(x)
  x = x + 50
fin
si x > 200
  decir "x es grande"
sino
  decir "x es chico"
fin
""",
"""# EJEMPLO 2: una casa con variables
fondo #10111f
x = 100
y = 150
color #ffcc55
cuadro x y 120 90
color #ff5566
linea x y x+60 y-50
linea x+60 y-50 x+120 y
color #55eaff
cuadro x+45 y+40 30 50
"""
]

var jugador_cerca := false
var abierta := false

var ui: CanvasLayer
var lienzo: ColorRect
var capa: Node2D
var salida: RichTextLabel
var entrada: LineEdit
var programa: TextEdit
var aviso: Label
var etiqueta_herramienta: Label

var herramienta := "lapiz"
var color_trazo := Color("#55eaff")
var grosor := 4.0
var trazo: Line2D

var color_codigo := Color("#55eaff")
var grosor_codigo := 4.0
var variables := {}
var pasos := 0
var eval_ok := true
var regex_asignacion := RegEx.new()
var indice_ejemplo := 0


func _ready():
	process_mode = Node.PROCESS_MODE_ALWAYS

	var forma = CollisionShape2D.new()
	var rect = RectangleShape2D.new()
	rect.size = Vector2(120, 90)
	forma.shape = rect
	add_child(forma)

	body_entered.connect(_on_body_entered)
	body_exited.connect(_on_body_exited)

	aviso = Label.new()
	aviso.text = "Presiona E"
	aviso.position = Vector2(-36, -70)
	aviso.visible = false
	add_child(aviso)

	regex_asignacion.compile("^([a-zA-Z_][a-zA-Z0-9_]*)\\s*=(?!=)\\s*(.+)$")


func _draw():
	draw_rect(Rect2(-26, -40, 52, 38), Color("#1b1d33"))
	draw_rect(Rect2(-22, -36, 44, 30), Color("#55eaff"))
	draw_rect(Rect2(-18, -32, 36, 22), Color("#10111f"))
	draw_rect(Rect2(-5, -2, 10, 8), Color("#1b1d33"))
	draw_rect(Rect2(-16, 6, 32, 5), Color("#1b1d33"))


func _es_jugador(b: Node) -> bool:
	return b.is_in_group("player") or b.name.to_lower() == "player"


func _on_body_entered(b: Node):
	if _es_jugador(b):
		jugador_cerca = true
		aviso.visible = true


func _on_body_exited(b: Node):
	if _es_jugador(b):
		jugador_cerca = false
		aviso.visible = false


func _unhandled_input(event):
	if event is InputEventKey and event.pressed and not event.echo:
		if abierta and event.keycode == KEY_ESCAPE:
			cerrar()
		elif not abierta and jugador_cerca and event.keycode == KEY_E:
			abrir()


func abrir():
	if ui == null:
		construir_ui()
	ui.visible = true
	abierta = true
	get_tree().paused = true
	entrada.call_deferred("grab_focus")


func cerrar():
	ui.visible = false
	abierta = false
	get_tree().paused = false


func construir_ui():
	ui = CanvasLayer.new()
	ui.layer = 100
	ui.process_mode = Node.PROCESS_MODE_ALWAYS
	add_child(ui)

	var velo = ColorRect.new()
	velo.color = Color(0, 0, 0, 0.6)
	velo.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	ui.add_child(velo)

	var ventana = PanelContainer.new()
	ventana.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	ventana.offset_left = 40
	ventana.offset_top = 30
	ventana.offset_right = -40
	ventana.offset_bottom = -30
	var estilo = StyleBoxFlat.new()
	estilo.bg_color = Color("#10111f")
	estilo.border_color = Color("#55eaff")
	estilo.set_border_width_all(2)
	estilo.set_content_margin_all(10)
	ventana.add_theme_stylebox_override("panel", estilo)
	ui.add_child(ventana)

	var principal = VBoxContainer.new()
	principal.add_theme_constant_override("separation", 8)
	ventana.add_child(principal)

	var barra = HBoxContainer.new()
	principal.add_child(barra)
	var titulo = Label.new()
	titulo.text = "COMPU-TOY OS  //  APRENDE LOGICA"
	titulo.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	titulo.add_theme_color_override("font_color", Color("#55eaff"))
	titulo.add_theme_font_size_override("font_size", 20)
	barra.add_child(titulo)
	crear_boton(barra, "CERRAR (ESC)", cerrar)

	var zona = HBoxContainer.new()
	zona.size_flags_vertical = Control.SIZE_EXPAND_FILL
	zona.add_theme_constant_override("separation", 10)
	principal.add_child(zona)

	var izq = VBoxContainer.new()
	izq.custom_minimum_size.x = 150
	zona.add_child(izq)

	izq.add_child(crear_titulo("HERRAMIENTAS", Color("#c18aff")))
	crear_boton(izq, "LAPIZ", func(): elegir("lapiz"))
	crear_boton(izq, "BORRADOR", func(): elegir("borrador"))
	crear_boton(izq, "LINEA", func(): elegir("linea"))
	etiqueta_herramienta = Label.new()
	etiqueta_herramienta.add_theme_color_override("font_color", Color("#79ffae"))
	izq.add_child(etiqueta_herramienta)
	elegir("lapiz")

	izq.add_child(crear_titulo("COLOR", Color("#c18aff")))
	var selector = ColorPickerButton.new()
	selector.color = color_trazo
	selector.custom_minimum_size = Vector2(0, 30)
	selector.color_changed.connect(func(c): color_trazo = c)
	izq.add_child(selector)

	izq.add_child(crear_titulo("GROSOR", Color("#c18aff")))
	var slider = HSlider.new()
	slider.min_value = 1
	slider.max_value = 30
	slider.value = grosor
	slider.custom_minimum_size = Vector2(0, 24)
	slider.value_changed.connect(func(v): grosor = v)
	izq.add_child(slider)

	izq.add_child(crear_titulo("FONDO", Color("#c18aff")))
	var selector_fondo = ColorPickerButton.new()
	selector_fondo.color = Color("#202438")
	selector_fondo.custom_minimum_size = Vector2(0, 30)
	selector_fondo.color_changed.connect(poner_fondo)
	izq.add_child(selector_fondo)

	crear_boton(izq, "BORRAR TODO", borrar_lienzo)
	crear_boton(izq, "GUARDAR PNG", guardar_dibujo)

	lienzo = ColorRect.new()
	lienzo.color = Color("#202438")
	lienzo.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	lienzo.size_flags_vertical = Control.SIZE_EXPAND_FILL
	lienzo.clip_contents = true
	lienzo.mouse_filter = Control.MOUSE_FILTER_STOP
	lienzo.gui_input.connect(_on_lienzo_input)
	zona.add_child(lienzo)
	capa = Node2D.new()
	lienzo.add_child(capa)

	var der = VBoxContainer.new()
	der.custom_minimum_size.x = 340
	zona.add_child(der)

	der.add_child(crear_titulo("TERMINAL", Color("#79ffae")))
	salida = RichTextLabel.new()
	salida.bbcode_enabled = true
	salida.scroll_following = true
	salida.size_flags_vertical = Control.SIZE_EXPAND_FILL
	var estilo_salida = StyleBoxFlat.new()
	estilo_salida.bg_color = Color("#171827")
	estilo_salida.set_content_margin_all(6)
	salida.add_theme_stylebox_override("normal", estilo_salida)
	der.add_child(salida)

	entrada = LineEdit.new()
	entrada.placeholder_text = "escribe un comando (ayuda)"
	entrada.add_theme_color_override("font_color", Color("#b9f5ff"))
	entrada.text_submitted.connect(_on_entrada_enviada)
	der.add_child(entrada)

	der.add_child(crear_titulo("PROGRAMA", Color("#c18aff")))
	programa = TextEdit.new()
	programa.custom_minimum_size.y = 170
	programa.add_theme_color_override("background_color", Color("#171827"))
	programa.add_theme_color_override("font_color", Color("#b9f5ff"))
	programa.add_theme_font_size_override("font_size", 14)
	programa.text = EJEMPLOS[0]
	der.add_child(programa)

	var fila = HBoxContainer.new()
	der.add_child(fila)
	crear_boton(fila, "EJECUTAR", ejecutar_programa)
	crear_boton(fila, "EJEMPLO", siguiente_ejemplo)

	escribir("COMPU-TOY OS listo. Escribe 'ayuda'.", "#79ffae")


func crear_titulo(texto: String, col: Color) -> Label:
	var l = Label.new()
	l.text = texto
	l.add_theme_color_override("font_color", col)
	l.add_theme_font_size_override("font_size", 16)
	return l


func crear_boton(padre: Control, texto: String, accion: Callable):
	var b = Button.new()
	b.text = texto
	b.custom_minimum_size = Vector2(0, 34)
	b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	b.add_theme_color_override("font_color", Color("#55eaff"))
	b.pressed.connect(accion)
	padre.add_child(b)


func elegir(h: String):
	herramienta = h
	if etiqueta_herramienta:
		etiqueta_herramienta.text = "Activa: " + h


func escribir(texto: String, col: String = "#79ffae"):
	salida.append_text("[color=%s]%s[/color]\n" % [col, texto.replace("[", "[lb]")])


func siguiente_ejemplo():
	indice_ejemplo = (indice_ejemplo + 1) % EJEMPLOS.size()
	programa.text = EJEMPLOS[indice_ejemplo]


func _on_lienzo_input(event: InputEvent):
	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT:
		if event.pressed:
			trazo = Line2D.new()
			var borrando = herramienta == "borrador"
			trazo.width = grosor * 3.0 if borrando else grosor
			trazo.default_color = lienzo.color if borrando else color_trazo
			trazo.begin_cap_mode = Line2D.LINE_CAP_ROUND
			trazo.end_cap_mode = Line2D.LINE_CAP_ROUND
			if borrando:
				trazo.add_to_group("borrador")
			trazo.add_point(event.position)
			trazo.add_point(event.position + Vector2(0.1, 0))
			capa.add_child(trazo)
		else:
			trazo = null
	elif event is InputEventMouseMotion and trazo != null:
		if herramienta == "linea":
			trazo.set_point_position(1, event.position)
		else:
			trazo.add_point(event.position)


func poner_fondo(c: Color):
	lienzo.color = c
	for n in get_tree().get_nodes_in_group("borrador"):
		n.default_color = c


func borrar_lienzo():
	for h in capa.get_children():
		h.queue_free()
	trazo = null


func guardar_dibujo():
	await RenderingServer.frame_post_draw
	var img = get_viewport().get_texture().get_image()
	img = img.get_region(Rect2i(lienzo.get_global_rect()))
	var ruta = "user://compu_dibujo.png"
	img.save_png(ruta)
	escribir("Guardado en " + ProjectSettings.globalize_path(ruta))
