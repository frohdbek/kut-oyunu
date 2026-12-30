shader_type canvas_item;
render_mode unshaded;
// Kökün çürümesi: uçlardan gövdeye yürür. Çürüğün sınırı kor gibi yanar, damarları ağır ağır atar.

uniform sampler2D rotten : filter_nearest;
uniform float rot = 0.0;
uniform float top = 0.6; // Köklerin tablodaki başı (UV)

float grain(vec2 at) {
	return fract(sin(dot(floor(at), vec2(12.9898, 78.233))) * 43758.5453);
}

void fragment() {
	vec4 sound = texture(TEXTURE, UV);
	vec4 bad = texture(rotten, UV);
	vec2 px = UV / TEXTURE_PIXEL_SIZE;
	float deep = clamp((UV.y - top) / (1.0 - top), 0.0, 1.0);
	float line = rot * 1.3 - (1.0 - deep) - 0.07 * grain(px / 3.0) - 0.06 * grain(px);
	vec4 art = line > 0.0 ? bad : sound;
	float vein = smoothstep(0.12, 0.35, bad.r - bad.g * 2.0);
	if (line > 0.0) {
		art.rgb *= 1.0 + vein * (0.35 + 0.5 * sin(TIME * 2.2 - deep * 9.0));
		art.rgb += vec3(0.5, 0.11, 0.05) * smoothstep(0.07, 0.0, line) * step(0.01, rot);
	}
	art.rgb *= 1.0 - 0.35 * deep * (1.0 - step(0.0, line)); // Derindeki kök karanlıktadır
	COLOR = art;
}
