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
enum fx {
	cuadratica,
	Rastrigin,
	Ackley,
	Rosenbrock,
	Schwefel,
	StyblinskiTang,
	ThreeHumpCamel,
	DeJong5,
	Eggholder,
	Levy
}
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

# Styblinski-Tang (N-dimensional)
# Dominio típico: [-5, 5] | Mínimo global: -39.16599 * n en x_i = -2.903534
static func StyblinskiTang(v:VectorN):
	var fx:float = 0.0
	for i in range(v.n):
		var xi = v.x[i]
		fx += (xi**4) - 16.0 * (xi**2) + 5.0 * xi
	fx *= 0.5
	return fx if Max else -fx

# Three-Hump Camel (2D)
# Dominio típico: [-5, 5] | Mínimo global: 0 en (0, 0)
static func ThreeHumpCamel(v:VectorN):
	if v.n < 2:
		printerr("ThreeHumpCamel requiere un VectorN de al menos 2 dimensiones.")
		return NAN
	var x = v.x[0]
	var y = v.x[1]
	var fx:float = 2.0 * (x**2) - 1.05 * (x**4) + ((x**6) / 6.0) + (x * y) + (y**2)
	return fx if Max else -fx

# De Jong No. 5 / Shekel's Foxholes (2D)
# Dominio típico: [-65.536, 65.536] | Mínimo global: ~0.998 en (-32, -32)
static func DeJong5(v:VectorN):
	if v.n < 2:
		printerr("DeJong5 requiere un VectorN de al menos 2 dimensiones.")
		return NAN
	var x = v.x[0]
	var y = v.x[1]
	var a = [-32.0, -16.0, 0.0, 16.0, 32.0]
	var sum:float = 0.0
	var idx:int = 1
	
	for j in range(5):
		for i in range(5):
			sum += 1.0 / (idx + ((x - a[i])**6) + ((y - a[j])**6))
			idx += 1
			
	var fx:float = 1.0 / (0.002 + sum)
	return fx if Max else -fx

# Eggholder (2D)
# Dominio típico: [-512, 512] | Mínimo global: -959.6407 en (512, 404.2319)
static func Eggholder(v:VectorN):
	if v.n < 2:
		printerr("Eggholder requiere un VectorN de al menos 2 dimensiones.")
		return NAN
	var x = v.x[0]
	var y = v.x[1]
	var term1 = -(y + 47.0) * sin(sqrt(abs((x / 2.0) + (y + 47.0))))
	var term2 = -x * sin(sqrt(abs(x - (y + 47.0))))
	var fx:float = term1 + term2
	return fx if Max else -fx

# Levy (N-dimensional)
# Dominio típico: [-10, 10] | Mínimo global: 0 en (1, 1, ..., 1)
static func Levy(v:VectorN):
	var w:Array[float] = []
	w.resize(v.n)
	for i in range(v.n):
		w[i] = 1.0 + (v.x[i] - 1.0) / 4.0
		
	var term1 = sin(PI * w[0])**2
	var term3 = ((w[v.n - 1] - 1.0)**2) * (1.0 + (sin(2.0 * PI * w[v.n - 1])**2))
	
	var sum:float = 0.0
	for i in range(v.n - 1):
		sum += ((w[i] - 1.0)**2) * (1.0 + 10.0 * (sin(PI * w[i] + 1.0)**2))
		
	var fx:float = term1 + sum + term3
	return fx if Max else -fx
