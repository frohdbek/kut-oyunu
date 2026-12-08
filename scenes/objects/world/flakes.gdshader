shader_type canvas_item;
// Işık alan parçacıklar: düşen yaprak, kül ve toz. glint verilirse yalnızca bir ışığın önünden geçerken parlar (toz).
#include "air.gdshaderinc"

uniform vec4 tint : source_color = vec4(0.35, 0.33, 0.34, 0.8);
uniform vec4 other_tint : source_color = vec4(0.25, 0.22, 0.2, 0.8);
uniform vec2 size = vec2(1.0); // Tam boy, px
uniform float tumble = 0.0; // Dönme hızı; yaprakta boyu değişir
uniform float glint = 0.0;

varying flat vec4 v_tint;
varying flat float v_glint;

void vertex() {
	vec4 r = hash4(UV.x + 57.0);
	vec2 center = (MODEL_MATRIX * vec4(0.0, 0.0, 0.0, 1.0)).xy;
	vec2 world = air_position(UV.x, center);
	float shown = air_visible(world);
	v_tint = mix(tint, other_tint, r.x);
	v_tint.a *= shown;
	v_glint = 1.0 + glint * r.y * (0.6 + 0.4 * sin(TIME * 2.0 * r.z + r.w * 6.28));
	vec2 box = size;
	if (tumble > 0.0) {
		float turn = sin(TIME * tumble * (0.6 + r.y) + r.z * 6.28);
		box = max(floor(vec2(size.x, size.y * abs(turn)) + 0.5), vec2(1.0));
		box = turn * (r.w - 0.5) > 0.2 ? box.yx : box;
	}
	VERTEX = floor((world - center) * 3.0) / 3.0 + VERTEX * box * 0.5 * step(0.01, shown);
}

void fragment() {
	COLOR = v_tint;
}

void light() {
	LIGHT = vec4(LIGHT_COLOR.rgb * LIGHT_ENERGY * v_tint.rgb * v_glint, LIGHT_COLOR.a);
}
