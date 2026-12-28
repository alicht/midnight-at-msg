shader_type spatial;
render_mode unshaded, blend_mix, depth_test_disabled, depth_draw_never, cull_disabled, fog_disabled, shadows_disabled;
// Darkness where things meet: people against people, gear against the floor. Reads only the depth picture, so it costs the same whatever is in view.
uniform sampler2D depth_tex : hint_depth_texture, filter_nearest, repeat_disable;
uniform sampler2D screen_tex : hint_screen_texture, filter_linear_mipmap, repeat_disable;
uniform float strength = 1.0; uniform int taps = 10;
// The lens: what it is focused on (metres), how wide it is open (0 = everything sharp), samples a pixel
const float PX = 0.055; uniform float sharp_at = 6.0; uniform float open = 0.0; uniform int lens = 0;
float circle(float z) { float c = (1.0 / sharp_at - 1.0 / max(z, 0.15)); return clamp((abs(c) - 0.010 - 0.055 / sharp_at) * (c < 0.0 ? 0.85 : 1.0) * open * PX, 0.0, 0.0130); }
varying flat mat4 inv;
vec3 undo(vec3 c) { return c; }
void vertex() { POSITION = vec4(VERTEX.xy * 2.0, 1.0, 1.0); inv = INV_PROJECTION_MATRIX; }
vec3 view_at(vec2 uv, mat4 ip) { float d = textureLod(depth_tex, uv, 0.0).r; vec4 p = ip * vec4(uv * 2.0 - 1.0, d * 2.0 - 1.0, 1.0); return p.xyz / p.w; }
void fragment() {
	vec2 uv = SCREEN_UV, px = 1.0 / VIEWPORT_SIZE; vec3 p = view_at(uv, inv); float z = -p.z; float occ = 0.0;
	if (z < 90.0) {
		vec3 r = view_at(uv + vec2(px.x, 0.0), inv) - p, l = p - view_at(uv - vec2(px.x, 0.0), inv), u = view_at(uv + vec2(0.0, px.y), inv) - p, d = p - view_at(uv - vec2(0.0, px.y), inv);
		vec3 n = normalize(cross(abs(r.z) < abs(l.z) ? r : l, abs(u.z) < abs(d.z) ? u : d)); if (n.z < 0.0) n = -n;
		float R = mix(0.20, 0.50, smoothstep(2.0, 24.0, z)), span = clamp(R * PROJECTION_MATRIX[1][1] * 0.5 / z, 4.0 * px.y, 0.16), a0 = fract(52.9829 * fract(dot(floor(FRAGCOORD.xy), vec2(0.06711056, 0.00583715)))) * 6.2832; float asp = VIEWPORT_SIZE.y / VIEWPORT_SIZE.x;
		for (int i = 0; i < taps; i++) {
			float t = (float(i) + 0.5) / float(taps), a = a0 + float(i) * 2.39996; vec3 q = view_at(uv + vec2(cos(a) * asp, sin(a)) * span * sqrt(t), inv) - p; float m = length(q) + 1e-4;
			occ += max(dot(n, q) / m - 0.12, 0.0) * smoothstep(R * 1.6, R * 0.4, m) * smoothstep(0.010, 0.055, m);
		}
		occ = clamp(occ / float(taps) * 2.3, 0.0, 0.88) * mix(1.0, 0.30, smoothstep(6.0, 32.0, z)) * smoothstep(90.0, 55.0, z);
	}
	occ *= strength * 0.85; float mine = circle(z); vec3 sum = vec3(0.0); float tot = 0.0, a = smoothstep(0.0012, 0.0030, mine);
	if (lens > 0) {
		float asp2 = VIEWPORT_SIZE.y / VIEWPORT_SIZE.x, turn = fract(52.9829 * fract(dot(floor(FRAGCOORD.xy), vec2(0.06711056, 0.00583715)))) * 6.2832, big = 0.0130;
		// anything nearer and out of focus spills over what is behind it, so look as wide as the widest circle, but only when something could be there
		float wide = mine; for (int i = 0; i < 6; i++) { float t = float(i) * 1.0472 + turn; float zz = -view_at(uv + vec2(cos(t) * asp2, sin(t)) * big * 0.8, inv).z; if (zz < z) wide = max(wide, circle(zz)); }
		if (wide > 0.0012) {
			float spill = 0.0, soft = clamp(log2(wide * VIEWPORT_SIZE.y / sqrt(float(lens)) * 1.6), 0.0, 3.5); for (int i = 0; i < lens; i++) {
				float t = sqrt((float(i) + 0.5) / float(lens)), g = float(i) * 2.39996 + turn, r = t * wide; vec2 q = uv + vec2(cos(g) * asp2, sin(g)) * r; float zz = -view_at(q, inv).z, c = circle(zz), near = zz < z - 0.15 ? c : min(c, mine * 1.2), k = smoothstep(r - 0.0012, r + 0.0004, near); vec3 s = textureLod(screen_tex, q, soft).rgb;
				float hot = 1.0 + 2.2 * smoothstep(0.55, 1.0, max(s.r, max(s.g, s.b))) * smoothstep(0.002, 0.008, near); sum += s * k * hot; tot += k * hot; if (zz < z - 0.15) spill += k;
			}
			a = max(a, smoothstep(0.05, 0.45, spill / float(lens))); sum /= max(tot, 0.001);
			if (tot < 0.01) a = 0.0;
		} else a = 0.0;
	} else a = 0.0;
	float keep = (1.0 - occ * (1.0 - a)); float A = 1.0 - keep * (1.0 - a); ALBEDO = undo(sum * keep * a / max(A, 0.0001)); ALPHA = A;
}
