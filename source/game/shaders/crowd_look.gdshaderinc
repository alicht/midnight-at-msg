// Skin, hair and shirts, chosen the same way at every distance.
const vec3 TONE[12] = vec3[](vec3(0.667, 0.394, 0.263), vec3(0.783, 0.512, 0.366), vec3(0.108, 0.044, 0.021), vec3(0.148, 0.047, 0.023), vec3(0.666, 0.393, 0.262), vec3(0.847, 0.507, 0.349), vec3(0.730, 0.412, 0.262), vec3(0.839, 0.485, 0.349), vec3(0.711, 0.407, 0.263), vec3(0.851, 0.478, 0.308), vec3(0.743, 0.444, 0.303), vec3(0.147, 0.050, 0.022));
vec3 tone_of(int k, float a) { vec3 t = TONE[clamp(k, 0, 11)]; return t.r < 0.3 ? mix(t * 1.9, vec3(0.42, 0.22, 0.13), a * a) : t * mix(vec3(0.88, 0.84, 0.82), vec3(0.62, 0.48, 0.40), a * a); }
vec3 hair_of(float b) { return b > 0.90 ? vec3(0.34, 0.33, 0.32) : mix(vec3(0.030, 0.019, 0.013), vec3(0.34, 0.19, 0.085), b * b * 1.2); }
