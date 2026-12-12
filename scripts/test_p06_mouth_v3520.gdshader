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

// A projected opening swept above the actual floor contact, not a rectangle.
float lateral_footprint(vec2 p) {
    float across = dot(p,tangent);
    float t = clamp(across/half_width,-1.0,1.0);
    float edge = t < 0.0 ? mix(0.0,edge_a,-t) : mix(0.0,edge_b,t);
    float outward = dot(p,direction);
    return (1.0-smoothstep(half_width-1.0,half_width+1.0,abs(across))) * smoothstep(edge-10.0,edge-3.0,outward);
}
uniform bool enabled = true;
uniform bool debug_mask = false;
void fragment() {
    vec4 original = texture(TEXTURE, UV);
    vec2 p = UV * image_size - threshold;
    float cut = 0.0;
    float floor_cut = 0.0;
    if (lateral) {
        floor_cut = lateral_footprint(p);
        cut = floor_cut;
        // Sample a vertically projected tunnel volume, tapering the top.
        for (int i=1; i<=16; i++) {
            float f = float(i)/16.0;
            vec2 q = p+vec2(0.0,opening_height*0.55*f);
            float taper = 1.0-0.52*f*f;
            float across = dot(q,tangent);
            float cap = 1.0-smoothstep(half_width*taper-1.0,half_width*taper+1.0,abs(across));
            cut = max(cut,lateral_footprint(q)*cap);
        }
        // Preserve the traversable floor from the original room.
        float ground = texture(floor_mask,UV).a;
        cut *= 1.0-smoothstep(0.15,0.85,ground);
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
        COLOR = vec4(vec3(0.105,0.043,0.022),shadow);
    } else if (debug_mask) {
        COLOR = mix(original,vec4(0.1,0.9,1.0,original.a),cut*0.8);
    } else {
        COLOR = vec4(original.rgb,original.a*(1.0-cut));
    }
}
