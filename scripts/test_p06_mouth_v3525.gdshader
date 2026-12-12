shader_type canvas_item;
uniform vec2 image_size = vec2(1536.0,1024.0);
uniform vec2 threshold;
uniform vec2 direction;
uniform vec2 tangent;
uniform float half_width = 85.0;
uniform float opening_height = 140.0;
uniform bool cutaway = false;
uniform bool lateral = false;
uniform bool backing_pass = false;
uniform sampler2D floor_mask : filter_linear, repeat_disable;
uniform vec2 ground_a;
uniform vec2 ground_b;
uniform float edge_a = 0.0;
uniform float edge_b = 0.0;

// The contact line follows the measured floor edge, independently of the gallery heading.
float edge_at(float across) {
    float t = clamp(across / max(half_width,1.0),-1.0,1.0);
    return t < 0.0 ? mix(0.0,edge_a,-t) : mix(0.0,edge_b,t);
}
float lateral_footprint(vec2 p, float fraction) {
    float across = dot(p,tangent);
    float outward = dot(p,direction);
    float edge = edge_at(across);
    float span = half_width * sqrt(max(0.0,1.0-fraction*fraction));
    return (1.0-smoothstep(span-2.0,span+1.0,abs(across))) * smoothstep(edge-5.0,edge+2.0,outward);
}
uniform bool enabled = true;
uniform bool debug_mask = false;
void fragment() {
    vec4 original = texture(TEXTURE, UV);
    vec2 p = UV * image_size - threshold;
    float cut = 0.0;
    float floor_cut = 0.0;
    if (lateral) {
        // Project a tunnel volume through the full wall thickness. Each
        // sample is a ground-plane position lifted vertically in screen space.
        // Gallery axis and width remain authoritative.
        for (int i = 0; i <= 64; i++) {
            float h = opening_height * float(i) / 64.0;
            vec2 ground = p + vec2(0.0,h);
            float across = dot(ground,tangent);
            float outward = dot(ground,direction);
            float u = across / max(half_width,1.0);
            float roof = opening_height * (0.50 + 0.50 * sqrt(max(0.0,1.0-u*u)));
            float inside = (1.0-smoothstep(half_width-1.0,half_width+1.0,abs(across)));
            inside *= smoothstep(edge_at(across)-8.0,edge_at(across)+1.0,outward);
            inside *= 1.0-smoothstep(roof-2.0,roof+2.0,h);
            cut = max(cut,inside);
        }
        // Never erase the existing walkable room floor.
        cut *= 1.0-step(0.5,texture(floor_mask,UV).a);
    } else if (cutaway) {
        float across = abs(dot(p,tangent));
        float outward = dot(p,direction);
        cut = (1.0-smoothstep(half_width-1.0,half_width+1.0,across))*smoothstep(-2.0,2.0,outward);
    } else {
        // Arch in the projected vertical wall, NOT a strip along the gallery.
        float x = p.x / max(abs(tangent.x),0.38);
        float h = -p.y + x * tangent.y * sign(tangent.x);
        float top = opening_height * (0.50 + 0.50*sqrt(max(0.0,1.0-pow(clamp(x/half_width,-1.0,1.0),2.0))));
        cut = (1.0-smoothstep(half_width-1.0,half_width+1.0,abs(x))) * smoothstep(-3.0,1.0,h) * (1.0-smoothstep(top-1.0,top+1.0,h));
    }
    if (!enabled) { cut = 0.0; }
    if (backing_pass) {
        // Dark tunnel interior above its floor, visible only inside the perforation.
        float shadow = cut*(1.0-floor_cut)*original.a;
        COLOR = vec4(original.rgb * vec3(0.27,0.23,0.20),shadow);
    } else if (debug_mask) {
        float edge = clamp(fwidth(cut)*1.5,0.0,1.0);
        COLOR = mix(original,vec4(0.1,0.9,1.0,original.a),cut*0.65);
        COLOR = mix(COLOR,vec4(1.0,0.08,0.08,original.a),edge);
    } else {
        COLOR = vec4(original.rgb,original.a*(1.0-cut));
    }
}
