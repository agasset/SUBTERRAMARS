shader_type canvas_item;
uniform vec2 image_size = vec2(1492.0,1037.0);
uniform vec2 threshold;
uniform vec2 direction;
uniform vec2 tangent;
uniform float half_width = 85.0;
uniform float opening_height = 140.0;
uniform bool cutaway = false;
uniform bool lateral = false;
uniform bool backing_pass = false;
uniform sampler2D floor_mask : filter_linear, repeat_disable;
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
        // Clean open cut: remove all rock in the gallery footprint, not the room floor.
        float across = dot(p,tangent);
        float outward = dot(p,direction);
        float ground = texture(floor_mask,UV).a;
        cut = step(abs(across),half_width) * step(edge_at(across)-3.0,outward);
        cut *= 1.0-step(0.5,ground);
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
        COLOR = mix(original,vec4(0.1,0.9,1.0,original.a),cut*0.8);
    } else {
        COLOR = vec4(original.rgb,original.a*(1.0-cut));
    }
}
