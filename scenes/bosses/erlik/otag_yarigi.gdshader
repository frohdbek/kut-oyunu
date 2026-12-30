shader_type canvas_item;
render_mode unshaded;
// Tahtın ardındaki yarığın açılışı: önce ince çatlak tavandan yere yürür, sonra iki yana ayrılır, en son ince damarlar yayılır.
// `path`: R kıyıdan ortaya uzaklık, G sıra (0 tavan, 1 tünelin ucu), B ince çatlak.

uniform sampler2D path : filter_nearest;
uniform float amount = 1.0;
uniform float swell = 0.0; // Işığın kabarması

void fragment() {
	vec4 art = texture(TEXTURE, UV);
	vec4 way = texture(path, UV);
	float run = clamp(amount / 0.45 - way.g, 0.0, 1.0); // Çatlağın ucu buraya vardı mı
	float wide = clamp((amount - 0.12 - way.g * 0.38) / 0.45, 0.0, 1.0);
	wide = floor(wide * wide * (3.0 - 2.0 * wide) * 24.0) / 24.0;
	float open = 1.0 - way.r; // Ortadan kıyıya
	if (way.b > 0.5) {
		art.a *= step(way.g * 0.4 + 0.45, amount);
	} else if (way.r > 0.0) {
		float gap = max(wide, run > 0.0 ? 0.12 : 0.0);
		if (open > gap) {
			art.a = 0.0;
		} else if (open > gap - 0.1 && wide < 1.0) {
			art.rgb = vec3(0.02, 0.025, 0.04);
		}
	} else {
		art.a *= step(0.8, wide);
	}
	float blue = smoothstep(0.08, 0.45, art.b - art.r); // Yalnızca ışık alan yerler kabarır
	art.rgb *= 1.0 + blue * (0.55 * swell + 0.07 * sin(TIME * 1.7 + UV.y * 5.0));
	COLOR = art;
}
