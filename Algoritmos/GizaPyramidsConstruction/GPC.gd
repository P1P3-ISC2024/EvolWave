"""
Programador: Felipe de Jesús

Algoritmo de Construcción de las Pirámides de Giza (Giza Pyramids Construction - GPC)
Hereda la estructura base de GA.
"""
extends GA
class_name GPC

"""
===============================================================
							Parámetros GPC.
===============================================================
"""
@export_group("Parámetros físicos de la Rampa (GPC)")
@export var gravedad: float = 9.8						# Constante de gravedad (g)
@export_range(1.0, 14.9) var angulo_rampa: float = 10.0	# Ángulo theta en grados (< 15°)
@export var friccion_min: float = 1.0					# Fricción cinética mínima (mu_k_min)
@export var friccion_max: float = 10.0					# Fricción cinética máxima (mu_k_max)
@export_range(0.0, 1.0) var prob_sustitucion: float = 0.5	# Probabilidad de relevo (50% por defecto)

"""
===============================================================
							Funciones.
===============================================================
"""
func _init(tam = 20, gen = 100):
	super(tam, gen)

"---------------------InitPob (Sobrecarga)-------------------"
func normalInit():
	self.pob = []
	var novo: GPI = null
	for i in range(self.tam):
		novo = GPI.new(VectorN.random(dimenciones, 1000))
		self.pob.append(novo)
		if i == 0:
			self.mejor = novo # Primer Agente especial del Faraón
		elif novo.isBest(self.mejor):
			self.mejor = novo
	return

func extraPopulation(factor: int):
	self.pob = []
	for i in range(factor * self.tam):
		self.pob.append(GPI.new(VectorN.random(dimenciones, 1000)))
	self.ordenar()
	self.pob = self.pob.slice(0, self.tam)
	self.mejor = self.pob[0]
	return

func initPob():
	if limites.size() >= 1 and limites.size() < dimenciones:
		for d in range(limites.size(),dimenciones):
			limites.append( limites[limites.size()-1] )
	if limites.size() < dimenciones:
		for d in range(dimenciones):
			limites.append(Vector2(-1000000, 1000000))
	GI.limites = self.limites
	GPI.limites = self.limites
	setBench()
	GPI.f = self.f
	
	if inicializar == inits.normal:
		normalInit()
	else:
		extraPopulation(2)
	return

"---------------------Iteración GPC (Sobrecarga)-------------------"
func iteracion():
	var nueva_pob: Array = []
	var theta_rad: float = deg_to_rad(angulo_rampa)
	
	# Paso 3 del pseudocódigo: Para cada bloque/trabajador en la población
	for i in range(self.pob.size()):
		var trabajador_actual: GPI = self.pob[i]
		
		# Calcular desplazamiento del bloque (Eq. 4), movimiento del trabajador (Eq. 7)
		# y estimar nueva posición candidata (Eq. 8)
		var candidato: GPI = trabajador_actual.mover_en_rampa(
			gravedad,
			theta_rad,
			friccion_min,
			friccion_max
		)
		
		# Investigar posibilidad de sustituir trabajadores (Eq. 9)
		var trabajador_resultante: GPI = trabajador_actual.sustituir(
			candidato,
			prob_sustitucion
		)
		
		# Evaluar si supera al Agente especial del Faraón (mejor solución global)
		if trabajador_resultante.isBest(self.mejor):
			self.mejor = trabajador_resultante
			
		nueva_pob.append(trabajador_resultante)
	
	self.pob = nueva_pob
	# Ordenar soluciones para la siguiente iteración (el mejor queda en pob[0])
	self.ordenar()
	return
