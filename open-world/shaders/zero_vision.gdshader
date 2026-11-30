shader_type canvas_item;

uniform sampler2D screen_tex : hint_screen_texture, filter_linear_mipmap;
uniform vec3 ink : source_color = vec3(0.72, 1.0, 0.32);

void fragment() {
	vec3 c = texture(screen_tex, SCREEN_UV).rgb;
	float edge = length(dFdx(c)) + length(dFdy(c));
	float line = smoothstep(0.015, 0.16, edge);
	COLOR = vec4(ink * line, line * 0.92);
}
