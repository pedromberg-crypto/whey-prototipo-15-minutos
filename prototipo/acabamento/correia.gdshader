shader_type spatial;
render_mode cull_disabled;
// A correia com o acabamento Vivo: borracha com brilho baixo, setas pintadas que o uso gastou e poeira na beirada.
// As medidas são as de prototipo/correia.gdshader. UV.y são os metros desde o começo da linha, e "andou", os que ela já rodou.
uniform sampler2D detalhe : filter_linear_mipmap_anisotropic, repeat_enable;
uniform float andou = 0.0;

void fragment() {
	float x = abs(UV.x - 0.5) * 0.85, u = UV.y - andou, w = fwidth(UV.y);
	vec2 onde = vec2(u, UV.x * 0.85);      // o gasto anda junto com a correia
	vec3 t = texture(detalhe, onde * vec2(0.5, 1.6)).rgb;
	float mancha = texture(detalhe, onde * vec2(0.31, 0.7) + 0.17).b;
	vec3 c = vec3(0.225, 0.245, 0.26) * mix(0.82, 1.18, mancha);
	c *= 1.0 - 0.24 * smoothstep(0.30, 0.42, abs(fract(u * 16.0) - 0.5)) * (1.0 - smoothstep(0.3, 1.0, w * 16.0));
	c += 0.05 * t.g;
	float q = fract((u + x * 0.55) * 2.0) - 0.5, m = w * 2.0 + 0.01;      // uma seta a cada meio metro
	float seta = (1.0 - smoothstep(0.14 - m, 0.14 + m, abs(q))) * (1.0 - smoothstep(0.285, 0.30, x));
	float gasta = smoothstep(0.50, 0.95, texture(detalhe, onde * vec2(1.7, 2.3) + 0.4).b * 0.5 + mancha * 0.5);
	c = mix(c, vec3(0.93, 0.80, 0.47) * mix(0.88, 1.05, mancha), seta * (1.0 - gasta * 0.75));
	c = mix(c, vec3(0.15, 0.165, 0.175), smoothstep(0.35, 0.37, x));
	c = mix(c, vec3(0.52, 0.43, 0.33), smoothstep(0.30, 0.42, x + (mancha - 0.5) * 0.10) * 0.28);      // poeira
	c *= 1.0 - 0.45 * smoothstep(0.36, 0.43, x);      // a sombra da guarda
	ALBEDO = c;
	ROUGHNESS = mix(0.62, 0.85, mancha);
	SPECULAR = 0.35;
}
