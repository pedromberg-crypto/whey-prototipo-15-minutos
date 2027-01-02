shader_type spatial;
render_mode diffuse_lambert, specular_disabled, cull_disabled;
// A serra como os Andes do Chile: pasto seco no pé, rocha em camadas no meio e neve só no alto, que escorre pelas grotas.
// As cores são de tela, como nos modelos. A malha é a mesma de sempre; aqui os picos sobem e a rocha ganha relevo.
uniform sampler2D rocha : filter_linear_mipmap, repeat_enable;
uniform float neve = 228.0;      // metros de altura em que ela começa
uniform float picos = 0.42;      // quanto os mais altos crescem

varying vec3 mundo;

void vertex() {
	vec3 p = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	VERTEX.y += p.y * picos * smoothstep(90.0, 300.0, p.y);      // as árvores ficam todas abaixo disto
	mundo = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
}

void fragment() {
	vec3 n = normalize(cross(dFdx(mundo), dFdy(mundo)));
	n *= n.y < 0.0 ? -1.0 : 1.0;
	float lado = smoothstep(0.35, 0.65, abs(n.x) / (abs(n.x) + abs(n.z) + 0.001));      // por qual lado a rocha é vista
	vec2 q = mix(mundo.xy, mundo.zy, step(0.5, lado));
	vec4 a = texture(rocha, q / vec2(310.0, 400.0));
	vec4 b = texture(rocha, q / vec2(83.0, 110.0) + 0.37);
	float h = mundo.y;
	float crista = a.b * 0.65 + b.b * 0.35;

	// camadas de rocha: cinza, ocre e um vermelho de ferro, tortas como as da cordilheira
	float camada = h * 0.045 + a.a * 5.0 + (q.x * 0.004);
	vec3 pedra = mix(vec3(0.44, 0.40, 0.39), vec3(0.60, 0.52, 0.44), smoothstep(0.25, 0.75, 0.5 + 0.5 * sin(camada)));
	pedra = mix(pedra, vec3(0.57, 0.40, 0.33), 0.55 * smoothstep(0.55, 0.9, 0.5 + 0.5 * sin(camada * 0.43 + 1.7)));
	pedra *= 0.62 + crista * 0.75;
	vec3 c = mix(COLOR.rgb, pedra, smoothstep(62.0, 120.0, h + (a.a - 0.5) * 70.0 + (0.72 - n.y) * 40.0));

	// neve: começa mais embaixo nas grotas e no que é deitado, e a parede em pé fica nua
	float alto = h + (0.5 - crista) * 95.0 + (a.a - 0.5) * 60.0 + (n.y - 0.62) * 75.0;
	float w = fwidth(alto) + 5.0;
	float tem = smoothstep(neve - w, neve + w, alto);
	vec3 branca = mix(vec3(0.80, 0.87, 0.95), vec3(1.0), smoothstep(0.25, 0.7, crista));
	c = mix(c, branca, tem);

	vec2 v = (a.rg - 0.5) * 1.3 + (b.rg - 0.5) * 0.7;
	v *= mix(1.0, 0.45, tem) * smoothstep(50.0, 120.0, h);
	vec3 t = lado > 0.5 ? vec3(0.0, 0.0, 1.0) : vec3(1.0, 0.0, 0.0);
	n = normalize(n - t * v.x - vec3(0.0, 1.0, 0.0) * v.y);
	NORMAL = normalize((VIEW_MATRIX * vec4(n, 0.0)).xyz);
	ALBEDO = c;
	ROUGHNESS = 1.0;
}
