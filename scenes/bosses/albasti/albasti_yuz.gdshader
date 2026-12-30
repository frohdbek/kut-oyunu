shader_type canvas_item;
render_mode unshaded;
// Hayaletin yüzü: gövde maviye boyanıp saydamlaşırken yüz kendi renginde kalır, gözleri ve ağzı parlar (AlbastiYuz).
uniform vec2 face = vec2(0.0, -100.0); // Yüzün ortası, ayağa göre px
uniform float power = 0.0;
uniform vec3 eye = vec3(0.62, 0.89, 0.92);
uniform vec3 mouth = vec3(0.37, 0.72, 0.77);
uniform vec3 tint = vec3(0.86, 0.97, 1.06);

varying vec2 place;

bool is_ink(vec3 a, vec3 b) {
	return all(lessThan(abs(a - b), vec3(0.02)));
}

void vertex() {
	place = VERTEX;
}

void fragment() {
	vec4 c = texture(TEXTURE, UV);
	float far = length((place - face) * vec2(1.0, 0.86));
	float light = max(c.r, max(c.g, c.b));
	bool lit = is_ink(c.rgb, eye) || is_ink(c.rgb, mouth);
	float near = 1.0 - smoothstep(11.0, 15.0, far);
	// Yüzün üstüne düşen kara tutam da kendi koyuluğunda kalır ki yüzün biçimi okunsun
	COLOR = vec4(lit ? c.rgb * 1.45 : c.rgb * tint, step(0.5, c.a) * near * power * (light < 0.2 ? 0.75 : 1.0) * COLOR.a);
}
