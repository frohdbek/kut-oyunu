shader_type canvas_item;
// Yanık çadırdan tüten duman: büyüyüp seyrelen, esintiyle yatan öbekler.
#include "wind.gdshaderinc"
#include "hash.gdshaderinc"

uniform vec4 tint : source_color = vec4(0.36, 0.36, 0.46, 0.2);
uniform float rise = 95.0;
uniform float lifetime = 9.0;

varying flat float v_fade;
varying flat float v_seed;
varying vec2 v_at;

void vertex() {
	vec4 r = hash4(UV.x);
	float life = fract(TIME / lifetime + UV.x * 0.381966);
	vec2 origin = (MODEL_MATRIX * vec4(0.0, 0.0, 0.0, 1.0)).xy;
	float blow = 0.35 + gust(origin) * 0.3 * wind_strength;
	vec2 at = vec2((r.x - 0.5) * 12.0 + life * life * 70.0 * blow + sin(life * 5.0 + r.y * 6.3) * 4.0, -rise * life);
	v_fade = smoothstep(0.0, 0.12, life) * (1.0 - life) * (1.0 - life);
	v_seed = r.w * 40.0;
	v_at = VERTEX;
	VERTEX = at + VERTEX * mix(6.0, 26.0, life) * (0.8 + r.z * 0.4);
}

float cloud(vec2 at) {
	vec2 cell = floor(at);
	vec2 blend = fract(at);
	blend = blend * blend * (3.0 - 2.0 * blend);
	float id = cell.x + cell.y * 57.0;
	return mix(mix(hash4(id).x, hash4(id + 1.0).x, blend.x), mix(hash4(id + 57.0).x, hash4(id + 58.0).x, blend.x), blend.y);
}

void fragment() {
	float puff = smoothstep(0.0, 0.75, 1.0 - length(v_at) + (cloud(v_at * 2.5 + v_seed + TIME * 0.15) - 0.5) * 0.7);
	puff *= smoothstep(1.0, 0.8, length(v_at));
	COLOR = vec4(tint.rgb, tint.a * puff * v_fade);
}
