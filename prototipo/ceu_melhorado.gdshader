shader_type sky;
render_mode use_debanding;
// O degradê do céu do jogo, com nuvens de duas cores, disco do sol e brilho no horizonte.

uniform vec3 topo : source_color;
uniform vec3 horizonte : source_color;
uniform vec3 nuvem : source_color;
uniform vec3 nuvem_sombra : source_color;
uniform vec3 cor_sol : source_color;
uniform vec3 dir_sol;
uniform float brilho = 0.0;
uniform float forca = 1.0;
uniform float cobertura = 0.56;
uniform vec2 vento;
uniform sampler2D ruido : repeat_enable, filter_linear_mipmap;

float monte(vec2 p) {
	// o 3 é inteiro para o desenho fechar a volta à meia-noite
	return textureLod(ruido, p, 0.0).r * 0.72 + textureLod(ruido, p * 3.0 + 0.37, 0.0).r * 0.28;
}

void sky() {
	float y = EYEDIR.y;
	float c = 1.0 - acos(clamp(y, 0.0, 1.0)) / (PI * 0.5);
	vec3 cor = mix(horizonte, topo, clamp(1.0 - pow(1.0 - c, 1.0 / 0.15), 0.0, 1.0));
	if (y < 0.0) {
		cor = mix(horizonte, horizonte * 0.6, clamp(-y * 6.0, 0.0, 1.0));
	}
	if (!AT_CUBEMAP_PASS) {
		float d = max(dot(EYEDIR, dir_sol), 0.0);
		float acima = smoothstep(-0.02, 0.03, y);
		cor += cor_sol * (pow(d, 14.0) * 0.4 * brilho + pow(d, 220.0) * 0.35) * acima;
		cor = mix(cor, mix(cor_sol, vec3(1.0), 0.5), smoothstep(0.9983, 0.9988, d) * acima);
		if (y > 0.02) {
			vec2 p = EYEDIR.xz / (y + 0.22) * 0.16 + vento;
			float n = monte(p);
			float a = smoothstep(cobertura, cobertura + 0.035, n) * smoothstep(0.02, 0.16, y) * forca;
			float luz = smoothstep(-0.03, 0.03, n - monte(p + normalize(dir_sol.xz + 0.001) * 0.018));
			cor = mix(cor, mix(nuvem_sombra, nuvem, luz), a);
		}
	}
	COLOR = cor;
}
