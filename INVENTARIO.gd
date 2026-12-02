extends Node

signal cambio

const RUTA_LISTA := "user://objetos.json"
const MAX_OBJETOS := 20

# Cada objeto: {nombre, codigo, imagen}
var objetos: Array = []


func _ready():
	cargar_lista()


func guardar_objeto(img: Image, codigo: String) -> bool:
	if objetos.size() >= MAX_OBJETOS:
		return false
	var ruta = "user://objeto_%d_%d.png" % [int(Time.get_unix_time_from_system()), Time.get_ticks_msec()]
	img.save_png(ruta)
	objetos.append({
		"nombre": "Objeto %d" % (objetos.size() + 1),
		"codigo": codigo,
		"imagen": ruta
	})
	guardar_lista()
	cambio.emit()
	return true


func borrar_objeto(i: int):
	if i < 0 or i >= objetos.size():
		return
	DirAccess.remove_absolute(objetos[i]["imagen"])
	objetos.remove_at(i)
	guardar_lista()
	cambio.emit()


func textura_de(i: int) -> Texture2D:
	var img = Image.load_from_file(objetos[i]["imagen"])
	if img == null:
		return null
	return ImageTexture.create_from_image(img)


func guardar_lista():
	var f = FileAccess.open(RUTA_LISTA, FileAccess.WRITE)
	f.store_string(JSON.stringify(objetos))


func cargar_lista():
	if not FileAccess.file_exists(RUTA_LISTA):
		return
	var f = FileAccess.open(RUTA_LISTA, FileAccess.READ)
	var datos = JSON.parse_string(f.get_as_text())
	if datos is Array:
		objetos = datos
