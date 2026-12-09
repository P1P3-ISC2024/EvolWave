"""
Programador: Felipe de Jesús (Implementación COA)

Funcionamiento del Cognitive Behavior Optimization Algorithm (COA).
Basado en: M. Li et al., Applied Soft Computing (2015).
"""
extends GA
class_name COA

"""
===============================================================
							Parámetros.
===============================================================
"""
@export_group("Parámetros de COA.")
@export var alfa: float = 0.01			# Escala de paso para Lévy flight (default: 0.01).
@export_range(0.1, 1.99, 0.01) var beta: float = 1.5	# Exponente de Lévy (default: 3/2).
@export var max_FEs: int = 0			# 0 = sin límite por FEs (controlado por generaciones de AE).

"""
===============================================================
							Variables.
===============================================================
"""
var Cpop: Array = []					# Población cognitiva (tamaño N/2).
var Mpop: Array = []					# Población de memoria (tamaño N/2).
var g: int = 1							# Generación actual (inicia en 1 para log(g)/g).
var FEs: int = 0						# Contador de evaluaciones de función objetivo.

"""
===============================================================
							Funciones.
===============================================================
"""

# Calcula y asigna el Pc_i (Eq. 7) a todos los individuos de cpop según su ranking.
# No altera el orden original de cpop.
func actualizarPc(cpop: Array) -> void:
	var n_half: int = cpop.size()
	var ordenados: Array = cpop.duplicate()
	ordenados.sort_custom(func(a, b): return a.isBest(b))
	# ordenados[0] es el mejor (rank = n_half -> Pc = 1.0)
	# ordenados[n_half - 1] es el peor (rank = 1 -> Pc = 1 / n_half)
	for idx in range(n_half):
		ordenados[idx].getPc(n_half - idx, n_half)
	return


# Selecciona `cantidad` índices aleatorios distintos entre sí y distintos de `excluir`.
func _indicesDistintos(n_total: int, excluir: int, cantidad: int) -> Array[int]:
	var disponibles: Array[int] = []
	for idx in range(n_total):
		if idx != excluir:
			disponibles.append(idx)
	var elegidos: Array[int] = []
	for _c in range(cantidad):
		elegidos.append(disponibles.pop_at(randi() % disponibles.size()))
	return elegidos


func _limiteFEsAlcanzado() -> bool:
	return max_FEs > 0 and FEs >= max_FEs


"---------------------Fases Principales de COA-------------------"

# Fase 1: Búsqueda aproximada (Rough Search) - Eqs. (3), (4), (5), (6).
func RoughSearch(cpop: Array) -> void:
	var n_half: int = cpop.size()
	if n_half == 0 or _limiteFEsAlcanzado():
		return

	var g_best: COI = self.mejor
	var candidatos: Array = []
	candidatos.resize(n_half)

	# Generación de candidatos (Eq. 3 y Eq. 4).
	for i in range(n_half):
		var indiv: COI = cpop[i]
		if randf() <= 0.5:
			candidatos[i] = indiv.gaussian(g_best, g)
		else:
			candidatos[i] = indiv.Levy(g_best)

	# Evaluación y selección codiciosa.
	for i in range(n_half):
		FEs += 1
		var cand: COI = candidatos[i]
		if cand.isBest(cpop[i]):
			cpop[i] = cand
			self.mejor = GI.getBest(cand, self.mejor)
		if _limiteFEsAlcanzado():
			return
	return


# Fase 2: Intercambio y compartición de información - Eqs. (7), (8), (9), (10).
func InformationExchange(cpop: Array, mpop: Array) -> void:
	var n_half: int = cpop.size()
	if n_half < 3 or _limiteFEsAlcanzado():
		if n_half < 3:
			printerr("COA requiere al menos N = 6 (N/2 >= 3) para seleccionar i != k != h.")
		return

	# Paso 1: Probabilidad de cruza Pc (Eq. 7).
	actualizarPc(cpop)
	# Paso 2: Confirmación y permutación de Mpop (Eq. 8 y 9).
	COI.memYperm(cpop, mpop)

	var g_best: COI = self.mejor
	var candidatos: Array = []
	candidatos.resize(n_half)

	# Paso 3: Generación de nuevos individuos por componente (Eq. 10).
	for i in range(n_half):
		var idxs: Array[int] = _indicesDistintos(n_half, i, 2)
		var indiv_i: COI = cpop[i]
		var indiv_k: COI = cpop[idxs[0]]
		var indiv_h: COI = cpop[idxs[1]]
		var indiv_m: COI = mpop[i]
		candidatos[i] = indiv_i.cruzaXComponente(g_best, indiv_k, indiv_h, indiv_m)

	# Evaluación y selección codiciosa.
	for i in range(n_half):
		FEs += 1
		var cand: COI = candidatos[i]
		if cand.isBest(cpop[i]):
			cpop[i] = cand
			self.mejor = GI.getBest(cand, self.mejor)
		if _limiteFEsAlcanzado():
			return
	return


# Fase 3: Ajuste inteligente (Intelligent Adjustment) - Eqs. (11) y (12).
func IntelligentAdjustment(cpop: Array) -> void:
	var n_half: int = cpop.size()
	if n_half < 2 or _limiteFEsAlcanzado():
		return

	# Recalcula Pc con la población actualizada tras InformationExchange.
	actualizarPc(cpop)

	for i in range(n_half):
		var indiv_i: COI = cpop[i]
		# Solo se ajusta y evalúa si rand > Pc_i (Algoritmo 1, línea 53).
		if randf() > indiv_i.pc:
			var j: int = _indicesDistintos(n_half, i, 1)[0]
			var cand: COI = indiv_i.ajustarPos(self.mejor, cpop[j])
			FEs += 1
			if cand.isBest(indiv_i):
				cpop[i] = cand
				self.mejor = GI.getBest(cand, self.mejor)
			if _limiteFEsAlcanzado():
				return
	return


"---------------------Sobrecargas de GA-------------------"

func initPob():
	# Sincroniza los parámetros estáticos de COI antes de crear individuos.
	COI.alfa = self.alfa
	COI.beta = self.beta
	COI.paramLevy()
	super.initPob()
	return


# Inicialización normal según Eqs. (1) y (2): |Cpop| = |Mpop| = N/2.
func normalInit():
	var n_half: int = int(self.tam / 2)
	if n_half < 3:
		printerr("COA: El tamaño de población (tam) debe ser al menos 6. Ajustando N/2 = 3.")
		n_half = 3

	Cpop = []
	Mpop = []
	for i in range(n_half):
		var v_c: VectorN = COI.boundaryControl(VectorN.new(dimenciones), true)
		var v_m: VectorN = COI.boundaryControl(VectorN.new(dimenciones), true)
		var novo_c: COI = COI.new(v_c)
		var novo_m: COI = COI.new(v_m)
		Cpop.append(novo_c)
		Mpop.append(novo_m)
		if i == 0:
			self.mejor = novo_c
		else:
			self.mejor = GI.getBest(novo_c, self.mejor)

	self.pob = Cpop
	self.g = 1
	self.FEs = n_half
	return


# Inicialización ampliada (compatible con GA.inits.extra).
func extraPopulation(factor: int):
	var n_half: int = maxi(3, int(self.tam / 2))
	Cpop = []
	Mpop = []

	for i in range(factor * n_half):
		var v_c: VectorN = COI.boundaryControl(VectorN.new(dimenciones), true)
		Cpop.append(COI.new(v_c))
	for i in range(n_half):
		var v_m: VectorN = COI.boundaryControl(VectorN.new(dimenciones), true)
		Mpop.append(COI.new(v_m))

	self.pob = Cpop
	self.ordenar()
	Cpop = self.pob.slice(0, n_half)
	self.pob = Cpop
	self.mejor = Cpop[0]
	self.g = 1
	self.FEs = factor * n_half
	return


# Una generación completa de COA (Algoritmo 1).
func iteracion():
	if _limiteFEsAlcanzado():
		return
	RoughSearch(Cpop)
	InformationExchange(Cpop, Mpop)
	IntelligentAdjustment(Cpop)
	g += 1
	self.pob = Cpop
	return


# Sobrecarga de AE.play():
# - Si max_FEs <= 0: ejecuta por número de generaciones (comportamiento estándar de AE).
# - Si max_FEs > 0: detiene el ciclo exactamente al alcanzar max_FEs evaluaciones.
func play() -> void:
	if max_FEs <= 0:
		super.play()
		return
	self.initPob()
	while not _limiteFEsAlcanzado():
		self.iteracion()
	return
