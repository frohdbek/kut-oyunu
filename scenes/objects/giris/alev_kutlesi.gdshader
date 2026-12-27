shader_type canvas_item;
render_mode unshaded;
// Tek kütle alev: dilleri aynı tabandan yükselir, birbirine karışır, kopar ve rüzgârla yatar. Karo pikseline oturur.
#include "res://scenes/objects/world/wind.gdshaderinc"
#include "res://scenes/objects/world/hash.gdshaderinc"

uniform vec2 size = vec2(60.0, 80.0); // Çizim karesi, px
uniform float width = 40.0; // Tabanın genişliği, px
uniform float height = 50.0; // En uzun dilin olağan boyu, px
uniform float shoulder = 0.5; // 0 sivri tek tepe, 1 düz sırt
uniform float seed = 0.0;
uniform float lean = 0.34; // Rüzgârda yatma
uniform float strength = 1.0; // 0 sönük
uniform vec4 ember : source_color = vec4(0.36, 0.07, 0.05, 1.0);
uniform vec4 deep : source_color = vec4(0.66, 0.17, 0.06, 1.0);
uniform vec4 flame : source_color = vec4(0.93, 0.43, 0.1, 1.0);
uniform vec4 bright : source_color = vec4(1.0, 0.72, 0.28, 1.0);
uniform vec4 core : source_color = vec4(1.0, 0.92, 0.66, 1.0);

varying flat float v_sway;

void vertex() {
	vec2 origin = (MODEL_MATRIX * vec4(0.0, 0.0, 0.0, 1.0)).xy;
	v_sway = 0.3 + 0.55 * gust(origin) * max(wind_strength, 0.35) + 0.16 * sin(TIME * 2.7 + seed);
}

float value(vec2 at) {
	vec2 cell = floor(at);
	vec2 part = fract(at);
	part = part * part * (3.0 - 2.0 * part);
	float id = cell.x + cell.y * 57.0 + seed * 13.0;
	return mix(mix(hash4(id).x, hash4(id + 1.0).x, part.x), mix(hash4(id + 57.0).x, hash4(id + 58.0).x, part.x), part.y);
}

void fragment() {
	vec2 px = floor(UV * size);
	vec2 at = vec2(px.x + 0.5 - size.x * 0.5, size.y - px.y - 0.5);
	float time = floor(TIME * 15.0) / 15.0 + seed * 3.7;
	float rise = at.y / height;
	// Dibi yerinde durur, ucu yatar ve kıvrılır
	at.x -= v_sway * lean * height * pow(rise, 1.35);
	at.x += (value(vec2(at.x / 15.0, at.y / 13.0 - time * 2.1)) - 0.5) * 13.0 * min(rise * 1.6, 1.0);
	float across = abs(at.x) / (width * 0.5);
	float ridge = mix(pow(max(1.0 - across, 0.0), 0.75), smoothstep(1.06, 0.55, across), shoulder);
	// Sırt boyunca gezinen tepeler: her dil ayrı boyda büyür, küçülür
	float peaks = value(vec2(at.x / 12.0 + time * 0.5, time * 1.15)) * 0.65 + value(vec2(at.x / 5.5 - time * 0.4, time * 2.3 + 9.0)) * 0.35;
	float top = ridge * (0.36 + 1.05 * peaks) * strength;
	float tear = value(vec2(at.x / 7.0, at.y / 12.0 - time * 3.3)) * 0.62 + value(vec2(at.x / 3.2, at.y / 5.5 - time * 5.6)) * 0.38;
	float heat = (top - rise) / max(top, 0.05) + (tear - 0.5) * (0.75 + 1.1 * min(rise, 1.0));
	heat *= step(0.02, ridge);
	heat -= smoothstep(4.0, 0.0, at.y) * (0.25 + 0.6 * value(vec2(at.x / 4.0, time * 1.4))); // Dip yere dişli oturur
	if (heat < 0.16) {
		discard;
	}
	vec4 tone = ember;
	tone = heat > 0.28 ? deep : tone;
	tone = heat > 0.44 ? flame : tone;
	tone = heat > 0.72 ? bright : tone;
	tone = heat > 0.98 && rise < 0.5 ? core : tone;
	COLOR = vec4(tone.rgb, 1.0) * COLOR.a;
	COLOR.a = heat < 0.24 ? 0.72 : 1.0;
}
