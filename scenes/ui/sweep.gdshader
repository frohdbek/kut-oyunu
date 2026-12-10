shader_type canvas_item;
// Bölge geçidinde eski bölümün son karesini gidiş yönünde siler. Kenar düz değil, savrulan toz gibi
// tırtıklıdır ve sıcak bir toz rengiyle aydınlanır.

uniform float progress : hint_range(0.0, 1.0) = 0.0;
uniform float direction = 1.0; // +1: doğuya gidiliyor, yeni bölüm sağdan açılır
uniform float softness = 0.16;
uniform vec4 dust_color : source_color = vec4(0.78, 0.66, 0.48, 1.0);

float hash(vec2 p) {
	return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5453);
}

float noise(vec2 p) {
	vec2 i = floor(p);
	vec2 f = fract(p);
	vec2 u = f * f * (3.0 - 2.0 * f);
	return mix(mix(hash(i), hash(i + vec2(1.0, 0.0)), u.x),
			mix(hash(i + vec2(0.0, 1.0)), hash(i + vec2(1.0, 1.0)), u.x), u.y);
}

void fragment() {
	vec4 shot = texture(TEXTURE, UV);
	// Öndeki kenardan uzaklık: 0 yeni bölümün açıldığı kenar, 1 öbür uç.
	float lead = direction > 0.0 ? 1.0 - UV.x : UV.x;
	float ragged = noise(vec2(UV.y * 9.0, progress * 3.0)) * 0.6 + noise(UV * vec2(40.0, 24.0)) * 0.4;
	float edge = progress * (1.0 + softness * 2.0) - softness + (ragged - 0.5) * softness;
	float keep = smoothstep(edge - softness * 0.35, edge + softness * 0.35, lead);
	float glow = (1.0 - abs(keep * 2.0 - 1.0)) * 0.55;
	vec3 color = mix(shot.rgb, dust_color.rgb, glow);
	COLOR = vec4(color, keep);
}
