shader_type canvas_item;

uniform float strength = 0.0;
uniform vec4 dark_color : source_color = vec4(0.012, 0.01, 0.03, 0.95);
uniform int light_count = 0;
uniform vec3 lights[8]; // x, y, yarıçap

varying vec2 world;

void vertex() {
	world = (MODEL_MATRIX * vec4(VERTEX, 0.0, 1.0)).xy;
}

void fragment() {
	float lit = 0.0;
	for (int i = 0; i < light_count; i++) {
		float d = distance(floor(world), lights[i].xy);
		lit = max(lit, 1.0 - smoothstep(lights[i].z * 0.55, lights[i].z, d));
	}
	// Pixel art'a uyan kademeli ışık halkaları.
	lit = floor(lit * 4.0 + 0.5) / 4.0;
	COLOR = vec4(dark_color.rgb, dark_color.a * strength * (1.0 - lit));
}
