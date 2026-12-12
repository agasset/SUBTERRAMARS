shader_type canvas_item;
uniform vec2 image_size = vec2(1536.0,1024.0);
uniform vec2 threshold;
uniform vec2 direction;
uniform vec2 tangent;
uniform float half_width = 85.0;
uniform float opening_height = 180.0;
uniform float wall_thickness = 85.0;
uniform bool cutaway = false;
uniform bool lateral = false;
uniform bool side_volume = false;
uniform bool backing_pass = false;
uniform sampler2D floor_mask : filter_linear, repeat_disable;
uniform sampler2D gallery_tex : filter_linear, repeat_enable;
uniform vec2 ground_a;
uniform vec2 ground_b;
uniform float edge_a = 0.0;
uniform float edge_b = 0.0;
uniform bool enabled = true;
uniform bool debug_mask = false;
void fragment() {
    vec4 original = texture(TEXTURE, UV);
    vec2 p = UV * image_size - threshold;
    float floor_alpha = texture(floor_mask,UV).a;
    // Sweep the vertical portal through the wall, rather than dividing by
    // the nearly zero screen-X span of a lateral portal.
    vec2 chord = ground_b-ground_a;
    float dx = chord.x;
    float safe_dx = (dx < 0.0 ? -1.0 : 1.0)*max(abs(dx),12.0);
    float u = (p.x-ground_a.x)/safe_dx;
    float h = mix(ground_a.y,ground_b.y,clamp(u,0.0,1.0))-p.y;
    float cut = 0.0;
    float sweep = lateral ? wall_thickness : 0.0;
    for (int i=0; i<=48; i++) {
        vec2 q = p-direction*sweep*float(i)/48.0;
        float center_x = (ground_a.x+ground_b.x)*0.5;
        float span = max(abs(dx), lateral ? half_width*0.55 : 12.0);
        float v = (q.x-center_x)/span+0.5;
        float t = dx < 0.0 ? 1.0-v : v;
        float base = mix(ground_a.y,ground_b.y,clamp(t,0.0,1.0));
        float hh = base-q.y;
        float arch = opening_height*(0.50+0.50*sqrt(max(0.0,1.0-pow(clamp(2.0*v-1.0,-1.0,1.0),2.0))));
        float c = smoothstep(-0.02,0.02,v)*(1.0-smoothstep(0.98,1.02,v))*smoothstep(-2.0,1.0,hh)*(1.0-smoothstep(arch-1.0,arch+1.0,hh));
        if (c>cut) { cut=c; h=hh; u=v; }
    }
    if (side_volume) {
        // Project a vertical arched tunnel volume from the ground footprint.
        // Screen Y is the height axis; the gallery itself stays unchanged.
        cut = 0.0;
        h = 0.0;
        u = 0.5;
        for (int j=0; j<=96; j++) {
            float z = opening_height*float(j)/96.0;
            vec2 ground = p+vec2(0.0,z);
            float across = dot(ground,tangent);
            float outward = dot(ground,direction);
            float v = across/max(half_width,1.0);
            float entry = v < 0.0 ? mix(0.0,edge_a,clamp(-v,0.0,1.0)) : mix(0.0,edge_b,clamp(v,0.0,1.0));
            float arch_h = opening_height*(0.50+0.50*sqrt(max(0.0,1.0-v*v)));
            float c = (1.0-smoothstep(0.98,1.02,abs(v))) * smoothstep(entry-3.0,entry+1.0,outward) * (1.0-smoothstep(wall_thickness,wall_thickness+3.0,outward)) * (1.0-smoothstep(arch_h-1.0,arch_h+1.0,z));
            if (c>cut) { cut=c; h=z; u=v*0.5+0.5; }
        }
    }
    if (cutaway) {
        // Foreground is a cutaway: remove the complete obstructing rim along the gallery.
        float across = dot(p,tangent);
        float outward = dot(p,direction);
        float e = across < 0.0 ? mix(0.0,edge_a,clamp(-across/half_width,0.0,1.0)) : mix(0.0,edge_b,clamp(across/half_width,0.0,1.0));
        cut = (1.0-smoothstep(half_width-1.0,half_width+1.0,abs(across)))*smoothstep(e-5.0,e+1.0,outward);
    }
    cut *= 1.0-step(0.5,floor_alpha);
    if (!enabled) { cut=0.0; }
    if (backing_pass) {
        // Project a short tunnel lining inside the opening, not a second copy of the wall.
        // Floor at the threshold is continuous; the upper opening is in shadow.
        vec3 tex = texture(gallery_tex,(UV*image_size)/300.0).rgb;
        float shade = mix(0.12,0.72,1.0-smoothstep(0.0,opening_height*0.65,h));
        float side = smoothstep(0.0,0.22,min(u,1.0-u));
        COLOR = vec4(tex*shade*mix(0.65,1.0,side),original.a*cut);
    } else if (debug_mask) {
        COLOR = mix(original,vec4(0.1,0.9,1.0,original.a),cut*0.65);
        COLOR = mix(COLOR,vec4(1.0,0.08,0.08,original.a),clamp(fwidth(cut)*1.5,0.0,1.0));
    } else {
        COLOR = vec4(original.rgb,original.a*(1.0-cut));
    }
}
