shader_type spatial;
render_mode diffuse_lambert, specular_disabled;
// O chão da fazenda: grama em manchas, seca e com terra em volta de cada construção. As cores são de tela, como nos modelos.
#include "gramado.gdshaderinc"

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
	t *= 1.0 - 0.24 * smoothstep(-0.075, -0.045, e);      // sombra da beirada da grama
	vec3 c = mix(t, g, smoothstep(-w, w, e));
	c *= 1.0 + 0.10 * (1.0 - smoothstep(0.0, 0.05, abs(e - 0.035))) * step(0.0, e) * (1.0 - smoothstep(0.05, 0.35, px));
	ALBEDO = c;
	ROUGHNESS = 1.0;
}
