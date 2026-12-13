"""
Programador: Felipe de Jesús

Script para poder ejecutar pruebas de un AE.

						# 1.
										# 2.
														# 3.
																		# 4.
																				# 5.
"""
extends Line2D
class_name plot
"""
===============================================================
							Parámetros.
===============================================================
"""
@export_group("Parámetros de la gráfica")
@export var logartimico:bool = true
@export var pruebas:int = 1
@export_group("Parámetros del test.")
@export var by_frame:bool = false;		# Las generaciones se calculan por frame?
@export var check:int = 10				# Cada cuantas generaciones se realiza una revision del mejor.
@export var stop_end:bool = true		# Detiene la simulación al terminar las generaciones.
@export_group("Parámetros del Algoritmo.")
@export var sim:AE;						# Algoritmo evolutivo.
"""
===============================================================
							Variables.
===============================================================
"""
var iteraciones:int = 1;				# Contador.
var _max:float
var _min:float
var petri:Array[AE] = []

# Calcula la posición en x según los puntos de referencia.
func g(x):
	var T:float = sim.gen
	if logartimico:
		x = log(x)/log(10) if x != 0 else 0;
		T = log(T)/log(10)
	return x/T * (%E2.position.x-%E1.position.x) + %E1.position.x;

# Calcula la posición en y según los puntos de referencia.
func h(y):
	var dif = y - _min
	var ma = _max
	"""
	if logartimico:
		dif = log(abs(y-_min))/log(10) if abs(y-_min) > 1 else 0;
		ma = log(abs(ma))/log(10)
	return %E2.position.y - (dif)/ma * (%E2.position.y - %E1.position.y)"""
	if logartimico:
		dif = log(abs(y))/log(10) if abs(y) >= _min else log(_min)/log(10);
		dif += abs(log(_min))/log(10)
		ma = log(abs(ma))/log(10) + abs(log(_min))/log(10)
	return %E2.position.y - (dif)/ma * (%E2.position.y - %E1.position.y)

# Retorna el promedio del mejor.
func getMejorPromedio():
	var sum:float = 0
	for alg in petri:
		sum += alg.mejor.fenotipo
	return sum/pruebas;

func getMejor():
	var mejor:Individuo = null
	for alg in petri:
		if mejor == null:
			mejor = alg.mejor
		elif mejor.fenotipo < alg.mejor.fenotipo:
			mejor = alg.mejor
	return mejor;
	
# Calcula un paso en cada simulación.
func step():
	for alg in petri:
		alg.iteracion()
	return;

# Calcula el init de cada simulación.
func start():
	for alg in petri:
		alg.initPob()
	return;
	
	
func inicia() -> void:
	var mejor
	# Creo una lista vacia de puntos...
	self.points = PackedVector2Array()
	# Inicio la caja petri...
	for i in range(pruebas):
		petri.append(sim.duplicate(true))
	# Inico la población...
	start()
	_max = getMejorPromedio()
	_min = 0
	# Todo el calculo de un golpe.
	if not by_frame:
		add_point( Vector2(g(0),h(getMejorPromedio())) )
		for i in range(sim.gen):
			step()
			if i%check == 0:
				add_point( Vector2(g(i),h(getMejorPromedio())) )
				pass
		print("Promedio del mejor: ",getMejorPromedio())
		mejor = getMejor()
		print("Mejor global: ",mejor.genotipo," -> ",mejor.fenotipo)
		if stop_end:
			get_tree().quit()				# Termina la simulación.
		pass
	return;
	
func _process(delta: float) -> void:
	var mejor
	# si el cálculo es por frames...
	if by_frame and iteraciones <= sim.gen:
		if iteraciones == 1:
			add_point( Vector2(g(0),h(getMejorPromedio())) )
		step()
		# Si la generación es una decima del total.
		if iteraciones%check == 0:
			add_point( Vector2(g(iteraciones),h(getMejorPromedio())) )
			pass
		iteraciones+=1
		pass
	if iteraciones > sim.gen and by_frame:
		print(self.name)
		print("Promedio del mejor: ",getMejorPromedio())
		mejor = getMejor()
		print("Mejor global: ",mejor.genotipo," -> ",mejor.fenotipo)
		by_frame = false
		if stop_end:
			get_tree().quit()			# Termina la simulación.
	return
