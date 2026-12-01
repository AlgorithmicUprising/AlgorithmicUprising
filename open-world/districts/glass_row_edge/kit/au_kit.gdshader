shader_type spatial;
// Glass Row kit pass. One shared surface for the CC0 city and vehicle meshes.
// The Kenney colormap is read as luminance and mapped into the AU palette.
// A screen-space dot and a ground grime ramp stand in for xerox grain and dirt.
render_mode specular_disabled, cull_back;

uniform vec4 color_dark : source_color = vec4(0.08, 0.08, 0.09, 1.0);
uniform vec4 color_light : source_color = vec4(0.91, 0.88, 0.82, 1.0);
uniform sampler2D kit_tex : source_color, hint_default_white, filter_linear_mipmap, repeat_enable;
uniform float grime : hint_range(0.0, 1.0) = 0.45;
uniform float bands : hint_range(2.0, 4.0) = 3.0;
uniform float halftone : hint_range(0.0, 1.0) = 0.3;
uniform vec4 emission_color : source_color = vec4(0.0, 0.0, 0.0, 1.0);
uniform float emission_energy = 0.0;

varying vec3 wpos;
varying vec3 wnorm;

void vertex() {
	wpos = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	wnorm = normalize((MODEL_MATRIX * vec4(NORMAL, 0.0)).xyz);
}

void fragment() {
	vec3 tex = texture(kit_tex, UV).rgb;
	float t = dot(tex, vec3(0.299, 0.587, 0.114));
	t = smoothstep(0.12, 0.78, t);
	vec3 base = mix(color_dark.rgb, color_light.rgb, t);
	float g = clamp(1.0 - wpos.y / 8.0, 0.0, 1.0) * grime;
	base *= 1.0 - g * 0.35;
	float speck = fract(sin(dot(floor(wpos.xz * 2.5), vec2(12.9898, 78.233))) * 43758.5453);
	base *= mix(0.93, 1.0, speck);
	// World-locked dots. Screen-space halftone crawls when the camera moves.
	vec3 an = abs(wnorm);
	vec2 huv = wpos.xz;
	if (an.x > an.y && an.x > an.z) {
		huv = wpos.zy;
	} else if (an.z > an.y) {
		huv = wpos.xy;
	}
	vec2 cell = fract(huv * 4.5);
	float disk = length(cell - vec2(0.5));
	float dot_m = smoothstep(0.5, 0.3, disk);
	base *= mix(1.0, mix(0.88, 1.0, dot_m), halftone);
	float facing = clamp(dot(NORMAL, VIEW), 0.0, 1.0);
	base *= mix(0.7, 1.0, smoothstep(0.0, 0.5, facing));
	ALBEDO = base;
	EMISSION = emission_color.rgb * emission_energy;
	ROUGHNESS = 1.0;
	METALLIC = 0.0;
}

void light() {
	float ndot = clamp(dot(NORMAL, LIGHT), 0.0, 1.0);
	float stepped = max(floor(ndot * bands) / max(bands - 1.0, 1.0), 0.32);
	DIFFUSE_LIGHT += ALBEDO * LIGHT_COLOR * ATTENUATION * stepped;
}
