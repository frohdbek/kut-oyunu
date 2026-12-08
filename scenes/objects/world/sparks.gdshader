shader_type canvas_item;
render_mode blend_add, unshaded;
// Ateşten yükselen kıvılcımlar: sarı doğar, kızarıp söner, esintiyle savrulur.
#include "wind.gdshaderinc"
#include "hash.gdshaderinc"

uniform float width = 8.0;
uniform float rise = 64.0;
uniform float lifetime = 2.2;
uniform vec4 hot : source_color = vec4(1.0, 0.82, 0.42, 1.0);
uniform vec4 cold : source_color = vec4(0.85, 0.2, 0.06, 1.0);
uniform float halo = 0.22;

const float QUAD = 3.0;

varying flat vec4 v_tint;
varying vec2 v_at;

void vertex() {
	float id = UV.x;
	vec4 first = hash4(id);
	float clock = TIME / (lifetime * (0.7 + first.x * 0.7)) + first.y;
	vec4 r = hash4(id + mod(floor(clock), 64.0) * 17.0);
	float life = fract(clock);
	vec2 origin = (MODEL_MATRIX * vec4(0.0, 0.0, 0.0, 1.0)).xy;
	float blow = gust(origin) * wind_strength;
	vec2 at = vec2((r.x - 0.5) * width, 0.0);
	at.y -= rise * (0.45 + 0.75 * r.y) * life * (1.3 - 0.3 * life);
	at.x += life * life * blow * 34.0 + sin(life * (5.0 + r.z * 6.0) + r.w * 6.3) * (2.0 + 5.0 * life);
	// Bazı kıvılcımlar hiç yanmaz ki ateş düzensiz saçsın.
	float fade = smoothstep(0.0, 0.06, life) * (1.0 - life * life) * step(0.3, r.w);
	v_tint = vec4(mix(hot.rgb, cold.rgb, smoothstep(0.05, 0.7, life)), fade * (0.8 + 0.2 * sin(TIME * 21.0 + id * 5.0)));
	v_at = VERTEX * QUAD;
	VERTEX = floor(at * 3.0) / 3.0 + v_at;
}

void fragment() {
	float core = step(max(abs(v_at.x), abs(v_at.y)), 0.5);
	float soft = max(0.0, 1.0 - length(v_at) / QUAD);
	COLOR = vec4(v_tint.rgb, v_tint.a * (core + soft * soft * halo));
}
