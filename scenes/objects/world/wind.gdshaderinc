// Dünyanın ortak rüzgârı. Esintiler soldan sağa ilerler; otlar, dallar, alevler ve kıvılcımlar aynı esintiyi duyar.
global uniform float wind_strength;
// Bozkırda otların üstünden geçen geniş dalga; 0 ise yoktur. Hava (AtmosphereData.wind_wave) verir.
global uniform float wind_wave;

// Esintinin o noktadaki gücü, yaklaşık 0.15–1.0; dalga geçerken daha da artar.
float gust(vec2 world) {
	float front = sin(world.x * 0.013 - TIME * 1.5 + sin(world.x * 0.0041 + TIME * 0.23) * 1.7);
	float slow = sin(world.x * 0.0047 - TIME * 0.53 + 2.0);
	float power = clamp(0.5 + 0.34 * front + 0.26 * slow, 0.0, 1.0);
	float roll = pow(max(sin(world.x * 0.0052 - TIME * 1.9), 0.0), 8.0);
	return 0.15 + 0.85 * power * power + wind_wave * roll;
}

// Yana eğilme: esinti bastırır, arada geri salınır. phase komşuları ayırır.
float sway(vec2 world, float phase) {
	float power = gust(world);
	float flutter = sin(TIME * 2.3 + phase - world.x * 0.05) * 0.6 + sin(TIME * 4.9 + phase * 1.7 - world.x * 0.11) * 0.25;
	return wind_strength * (power * 0.8 + flutter * (0.18 + power * 0.5));
}
