"""
Programador: Felipe de Jesús

Funcionamiento de un algoritmo genético.

						# 1.
										# 2.
														# 3.
																		# 4.
																				# 5.
"""
extends GI
class_name Particula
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
"""
===============================================================
							Variables.
===============================================================
"""
static var g_pos:VectorN# Mejor genotipo global.
static var g_fx:float	# Mejor fenotipo global.
static var v_max:float	# Tope de velocidad.
static var step:float = 1				# Paso de actualización.
var l_pos:VectorN		# Mejor genotipo local.
var l_fx:float			# Mejor fenotipo local.
var v:VectorN			# Vector que indica una velocidad.
var intro:float			# Influencia hacia el mejor individual.
var social:float 		# Influencia social.


"""
===============================================================
							Funciones.
===============================================================
"""
func _init(genom,inf_indiv=0.8,inf_social=0.2) -> void:
	# Codifica el genotipo...
	super(genom)
	# Establece el mejor individual...
	l_pos = self.genotipo
	l_fx = self.fenotipo
	# Establece las influencias...
	self.intro = inf_indiv
	self.social = inf_social
	# En un inicio no hay velocidad...
	self.v = VectorN.new(genom.n)
	self.v.escal(0)
	# Verifica una mejora...
	checkBest()
	return;

# Verifica si sus valore son mejores a la del global...
func checkBest():
	if g_pos == null:
		g_pos = self.genotipo.copy()
		g_fx = self.fenotipo
		return;
	if g_fx < self.l_fx:
		g_pos = self.l_pos.copy()
		g_fx = self.l_fx
	return;
	
func checkLocal():
	if self.l_fx < self.fenotipo:
		self.l_pos = self.genotipo.copy()
		self.l_fx = self.fenotipo
	return;

func update():
	var a:VectorN
	var b:VectorN
	# Influencia individual...
	a = l_pos.copy().sum( genotipo.copy().escal(-1) ).escal(intro)
	# Influencia social...
	b = g_pos.copy().sum( genotipo.copy().escal(-1) ).escal(social)
	# Actualizo velocidad...
	v.sum(v,a,b).maxMagnitud(v_max)
	# Aplico el cambio de posición según la velocidad...
	genotipo.sum(v.copy().escal(step))
	fenotipo = f.call(genotipo)			# Actualizo el fenotipo
	# Verifico si hubo mejora...
	checkLocal()
	checkBest()
	return;
