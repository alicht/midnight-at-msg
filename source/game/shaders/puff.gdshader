shader_type spatial;
render_mode unshaded, blend_mix, depth_draw_never, fog_disabled, cull_disabled;
global uniform vec4 stage_col : source_color; global uniform float house;
varying float a; varying float sd;
void vertex() { float s = length(MODEL_MATRIX[0].xyz); vec4 p = VIEW_MATRIX * vec4(MODEL_MATRIX[3].xyz, 1.0); a = INSTANCE_CUSTOM.r; sd = INSTANCE_CUSTOM.a; p.xy += VERTEX.xy * s; POSITION = PROJECTION_MATRIX * p; }
void fragment() { vec2 u = UV - 0.5; float r = length(u) * 2.0; float n = 0.5 + 0.5 * sin(u.x * 11.0 + sd * 40.0 + sin(u.y * 9.0 + sd * 17.0) * 1.6) * sin(u.y * 10.0 - sd * 23.0); ALBEDO = mix(vec3(0.30, 0.36, 0.42), vec3(0.85, 0.93, 1.0), 0.5 + 0.5 * n) * (0.5 + 0.5 * house); ALPHA = a * smoothstep(1.0, 0.15, r) * (0.55 + 0.45 * n); }
