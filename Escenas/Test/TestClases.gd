extends Node



func _ready() -> void:
	var a = VectorN.new(10).sum(1)
	var b = VectorN.new(10).sum(-1)
	var c = VectorN.new(5).sum(2)
	#print( a )
	return;
