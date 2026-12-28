shader_type spatial;
render_mode unshaded, cull_disabled, fog_disabled;
#include "arena_light.gdshaderinc"
#include "surface.gdshaderinc"
// Props of the later productions: vertex colour in show light, a front key so they read from the floor, optional shine and glow.
uniform float shine = 0.25; uniform float glow = 0.0; uniform float key = 1.0; uniform float metal = 0.0; uniform sampler2D art : source_color, filter_linear_mipmap_anisotropic; uniform bool use_art = false; uniform vec4 tone : source_color = vec4(1.0); uniform bool mats = false; uniform vec4 wash : source_color = vec4(1.0);
varying vec3 wp; varying vec3 wn; varying vec2 mk; varying vec3 lp;
void vertex() { lp = VERTEX; wp = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz; wn = normalize(mat3(MODEL_MATRIX) * NORMAL); mk = vec2(UV.x, UV.y); }
void fragment() {
	vec3 n = normalize(wn), v = normalize(CAMERA_POSITION_WORLD - wp); if (dot(n, v) < 0.0) n = -n; int m = mats ? int(mk.y + 0.5) : 0; vec3 c = COLOR.rgb * (mats && m != 4 ? vec3(1.0) : tone.rgb); float shiny = shine, met = metal;     // instruments: 1 wood along the neck, 2 wood along x, 3 chrome or bronze, 4 takes the tone
	if (m == 1 || m == 2) c *= wood_grain(m == 1 ? vec2(dot(lp, vec3(-0.885, 0.450, -0.12)), dot(lp, vec3(0.454, 0.888, 0.0))) : lp.xy); if (m == 3) { shiny = 1.5; met = 0.75; }
	if (use_art) c *= texture(art, mk).rgb;
	float f = max(dot(n, normalize(vec3(0.20, 0.62, 1.0))), 0.0), b = max(dot(n, normalize(vec3(-0.35, 0.55, -1.0))), 0.0); vec3 l = vec3(0.09) * house + (vec3(1.0, 0.96, 0.9) * (0.06 + 1.35 * f * f) * wash.rgb * key + stage_col.rgb * (0.10 + 0.40 * f) + edge_col(n) * 1.5 * b) * (0.15 + 0.85 * stage_power) + focus_light(wp, n) * 0.5;
	vec3 r = reflect(-v, n); float s1 = pow(max(dot(r, normalize(vec3(0.2, 0.7, 0.8))), 0.0), 28.0), s2 = pow(max(dot(r, normalize(vec3(-0.4, 0.8, -0.3))), 0.0), 10.0); vec3 sp = (vec3(1.0) * s1 * 1.6 + stage_col.rgb * s2 * 0.9) * shiny * (0.2 + 0.8 * stage_power);
	float fr = fres(n, v, mix(0.04, 0.75, met)); vec3 en = room(r, clamp(0.75 - 0.5 * shiny, met > 0.3 ? 0.45 : 0.06, 0.8)) * min(shiny, 1.5);
	vec3 o = c * l * (1.0 - 0.6 * met) + mix(sp * 0.7, sp * c * 1.6, met) + en * mix(vec3(fr), c * 1.5 * fr, met) + c * (glow + (use_art ? 0.0 : mk.x)) * 1.4; o /= 1.0 + 0.25 * max(o.r, max(o.g, o.b)); ALBEDO = haze(o, length(CAMERA_POSITION_WORLD - wp), wp);
}
