shader_type spatial;
render_mode blend_mix, depth_prepass_alpha, cull_back, unshaded, shadows_disabled;
// A linha que ainda não foi construída. Verde quando dá, vermelha quando não dá. As setas andam para o lado em que a coisa vai.
uniform vec3 cor = vec3(0.35, 0.85, 0.35);
uniform bool setas = false;

void fragment() {
	vec3 n = (INV_VIEW_MATRIX * vec4(NORMAL, 0.0)).xyz;
	float luz = 0.68 + 0.32 * clamp(n.y * 0.8 + n.x * 0.25 + 0.2, 0.0, 1.0);
	float beira = pow(1.0 - clamp(dot(NORMAL, VIEW), 0.0, 1.0), 2.0);
	vec3 c = cor * luz;
	float a = 0.78;
	if (setas) {
		float q = abs(fract((UV.y - TIME * 0.8 + abs(UV.x - 0.5) * 0.47) * 2.0) - 0.5);
		float s = (1.0 - smoothstep(0.12, 0.16, q)) * (1.0 - smoothstep(0.33, 0.35, abs(UV.x - 0.5)));
		c = mix(cor * 0.5, vec3(1.0), s);
		a = mix(0.72, 0.95, s);
	}
	ALBEDO = mix(c, vec3(1.0), beira * 0.45);
	ALPHA = min(1.0, a + beira * 0.3);
}
