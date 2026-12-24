shader_type spatial;
render_mode cull_disabled;
uniform sampler2D asphalt_color : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D asphalt_normal : hint_normal, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D asphalt_roughness : filter_linear_mipmap_anisotropic, repeat_enable;
varying vec3 world_position;
void vertex() {
    world_position = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
}
void fragment() {
    vec2 uv = world_position.xz / 3.5;
    ALBEDO = texture(asphalt_color, uv).rgb;
    ROUGHNESS = clamp(texture(asphalt_roughness, uv).r, 0.45, 1.0);
    vec2 slope = texture(asphalt_normal, uv).rg * 2.0 - 1.0;
    NORMAL = normalize(NORMAL + mat3(VIEW_MATRIX) * vec3(slope.x, 0.0, -slope.y) * 0.28);
}
