shader_type canvas_item;
// Rüzgârda oynayan nesne: gövde durur, gövdeden uzak ve yüksek pikseller tam piksel kayar.
#include "wind.gdshaderinc"

uniform vec2 frame = vec2(64.0); // Tek karenin boyutu, px
uniform vec2 foot = vec2(32.0, 62.0); // Karedeki ayak noktası
uniform float stiff = 6.0; // Gövdenin kıpırdamayan yarı genişliği; eksi verilirse gövde yoktur
uniform float spread = 40.0; // Gövdeden bu kadar uzakta tam salınır
uniform float low = 0.0; // Salınım bu yükseklikte başlar
uniform float high = 60.0; // burada tamamlanır
uniform vec2 bend = vec2(2.0, 1.5); // Tam esintide kayma, px
uniform float ripple = 0.09; // Nesnenin içinde dalgalanma; büyükse parçalar ayrı oynar
uniform float snuff = 0.0; // Ateş: 1 iken bu yükseklikten yukarısı (alev) çizilmez
uniform float snuff_from = 30.0;

varying vec2 v_world;
varying vec4 v_color;
varying flat float v_side;

void vertex() {
	v_world = (MODEL_MATRIX * vec4(VERTEX, 0.0, 1.0)).xy;
	v_side = MODEL_MATRIX[0][0] < 0.0 ? -1.0 : 1.0;
	v_color = COLOR;
}

void fragment() {
	vec2 at = floor(UV / TEXTURE_PIXEL_SIZE);
	vec2 cell = floor(at / frame) * frame;
	vec2 px = at - cell;
	vec2 from_foot = vec2(px.x - foot.x, foot.y - px.y);
	float reach = stiff < 0.0 ? 1.0 : clamp((abs(from_foot.x) - stiff) / spread, 0.0, 1.0);
	float weight = reach * clamp((from_foot.y - low) / (high - low), 0.0, 1.0);
	if (weight > 0.0) {
		float phase = (abs(from_foot.x) + from_foot.y * 1.7) * ripple;
		float power = sway(floor(v_world), phase);
		vec2 shift = vec2(power * v_side, cos(TIME * 1.9 + phase * 1.3) * 0.5 * wind_strength + power) * bend * weight;
		px -= floor(shift + 0.5);
	}
	vec2 uv = (cell + px + 0.5) * TEXTURE_PIXEL_SIZE;
	COLOR = any(lessThan(px, vec2(0.0))) || any(greaterThanEqual(px, frame)) ? vec4(0.0) : texture(TEXTURE, uv) * v_color;
	if (snuff > 0.0 && foot.y - px.y > mix(frame.y, snuff_from, snuff)) {
		COLOR.a = 0.0;
	}
	vec2 bump = texture(NORMAL_TEXTURE, uv).xy * vec2(2.0, -2.0) - vec2(1.0, -1.0);
	NORMAL = vec3(bump, sqrt(max(0.0, 1.0 - dot(bump, bump))));
}
