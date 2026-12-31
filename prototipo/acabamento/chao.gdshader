shader_type spatial;
render_mode diffuse_lambert, specular_disabled;
// Teste de acabamento: igual a scripts/chao.gdshader, com nivel 0 limpo, 1 artesanal e 2 vivo.
// O chão da fazenda: grama em manchas, seca e com terra em volta de cada construção. As cores são de tela, como nos modelos.
#include "res://scripts/gramado.gdshaderinc"
uniform float nivel = 0.0;
uniform sampler2D detalhe : filter_linear_mipmap_anisotropic, repeat_enable;

varying vec3 mundo;

void vertex() {
	mundo = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
}

void fragment() {
	vec2 p = mundo.xz;
	float px = max(fwidth(p.x), fwidth(p.y));      // tamanho do ponto da tela no chão: o detalhe some de longe
	float d = longe(p);
	vec3 g = cor_grama(p);
	// riscos de folha, só de perto
	vec2 q = p * vec2(7.0, 4.5);
	q.x += floor(q.y) * 0.37;
	vec2 f = fract(q) - 0.5;
	float s = sorte(floor(q));
	float risco = (1.0 - smoothstep(0.05, 0.09, abs(f.x + (s - 0.5) * 0.5) + max(f.y, -0.2) * 0.12)) * step(abs(f.y), 0.36) * step(0.62, s);
	g *= 1.0 + risco * (s > 0.8 ? 0.10 : -0.09) * (1.0 - smoothstep(0.008, 0.035, px));
	g = pisada(g, d + (nuvem(p * 1.7) - 0.5) * 0.5);
	// marcas de roda na rua do caminhão
	float r = rua(p) - 0.24 - nuvem(p * 1.6) * 0.2 - nuvem(p * 5.0) * 0.1;
	g = mix(g, vec3(0.700, 0.705, 0.430), (1.0 - smoothstep(0.0, 0.7, r)) * 0.55);
	// terra
	float e = min(d - terra_ate(p), r);
	float w = max(px, 0.012);
	vec3 t = mix(vec3(0.672, 0.507, 0.345), vec3(0.722, 0.554, 0.381), smoothstep(0.42, 0.56, nuvem(p * 3.1) * 0.6 + nuvem(p * 9.0) * 0.4));
	vec3 m = texture(detalhe, p * 0.21).rgb;
	vec3 n = texture(detalhe, p * 0.93 + 0.4).rgb;
	float perto_da_peca = 1.0 - smoothstep(0.0, 1.1, d);
	vec3 c;
	if (nivel < 0.5) {
		float larga = 0.16;      // passagem suave
		float x = smoothstep(-larga, larga, e + (n.b - 0.5) * 0.16);
		t *= mix(0.94, 1.05, m.b);
		c = mix(t, mix(g, vec3(0.735, 0.665, 0.42), (1.0 - smoothstep(0.0, 0.30, e)) * 0.5), x);
	} else {
		// terra batida: manchas, grão e o caminho gasto na volta da máquina
		t = mix(vec3(0.63, 0.465, 0.315), vec3(0.80, 0.635, 0.455), smoothstep(0.15, 0.85, m.b * 0.6 + n.b * 0.4));
		t *= mix(0.88, 1.08, texture(detalhe, p * 3.1).b);
		// pisadas: pares de marcas ovais, cada uma virada para um lado
		vec2 qp = p * 2.1;
		vec2 ip = floor(qp);
		float sp = sorte(ip + 3.0);
		float gira = sp * 6.28;
		vec2 fp = mat2(vec2(cos(gira), sin(gira)), vec2(-sin(gira), cos(gira))) * (fract(qp) - 0.5);
		float sola = 1.0 - smoothstep(0.09, 0.15, length(fp * vec2(1.0, 0.46)));
		t *= 1.0 - 0.15 * sola * step(0.42, sp) * (1.0 - smoothstep(0.02, 0.07, px));
		// a grama não acaba de uma vez: entra em tufos na terra
		float x = smoothstep(-0.07, 0.07, e + (n.b - 0.5) * 0.36 + (texture(detalhe, p * 2.7).b - 0.5) * 0.16);
		vec3 seca = mix(g, vec3(0.66, 0.60, 0.36) * mix(0.85, 1.1, n.b), (1.0 - smoothstep(0.0, 0.62, e)) * 0.62);
		c = mix(t, seca * mix(0.93, 1.05, n.b), x);
		// pedrinhas
		vec2 qs = p * 5.3;
		vec2 is = floor(qs);
		float ss = sorte(is * 1.7);
		vec2 fs = fract(qs) - 0.5 - (vec2(sorte(is + 9.0), sorte(is + 21.0)) - 0.5) * 0.5;
		float rs = length(fs * vec2(1.0, 1.0 + ss)) - 0.07 - ss * 0.10;
		float tem = step(0.66, ss) * (1.0 - x) * (1.0 - smoothstep(0.02, 0.06, px));
		c *= 1.0 - 0.32 * tem * (1.0 - smoothstep(0.0, 0.09, length(fs - vec2(0.03, 0.04)) - 0.09 - ss * 0.10));
		c = mix(c, mix(vec3(0.60, 0.57, 0.52), vec3(0.79, 0.76, 0.70), clamp(0.5 - fs.y * 4.0, 0.0, 1.0)), tem * (1.0 - smoothstep(-0.012, 0.012, rs)));
		c *= 1.0 - 0.09 * perto_da_peca * (1.0 - x);
	}
	c *= 1.0 - (nivel < 0.5 ? 0.26 : 0.30) * (1.0 - smoothstep(-0.12, 0.38, d));      // a sombra de contato no pé das peças
	ALBEDO = c;
	ROUGHNESS = 1.0;
}
