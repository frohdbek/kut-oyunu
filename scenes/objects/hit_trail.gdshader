shader_type canvas_item;
render_mode unshaded;
// Silahın havada bıraktığı iz. Elips yayını (veya dürtüşü) oyun pikseline oturtarak çizer:
// uç ince ve beyaz, gövde renkli, kuyruk lif lif kopar. İzin dışında ince bir hava çizgisi, ucunda kopan kırıntılar kalır.

uniform vec2 radius = vec2(40.0, 28.0);
uniform vec2 angles = vec2(-1.6, 0.8); // Başlangıç ve bitiş, 0 ileri, eksi yukarı
uniform float head = 1.0; // İzin ulaştığı oran
uniform float tail = 0.0; // Kuyruğun silinen oranı
uniform float thickness = 0.4; // En kalın yerin yarıçapa oranı
uniform int marks = 1;
uniform bool thrust = false;
uniform float heat_left = 1.0; // 1 akkor, 0 soğumuş: hit-stop uzarken hedefi örtmesin
uniform float seed = 0.0;
uniform vec4 color = vec4(0.87, 0.83, 0.73, 0.8);
uniform vec4 core = vec4(1.0, 0.98, 0.92, 1.0);

varying vec2 at;

float hash(float p) {
	return fract(sin(p * 91.7 + seed) * 43758.5453);
}

void vertex() {
	at = VERTEX;
}

// u: kuyruktan uca 0–1, v: keskin kenardan içe 0–1.
vec4 smear(float u, float v) {
	if (u <= 0.0 || u >= 1.0 || v < 0.0 || v > 1.0) {
		return vec4(0.0);
	}
	float strand = hash(floor(v * 14.0));
	if (u < strand * mix(0.2, 0.75, v)) {
		return vec4(0.0);
	}
	float heat = u * (1.0 - v) + 0.12 * strand;
	float fade = floor(u * (1.0 - v * 0.8) * 6.0 + 0.6) / 6.0;
	// Lifler ayrı tonlardadır: iz tek parça boya gibi durmaz.
	fade *= 0.72 + 0.42 * hash(floor(v * 14.0) + 5.0);
	vec4 tone = vec4(color.rgb, color.a * fade * mix(0.35, 1.0, heat_left));
	float hot = mix(0.95, 0.5, heat_left);
	return heat > hot || (v < mix(0.1, 0.24, heat_left) && u > 0.3) ? core : tone;
}

void fragment() {
	vec2 p = floor(at) + 0.5;
	vec4 result = vec4(0.0);
	if (thrust) {
		float u = (p.x / radius.x - tail) / max(head - tail, 0.001);
		float wide = radius.y * thickness * smoothstep(0.0, 0.7, u) * smoothstep(1.0, 0.72, u);
		result = smear(u, abs(p.y) / max(wide, 0.6));
		// Yanlardan akan ince hız çizgileri
		float row = floor(abs(p.y));
		if (result.a == 0.0 && row < radius.y && hash(row + (p.y > 0.0 ? 40.0 : 0.0)) > 0.72
				&& u > hash(row + 7.0) * 0.5 && u < 0.45 + hash(row + 3.0) * 0.35) {
			result = vec4(color.rgb, color.a * 0.45 * (1.0 - tail));
		}
	} else {
		vec2 q = p / radius;
		float middle = (angles.x + angles.y) * 0.5;
		float a = middle + mod(atan(q.y, q.x) - middle + PI, TAU) - PI;
		float u = ((a - angles.x) / (angles.y - angles.x) - tail) / max(head - tail, 0.001);
		float wide = thickness * pow(clamp(u, 0.0, 1.0), 0.7) * smoothstep(1.0, 0.86, u);
		for (int i = 0; i < marks; i++) {
			float depth = 1.0 - float(i) * 0.2 - length(q);
			vec4 mark = smear(u, depth / max(wide, 0.03));
			result = mark.a > result.a ? mark : result;
		}
		if (result.a == 0.0 && u > 0.0 && u < 1.0) {
			float out_by = (length(q) - 1.0) * radius.x;
			// Hava çizgisi: izin az dışında, kesik kesik
			if (out_by > 1.0 && out_by < 2.0 && u > 0.35 && hash(floor(u * 16.0) + 70.0) > 0.3) {
				result = vec4(color.rgb, color.a * 0.5 * u * heat_left);
			}
			// Kırıntılar: ucun gerisinde, içeride
			vec2 cell = floor(p * 0.5);
			if (u > 0.55 && out_by < 0.0 && length(q) > 0.45 && hash(cell.x + cell.y * 37.0) > 0.965) {
				result = vec4(mix(color.rgb, core.rgb, 0.5), color.a * u * mix(0.3, 1.0, heat_left));
			}
		}
	}
	COLOR = result * vec4(1.0, 1.0, 1.0, COLOR.a);
}
