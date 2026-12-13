/*
Programador: Felipe de Jesús Martínez Alfaro.

Shader para mostrar una cuadrículca con la escala deseada.
Lineal o Logaritmica.
*/
shader_type canvas_item;
uniform bool log10 = false;
uniform vec4 fondo:source_color = vec4(1);
uniform vec4 color_div:source_color = vec4(1);
uniform float grosor:hint_range(0.0, 0.05) = 0.05;
uniform float actual = 0;
uniform float y_max = 100;
uniform float y_min = 0.001;

// Retorna la escala adecuada de la grafica.
float escala(float val){
	if(log10)
		return log(val) / log(10.0);
	return val;
}

bool isFraction(float p,float top,float inf,float divs, float gros_linea){
	// transformo la información del pixel...
	float x = (escala(top) + abs(escala(inf)) ) * (p+grosor/4.);
	// Obtengo decimales...
	float alfa = mod(x,1.);
	float frac;
	// Le quito la escala y me quedo con los valores correspondientes a una unidad...
	frac = pow(10,alfa);
	// Aplico modulo al entero que me intereza,
	// Si divs == 10 => mod(frac,1.0) hago 10 diviciones pequeñas
	// si divs == 5 => mod(frac,2.0) hago 5 diviciones.
	return mod(frac,10./divs) <= grosor*gros_linea;
}

void fragment() {
	vec4 color_malla = 1. - vec4(fondo.rgb,0);
	float y_inf = y_min > 0.? y_min:0.0000000001;
	float div;
	COLOR = fondo;
	if(actual > 0.){
		
		// Para x...
		if(escala(actual) <= 10. ){
			div = 1./ escala(actual);
			// mod(UV.x+grosor/4.,div/5.) <= grosor/4.
			/*if( mod(UV.x+grosor/4.,.2) <= grosor/4. ){
				COLOR.rgb = color_div.rgb;
			}*/
			if( isFraction(UV.x,actual,1.,10,6.) ){
				COLOR.rgb = color_div.rgb;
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
			div = 1./ ( escala(y_max) + abs(escala(y_inf)) );
			// mod( (1.- UV.y )+grosor/4. , div/5. ) <= grosor/4.
			if( isFraction(UV.y,y_max,y_min,2.,20.) ){
				COLOR.rgb = color_div.rgb;
			}
			if( mod((1.-UV.y)+grosor/2.,div) <= grosor/2. ){
				COLOR = color_malla;
			}
		}
		else{
			div = 10./ ( escala(y_max) + abs(escala(y_inf)) );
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
