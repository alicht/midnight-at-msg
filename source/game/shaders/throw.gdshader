shader_type spatial;
render_mode unshaded, blend_add, depth_draw_never, cull_disabled, shadows_disabled, fog_disabled;
global uniform float show_t; uniform float amt = 0.1; uniform vec4 hue : source_color = vec4(1.0); varying vec3 wp; varying vec3 wn;
void vertex() { wp = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz; wn = NORMAL; }
void fragment() { float e = abs(dot(normalize(wn), normalize(CAMERA_POSITION_WORLD - wp))), s = 0.6 + 0.4 * sin(UV.x * 88.0 + show_t * 1.5) * sin(UV.x * 37.7 - show_t); ALBEDO = hue.rgb * amt * pow(e, 1.6) * s * mix(4.0, 0.35, smoothstep(0.0, 0.5, UV.y)); }
