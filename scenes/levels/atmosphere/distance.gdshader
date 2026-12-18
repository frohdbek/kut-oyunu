shader_type canvas_item;
render_mode blend_premul_alpha;
// Arka planın üstündeki pus ve ayın halesi. Karakterlerin ve zeminin arkasındadır.

#include "air.gdshaderinc"

uniform vec4 haze_color : source_color = vec4(0.1, 0.14, 0.24, 1.0);
uniform float haze = 0.25;
uniform float haze_top = 0.35;
uniform vec4 moon_glow : source_color = vec4(0.1, 0.14, 0.26, 1.0);
uniform float moon_glow_falloff = 2.6;
uniform float moon_hole = 0.06;

void fragment() {
	vec2 drift = world * vec2(0.0011, 0.0030);
	float cloud = texture(noise, drift + vec2(TIME * 0.006, 0.0)).r * 0.6
			+ texture(noise, drift * 2.3 - vec2(TIME * 0.009, 0.3)).r * 0.4;
	float veil = smoothstep(haze_top, 1.0, SCREEN_UV.y) * haze * (0.45 + 1.1 * cloud);
	float away = length((SCREEN_UV - moon_at) * vec2(ASPECT, 1.0));
	// Ayın yuvarlağı solmasın, hale çevresinden başlar.
	float glow = exp(-away * moon_glow_falloff) * (moon_hole > 0.0 ? smoothstep(moon_hole, moon_hole + 0.01, away) : 1.0);
	COLOR = vec4(haze_color.rgb * veil + moon_glow.rgb * glow * (0.75 + 0.5 * cloud) + grain(FRAGCOORD.xy), veil);
}
