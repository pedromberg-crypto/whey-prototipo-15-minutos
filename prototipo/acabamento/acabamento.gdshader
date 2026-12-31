shader_type spatial;
render_mode cull_disabled;      // há peças de uma parede só, vistas pelos dois lados
// O acabamento das peças. nivel 0: limpo. nivel 1: artesanal, com veio, riscos, gasto nos cantos e poeira no pé.
// O que vem em cada vértice está explicado em producao/3d/blender/acabamento.py.
uniform sampler2D detalhe : filter_linear_mipmap_anisotropic, repeat_enable;      // R = veio, G = riscos, B = manchas
uniform float nivel = 0.0;
uniform float acesa = 0.9;      // o brilho das lâmpadas

varying vec3 mundo;

void vertex() {
	mundo = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
}

void fragment() {
	vec3 c = COLOR.rgb;
	float claro = UV2.x;
	float k = 1.0 - UV2.y;      // o Blender guarda a altura da textura ao contrário
	float tipo = floor(k + 0.04);
	float canto = clamp((k - tipo) / 0.9, 0.0, 1.0);
	bool luz = tipo > 2.5;
	bool metal = tipo > 1.5 && !luz;
	float uso = COLOR.a;      // 1 = bem gasto, 0 = novo
	bool madeira = tipo > 0.5 && !metal;
	vec3 t = texture(detalhe, UV).rgb;
	vec3 m = texture(detalhe, UV * 0.37 + 0.31).rgb;
	float aspero = metal ? 0.36 : 0.82;
	float liga = metal ? 0.12 : 0.0;
	if (nivel < 0.5) {
		c *= mix(0.95, 1.05, m.b);
		c *= 1.0 + 0.16 * canto;      // o canto macio pega a luz
	} else {
		if (madeira) {
			c *= mix(0.66, 1.16, t.r) * mix(0.92, 1.06, m.b);
			c = mix(c, c * 1.32 + 0.06, canto * smoothstep(0.25, 0.7, m.b) * 0.8);
			aspero = 0.9;
		} else if (metal) {
			c *= mix(mix(1.02, 0.88, uso), mix(1.07, 1.05, uso), m.b);
			c = mix(c, vec3(0.93, 0.95, 0.95), t.g * mix(0.12, 0.6, uso));
			c = mix(c, vec3(0.58, 0.37, 0.25), smoothstep(0.80, 0.95, m.b * 0.72 + (1.0 - claro) * 0.42 - (1.0 - uso) * 0.4) * 0.6);      // ferrugem onde a água para
			aspero = clamp(0.30 + 0.34 * m.b * mix(0.35, 1.0, uso) - t.g * 0.2, 0.15, 1.0);
			liga = mix(0.18, 0.12, uso);
		} else {
			c *= mix(mix(0.985, 0.91, uso), mix(1.01, 1.05, uso), m.b) * mix(mix(0.995, 0.96, uso), mix(1.0, 1.03, uso), t.r);
			float lasca = smoothstep(0.70, 0.80, canto * 0.36 + t.b * 0.55 - (1.0 - uso) * 0.32) + smoothstep(0.955, 0.985, t.b - (1.0 - uso) * 0.1);
			vec3 embaixo = mix(vec3(0.44, 0.46, 0.46), vec3(0.52, 0.39, 0.29), step(0.5, m.b));      // chapa e zarcão
			lasca = clamp(lasca, 0.0, 1.0);
			c = mix(c, embaixo, lasca * 0.85);
			c = mix(c, c * 1.2 + 0.05, t.g * 0.35);
			aspero = mix(0.74, 0.92, m.b);
		}
		float pe = 1.0 - smoothstep(0.02, 0.62, mundo.y + (m.b - 0.5) * 0.45);
		c = mix(c, vec3(0.62, 0.485, 0.35), pe * mix(0.22, 0.55, uso));
		aspero = mix(aspero, 0.95, pe);
	}
	float s = mix(claro, claro * claro, nivel * 0.5 * uso);
	s = mix(s, 1.0, (1.0 - uso) * 0.42 * nivel);
	c *= mix(mix(vec3(0.60, 0.56, 0.62), vec3(0.50, 0.45, 0.50), nivel), vec3(1.0), s);
	if (luz) {
		c = COLOR.rgb;
		EMISSION = c * acesa;
	}
	ALBEDO = c;
	ROUGHNESS = aspero;
	METALLIC = liga;
	SPECULAR = metal ? 0.6 : 0.28;
	AO = claro;
	AO_LIGHT_AFFECT = 0.15;
}
