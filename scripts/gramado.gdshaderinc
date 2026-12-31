// O que o chão e as plantas do gramado têm em comum: a cor da grama e a distância até a construção mais perto.
uniform sampler2D campo : filter_linear, repeat_disable;      // metros até a construção: valor * 3 - 0,5. Negativo: embaixo dela
const float MEIO = 64.0;      // metade do lado do campo, igual a Gramado.LADO / 2
const vec3 RUA = vec3(-4.0, -9.0, 0.95);      // a rua do caminhão: onde começa em x, o meio em z e o afastamento das rodas

float sorte(vec2 p) {
	p = fract(p * vec2(0.1031, 0.1030));
	p += dot(p, p.yx + 33.33);
	return fract((p.x + p.y) * p.x * 7.13);
}

float nuvem(vec2 p) {
	vec2 i = floor(p), f = fract(p);
	f = f * f * (3.0 - 2.0 * f);
	return mix(mix(sorte(i), sorte(i + vec2(1, 0)), f.x), mix(sorte(i + vec2(0, 1)), sorte(i + vec2(1, 1)), f.x), f.y);
}

float longe(vec2 p) {
	return texture(campo, (p + MEIO) / (MEIO * 2.0)).r * 3.0 - 0.5;
}

float rua(vec2 p) {      // metros até o meio da marca de roda mais perto
	return p.x > 50.5 ? 9.0 : abs(abs(p.y - RUA.y) - RUA.z) + max(RUA.x - p.x, 0.0);
}

vec3 cor_grama(vec2 p) {
	float a = nuvem(p * 0.21) * 0.65 + nuvem(p * 0.8 + 7.0) * 0.35;
	vec3 c = mix(vec3(0.400, 0.620, 0.300), vec3(0.490, 0.700, 0.340), smoothstep(0.36, 0.46, a));
	c = mix(c, vec3(0.590, 0.765, 0.390), smoothstep(0.56, 0.64, a));
	return mix(vec3(dot(c, vec3(0.3, 0.59, 0.11))), c, 0.86) * vec3(0.985, 0.945, 0.96);
}

float perto(float d) {      // 1 encostado na construção, 0 onde ninguém pisa
	return 1.0 - smoothstep(0.35, 1.15, d);
}

vec3 pisada(vec3 g, float d) {      // grama seca de tanto passar gente
	return mix(g, vec3(0.800, 0.745, 0.470), perto(d) * 0.78);
}

float terra_ate(vec2 p) {      // até onde a terra sai de baixo da construção
	return (nuvem(p * 2.3) * 0.65 + nuvem(p * 6.1) * 0.35) * 0.3 - 0.02;
}
