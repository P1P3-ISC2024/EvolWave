"""
Programador: Felipe de Jesús

Funciones,clases y estructuras generales que se pueden reutilizar para el cómputo evolutivo.

						# 1.
										# 2.
														# 3.
																		# 4.
																				# 5.
"""
extends Resource
class_name AE

"""
===============================================================
							Variables.
===============================================================
"""
@export_group("Parámetros de simulación.")
@export var tam: int = 10		# Tamaño de la población.
@export var gen: int = 50		# Numero de generaciones.
var pob: Array 			# Población.
var mejor:Individuo

"""
===============================================================
							Funciones.
===============================================================
"""
# Inicialización general.
func _init(tam = 50, gen = 100):
	#self.tam = tam
	#self.gen = gen
	return;

# Iniciar la población.
func initPob():
	print("Iniciando población...")
	pass

# Como se debe calcular cada iteración.
func iteracion():
	print("\tIterando.")
	pass

# Ejecuta toda la Metaheurístcia en un solo frame.
func play():
	self.initPob()
	for i in range(self.gen):
		self.iteracion()
	return
