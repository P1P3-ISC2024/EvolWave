"""
Programador: Felipe de Jesús

Script para poder ejecutar pruebas de un AE.

						# 1.
										# 2.
														# 3.
																		# 4.
																				# 5.
"""
extends Node2D
@export_group("Parámetros del test.")
@export var by_frame:bool = false;		# Las generaciones se calculan por frame?
@export var check:int = 10				# Cada cuantas generaciones se realiza una revision del mejor.
@export var stop_end:bool = true		# Detiene la simulación al terminar las generaciones.
@export_group("Parametros del Algoritmo.")
@export var sim:AE;						# Algoritmo evolutivo.
var iteraciones:int = 1;				# Contador.

func _ready() -> void:
	# si se desea el calculo por frame.
	if by_frame:
		sim.initPob()
		pass
	# Todo el calculo de un golpe.
	else:
		sim.play()
		print(sim.mejor.genotipo,"->",sim.mejor.fenotipo)
		if stop_end:
			get_tree().quit()				# Termina la simulación.
		pass
	return;
	
func _process(delta: float) -> void:
	# si el cálculo es por frames...
	if by_frame and iteraciones <= sim.gen:
		sim.iteracion()
		# Si la generación es una decima del total.
		if iteraciones%check == 0:
			print(iteraciones,". ",sim.mejor.genotipo,"->",sim.mejor.fenotipo)
			pass
		iteraciones+=1
		pass
	if iteraciones > sim.gen and stop_end:
			get_tree().quit()				# Termina la simulación.
	return
