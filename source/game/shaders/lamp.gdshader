shader_type spatial;
render_mode unshaded, fog_disabled;
global uniform float house; varying vec3 c;
void vertex() { c = COLOR.rgb; }
void fragment() { ALBEDO = c * min(house * house, 1.1); }
