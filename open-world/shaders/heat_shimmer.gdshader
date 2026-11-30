shader_type canvas_item;

uniform sampler2D screen_tex : hint_screen_texture, filter_linear_mipmap;

void fragment() {
	float wave = sin(SCREEN_UV.y * 90.0 + TIME * 2.2) * 0.0015;
	vec3 c = texture(screen_tex, SCREEN_UV + vec2(wave, 0.0)).rgb;
	COLOR = vec4(c * vec3(1.04, 0.97, 0.88), 0.22);
}
