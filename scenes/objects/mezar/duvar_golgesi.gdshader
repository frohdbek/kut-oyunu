shader_type canvas_item;
// Duvara düşen gölge: çizimin yalnızca karaltısı; yukarı uzadıkça kenarı erir, ateşin titremesiyle dalgalanır.

uniform float softness = 1.6;
uniform float waver = 1.0;

varying vec2 at;

void vertex() {
	at = VERTEX;
	VERTEX.x += sin(TIME * 7.0 + VERTEX.y * 0.05) * waver * clamp(-VERTEX.y / 90.0, 0.0, 1.5);
}

void fragment() {
	float high = clamp(-at.y / 130.0, 0.0, 1.0);
	vec2 step_uv = TEXTURE_PIXEL_SIZE * softness * (0.5 + high * 1.6);
	float mass = texture(TEXTURE, UV).a * 2.0;
	mass += texture(TEXTURE, UV + vec2(step_uv.x, 0.0)).a + texture(TEXTURE, UV - vec2(step_uv.x, 0.0)).a;
	mass += texture(TEXTURE, UV + vec2(0.0, step_uv.y)).a + texture(TEXTURE, UV - vec2(0.0, step_uv.y)).a;
	COLOR = vec4(COLOR.rgb, COLOR.a * mass / 6.0 * mix(1.0, 0.72, high));
}
