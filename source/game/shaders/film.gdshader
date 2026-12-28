shader_type canvas_item;
render_mode unshaded, blend_disabled;
// The camera: a gentle filmic curve, deeper blacks, light bleeding warm round the brightest things, softer corners, a little grain.
uniform sampler2D screen : hint_screen_texture, repeat_disable, filter_linear; uniform float amount = 1.0; uniform float grain = 1.0; uniform bool fringe = true;
float n1(vec2 p) { return fract(sin(dot(p, vec2(12.9898, 78.233))) * 43758.5453); }
void fragment() {
	vec2 uv = SCREEN_UV, c = uv - 0.5; float asp = SCREEN_PIXEL_SIZE.y / SCREEN_PIXEL_SIZE.x; float r2 = dot(c * vec2(asp, 1.0) * 0.72, c * vec2(asp, 1.0) * 0.72);
	vec3 o = texture(screen, uv).rgb; vec3 k = o;
	if (fringe) { vec2 s = c * r2 * 0.0055; k.r = texture(screen, uv + s).r; k.b = texture(screen, uv - s).b;
		vec3 h = vec3(0.0); for (int i = 0; i < 6; i++) { float a = float(i) * 1.0472 + 0.4; h += max(texture(screen, uv + vec2(cos(a), sin(a) * asp) * 0.0065).rgb - 0.62, 0.0); } k += h * vec3(0.105, 0.060, 0.042) ; }
	k = max(k - 0.006, 0.0) * 1.006; k += k * (1.0 - k) * 0.14; float l = dot(k, vec3(0.25, 0.66, 0.09));
	k = mix(vec3(l), k, 0.86 - 0.06 * l); vec3 s2 = k * k * (3.0 - 2.0 * k); k = mix(k, s2, 0.0) * 0.988 + vec3(0.006, 0.007, 0.011); k = mix(k * vec3(0.95, 1.0, 1.06), k * vec3(1.03, 1.0, 0.955), smoothstep(0.05, 0.75, l));
	k = mix(k, pow(max(k, vec3(0.0)), vec3(0.76)), 0.75 * (1.0 - smoothstep(0.0, 0.75, l)));      // a modern sensor sees into the shadows
	k *= 1.0 - 0.26 * smoothstep(0.12, 0.62, r2);
	k += (n1(uv * 913.0 + fract(TIME) * 7.0) - 0.5) * 0.022 * grain * (1.0 - 0.7 * l);
	COLOR = vec4(mix(o, clamp(k, 0.0, 1.0), amount), 1.0);
}
