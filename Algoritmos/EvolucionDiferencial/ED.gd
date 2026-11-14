"""
Programador: Felipe de Jesús

Funcionamiento de la Evolución Diferencial.

						# 1.
										# 2.
														# 3.
																		# 4.
																				# 5.
"""
extends GA
class_name ED

"""
===============================================================
							Constantes.
===============================================================
"""
enum Cruza{Binomial,Exponencial}

"""
===============================================================
							Parámetros.
===============================================================
"""
@export_group("Parámetros de Evolución Diferencial.")
@export var F:float = 0.8		# Factor de mutación.
@export var sel_cruza:Cruza = Cruza.Binomial
@export_subgroup("Cruza Binomial.")
@export_range(0, 1) var Cr:float = 0.9	# Probabilidad de cruza.

"""
===============================================================
							Variables.
===============================================================
"""
var next:Array			# Población de prueba.


"""
===============================================================
							Funciones.
===============================================================
"""

# Genera la subpoblación de prueba...
func nextGen():
	var objetivo:EDI	# Indv a modificar.
	var indices:Array = []				# Para seleccionar a,b,c.	
	var a:EDI			# Vector de muta 1.
	var b:EDI			# Vector de muta 2.
	var c:EDI 			# Vector de muta 3.
	var mutado:EDI		# Vi en la literatura.
	var prueba:EDI		# Nueva propuesta.
	next = []
	# Consideramos el tamaño minimo de la población...
	if tam < 4:
		print("La población debe tener al menos 4 individuos.")
		return;
	# Para cada individuo...
	for i in range(tam):
		objetivo = pob[i]
		# Ordeno los indices de individuos elegibles...
		for j in range(tam):
			if j!=i:
				indices.append(j)
		# Selecciona tres individuos diferentes al objetivo...
		a = pob[indices.pop_at( randi()%indices.size() )]
		b = pob[indices.pop_at( randi()%indices.size() )]
		c = pob[indices.pop_at( randi()%indices.size() )]
		# Genera el individuo mutado...
		mutado = objetivo.mutarEDI(a,b,c,F)
		# Realiza la cruza binomial...
		if sel_cruza == Cruza.Binomial:
			prueba = objetivo.cruzaB(mutado,Cr)
		else:
			prueba = objetivo.creuzaE(mutado)
		next.append(prueba)
	return;


# Realiza la selección de la siguiente generación...
func select():
	var novo:Array = []
	var indiv:GI
	self.nextGen()
	if next.size() != tam:
		return pob;
	for i in range(tam):
		# Selecciona el mejor entre el objetivo y su prueba...
		indiv = GI.getBest(next[i],pob[i])
		novo.append(indiv)
		# Actualiza el mejor global...
		if i == 0 or indiv.isBest(mejor):
			mejor = indiv
	return novo;


"---------------------Sobrecargas-------------------"

# Inicialización normal de la población...
func normalInit():
	self.pob = []
	var novo:EDI
	# Los creo uno por uno...
	for i in range(tam):
		novo = EDI.new(
			VectorN.random(dimenciones,1000)
		)
		self.pob.append(novo)
		# Selecciono al mejor...
		if i == 0:
			self.mejor = novo
		elif novo.isBest(mejor):
			self.mejor = novo
	return;


# Inicialización con una población ampliada...
func extraPopulation(factor:int):
	self.pob = []
	# Creo una población excedente...
	for i in range(factor*tam):
		self.pob.append(EDI.new(
			VectorN.random(dimenciones,1000)
		))
	# Obtengo los mejores ordenados de mejor a pior...
	self.ordenar()
	self.pob = self.pob.slice(0,tam)
	self.mejor = self.pob[0]
	return;
