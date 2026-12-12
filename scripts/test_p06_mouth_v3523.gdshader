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
        // A projected upright arch, independent of the gallery strip.
        vec2 a = ground_a;
        vec2 b = ground_b;
        float dx = b.x-a.x;
        float span = max(abs(dx)*0.5,half_width*0.40);
        float mid = (a.x+b.x)*0.5;
        float slope = clamp((b.y-a.y)/(abs(dx)>1.0 ? dx : (dx<0.0 ? -1.0 : 1.0)),-2.5,2.5);
        float across = (p.x-mid)/span;
        float base = (a.y+b.y)*0.5 + slope*(p.x-mid);
        float h = base-p.y;
        float top = opening_height*(0.45+0.55*sqrt(max(0.0,1.0-across*across)));
        cut = (1.0-smoothstep(0.97,1.01,abs(across)))*smoothstep(-3.0,1.0,h)*(1.0-smoothstep(top-1.0,top+1.0,h));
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
        COLOR = mix(original,vec4(0.1,0.9,1.0,original.a),cut*0.8);
    } else {
        COLOR = vec4(original.rgb,original.a*(1.0-cut));
    }
}
