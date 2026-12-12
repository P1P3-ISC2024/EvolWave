"""
Programador: Felipe de Jesús

Algoritmo de Hormigas, para resolver el problema del viajero.
Se supone un grafo simple, conexo, no direcional y con caminos hamiltoneanos.

						# 1.
										# 2.
														# 3.
																		# 4.
																				# 5.
"""
extends AE
class_name ACO

"""
===============================================================
							Constantes.
===============================================================
"""

"""
===============================================================
							Parámetros.
===============================================================
"""
@export_group("Parámetros del hormiguero.")
@export var minimizar:bool =true		# Se quiere minimizar el costo.
@export var tau_0:float	= 1				# Nivel de feromona inicial.
@export var a:float = 1	# Importancia relativa de la feromona.
@export var b:float = 2	# Información heuristica.
@export var Q:float=100	# Constante de deposición.
@export var p:float=0.5	# Tasa de evaporación	

"""
===============================================================
							Variables.
===============================================================
"""
var terreno:Array[Array]# Matriz de adyacencia.
var feroms:Array[Array]	= []			# Matriz de feromonas.
#var mejor:ANT





"""
===============================================================
							Funciones.
===============================================================
"""
func _init(tam = 50, gen = 100):
	super(tam,gen)
	# Inicia terreno de prueba.
	"""terreno = [
		[0,1,2],
		[1,0,3],
		[2,3,0]
	]"""
	terreno = [
		[0,2,0,1,2],
		[2,0,2,3,0],
		[0,2,0,1,10],
		[1,3,1,0,1],
		[2,0,10,1,0]
	]
	return;
"---------------------Escenciales-------------------"
# Indica la distancia total de un camino Hamiltoneano.
func dist(camino:Array):
	var sum = 0
	for i in range(camino.size()):
		sum+= terreno[i][ (i+1)%camino.size() ]			# Considera del último al primer nodo con (i+1)%n 
	return sum;

# Crea a los individuos (las hormigas salen del hormiguero).
func startHormigas():
	var v_0				# Nodo donde inica la hormiga.
	pob = []			# Reinicia la población.
	while pob.size() < tam:				# Hasta sacar todas las hormigas.
		v_0 = randi_range(0,terreno.size()-1)
		pob.append( ANT.new([v_0]) )	# Las hormigas empiezan con el genotipo en el nodo v_0.
	return;
"---------------------Para la exploración-------------------"
# Manda las hormigasas a buscar.
func walkHormigas():
	var i				# Nodo en el que se encuentra.
	# Mando a explorar una solución a cada hormiga.
	for ant in pob:
		i = ant.genotipo[-1]			# Selecciona el último nodo.
		ant.walk(terreno[i],feroms[i])	# Indica que realice su caminata por los nodos.
		# Verifico el estado del mejor...
		if mejor == null:# No hay un mejor.
			mejor = ant	# Actualiza el mejor.
		elif mejor.fenotipo>ant.fenotipo and minimizar:
			mejor = ant	# Actualiza el mejor.
		elif mejor.fenotipo<ant.fenotipo and not minimizar:
			mejor = ant
	return;

# Actualiza el valor de las feromonas en el terreno.
func updateFermos():
	var camino:Array	# Lista de aristas.
	var rastros:Array	# Matriz de incremento de feromonas por arista.
	# Incializo la matriz de rastros...
	rastros.resize(feroms.size())	# Iagual a feroms
	rastros.fill([])				# Llena de arrays
	for fila in rastros:			# Para cada Array
		fila.resize(feroms.size())	# Le doy forma a esos arrays
		fila.fill(0)				# La lleno de 0´s
	# Obtengo las aristas por las que pasa cada hormiga...
	for ant in pob:
		camino = ant.dropFeroms()
		# Modifico la matriz de rastos con la formula de incremento de feromona...
		for e in camino:
			rastros[e[0]][e[1]] += Q/ant.fenotipo
			# Como es simétrica la matriz...
			rastros[e[1]][e[0]] += Q/ant.fenotipo
	# Actualizo las feromonas...
	for i in range(feroms.size()):
		for j in range(feroms.size()):
			feroms[i][j] *= (1-p)	# Evaporo la feromona.
			feroms[i][j] += rastros[i][j]				# Le sumo el rastro de las anteriores.
	return;
"---------------------Sobrecargas-------------------"
func initPob():
	# Inicializa la matriz de feromonas...
	var e:Array			# Array que representa la arista (e,j)
	for i in range(terreno.size()):		# Por cada nodo.
		e = []			# Creo una fila.
		e.resize(terreno.size())		# Le doy las dimenciones.
		e.fill(tau_0)	# Le relleno con el valor inicial.
		feroms.append(e)# Agrego la fila a la matriz.
	mejor = null		# No hay un mejor.
	ANT.f = self.dist	# Ingresa la función de evaluación
	ANT.a = self.a		# Comunica alfa.
	ANT.b = self.b		# Comunica betha.
	return;

func iteracion():
	# Inicializo las homrigas y las mando a explorar...
	startHormigas()
	walkHormigas()
	# Actualizo feromona...
	updateFermos()
	return;
