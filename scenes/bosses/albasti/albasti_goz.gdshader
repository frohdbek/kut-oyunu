shader_type canvas_item;
render_mode unshaded;
// Karanlıkta yalnızca gözleri ve ağzı görünür: çizimin parlayan iki rengi kalır, gerisi atılır.
uniform vec3 eye = vec3(0.91, 0.33, 0.23);
uniform vec3 mouth = vec3(0.88, 0.27, 0.17);
uniform float gain = 1.35;
uniform float dark = 0.0; // Karanlıkta parlayan renkler bir piksel taşar: göz ve ağız uzaktan seçilir

bool is_lit(vec4 c) {
	return c.a > 0.5 && (all(lessThan(abs(c.rgb - eye), vec3(0.02))) || all(lessThan(abs(c.rgb - mouth), vec3(0.02))));
}

void fragment() {
	float alpha = COLOR.a;
	vec4 c = texture(TEXTURE, UV);
	vec4 glow = is_lit(c) ? vec4(c.rgb * (gain + dark * 0.9), 1.0) : vec4(0.0);
	if (glow.a < 0.5 && dark > 0.05) {
		for (int i = 0; i < 4; i++) {
			vec2 way = vec2(i < 2 ? float(i * 2 - 1) : 0.0, i < 2 ? 0.0 : float(i * 2 - 5));
			vec4 near = texture(TEXTURE, UV + way * TEXTURE_PIXEL_SIZE);
			if (is_lit(near)) {
				glow = vec4(near.rgb * 1.1, 0.75 * dark);
			}
		}
	}
	COLOR = vec4(glow.rgb, glow.a * alpha);
}
