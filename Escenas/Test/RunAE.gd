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

@export var by_frame:bool = false;		# Las generaciones se calculan por frame?
@export var sim:AE;						# Algoritmo evolutivo.
var iteraciones:float = 1;				# Contador.

func _ready() -> void:
	sim.setBench()
	# si se desea el calculo por frame.
	if by_frame:
		sim.initPob()
		pass
	# Todo el calculo de un golpe.
	else:
		sim.play()
		print(sim.mejor.genotipo,"->",sim.mejor.fenotipo)
		pass
	return;
	
func _process(delta: float) -> void:
	# si el cálculo es por frames...
	if by_frame and iteraciones <= sim.gen:
		sim.iteracion()
		# Si la generación es una decima del total.
		if int(iteraciones/10) == iteraciones/10:
			print(iteraciones,". ",sim.mejor.genotipo,"->",sim.mejor.fenotipo)
			pass
		iteraciones+=1
		pass
	return
