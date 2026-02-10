extends TextureButton

# qué carta fue clickeada
signal carta_seleccionada(nodo_carta)

var id_par = -1       # ID para identificar 
var esta_revelada = false

@onready var imagen_hechizo = $ImagenHechizo

func _ready():
	#imagen del hechizo esté oculta al iniciar
	imagen_hechizo.hide()
	
	#  detectar el click IZQUIERDO
	button_mask = MOUSE_BUTTON_MASK_LEFT
	
	# conectar la señal interna del botón
	pressed.connect(_on_pressed)


func configurar(nuevo_id: int, textura: Texture2D):
	id_par = nuevo_id
	imagen_hechizo.texture = textura

# Voltea la carta 
func revelar():
	if esta_revelada: return
	
	esta_revelada = true
	imagen_hechizo.show()
	
	#  que no se pueda clickear mientras está revelada
	mouse_filter = Control.MOUSE_FILTER_IGNORE

# Voltea la carta de vuelta 
func ocultar():
	esta_revelada = false
	imagen_hechizo.hide()
	# Volvemos a permitir clics
	mouse_filter = Control.MOUSE_FILTER_STOP

func _on_pressed():
	if esta_revelada:
		return
	
	
	carta_seleccionada.emit(self)
