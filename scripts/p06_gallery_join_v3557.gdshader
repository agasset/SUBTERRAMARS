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

uniform sampler2D module_floor : filter_linear, repeat_disable;
uniform sampler2D module_art : filter_linear, repeat_disable;
uniform vec2 module_origin;
uniform vec2 module_size = vec2(1888.0,790.0);

uniform sampler2D surface_map : filter_nearest, repeat_disable;
uniform sampler2D portal_ground : filter_linear, repeat_disable;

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
    float lateral_ground_mix = 1.0-smoothstep(0.20,0.65,abs(direction.y));
    // Extend only the lower edge into the floor boundary, not the roof.
    float sill_overlap = mix(0.0,12.0,lateral_ground_mix);
    float h = base-p.y;
    float x = clamp(2.0*u-1.0,-1.0,1.0);
    float arch = opening_height*mix(1.0,0.82,side_mix)*(0.50+0.50*sqrt(max(0.0,1.0-x*x)));
    float cut = smoothstep(-0.02,0.02,u)*(1.0-smoothstep(0.98,1.02,u))*smoothstep(-2.0-sill_overlap,1.0-sill_overlap,h)*(1.0-smoothstep(arch-1.0,arch+1.0,h));
    // For side-facing portals, use the actual four ground corners. The
    // interpolated cross-section is evaluated at each pixel's ground ray.
    // Rear-facing arches retain the previous calculation.
    float lateral_mix = 1.0-smoothstep(0.20,0.65,abs(direction.y));
    float side_floor = 0.0;
    float exterior_arc = 0.0;
    float side_height = max(h,0.0);
    if (!cutaway && lateral_mix > 0.0) {
        // A second local opening on the exterior face, not a swept floor strip.
        vec2 mid = (outer_a+outer_b)*0.5;
        float outer_span = max(abs(outer_b.x-outer_a.x), half_width*1.35);
        float ou = (p.x-mid.x)/outer_span+0.5;
        float ot = outer_b.x < outer_a.x ? 1.0-ou : ou;
        float obase = mix(outer_a.y,outer_b.y,clamp(ot,0.0,1.0));
        float oh = obase-p.y;
        float ox = clamp(2.0*ou-1.0,-1.0,1.0);
        float oa = opening_height*0.82*(0.50+0.50*sqrt(max(0.0,1.0-ox*ox)));
        exterior_arc = smoothstep(-0.02,0.02,ou)*(1.0-smoothstep(0.98,1.02,ou))
            *smoothstep(-12.0,-9.0,oh)*(1.0-smoothstep(oa-1.0,oa+1.0,oh));

    }

    // V35.40: use the actual projected floor chord, with a continuous
    // transition to the validated rear calculation.
    float local_mix = 1.0-smoothstep(0.28,0.65,abs(direction.y));
    if (!cutaway && local_mix > 0.0 && direction.y < -0.35) {
        float lo = min(ground_a.x,ground_b.x);
        float hi = max(ground_a.x,ground_b.x);
        float real_span = max(hi-lo, 4.0);
        float su = (p.x-lo)/real_span;
        float st = ground_b.x < ground_a.x ? 1.0-su : su;
        float sb = mix(ground_a.y,ground_b.y,clamp(st,0.0,1.0));
        // The chord approximates a curved floor edge. Snap its base to the
        // actual mask along each screen column, in a bounded neighborhood.
        float best = 10000.0;
        float actual_base = sb;
        for (int j=-48; j<=48; j+=2) {
            float yy = sb+float(j);
            vec2 q = (vec2(p.x,yy)+threshold)/image_size;
            vec2 q2 = q+vec2(0.0,3.0/image_size.y);
            if (q.x>=0.0 && q.x<=1.0 && q.y>=0.0 && q2.y<=1.0) {
                if (texture(floor_mask,q).a<0.5 && texture(floor_mask,q2).a>=0.5 && abs(float(j))<best) {
                    best=abs(float(j));
                    actual_base=yy+3.0;
                }
            }
        }
        float sh = actual_base-p.y;
        float sx = clamp(2.0*su-1.0,-1.0,1.0);
        float sa = opening_height*0.82*(0.5+0.5*sqrt(max(0.0,1.0-sx*sx)));
        float inner = smoothstep(-0.02,0.02,su)*(1.0-smoothstep(0.98,1.02,su))
            *smoothstep(-5.0,-2.0,sh)*(1.0-smoothstep(sa-1.0,sa+1.0,sh));
        cut = mix(cut,inner,local_mix);
        // Keep the outside opening attached to the exterior silhouette.
        // The floor cross-section is shared with the gallery, but the
        // visible outside face is a short, tapered aperture, not a strip.
        float across = dot(p,tangent);
        float eu = across/max(half_width,1.0);
        float along = dot(p,direction);
        float et = clamp(eu*0.5+0.5,0.0,1.0);
        vec2 e = mix(outer_a,outer_b,et);
        float end_dist = dot(e,direction);
        float depth = end_dist-along;
        float eh = e.y-p.y;
        float ea = opening_height*0.45*sqrt(max(0.0,1.0-eu*eu));
        // Near-horizontal passages expose the side face at the silhouette.
        // Limit the opening to the end of the wall, and prevent fragments
        // beyond the aperture by extending the cut outward, not inward.
        float edge_cut = (1.0-smoothstep(0.96,1.01,abs(eu)))
            *(1.0-smoothstep(24.0,48.0,depth))
            *smoothstep(-5.0,-2.0,eh)*(1.0-smoothstep(ea-1.0,ea+1.0,eh));
        exterior_arc = mix(exterior_arc,edge_cut,local_mix);
        h = mix(h,sh,local_mix);
    }
    if (cutaway) {
        // Foreground: show the exterior-facing opening, retaining the rim
        // above it. Use the actual exterior chord, not a corridor-wide strip.
        vec2 mid = (outer_a+outer_b)*0.5;
        float span_front = max(abs(outer_b.x-outer_a.x),4.0);
        float fu = (p.x-mid.x)/span_front+0.5;
        float ft = outer_b.x < outer_a.x ? 1.0-fu : fu;
        float fb = mix(outer_a.y,outer_b.y,clamp(ft,0.0,1.0));
        float fh = fb-p.y;
        float fx = clamp(2.0*fu-1.0,-1.0,1.0);
        float fa = min(opening_height,120.0)*(0.5+0.5*sqrt(max(0.0,1.0-fx*fx)));
        float guard_front = 1.0;
        for (int j=1; j<=3; j++) {
            vec2 q = UV-vec2(0.0,float(j)*6.0/image_size.y);
            guard_front = min(guard_front,step(0.0,q.y)*step(0.8,texture(TEXTURE,clamp(q,vec2(0.0),vec2(1.0))).a));
        }
        cut = smoothstep(-0.02,0.02,fu)*(1.0-smoothstep(0.98,1.02,fu))
            *smoothstep(-8.0,-5.0,fh)*(1.0-smoothstep(fa-1.0,fa+1.0,fh))*guard_front;

    }
    if (!cutaway) {
        // Keep a continuous rock margin above every visible aperture.
        float roof_guard = 1.0;
        for (int j=1; j<=6; j++) {
            vec2 test_uv = UV-vec2(0.0,float(j)*8.0/image_size.y);
            roof_guard = min(roof_guard, step(0.0,test_uv.y)*step(0.8,texture(TEXTURE,clamp(test_uv,vec2(0.0),vec2(1.0))).a));
        }
        cut *= roof_guard;
        // Only the two local arches may expose the gallery. Never expose
        // the complete horizontal footprint through a vertical rock face.
        float outer_guard = 1.0;
        for (int k=1; k<=3; k++) {
            vec2 q = UV-vec2(0.0,float(k)*6.0/image_size.y);
            outer_guard = min(outer_guard,step(0.0,q.y)*step(0.8,texture(TEXTURE,clamp(q,vec2(0.0),vec2(1.0))).a));
        }
        cut = max(cut, exterior_arc*lateral_mix*mix(roof_guard,outer_guard,local_mix));
    }

    // The calibrated surface map identifies the visible rock surface.
    // Ground coordinates, height and roof protection are shared across
    // both faces. Evaluate the tunnel in ground space, not screen X.
    float volume_mix = smoothstep(-0.65,-0.35,direction.y);
    vec4 surface = texture(surface_map, UV);
    float surface_z = surface.z*surface.w;
    float normalized_z = surface.z;
    vec2 g = surface.xy-threshold;
    float across = dot(g,tangent)/max(half_width,1.0);
    float t_ground = clamp(across*0.5+0.5,0.0,1.0);
    // The full curved base is sampled in corridor ground coordinates.
    // The two arcs must use the same interval for every transverse ray.
    vec2 bounds = texture(portal_ground,vec2((t_ground*256.0+0.5)/257.0,0.5)).rg;
    float along_ground = dot(g,direction);
    float roof_height = max(0.0,surface.w-24.0);
    float cap = min(opening_height,roof_height);
    float arch_height = cap*(0.5+0.5*sqrt(max(0.0,1.0-across*across)));
    float calibrated_cut = 0.0;
    bool valid_wall = normalized_z>=0.0 && surface.w>24.0;
    // Small numerical tolerance only, not a straight chord approximation.
    if (valid_wall && abs(across)<=1.0 && along_ground>=bounds.x-3.0 && along_ground<=bounds.y+3.0) {
        calibrated_cut = (1.0-smoothstep(0.985,1.0,abs(across)))
            *(1.0-smoothstep(max(0.0,arch_height-2.0),max(0.01,arch_height+1.0),surface_z));
    }
    // The old visible-floor mask may include the bottom of a calibrated
    // wall. Do not let it block the ground-level opening. Above the base
    // preserve its protection, and never cut the calibrated roof.
    float old_floor_guard = 1.0-step(0.5,floor_alpha);
    float base_release = 1.0-smoothstep(10.0,32.0,surface_z);
    calibrated_cut *= max(old_floor_guard,base_release);
    // Clean only uncalibrated sprite slivers at the outside ground seam.
    // Never remove a calibrated roof or any valid wall surface here.
    float screen_across = dot(p,tangent)/max(half_width,1.0);
    float screen_t = clamp(screen_across*0.5+0.5,0.0,1.0);
    vec2 screen_bounds = texture(portal_ground,vec2((screen_t*256.0+0.5)/257.0,0.5)).rg;
    float screen_along = dot(p,direction);
    float near_edge = 1.0-step(0.5,texture(TEXTURE,clamp(UV+direction*8.0/image_size,vec2(0.0),vec2(1.0))).a);
    float residual = 0.0;
    if (surface.w <= 0.0 && floor_alpha < 0.5 && screen_along >= screen_bounds.y-6.0 && screen_along <= screen_bounds.y+24.0) {
        residual = near_edge*(1.0-smoothstep(0.92,1.0,abs(screen_across)));
    }
    cut=mix(cut*old_floor_guard,max(calibrated_cut,residual),volume_mix);
    // V35.57: retain the calibrated arched aperture. Do not cut the
    // entire projected floor strip: it intersects the foreground rim.
    // Reveal the actual modular gallery only where its artwork exists.
    vec2 module_uv = (UV * image_size - module_origin) / module_size;
    float module_coverage = 0.0;
    if (module_uv.x >= 0.0 && module_uv.x <= 1.0 && module_uv.y >= 0.0 && module_uv.y <= 1.0) {
        module_coverage = texture(module_art,module_uv).a;
    }
    cut *= module_coverage;
    if (!enabled) { cut=0.0; }
    if (backing_pass) {
        // Recessed shading only inside the local arch. Never cover the
        // ground-level passage with a second copy of the rock.
        vec3 tex = texture(gallery_tex,(UV*image_size)/300.0).rgb;
        float shade = mix(0.12,0.72,1.0-smoothstep(0.0,opening_height*0.65,h));
        float side = smoothstep(0.0,0.22,min(u,1.0-u));
        float lining = 1.0-exterior_arc*lateral_mix;
        float sill_fade = mix(1.0,smoothstep(2.0,28.0,h),lateral_mix);

        vec4 old_lining=vec4(tex*shade*mix(0.65,1.0,side),original.a*cut*lining*sill_fade);
        // Near the floor, leave the original gallery visible. Higher up,
        // render a recessed rock lining only inside the calibrated opening.
        // V35.50: open-ended arched tube. Trace the visible interior
        // against the same cross-section used by the exterior gallery.
        float w = max(half_width,1.0);
        float H = max(opening_height,1.0);
        vec2 ray_ground = vec2(0.0,-1.0);
        float z0 = max(surface_z,0.0);
        float a0 = dot(g,tangent);
        float da = dot(ray_ground,tangent);
        float dl = dot(ray_ground,direction);
        float travel = z0;
        float hit_kind = 0.0;
        // Move through the section and find its first solid boundary.
        // No end cap: along the gallery axis the tunnel stays open.
        bool entered = false;
        float previous = 0.0;
        for (int j=0; j<=96; j++) {
            float t_ray = z0*float(j)/96.0;
            float a = a0+da*t_ray;
            float zz = z0-t_ray;
            float cross = a/w;
            float crown = H*(0.5+0.5*sqrt(max(0.0,1.0-cross*cross)));
            bool inside = abs(cross)<=1.0001 && zz<=crown+1.0;
            if (inside) { entered=true; }
            if (entered && !inside) {
                travel=previous;
                hit_kind=1.0;
                break;
            }
            previous=t_ray;
        }
        float hit_z=max(0.0,z0-travel);
        vec2 hit_ground=g+threshold+ray_ground*travel;
        float along_tex=dot(hit_ground-threshold,direction);
        float ray_across=clamp(dot(hit_ground-threshold,tangent)/w,-1.0,1.0);
        vec2 hit_bounds=texture(portal_ground,vec2(((ray_across*0.5+0.5)*256.0+0.5)/257.0,0.5)).rg;
        float depth=clamp(max(0.0,along_tex-hit_bounds.x)/max(w*3.0,1.0),0.0,1.0);
        vec3 floor_rgb=texture(gallery_tex,UV*image_size/300.0).rgb
            *vec3(0.77,0.68,0.62)*mix(1.0,0.42,depth);
        // Texture runs along the tunnel, on its side/ceiling only.
        vec2 rock_uv=(vec2(650.0,210.0)+vec2(
            fract(along_tex/520.0)*210.0,
            (1.0-clamp(hit_z/H,0.0,1.0))*200.0))/image_size;
        vec3 rock_rgb=texture(TEXTURE,rock_uv).rgb;
        float wall_light=mix(0.28,0.075,depth)*mix(1.0,0.48,smoothstep(0.3,1.0,hit_z/H));
        float wall_weight=hit_kind*smoothstep(0.0,12.0,hit_z);
        vec3 tunnel_rgb=mix(floor_rgb,rock_rgb*wall_light,wall_weight);
        // Dark recess when the approximate calibrated face starts outside
        // the mathematical cross-section; never paint a fake end wall.
        if (!entered) { tunnel_rgb=floor_rgb*0.28; }
        // Transparent cleanup pixels reveal the actual gallery behind them.
        vec4 new_lining=vec4(tunnel_rgb,original.a*calibrated_cut);
        COLOR=mix(old_lining,new_lining,volume_mix);
    } else if (debug_mask) {
        COLOR = mix(original,vec4(0.1,0.9,1.0,original.a),cut*0.65);
        COLOR = mix(COLOR,vec4(1.0,0.08,0.08,original.a),clamp(fwidth(cut)*1.5,0.0,1.0));
    } else {
        // V35.57: preserve the aperture; match the actual module floor at
        // the sill and use a restrained recessed shade above it.
        float vertical = clamp(h / max(opening_height, 1.0), 0.0, 1.0);
        vec2 floor_uv = vec2(clamp(module_uv.x, 0.002, 0.998), clamp(module_uv.y, 256.0/395.0, 295.0/395.0));
        vec4 floor_sample = texture(module_floor, floor_uv);
        vec3 passage = floor_sample.rgb;
        float shade = mix(1.0, 0.48, smoothstep(0.06, 0.96, vertical));
        // Sample actual floor where the screen ray reaches it; elsewhere
        // use the same material for the shaded inner sill, never black alpha.
        vec4 real_floor = texture(module_floor, clamp(module_uv, vec2(0.0), vec2(1.0)));
        float floor_weight = real_floor.a * (1.0-smoothstep(0.15,0.65,vertical));
        vec3 lining_rgb = mix(passage*shade, real_floor.rgb, floor_weight);
        // Remove only unsupported outer slivers over actual gallery floor.
        // The calibrated roof and arched cut are unchanged.
        float cleanup = residual * real_floor.a * module_coverage * (enabled ? 1.0 : 0.0);
        float aperture = max(cut, cleanup);
        COLOR = vec4(mix(original.rgb, lining_rgb, aperture), original.a);
    }
}
