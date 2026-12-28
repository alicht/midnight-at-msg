shader_type spatial;
render_mode unshaded, blend_add, depth_draw_never, shadows_disabled, fog_disabled, cull_disabled;
global uniform float show_t; global uniform vec4 stage_col : source_color; global uniform float stage_power; uniform float amount = 0.0; uniform float floor_y = 1.88; uniform float top_y = 15.4;
varying vec2 u; varying float a; varying float bead;
// Clear beads let go from the front of the rig: most fall as short streaks, some are caught skipping off the stage.
void vertex() {
	vec4 s = INSTANCE_CUSTOM; vec3 p = MODEL_MATRIX[3].xyz; bead = step(0.80, s.a); float H = top_y - floor_y, len; 
	if (bead < 0.5) { float v = 8.5 + 1.5 * s.r, q = fract(show_t * v / H + s.g); p.y = top_y - q * H; p.x += sin(s.b * 40.0 + q * 2.0) * 0.06; len = 0.20; a = 0.9; }
	else { float q = fract(show_t * 1.7 + s.g); p.y = floor_y + 0.03 + q * (1.0 - q) * 4.0 * (0.12 + 0.30 * s.r); p.xz += (vec2(s.b, fract(s.b * 7.0)) - 0.5) * q * 1.2; len = 0.030; a = 1.0 - q; }
	a *= step(s.g * 0.999 + 0.001, amount) * (0.5 + 0.5 * s.r); vec4 c = VIEW_MATRIX * vec4(p, 1.0); vec3 up = mat3(VIEW_MATRIX) * vec3(0.0, 1.0, 0.0); float w = max(0.017, -c.z * 0.0014); a *= 0.016 / w * 0.5 + 0.5; vec2 dir = normalize(up.xy + vec2(1e-4)); vec2 sd = vec2(-dir.y, dir.x);
	c.xy += sd * VERTEX.x * w + dir * VERTEX.y * max(len, w); u = UV; POSITION = PROJECTION_MATRIX * c;
}
void fragment() { vec2 q = (u - 0.5) * 2.0; float f = max(1.0 - length(q), 0.0); ALBEDO = (stage_col.rgb * 0.8 + vec3(0.62, 0.66, 0.76)) * f * a * (0.5 + 0.9 * stage_power); }
