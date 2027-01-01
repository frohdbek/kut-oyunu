shader_type canvas_item;
render_mode unshaded;
// Ruh geçidi (OT-213): kök kemerin (perde_kemeri.gd) içini dolduran zar. Biçimi kıpırdamaz, yüzeyi dalgalanır.
// Dipte öte yanın soluk yansıması, üstünde ağır dönen ışık kolları, içe çekilen kemer izleri ve tamgalar.
// Ruh geçince değdiği yerden halka halka açılır. Bütün hesap oyunun piksellerindedir.

uniform sampler2D screen : hint_screen_texture, filter_nearest, repeat_disable;
uniform float half_width = 19.0; // Kemerin açıklığı; perde_kemeri.gd ile aynı
uniform float height = 56.0;
uniform float crown = 22.0;
uniform vec4 tint : source_color = vec4(0.4, 0.72, 0.95, 1.0);
uniform sampler2D letters : filter_nearest, repeat_disable; // Tamgalar yan yana, 8x10
uniform float letter_count = 7.0;
uniform float beyond = 1.0; // Bedenin karşısındaki yan: yansıma oradan gelir
uniform vec2 spirit = vec2(999.0); // Ruhun yeri, perdeye göre
uniform float awake = 0.0; // Ruh yakın: 0-1
uniform vec4 rings[4]; // Geçiş yeri (x, y), yaşı (sn; eksi ise yok), gücü
uniform float gone = 0.0; // Düğüm çözüldü: 0-1
uniform float front = 0.0; // 1: zarın öne gelen yarısı; ruhun üstüne düşer, onu yarı örter
uniform float near_side = 1.0; // 1: sol ayak önde, -1: sağ ayak
uniform float near_drop = 4.0; // Kemer çapraz durur: öndeki dibi aşağıda, geridekinin yukarıda; perde_kemeri.gd ile aynı
uniform float far_lift = 5.0;

varying vec2 at;

void vertex() {
	at = VERTEX;
}

float hash(vec2 p) {
	return fract(sin(dot(p, vec2(12.9898, 78.233))) * 43758.5453);
}

// Kemerin biçimi: 0 ortada, 1 kenarda.
float arch(vec2 p) {
	float up = -p.y;
	float straight = height - crown;
	float side = abs(p.x) / half_width;
	return up < straight ? side : length(vec2(side, (up - straight) / crown));
}

float letter(vec2 p, float column) {
	float climb = -p.y - TIME * (4.5 + column) + column * 13.0;
	float slot = floor(climb / 26.0);
	vec2 cell = vec2((p.x - (column * 2.0 - 1.0) * 9.0) * 0.5 + 4.0, 9.0 - mod(climb, 26.0) * 0.5);
	if (cell.x < 0.0 || cell.x >= 8.0 || cell.y < 0.0) {
		return 0.0;
	}
	float which = floor(hash(vec2(slot, column + 1.0)) * letter_count);
	return texture(letters, vec2((which * 8.0 + floor(cell.x) + 0.5) / (letter_count * 8.0), (floor(cell.y) + 0.5) / 10.0)).a;
}

void fragment() {
	vec2 per = vec2(dFdx(SCREEN_UV.x) / dFdx(at.x), dFdy(SCREEN_UV.y) / dFdy(at.y)); // Bir oyun pikselinin ekrandaki payı
	vec2 p = floor(at) + 0.5;
	float edge = arch(p);
	float inside = step(edge, 1.16) * step(p.y, mix(near_drop, -far_lift, clamp(p.x * near_side / half_width * 0.5 + 0.5, 0.0, 1.0))); // Kenarı kemerin köklerinin altına girer
	// Yüzeyin dalgası: içindekileri kaydırır, biçimini değil
	vec2 ripple = vec2(sin(p.y * 0.24 + TIME * 1.7) + 0.6 * sin(p.y * 0.51 - TIME * 2.3 + p.x * 0.2), sin(p.x * 0.33 + TIME * 1.3) * 0.8);
	vec2 to_spirit = p - spirit;
	float near = exp(-dot(to_spirit, to_spirit) / 420.0) * awake;
	ripple += normalize(to_spirit + 0.01) * sin(length(to_spirit) * 0.55 - TIME * 7.0) * 2.6 * near;
	float hole = 0.0;
	float shine = 0.0;
	for (int i = 0; i < 4; i++) {
		float age = rings[i].z;
		if (age < 0.0) {
			continue;
		}
		vec2 away = (p - rings[i].xy) * vec2(1.0, 0.7); // Geçit boyunca uzar, kenarı su gibi oynar
		float bearing = atan(away.y, away.x);
		float far = length(away) + sin(bearing * 3.0 + age * 5.0) * 1.4 + sin(bearing * 5.0 - age * 7.0) * 0.9;
		float fade = max(1.0 - age / 1.5, 0.0) * rings[i].w;
		for (int k = 0; k < 3; k++) { // Halkalar art arda doğar
			float reach = (age - float(k) * 0.24) * 46.0;
			if (reach > 0.0) {
				shine += (1.0 - smoothstep(0.6, 2.4, abs(far - reach))) * fade * (1.0 - float(k) * 0.3);
			}
		}
		ripple += normalize(away + 0.01) * sin(far * 0.5 - age * 13.0) * 4.0 * fade;
		float open = 21.0 * smoothstep(0.0, 0.18, age) * (1.0 - smoothstep(0.4, 1.2, age)) * max(rings[i].w * 2.0 - 1.0, 0.0);
		hole = max(hole, step(far, open));
		shine += (1.0 - smoothstep(0.5, 2.0, abs(far - open))) * step(1.0, open);
	}
	vec2 q = floor(p + ripple) + 0.5;
	// Öte yan: kemerin ardındaki yer, küçülmüş ve soğuk
	vec2 look = vec2(q.x * 1.5 + beyond * 54.0, q.y * 1.12 - 1.0);
	vec3 far_side = texture(screen, clamp(SCREEN_UV + (look - at) * per, vec2(0.002), vec2(0.998))).rgb;
	float gray = dot(far_side, vec3(0.3, 0.59, 0.11));
	vec3 deep = tint.rgb * tint.rgb;
	vec3 color = deep * 0.2 + mix(far_side, gray * tint.rgb * 1.7, 0.6) * (0.85 + awake * 0.35);
	// Derinlik: içe çekilen kemer izleri, ortaya doğru küçülüp söner
	float inner = arch(q + vec2(0.0, -height * 0.06));
	float sink = fract(inner * 2.6 + TIME * 0.16);
	float tunnel = smoothstep(0.82, 0.97, sink) * smoothstep(0.12, 0.5, inner);
	// Ağır dönen ışık kolları
	vec2 c = vec2(q.x / half_width, (q.y + height * 0.5) / (height * 0.5));
	float r = length(c);
	float arm = 0.5 + 0.5 * sin(atan(c.y, c.x) * 3.0 + r * 5.5 - TIME * 0.7);
	float swirl = smoothstep(0.5, 1.0, arm) * smoothstep(0.05, 0.4, r) * (1.0 - smoothstep(0.8, 1.35, r));
	float heart = exp(-r * r * 5.0); // Uçtaki ışık
	float light = swirl * (0.17 + awake * 0.1) + tunnel * 0.2 + heart * (0.16 + awake * 0.3) + near * 0.4;
	// Yüzeyde kırılan ışık
	light += step(0.86, sin(q.y * 0.42 + sin(q.x * 0.3 + TIME) * 1.6 + TIME * 1.1)) * step(0.45, hash(vec2(floor(q.y / 3.0), floor(q.x / 5.0 + TIME * 0.6)))) * 0.13;
	light += smoothstep(0.8, 1.0, edge) * 0.38; // Kemerin dibinde birikir
	light = floor(light * 6.0 + 0.5) / 6.0; // Pikselde az ton
	color += mix(deep, tint.rgb, 0.65) * light * 1.15;
	// Tamgalar yüzeyin gerisinde; çevrelerinde koyu pay
	vec2 l = floor(p + ripple * 0.45) + 0.5;
	float mark = max(letter(l, 0.0), letter(l, 1.0));
	float around = max(max(max(letter(l + vec2(1.0, 0.0), 0.0), letter(l - vec2(1.0, 0.0), 0.0)), max(letter(l + vec2(0.0, 1.0), 0.0), letter(l - vec2(0.0, 1.0), 0.0))),
			max(max(letter(l + vec2(1.0, 0.0), 1.0), letter(l - vec2(1.0, 0.0), 1.0)), max(letter(l + vec2(0.0, 1.0), 1.0), letter(l - vec2(0.0, 1.0), 1.0))));
	float seen = 1.0 - smoothstep(0.75, 0.98, edge);
	seen *= 1.0 - hole;
	color = mix(color, deep * 0.3, around * (1.0 - mark) * 0.9 * seen);
	color = mix(color, mix(tint.rgb, vec3(1.0), 0.5 + awake * 0.3), mark * seen * (0.88 + awake * 0.12));
	color = mix(color, far_side * 1.5 + tint.rgb * 0.12, hole * 0.8); // Açılan yerden öte yan berrak görünür
	color = mix(color, mix(tint.rgb, vec3(1.0), 0.35), min(shine, 1.0) * 0.75);
	float alpha = 0.97;
	// Düğüm çözülünce ortadan kenara açılır
	float melt = gone * 1.5;
	alpha *= step(melt, edge + 0.12 * hash(floor(p / 2.0)) + 0.02) ;
	color += tint.rgb * (1.0 - smoothstep(0.0, 0.16, abs(edge - melt))) * step(0.01, gone);
	if (front > 0.5) {
		alpha *= step(p.x * near_side + sin(p.y * 0.3 + TIME * 1.9) * 1.2, 0.0) * 0.62 * (1.0 - hole);
	}
	COLOR = vec4(color, alpha * inside * COLOR.a);
}
