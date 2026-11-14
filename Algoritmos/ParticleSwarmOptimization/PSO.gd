"""
Programador: Felipe de Jesús

Funcionamiento del PSO.

						# 1.
										# 2.
														# 3.
																		# 4.
																				# 5.
"""
extends GA
class_name PSO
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
@export_group("PSO paramétros.")
@export var v_max:float = 100

"""
===============================================================
							Variables.
===============================================================
"""




"""
===============================================================
							Funciones.
===============================================================
"""
func _init(tam = 50, gen = 100):
	super(tam,gen)
	Particula.g_pos = null
	return;

func updatePob():
	for ind in self.pob:
		ind.update()
	self.mejor = Particula.new(Particula.g_pos,0,0)

"---------------------Sobrecargas-------------------"
func initPob():
	Particula.v_max = self.v_max
	super.initPob()

# Inicialización normal de la población.
func normalInit():
	self.pob = []
	var novo = null
	for i in range(self.tam):
		novo = Particula.new(
			VectorN.random(dimenciones,1000),
			randf(),
			randf()
			)
		self.pob.append(novo)
		if i == 0: self.mejor = novo;
		elif novo.isBest(self.mejor): self.mejor = novo;
		pass
	return;

func extraPopulation(factor:int):
	self.pob = []
	for i in range(factor*self.tam):
		self.pob.append(Particula.new(
			VectorN.random(dimenciones,1000),
			randf(),
			randf()
			))
		pass
	self.ordenar()
	self.pob = self.pob.slice(0,self.tam) 				# [:tam-1]
	self.mejor = self.pob[0]
	return;

func iteracion():
	self.updatePob()
	return;
