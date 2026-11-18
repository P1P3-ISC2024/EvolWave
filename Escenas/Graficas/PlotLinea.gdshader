/*
Programador: Felipe de Jesús Martínez Alfaro.

Shader para mostrar una cuadrículca con la escala deseada.
Lineal o Logaritmica.
*/
shader_type canvas_item;
uniform bool log10 = false;
uniform vec4 fondo:source_color = vec4(1);
uniform float grosor:hint_range(0.0, 0.05) = 0.05;
uniform float actual = 0;
uniform float y_max = 100;

// Retorna la escala adecuada de la grafica.
float escala(float val){
	if(log10)
		return log(val) / log(10.0);
	return val;
}

void fragment() {
	vec4 color_malla = 1. - vec4(fondo.rgb,0);
	float div;
	COLOR = fondo;
	if(actual > 0.){
		
		// Para x...
		if(escala(actual) <= 10. ){
			div = 1./ escala(actual);
			if( mod(UV.x+grosor/4.,div/5.) <= grosor/4. ){
				COLOR.rgb = vec3(0);
			}
			if( mod(UV.x+grosor/2.,div) <= grosor/2. ){
				COLOR = color_malla;
			}
		}
		else{
			div = 10./escala(actual);
			if( mod(UV.x+grosor/2.,div) <= grosor/2. ){
				COLOR = color_malla;
			}
		}
		// Para y...
		if(escala(y_max) <= 10. ){
			div = 1./ escala(y_max);
			if( mod(UV.y+grosor/4.,div/5.) <= grosor/4. ){
				COLOR.rgb = vec3(0);
			}
			if( mod(UV.y+grosor/2.,div) <= grosor/2. ){
				COLOR = color_malla;
			}
		}
		else{
			div = 10./escala(y_max);
			if( mod(UV.y+grosor/2.,div) <= grosor/2. ){
				COLOR = color_malla;
			}
		}
		
	}
}

//void light() {
//	// Called for every pixel for every light affecting the CanvasItem.
//	// Uncomment to replace the default light processing function with this one.
//}
