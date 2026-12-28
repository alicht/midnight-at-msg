// Light-up wristbands, New Year's Eve 2017: the bowl becomes an ocean. Mostly blue, with cyan crests and a few sea-green bands, as in the stills.
vec3 band_light(vec3 p, float s, float t) {
	float w = 0.5 + 0.5 * sin(length(p.xz - vec2(0.0, -20.0)) * 0.24 - t * 1.5 + sin(p.x * 0.09 + t * 0.3) * 1.8), w2 = 0.5 + 0.5 * sin(atan(p.z, p.x) * 5.0 + t * 0.7 + p.y * 0.2); float g = fract(s * 57.31);
	vec3 c = mix(vec3(0.004, 0.030, 0.85), vec3(0.008, 0.17, 0.95), smoothstep(0.55, 1.0, w)); c = mix(c, vec3(0.01, 0.62, 0.34), step(0.93 - 0.20 * w2, g) * 0.8); c = mix(c, vec3(0.75, 0.9, 1.0), smoothstep(0.985, 1.0, w) * 0.4);
	return c * (0.30 + 0.95 * w * w) * (0.75 + 0.25 * sin(t * 3.0 + g * 40.0));
}
