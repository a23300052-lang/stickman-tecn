extends Control

# Ajusta estas rutas a tus escenas reales
const ESCENA_MENU := "res://menu.tscn"
const ESCENA_JUEGO := "res://juego.tscn"
const ESCENA_CAJA := "res://caja_de_guardado.tscn"

# Espacio virtual para el codigo del jugador (se ajusta solo al lienzo)
const ANCHO_VIRTUAL := 400.0
const ALTO_VIRTUAL := 300.0

var editor_codigo: TextEdit
var consola: RichTextLabel
var lienzo: ColorRect
var capa_mano: Node2D
var capa_codigo: Node2D
var color_actual := Color("#55eaff")
var trazo_actual: Line2D
var caja_abierta: Node = null


func _ready():
	# Que el nodo raiz ocupe toda la ventana
	set_anchors_preset(Control.PRESET_TOP_LEFT)
	position = Vector2.ZERO
	ajustar_tamano()
	get_viewport().size_changed.connect(ajustar_tamano)

	# Si la escena tiene un TextureRect viejo, lo ocultamos para que no tape nada
	var viejo = get_node_or_null("TextureRect")
	if viejo:
		viejo.visible = false

	construir_interfaz()


func ajustar_tamano():
	size = get_viewport_rect().size


func construir_interfaz():

	# FONDO
	var fondo = ColorRect.new()
	fondo.color = Color("#10111f")
	fondo.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	fondo.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(fondo)

	# CONTENEDOR PRINCIPAL
	var principal = VBoxContainer.new()
	principal.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	principal.add_theme_constant_override("separation", 6)
	add_child(principal)

	# BARRA SUPERIOR
	var barra = HBoxContainer.new()
	barra.custom_minimum_size.y = 50
	principal.add_child(barra)

	var titulo = Label.new()
	titulo.text = "  TECNO-TOY  //  TERMINAL DE CREACION"
	titulo.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	titulo.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	titulo.add_theme_color_override("font_color", Color("#55eaff"))
	titulo.add_theme_font_size_override("font_size", 22)
	barra.add_child(titulo)

	crear_boton(barra, "CAJA", alternar_caja)
	crear_boton(barra, "VOLVER", volver_al_menu)
	crear_boton(barra, "NUEVO", nuevo)
	crear_boton(barra, "SALIR", salir_del_juego)

	# ZONA CENTRAL
	var zona = HBoxContainer.new()
	zona.size_flags_vertical = Control.SIZE_EXPAND_FILL
	principal.add_child(zona)

	# PANEL DE DIBUJO
	var panel_dibujo = VBoxContainer.new()
	panel_dibujo.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	panel_dibujo.size_flags_vertical = Control.SIZE_EXPAND_FILL
	zona.add_child(panel_dibujo)

	var titulo_dibujo = Label.new()
	titulo_dibujo.text = "LIENZO DE OBJETOS"
	titulo_dibujo.add_theme_color_override("font_color", Color("#55eaff"))
	titulo_dibujo.add_theme_font_size_override("font_size", 18)
	panel_dibujo.add_child(titulo_dibujo)

	lienzo = ColorRect.new()
	lienzo.color = Color("#202438")
	lienzo.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	lienzo.size_flags_vertical = Control.SIZE_EXPAND_FILL
	lienzo.clip_contents = true
	lienzo.mouse_filter = Control.MOUSE_FILTER_STOP
	lienzo.gui_input.connect(_on_lienzo_input)
	panel_dibujo.add_child(lienzo)

	capa_mano = Node2D.new()
	lienzo.add_child(capa_mano)
	capa_codigo = Node2D.new()
	lienzo.add_child(capa_codigo)

	# BOTONES DEL DIBUJO
	var botones_dibujo = HBoxContainer.new()
	panel_dibujo.add_child(botones_dibujo)

	crear_boton(botones_dibujo, "BORRAR", borrar_dibujo)
	crear_boton(botones_dibujo, "GUARDAR DIBUJO", guardar_dibujo)

	var selector = ColorPickerButton.new()
	selector.text = "COLOR"
	selector.color = color_actual
	selector.custom_minimum_size = Vector2(120, 40)
	selector.color_changed.connect(func(c): color_actual = c)
	botones_dibujo.add_child(selector)

	# PANEL DE CODIGO
	var panel_codigo = VBoxContainer.new()
	panel_codigo.custom_minimum_size.x = 350
	panel_codigo.size_flags_vertical = Control.SIZE_EXPAND_FILL
	zona.add_child(panel_codigo)

	var titulo_codigo = Label.new()
	titulo_codigo.text = "EDITOR DE CODIGO"
	titulo_codigo.add_theme_color_override("font_color", Color("#c18aff"))
	titulo_codigo.add_theme_font_size_override("font_size", 18)
	panel_codigo.add_child(titulo_codigo)

	editor_codigo = TextEdit.new()
	editor_codigo.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	editor_codigo.size_flags_vertical = Control.SIZE_EXPAND_FILL
	editor_codigo.placeholder_text = "# Programa tu objeto aqui..."
	editor_codigo.add_theme_color_override("background_color", Color("#171827"))
	editor_codigo.add_theme_color_override("font_color", Color("#b9f5ff"))
	editor_codigo.add_theme_font_size_override("font_size", 16)
	panel_codigo.add_child(editor_codigo)

	var fila_ejecutar = HBoxContainer.new()
	panel_codigo.add_child(fila_ejecutar)
	crear_boton(fila_ejecutar, "EJECUTAR", ejecutar)
	crear_boton(fila_ejecutar, "EJEMPLO ALAS", cargar_ejemplo_alas)
	crear_boton(fila_ejecutar, "JUGAR", ir_al_juego)

	# CONSOLA
	var titulo_consola = Label.new()
	titulo_consola.text = "CONSOLA"
	titulo_consola.add_theme_color_override("font_color", Color("#79ffae"))
	principal.add_child(titulo_consola)

	consola = RichTextLabel.new()
	consola.bbcode_enabled = true
	consola.scroll_following = true
	consola.custom_minimum_size.y = 100
	consola.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	consola.add_theme_color_override("default_color", Color("#79ffae"))
	principal.add_child(consola)
	log_consola("Sistema iniciado. Terminal lista.")


func crear_boton(contenedor: Control, texto: String, accion: Callable):
	var boton = Button.new()
	boton.text = texto
	boton.custom_minimum_size = Vector2(120, 40)
	boton.add_theme_color_override("font_color", Color("#55eaff"))
	boton.pressed.connect(accion)
	contenedor.add_child(boton)


func log_consola(texto: String):
	consola.append_text(texto + "\n")


# ---------- DIBUJO CON MOUSE ----------

func _on_lienzo_input(event: InputEvent):
	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT:
		if event.pressed:
			trazo_actual = Line2D.new()
			trazo_actual.width = 4
			trazo_actual.default_color = color_actual
			trazo_actual.begin_cap_mode = Line2D.LINE_CAP_ROUND
			trazo_actual.end_cap_mode = Line2D.LINE_CAP_ROUND
			trazo_actual.add_point(event.position)
			trazo_actual.add_point(event.position + Vector2(0.1, 0))
			capa_mano.add_child(trazo_actual)
		else:
			trazo_actual = null
	elif event is InputEventMouseMotion and trazo_actual:
		trazo_actual.add_point(event.position)


func borrar_dibujo():
	for h in capa_mano.get_children():
		h.queue_free()
	for h in capa_codigo.get_children():
		h.queue_free()
	log_consola("Lienzo borrado.")


func guardar_dibujo():
	# Cerramos la caja si esta abierta para que no salga en la captura
	if caja_abierta:
		alternar_caja()
	await RenderingServer.frame_post_draw

	var img = get_viewport().get_texture().get_image()
	img = img.get_region(Rect2i(lienzo.get_global_rect()))
	img.resize(128, int(128.0 * img.get_height() / img.get_width()))

	if Inventario.guardar_objeto(img, editor_codigo.text):
		log_consola("Objeto guardado en la caja (%d/20)" % Inventario.objetos.size())
	else:
		log_consola("[color=#ff6b6b]La caja esta llena (20/20).[/color]")


# ---------- CAJA DE GUARDADO ----------

func alternar_caja():
	if caja_abierta:
		caja_abierta.queue_free()
		caja_abierta = null
		return

	caja_abierta = load(ESCENA_CAJA).instantiate()
	add_child(caja_abierta)
	caja_abierta.objeto_elegido.connect(_on_objeto_elegido)

	# Centrar la caja en la pantalla
	await get_tree().process_frame
	if caja_abierta:
		var tam = caja_abierta.get_node("TextureRect").size
		caja_abierta.position = (size - tam) / 2.0


func _on_objeto_elegido(datos: Dictionary):
	editor_codigo.text = datos["codigo"]
	alternar_caja()
	ejecutar()
	log_consola("Objeto cargado: " + datos["nombre"])


# ---------- MINI LENGUAJE ----------
# color #hex
# circulo x y radio
# cuadro x y ancho alto
# linea x1 y1 x2 y2
# poligono x1 y1 x2 y2 x3 y3 ...   (minimo 3 puntos)
# El espacio de codigo es de 400 x 300

func cargar_ejemplo_alas():
	editor_codigo.text = """# ALAS DE PRUEBA
color #55eaff
poligono 180 140 120 90 50 70 30 100 70 130 40 150 90 170 60 200 130 190 180 165

color #c18aff
poligono 220 140 280 90 350 70 370 100 330 130 360 150 310 170 340 200 270 190 220 165

color #ffffff
circulo 200 150 22

color #10111f
circulo 193 145 4
circulo 207 145 4
"""
	log_consola("Ejemplo de alas cargado. Presiona EJECUTAR.")


func ejecutar():
	for h in capa_codigo.get_children():
		h.queue_free()

	var escala = min(lienzo.size.x / ANCHO_VIRTUAL, lienzo.size.y / ALTO_VIRTUAL)
	capa_codigo.scale = Vector2(escala, escala)
	capa_codigo.position = (lienzo.size - Vector2(ANCHO_VIRTUAL, ALTO_VIRTUAL) * escala) / 2.0

	var color = color_actual
	var num_linea = 0
	var errores = 0

	for linea in editor_codigo.text.split("\n"):
		num_linea += 1
		linea = linea.strip_edges()
		if linea == "" or linea.begins_with("#"):
			continue

		var p = linea.split(" ", false)
		match p[0].to_lower():
			"color":
				if p.size() < 2:
					error_linea(num_linea, "color necesita un valor")
					errores += 1
				else:
					color = Color.from_string(p[1], color)
			"circulo":
				if p.size() < 4:
					error_linea(num_linea, "usa: circulo x y radio")
					errores += 1
				else:
					crear_circulo(Vector2(float(p[1]), float(p[2])), float(p[3]), color)
			"cuadro":
				if p.size() < 5:
					error_linea(num_linea, "usa: cuadro x y ancho alto")
					errores += 1
				else:
					crear_cuadro(Rect2(float(p[1]), float(p[2]), float(p[3]), float(p[4])), color)
			"linea":
				if p.size() < 5:
					error_linea(num_linea, "usa: linea x1 y1 x2 y2")
					errores += 1
				else:
					crear_linea(Vector2(float(p[1]), float(p[2])), Vector2(float(p[3]), float(p[4])), color)
			"poligono":
				if p.size() < 7 or (p.size() - 1) % 2 != 0:
					error_linea(num_linea, "usa: poligono x1 y1 x2 y2 x3 y3 ...")
					errores += 1
				else:
					var pts = PackedVector2Array()
					for i in range(1, p.size(), 2):
						pts.append(Vector2(float(p[i]), float(p[i + 1])))
					crear_poligono(pts, color)
			_:
				error_linea(num_linea, "comando desconocido: " + p[0])
				errores += 1

	if errores == 0:
		log_consola("Programa ejecutado sin errores.")
	else:
		log_consola("[color=#ff6b6b]Ejecutado con %d error(es).[/color]" % errores)


func error_linea(n: int, msg: String):
	log_consola("[color=#ff6b6b]Linea %d: %s[/color]" % [n, msg])


func crear_circulo(centro: Vector2, radio: float, col: Color):
	var pts = PackedVector2Array()
	for i in 32:
		pts.append(centro + Vector2.RIGHT.rotated(TAU * i / 32.0) * radio)
	crear_poligono(pts, col)


func crear_cuadro(r: Rect2, col: Color):
	crear_poligono(PackedVector2Array([
		r.position,
		r.position + Vector2(r.size.x, 0),
		r.position + r.size,
		r.position + Vector2(0, r.size.y)
	]), col)


func crear_poligono(pts: PackedVector2Array, col: Color):
	var pol = Polygon2D.new()
	pol.polygon = pts
	pol.color = col
	capa_codigo.add_child(pol)


func crear_linea(a: Vector2, b: Vector2, col: Color):
	var l = Line2D.new()
	l.width = 4
	l.default_color = col
	l.add_point(a)
	l.add_point(b)
	capa_codigo.add_child(l)


# ---------- NAVEGACION ----------

func nuevo():
	borrar_dibujo()
	editor_codigo.text = ""
	log_consola("Nuevo objeto.")


func volver_al_menu():
	get_tree().change_scene_to_file(ESCENA_MENU)


func ir_al_juego():
	get_tree().change_scene_to_file(ESCENA_JUEGO)


func salir_del_juego():
	get_tree().quit()
