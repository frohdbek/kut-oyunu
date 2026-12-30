shader_type canvas_item;
// Bütün karakterlerin tek boyası: kenar ışığı, vuruş parlaması, durum rengi, tehlike çevresi ve dağılma.
// Işık ve normal map olduğu gibi çalışır. Komşu kareye taşmamak için REGION_RECT dışı boş sayılır.

global uniform vec4 rim_color : source_color;
global uniform float rim_strength;

uniform vec4 body = vec4(1.0); // Çarpan renk (1'i aşabilir) ve saydamlık
uniform vec4 flash = vec4(1.0, 1.0, 1.0, 0.0); // a: ne kadarı düz silüet
uniform vec4 edge = vec4(1.0, 0.2, 0.1, 0.0); // Dört yandan parlayan çevre çizgisi
uniform vec4 opening = vec4(1.0, 0.8, 0.25, 0.0); // Vurulmaya açık dev: iki koyu çizgi arasında kalın, atan kenar (KaraKusVisual)
uniform vec4 outline = vec4(0.6, 0.8, 0.95, 0.0); // Çizimin hemen dışındaki ince soğuk kenar: zeminle aynı renkteki yaratık seçilsin (Yek)
uniform vec4 frame = vec4(0.0); // Dört yandan kırpılan karede çizimin tam yeri ve boyu (px); boşsa kare kırpılmamıştır
uniform float dissolve = 0.0;
uniform float grain_from = 0.0; // Dağılma deseninin başladığı sütun: animasyonun en soldaki çizimi (SpriteVisual)
uniform vec3 dissolve_color = vec3(1.0, 0.45, 0.2);
uniform vec3 gain = vec3(1.0); // Karanlık bölümde parlayanlar sönmesin diye ortam ışığının tersi
uniform vec2 rim_side = vec2(0.55, 1.0); // Işığın yandan ve üstten payı; sağdan gelir
uniform float kut = 0.0; // Kutuyla birleşen alp: gök rengi, ışıltılı (PlayerVisual.unity)
uniform vec3 kut_color = vec3(0.55, 0.85, 1.0);
uniform float scar = 0.0; // Alp'in yaraları (Tutanlar.scar): solgun ten, yüzde yarık, saçta ak, giyside yırtık, silahta çentik
uniform float ember = -1.0; // Ulu Arçura'nın göğsündeki kor yarık: 0 kapalı, 1 ağzına kadar açık; eksiyse yoktur (KorYarik)
uniform vec3 ember_gain = vec3(1.0);
uniform float melt = 0.0; // Yere akan beden: yassılır, her sütunu kendi hızıyla aşağı kayar; zeminin altı görünmez (AlbastiVisual)
uniform float fade = 0.0; // Sönen beden: renk soğuyup kararır
uniform float foot_shade = 0.22; // Ayağa inen koyuluk: karakter yere otursun

varying flat float mirror;
varying vec2 place; // Tam karenin içindeki yer, px

#define SOLID(shift) (texture(TEXTURE, spot + (shift) * TEXTURE_PIXEL_SIZE).a * inside(spot + (shift) * TEXTURE_PIXEL_SIZE, REGION_RECT))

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

#define RAW(shift) texture(TEXTURE, spot + (shift) * TEXTURE_PIXEL_SIZE).rgb

bool is_ink(vec3 t, vec3 ink) {
	return all(lessThan(abs(t - ink), vec3(0.012)));
}

bool is_skin(vec3 t) { // #e6e1e4 #bdb7c3 #878294 #4d4853
	return is_ink(t, vec3(0.902, 0.882, 0.894)) || is_ink(t, vec3(0.741, 0.718, 0.765)) || is_ink(t, vec3(0.529, 0.510, 0.580)) || is_ink(t, vec3(0.302, 0.282, 0.325));
}

bool is_eye_paint(vec3 t) { // #8f2229
	return is_ink(t, vec3(0.561, 0.133, 0.161));
}

bool is_steel(vec3 t) { // #666f88 #a9b3c4 #eef3f5
	return is_ink(t, vec3(0.400, 0.435, 0.533)) || is_ink(t, vec3(0.663, 0.702, 0.769)) || is_ink(t, vec3(0.933, 0.953, 0.961));
}

void vertex() {
	mirror = MODEL_MATRIX[0][0] < 0.0 ? -1.0 : 1.0;
	place = VERTEX - frame.xy;
}

void fragment() {
	vec4 c = COLOR;
	vec2 spot = UV; // Çizimde bakılan yer
	if (melt > 0.0) {
		float col = floor(place.x);
		float slow = noise(vec2(col / 19.0, 3.0)) * 0.8 + noise(vec2(col / 6.0, 8.0)) * 0.2;
		float high = max(-frame.y - floor(place.y), 0.0); // Ayaktan yukarı; gövde hem yassılır hem akar
		spot.y -= floor(high * melt * 1.7 + max(melt * 1.5 - slow * 0.5, 0.0) * 80.0) * TEXTURE_PIXEL_SIZE.y;
		c = texture(TEXTURE, spot) * inside(spot, REGION_RECT);
	}
	vec2 whole = frame.z > 0.0 ? frame.zw : REGION_RECT.zw / TEXTURE_PIXEL_SIZE;
	vec2 cell = frame.z > 0.0 ? place / whole : (UV - REGION_RECT.xy) / REGION_RECT.zw;
	float up = SOLID(vec2(0.0, -1.0));
	float ahead = SOLID(vec2(mirror, 0.0));

	if (scar > 0.0 && c.a > 0.5) {
		vec3 t = RAW(vec2(0.0));
		vec2 px = floor(place);
		if (is_ink(t, vec3(0.392, 0.435, 0.569)) || is_ink(t, vec3(0.306, 0.278, 0.357))) { // Saçın ışık alan telleri ağarır
			c.rgb = mix(c.rgb, vec3(0.86, 0.87, 0.9), clamp(scar * 1.5, 0.0, 0.95));
		} else if (is_ink(t, vec3(0.216, 0.192, 0.259))) {
			c.rgb = mix(c.rgb, vec3(0.58, 0.58, 0.63), smoothstep(0.4, 1.0, scar) * 0.75);
		} else if (is_skin(t)) {
			c.rgb = mix(c.rgb, c.rgb * vec3(0.74, 0.8, 0.8), scar);
			// Gözün boyasından çeneye inen yarık; ağırlaştıkça uzar.
			for (float i = 1.0; i <= 2.0 + floor(scar * 3.0); i += 1.0) {
				vec2 above = vec2(0.0, -i);
				if (!is_eye_paint(RAW(above))) {
					continue;
				}
				bool first = is_eye_paint(RAW(above + vec2(1.0, 0.0))) && !is_eye_paint(RAW(above + vec2(2.0, 0.0)));
				if (first) {
					c.rgb = vec3(0.14, 0.02, 0.05);
				}
			}
		} else if (is_steel(t)) {
			float edge_near = SOLID(vec2(0.0, -2.0)) * SOLID(vec2(0.0, 2.0)) * SOLID(vec2(2.0, 0.0)) * SOLID(vec2(-2.0, 0.0));
			float nick = hash(floor(px / 2.0) + 3.0);
			if (nick < scar * 0.34) {
				c.rgb = vec3(0.09, 0.09, 0.13);
			} else if (edge_near < 0.5 && nick < scar * 0.55) {
				c.rgb *= vec3(0.72, 0.6, 0.55); // Pas
			}
		} else if (cell.y > 0.42 && max(max(t.r, t.g), t.b) > 0.2 && !is_eye_paint(t)) { // Giysi: delik, altında ten ve kan
			float hole = noise(px / vec2(2.1, 3.4) + 11.0);
			float cut = 0.12 + scar * 0.24;
			if (hole < cut) {
				c.rgb = hole < cut * 0.62 ? mix(vec3(0.5, 0.47, 0.52), vec3(0.42, 0.07, 0.09), step(0.55, hash(px))) : vec3(0.05, 0.03, 0.05);
			}
		} else if (scar > 0.3 && cell.y > 0.55 && SOLID(vec2(0.0, 1.0)) < 0.5 && hash(px * vec2(1.0, 0.0) + 5.0) < scar * 0.4) {
			c.a = 0.0; // Eteğin ucu lime lime
		}
	}
	c.rgb *= body.rgb * (1.0 - foot_shade * smoothstep(0.62, 0.97, cell.y));
	// Çizimin koyu dış çizgisi ışığı tutsun diye ikinci piksel de azıcık aydınlanır.
	float rim = (1.0 - up) * rim_side.y + (1.0 - ahead) * rim_side.x;
	rim += (1.0 - SOLID(vec2(0.0, -2.0))) * up * rim_side.y * 0.45;
	c.rgb += rim_color.rgb * rim * rim_strength * mix(1.0, 0.35, smoothstep(0.5, 1.0, cell.y));

	if (fade > 0.0) {
		float grey = dot(c.rgb, vec3(0.3, 0.5, 0.2));
		c.rgb = mix(c.rgb, vec3(grey) * vec3(0.3, 0.36, 0.42), fade * 0.92);
	}
	if (ember >= 0.0 && c.a > 0.5) {
		vec3 t = RAW(vec2(0.0)); // İçten dışa beş katman: #ffd071 #ff9a3d #d2461d #8c2413 #6d1711 (ulu_arcura.gd CRACK)
		float layer = is_ink(t, vec3(1.0, 0.816, 0.443)) ? 0.0 : is_ink(t, vec3(1.0, 0.604, 0.239)) ? 1.0 : is_ink(t, vec3(0.824, 0.275, 0.114)) ? 2.0
				: is_ink(t, vec3(0.549, 0.141, 0.075)) ? 3.0 : is_ink(t, vec3(0.427, 0.090, 0.067)) ? 4.0 : -1.0;
		if (layer >= 0.0) {
			float wide = ember * 5.0;
			float heat = clamp((wide - layer) / max(wide, 1.0), 0.0, 1.0);
			vec3 glow = heat > 0.9 ? mix(vec3(1.0, 0.5, 0.15), vec3(1.0, 0.78, 0.38), ember) : heat > 0.7 ? vec3(0.95, 0.4, 0.1) : heat > 0.45 ? vec3(0.72, 0.17, 0.06) : heat > 0.2 ? vec3(0.4, 0.07, 0.04) : vec3(0.2, 0.04, 0.03);
			bool burns = layer < wide;
			c.rgb = burns ? glow * min(mix(vec3(1.0), ember_gain, 0.5), vec3(1.9)) * body.rgb : layer < 0.5 ? vec3(0.05, 0.03, 0.03) : mod(layer, 2.0) < 0.5 ? vec3(0.17, 0.13, 0.11) * body.rgb : vec3(0.27, 0.21, 0.165) * body.rgb;
		}
	}
	if (kut > 0.0) {
		float light = dot(c.rgb, vec3(0.35, 0.45, 0.2));
		float row = floor(cell.y * whole.y);
		float wave = 0.5 + 0.5 * sin(row * 0.42 + TIME * 6.0);
		vec3 spirit = mix(kut_color * vec3(0.06, 0.12, 0.34), mix(kut_color, vec3(1.0), 0.3), smoothstep(0.03, 0.75, light));
		spirit += kut_color * 0.16 * wave;
		float rimmed = up * ahead * SOLID(vec2(0.0, 1.0)) * SOLID(vec2(-mirror, 0.0));
		spirit = mix(kut_color * 1.15, spirit, rimmed);
		c.rgb = mix(c.rgb, spirit * gain, kut * 0.92);
		// Çizginin dışında soluk hale
		float near = max(max(up, ahead), max(SOLID(vec2(0.0, 1.0)), SOLID(vec2(-mirror, 0.0))));
		if (c.a < 0.1 && near > 0.5) {
			c = vec4(kut_color * gain, kut * (0.35 + 0.3 * wave));
		}
	}
	if (outline.a > 0.0 && c.a < 0.1) {
		float near = max(max(up, ahead), max(SOLID(vec2(0.0, 1.0)), SOLID(vec2(-mirror, 0.0))));
		c = near > 0.5 ? vec4(outline.rgb * gain, outline.a) : c;
	}
	if (edge.a > 0.0) {
		float around = up * ahead * SOLID(vec2(0.0, 1.0)) * SOLID(vec2(-mirror, 0.0));
		c.rgb = mix(c.rgb, edge.rgb * gain, (1.0 - around) * edge.a);
	}
	if (opening.a > 0.0) {
		// Koyu çizgiler altını hem aydınlık gökten hem altın kanattan ayırır.
		float one = up * ahead * SOLID(vec2(0.0, 1.0)) * SOLID(vec2(-mirror, 0.0));
		float two = one * SOLID(vec2(0.0, 2.0)) * SOLID(vec2(0.0, -2.0)) * SOLID(vec2(2.0, 0.0)) * SOLID(vec2(-2.0, 0.0));
		float three = two * SOLID(vec2(0.0, 3.0)) * SOLID(vec2(0.0, -3.0)) * SOLID(vec2(3.0, 0.0)) * SOLID(vec2(-3.0, 0.0));
		three *= SOLID(vec2(0.0, 4.0)) * SOLID(vec2(0.0, -4.0)) * SOLID(vec2(4.0, 0.0)) * SOLID(vec2(-4.0, 0.0));
		float near = max(max(up, ahead), max(SOLID(vec2(0.0, 1.0)), SOLID(vec2(-mirror, 0.0))));
		vec3 dark = vec3(0.05, 0.02, 0.03);
		float drawn = smoothstep(0.0, 0.5, opening.a); // Altın atarken koyu çizgiler durur
		if (c.a < 0.1) {
			c = near > 0.5 ? vec4(dark, drawn) : c;
		} else {
			c.rgb = mix(c.rgb, dark, (1.0 - three) * drawn);
			c.rgb = mix(c.rgb, opening.rgb * gain, (1.0 - two) * opening.a);
		}
	}
	if (dissolve > 0.0) {
		vec2 texel = floor(cell * whole) - vec2(grain_from, 0.0);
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
