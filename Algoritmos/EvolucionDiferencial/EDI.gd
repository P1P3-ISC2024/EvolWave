"""
Programador: Felipe de Jesús

Funcionamiento de los Individuos en la Evolución Diferencial.

						# 1.
										# 2.
														# 3.
																		# 4.
																				# 5.
"""

extends GI
class_name EDI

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


"""
===============================================================
							Funciones.
===============================================================
"""

func _init(genom) -> void:
	super(genom)
	return;


# Realiza la mutación DE/rand/1...
func mutarEDI(a:EDI, b:EDI, c:EDI, F:float):
	var cromosoma:VectorN = a.genotipo.copy()
	cromosoma.sum(b.genotipo.copy().sum(c.genotipo.copy().escal(-1)).escal(F))
	return EDI.new(cromosoma);


# Realiza la cruza binomial...
func cruzaB(mutado:EDI, Cr:float):
	var cromosoma:VectorN = self.genotipo.copy()
	var j_rand:int = randi_range(0, cromosoma.n - 1)
	# Cruza binomial...
	for j in range(cromosoma.n):
		if randf() < Cr or j == j_rand:
			cromosoma.x[j] = mutado.genotipo.x[j]
	return EDI.new(cromosoma);

# Realiza la cruza exponencial...
func creuzaE(vi:EDI):
	var cromo:VectorN = self.genotipo.copy()
	#var k:int = clamp(randi(),0,cromo.n-1)
	var k:int = randi()%(cromo.n-1) if cromo.n != 1 else 0
	# Modifica el vector desde la posición k hasta terminar.
	for j in range(k,cromo.n):
		cromo.x[j] = vi.genotipo.x[j]
	return EDI.new(cromo)
