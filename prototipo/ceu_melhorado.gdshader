shader_type sky;
render_mode use_debanding;
// O degradê do céu do jogo, com nuvens de volume pintado (relevo, sombra e beirada acesa), véu alto, disco do sol e brilho no horizonte.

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

// gomos redondos, como os da couve-flor: o meio do ruído vira vinco e o resto estufa
float gomos(vec2 p) {
	float a = abs(textureLod(ruido, p * 4.0 + 0.61, 0.0).r - 0.5);
	float b = abs(textureLod(ruido, p * 9.0 + 0.23, 0.0).r - 0.5);
	return min(a * 3.2, 1.0) * 0.64 + min(b * 3.2, 1.0) * 0.36 - 0.42;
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
			// véu alto e fino, atrás das outras
			vec2 v = EYEDIR.xz / (y + 0.35) * 0.22 + vento;
			float veu = textureLod(ruido, v + 0.17, 0.0).r * textureLod(ruido, v * vec2(2.0, 5.0) + monte(v) * 0.35, 0.0).r;
			cor = mix(cor, nuvem, smoothstep(0.2, 0.6, veu) * 0.25 * smoothstep(0.08, 0.4, y) * forca);
			// a nuvem: o ruído grande dá o lugar e a espessura, os gomos dão o volume
			vec2 p = EYEDIR.xz / (y + 0.22) * 0.16 + vento;
			float perto = smoothstep(0.02, 0.25, y);      // rente ao horizonte o detalhe só tremeria
			float g = gomos(p) * perto;
			float n = monte(p) + g * 0.14;
			float grossa = max(n - cobertura + 0.015, 0.0);
			float a = (1.0 - exp(-grossa * 42.0)) * smoothstep(0.02, 0.16, y) * forca;
			// luz: o relevo dos gomos virado para o sol, e quanto de nuvem há no caminho até ele
			vec2 rumo = normalize(dir_sol.xz + 0.001);
			float relevo = (g - gomos(p + rumo * 0.007) * perto) * 1.4;
			float tapa = max(monte(p + rumo * 0.014) - cobertura, 0.0) + max(monte(p + rumo * 0.034) - cobertura, 0.0);
			float luz = clamp(0.98 - tapa * 2.6 - smoothstep(0.1, 0.34, grossa) * 0.25 + relevo + g * 0.5, 0.0, 1.0);
			vec3 c2 = mix(nuvem_sombra * 0.9, nuvem, luz);
			c2 += cor_sol * pow(d, 10.0) * 0.35 * exp(-grossa * 14.0);      // a beirada acesa contra o sol
			cor = mix(cor, c2, a);
		}
	}
	COLOR = cor;
}
