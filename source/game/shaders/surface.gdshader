shader_type spatial;
render_mode unshaded, cull_disabled, fog_disabled;
#include "arena_light.gdshaderinc"
uniform bool roof = false;
varying vec3 wp; varying vec3 wn;
void vertex() { wp = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz; wn = normalize(mat3(MODEL_MATRIX) * NORMAL); }
void fragment() {
	vec3 n = normalize(wn); vec3 v = normalize(CAMERA_POSITION_WORLD - wp); if (dot(n, v) < 0.0) n = -n;
	float g = 0.88 + 0.12 * sin(wp.x * 3.1 + sin(wp.z * 2.3)) * sin(wp.z * 2.7 + sin(wp.y * 4.0));
	if (roof) g = 0.97 + 0.03 * sin(length(wp.xz) * 1.4) * sin(atan(wp.z, wp.x) * 48.0 + 1.0);      // painted board: almost even
	vec3 l = arena_light(wp, n, TIME);
	if (roof) {                                                       // light thrown on the panels by the lamp rings and the show
		vec2 q = vec2(sin(TIME * 0.11) * 16.0, cos(TIME * 0.15) * 14.0 - 4.0); l += vec3(1.0, 0.84, 0.62) * (0.29 - 0.09 * smoothstep(20.0, 58.0, length(wp.xz))) * house + stage_col.rgb * stage_power * 0.55 * exp(-dot(wp.xz - q, wp.xz - q) / 260.0);
	}
	if (roof) l *= mix(1.0, 0.55, smoothstep(0.5, 1.2, house));      // house lights up: a warm tan roof, not a white one
	vec3 base = COLOR.rgb;
	if (!roof && base.g > base.r * 2.0 && base.b > base.r * 2.0) {    // rows of folding seats: backs with round shoulders, a gap, a number plate, one in a while left open
		float N = wp.y < 10.5 ? 300.0 : 444.0, an = atan(wp.z, wp.x) / 6.28318 * N, id = floor(an), u = abs(fract(an) - 0.5) * 2.0, row = wp.y < 10.5 ? (wp.y - 1.3) / 0.40526 : (wp.y - 12.0) / 0.52632, up = fract(row), px = fwidth(an) * 2.0; float fine = smoothstep(1.6, 0.5, px), h = hash1(id * 0.137 + floor(row) * 3.7);
		float edge = smoothstep(0.98, 0.98 - 0.16 - px, u), dish = 1.0 - 0.35 * pow(u, 3.0); base = mix(vec3(dot(base, vec3(0.33))), base, 0.72) * mix(0.80, mix(0.10, 1.0, edge) * dish * (0.82 + 0.30 * h), fine); if (abs(n.y) > 0.7) base *= mix(0.62, h > 0.93 ? 1.25 : 0.55, fine); g = 1.0;
	}
	ALBEDO = haze(base * g * l * 1.5, length(CAMERA_POSITION_WORLD - wp), wp);
}
