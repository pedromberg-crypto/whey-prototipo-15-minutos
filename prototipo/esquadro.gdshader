shader_type spatial;
render_mode unshaded, cull_disabled, shadows_disabled, depth_draw_never;
// O quadriculado sutil do chão. As linhas ficam presas ao mundo: só o recorte redondo anda com a mira.
uniform vec2 meio;
uniform vec2 origem;
uniform float forca = 0.0;
uniform float noite = 0.0;      // no escuro o branco aparece mais: a linha enfraquece
varying vec2 chao;

void vertex() {
	chao = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xz;
}

float linhas(vec2 p, float passo, float grossa) {
	vec2 g = p / passo;
	vec2 l = fwidth(g);
	vec2 d = abs(fract(g - 0.5) - 0.5);
	vec2 a = 1.0 - smoothstep(vec2(grossa / passo), vec2(grossa / passo) + l * 1.5, d);
	a *= 1.0 - smoothstep(0.25, 0.7, l);      // de longe as linhas se juntam: somem antes de tremer
	return max(a.x, a.y);
}

void fragment() {
	float some = 1.0 - smoothstep(3.0, 11.0, distance(chao, meio));
	float a = max(linhas(chao - origem, 0.5, 0.007) * 0.11, linhas(chao - origem, 1.0, 0.011) * 0.29);
	ALBEDO = vec3(1.0, 1.0, 0.94);
	ALPHA = a * some * forca * mix(1.0, 0.58, noite);
}
