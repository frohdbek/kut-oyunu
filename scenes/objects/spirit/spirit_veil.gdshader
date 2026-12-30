shader_type canvas_item;
render_mode unshaded;
// Ruh perdesi (OT-212): dalgalanan ışıktan zar. İçinde yukarı akan ışık ve tamgalar; ruha doğru şişer,
// ruh geçince değdiği yerden halka halka açılır. Bütün hesap oyunun piksellerindedir.

uniform vec2 size = vec2(10.0, 64.0);
uniform vec4 tint : source_color = vec4(0.4, 0.72, 0.95, 1.0);
uniform sampler2D letters : filter_nearest, repeat_disable; // Tamgalar yan yana, 8x10
uniform float letter_count = 7.0;
uniform vec2 spirit = vec2(999.0); // Ruhun yeri, perdeye göre
uniform float awake = 0.0; // Ruh yakın: 0-1
uniform vec3 rings[4]; // Geçiş yeri (y), yaşı (sn; eksi ise yok), gücü
uniform float gone = 0.0; // Düğüm çözüldü: 0-1

varying vec2 at;

void vertex() {
	at = VERTEX;
}

float hash(vec2 p) {
	return fract(sin(dot(p, vec2(12.9898, 78.233))) * 43758.5453);
}

void fragment() {
	vec2 p = floor(at) + 0.5;
	float up = -p.y; // Yerden yükseklik
	float ends = smoothstep(0.0, 9.0, up) * smoothstep(0.0, 9.0, size.y - up); // İki ucu yere ve tavana bağlıdır
	// Zarın dalgası; ruh yaklaşınca hızlanmaz, derinleşir ve ona doğru şişer
	float wave = sin(up * 0.11 + TIME * 1.9) * 1.7 + sin(up * 0.23 - TIME * 2.7) * 1.0;
	float near = exp(-pow((p.y - spirit.y) / 15.0, 2.0)) * awake;
	float shift = wave * (1.0 + awake * 0.6) * ends + near * clamp(spirit.x * 0.35, -9.0, 9.0) * ends;
	float hole = 0.0;
	float shine = 0.0;
	for (int i = 0; i < 4; i++) {
		float age = rings[i].y;
		if (age < 0.0) {
			continue;
		}
		vec2 away = vec2(p.x * 1.5, p.y - rings[i].x);
		float far = length(away);
		float fade = max(1.0 - age / 1.5, 0.0) * rings[i].z;
		for (int k = 0; k < 3; k++) { // Halkalar art arda doğar
			float reach = (age - float(k) * 0.17) * 62.0;
			if (reach > 0.0) {
				shine += (1.0 - smoothstep(0.0, 2.2, abs(far - reach))) * fade * (1.0 - float(k) * 0.22);
			}
		}
		shift += sin(far * 0.42 - age * 13.0) * 3.4 * fade * ends * exp(-far * 0.02);
		float open = 17.0 * smoothstep(0.0, 0.16, age) * (1.0 - smoothstep(0.35, 1.15, age)) * rings[i].z;
		hole = max(hole, 1.0 - smoothstep(open - 3.0, open, abs(p.y - rings[i].x)) * 1.0);
		hole *= step(0.5, open);
	}
	float wide = size.x * 0.5 + 3.0 + sin(up * 0.31 + TIME * 1.3) * 0.8 + near * 2.0 + (1.0 - ends) * 3.0;
	wide *= 1.0 - smoothstep(0.0, 1.0, gone * 1.5 - (1.0 - abs(up / size.y - 0.5) * 2.0) * 0.5); // Ortasından uçlarına çözülür
	float x = p.x - floor(shift + 0.5);
	float inside = step(abs(x), wide) * step(up, size.y);
	float edge = step(wide - 1.6, abs(x)) * inside;
	// Akan ışık: her sütun kendi hızında, yukarı
	float lane = floor(x);
	float pace = 13.0 + hash(vec2(lane, 3.0)) * 20.0;
	float strand = fract((up - TIME * pace) / 27.0 + hash(vec2(lane, 9.0)));
	float flow = smoothstep(0.55, 1.0, strand) * (0.4 + 0.6 * hash(vec2(lane, 5.0)));
	// Tamgalar: tek sıra, yavaşça yükselir; yaklaşan ruha parlar
	float climb = up - TIME * 8.0;
	float slot = floor(climb / 17.0);
	vec2 cell = vec2(x + 4.0, 9.0 - mod(climb, 17.0));
	float mark = 0.0;
	if (cell.x >= 0.0 && cell.x < 8.0 && cell.y >= 0.0) {
		float which = floor(hash(vec2(slot, 1.0)) * letter_count);
		mark = texture(letters, vec2((which * 8.0 + floor(cell.x) + 0.5) / (letter_count * 8.0), (floor(cell.y) + 0.5) / 10.0)).a;
	}
	float body = (0.42 + flow * 0.4 + edge * 0.45) * (1.0 - hole * 0.85);
	float letter = mark * inside * (0.6 + near * 0.4 + awake * 0.2) * (1.0 - hole);
	float halo = exp(-max(abs(x) - wide, 0.0) / 5.0) * (1.0 - inside) * step(up, size.y + 4.0) * (0.1 + awake * 0.12 + near * 0.14) * step(0.01, wide);
	float strength = max(max(body * inside * (0.8 + awake * 0.35 + near * 0.4), letter), max(halo, min(shine, 1.0) * 0.9));
	float heat = max(max(letter, min(shine, 1.0)), (edge * 0.45 + flow * 0.4 + near * 0.3) * inside);
	heat = floor(heat * 5.0 + 0.5) / 5.0; // Pikselde az ton
	vec3 deep = tint.rgb * tint.rgb * 0.95; // Zarın gövdesi doygun, yalnızca harf ve kenar ışır
	vec3 light = mix(deep, mix(tint.rgb, vec3(1.0), 0.45), heat) * (1.0 + 0.25 * heat);
	COLOR = vec4(light, clamp(strength, 0.0, 1.0) * (1.0 - smoothstep(0.7, 1.0, gone)) * COLOR.a);
}
