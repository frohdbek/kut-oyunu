// Örtülerin ortak parçaları. Desenler dünya koordinatına, huzmeler ekrana bağlıdır.
uniform sampler2D noise : repeat_enable, filter_linear;
uniform sampler2D air_map : repeat_disable, filter_linear, hint_default_white; // kırmızı: zemine yakınlık, yeşil: göğe açıklık
uniform vec2 air_origin = vec2(0.0);
uniform vec2 air_size = vec2(1.0);
uniform vec2 moon_at = vec2(0.775, 0.215);

const float ASPECT = 1.7778;

varying vec2 world;

void vertex() {
	world = (MODEL_MATRIX * vec4(VERTEX, 0.0, 1.0)).xy;
}

// Koyu geçişlerde basamak görünmesin diye bir renk adımından küçük gürültü.
float grain(vec2 at) {
	return (fract(52.9829189 * fract(dot(at, vec2(0.06711056, 0.00583715)))) - 0.5) / 255.0;
}
