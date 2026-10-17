"""
Programador: Felipe de Jesús

Funcionamiento de los individuos hormiga.

						# 1.
										# 2.
														# 3.
																		# 4.
																				# 5.
"""
extends Individuo
class_name ANT
"""
===============================================================
							Constantes.
===============================================================
"""
"""
===============================================================
							Variables.
===============================================================
"""
static var a			# Alfa.
static var b			# Betha.

"""
===============================================================
							Funciones.
===============================================================
"""
func calcPij(d_i:Array,T_i:Array):
	var sum = 0
	var P_i = []
	P_i.resize(d_i.size())
	P_i.fill(0)
	# Calcula la sumatoria...
	for j in range(d_i.size()):
		if not( j in genotipo ):		# No ha sido explorado.
			sum += (T_i[j]**a)/(d_i[j]**b)
	# Calcula cada valor de P_ij y solo mete los nodos restantes.
	for j in range(d_i.size()):
		if not( j in genotipo ):		# No ha sido explorado.
			P_i[j] = ( ( (T_i[j]**a)/(d_i[j]**b) )/sum )
	return P_i;

# Hace que la hormiga seleccione el siguiente nodo.
# js es i'esima fila de la matriz de adyacencias donde está parada la hormiga.
# T es lo mismo de arriba pero de la matriz de feromonas.
func walk(d_i:Array,T_i:Array):
	var P_i:Array
	var cdf_x = randf()		# Cumulative Density Function valor en x (tiro los dados).
	var next:int			# Siguiente lugar a visitar.
	# La hormiga explora nodos...
	while genotipo.size() < T_i.size():
		P_i = calcPij(d_i,T_i)				# Actualiza probabilidades.
		for j in range(d_i.size()):
			if not( j in genotipo ):		# No ha sido explorado.
				next = j	# Registra el último nodo valido..
				cdf_x -= P_i[j]				# Le quito esa acumulación de probailidad.
				if cdf_x <= 0:				# x estaba en la acumulación de j => P(X<=j) = x
					break;	# Termina la busqueda porque lo encontró.
		genotipo.append(next)
	#print(genotipo)
	# Calculo fenotipo...
	fenotipo = f.call(genotipo)
	#print(fenotipo)
	return;

# Retorna una lista de las aristas por las que pasó.
# [ (a,b),(b,c),...,(n,a) ]
func dropFeroms() -> Array[Array]:
	var aristas:Array = []
	var e:Array
	for i in range(genotipo.size()):
		# Creo la tupla (i,j)
		e = []
		e.append(genotipo[i])			# (i,...
		e.append( genotipo[(i+1)%genotipo.size()] )		# Considera del último al primer nodo con (i+1)%n 
		aristas.append(e)
	return aristas;
