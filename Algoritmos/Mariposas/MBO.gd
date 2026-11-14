"""
Programador: Felipe de Jesús

Funcionamiento de MBO (Monarch Butterfly Optimization algorithm).

						# 1.
										# 2.
														# 3.
																		# 4.
																				# 5.
"""
extends ED
class_name MBO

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
@export_group("MBO paramétros.")
@export var DE_LSMBEO:bool = false
@export_range(0,1) var p:float = 0.5	# Tasa de operación.
@export_range(0,1) var bar:float = 0.8	# Tasa de vuelo de Levy.
@export var s_max:float = 1000			# Tamaño máximo de vuelo Levy.
@export_range(0,2) var beta:float = 1.5	# Variable Betha para el vuelo de Levy
"""
===============================================================
							Variables.
===============================================================
"""
var land1:Array			# Migración.
var land2:Array			# Vuelo.
var alfa:float			# Escala de paso.
var t:int = 1			# Generación.

"""
===============================================================
							Funciones.
===============================================================
"""
# Actualiza el paso por cada iteración.
func update_alfa():
	alfa = s_max/(t**2)	# Eq. 5
	t+=1
	return;

# Utiliza el algoritmo de Mantegna para generar procesos estocásticos con distribuciones estables de Levy
func levy():
	# Genera numeros con desviación Normal con media cero y var 1.
	var u:float = randfn(0,1)
	var v:float = randfn(0,1)
	if v == 0:			# Proteger de errores.
		v = 0.001
	return u / pow(abs(v),1/beta);

# Realiza la migración de los individuos.
func migrarMBO():
	var sub:Array = []
	var novo:EDI
	var cromo:VectorN
	var r:VectorN
	# Para cada individuo (solo porar enumerar)...
	for m in land1:
		if m == mejor:
			sub.append(m)
			continue;
		cromo = VectorN.new(dimenciones)
		# Crea uno nuevo modificando cada componente...
		for k in dimenciones:
			if randf() <= p:
				r = land1.pick_random().genotipo
			else:
				r = land2.pick_random().genotipo
			cromo.x[k] = r.x[k]
		novo = EDI.new(cromo)
		mejor = EDI.getBest(novo,mejor)
		# Guardo el mejor entre el nuevo o el m...
		sub.append(EDI.getBest(novo,m))
	return sub;

func migrarDE_LSMBEO():
	var sub:Array = []
	var novo:EDI
	var cromo:VectorN
	var r:VectorN
	# Para cada individuo (solo porar enumerar)...
	for m in land1:
		if m == mejor:
			sub.append(m)
			continue;
		cromo = VectorN.new(dimenciones)
		# Crea uno nuevo modificando cada componente...
		for k in dimenciones:
			r = self.pob.pick_random().genotipo
			cromo.x[k] = r.x[k]
			cromo.x[k] += ( randf()*2-1 )*( r.x[k] - m.genotipo.x[k] )
		novo = EDI.new(cromo)
		mejor = EDI.getBest(novo,mejor)
		# Guardo el mejor entre el nuevo o el m...
		sub.append(EDI.getBest(novo,m))
	return sub;

func migrar():
	if DE_LSMBEO:
		return migrarDE_LSMBEO();
	else:
		return migrarMBO();

# Realiza el vuelo de los individuos.
func vuelo():
	var sub:Array = []
	var novo:EDI
	var cromo:VectorN
	var r:VectorN
	var step:float
	# Para cada individuo (solo porar enumerar)...
	for m in land1:
		cromo = VectorN.new(dimenciones)
		# Crea uno nuevo modificando cada componente...
		for k in dimenciones:
			step = 0
			# Sub1...
			if randf() <= p:
				r = mejor.genotipo		# Toma el mejor.
			# Sub2...
			else:
				r = land2.pick_random().genotipo
				# Levy...
				if randf() > bar:
					step += alfa*(levy()-0.5)			# eq. 4.
			# Al agregar + step se conviette en  un proceso estocástico cuando rand2 > BAR
			cromo.x[k] = r.x[k] + step
		novo = EDI.new(cromo)
		mejor = EDI.getBest(novo,mejor)
		# Guardo el mejor entre el nuevo o el m...
		sub.append(EDI.getBest(novo,m))
	return sub;

func select():
	var novo:Array = []
	# Actualizamos el paso máximo...
	update_alfa()
	# Calculo las subpoblaciones...
	self.ordenar()
	land1 = self.pob.slice(0,tam/2)
	land2 = self.pob.slice(tam/2)
	# Calculo la migración y vuelos de las subpoblaciones...
	land1 = migrar()
	land2 = vuelo()
	# Combino las subpoblaciones...
	novo = land1 + land2
	if DE_LSMBEO:
		self.pob = novo
		return super()
	return novo;

"---------------------Sobrecargas-------------------"
