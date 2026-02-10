extends Control

@onready var texture_rect: TextureRect = $TextureRect
@onready var usuario_input: LineEdit = $VBoxContainer/UsuarioInput
@onready var password_input: LineEdit = $VBoxContainer/passwordInput
@onready var label_error: Label = $VBoxContainer/LabelError

const SAVE_PATH = "user://aprendices_datos.save"

func _ready():
	label_error.text = "Identifícate ante el Anciano Mago"

func _on_boton_entrar_pressed():
	var nombre = usuario_input.text.strip_edges().to_lower()
	var contra = password_input.text.strip_edges()
	
	if nombre == "" or contra == "":
		mostrar_mensaje("Debes escribir nombre y contraseña.", Color.ORANGE)
		return

	var datos_guardados = cargar_datos()
	
	#  USUARIO EXISTE
	if datos_guardados.has(nombre):
		if datos_guardados[nombre]["password"] == contra:
			# Cargar score del usuario al GameManager
			GameManager.usuario_actual = nombre
			GameManager.puntuacion_total = datos_guardados[nombre]["score"]
			entrar_al_juego()
		else:
			mostrar_mensaje("Contraseña incorrecta para este aprendiz.", Color.RED)
	else:
		#  NUEVO USUARIO
		datos_guardados[nombre] = {
			"password": contra,
			"score": 0
		}
		guardar_datos(datos_guardados)
		
		# Iniciar GameManager
		GameManager.usuario_actual = nombre
		GameManager.puntuacion_total = 0
		
		mostrar_mensaje("¡Nuevo aprendiz registrado! Bienvenido.", Color.GREEN)
		await get_tree().create_timer(1.5).timeout
		entrar_al_juego()

func entrar_al_juego():
	get_tree().change_scene_to_file("res://Escenes/menu.tscn")

func mostrar_mensaje(texto: String, color: Color):
	label_error.text = texto
	label_error.add_theme_color_override("font_color", color)



func guardar_datos(dict_datos):
	var archivo = FileAccess.open(SAVE_PATH, FileAccess.WRITE)
	if archivo:
		var json_string = JSON.stringify(dict_datos, "\t") 
		archivo.store_string(json_string)
		archivo.close()

func cargar_datos():
	if not FileAccess.file_exists(SAVE_PATH):
		return {} 
	
	var archivo = FileAccess.open(SAVE_PATH, FileAccess.READ)
	if archivo:
		var json_string = archivo.get_as_text()
		archivo.close()
		
		var json = JSON.new()
		var parse_result = json.parse(json_string)
		if parse_result == OK:
			return json.data
	return {}

func _on_salir_pressed() -> void:
	get_tree().quit()
