// Shared by the unshaded room and the lit tunnel at the socket seam.
uniform sampler2D threshold_ground : source_color, filter_nearest, repeat_enable;
uniform float threshold_scale = 0.01;

float tunnel_light(float sample_depth, float height, float d) {
    float arch = smoothstep(1.0,14.0,height);
    float depth = smoothstep(0.10,1.0,sample_depth);
    return mix(1.0,mix(depth*depth,depth,arch),smoothstep(5.0,14.0,d));
}

vec3 threshold_colour(vec2 point, float bank) {
    vec3 grain = texture(threshold_ground,point*threshold_scale).rgb;
    vec2 delta = point-headlamp_origin;
    float reach = dot(delta,headlamp_axis);
    float side = abs(dot(delta,vec2(-headlamp_axis.y,headlamp_axis.x)));
    float spread = 5.0+max(reach,0.0)*0.42;
    float beam = smoothstep(0.0,4.0,reach)*(1.0-smoothstep(12.0,48.0,reach))
               * (1.0-smoothstep(spread*0.2,spread,side));
    float fill = 0.85*(1.0-smoothstep(3.0,29.0,length(delta)));
    vec3 light = mix(grain,vec3(0.36),0.40)*vec3(0.90,0.95,1.0)*max(beam,fill)*headlamp_strength;
    float lamps = 0.0;
    for (int i=0;i<lamp_count;i++) {
        vec4 pool = lamp_pools[i];
        lamps += pool.w*(1.0-smoothstep(0.0,max(pool.z,1.0),distance(point,pool.xy)));
    }
    // Both meshes use the same distance from the socket axis. The stone
    // grain breaks up the contact line while the walking lane stays clear.
    float rim = bank + clamp(0.24*(grain.r-grain.b),0.0,0.09);
    float shelter = 0.26*smoothstep(0.48,0.96,rim)+0.29*smoothstep(0.80,1.04,rim);
    vec3 bounce = grain*(vec3(0.31,0.27,0.24)+vec3(1.0,0.79,0.55)*lamps/(1.0+lamps));
    return bounce*(1.0-shelter)+light*(1.0-0.65*shelter);
}

const int PLATES = 1;
const int BEDS = 2;
const int FRACTURED = 3;
vec3 stone_site(vec3 cell) {
    vec3 h = fract(cell * vec3(0.1031, 0.1030, 0.0973));
    h += dot(h, h.yxz + 33.33);
    return 0.14 + 0.72 * fract((h.xxy + h.yxx) * h.zyx);
}

// Fractured bedrock follows the dip of the surrounding rock. The two nearest
// stone centres give both the distance to the joint and its facing.
vec3 gallery_floor_relief(vec2 point, float bank, float scree, vec2 ray, float pixel, vec4 beds, vec2 traits) {
    vec2 p = (floor(point*3.0)+0.5)/3.0;
    vec2 dip = normalize(beds.xy);
    vec2 along = vec2(-dip.y,dip.x);
    float fines = textureLod(strata_map,p*0.025,0.0).r;
    float wear = textureLod(strata_map,p.yx*0.006+beds.w,0.0).r;
    vec2 span = vec2(0.87,1.32)*beds.z;
    if (int(traits.x) == BEDS) span *= vec2(0.53,1.48);
    if (int(traits.x) == FRACTURED) span *= 0.68;
    vec2 bed = vec2(dot(p,dip),dot(p,along));
    vec2 kink = abs(fract(bed.yx*vec2(0.12,0.17)+beds.w)-0.5);
    vec2 q = (bed+vec2(2.4*wear+0.84*fines,1.2*fines)+kink*1.65)/span;
    vec2 cell = floor(q);
    vec2 local = fract(q);
    float first = 8.0;
    float second = 8.0;
    vec2 nearest = vec2(0.0);
    vec2 neighbour = vec2(0.0);
    float tilt = 0.0;
    for (int y=-1; y<=1; y++) {
        for (int x=-1; x<=1; x++) {
            vec2 offset = vec2(float(x),float(y));
            vec3 seed = stone_site(vec3(cell+offset,beds.w+19.0));
            vec2 d = offset+seed.xy-local;
            float dist = dot(d,d);
            if (dist < first) {
                second = first;
                neighbour = nearest;
                first = dist;
                nearest = d;
                tilt = seed.z-0.5;
            } else if (dist < second) {
                second = dist;
                neighbour = d;
            }
        }
    }
    vec2 normal = (nearest-neighbour)/span;
    float gap = (second-first)*0.5/length(normal);
    float lit = dot(normalize(normal),vec2(dot(ray,dip),dot(ray,along)));
    float apron = smoothstep(0.10,0.78,bank+0.17*(wear-0.5));
    float dust = smoothstep(0.25,0.68,0.7*wear+0.3*fines);
    // Let silt bury stretches of the joints, especially along the worn path.
    float patch = sin(bed.x*0.41+wear*2.7)+0.75*sin(bed.y*0.69+fines*1.75);
    float broken = smoothstep(-0.54,0.64,patch+0.48*traits.y-0.42*dust);
    float joint = 1.0-smoothstep(0.06,0.28+0.32*pixel,gap);
    float bevel = 1.0-smoothstep(0.09,0.42+0.18*pixel,abs(gap-0.52));
    float lip = bevel*(0.16+0.72*lit);
    float erosion = (0.19+0.81*apron)*(0.09+0.91*broken);
    vec3 plate = vec3(1.0+tilt*0.27+lip*0.13) + vec3(1.0,0.82,0.63)*lip;
    plate *= 1.0-0.72*joint;
    vec3 silt = vec3(1.21,1.11,0.97)*(0.95+0.21*fines);
    return mix(mix(vec3(1.0),plate,erosion),silt,dust*scree*apron*0.62);
}
