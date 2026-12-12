"""
Programador: Felipe de Jesús

Clase para trabajar con vectores N dimencionales.

						# 1.
										# 2.
														# 3.
																		# 4.
																				# 5.
"""
extends Object
class_name VectorN;

"""
===============================================================
							Variables.
===============================================================
"""
var n					# Dimenciones.
var x 					# Componentes.

"""
===============================================================
							Funciones.
===============================================================
"""
func _init(n:int = 1,tipo:Variant.Type = TYPE_FLOAT) -> void:
	if n <= 0: return;
	self.n = n
	self.x = Array([],tipo,&"", null)
	self.x.resize(n)
	return;

func _to_string() -> String:
	return "Vector" + str(self.n)+ ": " + str(self.x) + ".";

"-------------------Características-----------------"
# Crea una copia profunda del vector.
func copy() -> VectorN:
	var novo = VectorN.new(0)
	novo.n = self.n
	novo.x = self.x.duplicate()
	return novo;

# Calcula la magnitud del vector.
func magnitud(raiz:bool = true):
	var sn = 0			# La sumatoria de los componentes al cuadrado.
	for componente in self.x:
		sn += componente**2
		pass
	if raiz:
		return sqrt(sn)
	return sn;

# Calcula la normal o dirección del vector. Ä = A*(1/|A|)
func normal() -> VectorN:
	return self.copy().escal(1/self.magnitud());

"---------------------Operaciones-------------------"
# Realiza la suma (Ax+Bx,Ay+By) o (x+c,y+c).
func sum(...B) -> VectorN:
	# Suma de argumentos...
	for b_i in B:
		# Suma entre dos vectores...
		if b_i is VectorN:				# Si sumo vectores.
			for d in range(min(self.n,b_i.n)):			# Las simenciones pueden variar.
				self.x[d] += b_i.x[d]		# Sumo las componentes.
				pass
			pass
		# Suma entre un vector y un escalar
		else:
			for d in range(self.n):		# Le suma a cada componente.
				self.x[d] += b_i
			pass
		pass
	return self;

# Realiza una multiplicación escalar (Ax*Bx,Ay*By) ó c*A.
func escal(...B)->VectorN:
	# Escala de argumentos...
	for b_i in B:
		# Escala entre dos vectores...
		if b_i is VectorN:				# Si escalo vectores.
			for d in range(min(self.n,b_i.n)):			# Las dimenciones pueden variar.
				self.x[d] *= b_i.x[d]		# Multiplico las componentes.
				pass
			pass
		# Escala entre un vector y un escalar
		else:
			for d in range(self.n):		# Le multiplico a cada componente.
				self.x[d] *= b_i
			pass
		pass
	return self;

# Producto punto A.B.
func dot(b:VectorN):
	var sn = 0			# sumatoria del producto de las componentes.
	# Si uno es dimencionalmente mayor,
	# entonces se consideran las n dimenciones del menor...
	for d in range(min(self.n,b.n)):
		sn += self.x[d] * b.x[d]
		pass
	return sn;

"---------------------Utilidad-------------------"

# Crea un vector unitario aleatorio y lo escala entre un rango.
static func random(n:int = 1,scale:float=1.0,tipo:Variant.Type = TYPE_FLOAT):
	var v:VectorN = VectorN.new(n,tipo);
	for d in range(n):
		v.x[d] = randf()
	v = v.normal()
	v.escal(randf()*scale)
	return v;

# Aplica limites a las componentes...
func clamp(limite:Array[Vector2]):
	if limite.size() < n:
		printerr("Limites no establecidos para todos los componentes")
	for i in range(n):
		self.x[i] = clamp(x[i],limite[i].x,limite[i].y)
	return;

# Aplica un limite a la magnitud.
func maxMagnitud(escala:float):
	if self.magnitud() > escala:
		# Normalizo primero...
		self.escal(1/self.magnitud())
		# Aplico la escala máxima...
		self.escal( escala )
	return self;


static func random_en_limites(limites: Array[Vector2], tipo: Variant.Type = TYPE_FLOAT) -> VectorN:
	var v: VectorN = VectorN.new(limites.size(), tipo)
	for d in range(limites.size()):
		v.x[d] = randf_range(limites[d].x, limites[d].y)
	return v
