shader_type spatial;
render_mode cull_disabled;
uniform sampler2D asphalt_color : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D asphalt_normal : hint_normal, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D asphalt_roughness : filter_linear_mipmap_anisotropic, repeat_enable;
uniform int finish = 0; // asphalt, concrete, or traffic paint
uniform vec4 pigment : source_color = vec4(0.88, 0.77, 0.46, 1.0);
varying vec3 world_position;
void vertex() {
    world_position = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
}
void fragment() {
    vec2 p = world_position.xz;
    vec2 uv = p / (finish == 1 ? 2.0 : 3.0);
    vec3 scan = texture(asphalt_color, uv).rgb;
    float rough = texture(asphalt_roughness, uv).r;
    vec2 grain = texture(asphalt_normal, uv).rg * 2.0 - 1.0;
    float patch = texture(asphalt_roughness, p / 17.0).r;
    if (finish == 1) {
        // Saw cuts every three metres, softened over the pixel footprint.
        vec2 edge = abs(fract(p / 3.0 + 0.5) - 0.5) * 3.0;
        float joint = 1.0-smoothstep(0.006, 0.012+length(fwidth(p)), min(edge.x,edge.y));
        ALBEDO = scan * mix(0.98,0.52,joint);
        ROUGHNESS = clamp(0.68 + rough*0.22,0.65,0.94);
    } else {
        vec3 aggregate = mix(scan, vec3(dot(scan,vec3(.2126,.7152,.0722))), 0.58);
        ALBEDO = aggregate * mix(0.88,1.12,patch) + vec3(.013,.012,.011);
        ROUGHNESS = clamp(rough*.65 + patch*.19 + .17,.42,.96);
        if (finish == 2) {
            float wear = texture(asphalt_roughness, uv*2.7).r;
            float coverage = smoothstep(.18,.65,wear*.7+patch*.3);
            ALBEDO = mix(ALBEDO,pigment.rgb,.82*coverage);
            ROUGHNESS = mix(ROUGHNESS,.57,coverage);
        }
    }
    NORMAL = normalize(NORMAL + mat3(VIEW_MATRIX)*vec3(grain.x,0.0,-grain.y)*0.20);
}
