global uniform vec4 stage_col : source_color;
global uniform vec4 stage_b : source_color;                             // the second color in the rig
global uniform float stage_power;
global uniform vec3 dog_pos;
global uniform vec3 player_pos;
global uniform float house;
global uniform float lamp;
global uniform float hype;
global uniform float ocean;
global uniform float ship;
global uniform vec4 glass;                                              // hourglass, 2015: rgb = its color, a = how far the room has turned to it
global uniform vec4 focus;                                              // a soft white light on whatever matters in a dark show: xyz = where it hangs, w = how strong
const vec3 HAZE = vec3(0.020, 0.030, 0.042);
float hash1(float n) { return fract(sin(n * 91.345) * 47453.5453); }
vec3 focus_light(vec3 p, vec3 n) { vec3 l = focus.xyz - p; float d2 = dot(l, l); return vec3(1.0, 0.96, 0.90) * focus.w * max(dot(n, l * inversesqrt(d2)) * 0.65 + 0.35, 0.0) / (1.0 + d2 * 0.012); }
vec3 lifted(vec3 c) { return mix(c, vec3(max(c.r, max(c.g, c.b))), 0.28 * (1.0 - dot(c, vec3(0.21, 0.70, 0.09)))); }     // pure blue, red and violet light leaves people black: let a little white in
// One cheap light model shared by bowl, ceiling and crowd so thousands of figures need no real lights.
vec3 arena_light(vec3 p, vec3 n, float t) {
	vec3 l = vec3(0.0, 9.0, -20.0) - p; float d = length(l); l /= d;
	float wrap = max(dot(n, l) * 0.75 + 0.25, 0.0);
	float front = mix(0.10, 1.0, smoothstep(-27.0, -6.0, p.z));
	wrap = max(dot(n, l) * 0.86 + 0.14, 0.0); vec3 both = mix(stage_col.rgb, stage_b.rgb, 0.5 + 0.35 * sin(p.x * 0.09 + 1.0));
	vec3 c = vec3(0.42, 0.39, 0.36) * house * (0.72 + 0.28 * n.y) + lifted(both) * stage_power * (0.115 + 0.075 * n.y) + lifted(stage_col.rgb) * stage_power * wrap * front * 3.7 / (1.0 + d * d * 0.0034);
	vec3 sl = vec3(sign(n.x) * 24.0, 15.0, -6.0) - p; float sd = length(sl); c += lifted(stage_b.rgb) * stage_power * max(dot(n, normalize(vec3(p.x * -0.3, 17.0, 20.0) - p * vec3(0.0, 1.0, 0.4))), 0.0) * 0.42;     // wash from the rig over the floor, onto backs and shoulders
	c += (n.x < 0.0 ? stage_b.rgb : mix(stage_col.rgb, stage_b.rgb, 0.35)) * stage_power * max(dot(n, sl / sd) - 0.25, 0.0) * 2.1 / (1.0 + sd * sd * 0.0022);      // side trusses, one color each
	for (int i = 0; i < 3; i++) {                                    // moving-head pools crossing the house
		float f = float(i) * 2.1; vec2 q = vec2(sin(t * 0.13 + f) * 26.0, 14.0 + cos(t * 0.17 + f * 1.7) * 24.0);
		c += (i == 1 ? stage_b.rgb : mix(stage_col.rgb, vec3(0.35, 0.5, 1.0), 0.35)) * stage_power * 1.9 * exp(-dot(p.xz - q, p.xz - q) / 60.0) * (0.45 + 0.55 * max(n.y, 0.0));
	}
	vec3 h = dog_pos + vec3(0.0, 0.8, -2.4) - p; float hd = length(h);  // nose lamps
	c += vec3(1.0, 0.72, 0.42) * lamp * 2.0 * max(dot(n, h / hd) * 0.7 + 0.3, 0.0) / (1.0 + hd * hd * 0.045);
	if (ocean > 0.001) {                                               // April 2022: rippling light as if the room were under water
		vec2 q = p.xz * 0.55 + vec2(p.y * 0.3); float a = sin(q.x * 1.7 + t * 0.9 + sin(q.y * 1.3 - t * 0.6) * 1.7), b = sin(q.y * 1.9 - t * 0.7 + sin(q.x * 1.1 + t * 0.5) * 1.9); float w = pow(1.0 - abs(a + b) * 0.5, 5.0);
		c = mix(c, c * vec3(0.35, 0.85, 1.05) + vec3(0.03, 0.12, 0.17), ocean * 0.8) + vec3(0.12, 0.62, 0.72) * w * ocean * (0.35 + 0.65 * max(n.y, 0.0));
	}
	c *= 1.0 - 0.62 * ship * smoothstep(6.0, 26.0, d);                 // the hall goes dark so the wristbands show
	c += vec3(0.022, 0.062, 0.190) * ship * (0.6 + 0.4 * sin(length(p.xz - vec2(0.0, -20.0)) * 0.24 - t * 1.5));   // glow of 17,000 wristbands
	c += focus_light(p, n);
	if (glass.a > 0.001) {
		c *= 1.0 - 0.72 * glass.a; vec3 g = vec3(0.0, 6.0, 25.6) - p; float gd = length(g); vec3 e = vec3(0.080, 0.064, 0.225) * (0.7 + 0.3 * n.y) + glass.rgb * 2.6 * max(dot(n, g / gd) * 0.65 + 0.35, 0.0) / (1.0 + gd * gd * 0.022);
		float an = atan(p.z - 25.6, p.x), a6 = (fract((an - 0.26) / 1.04720 + 0.5) - 0.5) * 1.04720, r = length(p.xz - vec2(0.0, 25.6)); vec2 q = vec2(r - 10.6, (abs(a6) - 0.10) * r); if (p.y < 4.0) e += vec3(0.62, 0.86, 1.0) * 2.2 * exp(-dot(q, q) * 0.85);        // where the paired beams land
		float w = sin(an * 5.0 + t * 0.10) * sin(p.y * 0.55 + an * 2.0 + 1.0), h = sin(an * 3.0 + p.y * 0.4 + 2.0); e += (h > 0.35 ? vec3(1.0, 0.55, 0.05) : h > -0.35 ? vec3(0.95, 0.05, 0.03) : vec3(0.04, 0.08, 1.0)) * smoothstep(0.15, 0.75, w) * 0.85 * smoothstep(9.0, 15.0, r) * smoothstep(20.0, 17.0, p.y);     // red, blue and gold patches in the seats
		c += e * glass.a;
	}
	return min(c, vec3(1.9));
}
vec3 edge_col(vec3 n) { return mix(stage_b.rgb, stage_col.rgb, smoothstep(-0.45, 0.45, n.x)); }
// What a shiny thing sees in this room: rows of lamps over the stage, two washes of color, a dim roof, black below.
vec3 room(vec3 r, float soft) {
	float el = asin(clamp(r.y, -1.0, 1.0)), az = atan(r.x, -r.z); vec2 g = vec2(az * 4.2 + 0.5 * mod(floor(el * 5.2), 2.0), el * 5.2), id = floor(g), q = fract(g) - 0.5; float w = mix(0.018, 0.30, soft), on = smoothstep(0.10, 0.25, el) * smoothstep(1.35, 1.0, el);
	vec3 k = mod(id.x + id.y, 3.0) < 1.0 ? vec3(1.0, 0.96, 0.90) : mod(id.x, 2.0) < 1.0 ? stage_col.rgb : stage_b.rgb; vec3 c = k * exp(-dot(q, q) / w) * on * mix(5.0, 0.9, soft);
	c += (stage_col.rgb * smoothstep(-0.2, 0.9, r.y) + stage_b.rgb * smoothstep(0.3, 1.0, abs(r.x)) * 0.7) * 0.42; return c * (0.12 + 0.88 * stage_power) + vec3(0.30, 0.22, 0.17) * house * smoothstep(0.35, 0.9, r.y) * 0.35;
}
// Light on whoever and whatever is on the stage: a warm front key, one color from each side behind, very little fill.
vec3 stage_light(vec3 p, vec3 n) {
	float k = max(dot(n, normalize(vec3(0.32, 0.55, 1.0))), 0.0), k2 = max(dot(n, normalize(vec3(-0.75, 0.45, 0.75))), 0.0), a = max(dot(n, normalize(vec3(-0.70, 0.50, -0.55))), 0.0), b = max(dot(n, normalize(vec3(0.70, 0.50, -0.55))), 0.0); float on = 0.10 + 0.90 * stage_power;
	return vec3(0.12, 0.13, 0.15) * house + (vec3(1.0, 0.92, 0.82) * (k * 1.25 + 0.03) + lifted(stage_b.rgb) * k2 * 0.38 + lifted(stage_col.rgb) * (a * 1.9 + 0.05) + lifted(stage_b.rgb) * (b * 1.9 + 0.05)) * on + focus_light(p, n) * 0.8;
}
float fres(vec3 n, vec3 v, float f0) { float k = 1.0 - max(dot(n, v), 0.0); k *= k * k; return f0 + (1.0 - f0) * k * 0.8; }
vec3 haze(vec3 c, float dist, vec3 p) {
	float f = 1.0 - exp(-dist * (0.0135 + 0.014 * ocean));
	vec3 g = mix(HAZE * (0.5 + house), vec3(0.050, 0.225, 0.370), ocean) + mix(stage_col.rgb, stage_b.rgb, 0.5 + 0.5 * sin(p.x * 0.10 + TIME * 0.05)) * stage_power * (0.34 * exp(-length(p - vec3(0.0, 7.0, -22.0)) * 0.045) + 0.045);
	return mix(c, g, f);
}
