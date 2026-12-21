shader_type canvas_item;

void fragment() {
	vec4 col = texture(TEXTURE, UV);
	float a = col.a;
	// Pantalla verde
	if (col.g > 0.42 && col.g > col.r + 0.12 && col.g > col.b + 0.08) {
		a = 0.0;
	}
	// Magenta / rosa de recorte
	if (col.r > 0.48 && col.b > 0.38 && col.g < 0.58 && (col.r + col.b) > col.g * 1.85) {
		a = 0.0;
	}
	COLOR = vec4(col.rgb, a);
}
