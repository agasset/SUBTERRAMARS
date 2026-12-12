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
uniform bool backing_pass = false;
uniform sampler2D floor_mask : filter_linear, repeat_disable;
uniform sampler2D gallery_tex : filter_linear, repeat_enable;
uniform vec2 ground_a;
uniform vec2 ground_b;
uniform vec2 outer_a;
uniform vec2 outer_b;
uniform float edge_a = 0.0;
uniform float edge_b = 0.0;
uniform bool enabled = true;
uniform bool debug_mask = false;
void fragment() {
    vec4 original = texture(TEXTURE, UV);
    vec2 p = UV * image_size - threshold;
    float floor_alpha = texture(floor_mask,UV).a;
    // One local portal, with continuous parameters throughout the rear/side rotation.
    // No sweep toward the sprite silhouette (which is NOT the ground-plane wall).
    vec2 chord = ground_b-ground_a;
    float dx = chord.x;
    float side_mix = 1.0-smoothstep(0.20,0.78,abs(direction.y));
    // Preserve the rear solution. On side walls keep the projected base
    // sloped, instead of flattening it to the centre of the gallery.
    float span = mix(max(abs(dx),12.0),max(half_width*1.35,12.0),side_mix);
    float center_x = (ground_a.x+ground_b.x)*0.5;
    float u = (p.x-center_x)/span+0.5;
    float t = dx < 0.0 ? 1.0-u : u;
    float rear_base = mix(ground_a.y,ground_b.y,clamp(t,0.0,1.0));
    // Retain the measured slope over the widened lateral aperture.
    float base = rear_base;
    float h = base-p.y;
    float x = clamp(2.0*u-1.0,-1.0,1.0);
    float arch = opening_height*mix(1.0,0.82,side_mix)*(0.50+0.50*sqrt(max(0.0,1.0-x*x)));
    float cut = smoothstep(-0.02,0.02,u)*(1.0-smoothstep(0.98,1.02,u))*smoothstep(-2.0,1.0,h)*(1.0-smoothstep(arch-1.0,arch+1.0,h));
    // For side-facing portals, use the actual four ground corners. The
    // interpolated cross-section is evaluated at each pixel's ground ray.
    // Rear-facing arches retain the previous calculation.
    float lateral_mix = 1.0-smoothstep(0.10,0.28,abs(direction.y));
    float side_floor = 0.0;
    float side_height = 0.0;
    if (!cutaway && lateral_mix > 0.0) {
        float side_cut = 0.0;
        // Project the volume connecting the two cross-sections. All
        // four corners are relative to the very same threshold.
        // Screen-space vertical is (0,-1); q is its ground-plane foot.
        for (int j=0; j<=90; j++) {
            float z = opening_height*float(j)/90.0;
            vec2 q = p+vec2(0.0,z);
            float across = dot(q,tangent);
            float v = clamp(across/(2.0*half_width)+0.5,0.0,1.0);
            float x_arc = 2.0*v-1.0;
            // Do not use pow(x_arc,2): negative bases are undefined in GLSL.
            float arch_h = opening_height*(0.50+0.50*sqrt(max(0.0,1.0-x_arc*x_arc)));
            vec2 inner = mix(ground_a,ground_b,v);
            vec2 outer = mix(outer_a,outer_b,v);
            float ri = dot(inner,direction);
            float ro = max(ri,dot(outer,direction));
            float r = dot(q,direction);
            float c = (1.0-smoothstep(half_width-1.0,half_width+1.0,abs(across)))
                *smoothstep(ri-2.0,ri+1.0,r)
                *(1.0-smoothstep(ro,ro+3.0,r))
                *(1.0-smoothstep(arch_h-2.0,arch_h+2.0,z));
            if (j==0) { side_floor = c; }
            if (c>0.5 && side_height==0.0) { side_height=z; }
            side_cut=max(side_cut,c);
        }
        // Keep the rear arc exactly as before outside the lateral sector.
        cut=smoothstep(0.48,0.52,mix(cut,side_cut,lateral_mix));
        h=mix(h,side_height,lateral_mix);
    }
    if (cutaway) {
        // Foreground is a cutaway: remove the complete obstructing rim along the gallery.
        float across = dot(p,tangent);
        float outward = dot(p,direction);
        float e = across < 0.0 ? mix(0.0,edge_a,clamp(-across/half_width,0.0,1.0)) : mix(0.0,edge_b,clamp(across/half_width,0.0,1.0));
        cut = (1.0-smoothstep(half_width-1.0,half_width+1.0,abs(across)))*smoothstep(e-5.0,e+1.0,outward);
    }
    if (!cutaway) {
        // Keep a continuous rock margin above every visible aperture.
        float roof_guard = 1.0;
        for (int j=1; j<=6; j++) {
            vec2 test_uv = UV-vec2(0.0,float(j)*8.0/image_size.y);
            roof_guard = min(roof_guard, step(0.0,test_uv.y)*step(0.8,texture(TEXTURE,clamp(test_uv,vec2(0.0),vec2(1.0))).a));
        }
        cut *= roof_guard;
        // The ground-level passage must remain open even at the outer silhouette,
        // where the roof guard intentionally rejects the projected upper arch.
        cut = max(cut, side_floor*lateral_mix);
    }
    cut *= 1.0-step(0.5,floor_alpha);
    if (!enabled) { cut=0.0; }
    if (backing_pass) {
        // Project a short tunnel lining inside the opening, not a second copy of the wall.
        // Floor at the threshold is continuous; the upper opening is in shadow.
        vec3 tex = texture(gallery_tex,(UV*image_size)/300.0).rgb;
        float shade = mix(0.12,0.72,1.0-smoothstep(0.0,opening_height*0.65,h));
        float side = smoothstep(0.0,0.22,min(u,1.0-u));
        float lining = mix(1.0,smoothstep(2.0,18.0,h),1.0-smoothstep(0.10,0.28,abs(direction.y)));
        vec4 rear_lining = vec4(tex*shade*mix(0.65,1.0,side),original.a*cut*lining);
        // Keep the ground-plane gallery visible through the bottom of the
        // portal; use existing rock pixels for the recessed upper lining.
        float rock_shade = mix(0.34,0.10,smoothstep(0.0,opening_height,side_height));
        vec4 side_lining = vec4(original.rgb*rock_shade,original.a*cut*(1.0-smoothstep(0.01,0.5,side_floor)));
        COLOR = mix(rear_lining,side_lining,lateral_mix);
        COLOR.a *= 1.0-side_floor*lateral_mix;
    } else if (debug_mask) {
        COLOR = mix(original,vec4(0.1,0.9,1.0,original.a),cut*0.65);
        COLOR = mix(COLOR,vec4(1.0,0.08,0.08,original.a),clamp(fwidth(cut)*1.5,0.0,1.0));
    } else {
        COLOR = vec4(original.rgb,original.a*(1.0-cut));
    }
}
