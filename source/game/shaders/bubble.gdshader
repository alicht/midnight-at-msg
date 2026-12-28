shader_type spatial;
render_mode unshaded, blend_add, depth_draw_never, shadows_disabled, fog_disabled, cull_disabled;
global uniform float show_t; global uniform float ocean; varying float a; varying float sd;
void vertex() {                                                      // bubbles leave the scoreboard and drift down over the floor
	vec4 s = INSTANCE_CUSTOM; float life = 15.0 + 9.0 * s.g, t = fract(show_t / life + s.a), k = t * life, an = s.r * 6.283; float r = 4.2 + 14.0 * s.b * (1.0 - exp(-k * 0.16));
	vec3 p = vec3(cos(an) * r, 15.8 - 14.0 * t + sin(k * 0.8 + s.a * 40.0) * 0.4, sin(an) * r * 1.5) + vec3(sin(k * 0.6 + s.r * 50.0), 0.0, cos(k * 0.5 + s.g * 50.0)) * 0.6; float z = (0.03 + 0.07 * s.g * s.g) * smoothstep(0.0, 0.03, t);
	a = ocean * smoothstep(1.0, 0.93, t); sd = s.a; vec4 q = VIEW_MATRIX * vec4(p, 1.0); q.xy += VERTEX.xy * z * step(0.01, a); POSITION = PROJECTION_MATRIX * q;
}
void fragment() { vec2 u = (UV - 0.5) * 2.0; float r = length(u); float e = smoothstep(1.0, 0.94, r) * pow(r, 5.0), g = smoothstep(0.22, 0.0, length(u - vec2(-0.4, -0.42))); vec3 c = 0.55 + 0.45 * cos(vec3(0.0, 2.1, 4.2) + u.x * 3.0 + u.y * 2.0 + sd * 20.0); ALBEDO = (mix(vec3(0.5, 0.9, 1.0), c, 0.5) * e * 0.8 + g) * a; }
