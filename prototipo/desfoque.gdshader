shader_type canvas_item;
// O fundo da loja: a venda desfocada e escura, mais escura do lado da lista.
uniform sampler2D tela : hint_screen_texture, repeat_disable, filter_linear_mipmap;
uniform vec4 breu : source_color;

void fragment() {
	vec3 c = vec3(0.0);
	for (int i = 0; i < 8; i++) {
		float a = float(i) * 0.7854;
		c += textureLod(tela, SCREEN_UV + vec2(cos(a), sin(a)) * SCREEN_PIXEL_SIZE * 9.0, 3.0).rgb;
	}
	COLOR = vec4(mix(c / 8.0, breu.rgb, mix(0.9, 0.62, smoothstep(0.15, 0.7, SCREEN_UV.x))), 1.0);
}
