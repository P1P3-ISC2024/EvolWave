"""
Programador: Felipe de Jesús

Script para administrar varias graficas.

						# 1.
										# 2.
														# 3.
																		# 4.
																				# 5.
"""
extends Node2D
"""
===============================================================
							Parámetros.
===============================================================
"""
@export_group("Elementos de la grafica.")
@export var hoja:Sprite2D
@export_custom(PROPERTY_HINT_NONE, "suffix:px") # PAra que no pierda decimales el inspector
var minimum:float = 0.00001
@export var lineas:Array[Line2D]
"""
===============================================================
							Variables.
===============================================================
"""
var mayor:float = 0
var gens:int
"""
===============================================================
							Funciones.
===============================================================
"""
# func escala a log_10
func log10(x:float):
	return log(x)/log(10);

# Calcula la posición en x según los puntos de referencia.
func g(x):
	var T:float = gens
	if x == 0:
		return 0;
	x = log10(x) if x != 0 else 0;
	T = log10(T)
	return x/T * (%E2.position.x-%E1.position.x) + %E1.position.x;

# Calcula la altura según referencias y un valor y.
func h(y):
	var dif = y - minimum
	var ma = mayor
	dif = log10(abs(y)) if abs(y) >= minimum else log(minimum)/log(10);
	dif += abs(log10(minimum))
	ma = log10(abs(ma)) + abs(log10(minimum))
	return %E2.position.y - (dif)/ma * (%E2.position.y - %E1.position.y)

func write(texto: String, posicion: Vector2, tamano_fuente: int,color:Color = Color.WHITE,derecha:bool = true) -> Label:
	# 1. Instanciar el nodo
	var nuevo_label := Label.new()
	# 2. Configurar su texto y apariencia
	nuevo_label.text = texto
	nuevo_label.position = posicion
	nuevo_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT if derecha else HORIZONTAL_ALIGNMENT_LEFT
	nuevo_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	# 2. Hace que la caja crezca hacia la izquierda (hacia el origen/inicio)
	if derecha:
		nuevo_label.grow_horizontal = Control.GROW_DIRECTION_BEGIN
	# 3. Ajustar tamaño de fuente (para que sea nítido)
	nuevo_label.add_theme_font_size_override("font_size", tamano_fuente)
	# 4. Pongo el color.
	nuevo_label.add_theme_color_override("font_color", color)
	return nuevo_label

func inicarAll():
	# Inidico que incien...
	for linea in lineas:
		linea.inicia()
		mayor = max(mayor,abs(linea._max))
	# Coordino el mayor valor...
	for linea in lineas:
		linea._max = mayor
		linea._min = minimum
	return;
	
# Imprime el significado de los ejes principales.
func printValores():
	var label:Label
	var diviciones:int
	var top:int = int(log10(mayor))
	var posicionador:Node2D
	# Primer valor...
	%ValoresY.add_child(write( "%.2f"%mayor,Vector2.ZERO,16 ))
	# Significado de las diviciones principales...
	diviciones = top + int( abs(log10(minimum)) )
	for i in range(diviciones+1):
		%ValoresY.add_child(write(
			"10^"+str(top-i),
			Vector2(0,1./%ValoresY.scale.x*h(pow(10,top-i))),
			16 
			))
	return;

# Imprime las generaciones.
func printGeneraciones():
	for i in range( (gens/10)+1 ):
		%ValoresX.add_child(write(
			str(i*10),
			Vector2(1./%ValoresX.scale.x*g(i*10),0),
			16,
			))
	return;


# Imprime los algoritmos a usar...
func printAlgs():
	var pos_y = 100
	for linea in lineas:
		%Algoritmos.add_child(
			write(
				"- "+linea.name,
				Vector2(0,pos_y),
				28,
				linea.default_color,
				false
			)
		)
		pos_y += 100
	return;
"---------------------Sobrecargas-------------------"
func _ready() -> void:
	if lineas == []:
		printerr("Asigne las lineas con los algoritmos a graficar.")
		breakpoint;
	gens = lineas[0].sim.gen
	printAlgs()
	inicarAll()
	printValores()
	printGeneraciones()
	if hoja != null:
		hoja.material.set_shader_parameter("y_max",mayor)
		hoja.material.set_shader_parameter("y_min",minimum)
		hoja.material.set_shader_parameter("actual",lineas[0].sim.gen)
	return;
