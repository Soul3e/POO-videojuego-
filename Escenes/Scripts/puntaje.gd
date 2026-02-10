extends Control

@onready var label_puntaje = $Panel/Label_PuntajeFinal
@onready var label_titulo = $Panel/Label_Titulo

func _ready():
	# Mostrar puntaje 
	label_titulo.text = "MementoCards"
	label_puntaje.text = "Puntaje final:\n" + str(GameManager.puntuacion_total)
	guardar_score_final()

func _on_button_menu_pressed():
	GameManager.puntuacion_total = 0
	get_tree().change_scene_to_file("res://Escenes/menu.tscn")
func guardar_score_final():
	var SAVE_PATH = "user://aprendices_datos.save"
	
	if not FileAccess.file_exists(SAVE_PATH):
		return
	
	var archivo = FileAccess.open(SAVE_PATH, FileAccess.READ)
	var json_string = archivo.get_as_text()
	archivo.close()

	var json = JSON.new()
	json.parse(json_string)
	var datos = json.data
	
	if datos.has(GameManager.usuario_actual):
		datos[GameManager.usuario_actual]["score"] = GameManager.puntuacion_total
	
	# Guardar
	var archivo_w = FileAccess.open(SAVE_PATH, FileAccess.WRITE)
	archivo_w.store_string(JSON.stringify(datos, "\t"))
	archivo_w.close()
