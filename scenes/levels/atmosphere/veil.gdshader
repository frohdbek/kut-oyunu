shader_type canvas_item;
render_mode blend_premul_alpha;
// Ay huzmeleri, alçak sis, uçuşan köz ve toz. Biri karakterlerin arkasında, soluğu önlerinde durur.

#include "air.gdshaderinc"

uniform bool in_front = false;
uniform vec4 shaft_color : source_color = vec4(0.5, 0.65, 1.0, 1.0);
uniform float shaft_behind = 0.2;
uniform float shaft_front = 0.05;
uniform float shaft_reach = 1.2;
uniform float shaft_spread = 1.0;
uniform vec4 mist_color : source_color = vec4(0.3, 0.36, 0.5, 1.0);
uniform float mist_behind = 0.3;
uniform float mist_front = 0.1;
uniform float mist_drift = 5.0;
uniform vec4 mote_color : source_color = vec4(1.0, 0.45, 0.15, 1.0);
uniform float mote_amount = 0.0;
uniform float mote_rise = 9.0;
uniform float vignette = 0.5;
uniform float back_shade = 0.15;

const float MOTE_CELL = 46.0;

// Her hücrede en çok bir tane; hücreler yükselir, tane içinde salınır.
float motes(vec2 at) {
	at.y += TIME * mote_rise;
	vec2 cell = floor(at / MOTE_CELL);
	vec3 random = fract(sin(vec3(dot(cell, vec2(127.1, 311.7)), dot(cell, vec2(269.5, 183.3)), dot(cell, vec2(419.2, 371.9)))) * 43758.5453);
	if (random.z > mote_amount) {
		return 0.0;
	}
	vec2 center = 0.2 + 0.6 * random.xy + 0.14 * vec2(sin(TIME * (0.6 + random.x) + random.y * 6.3), cos(TIME * 0.7 + random.x * 6.3));
	float away = length(at - (cell + center) * MOTE_CELL);
	float pulse = 0.55 + 0.45 * sin(TIME * (1.5 + 2.0 * random.y) + random.x * 6.3);
	return (smoothstep(1.1, 0.3, away) + 0.22 * exp(-away * 0.55)) * pulse;
}

void fragment() {
	vec2 air = texture(air_map, (world - air_origin) / air_size).rg;
	vec3 light = vec3(0.0);

	float strength = (in_front ? shaft_front : shaft_behind) * air.g;
	if (strength > 0.001) {
		vec2 ray = (SCREEN_UV - moon_at) * vec2(ASPECT, 1.0);
		float angle = atan(ray.x, ray.y);
		// Yürüdükçe huzmeler yavaşça değişir.
		float walk = (world.x - SCREEN_UV.x * 480.0) * 0.00012;
		float beams = smoothstep(0.50, 0.78, texture(noise, vec2(angle * 0.42 + walk, TIME * 0.0035)).r) * 0.75
				+ smoothstep(0.52, 0.80, texture(noise, vec2(angle * 1.1 - walk * 1.7, 0.4 - TIME * 0.005)).r) * 0.45;
		float away = length(ray);
		beams *= smoothstep(shaft_reach, shaft_reach * 0.15, away) * smoothstep(0.02, 0.16, away);
		beams *= smoothstep(shaft_spread, shaft_spread * 0.3, abs(angle));
		float dust = texture(noise, world * vec2(0.0035, 0.0050) + vec2(TIME * 0.008, TIME * 0.004)).r;
		light += shaft_color.rgb * beams * strength * (0.45 + 1.1 * dust);
	}

	float mist = air.r * air.r * (in_front ? mist_front : mist_behind);
	if (mist > 0.001) {
		vec2 drift = vec2(world.x - TIME * mist_drift, world.y);
		float cloud = texture(noise, drift * vec2(0.0022, 0.0060)).r * 0.65
				+ texture(noise, drift * vec2(0.0058, 0.0130) + vec2(TIME * 0.011, 0.5)).r * 0.35;
		light += mist_color.rgb * mist * smoothstep(0.25, 0.8, cloud);
	}

	// Arkadaki duvar ve ağaçlar koyulaşır, karakterler öne çıkar. Açık gökte ay ve yıldızlar parlak kalır.
	float shade = back_shade * mix(1.0, smoothstep(0.3, 0.6, SCREEN_UV.y), air.g);
	if (in_front) {
		if (mote_amount > 0.0 && air.r + air.g > 0.02) {
			light += mote_color.rgb * motes(world);
		}
		vec2 edge = SCREEN_UV - 0.5;
		shade = clamp(dot(edge, edge) * vignette, 0.0, 1.0);
	}
	COLOR = vec4(light + grain(FRAGCOORD.xy), shade);
}
