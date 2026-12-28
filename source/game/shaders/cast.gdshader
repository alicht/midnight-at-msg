shader_type spatial;
render_mode unshaded, fog_disabled, cull_disabled;
#include "arena_light.gdshaderinc"
#include "face.gdshaderinc"
#include "wrist.gdshaderinc"
#include "surface.gdshaderinc"
#define ARMV UV2
#include "crowd_move.gdshaderinc"
#include "crowd_look.gdshaderinc"
// People within reach: real garments, strands of hair and photographic skin. COLOR.r * 8 = part: 0 hair, 1 skin, 2 top, 3 trousers, 4 hat, 5 shoes, 6 thing in the hand, 7 jacket.
uniform sampler2D cloth : source_color, filter_linear_mipmap_anisotropic; uniform sampler2D cloth_n : filter_linear_mipmap_anisotropic; uniform int locks = 0;
uniform bool beard_ok = true; uniform int face_id = 0; uniform int kind = 0; uniform float grey = 0.0;
void fragment() {
	float dist = length(CAMERA_POSITION_WORLD - wp); if (dist < 0.75 && fract(52.98 * fract(dot(floor(FRAGCOORD.xy), vec2(0.0671, 0.00584)))) > (dist - 0.35) * 2.5) discard;   // never fill the lens
	int id = int(mk.r * 8.0 + 0.5); vec3 v = (CAMERA_POSITION_WORLD - wp) / dist, n = normalize(wn); if (!FRONT_FACING && id != 1) n = -n; vec3 n0 = n; float s = cs.a, a = hash1(s + 1.0), b = hash1(s + 2.0), k = hash1(s + 9.0), fine = clamp(1.4 - dist * 0.12, 0.0, 1.0);
	vec3 skin = tone_of(kind, a), hair = mix(hair_of(b), vec3(0.42, 0.41, 0.39), grey); if (skin.r < 0.32 && b < 0.90) hair *= 0.22; vec3 c = skin; float gloss = 0.0, tight = 24.0, ao = 1.0, sheen = 0.0; vec3 tex = texture(cloth, UV).rgb, nm = texture(cloth_n, UV).rgb; vec2 st = lock_at(UV, locks);
	if (id == 0) { if (st.g < mix(0.16, 0.62, ragged(FRAGCOORD.xy)) * (1.0 - 0.05 * min(dist, 12.0))) discard; float q = st.r * 2.0; c = hair_look(hair, st.r); n = normalize(mix(n + (st.r - 0.5) * 0.9 * vec3(0.0, 1.0, 0.0), v + vec3(0.0, 0.7, 0.0), 0.5)); gloss = 0.14 * q; tight = 14.0; ao = 0.55 + 0.45 * smoothstep(1.50, 1.72, lp.y); }
	else if (id == 1) {
		gloss = 0.13; vec3 q = vec3(lp.x, lp.y - 1.60, -lp.z - 0.02); c = skin * (0.97 + 0.05 * sin(lp.y * 170.0 + sin(lp.x * 130.0) * 2.0) * sin(lp.x * 150.0 + lp.z * 170.0)); c = mix(c, c * vec3(1.10, 0.80, 0.74), 0.35 * smoothstep(1.0, 1.2, arm));
		if (arm < 0.01) { float wet; c = draw_face(c, q, s, hair, beard_ok, 0.4 + 0.6 * hype, face_id, lp, wp, n, wet); gloss += wet; ao = mix(0.55, 1.0, smoothstep(1.42, 1.50, lp.y + 0.35 * max(-lp.z - 0.02, 0.0))); }
	} else if (id == 2 || id == 7) {
		vec3 sc = cs.rgb; float lum = tex.g;
		if (id == 7) { c = tex * mix(vec3(1.0), 0.4 + cs.rgb * 2.6, 0.55) * 1.25; }
		else {
			if (kind == 4 || kind == 10) { float p = smoothstep(0.18, 0.60, lum); c = k < 0.42 ? sc * (0.90 + 0.12 * p) : mix(sc * 0.42 + 0.02, k > 0.5 ? sc : sc * 0.4 + 0.30, p); if (k > 0.72) c = sc * (0.45 + 0.6 * step(0.5, fract(UV.y * 24.0)) * step(0.4, fract(UV.x * 24.0)) + 0.3 * step(0.8, fract(UV.x * 24.0))); }     // button shirts: woven stripe or plaid
			else {
				c = sc; vec2 u = lp.xy - vec2(0.0, 1.18);
				if (k < 0.17) { float sp = atan(u.y, u.x) * 3.0 + length(u) * 34.0 + k * 60.0 + folds(lp * 2.0, s) * 160.0, bl = sin(lp.x * 60.0 + sin(lp.y * 40.0) * 2.0) * 0.25; c = mix(sc, 0.32 + 0.25 * cos(vec3(0.0, 1.7, 3.6) + (sp + bl) * 0.5 + k * 90.0), 0.78); c *= 0.80 + 0.20 * smoothstep(-0.9, 0.2, sin(sp * 1.5 + bl * 4.0)); }     // tie-dye
				else if (k < 0.23) { vec2 z = vec2(atan(lp.x, -lp.z) * 0.95, lp.y * 6.5); z.y += 0.5 * floor(z.x); z = fract(z * vec2(1.0, 1.0)) - 0.5; c = abs(length(z) - 0.25) < 0.095 ? vec3(0.55, 0.05, 0.04) : vec3(0.05, 0.10, 0.30); }                  // red rings on blue
				else if (k > 0.50 && arm < 0.35 && lp.z < -0.02 && abs(lp.x) < 0.16) { vec2 q = (lp.xy - vec2(0.0, 1.25)) / vec2(0.088, 0.10); float d = length(q), an = atan(q.y, q.x), m = 0.0; vec3 ink = 1.0 - sc; if (k < 0.62) m = step(d, 1.0) * step(0.35, fract(d * 2.6 + k * 9.0)); else if (k < 0.74) m = step(d, 0.62 + 0.38 * abs(cos(an * (3.0 + floor(k * 50.0 - 31.0))))) * step(0.30, d); else if (k < 0.86) m = step(abs(q.x), 1.0) * step(abs(q.y), 0.62) * step(0.32, fract(q.y * 2.4 + 0.2)) * step(0.22, hash1(floor(q.x * 7.0) + floor(q.y * 2.4 + 0.2) * 9.0 + s * 40.0)); else m = step(abs(q.y - 0.4 * sin(q.x * 5.0)), 0.16) * step(abs(q.x), 1.0); m *= 0.70 + 0.30 * hash1(floor(lp.x * 260.0) + floor(lp.y * 260.0) * 91.0); c = mix(c, ink, 0.62 * m); }  // worn prints
			}
			c *= 0.55 + 0.56 * lum;
		}
		if (arm < 0.01 && (id == 2) && lp.y > 1.41 && kind != 4 && kind != 10) c *= 0.93; n = weave(n, wp, UV, (nm.rg * 2.0 - 1.0) * 1.15); n = bump(n, wp, folds(lp, s) * (kind == 1 || kind == 3 || kind == 5 || kind == 7 || kind == 11 ? 1.5 : 0.8)); ao = mix(0.35, 1.0, nm.b);
		c *= 1.0 + 0.05 * clamp(2.0 - dist, 0.0, 1.0) * sin(UV.x * 3400.0) * sin(UV.y * 3400.0); sheen = 0.10;
	} else if (id == 3) { float L = dot(tex, vec3(0.3, 0.5, 0.2)), j = hash1(s + 14.0); c = tex * (0.45 + 0.45 * a); if (j < 0.25) c = vec3(L) * vec3(0.20, 0.21, 0.24); else if (j < 0.45) c = tex * 0.38; else if (j < 0.62) c = vec3(L) * vec3(1.05, 0.80, 0.52) * 0.9; else if (j < 0.70) c = vec3(L) * vec3(0.55, 0.58, 0.40); n = weave(n, wp, UV, (nm.rg * 2.0 - 1.0) * 1.25); ao = mix(0.30, 1.0, nm.b); sheen = 0.06; }
	else if (id == 4) { vec3 hc = mix(vec3(0.05, 0.07, 0.15), cs.rgb.gbr * 1.2, hash1(s + 6.0)); c = hc; if (kind == 11) { float r = sin(UV.x * 6.28318 * 46.0); c *= 0.72 + 0.28 * r; n = bump(n, wp, r * 0.0012); if (abs(UV.y - 0.145) < 0.012) c *= 0.5; } else { float seam = abs(fract(UV.x * 6.0 + 0.5) - 0.5) / 6.0; if (UV.y < 0.52) { if (seam < 0.0030) c *= 0.62; else if (abs(seam - 0.007) < 0.0012) c *= 0.85; if (UV.y > 0.485) c *= 0.7; if (hash1(s + 16.0) > 0.45 && lp.z < 0.0) { vec2 e = vec2(lp.x, lp.y - 1.700) / vec2(0.030, 0.022); float d = length(e); if (d < 1.0) c = mix(c, vec3(0.75, 0.72, 0.62), step(0.55, d) + step(d, 0.30)); } } else if (fract((UV.y - 0.6) * 13.0) < 0.10) c *= 0.80; if (!FRONT_FACING) c *= 0.45; }  sheen = 0.05; }
	else if (id == 5) { c = hash1(s + 7.0) > 0.6 ? vec3(0.45) : hash1(s + 7.0) > 0.35 ? vec3(0.05) : cs.rgb.brg * 0.6; if (lp.y < 0.028) c = vec3(0.42); gloss = 0.10; }
	else { if (kind == 3) { c = vec3(0.012); gloss = 0.6; tight = 60.0; } else { c = UV.y > 0.85 ? vec3(0.42, 0.24, 0.04) : hash1(s + 17.0) > 0.5 ? vec3(0.60, 0.03, 0.03) : vec3(0.62); gloss = 0.25; } }
	vec3 l = arena_light(wp, n, TIME); ao *= mix(0.35, 1.0, smoothstep(0.2, 1.5, wp.y - floor(wp.y / 40.0))); if (wp.y > 2.4) ao = 1.0;
	if (id == 1) { vec3 l2 = arena_light(wp, normalize(mix(n, n0, 0.55)), TIME); l = vec3(l2.r, mix(l.gb, l2.gb, 0.35)); l = mix(l, vec3(dot(l, vec3(0.35, 0.50, 0.15))), 0.32); }                                                                                      // light bleeds red under skin
	vec3 sv = vec3(0.0, 9.0, -20.0) - wp; vec3 toS = normalize(sv); float ed = pow(1.0 - max(dot(n0, v), 0.0), 2.5), rim = ed * max(dot(n, toS), 0.0), sp = pow(max(dot(n, normalize(v + toS)), 0.0), tight) * gloss;
	vec3 o = (c + sheen * ed * (0.2 + c)) * l * 1.7 * ao + edge_col(n) * (rim * (id == 0 ? 0.5 : 2.4) + sp * 3.0) * ao * stage_power / (1.0 + 0.004 * dot(sv, sv)) + l * pow(max(dot(n, normalize(v + vec3(0.0, 1.0, 0.0))), 0.0), tight) * gloss * 0.35; o /= 1.0 + 0.45 * max(o.r, max(o.g, o.b));
	if (id == 6 && kind == 3 && UV.x > 0.5 && FRONT_FACING && dot(n, v) > 0.2) o += vec3(0.10, 0.13, 0.17);
	if (ship > 0.01 && lp.x > 0.0 && arm > 0.80 && arm < 0.97) { float q = 1.0 - smoothstep(0.026, 0.038, abs(arm - 0.90)); o = mix(o, mix(vec3(0.5), band_light(wp, s, show_t) * 2.6 + 0.10, ship), q); } ALBEDO = haze(o, dist, wp) + (vec3(0.85, 0.93, 1.0) * 7.0 * flash + held) * smoothstep(0.13, 0.05, length(lp - vec3(0.03, 1.60, -0.14)));      // somebody's camera
}
