// How the audience moves: shared by the detailed and the distant figures. ARMV = (arm sway, distance down the arm 0..1, hand 1.2).
global uniform float show_t; global uniform vec4 lane_a; global uniform vec4 lane_b;
void part_for(vec4 l, vec3 root, inout vec3 wp) { if (l.w > 0.001 && root.y < 0.5) { float d = root.x - l.x, k = smoothstep(l.y - 1.6, l.y - 0.2, root.z) * (1.0 - smoothstep(l.z + 0.2, l.z + 1.6, root.z)) * l.w; wp.x += (d >= 0.0 ? 1.0 : -1.0) * max(1.20 - abs(d), 0.0) * 0.96 * k; } }   // 2023: the floor opens for the parade
uniform bool detail = true; uniform bool clap = false;
varying vec3 wp; varying vec3 wn; varying vec3 lp; varying flat vec4 cs; varying vec3 mk; varying float arm;
global uniform vec4 hole; global uniform float pop; varying flat float flash; global uniform vec4 torch; varying flat vec3 held;
void vertex() {
	float s = INSTANCE_CUSTOM.a; float ph = s * 6.283 * 7.0; float e = (0.35 + 0.65 * hash1(s + 3.0)) * (0.7 + 0.9 * hype);
	float beat = TIME * 4.4 + floor(ph) * 0.35; vec3 v = VERTEX; float k = clamp(v.y / 1.6, 0.0, 1.0);
	if (detail && ARMV.y < 0.01 && v.y > 1.40) {                       // heads nod and turn on the neck
		float w = smoothstep(1.42, 1.54, v.y), p = (sin(beat) * 0.13 * e + 0.04) * w, t = sin(beat * 0.23 + ph) * 0.35 * w; vec3 q = v - vec3(0.0, 1.46, 0.0);
		q = vec3(q.x, q.y * cos(p) + q.z * sin(p), -q.y * sin(p) + q.z * cos(p)); q = vec3(q.x * cos(t) + q.z * sin(t), q.y, -q.x * sin(t) + q.z * cos(t)); { float r = (hash1(s + 12.0) - 0.5) * 0.22 * w + sin(beat * 0.5 + ph) * 0.05 * w; q = vec3(q.x * cos(r) - q.y * sin(r), q.x * sin(r) + q.y * cos(r), q.z); } v = q + vec3(0.0, 1.46, 0.0);
	}
	if (clap) v.x += sign(v.x) * ARMV.x * ARMV.x * (0.10 * abs(sin(beat * 0.5)) - 0.004);
	v.y += abs(sin(beat)) * 0.045 * e * step(0.2, v.y); v.x += sin(beat * 0.5 + ph) * 0.045 * e * k * k;
	held = torch.rgb * torch.a * step(0.955, hash1(s * 5.0 + 2.3)) * (0.75 + 0.25 * sin(TIME * (3.0 + 5.0 * hash1(s + 31.0)) + ph));      // lighters, later phones, held up in the dark
	flash = 0.0; if (pop < 12.0) {                                    // the hit: a jump that runs from the stage to the back row, and cameras going off
		vec3 r0 = MODEL_MATRIX[3].xyz; float d = pop - length(r0 - vec3(0.0, 2.0, -20.0)) / 38.0, en = smoothstep(0.0, 0.12, d) * exp(-max(d, 0.0) * 0.42) * (0.45 + 0.75 * hash1(s + 21.0)); v.y += en * 0.42 * abs(sin(max(d, 0.0) * 5.0 + hash1(s + 5.0) * 0.8)) * step(0.05, v.y);
		flash = step(0.05, d) * step(0.93, hash1(s * 3.0 + 1.7)) * smoothstep(0.09, 0.0, abs(d - 0.15 - 4.5 * hash1(s + 8.0)));
	}
	float sw = clap ? 0.2 : 1.0; v.x += sin(beat + ph) * 0.13 * e * ARMV.x * sw; v.z += cos(beat * 0.8 + ph) * 0.09 * e * ARMV.x * sw;
	if (glass.a > 0.001) {                                            // everyone turns round to watch the hourglass, not all at once
		vec3 fw = -MODEL_MATRIX[2].xyz; vec2 to = vec2(0.0, 25.6) - MODEL_MATRIX[3].xz; float da = atan(to.x, to.y) - atan(fw.x, fw.z); da = (fract(da / 6.28318 + 0.5) - 0.5) * 6.28318; da *= smoothstep(INSTANCE_CUSTOM.a * 0.5, INSTANCE_CUSTOM.a * 0.5 + 0.5, glass.a); float dc = cos(da), ds = sin(da);
		v = vec3(v.x * dc + v.z * ds, v.y, -v.x * ds + v.z * dc); NORMAL = vec3(NORMAL.x * dc + NORMAL.z * ds, NORMAL.y, -NORMAL.x * ds + NORMAL.z * dc);
	}
	if (abs(MODEL_MATRIX[3].x - hole.x) < hole.z && abs(MODEL_MATRIX[3].z - hole.y) < hole.w) v = vec3(0.0, -30.0, 0.0);
	wp = (MODEL_MATRIX * vec4(v, 1.0)).xyz; vec3 root = (MODEL_MATRIX * vec4(0.0, 0.0, 0.0, 1.0)).xyz;       // people step aside for the player
	vec2 away = root.xz - player_pos.xz; float ad = length(away) + 0.001; if (abs(root.y - player_pos.y) < 1.0) wp.xz += away / ad * max(1.15 - ad, 0.0) * 0.95;
	vec2 fwd = normalize(vec2(0.0, -20.5) - player_pos.xz), rt = vec2(-fwd.y, fwd.x); float ah = dot(away, fwd), sl = dot(away, rt); if (abs(root.y - player_pos.y) < 1.0) wp.xz += rt * (sl / (abs(sl) + 0.05)) * max(0.92 - abs(sl), 0.0) * smoothstep(-0.10, 0.20, ah) * smoothstep(5.0, 3.0, ah);     // whoever is right in front leans out of your sightline
	part_for(lane_a, root, wp); part_for(lane_b, root, wp);
	wn = normalize(mat3(MODEL_MATRIX) * NORMAL); lp = VERTEX; cs = INSTANCE_CUSTOM; mk = COLOR.rgb; arm = ARMV.y; POSITION = PROJECTION_MATRIX * VIEW_MATRIX * vec4(wp, 1.0);
}
