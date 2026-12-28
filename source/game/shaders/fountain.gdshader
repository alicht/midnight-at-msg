shader_type spatial;
render_mode unshaded, blend_add, depth_draw_never, shadows_disabled, fog_disabled, cull_disabled;
global uniform float show_t; uniform float on = 0.0; uniform float off = 1.0; uniform float speed = 8.0; uniform float spread = 0.22; uniform vec4 hue : source_color = vec4(1.0, 0.72, 0.36, 1.0); varying float a;
void vertex() {                                                      // stage sparks: each streak leaves the nozzle, slows and falls, over and over while the fountain burns
	vec4 s = INSTANCE_CUSTOM; float life = 0.75 + 0.55 * s.g, k = (show_t - on) / life + s.a, n = floor(k), t = fract(k) * life, born = show_t - t; float h = fract(sin(n * 12.9 + s.a * 78.2) * 43758.5), h2 = fract(sin(n * 39.3 + s.r * 91.7) * 24634.6), an = h * 6.283, w = spread * sqrt(h2);
	vec3 v0 = normalize(vec3(cos(an) * w, 1.0, sin(an) * w)) * speed * (0.65 + 0.5 * s.b), p = MODEL_MATRIX[3].xyz + v0 * (1.0 - exp(-1.3 * t)) / 1.3 - vec3(0.0, 4.6 * t * t, 0.0), v = v0 * exp(-1.3 * t) - vec3(0.0, 9.2 * t, 0.0);
	a = step(on, born) * step(born, off) * smoothstep(life, life * 0.35, t); vec3 e = CAMERA_POSITION_WORLD - p, sd = normalize(cross(v, e)); float d = length(e), wd = max(0.011, d * 0.0011); vec3 q = p + sd * VERTEX.x * wd * a + v * VERTEX.y * 0.045 * a; POSITION = PROJECTION_MATRIX * VIEW_MATRIX * vec4(q, 1.0);
}
void fragment() { ALBEDO = mix(hue.rgb, vec3(1.0, 0.95, 0.85), a * 0.7) * a * smoothstep(0.5, 0.1, abs(UV.x - 0.5)) * 1.3; }
