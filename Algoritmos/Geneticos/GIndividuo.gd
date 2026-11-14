extends Individuo
class_name GI

"""
===============================================================
							Variables.
===============================================================
"""
static var limites:Array[Vector2]

"""
===============================================================
							Funciones.
===============================================================
"""
func _init(genom) -> void:
	if genom is VectorN:
		genom.clamp(limites)
		super(genom)
		return;
	super(VectorN.new(1).sum(genom))
	return;

# realiza la cruza.
func cruza(pareja: GI, lamb):
	#return (1 - lamb) * x.genotipo + lamb * y.genotipo;
	var cromosoma = self.genotipo.copy()
	cromosoma.escal(1 - lamb).sum( pareja.genotipo.copy().escal(lamb) );
	return GI.new(cromosoma);

# Realiza la mutación.
func mutar(mutacion):
	if randf() < mutacion:
			self.genotipo.sum(VectorN.random(genotipo.n,100))
			self.fenotipo = f.call(self.genotipo)
	return self;

# Verifica si (self) es mejor que indiv.
func isBest(indiv:GI):
	return self.fenotipo > indiv.fenotipo;


static func getBest(a:GI,b:GI) -> GI:
	return a if a.isBest(b) else b;
