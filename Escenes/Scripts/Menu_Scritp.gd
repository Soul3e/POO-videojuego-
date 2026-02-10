extends Control


func _ready():
	GameManager.puntuacion_total = 0

func _on_play_pressed() -> void:
	get_tree().change_scene_to_file("res://Escenes/nivel_1.tscn")


func _on_historia_pressed() -> void:
	get_tree().change_scene_to_file("res://Escenes/historia.tscn")




func _on_volver_pressed() -> void:
	get_tree().change_scene_to_file("res://Escenes/login.tscn")
