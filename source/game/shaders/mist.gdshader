shader_type spatial;
render_mode unshaded, blend_add, depth_draw_never, shadows_disabled, fog_disabled, cull_disabled;
global uniform float show_t; global uniform float ocean; varying float a; varying float sd;
void vertex() {                                                      // a few big, soft, lit clouds of stage fog drifting over the floor
	vec4 s = INSTANCE_CUSTOM; vec3 p = MODEL_MATRIX[3].xyz + vec3(sin(show_t * 0.07 + s.a * 20.0) * 3.0, sin(show_t * 0.11 + s.r * 9.0) * 0.8, cos(show_t * 0.06 + s.g * 20.0) * 3.0); vec4 q = VIEW_MATRIX * vec4(p, 1.0);
	a = ocean * smoothstep(5.0, 13.0, -q.z); q.xy += VERTEX.xy * vec2(8.0, 4.2) * (0.7 + 0.6 * s.b); sd = s.a * 30.0; POSITION = PROJECTION_MATRIX * q;
}
void fragment() { vec2 u = (UV - 0.5) * 2.0; float n = sin(u.x * 3.0 + sd + sin(u.y * 4.0 + show_t * 0.12) * 1.3) * sin(u.y * 3.4 - sd + sin(u.x * 3.6 - show_t * 0.1) * 1.4); float r = length(u) + n * 0.16; ALBEDO = vec3(0.16, 0.42, 0.62) * pow(max(1.0 - r, 0.0), 1.6) * (0.75 + 0.35 * n) * 0.55 * a; }
