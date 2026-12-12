shader_type spatial;
render_mode cull_disabled, unshaded;
uniform sampler2D rock_texture : source_color, filter_nearest, repeat_enable;
uniform sampler2D fog_mask : filter_nearest, repeat_disable;
uniform bool fog_enabled = false;
uniform bool use_texture = true;
uniform vec2 fog_extent = vec2(1.0);
uniform vec4 tint : source_color = vec4(1.0);
uniform vec3 glow = vec3(0.0);
uniform bool floor_surface = false;
uniform bool contact_enabled = false;
uniform vec2 explorer_contact = vec2(0.0);
uniform int lighting_test = 0;
uniform bool helmet_view = false;
uniform int mouth_count = 0;
uniform vec4 mouth_positions[20];
uniform vec4 mouth_axes[20];
uniform int lamp_count = 0;
uniform vec4 lamp_pools[16];
uniform int mineral_count = 0;
uniform vec4 mineral_pools[16];
uniform vec4 mineral_colours[16];
uniform sampler2D weather_map : filter_linear, repeat_disable;
uniform vec2 weather_origin;
uniform vec2 weather_extent = vec2(1.0);
uniform vec3 room_tint = vec3(0.94,0.88,0.82);
uniform float texture_scale = 0.035;
varying vec2 world_xz;
varying vec3 world_pos;
varying vec3 world_normal;
void vertex() {
    world_pos = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
    world_xz = world_pos.xz;
    world_normal = MODEL_NORMAL_MATRIX * NORMAL;
}
void fragment() {
    if (fog_enabled) {
        vec2 mask_uv = world_xz / fog_extent;
        if (any(lessThan(mask_uv, vec2(0.0))) || any(greaterThanEqual(mask_uv, vec2(1.0)))) { discard; }
        if (texture(fog_mask, mask_uv).r < 0.5) { discard; }
    }
    vec3 rock = vec3(1.0);
    if (use_texture) {
        if (floor_surface) {
            rock = texture(rock_texture, world_xz * texture_scale).rgb;
        } else {
            vec3 w = pow(abs(normalize(world_normal)), vec3(12.0));
            w /= max(dot(w, vec3(1.0)), 0.0001);
            vec3 p = world_pos * texture_scale;
            rock = texture(rock_texture, p.zy).rgb * w.x + texture(rock_texture, p.xz).rgb * w.y + texture(rock_texture, p.xy).rgb * w.z;
        }
    }
    ALBEDO = tint.rgb * rock;
    if (floor_surface && contact_enabled) {
        float contact = exp(-dot(world_xz - explorer_contact, world_xz - explorer_contact) / 14.0);
        AO = 1.0 - 0.58 * contact;
        AO_LIGHT_AFFECT = 0.8;
    }
    ROUGHNESS = 1.0;
    vec3 local_glow = vec3(0.0);
    {
        float mouth = 0.0;
        for (int i = 0; i < mouth_count; i++) {
            vec4 source = mouth_positions[i];
            vec2 axis = mouth_axes[i].xy;
            vec2 delta = world_xz - source.xy;
            vec2 d = vec2(dot(delta, axis) / max(source.z, 1.0), dot(delta, vec2(-axis.y, axis.x)) / max(source.w, 1.0));
            mouth = max(mouth, 1.0 - smoothstep(0.0, 1.0, length(d)));
        }
        float lamp = 0.0;
        for (int i = 0; i < lamp_count; i++) {
            vec4 source = lamp_pools[i];
            float d = length(world_xz - source.xy) / max(source.z, 1.0);
            lamp += (1.0 - smoothstep(0.0, 1.0, d)) * source.w;
        }
        lamp = min(lamp, 1.7);
        float surface_fade = floor_surface ? 1.0 : 0.94 * (1.0 - smoothstep(0.0, 92.0, abs(world_pos.y)));
        vec3 warm = vec3(1.0, 0.79, 0.55);
        float lamp_response = (lamp * 0.92) / (1.0 + lamp * 0.52);
        float mouth_response = (mouth * 1.02) / (1.0 + mouth * 0.34);
        float response = (lamp_response + mouth_response) * surface_fade;
        // Softer reflected light so the mouths are readable but not burnt.
        local_glow = warm * rock * response * 1.18;
        if (!helmet_view && use_texture) {
            float exposed = clamp(max(mouth * 0.92, lamp * 0.85), 0.0, 1.0);
            ALBEDO *= mix(0.80, 1.02, exposed);
        }
        if (floor_surface) {
            for (int i = 0; i < mineral_count; i++) {
                vec4 source = mineral_pools[i];
                float d = length(world_xz - source.xy) / max(source.z, 1.0);
                local_glow += mineral_colours[i].rgb * source.w * (1.0 - smoothstep(0.0, 1.0, d));
            }
        }

    }
    // General view uses the original canvas lighting pass, not duplicated local lights.
    vec3 shade = texture(weather_map, (world_xz - weather_origin) / weather_extent).rgb * room_tint;
    // Canvas tint is authored in display colour; spatial rendering may use linear colour.
    if (!OUTPUT_IS_SRGB) { shade = pow(max(shade, vec3(0.0)), vec3(2.2)); }
    ALBEDO = rock * shade;
    EMISSION = vec3(0.0);
}
