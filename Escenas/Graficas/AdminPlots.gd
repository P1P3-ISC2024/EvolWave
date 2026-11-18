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
@export var lineas:Array[Line2D]
"""
===============================================================
							Variables.
===============================================================
"""
var mayor:float = 0
"""
===============================================================
							Funciones.
===============================================================
"""

func inicarAll():
	# Inidico que incien...
	for linea in lineas:
		linea.inicia()
		mayor = max(mayor,abs(linea._max))
	# Coordino el mayor valor...
	for linea in lineas:
		linea._max = mayor
	return;
"---------------------Sobrecargas-------------------"
func _ready() -> void:
	if lineas == []:
		printerr("Asigne las lineas con los algoritmos a graficar.")
		breakpoint;
	inicarAll()
	if hoja != null:
		hoja.material.set_shader_parameter("y_max",mayor)
		hoja.material.set_shader_parameter("actual",lineas[0].sim.gen)
	return;
