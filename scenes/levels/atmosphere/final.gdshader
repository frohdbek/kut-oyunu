shader_type canvas_item;
render_mode unshaded;
// Son geçiş: parlak şeylerin ışıması ve renk ayarı. Işıma, ekran kopyasının küçültülmüş katlarından alınır (10 örnek).

uniform sampler2D screen : hint_screen_texture, repeat_disable, filter_linear_mipmap;
uniform float bloom = 0.8;
uniform float bloom_threshold = 0.35;
uniform float exposure = 1.0;
uniform float contrast = 1.0;
uniform float saturation = 1.1;
uniform vec4 shadow_tint = vec4(0.5, 0.5, 0.5, 1.0);
uniform vec4 light_tint = vec4(0.5, 0.5, 0.5, 1.0);

const vec3 LUMA = vec3(0.299, 0.587, 0.114);

// Küçük katların kareleri görünmesin diye dört çapraz örnek.
vec3 wide(vec2 uv, float lod, vec2 texel) {
	vec2 apart = texel * exp2(lod) * 0.75;
	return (textureLod(screen, uv + apart, lod).rgb + textureLod(screen, uv - apart, lod).rgb
			+ textureLod(screen, uv + vec2(apart.x, -apart.y), lod).rgb
			+ textureLod(screen, uv + vec2(-apart.x, apart.y), lod).rgb) * 0.25;
}

// Yalnızca eşiği aşan parlaklık, rengini koruyarak.
vec3 bright(vec3 color, float threshold) {
	float peak = max(color.r, max(color.g, color.b));
	return color * max(peak - threshold, 0.0) / max(peak, 0.001);
}

void fragment() {
	vec3 color = textureLod(screen, SCREEN_UV, 0.0).rgb;
	vec3 glow = bright(textureLod(screen, SCREEN_UV, 2.0).rgb, bloom_threshold) * 0.35
			+ bright(wide(SCREEN_UV, 3.0, SCREEN_PIXEL_SIZE), bloom_threshold * 0.9) * 0.5
			+ bright(wide(SCREEN_UV, 5.0, SCREEN_PIXEL_SIZE), bloom_threshold * 0.75) * 0.6;
	color = (color + glow * bloom * (1.0 - min(color, vec3(1.0)))) * exposure;

	float luma = dot(color, LUMA);
	color = mix(vec3(luma), color, saturation);
	color = mix(vec3(0.18), color, contrast);
	color *= mix(shadow_tint.rgb, light_tint.rgb, smoothstep(0.02, 0.55, luma)) * 2.0;
	// Parlaklar yanmadan yumuşasın.
	color = color / (1.0 + max(color - 0.8, vec3(0.0)) * 0.5);
	color += (fract(52.9829189 * fract(dot(FRAGCOORD.xy, vec2(0.06711056, 0.00583715)))) - 0.5) / 255.0;
	COLOR = vec4(max(color, vec3(0.0)), 1.0);
}
