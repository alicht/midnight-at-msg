shader_type spatial;
render_mode unshaded, blend_add, depth_draw_never, shadows_disabled, fog_disabled, cull_disabled;
#include "wrist.gdshaderinc"
global uniform float show_t; global uniform float ship; varying vec3 c;
void vertex() {                                                      // one glowing point per fan, never smaller than about two pixels
	vec3 p = MODEL_MATRIX[3].xyz; float s = INSTANCE_CUSTOM.a, ph = s * 44.0; p += vec3(sin(show_t * 2.2 + ph) * 0.16, abs(sin(show_t * 2.2 + ph)) * 0.08, cos(show_t * 1.7 + ph) * 0.08); vec4 q = VIEW_MATRIX * vec4(p, 1.0); float d = -q.z, fade = smoothstep(11.0, 14.5, length(q.xyz));
	float px = 2.0 * d / (PROJECTION_MATRIX[1][1] * VIEWPORT_SIZE.y), r = max(0.105, px * 1.9); c = band_light(p, s, show_t) * min(ship * 3.0, 1.0) * fade * 1.25; q.xy += VERTEX.xy * r * 1.6 * step(0.01, ship * fade); POSITION = PROJECTION_MATRIX * q;
}
void fragment() { float r = length(UV - 0.5) * 2.0; ALBEDO = c * (smoothstep(0.55, 0.25, r) + 0.35 * pow(max(1.0 - r, 0.0), 2.0)); }
