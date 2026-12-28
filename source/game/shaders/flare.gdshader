shader_type spatial;
render_mode unshaded, blend_add, depth_draw_never, fog_disabled;
global uniform float ship; varying vec3 col;
void vertex() {
	vec3 c = MODEL_MATRIX[3].xyz; float s = length(MODEL_MATRIX[0].xyz);
	vec4 vp = VIEW_MATRIX * vec4(c, 1.0); vp.xy += VERTEX.xy * s; vp.z += 0.35; col = INSTANCE_CUSTOM.rgb * (1.0 - ship * (c.y > 9.0 ? mix(0.55, 1.0, smoothstep(-17.5, -18.5, c.z)) : 0.0));
	POSITION = PROJECTION_MATRIX * vp;
}
void fragment() { float r = length(UV - 0.5) * 2.0; ALBEDO = col * (exp(-r * r * 60.0) * 3.0 + pow(max(1.0 - r, 0.0), 3.0) * 0.30); }
