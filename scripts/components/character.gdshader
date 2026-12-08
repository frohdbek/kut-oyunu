shader_type canvas_item;
// Bütün karakterlerin tek boyası: kenar ışığı, vuruş parlaması, durum rengi, tehlike çevresi ve dağılma.
// Işık ve normal map olduğu gibi çalışır. Komşu kareye taşmamak için REGION_RECT dışı boş sayılır.

global uniform vec4 rim_color : source_color;
global uniform float rim_strength;

uniform vec4 body = vec4(1.0); // Çarpan renk (1'i aşabilir) ve saydamlık
uniform vec4 flash = vec4(1.0, 1.0, 1.0, 0.0); // a: ne kadarı düz silüet
uniform vec4 edge = vec4(1.0, 0.2, 0.1, 0.0); // Dört yandan parlayan çevre çizgisi
uniform float dissolve = 0.0;
uniform vec3 dissolve_color = vec3(1.0, 0.45, 0.2);
uniform vec3 gain = vec3(1.0); // Karanlık bölümde parlayanlar sönmesin diye ortam ışığının tersi
uniform vec2 rim_side = vec2(0.55, 1.0); // Işığın yandan ve üstten payı; sağdan gelir
uniform float foot_shade = 0.22; // Ayağa inen koyuluk: karakter yere otursun

varying flat float mirror;

#define SOLID(shift) (texture(TEXTURE, UV + (shift) * TEXTURE_PIXEL_SIZE).a * inside(UV + (shift) * TEXTURE_PIXEL_SIZE, REGION_RECT))

float inside(vec2 uv, vec4 region) {
	vec2 low = step(region.xy, uv);
	vec2 high = step(uv, region.xy + region.zw);
	return low.x * low.y * high.x * high.y;
}

float hash(vec2 p) {
	return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5453);
}

float noise(vec2 p) {
	vec2 i = floor(p);
	vec2 f = fract(p);
	return mix(mix(hash(i), hash(i + vec2(1.0, 0.0)), f.x),
			mix(hash(i + vec2(0.0, 1.0)), hash(i + vec2(1.0, 1.0)), f.x), f.y);
}

void vertex() {
	mirror = MODEL_MATRIX[0][0] < 0.0 ? -1.0 : 1.0;
}

void fragment() {
	vec4 c = COLOR;
	vec2 cell = (UV - REGION_RECT.xy) / REGION_RECT.zw;
	float up = SOLID(vec2(0.0, -1.0));
	float ahead = SOLID(vec2(mirror, 0.0));

	c.rgb *= body.rgb * (1.0 - foot_shade * smoothstep(0.62, 0.97, cell.y));
	// Çizimin koyu dış çizgisi ışığı tutsun diye ikinci piksel de azıcık aydınlanır.
	float rim = (1.0 - up) * rim_side.y + (1.0 - ahead) * rim_side.x;
	rim += (1.0 - SOLID(vec2(0.0, -2.0))) * up * rim_side.y * 0.45;
	c.rgb += rim_color.rgb * rim * rim_strength * mix(1.0, 0.35, smoothstep(0.5, 1.0, cell.y));

	if (edge.a > 0.0) {
		float around = up * ahead * SOLID(vec2(0.0, 1.0)) * SOLID(vec2(-mirror, 0.0));
		c.rgb = mix(c.rgb, edge.rgb * gain, (1.0 - around) * edge.a);
	}
	if (dissolve > 0.0) {
		vec2 texel = floor(cell * REGION_RECT.zw / TEXTURE_PIXEL_SIZE);
		float grain = smoothstep(0.15, 0.85, noise(texel / 7.0) * 0.75 + noise(texel / 3.0 + 17.0) * 0.25);
		// Ayaktan başa doğru, parça parça çözülür.
		float order = grain * 0.55 + clamp((0.95 - cell.y) / 0.62, 0.0, 1.0) * 0.45;
		float front = dissolve * 1.16 - 0.16;
		c.rgb *= 1.0 - 0.7 * smoothstep(0.0, 0.3, dissolve);
		float glow = 1.0 - smoothstep(0.0, 0.15, order - front);
		c.rgb = mix(c.rgb, mix(dissolve_color, vec3(1.0, 0.95, 0.85), glow * glow * 0.6) * gain, glow);
		c.a *= step(front, order);
	}
	c.rgb = mix(c.rgb, flash.rgb * gain, flash.a);
	c.a *= body.a;
	COLOR = c;
}
