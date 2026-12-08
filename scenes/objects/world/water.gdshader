shader_type canvas_item;
render_mode unshaded;
// Durgun su: o ana kadar çizilmiş sahneyi ayak çizgisinden aşağı katlar. Yansıma oyunun piksellerine oturur.
// Yerel (0, 0) ayak çizgisinin ortasıdır; kameranın yeri fark etmez.

const int RINGS = 8;

uniform sampler2D screen : hint_screen_texture, filter_linear, repeat_disable;
uniform vec2 size = vec2(300.0, 90.0);
uniform float top = 10.0; // Suyun başladığı yer, ayak çizgisinden aşağı px
uniform float mirror = 3.0; // Yansımanın başladığı yer, ayak çizgisinden yukarı px
uniform float stretch = 1.3; // Yansıma ne kadar basık
uniform bool is_puddle = false; // Birikinti: yere yatmış, kenarı kırık elips
uniform float seed = 0.0;
uniform vec4 deep : source_color = vec4(0.012, 0.03, 0.055, 1.0);
uniform vec4 tint : source_color = vec4(0.62, 0.8, 0.94, 1.0);
uniform vec4 shine : source_color = vec4(0.42, 0.66, 0.8, 1.0); // Kıyı çizgisi ve parıltılar
uniform float clarity = 0.85; // Yansımanın gücü
uniform float waves = 1.0;
uniform float fade_depth = 0.55; // Göletin dibe doğru karanlığa karıştığı yer, oran
uniform vec4 rings[RINGS]; // xy: yerel merkez, z: yaş (sn), w: güç
uniform bool reflects = true;

varying vec2 v_at;

float hash(vec2 at) {
	return fract(sin(dot(at, vec2(127.1, 311.7))) * 4375.85);
}

float noise(vec2 at) {
	vec2 cell = floor(at);
	vec2 blend = fract(at);
	blend = blend * blend * (3.0 - 2.0 * blend);
	return mix(mix(hash(cell), hash(cell + vec2(1.0, 0.0)), blend.x), mix(hash(cell + vec2(0.0, 1.0)), hash(cell + vec2(1.0, 1.0)), blend.x), blend.y);
}

void vertex() {
	v_at = VERTEX;
}

// Kıyıya uzaklık, px; eksi ise karadır.
float shore(vec2 px) {
	float rough = noise(vec2(px.x * 0.11 + seed, 1.0)) * 2.4 + noise(vec2(px.x * 0.45 + seed, 5.0)) * 1.2;
	float side = abs(px.x) / (size.x * 0.5);
	if (is_puddle) {
		float half_height = size.y * 0.5;
		float away = (px.y - top - half_height) / half_height;
		return (1.0 - side * side * side - abs(away) - rough * 0.07) * half_height;
	}
	// Göletin iki ucunda kıyı öne doğru kıvrılıp ekranın altına iner.
	side += (noise(vec2(px.y * 0.13, sign(px.x) * 7.0 + seed)) - 0.5) * 22.0 / size.x + (noise(vec2(px.y * 0.5, seed + 3.0)) - 0.5) * 7.0 / size.x;
	float bend = max(side - 1.0 + 110.0 / size.x, 0.0) / (110.0 / size.x);
	return px.y - top - rough - bend * sqrt(bend) * size.y * 1.05;
}

void fragment() {
	vec2 px = floor(v_at) + 0.5;
	float inside = shore(px);
	if (inside < 0.0) {
		discard;
	}
	vec2 per_px = SCREEN_PIXEL_SIZE / vec2(dFdx(v_at.x), abs(dFdy(v_at.y)));
	float depth = px.y - top;
	float slide = 0.0;
	float crest = 0.0;
	for (int i = 0; i < RINGS; i++) {
		if (rings[i].w > 0.0) {
			vec2 away = (px - rings[i].xy) * vec2(1.0, is_puddle ? 4.5 : 3.2);
			float wave = length(away) - rings[i].z * 26.0;
			float power = rings[i].w * smoothstep(1.1, 0.1, rings[i].z) * smoothstep(4.0, 0.0, abs(wave));
			crest = max(crest, power * step(abs(wave), 1.6));
			slide += sign(away.x) * power * 3.0;
		}
	}
	float roll = sin(px.y * 1.15 - TIME * 1.7) * 0.6 + sin(px.y * 0.47 + TIME * 0.9 + px.x * 0.02) * 0.8;
	slide += floor(roll * waves * (0.35 + depth * 0.035) + 0.5);
	vec3 color = deep.rgb;
	if (reflects) {
		vec2 from = vec2(px.x + slide, -mirror - depth * stretch);
		vec2 uv = SCREEN_UV + (from - v_at) * per_px;
		// Ekranın dışında kalan yansıma suyun kendi rengine karışır.
		float seen = smoothstep(0.0, 0.07, uv.y) * smoothstep(-0.002, 0.004, uv.x) * smoothstep(1.002, 0.996, uv.x);
		vec3 image = textureLod(screen, uv, 0.0).rgb * 0.5;
		image += (textureLod(screen, uv + vec2(per_px.x, 0.0), 0.0).rgb + textureLod(screen, uv - vec2(per_px.x, 0.0), 0.0).rgb) * 0.25;
		color += image * tint.rgb * clarity * seen * (is_puddle ? 1.0 : 1.0 - 0.45 * depth / size.y);
	}
	// Yatay parıltılar: ağır ağır kayar, yer yer söner.
	float row = floor(px.y * 0.5);
	float glint = smoothstep(0.80, 0.93, noise(vec2(px.x * 0.085 + hash(vec2(row, seed)) * 40.0 + TIME * 0.25, row)));
	glint *= smoothstep(0.35, 0.75, noise(vec2(px.x * 0.02 - TIME * 0.12, row * 0.21)));
	color += shine.rgb * (glint * 0.22 + crest * 0.5);
	float edge = is_puddle ? step(inside, 1.0) * step(px.y, top + size.y * 0.5) * 0.45 : step(inside, 1.0) * 0.5 + step(inside, 2.0) * 0.12;
	color += shine.rgb * edge * (0.65 + 0.35 * sin(px.x * 0.15 + TIME * 0.8));
	float fade = is_puddle ? 1.0 : smoothstep(1.0, fade_depth, depth / size.y);
	// Su yüzü ekranın üstünde kaldıysa (tünelden bakış) göletin dibi görünmez.
	float line = SCREEN_UV.y + (top - v_at.y) * per_px.y;
	COLOR = vec4(color, fade * (is_puddle ? 0.9 : smoothstep(-0.02, 0.06, line)));
}
