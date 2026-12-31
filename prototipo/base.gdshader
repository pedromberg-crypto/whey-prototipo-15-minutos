shader_type spatial;
render_mode unshaded, cull_disabled, shadows_disabled, depth_draw_never;
// O chão que a peça vai ocupar: miolo claro e cantos marcados.
uniform vec2 tam = vec2(1.0);
uniform vec4 cor : source_color = vec4(1.0);

void fragment() {
	vec2 p = UV * tam;
	vec2 b = min(p, tam - p);
	float beira = 1.0 - step(0.07, min(b.x, b.y));
	float canto = (1.0 - step(0.13, min(b.x, b.y))) * (1.0 - step(0.75, max(b.x, b.y)));
	ALBEDO = cor.rgb;
	ALPHA = max(max(0.34, beira * 0.75), canto);
}
