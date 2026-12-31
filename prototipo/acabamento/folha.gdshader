shader_type spatial;
render_mode cull_disabled, diffuse_lambert, specular_disabled;
// O mato que sobe na cerca: balança mais na ponta.
varying float y;

void vertex() {
	vec3 o = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	y = VERTEX.y;
	VERTEX.z += (sin(TIME * 1.9 + o.x * 2.3 + o.y * 3.0) * 0.6 + sin(TIME * 4.7 + o.x * 7.0) * 0.25) * 0.022 * smoothstep(0.1, 0.9, y);
	VERTEX.x += sin(TIME * 2.3 + o.y * 5.0) * 0.010 * smoothstep(0.1, 0.9, y);
}

void fragment() {
	vec3 c = COLOR.rgb;
	ALBEDO = c * mix(0.6, 1.12, smoothstep(0.0, 1.0, y));
	ROUGHNESS = 1.0;
}
