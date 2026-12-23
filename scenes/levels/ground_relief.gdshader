shader_type canvas_item;
// Karoların üstüne binen büyük kabartma (tools/environment/relief.gd). Duvar (BackTiles) ve zemin (Tiles) kullanır.
// Satır numaraları tools/environment/ground_tiles.gd içindeki STRIPS ile aynıdır.

const float TILE = 16.0;
const float PITCH = 18.0; // Godot çalışırken karoları birer piksel payla dizer (use_texture_padding)
const vec2 CORNERS[6] = {vec2(0.0, 0.0), vec2(0.0, 1.0), vec2(1.0, 1.0), vec2(1.0, 0.0), vec2(0.0, 0.0), vec2(1.0, 1.0)};
const vec2 VIEW = vec2(480.0, 270.0);

uniform sampler2D relief : repeat_enable, filter_nearest;
uniform sampler2D deep : repeat_enable, filter_nearest;
uniform bool is_wall = false;
uniform float strength = 1.0;
uniform float bump = 1.6;
uniform float glow = 1.0; // Oyuğun ardındaki pusun parlaklığı
uniform float drift = 0.45; // Oyuğun ardındaki boşluğun kameraya göre kayması

varying vec2 v_world;
varying flat int v_row; // Köşeden hesaplanır: karo sınırındaki piksel komşu satıra kaymasın

void vertex() {
	v_world = (MODEL_MATRIX * vec4(VERTEX, 0.0, 1.0)).xy;
	v_row = int(floor((UV.y / TEXTURE_PIXEL_SIZE.y - CORNERS[VERTEX_ID % 6].y * TILE + 0.5) / PITCH));
}

void fragment() {
	vec2 face = texture(NORMAL_TEXTURE, UV).xy * vec2(2.0, -2.0) - vec2(1.0, -1.0);
	bool covered = is_wall ? (v_row == 7 || v_row == 8) : v_row < 6;
	if (covered) {
		vec2 size = vec2(textureSize(relief, 0));
		vec2 at = (floor(v_world) + 0.5) / size;
		vec3 here = texture(relief, at).rgb;
		vec2 next = 1.0 / size;
		float level = is_wall ? here.r : here.b;
		float right = is_wall ? texture(relief, at + vec2(next.x, 0.0)).r : texture(relief, at + vec2(next.x, 0.0)).b;
		float below = is_wall ? texture(relief, at + vec2(0.0, next.y)).r : texture(relief, at + vec2(0.0, next.y)).b;
		vec2 slope = vec2(level - right, level - below) * bump;
		COLOR.rgb *= max(1.0 + (level - 0.47) * 2.6 * strength, 0.12);
		face = clamp(face * 0.7 + slope, vec2(-0.85), vec2(0.85));
		if (is_wall && v_row == 7 && here.g > 0.5) {
			vec2 middle = v_world - (SCREEN_UV - 0.5) * VIEW;
			COLOR.rgb = texture(deep, (floor(v_world - middle * drift) + 0.5) / vec2(textureSize(deep, 0))).rgb * glow;
			face = vec2(0.0);
		}
	}
	NORMAL = vec3(face, sqrt(max(0.0, 1.0 - dot(face, face))));
}
