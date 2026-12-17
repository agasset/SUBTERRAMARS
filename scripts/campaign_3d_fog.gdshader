shader_type spatial;
render_mode cull_disabled;
uniform sampler2D rock_texture : source_color, filter_nearest_mipmap_anisotropic, repeat_enable;
uniform sampler2D fog_mask : filter_linear, repeat_disable;
uniform bool fog_enabled = false;
uniform bool use_texture = true;
uniform vec2 fog_extent = vec2(1.0);
uniform vec4 tint : source_color = vec4(1.0);
uniform vec3 glow = vec3(0.0);
uniform bool floor_surface = false;
uniform bool cool_material = false;
uniform vec3 cool_portal_colour = vec3(0.68, 0.86, 1.0);
uniform bool gallery_floor_hidden = false;
uniform bool contact_enabled = false;
uniform vec2 explorer_contact = vec2(0.0);
uniform int lighting_test = 0;
uniform bool helmet_view = false;
uniform float portal_floor_strength = 0.0;
uniform vec2 headlamp_origin;
uniform vec2 headlamp_axis;
uniform float headlamp_strength = 0.0;
uniform bool base_lights_enabled = false;
uniform vec2 base_access_light;
uniform vec2 base_equipment_light;
uniform bool lift_light_enabled = false;
uniform vec2 lift_light_position;
uniform int mouth_count = 0;
uniform vec4 mouth_positions[20];
uniform vec4 mouth_axes[20];
uniform int lamp_count = 0;
uniform vec4 lamp_pools[16];
uniform int mineral_count = 0;
uniform vec4 mineral_pools[16];
uniform vec4 mineral_colours[16];
uniform float texture_scale = 0.035;
uniform float stone_grade = 0.0;
uniform float rock_detail = 0.0;
uniform float wall_bounce = 0.0;
uniform bool oxide_wall_lighting = false;
varying vec2 world_xz;
varying vec3 world_pos;
varying vec3 world_normal;
void vertex() {
    world_pos = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
    world_xz = world_pos.xz;
    world_normal = MODEL_NORMAL_MATRIX * NORMAL;
}
void fragment() {
    if (gallery_floor_hidden) { discard; }
    float fog_visibility = 1.0;
    if (fog_enabled) {
        vec2 mask_uv = world_xz / fog_extent;
        if (any(lessThan(mask_uv, vec2(0.0))) || any(greaterThanEqual(mask_uv, vec2(1.0)))) { discard; }
        fog_visibility = smoothstep(0.5, 0.95, texture(fog_mask, mask_uv).r);
        if (fog_visibility <= 0.0) { discard; }
    }
    vec3 rock = vec3(1.0);
    if (use_texture) {
        if (floor_surface) {
            rock = texture(rock_texture, world_xz * texture_scale).rgb;
        } else {
            vec3 w = pow(abs(normalize(world_normal)), vec3(mix(12.0, 6.0, min(1.0, rock_detail * 5.0))));
            w /= max(dot(w, vec3(1.0)), 0.0001);
            vec3 p = world_pos * texture_scale;
            rock = texture(rock_texture, p.zy).rgb * w.x + texture(rock_texture, p.xz).rgb * w.y + texture(rock_texture, p.xy).rgb * w.z;
        }
    }
    float stone_value = dot(rock, vec3(0.30, 0.55, 0.15));
    vec3 neutral_stone = stone_value * vec3(1.12, 0.98, 0.83);
    rock = mix(rock, neutral_stone, stone_grade);
    rock *= 1.0 + rock_detail * (smoothstep(0.10, 0.65, stone_value) * 2.0 - 0.65);
    ALBEDO = tint.rgb * rock;
    if (floor_surface && contact_enabled) {
        float contact = exp(-dot(world_xz - explorer_contact, world_xz - explorer_contact) / 14.0);
        AO = 1.0 - 0.58 * contact;
        AO_LIGHT_AFFECT = 0.8;
    }
    ROUGHNESS = cool_material ? 0.68 : 1.0;
    vec3 portal_floor_glow = vec3(0.0);
    vec3 reflected_wall_light = vec3(0.0);
    vec3 local_glow = vec3(0.0);
    vec3 mineral_reflection = vec3(0.0);
    {
        float mouth = 0.0;
        float ground_beam = 0.0;
        for (int i = 0; i < mouth_count; i++) {
            vec4 source = mouth_positions[i];
            vec2 axis = mouth_axes[i].xy;
            vec2 delta = world_xz - source.xy;
            vec2 d = vec2(dot(delta, axis) / max(source.z, 1.0), dot(delta, vec2(-axis.y, axis.x)) / max(source.w, 1.0));
            mouth = max(mouth, 1.0 - smoothstep(0.0, 1.0, length(d)));
            if (!helmet_view && floor_surface) {
                vec2 from_threshold = world_xz - mouth_axes[i].zw;
                float width = max(1.0, source.z / 2.35);
                float forward = dot(from_threshold, axis) / width;
                float side = abs(dot(from_threshold, vec2(-axis.y, axis.x))) / width;
                float spread = mix(0.23, 1.10, clamp(forward / 6.4, 0.0, 1.0));
                float core = 1.0 - smoothstep(spread * 0.18, spread, side);
                float fade = smoothstep(-0.15, 0.04, forward) * (1.0 - smoothstep(1.45, 6.4, forward));
                ground_beam = max(ground_beam, core * fade);
            }
        }
        if (!helmet_view && floor_surface) {
            vec3 beam_colour = cool_material ? cool_portal_colour : vec3(1.0, 0.68, 0.34);
            portal_floor_glow = mix(rock, vec3(0.39), 0.28) * beam_colour * ground_beam * portal_floor_strength * (cool_material ? 1.35 : 1.85);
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
        if (!helmet_view && wall_bounce > 0.0) {
            float low_wall = 1.0 - smoothstep(1.0, 37.0, max(0.0, world_pos.y));
            vec3 reflected_tint = cool_material
                ? vec3(1.0, 0.86, 0.66) * lamp_response + cool_portal_colour * mouth_response * portal_floor_strength
                : warm * (lamp_response + mouth_response * portal_floor_strength);
            reflected_wall_light = mix(rock, vec3(0.32), 0.30) * reflected_tint * low_wall * wall_bounce * 1.64;
        }
        // Softer reflected light so the mouths are readable but not burnt.
        local_glow = warm * rock * response * 1.18;
        if (!helmet_view && use_texture) {
            float exposed = clamp(max(mouth * 0.92, lamp * 0.85), 0.0, 1.0);
            ALBEDO *= mix(0.80, 1.02, exposed);
        }
        if (!helmet_view) {
            for (int i = 0; i < mineral_count; i++) {
                vec4 source = mineral_pools[i];
                vec3 delta = vec3(world_xz - source.xy, world_pos.y * 1.4);
                float intensity = 1.0 - smoothstep(0.0, 1.0, length(delta) / max(source.z, 1.0));
                mineral_reflection += mineral_colours[i].rgb * intensity * source.w;
            }
            mineral_reflection *= mix(rock, vec3(0.46), 0.62);
        }
        if (helmet_view && floor_surface) {
            for (int i = 0; i < mineral_count; i++) {
                vec4 source = mineral_pools[i];
                float d = length(world_xz - source.xy) / max(source.z, 1.0);
                local_glow += mineral_colours[i].rgb * source.w * (1.0 - smoothstep(0.0, 1.0, d));
            }
        }

    }
    // General view uses the original canvas lighting pass, not duplicated local lights.
    if (!helmet_view) { ALBEDO = tint.rgb * rock; }
    if (!helmet_view && wall_bounce > 0.0) {
        float wall_height = max(0.0, world_pos.y);
        float lower_grade = mix(1.32, 0.72, smoothstep(0.0, 28.0, wall_height));
        ALBEDO *= lower_grade * mix(1.0, 0.34, smoothstep(19.0, 62.0, wall_height));
    }
    vec3 equipment_glow = vec3(0.0);
    if (floor_surface && !helmet_view && use_texture) {
        vec2 headlamp_delta = world_xz - headlamp_origin;
        float reach = dot(headlamp_delta, headlamp_axis);
        float side = abs(dot(headlamp_delta, vec2(-headlamp_axis.y, headlamp_axis.x)));
        float spread = 5.0 + max(reach, 0.0) * 0.42;
        float headlamp = smoothstep(0.0, 4.0, reach) * (1.0 - smoothstep(12.0, 48.0, reach))
            * (1.0 - smoothstep(spread * 0.20, spread, side)) * headlamp_strength;
        float near_fill = (1.0 - smoothstep(3.0, 29.0, length(headlamp_delta))) * headlamp_strength;
        vec3 headlamp_glow = mix(rock, vec3(0.42), 0.45) * vec3(0.90, 0.95, 1.0) * max(headlamp, near_fill * 0.85) * 1.35;
        vec3 base_glow = vec3(0.0);
        if (base_lights_enabled) {
            float access = 1.0 - smoothstep(2.0, 27.0, distance(world_xz, base_access_light));
            float equipment = 1.0 - smoothstep(1.0, 20.0, distance(world_xz, base_equipment_light));
            base_glow = mix(rock, vec3(0.32), 0.5) * (vec3(1.0, 0.64, 0.32) * access * 1.03
                + vec3(0.26, 0.72, 0.90) * equipment * 0.72);
        }
        if (lift_light_enabled) {
            float lift = 1.0 - smoothstep(2.0, 20.0, distance(world_xz, lift_light_position));
            base_glow += mix(rock, vec3(0.35), 0.5) * vec3(1.0, 0.72, 0.35) * lift * 0.98;
        }
        equipment_glow = headlamp_glow + base_glow;
    }
    // Oxidized caves: directional surface response using procedural world normals.
    if (oxide_wall_lighting && !floor_surface && !helmet_view && use_texture) {
        vec3 n = normalize(world_normal);
        vec2 delta = world_xz - headlamp_origin;
        float forward = dot(delta, headlamp_axis);
        float side = abs(dot(delta, vec2(-headlamp_axis.y, headlamp_axis.x)));
        float spread = 5.0 + max(forward, 0.0) * 0.52;
        vec3 to_helmet = vec3(-delta.x, 7.0 - world_pos.y, -delta.y);
        float incidence = abs(dot(n, normalize(to_helmet + vec3(0.0001))));
        float beam = smoothstep(0.0, 3.0, forward) * (1.0 - smoothstep(18.0, 58.0, length(to_helmet)))
            * (1.0 - smoothstep(spread * 0.18, spread, side)) * headlamp_strength;
        vec3 wall_light = vec3(0.90, 0.95, 1.0) * beam * mix(0.18, 1.0, incidence) * 1.15;
        for (int i = 0; i < lamp_count; i++) {
            vec4 source = lamp_pools[i];
            vec3 ray = vec3(source.x - world_xz.x, 7.0 - world_pos.y, source.y - world_xz.y);
            float attenuation = 1.0 - smoothstep(0.0, 1.0, length(ray) / max(source.z, 1.0));
            wall_light += vec3(1.0, 0.79, 0.55) * attenuation * source.w * mix(0.12, 0.75, abs(dot(n, normalize(ray + vec3(0.0001)))));
        }
        if (base_lights_enabled) {
            wall_light += vec3(1.0, 0.64, 0.32) * (1.0 - smoothstep(2.0, 32.0, length(vec3(world_xz - base_access_light, world_pos.y - 7.0)))) * 0.6;
            wall_light += vec3(0.26, 0.72, 0.90) * (1.0 - smoothstep(2.0, 24.0, length(vec3(world_xz - base_equipment_light, world_pos.y - 7.0)))) * 0.4;
        }
        equipment_glow += rock * min(wall_light, vec3(1.35));
    }
    EMISSION = equipment_glow + mineral_reflection + portal_floor_glow + reflected_wall_light + glow
        + ((helmet_view || (cool_material && floor_surface)) ? local_glow : vec3(0.0));
    ALBEDO *= fog_visibility;
    EMISSION *= fog_visibility;
}
