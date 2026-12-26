shader_type canvas_item;
render_mode unshaded;
// Çizimin yalnızca biçimi: ışıyan düz siluet (Erlik'in üstündeki han kutu, hanın ruhu).

varying vec4 tint;
varying float height; // Çizimin içindeki yer: sayfadaki yer kareden kareye değişir, dalga sıçrardı

void vertex() {
	tint = COLOR;
	height = VERTEX.y;
}

void fragment() {
	float row = floor(height);
	float wave = 0.78 + 0.22 * sin(row * 0.35 - TIME * 5.0);
	COLOR = vec4(tint.rgb * wave, texture(TEXTURE, UV).a * tint.a);
}
