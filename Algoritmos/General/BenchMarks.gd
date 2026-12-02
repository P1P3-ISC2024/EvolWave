"""
Programador: Felipe de Jesús

Funcionamiento de un algoritmo genético.

						# 1.
										# 2.
														# 3.
																		# 4.
																				# 5.
"""
extends Resource
class_name BM

"""
===============================================================
							Constantes.
===============================================================
"""
enum fx {cuadratica,Rastrigin,Ackley,Rosenbrock,Schwefel}
static var Max:bool = true;

# Para un test sencillo...
static func x_2(v:VectorN):
	var fx = 0
	for i in range(v.n):
		fx += v.x[i]**2
	return fx if Max else -fx;
	
# Rastrigin, optimo en 0's
static func Rast(v:VectorN):
	var fx = 10*v.n
	for i in range(v.n):
		fx+= v.x[i]**2 -10*cos(2*PI*v.x[i])
	return fx if Max else -fx;

# Ackley, optimo en 0.
static func Ack(v:VectorN):
	var fx
	var sum = 0
	for i in range(v.n):
		sum+= v.x[i]**2
	fx = -20 * exp( -0.2*sqrt((1.0/v.n)*sum) )
	sum = 0
	for i in range(v.n):
		sum+= cos(2.0*PI*v.x[i])
	fx+= -exp( (1.0/v.n)*sum ) + 20 + exp(1)
	return fx if Max else -fx;

# Rosenbrock, optimo en 1's
static func Rosen(v:VectorN):
	var fx = 0
	for i in range(v.n-1):
		fx+= 100*( v.x[i+1]-v.x[i]**2 )**2 + ( v.x[i]-1 )**2
	return fx if Max else -fx

# Schwefel, optimo aprox en 420.9687 = 0
static func Schw(v:VectorN):
	var fx = 418.9828872724338*v.n
	for i in range(v.n):
		fx-= v.x[i] * sin( sqrt(abs(v.x[i])) )
	return fx if Max else -fx
