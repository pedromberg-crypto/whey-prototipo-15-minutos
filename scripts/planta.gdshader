shader_type spatial;
render_mode cull_disabled, diffuse_lambert, specular_disabled;
// Moita, flor, pedra e torrão do gramado. Encolhem em cima da terra e longe da câmera, e as folhas balançam com o vento.
#include "gramado.gdshaderinc"

uniform float some = 42.0;      // metros da câmera em que a planta termina de sumir
uniform bool dura = false;      // pedra e torrão: não balançam e podem ficar na terra

varying vec3 cor;

void vertex() {
	vec3 o = MODEL_MATRIX[3].xyz;
	float d = longe(o.xz);
	float ate = terra_ate(o.xz);
	float k = dura ? step(0.03, d) : smoothstep(ate, ate + 0.12, d) * smoothstep(0.55, 0.75, rua(o.xz)) * mix(1.0, 0.35, perto(d));
	k *= 1.0 - smoothstep(some * 0.7, some, distance(o, CAMERA_POSITION_WORLD));
	float alto = VERTEX.y;
	VERTEX *= k;
	cor = COLOR.rgb;
	if (COLOR.r + COLOR.g + COLOR.b > 2.985) {      // branco puro: folha, com a cor do chão embaixo dela
		cor = pisada(cor_grama(o.xz), d) * mix(0.94, 1.17, clamp(alto / 0.26, 0.0, 1.0)) * (0.95 + 0.1 * sorte(floor(o.xz * 31.0)));
	}
	if (!dura) {
		mat4 volta = inverse(MODEL_MATRIX);
		vec3 m = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
		float v = sin(TIME * 1.7 + o.x * 0.55 + o.z * 0.4) * 0.5 + sin(TIME * 3.1 + o.x * 1.9) * 0.2;
		m.xz += vec2(v, v * 0.5) * alto * alto * 0.55 * k;
		VERTEX = (volta * vec4(m, 1.0)).xyz;
	}
}

void fragment() {
	if (!dura) {
		NORMAL = normalize((VIEW_MATRIX * vec4(0.0, 1.0, 0.0, 0.0)).xyz);      // a mesma luz do chão
	}
	ALBEDO = cor;
	ROUGHNESS = 1.0;
}
