shader_type spatial;
render_mode unshaded, fog_disabled;
#include "arena_light.gdshaderinc"
#include "wrist.gdshaderinc"
#define ARMV UV
#include "crowd_move.gdshaderinc"
#include "crowd_look.gdshaderinc"
// Distant figures. COLOR is a part mask: R skin (its value says whose), G shirt, B trousers, G+B hat, R+B shoes, none hair.
void fragment() {
	float dist = length(CAMERA_POSITION_WORLD - wp); if (dist < 0.75 && fract(52.98 * fract(dot(floor(FRAGCOORD.xy), vec2(0.0671, 0.00584)))) > (dist - 0.35) * 2.5) discard;   // never fill the lens
	vec3 n = normalize(wn), v = (CAMERA_POSITION_WORLD - wp) / dist; float s = cs.a, a = hash1(s + 1.0), b = hash1(s + 2.0), k = hash1(s + 9.0);
	vec3 skin = tone_of(int(mk.r * 26.0 - 12.5), a), hair = hair_of(b);
	vec3 jean = b < 0.6 ? vec3(0.05, 0.08, 0.16) : b < 0.8 ? vec3(0.16, 0.13, 0.09) : vec3(0.03); vec3 c = hair; bool R = mk.r > 0.5, G = mk.g > 0.5, B = mk.b > 0.5; float gloss = 0.0;
	bool sleeve = arm > 0.01 && arm < (k > 0.86 || hash1(s + 4.0) > 0.72 ? 0.97 : 0.27);
	if (arm > 0.01 ? sleeve : (G && !B)) {
		c = cs.rgb;
		if (k < 0.15) { vec2 q = lp.xy - vec2(0.0, 1.18); float sp = atan(q.y, q.x) * 3.0 + length(q) * 34.0 + k * 60.0; c = mix(cs.rgb, 0.34 + 0.24 * cos(vec3(0.0, 1.7, 3.6) + sp * 0.5 + k * 90.0), 0.7); }   // tie-dye
		else if (k < 0.21) { vec2 q = fract(lp.xy * 6.5 + vec2(0.0, 0.5 * floor(lp.x * 6.5))) - 0.5; c = abs(length(q) - 0.25) < 0.095 ? vec3(0.55, 0.05, 0.04) : vec3(0.05, 0.10, 0.30); }                  // red rings on blue
		else if (k > 0.86) c *= 0.55 + 0.6 * step(0.5, fract(lp.y * 9.0)) * step(0.35, fract(lp.x * 9.0)) + 0.25 * step(0.8, fract(lp.x * 9.0));                                                                 // flannel
		else if (k > 0.55 && lp.z < -0.02 && arm < 0.01) { vec2 q = (lp.xy - vec2(0.0, 1.25)) / vec2(0.085, 0.10); float d = length(q); if (d < 1.0) c = mix(c, 1.0 - c, 0.55 * step(0.35, fract(length(q) * 2.6 + k * 9.0))); }  // chest print
		c *= 0.90 + 0.10 * sin(lp.y * 38.0 + sin(lp.x * 27.0 + s * 9.0) * 2.0) * sin(lp.x * 21.0 + lp.z * 25.0); if (arm > 0.24 && arm < 0.27) c *= 0.7;                                                        // folds, hem
	} else if (arm > 0.01 || (R && !B)) { c = skin; gloss = 0.14; }
	else if (G && B) c = mix(vec3(0.05, 0.07, 0.15), cs.rgb.gbr * 1.2, hash1(s + 6.0));
	else if (R && B) c = hash1(s + 7.0) > 0.6 ? vec3(0.45) : vec3(0.05);
	else if (B) c = jean * (0.92 + 0.07 * sin(lp.y * 60.0 + lp.x * 30.0) * sin(lp.x * 40.0 + lp.y * 9.0));
	else { c = hair * (0.75 + 0.5 * abs(sin(atan(lp.x, lp.z) * 40.0 + lp.y * 30.0))); gloss = 0.12; }
	vec3 l = arena_light(wp, n, TIME); float ao = mix(0.35, 1.0, smoothstep(0.2, 1.5, wp.y - floor(wp.y / 40.0))); if (wp.y > 2.4) ao = 1.0;
	vec3 sv = vec3(0.0, 9.0, -20.0) - wp; vec3 toS = normalize(sv); float rim = pow(1.0 - max(dot(n, v), 0.0), 2.5) * max(dot(n, toS), 0.0), sp = pow(max(dot(n, normalize(v + toS)), 0.0), 24.0) * gloss;
	float sunk = smoothstep(9.0, 38.0, dist) * (1.0 - min(house * 1.4, 1.0)); c = mix(c, vec3(dot(c, vec3(0.3, 0.6, 0.1))) * 0.8, 0.35 * sunk); vec3 o = c * l * 1.7 * ao * mix(1.0, 0.46, sunk) + edge_col(n) * (rim * 2.6 + sp * 3.0) * stage_power / (1.0 + 0.004 * dot(sv, sv)); o /= 1.0 + 0.45 * max(o.r, max(o.g, o.b));
	if (ship > 0.01 && detail && lp.x > 0.0 && arm > 0.80 && arm < 0.97) { float q = 1.0 - smoothstep(0.026, 0.038, abs(arm - 0.90)); o = mix(o, mix(vec3(0.5), band_light(wp, s, show_t) * 2.6 + 0.10, ship), q); } ALBEDO = haze(o, dist, wp) + (vec3(0.85, 0.93, 1.0) * 7.0 * flash + held) * smoothstep(0.13, 0.05, length(lp - vec3(0.03, 1.60, -0.14)));      // somebody's camera
}
