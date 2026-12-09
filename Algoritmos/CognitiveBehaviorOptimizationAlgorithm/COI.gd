"""
Programador: Felipe de Jesús (Implementación COA)

Funcionamiento de los Individuos en el Cognitive Behavior Optimization Algorithm (COA).
"""
extends GI
class_name COI

"""
===============================================================
							Variables Estáticas.
===============================================================
"""
static var alfa: float = 0.01			# Factor de escala para Lévy flight (Eq. 4).
static var beta: float = 1.5			# Exponente de Lévy (3/2 por defecto, Eq. 6).
static var sigma_u: float = -1.0		# Desviación estándar precalculada de Eq. (6).

"""
===============================================================
							Variables.
===============================================================
"""
var pc: float = 0.0						# Probabilidad de selección/cruza (Eq. 7).

"""
===============================================================
							Funciones.
===============================================================
"""
func _init(genom) -> void:
	if genom is VectorN:
		# Se aplica control de fronteras ANTES de super() para que
		# el clamp() de GI._init no oculte valores fuera de rango.
		COI.boundaryControl(genom, false)
		super(genom)
		return
	var v: VectorN = VectorN.new(1).sum(genom)
	COI.boundaryControl(v, false)
	super(v)
	return


"---------------------Utilidades Matemáticas-------------------"

# Aproximación de Lanczos para la función Gamma Γ(z), z > 0.
static func gamma(z: float) -> float:
	const p: Array[float] = [
		0.99999999999980993,
		676.5203681218851,
		-1259.1392167224028,
		771.32342877765313,
		-176.61502916214059,
		12.507343278686905,
		-0.13857109526572012,
		9.9843695780195716e-6,
		1.5056327351493116e-7
	]
	if z < 0.5:
		return PI / (sin(PI * z) * gamma(1.0 - z))
	z -= 1.0
	var x: float = p[0]
	for i in range(1, p.size()):
		x += p[i] / (z + float(i))
	var t: float = z + 7.5
	return sqrt(2.0 * PI) * pow(t, z + 0.5) * exp(-t) * x


# [Eq. 1, Eq. 2 y Sección 3.4 Step 1-2]
# Si inicializar == true: genera todas las componentes en [low, up] (Eq. 1 y 2).
# Si inicializar == false: regenera solo las componentes fuera de [low, up].
static func boundaryControl(vec: VectorN, inicializar: bool = false) -> VectorN:
	if limites.size() < vec.n:
		printerr("COI.boundaryControl: Límites no establecidos para todas las dimensiones.")
		return vec
	for j in range(vec.n):
		var low: float = limites[j].x
		var up: float = limites[j].y
		if inicializar or vec.x[j] < low or vec.x[j] > up:
			vec.x[j] = randf() * (up - low) + low
	return vec


"---------------------Fase 1: Rough Search-------------------"

# [Eq. 5] Calcula el vector de tamaño de paso σ = (log(g) / g) * (Cpop_i - G_best).
func tamPaso(g_best: COI, g: int) -> VectorN:
	var gen: float = float(maxi(g, 1))
	var factor: float = log(gen) / gen
	var paso: VectorN = self.genotipo.copy()
	paso.sum(g_best.genotipo.copy().escal(-1.0)).escal(factor)
	return paso


# [Eq. 3] Caminata aleatoria Gaussiana:
# Cpop'_i = Gaussian(G_best, σ) + (r1 * G_best - r2 * Cpop_i)
func gaussian(g_best: COI, g: int) -> COI:
	var sigma: VectorN = self.tamPaso(g_best, g)
	var cromosoma: VectorN = VectorN.new(self.genotipo.n)
	for j in range(self.genotipo.n):
		cromosoma.x[j] = randfn(g_best.genotipo.x[j], abs(sigma.x[j]))
	var r1: float = randf()
	var r2: float = randf()
	var dif: VectorN = g_best.genotipo.copy().escal(r1).sum(
		self.genotipo.copy().escal(-r2)
	)
	cromosoma.sum(dif)
	return COI.new(cromosoma)


# [Eq. 6] Calcula y almacena σ_u para el vuelo de Lévy (σ_v = 1).
static func paramLevy() -> float:
	var num: float = gamma(1.0 + beta) * sin(PI * beta / 2.0)
	var den: float = gamma((1.0 + beta) / 2.0) * beta * pow(2.0, (beta - 1.0) / 2.0)
	sigma_u = pow(num / den, 1.0 / beta)
	return sigma_u


# [Eq. 4] Vuelo de Lévy:
# Cpop'_i = Cpop_i + α ⊗ Levy(s) ⊗ (Cpop_i - G_best), donde s = u / |v|^(1/β)
func Levy(g_best: COI) -> COI:
	if sigma_u <= 0.0:
		COI.paramLevy()
	var n_dim: int = self.genotipo.n
	var s: VectorN = VectorN.new(n_dim)
	var inv_beta: float = 1.0 / beta
	for j in range(n_dim):
		var u: float = randfn(0.0, sigma_u)
		var v: float = randfn(0.0, 1.0)
		var denom: float = pow(maxf(abs(v), 1e-12), inv_beta)
		s.x[j] = u / denom
	var dif: VectorN = self.genotipo.copy().sum(g_best.genotipo.copy().escal(-1.0))
	var cromosoma: VectorN = self.genotipo.copy().sum(
		s.escal(alfa).escal(dif)
	)
	return COI.new(cromosoma)


"---------------------Fase 2: Information Exchange-------------------"

# [Eq. 7] Calcula y guarda la probabilidad de cruza Pc_i = rank(fitCpop_i) / (N/2).
# rank va de 1 (peor) a n_half (mejor).
func getPc(rank: int, n_half: int) -> float:
	self.pc = float(rank) / float(maxi(n_half, 1))
	return self.pc


# [Eq. 8 y Eq. 9] Actualiza la población de memoria Mpop y permuta su orden.
static func memYperm(cpop: Array, mpop: Array) -> Array:
	if randf() < randf():
		mpop.assign(cpop.duplicate())
	mpop.shuffle()
	return mpop


# [Eq. 10] Cruza y mutación por componente entre Cpop y Mpop.
func cruzaXComponente(g_best: COI, indiv_k: COI, indiv_h: COI, indiv_m: COI) -> COI:
	var n_dim: int = self.genotipo.n
	var cromosoma: VectorN = VectorN.new(n_dim)
	for j in range(n_dim):
		if randf() <= self.pc:
			# DE/best/2 modificado (explotación)
			cromosoma.x[j] = indiv_k.genotipo.x[j] + randf() * (
				g_best.genotipo.x[j] - self.genotipo.x[j]
				+ indiv_m.genotipo.x[j] - indiv_h.genotipo.x[j]
			)
		else:
			# DE/rand/1 modificado (exploración)
			cromosoma.x[j] = self.genotipo.x[j] + randf() * (
				indiv_m.genotipo.x[j] - indiv_k.genotipo.x[j]
			)
	return COI.new(cromosoma)


"---------------------Fase 3: Intelligent Adjustment-------------------"

# [Eq. 11 y Eq. 12] Ajuste inteligente de posición:
# rand < 0.5 -> Cpop_i + φ * (Cpop_i - G_best)
# rand >= 0.5 -> Cpop_i + φ * (Cpop_i - Cpop_j)
func ajustarPos(g_best: COI, indiv_j: COI) -> COI:
	var phi: float = randf_range(-1.0, 1.0)
	var ref: COI = g_best if randf() < 0.5 else indiv_j
	var dif: VectorN = self.genotipo.copy().sum(ref.genotipo.copy().escal(-1.0))
	var cromosoma: VectorN = self.genotipo.copy().sum(dif.escal(phi))
	return COI.new(cromosoma)
