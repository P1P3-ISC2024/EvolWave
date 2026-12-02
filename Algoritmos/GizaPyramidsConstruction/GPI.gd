extends GI
class_name GPI

"""
===============================================================
							Funciones.
===============================================================
"""
func _init(genom) -> void:
	super(genom)

# Calcula la nueva posición candidata en la rampa (Ecuaciones 4, 7 y 8)
func mover_en_rampa(g: float, theta_rad: float, mu_min: float, mu_max: float) -> GPI:
	# Ecuación 5: Velocidad inicial aleatoria entre 0 y 1
	var v0: float = randf()
	
	# Ecuación 6: Coeficiente de fricción cinética aleatorio en [mu_min, mu_max]
	var mu_k: float = randf_range(mu_min, mu_max)
	
	# Ecuación 4: Desplazamiento del bloque de piedra (con fricción)
	var denom_d: float = 2.0 * g * (sin(theta_rad) + mu_k * cos(theta_rad))
	var d: float = (v0 * v0) / denom_d if denom_d != 0.0 else 0.0
	
	# Ecuación 7: Movimiento del trabajador (sin fricción)
	var denom_x: float = 2.0 * g * sin(theta_rad)
	var x: float = (v0 * v0) / denom_x if denom_x != 0.0 else 0.0
	
	# Vector aleatorio epsilon_i (distribución uniforme en [-1, 1] por dimensión)
	var epsilon: VectorN = VectorN.new(self.genotipo.n)
	for j in range(epsilon.n):
		epsilon.x[j] = randf_range(-1.0, 1.0)
	
	# Ecuación 8: p_nueva = (p_i + d) * x * epsilon_i
	var p_nuevo: VectorN = self.genotipo.copy().sum(d).escal(x, epsilon)
	
	return GPI.new(p_nuevo)

# Ecuación 9: Probabilidad de sustitución de trabajadores (similar a cruza uniforme)
func sustituir(candidato: GPI, prob_sustitucion: float) -> GPI:
	var z_genotipo: VectorN = self.genotipo.copy()
	
	for j in range(z_genotipo.n):
		if randf() <= prob_sustitucion:
			z_genotipo.x[j] = candidato.genotipo.x[j]
			
	return GPI.new(z_genotipo)
