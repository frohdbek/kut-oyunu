shader_type canvas_item;
// Kınsız kılıcın demiri kabzadan uca doğru kuta çözülür (OT-208): sınır pütürlüdür, çözülen yer ak yanar.

uniform float gone : hint_range(0.0, 1.0) = 0.0;
uniform float cold : hint_range(0.0, 1.0) = 0.0; // Demir çözülmeden önce gök rengine döner
uniform float top = -22.0; // Kabzanın ucu, çizimin yerel yeri
uniform float bottom = 66.0; // Namlunun ucu

varying vec2 at;

void vertex() {
	at = VERTEX;
}

float grain(vec2 cell) {
	return fract(sin(dot(cell, vec2(12.9898, 78.233))) * 43758.5453);
}

void fragment() {
	vec4 iron = texture(TEXTURE, UV);
	float along = (at.y - top) / (bottom - top);
	float edge = along + (grain(floor(at)) - 0.5) * 0.16 - gone * 1.2 + 0.1;
	if (edge < 0.0) {
		discard;
	}
	float light = dot(iron.rgb, vec3(0.3, 0.6, 0.1));
	vec3 sky = mix(vec3(0.14, 0.27, 0.46), vec3(0.93, 0.99, 1.0), light);
	vec3 color = mix(iron.rgb, sky, cold);
	color *= 1.0 + cold * 0.7;
	color = mix(vec3(1.25, 1.4, 1.5), color, gone <= 0.0 ? 1.0 : smoothstep(0.0, 0.1, edge));
	COLOR = vec4(color, iron.a);
}
