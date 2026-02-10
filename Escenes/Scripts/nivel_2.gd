extends Node2D

@export var imagenes_hechizos: Array[Texture2D] = [] 
var cartas_volteadas = []
var pares_encontrados = 0


var intentos_por_par = {}

@onready var grid = $GridContainer
@onready var timer = $TemporizadorJuego
@onready var label_tiempo = $CanvasLayer_UI/FondoContador/Label_Temporizador2
@onready var label_puntos: Label = $CanvasLayer_UI/FondoPuntos/Label_Puntos

# Referencias para Victoria 
@onready var panel_victoria_2: TextureRect = $CanvasLayer_UI/PanelVictoria2

@onready var mensaje_victoria2 = $CanvasLayer_UI/PanelVictoria2/MensajeVictoria2
@onready var boton_menu_victoria = $CanvasLayer_UI/PanelVictoria/VBoxContainer/BotonMenu

# Referencias para Derrota
@onready var panel_derrota = $CanvasLayer_UI/PanelDerrota
@onready var mensaje_derrota = $CanvasLayer_UI/PanelDerrota/MensajeDerrota
@onready var boton_reintentar = $CanvasLayer_UI/PanelDerrota/VBoxContainer2/BotonReintentar
@onready var boton_menu_derrota = $CanvasLayer_UI/PanelDerrota/VBoxContainer2/BotonMenu

func _ready():
	panel_victoria_2.hide()
	panel_derrota.hide()
	configurar_tablero()
	
	timer.wait_time = 70
	timer.one_shot = true
	timer.start()

func _process(_delta):
	actualizar_reloj()

func configurar_tablero():
	var ids = []
	for i in range(7):
		ids.append(i); ids.append(i)
	
	ids.shuffle()
	var cartas = grid.get_children()
	
	for i in range(cartas.size()):
		if i < ids.size():
			var carta = cartas[i]
			var id_imagen = ids[i]
			if id_imagen < imagenes_hechizos.size():
				
				
				carta.configurar(id_imagen, imagenes_hechizos[id_imagen])
				if not carta.carta_seleccionada.is_connected(_on_carta_seleccionada):
					carta.carta_seleccionada.connect(_on_carta_seleccionada)

func _on_carta_seleccionada(carta):
	if cartas_volteadas.size() < 2 and not carta in cartas_volteadas:
		carta.revelar()
		cartas_volteadas.append(carta)
		if cartas_volteadas.size() == 2:
			comparar_cartas()

func comparar_cartas():
	var carta1 = cartas_volteadas[0]
	var carta2 = cartas_volteadas[1]
	var id = carta1.id_par
	
	# Inicia el contador si no existe
	if not intentos_por_par.has(id):
		intentos_por_par[id] = 0
	intentos_por_par[id] += 1  # Se hizo un intento
	if carta1.id_par == carta2.id_par:
		pares_encontrados += 1
		
		
		#  PUNTOS
		var intentos = intentos_por_par[id]
		if intentos == 1:
			GameManager.puntuacion_total += 150  # primer intento
		elif intentos == 2:
			GameManager.puntuacion_total += 75   # segundo intento
		else:
			GameManager.puntuacion_total += 30   # más intentos
		
		actualizar_puntos() 
		cartas_volteadas.clear()
		verificar_victoria()
	else:
		grid.mouse_filter = Control.MOUSE_FILTER_IGNORE
		await get_tree().create_timer(1.0).timeout
		carta1.ocultar()
		carta2.ocultar()
		cartas_volteadas.clear()
		grid.mouse_filter = Control.MOUSE_FILTER_STOP

func actualizar_reloj():
	var t = int(timer.time_left)
	if t >= 0:
		label_tiempo.text = "%02d:%02d" % [t / 60, t % 60]

func verificar_victoria():
	
	if pares_encontrados == 7:
		timer.stop()
		label_tiempo.get_parent().hide() 
		mensaje_victoria2.text 
		panel_victoria_2.show()

func _on_temporizador_juego_timeout() -> void:
	timer.stop()
	grid.mouse_filter = Control.MOUSE_FILTER_IGNORE
	label_tiempo.get_parent().hide()
	mensaje_derrota.text 
	panel_derrota.show()




func _on_boton_reintentar_pressed() -> void:
	get_tree().change_scene_to_file("res://Escenes/nivel_2.tscn")


func _on_boton_menu_pressed() -> void:
	get_tree().change_scene_to_file("res://Escenes/menu.tscn")
func actualizar_puntos():
	label_puntos.text = "Puntos: " + str(GameManager.puntuacion_total)





func _on_boton_continuar_pressed() -> void:
	Engine.get_main_loop().change_scene_to_file("res://Escenes/puntaje.tscn")
