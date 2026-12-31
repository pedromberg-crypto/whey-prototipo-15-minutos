shader_type spatial;
render_mode cull_disabled, diffuse_lambert, specular_disabled;
// Moita, flor, pedra e torrão do gramado. Encolhem em cima da terra e longe da câmera, e as folhas balançam com o vento.
#include "res://scripts/gramado.gdshaderinc"
uniform float nivel = 0.0;      // teste de acabamento: 0 limpo, 1 artesanal, 2 vivo
uniform sampler2D detalhe;

uniform float some = 42.0;      // metros da câmera em que a planta termina de sumir
uniform float cheio = 42.0;     // até aqui aparecem todas; depois, cada uma some na sua vez
uniform float rala = 1.0;
uniform bool dura = false;      // pedra e torrão: não balançam e podem ficar na terra

varying vec3 cor;

void vertex() {
	vec3 o = MODEL_MATRIX[3].xyz;
	float d = longe(o.xz);
	float ate = terra_ate(o.xz);
	float k = dura ? step(0.03, d) : smoothstep(ate, ate + 0.12, d) * smoothstep(0.55, 0.75, rua(o.xz)) * mix(1.0, 0.35, perto(d));
	float ate_onde = mix(some, min(cheio, some), pow(INSTANCE_CUSTOM.r, rala));
	k *= 1.0 - smoothstep(ate_onde * 0.7, ate_onde, distance(o, CAMERA_POSITION_WORLD));
	float alto = VERTEX.y;
	VERTEX *= k;
	if (nivel > 1.5 && !dura) {
		VERTEX *= 1.18;
	}
	cor = COLOR.rgb;
	if (COLOR.r + COLOR.g + COLOR.b > 2.985) {      // branco puro: folha, com a cor do chão embaixo dela
		cor = pisada(cor_grama(o.xz), d) * mix(0.94, 1.17, clamp(alto / 0.26, 0.0, 1.0)) * (0.95 + 0.1 * sorte(floor(o.xz * 31.0)));
	}
	cor *= dura ? 1.0 : mix(0.66, 1.10, smoothstep(0.0, 0.24, alto));      // o pé da moita fica na sombra
	if (!dura) {
		float v = sin(TIME * 1.7 + o.x * 0.55 + o.z * 0.4) * 0.5 + sin(TIME * 3.1 + o.x * 1.9) * 0.2;
		if (nivel > 1.5) {      // rajadas que atravessam o campo
			float r = sin(TIME * 0.9 - o.x * 0.16 + o.z * 0.07);
			v = v * 1.35 + max(r, 0.0) * 1.1 + sin(TIME * 6.0 + o.x * 3.0) * 0.12;
		}
		float y = VERTEX.y * length(MODEL_MATRIX[1].xyz);
		// a planta só gira e aumenta por igual: a volta da matriz é a transposta dividida pelo tamanho ao quadrado
		VERTEX += vec3(v, 0.0, v * 0.5) * y * alto * 0.55 * mat3(MODEL_MATRIX) / dot(MODEL_MATRIX[1].xyz, MODEL_MATRIX[1].xyz);
	}
}

void fragment() {
	if (!dura) {
		NORMAL = normalize((VIEW_MATRIX * vec4(0.0, 1.0, 0.0, 0.0)).xyz);      // a mesma luz do chão
	}
	ALBEDO = cor;
	ROUGHNESS = 1.0;
}
