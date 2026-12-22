shader_type canvas_item;
render_mode unshaded;

uniform sampler2D rock_texture : source_color, filter_linear_mipmap, repeat_enable;
uniform vec2 view_size = vec2(1440.0, 900.0);
uniform float shaft_width = 440.0;
uniform float scroll = 0.0;
uniform float deck_y = 450.0;
uniform float stone_grade = 0.0;
uniform vec3 rock_tint = vec3(1.0);
uniform bool elevator = true;

float grain(vec2 point) {
    vec2 cell = floor(point);
    vec2 f = fract(point);
    f = f * f * (3.0 - 2.0 * f);
    vec4 keys = vec4(dot(cell, vec2(127.1, 311.7))) + vec4(0.0, 127.1, 311.7, 438.8);
    vec4 corners = fract(sin(keys) * 43758.5453);
    return mix(mix(corners.x, corners.y, f.x), mix(corners.z, corners.w, f.x), f.y);
}

float relief(vec2 point) {
    float folds = grain(point * vec2(0.036, 0.052));
    float layers = grain(vec2(point.x * 0.027, point.y * 0.115 + folds * 1.9));
    return folds * 14.0 + layers * 5.2 + grain(point * vec2(0.20, 0.23)) * 1.8;
}

float wall_depth(vec2 point) {
    float side = abs(point.x) / 72.0;
    return relief(point) + 35.0 * pow(clamp(side, 0.0, 1.2), 3.0);
}

float lamp_reflection(vec3 rock_point, vec3 normal, vec3 emitter) {
    vec3 ray = emitter - rock_point;
    float distance_to_light = length(ray);
    float diffuse = max(dot(normal, ray / max(distance_to_light, 0.001)), 0.0);
    float falloff = 1.0 - smoothstep(13.0, 76.0, distance_to_light);
    return falloff * falloff * (0.25 + 0.75 * diffuse);
}

void fragment() {
    vec2 screen = UV * view_size;
    vec2 point = vec2(screen.x - view_size.x * 0.5, screen.y - scroll) * (144.0 / shaft_width);
    // Break the repeating central panel into offset beds. Both banks follow
    // the same travel as the rock, with independent erosion on either side.
    float bedding = grain(vec2(point.x*0.009,point.y*0.019));
    float course = point.y*0.050 + point.x*0.006 + bedding*1.35;
    float seam = fract(course);
    float ledge = smoothstep(0.0,0.12,seam)*(1.0-smoothstep(0.62,1.0,seam));
    point.x += (bedding-0.5)*12.0;
    float depth = wall_depth(point);
    vec3 normal = normalize(vec3(depth - wall_depth(point + vec2(1.4, 0.0)),
        depth - wall_depth(point + vec2(0.0, 1.4)), 1.4));
    vec3 weights = pow(abs(normal), vec3(12.0));
    weights /= max(dot(weights, vec3(1.0)), 0.0001);
    vec3 position = vec3(point.x + depth * 0.32, point.y * 0.84, depth) * 0.0105;
    vec3 stone = texture(rock_texture, position.zy).rgb * weights.x
        + texture(rock_texture, position.xz).rgb * weights.y
        + texture(rock_texture, position.xy).rgb * weights.z;
    float value = dot(stone, vec3(0.30, 0.55, 0.15));
    stone = mix(stone, value * vec3(1.12, 0.98, 0.83), stone_grade) * rock_tint;
    float light = clamp(dot(normal, normalize(vec3(-0.45, -0.70, 0.75))), 0.0, 1.0);
    float side = sign(point.x);
    float width = 74.0 + (grain(vec2(point.y * 0.043, 6.7+side)) - 0.38) * 14.0 + ledge*3.0;
    float silhouette = 1.0 - smoothstep(width - 1.0, width + 1.0, abs(point.x));
    float fissure = 1.0-smoothstep(0.01,0.09,min(seam,1.0-seam));
    float strata = smoothstep(0.24,0.72,bedding);
    stone *= 1.0+strata*(0.14*ledge-0.53*fissure);
    float edge_shadow = mix(1.0, 0.47, smoothstep(34.0, 79.0, abs(point.x)));
    vec3 lit_rock = stone * (0.15 + 0.16 * light) * edge_shadow;
    if (elevator) {
        float deck = (deck_y - scroll) * (144.0 / shaft_width);
        vec3 rock_point = vec3(point, depth);
        float left = lamp_reflection(rock_point, normal, vec3(-34.0, deck - 23.0, 40.0));
        float right = lamp_reflection(rock_point, normal, vec3(36.0, deck - 12.0, 40.0));
        float spill = max(left, right) + min(left, right) * 0.35;
        lit_rock += stone * vec3(2.55, 1.73, 1.05) * spill;
    } else {
        float spill = 1.0 - smoothstep(25.0, 132.0, abs(screen.y - deck_y));
        lit_rock += stone * vec3(0.34, 0.24, 0.15) * spill * light;
    }
    float flank = abs(point.x)-width;
    float rim = (1.0-smoothstep(0.0,21.0,flank))*smoothstep(-2.0,0.0,flank);
    vec3 background = vec3(0.0314,0.0549,0.0745);
    vec3 bank = mix(background,lit_rock*0.38,rim);
    COLOR = vec4(mix(bank, lit_rock, silhouette), 1.0);
}
