shader_type canvas_item;
render_mode unshaded;
// Vuruş anının çakışı: darbe yönünde ağzı tırtıklı yarık, önden fırlayan kıymıklar, ağırlaştıkça çapraz kol,
// ışınlar ve halka; arkalarında çabuk sönen hale. Oyun pikseline oturur.

uniform float life = 1.0; // 1 doğar, 0 söner
uniform float reach = 14.0;
uniform float width = 3.0;
uniform float cross_arm = 0.0; // Çapraz kolun uzun kola oranı
uniform float rays = 0.0;
uniform float ring = 0.0; // Halkanın son yarıçapı, uzun kola oranla
uniform float seed = 0.0;
uniform vec2 along = vec2(1.0, 0.0);
uniform vec4 color = vec4(0.8, 0.15, 0.15, 1.0);
uniform vec4 core = vec4(1.0, 0.97, 0.9, 1.0);

varying vec2 at;

float hash(float p) {
	return fract(sin(p * 57.3 + seed) * 43758.5453);
}

void vertex() {
	at = VERTEX;
}

void fragment() {
	vec2 q = floor(at) + 0.5;
	vec2 p = vec2(dot(q, along), dot(q, vec2(-along.y, along.x)));
	float age = 1.0 - life;
	// Önce tam boy parlar, sonra incelip uzayarak kopar.
	float thin = width * life * life;
	float far = reach * (0.75 + 0.35 * sqrt(age));
	float back = p.x < 0.0 ? 0.62 : 1.0;
	// Yarığın ağzı düz değil, yırtık: genişliği boyunca oynar.
	float torn = 0.72 + 0.56 * hash(floor(p.x * 0.5) + (p.y > 0.0 ? 60.0 : 90.0));
	float blade = abs(p.x) / (far * back) + abs(p.y) / max(thin * torn, 0.01);
	if (abs(p.x) < smoothstep(0.35, 1.0, age) * far * 0.8) {
		blade = 2.0;
	}
	if (cross_arm > 0.0) {
		blade = min(blade, abs(p.y) / (far * cross_arm * (1.0 - age * 0.5)) + abs(p.x) / max(thin * 0.8, 0.01));
	}
	vec4 result = vec4(0.0);
	float r = length(p);
	// Hale: çakış anında geniş, dört basamakta söner
	float halo = (1.0 - length(p * vec2(0.8, 1.2)) / (reach * 1.05)) * life * life * life;
	if (halo > 0.0) {
		result = vec4(mix(color.rgb, core.rgb, 0.25), halo * halo * 0.75);
	}
	// Kıymıklar: vuruşun öne savurduğu ince parçalar
	for (int i = 0; i < 6; i++) {
		float key = float(i);
		float turn = (hash(key + 31.0) - 0.5) * 1.9;
		vec2 way = vec2(cos(turn), sin(turn));
		float run = dot(p, way);
		float side = abs(dot(p, vec2(-way.y, way.x)));
		float lead = reach * (0.45 + (0.55 + hash(key + 47.0) * 0.75) * sqrt(age));
		float tail_length = reach * (0.18 + 0.34 * hash(key + 53.0)) * life;
		if (run < lead && run > lead - tail_length && side < 0.25 + 0.6 * life * (run - lead + tail_length) / max(tail_length, 0.01)) {
			result = vec4(mix(color.rgb, core.rgb, smoothstep(0.35, 0.95, life)), 1.0);
		}
	}
	if (rays > 0.0) {
		float slot = (atan(p.y, p.x) / TAU + 0.5) * rays;
		float id = floor(slot);
		float off = abs(fract(slot) - 0.2 - hash(id) * 0.6) * TAU / rays * r;
		float start = far * (0.25 + age * (0.5 + hash(id + 9.0) * 0.5));
		if (off < 0.75 && r > start && r < start + far * 0.4 * life * (0.5 + hash(id + 3.0))) {
			result = vec4(mix(color.rgb, core.rgb, life * 0.7), 1.0);
		}
	}
	if (ring > 0.0) {
		float edge = far * ring * (1.0 - pow(life, 3.0));
		// Kesik kesik, çabuk incelen halka
		float broken = hash(floor(atan(p.y, p.x) * 4.0) + 20.0);
		if (abs(r - edge) < 0.5 + 1.6 * life * life && broken > 0.35 * age + 0.1) {
			result = vec4(mix(color.rgb, core.rgb, life), life * life);
		}
	}
	if (blade < 1.0) {
		float hot = 0.4 + 0.4 * life;
		result = blade < hot ? core : blade < mix(hot, 1.0, 0.55) ? vec4(mix(color.rgb, core.rgb, 0.5), 1.0) : vec4(color.rgb, 1.0);
	}
	COLOR = result * vec4(1.0, 1.0, 1.0, COLOR.a);
}
