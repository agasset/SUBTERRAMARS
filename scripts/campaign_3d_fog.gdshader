shader_type spatial;
render_mode cull_disabled;
#ifdef WALL_CUTAWAY
uniform sampler2D object_cutaway_mask : filter_linear, repeat_disable;
uniform sampler2D vault_depth : filter_linear, repeat_disable;
uniform vec4 vault_bounds = vec4(0.0);
uniform vec2 vault_hub = vec2(0.0);
// Same projection as SceneryOcclusion. Empty samples (-INF), far walls
// and geometry behind a cutaway never take part in the local profile.
float vault_step(vec2 grid, vec2 offset, float center) {
    float delta = textureLod(vault_depth,(grid+offset)/vault_bounds.zw,0.0).r-center;
    if (!(abs(delta)<12.0)) return 0.0;
    return clamp(delta/(0.65+0.46*length(offset)),-1.0,1.0);
}

vec3 vault_relief(vec3 p) {
    vec2 grid = vec2(p.x,dot(p.zy,vec2(0.57,-0.8216446921)))*2.0-vault_bounds.xy+0.5;
    float depth = dot(p.zy,vec2(0.8216446921,0.57));
    float center = textureLod(vault_depth,grid/vault_bounds.zw,0.0).r;
    if (!(abs(center-depth)<1.55)) return vec3(0.0);
    // Opposite taps cancel the slope of a flat slab. Positive curvature
    // marks a sheltered pocket, negative curvature a projecting edge.
    float above = vault_step(grid,vec2(0,-3),center);
    float below = vault_step(grid,vec2(0,3),center);
    float left = vault_step(grid,vec2(-3,0),center);
    float right = vault_step(grid,vec2(3,0),center);
    float across = left+right;
    float overhang = vault_step(grid,vec2(-4,-6),center)+vault_step(grid,vec2(4,-6),center);
    float broad = overhang + vault_step(grid,vec2(4,6),center)+vault_step(grid,vec2(-4,6),center);
    float bend = (above+below)*0.39+across*0.25+broad*0.16;
    float shelter = smoothstep(0.40,1.9,above+0.52*overhang);
    // A lip facing the chamber falls away toward its centre. Ignore
    // continuous slopes and keep the far side of the joint in shadow.
    float fall = p.x < vault_hub.x ? -right : -left;
    float lip = smoothstep(0.14,0.88,fall)*smoothstep(0.04,0.65,-across);
    return vec3(smoothstep(0.02,0.86,bend)+0.40*shelter,smoothstep(0.04,0.93,-bend),lip);
}
uniform bool object_cutaway_enabled = false;
uniform vec3 tunnel_cutaway = vec3(0.0);
uniform vec3 passage = vec3(0.0);
uniform vec4 gallery_lane = vec4(0.0);
uniform vec4 lane_ends = vec4(0.0);
#endif
uniform bool oxide_gallery = false;
uniform bool gallery_mist = false;
uniform vec4 gallery_background : source_color;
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
uniform float entrance_exposure = 1.0;
uniform bool contact_enabled = false;
uniform bool explorer_cutaway = false;
uniform vec2 explorer_contact = vec2(0.0);
uniform int lighting_test = 0;
uniform bool helmet_view = false;
uniform float portal_floor_strength = 0.0;
uniform vec2 headlamp_origin;
uniform vec2 headlamp_axis;
uniform float headlamp_strength = 0.0;
uniform float headlamp_range = 0.0;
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
uniform bool local_stone = false;
uniform bool garden_growth = false;
uniform bool glacial_ice = false;
uniform bool crystal_facets = false;
uniform bool thermal_rock = false;
uniform bool organic_rock = false;
uniform bool amber_rock = false;
uniform bool core_rock = false;
uniform sampler2D garden_layer : source_color, filter_nearest_mipmap_anisotropic, repeat_enable;
uniform float rock_detail = 0.0;
uniform sampler2D strata_map : filter_linear, repeat_enable;
uniform sampler2D wall_grain : filter_linear_mipmap_anisotropic, repeat_enable;
uniform float grain_strength = 0.0;
uniform float edge_strength = 0.0;
uniform bool faceted_wall = false;
uniform bool blend_foot = false;
uniform bool pixel_wall = false;
uniform bool painted_faces = false;
uniform bool ledge_detail = false;
uniform bool unified_rock = false;
uniform bool crown_detail = false;
uniform bool vault_finish = false;
// RoomGeology.Formation. Zero keeps the original joint scale.
uniform int formation = 0;
uniform int gallery_type = 0;
uniform sampler2D talus_mask : filter_linear, repeat_disable;
uniform vec4 talus_bounds = vec4(0.0);
uniform vec4 floor_strip = vec4(0.0);
uniform vec4 nearby_strips = vec4(100000.0);
uniform bool front_lip_clearance = false;
uniform int throat_count = 0;
uniform vec4 side_throats[12];
uniform vec3 joint_offset = vec3(0.0);
uniform float strata_strength = 0.0;
uniform vec4 bedding = vec4(0.0);
uniform float bed_contrast = 0.0;
uniform float fracture = 0.0;
uniform bool block_relief = false;
uniform bool outcrops = false;
uniform float wall_bounce = 0.0;
uniform vec3 foreground_light = vec3(0.0);
uniform bool oxide_wall_lighting = false;
varying vec2 world_xz;
varying vec3 world_pos;
varying vec3 world_normal;
void vertex() {
    world_pos = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
    world_xz = world_pos.xz;
    world_normal = MODEL_NORMAL_MATRIX * NORMAL;
}
// Keep only the fine contrast of the original painted rock. The coarse
// mip level follows the same pigment changes without the narrow fissures.
float painted_detail(vec2 uv, out float tone) {
    vec2 dx = dFdx(uv);
    vec2 dy = dFdy(uv);
    vec2 dims = vec2(textureSize(wall_grain, 0));
    float footprint = max(length(dx), length(dy)) * dims.x;
    // Narrow the interpolation band only when a painted pixel is magnified.
    vec2 pixel = uv * dims - 0.5;
    vec2 sharp = (floor(pixel) + smoothstep(vec2(0.27), vec2(0.73), fract(pixel)) + 0.5) / dims;
    vec2 sample_uv = mix(sharp, uv, smoothstep(0.55, 1.15, footprint));
    vec2 fine = textureGrad(wall_grain, sample_uv, dx, dy).rg;
    tone = dot(fine, vec2(0.65, 0.35));
    vec2 broad = textureLod(wall_grain, uv, 3.25).rg;
    float gain = dot(fine - broad, vec2(0.6, 0.4)) / (0.16 + dot(broad, vec2(0.6, 0.4)));
    return clamp(gain, -0.30, 0.38) * (1.0 - smoothstep(1.4, 4.0, footprint));
}

uniform vec4 threshold_ends[2];
uniform vec4 mouth_beds[2];
uniform vec4 mouth_traits[2];
uniform vec2 threshold_half_widths = vec2(1.0);
#include "res://scripts/oxide_threshold.gdshaderinc"

// Two nearest stone centres define a plane. Its signed direction chooses
// which side gets the thin ochre lip. Keep the pattern fixed in world space.
vec3 chipped_stone(vec3 position, float relief, float pigment, float visibility, float value) {
    vec3 pixel = floor(position * 2.6 + 0.5) / 2.6;
    pixel.y += dot(pixel.xz, vec2(0.12, -0.084));
    vec3 cell_size = painted_faces ? vec3(19.0,15.0,19.0) : vec3(14.0, 8.5, 14.0);
    int structure = oxide_gallery ? gallery_type : formation;
    if (structure == PLATES) cell_size = vec3(25.0,20.0,25.0);
    if (structure == BEDS) cell_size = vec3(28.0,7.0,28.0);
    if (structure == FRACTURED) cell_size = vec3(11.0,12.0,11.0);
    vec3 p = pixel / cell_size + joint_offset;
    vec3 base = floor(p);
    vec3 local = fract(p);
    float nearest = 10.0;
    float second = 10.0;
    vec3 a = vec3(0.0);
    vec3 b = vec3(0.0);
    for (int z = -1; z <= 1; z++) {
        for (int y = -1; y <= 1; y++) {
            for (int x = -1; x <= 1; x++) {
                vec3 cell = vec3(float(x),float(y),float(z));
                vec3 site = cell + stone_site(base + cell);
                vec3 delta = site - local;
                float d = dot(delta, delta);
                if (d < nearest) {
                    second = nearest;
                    b = a;
                    nearest = d;
                    a = site;
                } else if (d < second) {
                    second = d;
                    b = site;
                }
            }
        }
    }
    vec3 axis = normalize(b - a);
    float gap = dot(0.5 * (a + b) - local, axis);
    float wear = smoothstep(0.17, 0.64, relief + 0.14 * fracture + pigment * 0.42);
    float line = 1.0 - smoothstep(0.009, 0.032, gap);
    float rim = 1.0 - smoothstep(0.006, 0.027, abs(gap - 0.045));
    float upper = smoothstep(-0.15, 0.52, dot(axis, vec3(-0.45,0.82,0.34)));
    float facet = floor(fract(a.x + a.z) * 4.0) - 1.5;
    vec3 grade = vec3(0.074 * facet) - vec3(0.54,0.59,0.62) * line;
    float headroom = 1.0 - 0.64 * smoothstep(0.34, 0.73, value);
    grade += vec3(0.65,0.54,0.41) * upper * rim * headroom;
    if (painted_faces || oxide_gallery) {
        float lip = smoothstep(0.15,0.65,upper) * (1.0-smoothstep(0.035,0.11,gap));
        grade += vec3(0.12 * facet) + vec3(0.36,0.29,0.20) * lip;
        // A narrow broken highlight on the upper side of a joint.
        float chip = 1.0 - smoothstep(0.003,0.015,abs(gap - 0.029 + pigment * 0.04));
        grade += vec3(0.94,0.81,0.67) * chip * upper * smoothstep(-0.09,0.05,pigment);
        wear = 0.78 + wear * 0.22;
        if (unified_rock) {
            // Continue chipped contours across the visor and the low front cut.
            float split = abs(gap-0.037+0.021*pigment);
            grade += vec3(0.35,0.28,0.22)*upper*(1.0-smoothstep(0.004,0.019,split));
            grade -= vec3(0.12)*line;
            if (oxide_gallery || formation != 0) {
                vec3 tangent = normalize(cross(axis,abs(axis.y)<0.85 ? vec3(0,1,0) : vec3(1,0,0)));
                float along = dot(local-0.5*(a+b),tangent);
                float seam = along + gap*0.4 + pigment*0.04 + 0.013*sin(gap*37.0) - 0.11;
                float crack = (1.0-smoothstep(0.06,0.29,gap))*step(0.48,fract(a.x*7.31+a.z*2.7));
                grade -= vec3(0.52)*crack*(1.0-smoothstep(0.003,0.018,abs(seam)));
                grade += vec3(0.26,0.21,0.15)*crack*upper*(1.0-smoothstep(0.004,0.017,abs(seam-0.025)));
            }
        }
    }
    return vec3(1.0) + grade * wear * visibility;
}

// A single inclined section through floor and rock, broken up by the
// original oxide relief. The pigment only modulates existing illumination.
vec3 gallery_pigment(vec3 pos, float bank, vec2 facet, float roof_joint, float beam_face) {
    vec2 p = floor(pos.xz * 3.0) / 3.0;
    vec2 dip = normalize(bedding.xy);
    vec2 uv = p + pos.y * vec2(0.42,-0.65);
    float fines = texture(strata_map,uv*0.025).r;
    float relief = texture(strata_map,uv.yx*0.006 + bedding.w).r;
    float cross_bed = dot(p,vec2(-dip.y,dip.x));
    float fold = dot(p,dip)+pos.y*1.6 + sin(cross_bed*0.13)*1.25;
    float level = fold/bedding.z + bedding.w + 0.39*relief + 0.13*fines;
    level += 0.17*sin(fold*0.21+cross_bed*0.08+relief);
    float scale = 1.0-smoothstep(0.08,0.28,fwidth(fold/bedding.z));
    float deposit = smoothstep(0.27,0.71,relief*0.7+fines*0.3);
    float edge = smoothstep(0.20,0.86,bank);
    vec3 grade;
    if (gallery_type == PLATES) {
        // Broad worn plates with ochre silt caught along their edges.
        float pit = smoothstep(0.32,0.65,relief+0.12*sin(level*6.28));
        float lip = 1.0-smoothstep(0.02,0.13,abs(pit-0.48));
        grade = mix(vec3(0.68,0.73,0.84),vec3(1.13,1.22,1.18),pit);
        grade += vec3(0.32,0.22,0.09)*lip*scale;
        grade *= 1.0+edge*(fines-0.42)*0.7;
    } else if (gallery_type == BEDS) {
        // Alternate compressed red clay and thin, lighter sediment.
        float line = fract(level*1.10);
        float joint = 1.0-smoothstep(0.016,0.085,abs(line-0.43));
        float lip = 1.0-smoothstep(0.01,0.10,abs(line-0.56));
        float clay = smoothstep(0.20,0.68,line)*(1.0-smoothstep(0.74,1.0,line));
        grade = mix(vec3(0.86,0.75,0.69),vec3(1.23,1.22,1.10),clay);
        grade += (vec3(0.54,0.42,0.25)*lip-vec3(0.56)*joint)*(0.24+deposit);
        grade = mix(vec3(1.0),grade,scale);
    } else {
        // A broken mineral seam within the host rock, with a dark fracture below.
        float fault = fract(level*0.68+0.05*sin(cross_bed*0.77)+0.10*fines);
        float crack = 1.0-smoothstep(0.008,0.044,abs(fault-0.46));
        float vein = 1.0-smoothstep(0.01,0.055+0.07*edge,abs(fault-0.53));
        float intact = smoothstep(0.18,0.67,relief+0.24*sin(cross_bed*0.22+fold*0.13));
        grade = mix(vec3(0.69,0.82,1.10),vec3(1.08,0.93,0.89),deposit);
        grade += scale*intact*(vec3(0.83,0.94,1.05)*vein*deposit*(0.8+edge)-vec3(0.59)*crack);
    }
    float mouth = min(distance(p,threshold_ends[0].xy),distance(p,threshold_ends[1].xy));
    // Let the same outcrop cross both banks and the vault. Thin seams
    // disappear under the worn middle of the path and at either socket.
    float ridge = level + 0.07*sin(cross_bed*0.66+level) + fines*0.11;
    float run = sin(cross_bed*0.17+relief*3.0)+0.56*sin(fold*0.22+fines);
    float patchiness = smoothstep(-0.74,0.65,run);
    float split = fract(ridge*(gallery_type == BEDS ? 1.65 : 0.82))-0.46;
    float cut = 1.0-smoothstep(0.012,0.062,abs(split));
    float bevel = 1.0-smoothstep(0.014,0.085,abs(split-0.09));
    float apron = smoothstep(0.22,0.89,bank+0.21*(fines-0.45));
    float seam = scale*apron*patchiness*(0.62+0.38*bed_contrast);
    grade *= vec3(1.0)+seam*(vec3(0.73,0.57,0.41)*bevel-vec3(0.62)*cut);
    if (floor_surface) {
        float silt = apron*patchiness*(0.38+0.62*deposit);
        grade *= mix(vec3(1.0),vec3(1.32,1.14,0.89),silt);
    } else {
        float face = dot(normalize(world_normal),vec3(-0.36,0.78,0.38));
        float shelf = facet.y < 0.0 ? smoothstep(0.42,0.91,facet.x) : 0.0;
        float exposed = smoothstep(-0.14,0.82,face);
        grade *= 0.88+0.32*exposed+0.42*shelf*(0.36+0.64*exposed);
        if (oxide_gallery) {
            // Signed height of the roof joint baked into UV2.y. Break its
            // edges with the existing mineral grain, fixed to the stone.
            float crown = smoothstep(9.0,17.0,pos.y);
            float erosion = (fines-0.5)*0.13+(relief-0.5)*0.17;
            float depth = -roof_joint+erosion;
            float aa = clamp(fwidth(roof_joint),0.015,0.18);
            float core = smoothstep(0.54-aa,0.82+aa,depth);
            float shade = smoothstep(0.08,0.68,depth);
            float rim = 1.0-smoothstep(0.025,0.125+aa,abs(depth-0.24));
            float edge_light = rim*(0.18*exposed+0.48*beam_face)*scale;
            float shadow = 0.22*shade+0.46*core;
            grade *= vec3(1.0)+crown*(vec3(1.0,0.83,0.62)*edge_light
                - vec3(1.0,0.95,0.85)*shadow);
        }
    }
    return mix(vec3(1.0),max(grade,vec3(0.18)),smoothstep(9.0,27.0,mouth)*(0.74+0.26*edge));
}

// Small angular flakes collect along the banks. Quantise on the same
// world grid as the strata, never in screen space or on the walking line.
vec3 bank_flakes(vec2 point, float density, vec2 light_ray) {
    vec2 p = (floor(point*3.0)+0.5)/3.0;
    vec2 tile = floor(p/3.0);
    vec3 site = stone_site(vec3(tile,bedding.w+4.0));
    float patch = stone_site(vec3(floor(tile/3.0),bedding.w+8.0)).z;
    float presence = smoothstep(0.24,0.65,patch+0.35*fracture-site.z*0.52);
    vec2 d = p-(tile+0.23+site.xy*0.54)*3.0;
    d.x += (site.x-0.5)*d.y;
    d.y *= 1.18;
    float radius = 0.30+0.57*site.z;
    vec2 a = abs(d);
    float rim = max(max(a.x,a.y),0.73*(a.x+a.y));
    float face = 1.0-smoothstep(radius-0.08,radius+0.08,rim);
    vec2 ray = light_ray/max(1.0,length(light_ray));
    float lip = smoothstep(0.04,0.33,-dot(d,ray));
    float shadow = 1.0-smoothstep(radius*0.62,radius+0.24,length(d-ray*0.28));
    vec3 rock = mix(vec3(0.48,0.44,0.43),vec3(1.68,1.58,1.42),lip);
    return mix(vec3(1.0),mix(vec3(1.0-0.50*shadow),rock,face),density*presence);
}

// Anchor both sides of the threshold to the same rock-sized cells.
float rock_cut(float coverage, vec3 point) {
    vec3 cell = floor(point*vec3(0.35,0.55,0.35));
    float border = 0.40+0.20*stone_site(cell+joint_offset).x;
    return smoothstep(border-0.16,border+0.16,coverage);
}

// Follow the same bedding plane across the wall, shelves and hanging blocks.
float wall_bed(vec3 p, vec4 beds, int kind) {
    float slope = dot(p.xz,beds.xy);
    if (kind == BEDS) return (p.y+0.22*slope)/(0.58*beds.z)+beds.w;
    return (p.y+slope)/beds.z+beds.w;
}

vec3 wall_inclusions(vec3 p, vec3 n, float relief, vec4 beds, int kind, float contrast, float cracks_scale, float beam) {
    float level = wall_bed(p,beds,kind);
    vec2 dip = normalize(beds.xy);
    float run = dot(p.xz,vec2(-dip.y,dip.x));
    float cross_run = dot(p.xz,dip);
    float wear = sin(run*0.19+level*1.7)+0.62*sin(cross_run*0.31-level*2.6);
    float layer = level+(relief-0.5)*0.22+0.053*wear;
    float aa = clamp(fwidth(level),0.012,0.12);
    float band = fract(layer)-0.58;
    float patch = smoothstep(-0.49,0.74,wear+0.54*relief);
    float width = (kind == BEDS ? 0.13 : 0.075)*(0.49+patch);
    float seam = 1.0-smoothstep(width*0.48,width+aa,abs(band));
    float cleft = 1.0-smoothstep(0.008,0.032+aa,abs(band+width));
    vec3 mineral = mix(vec3(0.39,0.18,0.08),vec3(0.52,0.63,0.67),patch);
    vec3 layers = (mineral*seam-vec3(0.51*cleft))*patch*(0.62+contrast);

    // Two scales of angular displacement break the crack into short steps.
    float h = p.y+cross_run*0.27;
    float kink = abs(fract(h*0.085)-0.5)*3.1 + abs(fract(h*0.231)-0.5)*1.13;
    float bend = sin(run*0.17+cross_run*0.08+beds.w)*sin(h*0.21);
    float fault = run+0.43*cross_run+0.31*p.y+kink+0.58*relief+1.85*bend;
    float pitch = kind == FRACTURED ? 13.0 : 24.0;
    float x = (fract(fault/pitch)-0.5)*pitch;
    float branch = mod(h+sin(run*0.13)*3.0,14.0);
    float fork = x+(0.56+0.21*bend)*branch;
    float split = smoothstep(0.0,1.3,branch)*(1.0-smoothstep(2.0,6.0,branch));
    float cut = min(abs(x),abs(fork)+0.46*(1.0-split));
    float pixel = length(fwidth(p));
    float line = 1.0-smoothstep(0.06,0.19+pixel*0.32,cut);
    float rim = 1.0-smoothstep(0.04,0.17+pixel*0.23,abs(x-0.35));
    float cracks = smoothstep(-0.32,0.63,sin(h*0.29+run*0.11)+0.38*wear);
    cracks *= (kind == FRACTURED ? 1.0 : 0.49)*(0.72+0.28*cracks_scale);
    float face = (1.0-smoothstep(0.56,0.96,abs(n.y)))*smoothstep(2.0,8.0,p.y);
    vec3 pigment = vec3(1.0)+face*layers*(1.0-smoothstep(0.55,1.5,pixel));
    if (oxide_gallery) {
        // The cut exposes shallow, sloping faces as well as vertical rock.
        // Shade the recess under a chipped ochre lip, fading at map scale.
        float readable = smoothstep(0.6,4.0,p.y)*(1.0-smoothstep(0.5,1.3,pixel));
        float exposed = readable*(0.78+0.22*face);
        float edge = fract(layer+0.42)-0.5;
        float erosion = smoothstep(-0.65,0.7,wear+relief);
        float lip = 1.0-smoothstep(0.025,0.095+aa,abs(edge-0.045));
        float recess = 1.0-smoothstep(0.035,0.115+aa,abs(edge+0.08));
        float slab = smoothstep(-0.4,0.45,sin(layer*3.14159));
        vec3 grade = mix(vec3(0.74,0.89,1.12),vec3(1.29,1.08,0.86),slab);
        vec3 ore = mix(vec3(0.64,0.41,0.21),vec3(0.91,0.82,0.66),patch);
        pigment = mix(vec3(1.0),grade + ore*lip*(0.35+erosion) - vec3(0.47*recess),exposed);
        // A broader penumbra follows the same fork as the fine fracture.
        // The two lips face opposite ways across the local bedding plane.
        float crown = smoothstep(9.0,17.0,p.y)*readable;
        float cavity = 1.0-smoothstep(0.12,0.65+0.28*pixel,cut);
        float facing = dot(headlamp_axis,vec2(-dip.y,dip.x));
        float bevel = 1.0-smoothstep(0.065,0.25+pixel*0.25,abs(cut-0.46));
        float side = abs(x) <= abs(fork)+0.46*(1.0-split) ? x : fork;
        float caught = smoothstep(-0.15,0.75,sign(side)*facing);
        float depth = crown*cracks;
        pigment *= 1.0-0.48*cavity*depth;
        pigment += vec3(0.68,0.52,0.34)*bevel*depth*(0.28+beam*caught);
        face = exposed;
    }
    return pigment*(1.0+face*(0.39*rim-0.78*line)*cracks*(1.0-smoothstep(0.36,0.95,pixel)));
}

void fragment() {
    if (gallery_floor_hidden) { discard; }
    float wall_beam = 0.0;
    if (oxide_wall_lighting && !floor_surface && !helmet_view && use_texture) {
        vec2 delta = world_xz - headlamp_origin;
        float forward = dot(delta, headlamp_axis);
        float side = abs(dot(delta, vec2(-headlamp_axis.y, headlamp_axis.x)));
        float spread = 5.0 + max(forward, 0.0) * 0.52;
        float reach = length(vec3(delta,7.0-world_pos.y));
        wall_beam = smoothstep(0.0,3.0,forward)*(1.0-smoothstep(0.36,1.0,reach/max(headlamp_range,1.0)))
            *(1.0-smoothstep(spread*0.18,spread,side))*step(1.0,headlamp_range);
    }
    float fog_visibility = 1.0;
    float gallery_depth = 1.0;
    if (fog_enabled) {
        vec2 mask_uv = world_xz / fog_extent;
        if (any(lessThan(mask_uv, vec2(0.0))) || any(greaterThanEqual(mask_uv, vec2(1.0)))) { discard; }
        vec2 fog_sample = texture(fog_mask, mask_uv).rg;
        fog_visibility = smoothstep(0.5, 0.95, fog_sample.r);
        if (fog_visibility <= 0.0) { discard; }
        if (gallery_mist && fog_visibility < 1.0) {
            // Erode the discovery edge inward. Use a shared world-space pattern
            // on the floor and arch so it stays still as the camera moves.
            vec2 tile = floor(world_xz * 0.5);
            float ridge = stone_site(vec3(floor(tile / 4.0), 1.0)).x;
            float chip = stone_site(vec3(tile, 2.0)).y;
            float edge = 0.30 * ridge + 0.15 * chip;
            if (fog_visibility <= edge) { discard; }
            fog_visibility = smoothstep(edge, 1.0, fog_visibility);
        }
        if (gallery_mist) {
            gallery_depth = fog_sample.g;
            // Let the arch frame the dark passage. The floor recedes first,
            // then the elevated rock faces lose their reflected light.
            fog_visibility *= tunnel_light(fog_sample.g,world_pos.y,distance(world_xz,headlamp_origin));
        }
    }
    vec3 rock = vec3(1.0);
    if (use_texture) {
        if (floor_surface) {
            rock = texture(rock_texture, world_xz * texture_scale).rgb;
            if (garden_growth && gallery_mist) {
                // Follow the banks even through a bend. Keep the centre worn
                // and let the chamber material take over at each socket.
                float shore = abs(UV2.x)/max(1.0,UV2.y);
                vec3 matting = texture(garden_layer,world_xz*0.012).rgb;
                float moss = smoothstep(-0.02,0.07,matting.g-matting.r);
                float margin = smoothstep(0.35,0.90,shore+0.20*moss);
                float grain = texture(rock_texture,world_xz.yx*texture_scale*2.7).g;
                rock *= 0.69+0.46*smoothstep(0.045,0.34,grain);
                rock = mix(rock,matting,margin*(0.26+0.55*moss));
            }
        } else {
            vec3 w = pow(abs(normalize(world_normal)), vec3(mix(12.0, 6.0, min(1.0, rock_detail * 5.0))));
            w /= max(dot(w, vec3(1.0)), 0.0001);
            // Keep painted pixels fixed to the rock. Use the unsnapped footprint
            // for mip selection so the grid fades instead of shimmering at distance.
            float footprint = max(length(dFdx(world_pos)), length(dFdy(world_pos)));
            float ink = pixel_wall ? (1.0 - smoothstep(0.24, 0.68, footprint))
                * smoothstep(1.0, 5.0, world_pos.y) : 0.0;
            vec3 grid = world_pos * 3.2;
            vec3 snapped = (floor(grid) + smoothstep(vec3(0.39),vec3(0.61),fract(grid))) / 3.2;
            vec3 painted = mix(world_pos, snapped, ink);
            vec3 p = world_pos * texture_scale;
            vec3 texel = painted * texture_scale;
            // Image rows run downwards. Anchor the painted hanging vines
            // above the floor, without flipping the horizontal ledge UVs.
            if (garden_growth) {
                p.y = 0.66 - world_pos.y * 0.015;
                texel.y = 0.66 - painted.y * 0.015;
            }
            vec3 dx = dFdx(p);
            vec3 dy = dFdy(p);
            if (pixel_wall) {
                rock = textureGrad(rock_texture,texel.zy,dx.zy,dy.zy).rgb * w.x
                     + textureGrad(rock_texture,texel.xz,dx.xz,dy.xz).rgb * w.y
                     + textureGrad(rock_texture,texel.xy,dx.xy,dy.xy).rgb * w.z;
            } else {
                rock = texture(rock_texture, p.zy).rgb * w.x + texture(rock_texture, p.xz).rgb * w.y + texture(rock_texture, p.xy).rgb * w.z;
            }
            if ((garden_growth || glacial_ice || crystal_facets || thermal_rock || organic_rock || amber_rock || core_rock) && oxide_gallery) {
                // Use the same projected roof texture across triangle strips.
                // The socket blend avoids a hard seam against the room wall.
                float end_dist = min(distance(world_xz,threshold_ends[0].xy),distance(world_xz,threshold_ends[1].xy));
                float crown = smoothstep(5.5,15.0,world_pos.y)*smoothstep(2.0,17.0,end_dist);
                vec2 roof_uv = (painted.xz+painted.y*vec2(0.23,-0.52))*0.013;
                vec3 cover = texture(garden_layer,roof_uv).rgb;
                float green = smoothstep(-0.01,0.06,rock.g-rock.r);
                rock = mix(rock,cover*1.16,crown*(garden_growth ? 0.76-0.42*green : 0.62));
            }
            vec3 native_paint = rock;
            bool ledge = (faceted_wall || oxide_gallery) && UV.y < 0.0;
            vec3 normal_world = normalize(world_normal);
            float tilt = dot(normal_world,vec3(-0.45,0.84,0.30));
            float crease = smoothstep(0.12,0.58,length(fwidth(normal_world)));
            if (strata_strength > 0.0) {
                // World-aligned bedding crosses mesh strips and bends across the crown.
                vec3 q = world_pos * vec3(0.009, -0.010, 0.009);
                q.y += 0.035 * sin(q.x * 6.0 + q.z * 4.0);
                vec3 strata = vec3(texture(strata_map, q.zy).r,
                                   texture(strata_map, q.xz).r,
                                   texture(strata_map, q.xy).r);
                float relief = dot(strata, w);
                float resolved = 1.0 - smoothstep(0.01, 0.04, length(fwidth(q)));
                if (grain_strength > 0.0) {
                    vec3 uv = world_pos * vec3(0.00255, -0.00255, 0.00255);
                    // Each stone carries a different patch of the original painting.
                    if (ledge) { uv += vec3(0.37,0.68,0.83)*UV.y; }
                    vec3 tone;
                    vec3 detail;
                    detail.x = painted_detail(uv.zy,tone.x);
                    detail.y = painted_detail(uv.xz,tone.y);
                    detail.z = painted_detail(uv.xy,tone.z);
                    float pigment = dot(detail, w);
                    if (painted_faces) {
                        // Reuse the full painted rock, grading the red oxide toward
                        // the muted browns of the jambs. Keep the existing foot.
                        float coat = smoothstep(1.0,7.0,world_pos.y);
                        float paint = dot(tone,w);
                        float face = floor(clamp(normalize(world_normal).y*0.5+0.5,0.0,0.99)*4.0);
                        // Sample small flecks from the same artwork at a finer
                        // scale, fading them before they become subpixel.
                        vec3 grain_uv = floor(world_pos * 5.5) / 1024.0;
                        float speck = dot(w,vec3(textureLod(wall_grain,grain_uv.zy,0.0).r,
                                                  textureLod(wall_grain,grain_uv.xz,0.0).r,
                                                  textureLod(wall_grain,grain_uv.xy,0.0).r));
                        float grit = (floor(clamp(speck * 6.0,0.0,5.0)) - 1.0) * (1.0-smoothstep(0.17,0.40,footprint));
                        float clay = (0.157 + 0.43 * paint) * (1.0 + 0.115 * grit);
                        vec3 matte = vec3(1.0,0.75,0.65) * clay * (0.72 + 0.16 * face);
                        if (ledge) {
                            matte = vec3(1.0,0.69,0.58) * (0.235 + paint*0.17) * (1.0 + 0.15*grit);
                            if (ledge_detail) {
                                // UV.y is constant on each stone. Vary hue independently of depth.
                                float oxide = fract(-UV.y * 17.0);
                                vec3 dye = mix(vec3(0.94,0.77,0.73),vec3(1.09,0.69,0.49),oxide);
                                matte = dye * (0.285 + paint*0.26) * (1.0 + 0.14*grit);
                                pigment *= 0.76;
                            } else {
                                pigment *= 0.48;
                            }
                        }
                        rock = mix(rock,matte,coat * 0.89);
                        pigment *= 1.0 - 0.40 * coat;
                        relief = mix(relief,0.5,0.52 * coat);
                    }
                    if (ink > 0.0) {
                        // Cluster the artist's grain into chips with a dark side and an ochre edge.
                        float cut = floor(clamp(pigment * 13.0, -3.0, 3.0) + 0.5);
                        rock *= vec3(1.0) + ink * (vec3(0.105) * cut
                            + vec3(0.17,0.12,0.065) * step(1.5,cut));
                    }
                    float pixel_size = max(length(dFdx(world_pos)), length(dFdy(world_pos)));
                    float slab = faceted_wall ? UV.y * (1.0 - smoothstep(0.52, 1.3, pixel_size)) : 0.0;
                    float gap = UV.x / max(UV.y, 0.001);
                    float aa_gap = clamp(fwidth(gap) * 0.5, 0.012, 0.085);
                    float visibility = edge_strength * (1.0 - smoothstep(0.32, 0.82, pixel_size));
                    if (unified_rock && !ledge) {
                        // The former foot blocks, crown and exterior have no slab weight.
                        float skin = faceted_wall ? 1.0-clamp(UV.y,0.0,1.0) : 1.0;
                        float step_light = floor(clamp(tilt*0.5+0.5,0.0,0.999)*5.0);
                        float exposed = smoothstep(0.55,3.8,world_pos.y);
                        vec3 chips = stone_site(floor(world_pos*4.5));
                        float grit = step(0.79,chips.x)-step(chips.x,0.21);
                        float fleck = grit*(1.0-smoothstep(0.19,0.40,footprint));
                        float face = 0.83 + step_light*0.112;
                        vec3 clay = vec3(1.0,0.72,0.60)*(0.26+dot(tone,w)*0.27);
                        rock = mix(rock,clay,exposed*(0.24+0.43*skin));
                        rock *= mix(1.0,face,exposed*(0.5+0.5*skin));
                        rock *= 1.0 + ink*(0.15*fleck - 0.27*crease);
                        rock += vec3(0.16,0.125,0.09)*crease*ink*smoothstep(0.05,0.68,tilt);
                        pigment *= 0.73;
                    }
                    rock *= 1.0 + grain_strength * pigment * (2.15 - 0.35 * visibility);
                    if (visibility > 0.0 && !ledge) {
                        // Step the value of the pigment, keeping hue and lamp falloff continuous.
                        float value = max(0.01, dot(rock, vec3(0.30, 0.55, 0.15)));
                        float band = log2(value) * 4.0;
                        rock *= mix(1.0, exp2((floor(band + 0.5) - band) * 0.25), 0.68 * visibility * (1.0 - ink));
                        rock *= chipped_stone(world_pos, relief, pigment, visibility * (1.0 - 0.52 * slab), rock.r);
                    }
                    if (slab > 0.0) {
                        // The bevel and the recess use the same gap as the displaced vertices.
                        float joint = gap + 0.035 * (relief - 0.5) + 0.045 * pigment;
                        float crevice = 1.0 - smoothstep(0.045, 0.105 + aa_gap, joint);
                        float bevel = 1.0 - smoothstep(0.016, 0.046 + aa_gap, abs(joint - 0.175));
                        float facing = dot(normalize(world_normal), vec3(-0.54, 0.78, 0.31));
                        float plane = floor(clamp(facing * 0.5 + 0.5, 0.0, 0.999) * 5.0) - 2.0;
                        float glint = smoothstep(-0.24, 0.68, facing) * (1.0 - smoothstep(0.45,0.93,rock.r));
                        vec3 edge_colour = vec3(0.65,0.49,0.33) * bevel * glint;
                        rock *= vec3(1.0) + slab * (edge_colour + vec3(plane * 0.078 - crevice * 0.44));
                    }
                }
                rock *= 1.0 + (relief - 0.5) * 1.65 * strata_strength * resolved;
                if (block_relief) {
                    // UV2 carries signed relief and proximity to the painted jamb.
                    float face_weight = clamp(UV2.x + (relief - 0.5) * 0.13, -0.5, 0.6);
                    if (oxide_gallery && UV2.x >= 1.99) {
                        float rise = clamp(UV2.x-2.0,0.0,1.0);
                        float lip = 1.0-smoothstep(0.015,0.085,abs(rise-0.88));
                        face_weight = rise*0.74-0.44;
                        rock *= 0.70+0.36*rise+lip*0.33;
                        rock /= 1.0+0.85*max(rock.r-0.19,0.0);
                    }
                    rock *= 1.0 + face_weight * 0.68 * resolved;
                    rock *= mix(vec3(1.0), vec3(1.24, 1.13, 1.06), max(UV2.y, 0.0));
                    if (outcrops) {
                        float groove = 1.0 - smoothstep(-0.41, -0.04, face_weight);
                        float underside = smoothstep(0.1, 0.8, -normalize(world_normal).y);
                        float shelter = max(-UV2.y, groove * (0.54 + 0.46 * underside));
                        rock *= 1.0 - 0.32 * shelter * resolved;
                    }
                }
                if (oxide_gallery && bedding.z > 0.0 && world_pos.y > 0.0) {
                    // Crossfade the finished mineral patterns, never their phases.
                    // Each mouth inherits the adjacent room's world-space faults.
                    vec3 mineral = wall_inclusions(world_pos,normal_world,relief,bedding,gallery_type,bed_contrast,fracture,wall_beam);
                    vec2 a = threshold_ends[0].xy - 7.0*threshold_ends[0].zw;
                    vec2 b = threshold_ends[1].xy - 7.0*threshold_ends[1].zw;
                    float span = clamp(distance(a,b)*0.48,1.0,39.0);
                    int i = distance(world_xz,a) < distance(world_xz,b) ? 0 : 1;
                    vec2 offset = world_xz - (i == 0 ? a : b);
                    float depth = abs(dot(offset,threshold_ends[i].zw));
                    float weight = 1.0-smoothstep(span*0.3,span,max(depth,length(offset)*0.92));
                    vec4 traits = mouth_traits[i];
                    vec3 local = wall_inclusions(world_pos,normal_world,relief,mouth_beds[i],int(traits.x),traits.y,traits.z,wall_beam);
                    rock *= mix(mineral,local,weight);
                    if (!ledge) rock *= mix(vec3(0.72,0.63,0.59),vec3(1.0),smoothstep(0.0,5.0,world_pos.y));
                } else if (formation != 0 && unified_rock && !oxide_gallery && bedding.z > 0.0) {
                    rock *= wall_inclusions(world_pos,normal_world,relief,bedding,formation,bed_contrast,fracture,0.0);
                    if (!ledge || formation == BEDS)
                        rock *= mix(vec3(0.72,0.63,0.59),vec3(1.0),smoothstep(0.0,5.0,world_pos.y));
                } else if (bedding.z > 0.0 && (!ledge || formation == BEDS)) {
                    // Same inclined beds as the mesh. Use the existing relief to erode their edges.
                    float level = wall_bed(world_pos,bedding,formation);
                    float layer = level + (relief - 0.5) * 0.22;
                    float aa = clamp(fwidth(level), 0.015, 0.18);
                    float joint = abs(fract(layer) - 0.5);
                    float seam = 1.0 - smoothstep(0.012, 0.055 + aa, joint);
                    float rim = 1.0 - smoothstep(0.0, 0.075 + aa, abs(fract(layer) - 0.59));
                    float face = 1.0 - smoothstep(0.55, 0.94, abs(normalize(world_normal).y));
                    float broken = smoothstep(0.08, 0.53, relief + fracture * 0.18);
                    rock *= 1.0 + (0.32 * rim - 0.55 * seam) * bed_contrast * face * broken * resolved;
                    rock *= mix(vec3(0.72, 0.63, 0.59), vec3(1.0), smoothstep(0.0, 5.0, world_pos.y));
                }
            }
            if (ledge) {
                // Dark root and a single broken lip where the bevel meets the face.
                float rise = smoothstep(0.26,0.88,UV.x);
                float top = smoothstep(-0.15,0.68,normalize(world_normal).y);
                float lip = 1.0 - smoothstep(0.012,0.055,abs(UV.x-0.865));
                float plane = floor(max(0.0,normalize(world_normal).y)*3.0);
                if (ledge_detail || oxide_gallery) {
                    // Small chips stay on the stone as the camera moves. Keep the
                    // root in shadow and break the outline at the upper bevel.
                    vec3 n = normalize(world_normal);
                    float exposure = dot(n,vec3(-0.45,0.84,0.30));
                    float side = floor(clamp(exposure*0.5+0.5,0.0,0.999)*5.0);
                    float light = 0.84 + side*0.135;
                    float open_face = smoothstep(0.14,0.75,UV.x);
                    rock *= mix(0.51,light,open_face) * mix(1.0,-UV.y,0.76);
                    vec3 chips = stone_site(floor(world_pos*4.5));
                    float fleck = step(0.81,chips.x)*0.17 - step(chips.x,0.20)*0.17;
                    float fine = 1.0 - smoothstep(0.18,0.37,footprint);
                    rock *= 1.0 + fine*ink*open_face*fleck;
                    float edge = UV.x + (chips.y-0.5)*0.032*ink;
                    float outline = 1.0-smoothstep(0.003,0.018,abs(edge-0.899));
                    float crest = 1.0-smoothstep(0.007,0.044,abs(edge-0.87));
                    float sunward = smoothstep(-0.44,0.66,exposure);
                    rock *= 1.0 - ink*outline*(0.39-0.18*sunward);
                    rock += vec3(0.36,0.30,0.24)*crest*sunward*ink*(0.48+chips.z);
                    if (unified_rock) {
                        float bevel = smoothstep(0.45,0.55,UV.x)*(1.0-smoothstep(0.56,0.65,UV.x));
                        rock *= 1.0 - ink*(0.18*bevel + 0.20*crease);
                        rock += vec3(0.10,0.078,0.06)*ink*crease*sunward;
                    }
                } else {
                    rock *= -UV.y * (0.52 + rise*0.57 + plane*0.16);
                    rock += vec3(0.23,0.18,0.13) * lip * top * ink;
                }
            }
            if (local_stone) {
                // Preserve local mineral colours while keeping the modelling of the facets.
                vec3 weights = vec3(0.30,0.55,0.15);
                float pigment_value = max(0.025,dot(native_paint,weights));
                float modelled = dot(rock,weights);
                rock = native_paint * mix(1.0,clamp(modelled/pigment_value,0.32,2.1),0.74);
            }
            if (ink > 0.0) {
                float value = max(0.002, dot(rock, vec3(0.30,0.55,0.15)));
                float band = log2(value) * 2.5;
                rock *= mix(1.0, exp2((floor(band+0.5)-band)*0.4), ink * 0.86);
            }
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
#ifdef WALL_CUTAWAY
    // Keep rock in the opaque depth pass, including the fading roof.
    float coverage = 1.0;
    if (object_cutaway_enabled) {
        coverage = 1.0 - 0.62 * texture(object_cutaway_mask, SCREEN_UV).r;
    }
    bool passage_edge = false;
    // Reveal the floor between the painted sill and the room, preserving
    // the far wall and both jambs when the gallery roof is closed.
    if (throat_count > 0 && world_pos.y > 0.5) {
        vec2 ground = world_xz - vec2(0.0,world_pos.y*1.44);
        for (int j=0; j<throat_count; j++) {
            vec4 door = side_throats[j];
            vec2 rel = ground-door.xy;
            float reach = length(door.zw);
            vec2 axis = door.zw / reach;
            float run = clamp(-dot(rel,axis),min(4.0,reach),reach);
            float gap = length(rel+axis*run);
            float width = mix(9.0,19.0,smoothstep(5.0,60.0,run));
            if (gap < width+8.0) {
                coverage = min(coverage,rock_cut(smoothstep(width,width+8.0,gap),world_pos));
            }
        }
    }
    if (passage.z > 0.0 && !gallery_mist) {
        vec2 screen_ground = world_xz - vec2(0.0,world_pos.y*1.44);
        // Close from the jambs inward rather than fading the whole wall.
        float radius = 11.0 * sqrt(passage.z);
        float arch = 1.0-smoothstep(radius-4.0,radius+4.0,distance(screen_ground,passage.xy));
        float near_side = smoothstep(-3.0,1.0,world_xz.y-passage.y);
        // A foreground lip can project well inside the room. Keep a narrow
        // opening along the approach until the boots have cleared that lip.
        vec2 approach = explorer_contact-passage.xy;
        float u = clamp(dot(screen_ground-passage.xy,approach)/max(1.0,dot(approach,approach)),0.0,1.0);
        float lane = 1.0-smoothstep(4.0,10.0,distance(screen_ground,passage.xy+approach*u));
        float foreground = smoothstep(0.0,4.0,world_xz.y-explorer_contact.y);
        float clear_path = lane*foreground*smoothstep(0.0,0.34,passage.z);
        float opening = max(smoothstep(0.0,0.12,passage.z)*arch*near_side,clear_path);
        if (front_lip_clearance) {
            // Clear thin overhangs projected just above the helmet at the threshold.
            vec2 head = screen_ground-explorer_contact;
            head.y += clamp(-head.y,10.0,22.0);
            opening = max(opening,(1.0-smoothstep(10.0,17.0,length(head)))
                *smoothstep(2.0,6.0,world_pos.y)*smoothstep(0.05,0.85,passage.z));
        }
        if (opening > 0.0) {
            float remaining = rock_cut(1.0-opening,world_pos);
            passage_edge = remaining < coverage;
            coverage = min(coverage,remaining);
        }
    }
    // A neighbouring room's crown can project across an open gallery.
    // Keep the banks and release only the exposed section of the path.
    if (gallery_lane.z > 0.0 && !gallery_mist && world_pos.y > 1.0) {
        vec2 ground = world_xz - vec2(0.0,world_pos.y*1.44);
        float reach = distance(ground,explorer_contact)/gallery_lane.z;
        if (reach < 1.0) {
            vec2 offset = ground-gallery_lane.xy;
            vec2 a = lane_ends.xy-gallery_lane.xy;
            vec2 b = lane_ends.zw-gallery_lane.xy;
            vec2 da = offset-a*clamp(dot(offset,a)/max(dot(a,a),0.001),0.0,1.0);
            vec2 db = offset-b*clamp(dot(offset,b)/max(dot(b,b),0.001),0.0,1.0);
            float lateral = sqrt(min(dot(da,da),dot(db,db)));
            float band = 1.0-smoothstep(gallery_lane.w*0.78,gallery_lane.w*1.34,lateral);
            // Let the room lip close behind the gallery roof, not ahead of it.
            float clear = band*(1.0-smoothstep(0.72,1.0,reach))*smoothstep(1.0,4.0,world_pos.y);
            if (clear > 0.0) {
                coverage = min(coverage,rock_cut(1.0-clear,world_pos));
                passage_edge = true;
            }
        }
    }
    if (tunnel_cutaway.z > 0.0 && !(oxide_gallery && world_pos.y < 0.0)) {
        vec2 delta = world_xz - tunnel_cutaway.xy;
        float distance_to_player = length(delta);
        float cut = smoothstep(tunnel_cutaway.z * 0.48, tunnel_cutaway.z, distance_to_player);
        if (unified_rock) {
            // The low front rim and higher far wall stay anchored to the rock.
            vec2 tile = floor(world_xz * 0.5) * 2.0;
            float chip = stone_site(vec3(floor(tile / 6.0), 0.0) + joint_offset).x;
            float rear = 1.0 - smoothstep(-7.0, 0.0, delta.y);
            if (oxide_gallery) {
                // Support the shoulders beside the cut, especially where a
                // diagonal passage crosses the camera's near/far boundary.
                float shoulder = smoothstep(8.0, 15.0, abs(delta.x))
                               * (1.0 - smoothstep(0.0, 9.0, delta.y));
                rear = max(rear, shoulder);
            }
            float height = mix(2.8, 11.0, rear) + (chip - 0.5) * 3.0
                         + dot(tile, vec2(0.09, -0.07)) - dot(world_xz, vec2(0.09, -0.07));
            float sill = 1.0 - smoothstep(height - 0.6, height + 0.6, world_pos.y);
            // Project the overhang onto the walking plane so the near lip
            // cannot cover the explorer as the passage bends towards us.
            vec2 projected = vec2(delta.x,delta.y-world_pos.y*1.44);
            float opening = tunnel_cutaway.z*(0.96+0.12*chip);
            cut = min(cut,smoothstep(opening*0.45,opening,length(projected)));
            sill *= smoothstep(opening*0.16,opening*0.31,length(projected));
            cut = max(cut, sill * smoothstep(3.0, 7.0, distance_to_player));
            // A roof fading into unexplored space can project back over the
            // revealed path. Trim only that overlap, retaining both low banks.
            float reach = length(projected) / opening;
            if (oxide_gallery && reach < 1.45 && gallery_depth < 0.95 && world_pos.y > 3.0 && delta.y > 0.0) {
                vec2 ground_uv = (tunnel_cutaway.xy + projected) / fog_extent;
                float below = textureLod(fog_mask, ground_uv, 0.0).g;
                float overlap = smoothstep(0.08, 0.30, below - gallery_depth)
                              * smoothstep(3.0, 7.0, world_pos.y)
                              * smoothstep(0.0, 6.0, delta.y)
                              * (1.0 - smoothstep(1.0, 1.45, reach));
                cut = min(cut, 1.0 - overlap);
            }
        }
        if (oxide_gallery && UV2.x >= 1.99) {
            cut = smoothstep(1.0,4.0,distance_to_player);
        } else if (oxide_gallery && cut > 0.0 && cut < 1.0) {
            // Break the cut along fixed rock faces. Keep a narrow transition
            // so the roof opens continuously instead of dissolving into dots.
            cut = rock_cut(cut,world_pos);
        }
        if (front_lip_clearance && passage.z > 0.0 && world_pos.y > 1.0) {
            vec2 head_delta = delta - vec2(0.0,world_pos.y*1.44);
            head_delta.y += clamp(-head_delta.y,10.0,22.0);
            float clearance = (1.0-smoothstep(10.0,17.0,length(head_delta)))
                *smoothstep(0.05,0.85,passage.z)*smoothstep(1.0,3.0,world_pos.y);
            cut = min(cut,1.0-clearance);
        }
        coverage = min(coverage, mix(unified_rock ? 0.0 : 0.035, 1.0, cut));
    }
    // A tall foreground arch can cover the explorer before the tunnel
    // opens. Cut only the rock projected onto the boots and body.
    if (explorer_cutaway && contact_enabled && world_pos.y > 1.0 && world_xz.y > explorer_contact.y) {
        vec2 local = world_xz - explorer_contact;
        local.y -= world_pos.y * 1.44;
        local.y += clamp(-local.y,0.0,12.0);
        float edge = smoothstep(6.0,13.0,length(local));
        if (edge < 1.0) {
            coverage = min(coverage,rock_cut(edge,world_pos));
            passage_edge = true;
        }
    }
    if (coverage < 1.0) {
        float pattern = fract(52.9829189 * fract(dot(floor(FRAGCOORD.xy), vec2(0.06711056, 0.00583715))));
        if (oxide_gallery || passage_edge) {
            pattern = 0.22+0.56*stone_site(floor(world_pos*4.5)).z;
        }
        if (pattern >= coverage) { discard; }
    }
#endif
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
            float transfer = 1.0;
            if (vault_finish) {
                vec3 ray = vec3(source.x-world_xz.x,7.0-world_pos.y,source.y-world_xz.y);
                float incidence = dot(normalize(world_normal),normalize(ray+vec3(0.0001)));
                transfer = mix(0.54,1.16,smoothstep(-0.25,0.86,incidence));
            }
            lamp += (1.0 - smoothstep(0.0, 1.0, d)) * source.w * transfer;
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
            if (outcrops) {
                // Light reflected from the ground reaches downward-facing ledges first.
                float facing_floor = -normalize(world_normal).y;
                reflected_wall_light *= 0.84 + 0.30 * smoothstep(-0.5, 0.65, facing_floor);
            }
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
                if (unified_rock) {
                    vec3 toward = vec3(-delta.x,2.0-world_pos.y,-delta.y);
                    float face = dot(normalize(world_normal),toward/max(0.01,length(toward)));
                    intensity *= 0.56 + 0.92*smoothstep(-0.2,0.85,face);
                }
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
        float crown = unified_rock ? 0.50 : 0.34;
        ALBEDO *= lower_grade * mix(1.0, crown, smoothstep(19.0, 62.0, wall_height));
        if (crown_detail) {
            // Recover the planes under the visor without lifting the recesses.
            float high = smoothstep(16.0,40.0,wall_height);
            float face = UV.y < 0.0 ? smoothstep(0.35,0.84,UV.x) : 0.32;
            float exposure = smoothstep(-0.55,0.5,normalize(world_normal).y);
            ALBEDO *= 1.0 + high * face * (0.32 + 0.62*exposure);
            if (vault_finish) {
                // Bias the upper planes toward the warm stone palette. Protect
                // the dark joints and already illuminated faces near lamps.
                float middle = smoothstep(0.012,0.075,ALBEDO.r)*(1.0-smoothstep(0.24,0.52,ALBEDO.r));
                float plane = floor(exposure*3.99)/3.0;
                ALBEDO *= vec3(1.0) + vec3(0.49,0.45,0.38)*high*middle*face*(0.6+plane);
            }
        }
    }
    if (formation != 0 && unified_rock && bedding.z > 0.0) {
        // Continue a mineral bed across the faces, visor and overhangs.
        // Quantize the bevel, but soften the interface between pigments.
        float bed = wall_bed(world_pos,bedding,formation);
        float strata = sin(bed*3.14159 + sin(world_xz.x*0.16 + world_xz.y*0.07)*0.46);
        float vein = smoothstep(0.36,0.84,strata);
        vec3 shale = vec3(0.86,0.96,1.17);
        vec3 oxide = vec3(1.23,1.05,0.88);
        if (formation == BEDS) {
            vein = smoothstep(0.14,0.76,strata);
            oxide = vec3(1.32,1.21,0.96);
        } else if (formation == FRACTURED) {
            shale = vec3(0.79,0.91,1.20);
            oxide = vec3(1.19,0.89,0.77);
        }
        float sky = floor(clamp(normalize(world_normal).y*0.5+0.5,0.0,0.999)*5.0)*0.25;
        float high = smoothstep(4.0,32.0,world_pos.y);
        float shade = 1.0-smoothstep(0.18,0.51,ALBEDO.r+reflected_wall_light.r);
        ALBEDO *= mix(vec3(1.0),mix(shale,oxide,vein),smoothstep(1.0,9.0,world_pos.y));
        ALBEDO += rock * vec3(0.17,0.16,0.19) * high * shade * sky * sky;
    }
    vec3 equipment_glow = vec3(0.0);
    float roof_beam = 0.0;
    if (floor_surface && !helmet_view && use_texture) {
        vec2 headlamp_delta = world_xz - headlamp_origin;
        float reach = dot(headlamp_delta, headlamp_axis);
        float side = abs(dot(headlamp_delta, vec2(-headlamp_axis.y, headlamp_axis.x)));
        float spread = 7.0 + max(reach, 0.0) * 0.55;
        float headlamp = smoothstep(0.0, 8.0, reach) * (1.0 - smoothstep(0.36, 1.0, reach/max(headlamp_range,1.0)))
            * (1.0 - smoothstep(spread * 0.14, spread, side)) * step(1.0,headlamp_range);
        float near_fill = (1.0 - smoothstep(3.0, 29.0, length(headlamp_delta))) * headlamp_strength;
        vec3 headlamp_glow = mix(rock, vec3(0.42), 0.45) * vec3(0.90, 0.95, 1.0) * near_fill * 0.85 * 1.35;
        headlamp_glow += (rock * vec3(0.95,1.35,1.65) + vec3(0.14,0.22,0.29)) * headlamp;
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
        vec3 to_helmet = vec3(-delta.x, 7.0 - world_pos.y, -delta.y);
        float incidence = abs(dot(n, normalize(to_helmet + vec3(0.0001))));
        float beam = wall_beam;
        equipment_glow += (rock * vec3(1.5,1.85,2.1) + vec3(0.12,0.17,0.22)) * beam * mix(0.24,1.0,incidence);
        vec3 wall_light = vec3(0.0);
        if (oxide_gallery) {
            roof_beam = beam*incidence;
            // Bounce the same near-field fill as the floor onto low bevels.
            float bounce = (1.0-smoothstep(3.0,29.0,length(delta)))*headlamp_strength;
            float low = 1.0-smoothstep(3.0,11.0,world_pos.y);
            float facing = smoothstep(-0.15,0.82,n.y);
            reflected_wall_light += mix(rock,vec3(0.23,0.16,0.12),0.24)
                * bounce * low * (0.18+0.52*facing+0.25*incidence);
        }
        for (int i = 0; i < lamp_count; i++) {
            vec4 source = lamp_pools[i];
            vec3 ray = vec3(source.x - world_xz.x, 7.0 - world_pos.y, source.y - world_xz.y);
            // Replace the point approximation only for this passage's
            // active strip. Use the same luminous span as its floor spill.
            if (oxide_gallery && dot(floor_strip.zw,floor_strip.zw)>0.0 &&
                    distance(source.xy,floor_strip.xy)<0.05) {
                vec2 axis = normalize(floor_strip.zw);
                float along = dot(world_xz-source.xy,axis);
                vec2 anchor = source.xy + axis*clamp(along,-8.45,8.45);
                float exposure = 1.0-smoothstep(0.48,0.88,distance(anchor,explorer_contact)/length(floor_strip.zw));
                vec3 strip_ray = vec3(ray.x,0.65-world_pos.y,ray.z);
                strip_ray.xz += axis*clamp(along,-5.7,5.7);
                float local = exposure*(1.0-smoothstep(12.0,28.0,length(strip_ray)));
                ray = mix(ray,strip_ray,local);
                // Diffuse return from the lit sediment on the low inner bank.
                float bank = smoothstep(0.0,1.8,world_pos.y)*(1.0-smoothstep(4.0,12.0,world_pos.y));
                float inner = smoothstep(-0.2,0.8,dot(n,normalize(strip_ray+vec3(0.0001))));
                float grazing = local*bank*inner*source.w*(1.0-smoothstep(0.08,0.42,equipment_glow.r));
                reflected_wall_light += mix(rock,vec3(0.18,0.09,0.045),0.25)*vec3(0.76,0.49,0.28)*grazing;
            }
            float attenuation = 1.0 - smoothstep(0.0, 1.0, length(ray) / max(source.z, 1.0));
            wall_light += vec3(1.0, 0.79, 0.55) * attenuation * source.w * mix(0.12, 0.75, abs(dot(n, normalize(ray + vec3(0.0001)))));
        }
        if (base_lights_enabled) {
            wall_light += vec3(1.0, 0.64, 0.32) * (1.0 - smoothstep(2.0, 32.0, length(vec3(world_xz - base_access_light, world_pos.y - 7.0)))) * 0.6;
            wall_light += vec3(0.26, 0.72, 0.90) * (1.0 - smoothstep(2.0, 24.0, length(vec3(world_xz - base_equipment_light, world_pos.y - 7.0)))) * 0.4;
        }
        equipment_glow += rock * min(wall_light, vec3(1.35));
    }
    if (foreground_light.z > 0.0) {
        float front = smoothstep(0.0, 0.58, (world_xz.y - foreground_light.x) * foreground_light.y);
        float low = 1.0 - smoothstep(5.0, 24.0, world_pos.y);
        float shade = 1.0 - smoothstep(0.04, 0.40, reflected_wall_light.r + equipment_glow.r);
        reflected_wall_light += rock * vec3(0.46, 0.38, 0.31) * front * low * shade * foreground_light.z;
    }
    EMISSION = equipment_glow + mineral_reflection + portal_floor_glow + reflected_wall_light + glow
        + ((helmet_view || (cool_material && floor_surface)) ? local_glow : vec3(0.0));
#ifdef WALL_CUTAWAY
    if (vault_bounds.z > 0.0 && !helmet_view) {
        vec3 relief = vault_relief(world_pos);
        float rise = smoothstep(4.0,17.0,world_pos.y);
        float recess = min(1.0,relief.x) * rise;
        float rim = relief.y * rise;
        ALBEDO *= 1.0 - 0.38*recess + 0.32*rim;
        // The indirect component can reach the underside of a projecting
        // shelf, but cannot brighten the whole crown or a room with no lamps.
        float shelf = UV.y < 0.0 ? smoothstep(0.50,0.89,UV.x) : 0.0;
        float lower_face = 1.0-smoothstep(-0.45,0.75,normalize(world_normal).y);
        float scatter = (0.32*rim + 0.40*rise*shelf)*(0.50+0.50*lower_face);
        scatter *= 1.0-0.60*smoothstep(32.0,56.0,world_pos.y);
        EMISSION -= reflected_wall_light * 0.42*recess;
        EMISSION += rock * vec3(1.0,0.74,0.50) * scatter * foreground_light.z * (1.0-recess);
        // Light reflected from the room floor grazes the two side walls.
        // Preserve the shaded joints and fade out before the front cut.
        vec2 inward = vault_hub-world_xz;
        inward /= max(length(inward),0.001);
        float flank = smoothstep(0.51,0.93,abs(inward.x)) * smoothstep(-0.54,0.02,inward.y);
        float facing = dot(normalize(world_normal),vec3(inward.x,-0.36,inward.y));
        float facet = smoothstep(-0.24,0.84,facing);
        float bounce = flank * foreground_light.z * smoothstep(1.5,9.0,world_pos.y);
        bounce *= (1.0-0.88*recess)*(1.0-smoothstep(0.09,0.34,EMISSION.r+ALBEDO.r));
        vec3 diffuse = rock * (0.18+0.52*facet+0.45*rim);
        vec3 bevel = mix(rock,vec3(0.21,0.11,0.065),0.38) * (0.94*relief.z+0.26*facet);
        EMISSION += (diffuse+bevel) * vec3(1.0,0.76,0.61) * bounce;
    }
#endif
    if (blend_foot && world_pos.y < 6.0) {
        vec3 stone = texture(rock_texture, world_xz * 0.0115).rgb;
        float deposit = 1.0 - smoothstep(0.0, 3.2 + 2.8 * stone.r, world_pos.y);
        if (unified_rock) {
            float chips = texture(rock_texture,world_xz.yx*0.057).r;
            deposit *= 1.0 - smoothstep(0.45,2.1+chips*2.7,world_pos.y)*0.73;
        }
        vec3 foot_grade = garden_growth ? vec3(0.81,0.95,0.76) : vec3(0.83,0.58,0.45);
        ALBEDO = mix(ALBEDO, stone * foot_grade, deposit * 0.78);
        ALBEDO *= 1.0 - 0.30 * deposit;
        if (formation != 0 && unified_rock) {
            // Catch light on exposed shelves while keeping recessed roots dark.
            vec3 face = normalize(world_normal);
            float rise = smoothstep(0.0,2.4+stone.r,world_pos.y);
            float rim = smoothstep(0.15,0.78,face.y)*rise*deposit;
            float pocket = (1.0-rise)*(1.0-smoothstep(-0.2,0.6,face.y));
            vec3 relief = vec3(1.0-0.48*pocket)+vec3(0.58,0.45,0.31)*rim;
            ALBEDO *= relief;
            EMISSION *= relief;
        }
    }
    if (gallery_mist && floor_surface) {
        float bank = abs(UV2.x)/max(UV2.y,1.0);
        float grit = texture(rock_texture,world_xz*0.038).r;
        float deposit = stone_site(vec3(floor(world_xz*0.18),3.0)).z;
        float edge = smoothstep(0.48,1.05,bank+0.25*grit+0.14*(deposit-0.5));
        ALBEDO *= mix(vec3(1.12,1.21,1.26),vec3(0.65,0.59,0.54),edge);
        EMISSION *= 1.0-0.32*edge;
        float shade = smoothstep(0.73,1.04,bank+0.12*grit);
        float blend = 0.0;
        float join_bank = 0.0;
        for (int i=0;i<2;i++) {
            vec4 endpoint = threshold_ends[i];
            vec2 offset = world_xz-endpoint.xy;
            float d = abs(dot(offset,endpoint.zw));
            float weight = (1.0-smoothstep(0.0,11.0,d))*(1.0-smoothstep(20.0,32.0,length(offset)));
            if (weight > blend) {
                blend = weight;
                join_bank = abs(dot(offset,vec2(-endpoint.w,endpoint.z)))/max(threshold_half_widths[i],1.0);
            }
        }
        if (blend > 0.0) {
            ALBEDO *= 1.0-blend;
            EMISSION = mix(EMISSION,threshold_colour(world_xz,join_bank),blend);
        }
        fog_visibility *= entrance_exposure*(1.0-0.50*shade*(1.0-blend));
        vec2 strip_ray = vec2(0.0);
        float strip_fill = 0.0;
        float strip_radius = length(floor_strip.zw);
        if (strip_radius > 0.0) {
            vec2 axis = floor_strip.zw / strip_radius;
            vec2 offset = world_xz - floor_strip.xy;
            float along = dot(offset,axis);
            float across = dot(offset,vec2(-axis.y,axis.x));
            vec2 anchor = floor_strip.xy + axis*clamp(along,-8.45,8.45);
            float exposure = 1.0-smoothstep(0.48,0.88,distance(anchor,explorer_contact)/strip_radius);
            // Tight contact under the rail, softer in the surrounding sediment.
            vec2 edge_dist = abs(vec2(along,across))-vec2(8.45,1.89);
            float gap = length(max(edge_dist,vec2(0.0)));
            float seal = (1.0-smoothstep(0.0,0.68,gap))*0.46;
            float skirt = (1.0-smoothstep(0.0,1.9+grit,gap))*0.30;
            float shade_factor = 1.0-(seal+skirt)*exposure;
            ALBEDO *= shade_factor;
            EMISSION *= shade_factor;
            strip_ray = offset-axis*clamp(along,-5.7,5.7);
            strip_fill = exposure*(1.0-smoothstep(3.0,20.0,length(strip_ray)));
        }
        if (thermal_rock || organic_rock || amber_rock || core_rock) {
            vec3 basalt = texture(garden_layer,world_xz*0.016).rgb;
            float margin = edge*(1.0-blend);
            if (core_rock) {
                // Expose the blue plates at the banks, retaining the worn centre.
                float plate = smoothstep(0.03,0.17,basalt.b-basalt.r);
                ALBEDO = mix(ALBEDO,basalt*1.14,margin*(0.30+0.54*plate));
            } else if (amber_rock) {
                // Continue the painted amber seams onto the broken banks.
                float seam = smoothstep(0.06,0.22,basalt.g-basalt.b);
                ALBEDO = mix(ALBEDO,basalt,margin*(0.38+0.52*seam));
            } else if (organic_rock) {
                // Follow the branching red fibres painted in the native wall.
                float veins = smoothstep(0.035,0.17,basalt.r-basalt.b);
                ALBEDO = mix(ALBEDO,basalt,margin*(0.39+0.52*veins));
            } else {
                ALBEDO = mix(ALBEDO,basalt*1.35,margin*0.48);
            }
            float spill = max(strip_fill,smoothstep(0.10,0.65,EMISSION.r))*(1.0-blend);
            ALBEDO *= 1.0-0.45*spill;
            EMISSION *= 1.0-0.55*spill;
            float gap = min(distance(world_xz,nearby_strips.xy),distance(world_xz,nearby_strips.zw));
            float bounce = (1.0-smoothstep(26.0,76.0,gap))*(1.0-spill)*(1.0-blend);
            vec3 reflected = organic_rock ? vec3(0.37,0.32,0.40) : vec3(0.53,0.30,0.16);
            if (amber_rock) { reflected = vec3(0.45,0.34,0.17); }
            if (core_rock) { reflected = vec3(0.22,0.45,0.50); }
            EMISSION += min(ALBEDO,vec3(0.31))*reflected*bounce;
            // A strip, headlamp and portal can overlap right on the sill.
            // Compress only the bright end, also where the bank blend ends.
            vec3 total = ALBEDO + EMISSION;
            float peak = max(total.r,max(total.g,total.b));
            float excess = max(0.0,peak-0.44);
            float shoulder = (peak-excess+excess/(1.0+2.6*excess))/max(peak,0.0001);
            ALBEDO *= shoulder;
            EMISSION *= shoulder;
        }
        if (crystal_facets) {
            // Fractured pockets follow the banks, away from the socket blend.
            vec3 vein = texture(garden_layer,world_xz*0.018).rgb;
            float chips = smoothstep(0.06,0.30,vein.b)*edge*(1.0-blend);
            ALBEDO = mix(ALBEDO,vein*vec3(1.25,0.88,1.42),chips*0.72);
            float spill = max(strip_fill,smoothstep(0.08,0.57,EMISSION.b))*(1.0-blend);
            ALBEDO *= 1.0-0.54*spill;
            EMISSION *= 1.0-0.60*spill;
            float gap = min(distance(world_xz,nearby_strips.xy),distance(world_xz,nearby_strips.zw));
            float bounce = (1.0-smoothstep(26.0,76.0,gap))*(1.0-spill)*(1.0-blend);
            EMISSION += min(ALBEDO,vec3(0.30))*vec3(0.34,0.29,0.42)*bounce;
        }
        if (glacial_ice) {
            // Blue ice is exposed in the worn track. Broken frost gathers at the banks.
            vec3 frost = texture(garden_layer,world_xz*0.016).rgb;
            float margin = edge*(1.0-blend);
            ALBEDO = mix(ALBEDO,frost*0.70,margin*0.36);
            float spill = max(strip_fill,smoothstep(0.10,0.64,EMISSION.b))*(1.0-blend);
            ALBEDO *= 1.0-0.51*spill;
            EMISSION *= 1.0-0.58*spill;
            float gap = min(distance(world_xz,nearby_strips.xy),distance(world_xz,nearby_strips.zw));
            float bounce = (1.0-smoothstep(26.0,72.0,gap))*(1.0-spill)*(1.0-blend);
            EMISSION += min(ALBEDO,vec3(0.34))*vec3(0.22,0.26,0.30)*bounce;
        }
        if (garden_growth) {
            // Return the sediment grain to the lit band without adding
            // another light source over the installed strip.
            float value = dot(rock,vec3(0.28,0.60,0.12));
            float relief = smoothstep(0.035,0.22,value);
            float lit = max(strip_fill,smoothstep(0.06,0.50,EMISSION.g));
            EMISSION *= mix(1.0,0.44+0.38*relief,lit*(1.0-blend));
            // The physical lamp also illuminates the albedo. Reduce its
            // peak on the exposed rail without dimming distant floor.
            ALBEDO *= 1.0-strip_fill*(0.47-0.14*relief)*(1.0-blend);
            ALBEDO *= mix(vec3(1.0),vec3(0.76,1.22,0.88),edge*(1.0-blend));
            float gap = min(distance(world_xz,nearby_strips.xy),distance(world_xz,nearby_strips.zw));
            float bounce = (1.0-smoothstep(30.0,76.0,gap))*(1.0-blend)*(1.0-lit);
            vec3 reflected = ALBEDO*vec3(0.96,0.82,0.52);
            EMISSION += reflected/(1.0+4.0*reflected.r)*bounce*(1.0-0.55*edge);
        }
        float scree = smoothstep(0.33,0.78,bank+0.16*(deposit-0.5));
        if (talus_bounds.z > 0.0) {
            vec2 uv = (world_xz-talus_bounds.xy)/talus_bounds.zw;
            float contact = texture(talus_mask,uv).r;
            scree = max(scree,smoothstep(0.02,0.34,contact));
            vec2 ray = world_xz-headlamp_origin;
            float dist = length(ray);
            float fill = (1.0-smoothstep(3.0,29.0,dist))*headlamp_strength;
            vec2 shift = ray/max(4.0,dist)*1.3/talus_bounds.zw;
            float cast = texture(talus_mask,uv-shift).r;
            float occlusion = max(contact*0.56,cast*fill*0.38)*(1.0-blend);
            if (strip_fill > 0.0) {
                vec2 step_uv = strip_ray/max(length(strip_ray),3.0)/talus_bounds.zw;
                float shadow = texture(talus_mask,uv-step_uv*1.1).r;
                shadow += 0.5*texture(talus_mask,uv-step_uv*2.1).r;
                occlusion = max(occlusion,shadow*0.30*strip_fill*(1.0-blend));
            }
            ALBEDO *= 1.0-occlusion;
            EMISSION *= 1.0-occlusion;
        }
        float pixel = length(fwidth(world_xz));
        float detail = 1.0-smoothstep(0.31,0.83,pixel);
        vec2 ray = mix(vec2(0.36,1.0),normalize(world_xz-headlamp_origin+vec2(0.001)),headlamp_strength);
        ray = mix(ray,strip_ray/max(1.0,length(strip_ray)),strip_fill);
        if (gallery_type != 0 && detail > 0.01) {
            float shore = mix(bank,join_bank,blend);
            float grit_cover = mix(scree,smoothstep(0.33,0.78,join_bank),blend);
            vec3 relief = gallery_floor_relief(world_xz,shore,grit_cover,ray,pixel,bedding,vec2(float(gallery_type),fracture));
            vec3 grade = mix(vec3(1.0),relief,detail);
            ALBEDO *= grade;
            EMISSION *= grade;
        }
        float density = scree*detail*(1.0-blend)*smoothstep(0.18,0.38,bank);
        if (density > 0.01) {
            vec3 flakes = bank_flakes(world_xz,density,ray);
            ALBEDO *= flakes;
            EMISSION *= flakes;
        }
    }
    if (gallery_type != 0) {
        float bank = floor_surface ? abs(UV2.x)/max(1.0,UV2.y) : 1.0;
        vec3 pigment = gallery_pigment(world_pos,bank,UV,UV2.y,roof_beam);
        ALBEDO *= pigment;
        EMISSION *= pigment;
        if (oxide_gallery && world_pos.y < 0.0) {
            float depth = smoothstep(0.0,6.0,-world_pos.y);
            ALBEDO *= mix(1.0,0.28,depth);
            EMISSION *= mix(0.80,0.10,depth);
        }
    }
    if (garden_growth && !floor_surface) {
        // Project a continuous curtain across the facets of the back wall.
        // Sample only the vegetation of the original painting, not its rock.
        vec2 drape = vec2(world_pos.x+0.27*world_pos.z, -world_pos.y+0.32*world_pos.z);
        vec3 plant = texture(rock_texture,drape*vec2(0.0075,0.0085)).rgb;
        float leaves = smoothstep(0.004,0.052,plant.g-plant.r*0.93);
        float flower = smoothstep(0.04,0.16,plant.b-plant.g);
        vec3 face_normal = normalize(world_normal);
        float facing = smoothstep(0.10,0.64,abs(face_normal.z));
        if (oxide_gallery) {
            // Cross-lit lips on the broken vault. Leave recessed joints dark.
            float sky = smoothstep(-0.38,0.84,dot(face_normal,vec3(-0.42,0.80,0.42)));
            float lip = smoothstep(-0.62,0.02,UV2.y);
            float top = smoothstep(1.0,13.0,world_pos.y);
            float highlight = smoothstep(0.08,0.32,max(ALBEDO.r,ALBEDO.g));
            ALBEDO *= 1.0+top*lip*(0.28+0.80*sky)*(1.0-0.85*highlight);
            facing = max(facing,0.65*abs(face_normal.x));
            float peak = max(EMISSION.r,max(EMISSION.g,EMISSION.b));
            float extra = max(0.0,peak-0.42);
            EMISSION *= (peak-extra+extra/(1.0+extra*1.75))/max(peak,0.0001);
        } else if (!gallery_mist) {
            // Catch the chamber light on the upper shelves and hanging leaves.
            // Keep recessed stone dark and retain the original lamp falloff.
            float shelf = smoothstep(-0.15,0.88,dot(face_normal,vec3(-0.35,0.78,0.51)));
            float crown = smoothstep(2.0,12.0,world_pos.y);
            float exposed = 1.0-smoothstep(0.10,0.45,max(EMISSION.r,ALBEDO.r));
            ALBEDO *= 1.0+crown*exposed*(0.25+0.95*shelf);
            facing = max(facing,0.76*abs(face_normal.x));
            plant *= vec3(1.22,1.52,1.19);
        }
        float growth = max(leaves,flower)*smoothstep(2.0,10.0,world_pos.y)*facing;
        float shade = smoothstep(0.003,0.065,dot(ALBEDO,vec3(0.3,0.55,0.15)));
        ALBEDO = mix(ALBEDO,plant*(0.36+1.12*shade),growth*0.92);
    }
    if (core_rock && !floor_surface) {
        // Pick up the copper and turquoise seams from the original wall.
        // Keep their highlights dependent on the exposed facet and local light.
        vec2 face = vec2(world_xz.x+0.62*world_xz.y,0.25*world_xz.y-world_pos.y);
        vec3 layer = texture(rock_texture,face*vec2(0.010,0.016)).rgb;
        float rise = smoothstep(1.5,9.0,world_pos.y);
        float copper = smoothstep(0.018,0.14,layer.r-layer.b);
        float turquoise = smoothstep(0.018,0.12,layer.g-max(layer.r,0.76*layer.b));
        float seam = max(copper,turquoise);
        float lit = smoothstep(0.06,0.85,dot(normalize(world_normal),vec3(-0.54,0.76,0.36)));
        ALBEDO = mix(ALBEDO,layer,rise*(0.14+0.65*seam));
        ALBEDO *= 1.0+rise*(0.22+0.64*lit+0.62*lit*seam);
    }
    if (amber_rock && !floor_surface) {
        // Keep the vertical fluting continuous across the wall facets.
        vec2 face = vec2(world_xz.x+0.61*world_xz.y,-world_pos.y+0.12*world_xz.y);
        vec3 layer = texture(rock_texture,face*vec2(0.011,0.014)).rgb;
        float rise = smoothstep(1.5,9.0,world_pos.y);
        float seam = smoothstep(0.05,0.20,layer.g-layer.b);
        float lit = smoothstep(0.09,0.86,dot(normalize(world_normal),vec3(-0.54,0.76,0.36)));
        ALBEDO = mix(ALBEDO,layer,rise*(0.16+0.56*seam));
        ALBEDO *= 1.0+rise*(0.15+0.48*lit+0.42*lit*seam);
    }
    if (organic_rock && !floor_surface) {
        vec3 n = normalize(world_normal);
        vec2 face = vec2(world_xz.x+0.58*world_xz.y,0.24*world_xz.y-world_pos.y);
        vec3 tissue = texture(rock_texture,face*vec2(0.009,0.014)).rgb;
        float rise = smoothstep(1.5,9.0,world_pos.y);
        float fibres = smoothstep(0.028,0.14,tissue.r-tissue.b);
        float spores = smoothstep(0.01,0.15,tissue.g-tissue.r);
        float exposed = smoothstep(0.04,0.87,dot(n,vec3(-0.54,0.76,0.36)));
        ALBEDO = mix(ALBEDO,tissue,rise*(0.48* fibres+0.8*spores));
        ALBEDO *= 1.0+rise*(0.16+0.52*exposed);
    }
    if (thermal_rock && !floor_surface) {
        // Bring out the raised basalt strata where they face the passage.
        vec2 face = vec2(world_xz.x+0.54*world_xz.y,0.22*world_xz.y-world_pos.y);
        vec3 layer = texture(rock_texture,face*vec2(0.012,0.019)).rgb;
        float rise = smoothstep(1.5,9.0,world_pos.y);
        float ridge = smoothstep(0.015,0.09,layer.r)*rise;
        float facing = smoothstep(0.08,0.85,dot(normalize(world_normal),vec3(-0.54,0.76,0.36)));
        ALBEDO *= 1.0+rise*0.25+ridge*vec3(0.95,0.56,0.32)*(0.4+facing);
    }
    if (crystal_facets && !floor_surface) {
        // The native wall has pale crystal seams. Pick out their exposed
        // planes from the rock normal and keep the cavities in shadow.
        vec3 n = normalize(world_normal);
        vec2 face = vec2(world_xz.x+0.54*world_xz.y,0.22*world_xz.y-world_pos.y);
        vec3 seam = texture(rock_texture,face*vec2(0.011,0.016)).rgb;
        float rise = smoothstep(1.5,9.0,world_pos.y);
        float band = smoothstep(0.07,0.31,seam.b)*rise;
        float facet = smoothstep(0.15,0.88,dot(n,vec3(-0.54,0.76,0.36)));
        vec3 grade = mix(vec3(1.16,0.81,1.29),vec3(0.88,1.23,1.36),facet);
        ALBEDO = mix(ALBEDO,seam*grade,band*(0.24+0.43*facet));
        ALBEDO *= 1.0+rise*(0.14+0.45*facet);
        float peak = max(EMISSION.r,max(EMISSION.g,EMISSION.b));
        EMISSION /= 1.0+max(0.0,peak-0.42)*0.90;
    }
    if (glacial_ice && !floor_surface) {
        // Keep the painted icicles vertical across the facets of a single wall.
        vec3 n = normalize(world_normal);
        float rise = smoothstep(2.0,13.0,world_pos.y);
        vec2 face = vec2(world_xz.x+0.62*world_xz.y,-world_pos.y+0.16*world_xz.y);
        vec3 ice = texture(rock_texture,face*vec2(0.010,0.012)).rgb;
        float lip = smoothstep(0.08,0.77,dot(n,vec3(-0.31,0.84,0.44)));
        float frost = smoothstep(0.10,0.75,ice.g);
        float relief = rise*(0.15+0.42*lip+0.30*frost);
        ALBEDO = mix(ALBEDO,ice,relief*0.54);
        ALBEDO *= 1.0+relief*0.47;
        float peak = max(EMISSION.r,max(EMISSION.g,EMISSION.b));
        EMISSION /= 1.0+max(0.0,peak-0.40)*0.90;
    }
    ALBEDO *= fog_visibility;
    EMISSION *= fog_visibility;
    if (gallery_mist) {
        EMISSION += gallery_background.rgb * (1.0 - fog_visibility);
    }
}
