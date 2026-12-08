shader_type canvas_item;
render_mode blend_add, unshaded;
// Ateşböcekleri ve savrulan korlar: parlak çekirdek, çevresinde yumuşak hale.
#include "air.gdshaderinc"

uniform vec4 tint : source_color = vec4(0.72, 1.0, 0.4, 1.0);
uniform vec4 other_tint : source_color = vec4(0.45, 0.9, 1.0, 1.0);
uniform float size = 7.0; // Halenin yarıçapı
uniform float halo = 0.3;
uniform float blink = 0.9; // Yanıp sönme hızı

varying flat vec4 v_tint;
varying flat float v_core;
varying flat float v_size;
varying vec2 v_at;

void vertex() {
	vec4 r = hash4(UV.x + 31.0);
	vec2 center = (MODEL_MATRIX * vec4(0.0, 0.0, 0.0, 1.0)).xy;
	vec2 world = air_position(UV.x, center);
	float shown = air_visible(world) * smoothstep(-0.35, 0.7, sin(TIME * blink * (0.6 + r.x) + r.y * 6.28));
	v_size = size * (0.55 + 0.45 * r.z) * step(0.01, shown);
	v_tint = vec4(r.w < 0.72 ? tint.rgb : other_tint.rgb, shown * (0.6 + 0.4 * r.z));
	v_core = r.z > 0.6 ? 1.0 : 0.5;
	v_at = VERTEX * v_size;
	VERTEX = floor((world - center) * 3.0) / 3.0 + v_at;
}

void fragment() {
	float core = step(max(abs(v_at.x), abs(v_at.y)), v_core) * step(abs(v_at.x) + abs(v_at.y), v_core * 1.6);
	float soft = max(0.0, 1.0 - length(v_at) / max(v_size, 0.1));
	COLOR = vec4(mix(v_tint.rgb, vec3(1.0), core * 0.45), v_tint.a * (core + soft * soft * halo));
}
