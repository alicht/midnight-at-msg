shader_type spatial;
render_mode unshaded, cull_disabled, fog_disabled;
global uniform float show_t; global uniform float ocean; varying vec3 p; varying vec3 n;
void vertex() { p = VERTEX; n = NORMAL; }
float vn(vec2 q) { return sin(q.x + sin(q.y * 1.3 + show_t * 0.25) * 1.6) * sin(q.y * 1.1 - show_t * 0.2 + sin(q.x * 0.8) * 1.9); }
void fragment() {                                                    // stills show ice-blue water first, then bright veins of green
	vec2 q = vec2(p.x * 0.9, p.y * 1.6 + p.z); float a = vn(q * 1.2), b = vn(q * 2.7 + 4.0), v = pow(1.0 - abs(a * 0.65 + b * 0.35), 9.0); float g = smoothstep(108.0, 114.0, show_t);
	vec3 water = mix(vec3(0.05, 0.30, 0.48), vec3(0.45, 0.85, 0.98), 0.5 + 0.5 * a * b) + vec3(0.5, 0.8, 0.9) * v * 0.6, vein = vec3(0.01, 0.08, 0.05) + vec3(0.35, 1.0, 0.12) * v * 1.5; ALBEDO = mix(water, vein, g) * (0.62 + 0.38 * abs(normalize(n).x * 0.7 + normalize(n).z * 0.6)) * ocean * 0.85;
}
