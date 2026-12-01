shader_type spatial;
// Glass Row kit pass. One shared surface for the CC0 city and vehicle meshes.
// The Kenney colormap is read as luminance and mapped into the AU palette.
// A screen-space dot and a ground grime ramp stand in for xerox grain and dirt.
render_mode specular_disabled, cull_back;

uniform vec4 color_dark : source_color = vec4(0.08, 0.08, 0.09, 1.0);
uniform vec4 color_light : source_color = vec4(0.91, 0.88, 0.82, 1.0);
uniform sampler2D kit_tex : source_color, hint_default_white, filter_linear_mipmap, repeat_enable;
uniform float use_tex : hint_range(0.0, 1.0) = 1.0;
uniform float grime : hint_range(0.0, 1.0) = 0.65;
uniform float bands : hint_range(2.0, 4.0) = 3.0;
uniform float halftone : hint_range(0.0, 1.0) = 0.62;
uniform vec4 emission_color : source_color = vec4(0.0, 0.0, 0.0, 1.0);
uniform float emission_energy = 0.0;

varying vec3 wpos;
varying vec3 wnorm;

void vertex() {
	wpos = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	wnorm = normalize((MODEL_MATRIX * vec4(NORMAL, 0.0)).xyz);
}

float xerox_hash(vec2 p) {
	return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5453);
}

void fragment() {
	float t = 1.0;
	if (use_tex > 0.5) {
		vec3 tex = texture(kit_tex, UV).rgb;
		t = dot(tex, vec3(0.299, 0.587, 0.114));
		t = smoothstep(0.08, 0.72, t);
	}
	// Crushed blacks, paper highlights.
	t = pow(t, 1.35);
	vec3 base = mix(color_dark.rgb, color_light.rgb, t);
	vec3 an = abs(wnorm);
	vec2 huv = wpos.xz;
	if (an.x > an.y && an.x > an.z) {
		huv = wpos.zy;
	} else if (an.z > an.y) {
		huv = wpos.xy;
	}
	// Dirt at the base, soot toward the parapet, streaks under the sills.
	float ground = smoothstep(2.4, 0.0, wpos.y);
	base *= 1.0 - ground * grime * 0.72;
	float soot = smoothstep(5.5, 16.0, wpos.y) * (1.0 - an.y);
	base *= 1.0 - soot * 0.4;
	if (an.y < 0.55) {
		float column = xerox_hash(vec2(floor(huv.x * 5.0), 0.0));
		float run = smoothstep(0.78, 0.96, column) * smoothstep(4.2, 0.15, wpos.y);
		base *= 1.0 - run * 0.55;
	}
	// Toner speckle, stable in world space.
	float toner = xerox_hash(floor(huv * 16.0));
	base *= mix(0.62, 1.0, toner);
	// Coarse photocopy dots. World locked, so the camera does not crawl them.
	vec2 cell = fract(huv * 2.6);
	float disk = length(cell - vec2(0.5));
	// Dark toner dots on the paper, not bright holes.
	float ink = smoothstep(0.4, 0.08, disk);
	base *= mix(1.0, 0.4, ink * halftone);
	float facing = clamp(dot(NORMAL, VIEW), 0.0, 1.0);
	base *= mix(0.62, 1.0, smoothstep(0.0, 0.45, facing));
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
