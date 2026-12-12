"""
Programador: Felipe de Jesús

Funcionamiento de un algoritmo genético.

						# 1.
										# 2.
														# 3.
																		# 4.
																				# 5.
"""
extends AE
class_name GA

"""
===============================================================
							Constantes.
===============================================================
"""
enum inits {normal,extra}
"""
===============================================================
							Parámetros.
===============================================================
"""
@export_group("Parámetros de busqueda.")
@export var inicializar:inits = inits.normal;
@export var maximizar: bool = true		# ¿Se desea maximizar la función?.
@export var dimenciones:int = 1			# Numero de dimenciones con las que se trabaja.
@export_group("Parámetros del Benchmark.")
@export var function:BM.fx = BM.fx.cuadratica
@export var limites:Array[Vector2] = []	# Limites de exploración.
"""
===============================================================
							Variables.
===============================================================
"""
var mutacion: float = 0.01				# Probabilidad de Mutar.
#var mejor: GI			# Espacio para el mejor individuo.
var f:Callable			# Función BM a llamar



"""
===============================================================
							Funciones.
===============================================================
"""
func _init(tam = 50, gen = 100):
	#super(tam, gen)
	return;

"---------------------Escenciales-------------------"
# Usa el BenchMark seleccionado.
func setBench():
	BM.Max = maximizar;
	if self.function == BM.fx.cuadratica:
		self.f = BM.x_2
	elif self.function == BM.fx.Rastrigin:
		self.f = BM.Rast
	elif self.function == BM.fx.Ackley:
		self.f = BM.Ack
	elif self.function == BM.fx.Rosenbrock:
		self.f = BM.Rosen
	elif self.function == BM.fx.Schwefel:
		self.f = BM.Schw
	elif self.function == BM.fx.StyblinskiTang:
		self.f = BM.StyblinskiTang
	elif self.function == BM.fx.ThreeHumpCamel:
		self.f = BM.ThreeHumpCamel
	elif self.function == BM.fx.DeJong5:
		self.f = BM.DeJong5
	elif self.function == BM.fx.Eggholder:
		self.f = BM.Eggholder
	else:
		self.f = BM.Levy
	GI.f = self.f
	return;
	
# Reviza quien es el mejor individuo.
func calcBest():
	self.mejor = self.pob[0]
	for i in self.pob:
		if i.isBest(self.mejor):
			self.mejor = i
	return self.mejor;
	
# Ordena la población de manera decendente según su adaptación...
func ordenar():
	self.pob.sort_custom( func(a,b):return a.isBest(b) );
	# 		  ^ el verdadero va a la izquierda y el falso a la derecha.
	return;

"---------------------InitPob-------------------"
# Inicialización normal de la población.
func normalInit():
	self.pob = []
	var novo = null
	for i in range(self.tam):
		novo = GI.new(VectorN.random(dimenciones,1000))
		self.pob.append(novo)
		if i == 0: self.mejor = novo;
		elif novo.isBest(self.mejor): self.mejor = novo;
		pass
	return;

func extraPopulation(factor:int):
	self.pob = []
	for i in range(factor*self.tam):
		self.pob.append(GI.new(VectorN.random(dimenciones,1000)))
		pass
	self.ordenar()
	self.pob = self.pob.slice(0,self.tam) 				# [:tam-1]
	self.mejor = self.pob[0]
	return;

"---------------------Selecciones-------------------"
# Realiza la selección de individuos para reproducir.
func select():
	var hijos = []		# Nueva población a generar.
	# Si la poblacióne es impar => realizo Elitismo...
	if self.tam % 2 == 1:
		var elite = self.mejor			# Individuo Elite.
		hijos.append(elite)				# El Elite sobrevive.
		self.pob.erase(elite)			# Elimino de la población al Elite.
		print("Elitismo!!!")
		pass
	# Hasta que se acabe la población...
	while self.pob:
		# Selecciono dos individuos que no se han cruzado...
		var x = self.pob.pop_at(randi_range(0, self.pob.size() - 1))
		var y = self.pob.pop_at(randi_range(0, self.pob.size() - 1))
		# Cambio: random.choice(range(len(self.pob))) se sustituye por randi_range() y pop_at(), para seleccionar y retirar un elemento aleatorio del Array.
		# Calculo los hijos a crear...
		var best = GI.getBest(x,y)			# Tomo de base al mejor.
		var novo = x.cruza(y,randf())		# Creo al primer hijo.
		novo.mutar(mutacion)				# Indusco la probabilidad de mutar al individuo.
		hijos.append(GI.getBest(novo,best))	# Agrego al mejor.
		mejor = GI.getBest(novo,mejor)		# Destaco al mejor.
		novo = x.cruza(y,randf() * 3 - 1)	# Cruzo x con y.
		novo.mutar(mutacion)				# Indusco la probabilidad de mutar al individuo.
		hijos.append(novo)					# Agrego el hijo a la población.
		mejor = GI.getBest(novo,mejor)		# Destaco al mejor.
		pass
	#print(mejor.genotipo,"...",mejor.fenotipo)
	return hijos;

"---------------------Mutaciones-------------------"
# Realiza la mutación de toda la población de manera iterativa.
func mutarPob():
	for i in self.pob:
		i.mutar(mutacion)
		pass
	return;
"---------------------Sobrecargas-------------------"
func initPob():
	if limites.size() >= 1 and limites.size() < dimenciones:
		for d in range(limites.size(),dimenciones):
			limites.append( limites[limites.size()-1] )
	if limites.size() < dimenciones:
		for d in range(dimenciones):
			limites.append( Vector2(-1000000,1000000) )
	GI.limites = self.limites
	setBench()
	if inicializar == inits.normal:
		normalInit();
	else:
		extraPopulation(2)
	return;

func iteracion():
	self.pob = self.select()
	return;
