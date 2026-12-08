// Kameranın çevresindeki hava: parçacık dünyada kendi yolunu izler, görüş alanından çıkınca öbür yandan girer.
#include "wind.gdshaderinc"
#include "hash.gdshaderinc"

uniform sampler2D open_map : filter_linear, repeat_disable; // r: açık hava, g: kapalı yer, b: zemine yakınlık
uniform vec4 map_area = vec4(0.0, 0.0, 1.0, 1.0); // Haritanın dünyadaki yeri ve boyutu
uniform vec2 drift = vec2(6.0, 4.0); // px/sn
uniform vec2 wander = vec2(10.0, 6.0); // Yolundan sapma, px
uniform float wander_speed = 0.6;
uniform bool indoors = false;
uniform float near_ground = 0.0; // 1 ise yalnızca zemine yakın olanlar görünür

const vec2 VIEW = vec2(560.0, 340.0);

vec2 air_position(float id, vec2 center) {
	vec4 r = hash4(id);
	vec2 at = r.xy * VIEW + drift * TIME * (0.6 + 0.8 * r.z);
	vec2 turn = TIME * wander_speed * (0.7 + 0.6 * r.zw) + r.wz * 6.28;
	at += vec2(sin(turn.x) + 0.4 * sin(turn.x * 2.7), cos(turn.y) + 0.4 * sin(turn.y * 2.1)) * wander;
	return center + mod(at - center, VIEW) - VIEW * 0.5;
}

float air_visible(vec2 world) {
	vec4 place = textureLod(open_map, (world - map_area.xy) / map_area.zw, 0.0);
	float open = smoothstep(0.6, 1.0, indoors ? place.g : place.r);
	return open * mix(1.0, place.b, near_ground);
}
