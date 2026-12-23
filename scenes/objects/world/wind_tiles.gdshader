shader_type canvas_item;
// Ot, sarkan kök ve zemin püskülleri. Pikseller tam piksel kayar; karo iki yana genişler ki eğilen ot sınırda kesilmesin.
// Satır numaraları tools/environment/ground_tiles.gd içindeki STRIPS ile aynıdır.
#include "wind.gdshaderinc"

const float TILE = 16.0;
const float PITCH = 18.0; // Godot çalışırken karoları birer piksel payla dizer (use_texture_padding)
const float SPREAD = 6.0;
const int WALKERS = 6;
const vec2 CORNERS[6] = {vec2(0.0, 0.0), vec2(0.0, 1.0), vec2(1.0, 1.0), vec2(1.0, 0.0), vec2(0.0, 0.0), vec2(1.0, 1.0)};

uniform float grass_bend = 3.2;
uniform float weed_bend = 5.2;
uniform float root_bend = 2.6;
uniform float lip_bend = 1.7;
uniform float bank_bend = 2.0;
uniform float still_y = 100000.0; // Bundan aşağısı yeraltıdır, rüzgâr zor iner
uniform bool has_fern = false; // Ormanda son ot karosu eğreltidir; obada kemiktir, kıpırdamaz
uniform vec4 walkers[WALKERS]; // xy: ayak, z: yarıçap, w: yatay hız oranı (-1..1)
uniform float walker_bend = 6.5;

varying flat vec2 v_cell;
varying flat int v_kind; // 0 durgun, 1 kısa ot, 2 uzun ot, 3 sarkan, 4 püskül, 5 sırt
varying vec2 v_px;
varying vec2 v_world;
varying vec4 v_color;

void vertex() {
	vec2 corner = CORNERS[VERTEX_ID % 6];
	v_cell = floor(UV / TEXTURE_PIXEL_SIZE - corner * TILE + 0.5);
	vec2 tile = floor(v_cell / PITCH);
	int row = int(tile.y);
	v_kind = 0;
	if (row == 10) {
		v_kind = 1;
	} else if (row == 11 && (tile.x < 5.0 || (has_fern && tile.x == 7.0))) {
		v_kind = 2;
	} else if (row == 13 && tile.x < 3.0) {
		v_kind = 3;
	} else if (row == 15) {
		v_kind = 4;
	} else if (row == 19) {
		v_kind = 5;
	}
	float side = v_kind >= 1 && v_kind <= 3 ? (corner.x * 2.0 - 1.0) * SPREAD : 0.0;
	VERTEX.x += side;
	v_px = corner * TILE + vec2(side, 0.0);
	v_world = (MODEL_MATRIX * vec4(VERTEX, 0.0, 1.0)).xy;
	v_color = COLOR;
}

void fragment() {
	vec2 px = floor(v_px);
	vec2 world = floor(v_world);
	if (v_kind > 0) {
		float up = (15.5 - px.y) / TILE;
		float down = (px.y + 0.5) / TILE;
		float wind = sway(world, world.x * 0.21) * (world.y > still_y ? 0.35 : 1.0);
		float shift = 0.0;
		if (v_kind <= 2) {
			// Kısa ot karonun yalnızca altını kaplar; ucu 4 piksel yukarıdadır.
			float tall = v_kind == 1 ? min(up * 3.2, 1.0) : up;
			shift = wind * (v_kind == 1 ? grass_bend : weed_bend) * tall * sqrt(tall);
			float root = world.y + 15.0 - px.y;
			for (int i = 0; i < WALKERS; i++) {
				vec2 away = vec2(world.x, root) - walkers[i].xy;
				float near = 1.0 - abs(away.x) / max(walkers[i].z, 1.0);
				if (near > 0.0 && abs(away.y) < 14.0) {
					shift += walker_bend * tall * near * (away.x / (abs(away.x) + 3.0) + walkers[i].w);
				}
			}
			shift = clamp(shift, -SPREAD, SPREAD);
		} else if (v_kind == 3) {
			shift = wind * root_bend * down * down;
		} else if (v_kind == 4) {
			shift = wind * lip_bend * max(px.y - 8.0, 0.0) / 6.0;
		} else {
			shift = wind * bank_bend * max(up - 0.35, 0.0);
		}
		px.x -= floor(shift + 0.5);
		if (v_kind >= 4) {
			px.x = clamp(px.x, 0.0, TILE - 1.0);
		} else if (px.x < 0.0 || px.x >= TILE) {
			discard;
		}
	}
	vec2 uv = (v_cell + px + 0.5) * TEXTURE_PIXEL_SIZE;
	COLOR = texture(TEXTURE, uv) * v_color;
	vec2 bump = texture(NORMAL_TEXTURE, uv).xy * vec2(2.0, -2.0) - vec2(1.0, -1.0);
	NORMAL = vec3(bump, sqrt(max(0.0, 1.0 - dot(bump, bump))));
}
