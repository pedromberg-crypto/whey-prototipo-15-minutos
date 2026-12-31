shader_type spatial;
render_mode blend_mix, depth_draw_never, cull_back, diffuse_lambert, specular_disabled, shadows_disabled;
// O vidro das janelas do cano: quase some de frente, e aparece na beirada e no brilho de cima.
void fragment() {
	float f = 1.0 - clamp(dot(NORMAL, VIEW), 0.0, 1.0);
	vec3 n = (INV_VIEW_MATRIX * vec4(NORMAL, 0.0)).xyz;
	float luz = smoothstep(0.80, 0.86, n.y) * (1.0 - smoothstep(0.93, 0.96, n.y));
	ALBEDO = mix(vec3(0.62, 0.80, 0.82), vec3(1.0), luz);
	ALPHA = max(mix(0.10, 0.62, f * f), luz * 0.75);
	ROUGHNESS = 1.0;
}
