shader_type canvas_item;
// Toprağın içini karartır ama düz siyaha boğmaz: katmanlar ve gömülüler derinde de seçilir.

uniform sampler2D relief : repeat_enable, filter_nearest;
uniform float glimpse = 0.42; // Derinde görünen payın üst sınırı

varying vec2 v_world;

void vertex() {
	v_world = (MODEL_MATRIX * vec4(VERTEX, 0.0, 1.0)).xy;
}

void fragment() {
	COLOR = texture(TEXTURE, UV);
	float level = texture(relief, (floor(v_world) + 0.5) / vec2(textureSize(relief, 0))).b;
	COLOR.a *= 1.0 - glimpse * smoothstep(0.3, 0.85, level);
}
