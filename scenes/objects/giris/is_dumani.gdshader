shader_type canvas_item;
render_mode unshaded;
// Yanan çadırın is dumanı: dipten kızıl vuran, yükseldikçe kabaran ve rüzgârla yatan tek sütun.
#include "res://scenes/objects/world/wind.gdshaderinc"
#include "res://scenes/objects/world/hash.gdshaderinc"

uniform vec2 size = vec2(300.0, 230.0);
uniform vec2 root = vec2(90.0, 0.0); // Sütunun dibi, karenin sol altından px
uniform float mouth = 30.0; // Dibin genişliği, px
uniform float spread = 0.42; // Yükseldikçe açılma
uniform float drift = 95.0; // Tepede yana kayış, px
uniform vec4 soot : source_color = vec4(0.035, 0.03, 0.05, 1.0);
uniform vec4 body : source_color = vec4(0.09, 0.07, 0.1, 1.0);
uniform vec4 rim : source_color = vec4(0.17, 0.13, 0.17, 1.0);
uniform vec4 lit : source_color = vec4(0.42, 0.13, 0.07, 1.0);

varying flat float v_sway;

void vertex() {
	vec2 origin = (MODEL_MATRIX * vec4(0.0, 0.0, 0.0, 1.0)).xy;
	v_sway = 0.8 + 0.3 * gust(origin) * wind_strength;
}

float value(vec2 at) {
	vec2 cell = floor(at);
	vec2 part = fract(at);
	part = part * part * (3.0 - 2.0 * part);
	float id = cell.x + cell.y * 57.0;
	return mix(mix(hash4(id).x, hash4(id + 1.0).x, part.x), mix(hash4(id + 57.0).x, hash4(id + 58.0).x, part.x), part.y);
}

float cloud(vec2 at) {
	return value(at) * 0.55 + value(at * 2.1 + 7.0) * 0.3 + value(at * 4.3 + 19.0) * 0.15;
}

void fragment() {
	vec2 px = floor(UV * size);
	vec2 at = vec2(px.x + 0.5, size.y - px.y - 0.5) - root;
	float rise = at.y / (size.y - root.y);
	float time = floor(TIME * 12.0) / 12.0;
	at.x -= drift * v_sway * pow(max(rise, 0.0), 1.5);
	float half_width = mouth * 0.5 + at.y * spread * 0.5;
	vec2 flow = vec2(at.x, at.y * 0.9 - time * 30.0) / 19.0; // Bölen sabit kalır: yükseklikle değişse öbekler yatay şeritlere ezilir
	float puff = cloud(flow);
	float shape = 1.0 - abs(at.x) / half_width + (puff - 0.5) * 1.5;
	shape *= smoothstep(0.0, 0.05, rise);
	float thin = smoothstep(1.0, 0.45, rise + (puff - 0.5) * 0.5);
	if (shape < 0.18 || thin < 0.06) {
		discard;
	}
	// Işık alttan gelir: kabartının alt yüzü kızarır, üstü is karası
	float below = cloud(flow + vec2(0.0, -0.32));
	float face = puff - below;
	vec3 tone = shape < 0.34 ? rim.rgb : body.rgb;
	tone = face < -0.03 ? soot.rgb : tone;
	float warm = (1.0 - smoothstep(0.02, 0.42, rise)) * (0.55 + face * 4.0);
	tone = warm > 0.5 ? lit.rgb : warm > 0.28 ? mix(body.rgb, lit.rgb, 0.45) : tone;
	float cover = floor(clamp(thin * smoothstep(0.1, 0.5, shape), 0.0, 1.0) * 5.0 + 0.5) / 5.0;
	COLOR = vec4(tone, cover * 0.94 * COLOR.a);
}
