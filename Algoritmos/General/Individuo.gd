"""
Programador: Felipe de Jesús

Funciones,clases y estructuras generales de un individuo.

						# 1.
										# 2.
														# 3.
																		# 4.
																				# 5.
"""
extends Object
class_name Individuo

"""
===============================================================
							Variables.
===============================================================
"""
var genotipo:VectorN	# Codificación del problema.
var fenotipo			# Expresión para su exploración.
static var f:Callable	# Función para obtener el fenotipo.

"""
===============================================================
							Funciones.
===============================================================
"""
func _init(genom) -> void:
	self.genotipo = genom
	self.fenotipo = f.call(genom) # Cambio: en GDScript, Callable se invoca con .call() en lugar de f(genom).
	pass
