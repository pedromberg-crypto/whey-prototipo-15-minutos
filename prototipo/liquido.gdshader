shader_type spatial;
render_mode cull_disabled, diffuse_lambert, specular_disabled;
// O leite nas janelas do cano. UV.y são os metros desde o começo da linha, e UV.x, em volta do cano (0,5 em cima).
uniform float andou = 0.0;
uniform float frente = 100000.0;      // até que metro o leite já chegou, na primeira vez
uniform vec3 cor = vec3(0.984, 0.969, 0.918);
uniform vec3 sombra = vec3(0.886, 0.902, 0.886);

void vertex() {
	float topo = 1.0 - smoothstep(0.12, 0.3, abs(UV.x - 0.5));
	VERTEX.y += topo * (sin((UV.y - andou) * TAU * 2.0) * 0.010 + sin((UV.y - andou * 1.5) * TAU * 4.0) * 0.004);
}

void fragment() {
	if (UV.y > frente) {
		discard;
	}
	float u = UV.y - andou, g = UV.x;
	float a = sin(u * TAU + sin(g * TAU * 2.0) * 1.3) + 0.7 * sin(u * TAU * 3.0 + g * 19.0) + 0.45 * sin(u * TAU * 5.0 - g * 31.0);
	float w = fwidth(a) + 0.03;
	vec3 c = mix(cor, sombra, smoothstep(0.45 - w, 0.45 + w, a) * 0.75);
	c = mix(c, vec3(1.0), smoothstep(-1.15 + w, -1.15 - w, a));
	ALBEDO = c;
	EMISSION = c * 0.22;
	ROUGHNESS = 1.0;
}
