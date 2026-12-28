shader_type spatial;
render_mode unshaded, blend_add, cull_disabled, depth_draw_never, shadows_disabled, fog_disabled;
global uniform vec4 stage_col : source_color; global uniform vec4 stage_b : source_color; global uniform float ship; global uniform float party; varying flat float grn;
uniform float sweep = 0.22; uniform float gain = 1.0; uniform bool own = false;
varying flat float two; varying float t; varying vec3 wn; varying vec3 wp; varying vec3 col;
void vertex() {
	t = -VERTEX.y; float ph = INSTANCE_CUSTOM.a * 40.0;              // unit cone hanging down -Y, apex at origin
	float a = sin(TIME * 0.45 + ph) * sweep, b = sin(TIME * 0.36 + ph * 1.7) * sweep * 0.7;
	mat3 rx = mat3(vec3(1,0,0), vec3(0,cos(a),sin(a)), vec3(0,-sin(a),cos(a)));
	mat3 rz = mat3(vec3(cos(b),sin(b),0), vec3(-sin(b),cos(b),0), vec3(0,0,1));
	mat3 m = mat3(MODEL_MATRIX); vec3 sc = vec3(length(m[0]), length(m[1]), length(m[2])); mat3 r = mat3(m[0]/sc.x, m[1]/sc.y, m[2]/sc.z);
	wp = MODEL_MATRIX[3].xyz + r * (rx * rz * (VERTEX * sc)); wn = r * (rx * rz * normalize(NORMAL));
	grn = party * step(0.60, fract(INSTANCE_CUSTOM.a * 7.3));   // 2012: green spots cut through violet
	two = step(0.52, fract(INSTANCE_CUSTOM.a * 11.7));
	col = INSTANCE_CUSTOM.rgb * (1.0 - ship * mix(0.72, 1.0, smoothstep(-17.5, -18.5, MODEL_MATRIX[3].z)));   // the sail hangs in front of the upstage lights
	 POSITION = PROJECTION_MATRIX * VIEW_MATRIX * vec4(wp, 1.0);
}
float h3(vec3 p) { p = fract(p * 0.3183 + 0.1); p *= 17.0; return fract(p.x * p.y * p.z * (p.x + p.y + p.z)); }
float fog(vec3 p) { vec3 i = floor(p), f = fract(p); f = f * f * (3.0 - 2.0 * f); return mix(mix(mix(h3(i), h3(i + vec3(1,0,0)), f.x), mix(h3(i + vec3(0,1,0)), h3(i + vec3(1,1,0)), f.x), f.y), mix(mix(h3(i + vec3(0,0,1)), h3(i + vec3(1,0,1)), f.x), mix(h3(i + vec3(0,1,1)), h3(i + vec3(1,1,1)), f.x), f.y), f.z); }
void fragment() {
	vec3 v = normalize(CAMERA_POSITION_WORLD - wp); float f = abs(dot(normalize(wn), v));
	vec3 q = wp * vec3(0.55, 0.75, 0.55) + vec3(TIME * 0.16, -TIME * 0.05, TIME * 0.09); float smoke = 0.60 + 0.50 * clamp(fog(q * 0.6) * 0.75 + fog(q * 1.3 + 3.1) * 0.25, 0.0, 1.0);
	float a = (0.62 * smoothstep(0.10, 0.62, f) * f + 0.75 * pow(f, 7.0)) * pow(1.0 - t, 1.35) * smoke * (0.30 + 0.80 * exp(-t * 7.0)) * smoothstep(1.0, 0.70, t);
	ALBEDO = mix(own ? col : col * mix(stage_col.rgb, stage_b.rgb, two), vec3(0.16, 0.95, 0.24) * 0.85, grn) * a * gain; 
}
