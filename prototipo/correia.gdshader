shader_type spatial;
render_mode cull_disabled, diffuse_lambert, specular_disabled;
// A correia da esteira. UV.y são os metros desde o começo da linha, e "andou", os metros que ela já rodou.
uniform float andou = 0.0;

void fragment() {
	float x = abs(UV.x - 0.5) * 0.85, u = UV.y - andou, w = fwidth(UV.y);
	vec3 c = vec3(0.245, 0.27, 0.285);
	c *= 1.0 - 0.16 * smoothstep(0.30, 0.42, abs(fract(u * 16.0) - 0.5)) * (1.0 - smoothstep(0.3, 1.0, w * 16.0));
	float q = fract((u + x * 0.55) * 2.0) - 0.5, m = w * 2.0 + 0.01;      // uma seta a cada meio metro
	c = mix(c, vec3(0.95, 0.843, 0.541), (1.0 - smoothstep(0.14 - m, 0.14 + m, abs(q))) * (1.0 - smoothstep(0.285, 0.30, x)));
	c = mix(c, vec3(0.17, 0.19, 0.20), smoothstep(0.35, 0.37, x));
	ALBEDO = c;
	ROUGHNESS = 1.0;
}
