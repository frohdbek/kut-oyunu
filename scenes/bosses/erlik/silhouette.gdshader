shader_type canvas_item;
render_mode unshaded;
// Çizimin yalnızca biçimi: ışıyan düz siluet (Erlik'in üstündeki han kutu, hanın ruhu).

varying vec4 tint;

void vertex() {
	tint = COLOR;
}

void fragment() {
	float row = floor(UV.y / TEXTURE_PIXEL_SIZE.y);
	float wave = 0.78 + 0.22 * sin(row * 0.35 - TIME * 5.0);
	COLOR = vec4(tint.rgb * wave, texture(TEXTURE, UV).a * tint.a);
}
