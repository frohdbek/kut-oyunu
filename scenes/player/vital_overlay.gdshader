shader_type canvas_item;
render_mode unshaded;
// Ekranın yalnızca kenarında kalan kan rengi karartı; ortası, yani dövüş alanı hep temizdir.

uniform float amount = 0.0;
uniform vec3 color = vec3(0.3, 0.015, 0.03);

void fragment() {
	vec2 away = abs(UV - 0.5) * 2.0;
	float rim = length(pow(away, vec2(2.6)));
	float veil = smoothstep(0.55, 1.35, rim + amount * 0.25) * amount;
	// Geniş geçişte bantlaşma olmasın diye hafif tanecik
	veil += (fract(sin(dot(FRAGCOORD.xy, vec2(12.9898, 78.233))) * 43758.5453) - 0.5) * 0.012 * step(0.001, veil);
	COLOR = vec4(color, veil);
}
