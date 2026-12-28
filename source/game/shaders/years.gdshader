shader_type spatial;
render_mode unshaded, shadows_disabled, cull_disabled, fog_disabled;
#include "arena_light.gdshaderinc"
// LED faces of the 2022 cage and booth: four counting digits, then moving colour.
global uniform float show_t; uniform sampler2D art : source_color, filter_linear_mipmap; uniform float year = 2022.0; uniform vec4 hue : source_color = vec4(1.0, 0.08, 0.05, 1.0); uniform float sky = 0.0; uniform float lit = 1.0; varying vec3 wp;
void vertex() { wp = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz; }
void fragment() {
	vec2 uv = UV; vec2 g = vec2(96.0, 72.0), u = (floor(uv * g) + 0.5) / g, f = fract(uv * g) - 0.5; float dot_ = smoothstep(0.55, 0.25, length(f)); float near = clamp(6.0 / length(CAMERA_POSITION_WORLD - wp), 0.0, 1.0); dot_ = mix(0.62, dot_, near);
	float x = u.x * 4.0, i = floor(x), w = pow(10.0, 3.0 - i), dg = mod(floor(floor(year + 0.01) / w), 10.0); vec2 q = vec2(fract(x), (u.y - 0.16) / 0.68); float on = 0.0; if (q.y > 0.0 && q.y < 1.0) on = textureLod(art, vec2((dg + 0.10 + q.x * 0.80) * 0.1, (400.0 + 224.0 * q.y) / 1024.0), 1.0).r;
	vec3 c = hue.rgb * (on * 1.5 + 0.10 + 0.05 * sin(u.y * 40.0 - show_t * 5.0)); float n = sin(u.x * 7.0 + show_t * 0.5 + sin(u.y * 6.0 + show_t * 0.3) * 1.7) * sin(u.y * 8.0 - show_t * 0.4 + sin(u.x * 5.0) * 1.5), n2 = sin(u.x * 17.0 - show_t * 0.7 + n * 3.0) * 0.5 + 0.5;
	vec3 k = mix(vec3(0.10, 0.16, 0.85), vec3(0.75, 0.20, 0.95), n * 0.5 + 0.5) + vec3(0.55, 0.65, 0.8) * smoothstep(0.2, 0.9, n * n2 + 0.25); c = mix(c, k, sky); ALBEDO = haze(c * dot_ * 1.6 * lit, length(CAMERA_POSITION_WORLD - wp), wp);
}
