"""
Programador: Felipe de Jesús

Funcionamiento de una estrategia evolutiva.

						# 1.
										# 2.
														# 3.
																		# 4.
																				# 5.
"""
extends GA
class_name ES

"""
===============================================================
							Constantes.
===============================================================
"""
enum alg {parents,no_parents}			# (u+l) y (u,l) respectivamente.
"""
===============================================================
							Parámetros.
===============================================================
"""
@export_group("Parametros de la estrategia evolutiva.")
@export var algortimo:alg = alg.parents;
#@export var miu:int = 1;				# Miu es tam.
@export var lambda:int = 1;
"""
===============================================================
							Variables.
===============================================================
"""
var next:Array			# Población de hijos.

"""
===============================================================
							Funciones.
===============================================================
"""
# Genera la subpiblación lambda.
func nextGen():
	for i in range(self.lambda):
		var x = self.pob[randi_range(0, self.pob.size() - 1)]			# Primer indv
		# Si lambda es mayor a 1...
		if tam > 1:
			var y = self.pob[randi_range(0, self.pob.size() - 1)]		# Segundo indv
			next.append( x.cruza(y,randf()*4-2).mutar(self.mutacion) )	# Crea un hijo en una recta que forman los padres.
		# Caso (1 + lambda) o (1,lambda)
		else:
			var new = x.cruza(x,0)		# Crea una copia del único individuo que existe.
			new.mutar(self.mutacion)	# Muta al individuo.
			next.append(new)			# Lo agrega a la lista.
	return;

"---------------------Sobrecargas-------------------"
func ordenar(all:bool=true):
	self.next.sort_custom( func(a,b):return a.isBest(b) )
	if not all: return;
	self.pob.sort_custom( func(a,b):return a.isBest(b) )
	# 		  ^ el verdadero va a la izquierda y el falso a la derecha.
	return;

func select():
	var novo:Array		# Nueva población
	var hijon:bool		# Si el mejor hijo está más chido que el mejor padre.
	self.nextGen()		# Genero la siguiente generación.
	# Si sobreviven los padres...
	if algortimo == alg.parents:		# (u+l)
		ordenar()		# Ordeno de mejor a pior.
		mejor = GI.getBest(next[0],pob[0])	# El mejor va a la cabeza.
		for i in range(tam):			# Hasta obtener miu indiv.
			if self.next and self.pob:	# Ambas listas tienen indiv.
				hijon = self.next[0].isBest(self.pob[0])
			else: hijon = true if self.next else false	# Toma el de la lista no vacia.
			if hijon:					# Tomar el mejor de los hijos.
				novo.append(self.next.pop_front())
			else:		# Agrega al mejor padre sino.
				novo.append(self.pob.pop_front())
			pass
		pass
	# No sobreviven los padres...
	else:
		if(lambda < tam):
			print(" Lambda tiene que ser mayor al tamaño de la población.")
			breakpoint
			return;
		ordenar(false)	# Ordeno solo los hijos.
		mejor = GI.getBest(next[0],mejor) 				# Porque ya está ordenado.
		for i in range(tam):			# Tomo un subconjunto de 0 a tam.
			novo.append( next.pop_front() )
		pass
	return novo;
