"""
Programador: Felipe de Jesús

Ejecuta dos algoritmos evolutivos en secuencia (80% / 20%), ajustando
los límites del segundo algoritmo según la varianza del genotipo
obtenida en la última iteración del primero.
"""
extends Node2D

@export_group("Parámetros del test.")
@export var by_frame: bool = false				# ¿Las generaciones se calculan por frame?
@export var check: int = 10						# Cada cuántas generaciones se imprime el mejor.
@export var stop_end: bool = true				# Detiene la simulación al terminar.
@export var gen_totales: int = 100				# Total de generaciones entre ambos algoritmos.
@export_range(0.0, 1.0, 0.05) var proporcion_fase1: float = 0.8

@export_group("Parámetros de transición.")
@export var centrar_en_mejor: bool = true		# true: centra en sim1.mejor | false: centra en la media.
@export var usar_desviacion: bool = true		# true: usa sqrt(varianza) | false: usa varianza directa.
@export var factor_rango: float = 2.0			# Multiplicador del radio (ej. 2.0 * desv ≈ 95% de dispersión).
@export var margen_minimo: float = 0.01			# Evita que el rango colapse a 0 si la población ya convergió.
@export var conservar_mejor: bool = true		# Inyecta el mejor individuo de sim1 en la población de sim2.

@export_group("Algoritmos.")
@export var sim1: AE							# Primer algoritmo (80% de generaciones).
@export var sim2: AE							# Segundo algoritmo (20% de generaciones).

var iteraciones: int = 1
var gen_fase1: int = 0
var gen_fase2: int = 0
var fase: int = 1								# 1 = sim1, 2 = sim2, 3 = terminado.

func _ready() -> void:
	if sim1 == null or sim2 == null:
		printerr("Debes asignar sim1 y sim2 en el Inspector.")
		return
	gen_fase1 = int(round(gen_totales * proporcion_fase1))
	gen_fase2 = gen_totales - gen_fase1
	if by_frame:
		sim1.initPob()
	else:
		# Fase 1: 80% de las generaciones.
		sim1.initPob()
		for i in range(gen_fase1):
			sim1.iteracion()
		print("--- Fin Fase 1 (", gen_fase1, " gens) ---")
		print("Mejor Algoritmo 1: ", sim1.mejor.genotipo, " -> ", sim1.mejor.fenotipo)
		# Transición y Fase 2: 20% de las generaciones.
		_iniciar_fase2()
		for i in range(gen_fase2):
			sim2.iteracion()
		print("--- Fin Fase 2 (", gen_fase2, " gens) ---")
		print("Mejor Algoritmo 2: ", sim2.mejor.genotipo, " -> ", sim2.mejor.fenotipo)
		if stop_end:
			get_tree().quit()
	return


func _process(_delta: float) -> void:
	if not by_frame or fase == 3:
		return
	if fase == 1:
		if iteraciones <= gen_fase1:
			sim1.iteracion()
			if iteraciones % check == 0:
				print("[Fase 1] ", iteraciones, ". ", sim1.mejor.genotipo, " -> ", sim1.mejor.fenotipo)
			iteraciones += 1
		if iteraciones > gen_fase1:
			print("--- Fin Fase 1 ---")
			print("Mejor Algoritmo 1: ", sim1.mejor.genotipo, " -> ", sim1.mejor.fenotipo)
			_iniciar_fase2()
			fase = 2
	elif fase == 2:
		if iteraciones <= gen_totales:
			sim2.iteracion()
			if iteraciones % check == 0:
				print("[Fase 2] ", iteraciones, ". ", sim2.mejor.genotipo, " -> ", sim2.mejor.fenotipo)
			iteraciones += 1
		if iteraciones > gen_totales:
			print("--- Fin Fase 2 ---")
			print("Mejor Algoritmo 2: ", sim2.mejor.genotipo, " -> ", sim2.mejor.fenotipo)
			fase = 3
			if stop_end:
				get_tree().quit()
	return


"---------------------Transición y Estadística-------------------"
# Calcula la media del genotipo por cada dimensión de la población.
func calcular_media(pob: Array) -> VectorN:
	if pob.is_empty():
		return VectorN.new(0)
	var n: int = pob[0].genotipo.n
	var media: VectorN = VectorN.new(n)
	for d in range(n):
		var suma: float = 0.0
		for indiv in pob:
			suma += indiv.genotipo.x[d]
		media.x[d] = suma / float(pob.size())
	return media


# Calcula la varianza poblacional del genotipo por cada dimensión.
func calcular_varianza(pob: Array) -> VectorN:
	if pob.is_empty():
		return VectorN.new(0)
	var n: int = pob[0].genotipo.n
	var media: VectorN = calcular_media(pob)
	var varianza: VectorN = VectorN.new(n)
	for d in range(n):
		var suma_cuad: float = 0.0
		for indiv in pob:
			var diff: float = indiv.genotipo.x[d] - media.x[d]
			suma_cuad += diff * diff
		varianza.x[d] = suma_cuad / float(pob.size())
	return varianza


# Construye el arreglo de nuevos límites acotados dentro del dominio original.
func calcular_nuevos_limites(alg_origen: AE) -> Array[Vector2]:
	var media: VectorN = calcular_media(alg_origen.pob)
	var varianza: VectorN = calcular_varianza(alg_origen.pob)
	var centro: VectorN = alg_origen.mejor.genotipo if centrar_en_mejor else media
	var nuevos_limites: Array[Vector2] = []
	var limites_orig: Array[Vector2] = []
	if "limites" in alg_origen:
		limites_orig = alg_origen.limites
	print("Varianza Fase 1: ", varianza)
	for d in range(varianza.n):
		var dispersion: float = sqrt(varianza.x[d]) if usar_desviacion else varianza.x[d]
		var radio: float = max(dispersion * factor_rango, margen_minimo)
		var lim_min: float = centro.x[d] - radio
		var lim_max: float = centro.x[d] + radio
		# Asegura que los nuevos límites no se salgan del espacio de búsqueda original.
		if d < limites_orig.size():
			var centro_acotado: float = clamp(centro.x[d], limites_orig[d].x, limites_orig[d].y)
			lim_min = max(centro_acotado - radio, limites_orig[d].x)
			lim_max = min(centro_acotado + radio, limites_orig[d].y)
		nuevos_limites.append(Vector2(lim_min, lim_max))
	return nuevos_limites


# Aplica los nuevos límites a sim2 e inicializa su población.
func _iniciar_fase2() -> void:
	var nuevos_limites: Array[Vector2] = calcular_nuevos_limites(sim1)
	print("Nuevos límites para Fase 2: ", nuevos_limites)
	if "limites" in sim2:
		sim2.limites = nuevos_limites
	if sim2 is GA:
		GI.limites = nuevos_limites
	sim2.initPob()
	# Opcional: conserva al mejor individuo encontrado en la Fase 1.
	if conservar_mejor and sim1.mejor != null and not sim2.pob.is_empty():
		var clase_indiv = sim2.pob[0].get_script()
		sim2.pob[0] = clase_indiv.new(sim1.mejor.genotipo.copy())
		if sim2.has_method("calcBest"):
			sim2.calcBest()
	return
