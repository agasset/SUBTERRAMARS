shader_type spatial;
render_mode cull_disabled, unshaded;
uniform sampler2D rock_texture : source_color, filter_nearest, repeat_enable;
uniform sampler2D fog_mask : filter_linear, repeat_disable;
uniform bool fog_enabled = false;
uniform bool use_texture = true;
uniform vec2 fog_extent = vec2(1.0);
uniform vec4 tint : source_color = vec4(1.0);
uniform vec3 glow = vec3(0.0);
uniform bool floor_surface = false;
uniform bool cool_material = false;
uniform bool preserve_floor_colour = false;
uniform bool thermal_rock = false;
uniform bool organic_rock = false;
uniform bool amber_rock = false;
uniform bool core_rock = false;
uniform bool vary_floor_pattern = false;
uniform bool garden_growth = false;
uniform vec4 fault_plane = vec4(0.0);
uniform float fault_strength = 0.0;
uniform sampler2D foot_texture : source_color, filter_nearest_mipmap_anisotropic, repeat_enable;

// Broken layers follow the dip of this room. Use the same rock grain as the
// apron so the cracks fade into the deposit instead of crossing it like lines.
vec2 shale(vec2 point) {
    vec2 dip = fault_plane.xy;
    vec2 p = vec2(dot(point,dip),dot(point,vec2(-dip.y,dip.x))) / fault_plane.z;
    vec2 grain = texture(foot_texture,point*0.013).rg;
    float level = p.x + fault_plane.w + 0.23*sin(p.y*1.7 + p.x) + 0.60*grain.x + 0.08*sin(p.y*4.3+p.x);
    float cut = fract(level)-0.5;
    float aa = clamp(fwidth(p.x),0.012,0.12);
    float joint = 1.0-smoothstep(0.006,0.026+aa,abs(cut));
    float lip = 1.0-smoothstep(0.01,0.05+aa,abs(cut-0.058));
    float deposit_mask = smoothstep(0.0,0.74,sin(p.x*1.6+p.y*0.8)*cos(p.y*1.3)+grain.y-0.28);
    float split = deposit_mask*(0.62+0.38*fault_strength)*(1.0-smoothstep(0.044,0.12,aa));
    return vec2((lip*0.29-joint*0.62)*split,deposit_mask);
}
uniform vec3 cool_portal_colour = vec3(0.68, 0.86, 1.0);
uniform bool contact_enabled = false;
uniform vec2 explorer_contact = vec2(0.0);
uniform int lighting_test = 0;
uniform bool helmet_view = false;
uniform float portal_floor_strength = 0.0;
uniform vec2 headlamp_origin;
uniform vec2 headlamp_axis;
uniform float headlamp_strength = 0.0;
uniform float headlamp_range = 0.0;
uniform float vein_glint : hint_range(0.0, 0.35) = 0.31;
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
uniform sampler2D weather_map : filter_linear, repeat_disable;
uniform bool wall_contact = false;
uniform float sediment = 0.0;
uniform int deposit_count = 0;
uniform vec4 deposit_feet[16];
uniform bool rock_apron = false;
uniform bool blend_foot = false;
uniform sampler2D foot_mask : filter_linear, repeat_disable;
uniform vec4 foot_bounds = vec4(0.0);
uniform vec2 trail_hub;
uniform int trail_count = 0;
uniform int lit_entries = 0;
uniform vec4 trails[8];
uniform vec4 throats[8];
uniform vec4 trail_beds[8];
uniform vec2 trail_traits[8];
uniform sampler2D strata_map : filter_linear, repeat_enable;
uniform sampler2D threshold_fog : filter_linear, repeat_disable;
uniform vec4 gallery_background : source_color;
#include "res://scripts/oxide_threshold.gdshaderinc"

// Shallow pockets elongated along the local bedding. Quantise in world
// space so a camera pan never moves the chipped rim or the hairline fault.
vec3 room_floor_pockets(vec2 point, vec2 light_dir, float fines, float drift, float pixel) {
    vec2 p = (floor(point*3.0)+0.5)/3.0;
    vec2 dip = fault_plane.xy;
    mat2 axes = mat2(dip,vec2(-dip.y,dip.x));
    vec2 span = vec2(21.0,29.0)+fault_plane.z*0.52;
    vec2 grid = (p*axes)/span+fault_plane.w;
    vec3 site = stone_site(vec3(floor(grid),fault_plane.w+7.0));
    vec2 local = fract(grid)-0.5;
    vec2 q = (local+(site.xy-0.5)*0.45)*span;
    q.x += q.y*(site.z-0.5)*0.85;
    float radius = 3.2+4.6*site.y;
    vec2 slope = q*vec2(1.0,0.61+0.29*site.x);
    vec2 a = abs(slope);
    float edge = max(max(a.x,a.y),0.73*(a.x+a.y))-radius;
    edge += (fines-0.5)*2.1+(drift-0.5)*1.6;
    float mask = 1.0-smoothstep(0.35,0.50,max(abs(local.x),abs(local.y)));
    float basin = 1.0-smoothstep(-1.9,0.35,edge);
    float lip = 1.0-smoothstep(0.12,0.82+pixel,abs(edge));
    float facing = dot(slope/max(length(slope),0.1),light_dir*axes);
    float dust = smoothstep(0.12,0.79,drift*0.64+fines*0.36)*sediment;
    float hollow = smoothstep(0.19,0.62,site.z+0.21*drift);
    vec3 stone = vec3(1.0)-basin*vec3(0.31,0.27,0.20);
    stone += vec3(0.62,0.39,0.18)*dust*basin;
    stone += vec3(1.0,0.84,0.62)*lip*(0.09-0.66*facing);
    // A short split starts at one shoulder and tapers into the silt.
    float run = q.y*sign(site.x-0.5);
    float line = q.x+0.46*run-0.87*radius+abs(fract(run*0.19)*2.0-1.0)+fines*0.75;
    float split = smoothstep(-1.0,1.0,run)*(1.0-smoothstep(4.0,11.0,run));
    float cut = 1.0-smoothstep(0.05,0.23+pixel*0.35,abs(line));
    float rim = 1.0-smoothstep(0.06,0.24+pixel*0.25,abs(line-0.43));
    stone = mix(vec3(1.0),stone,hollow);
    stone *= 1.0+split*(0.28*rim-0.67*cut)*(0.48+0.52*fault_strength);
    return mix(vec3(1.0),stone,mask);
}

uniform vec3 foreground_light = vec3(0.0);
uniform vec2 weather_origin;
uniform vec2 weather_extent = vec2(1.0);
uniform vec3 room_tint = vec3(0.94,0.88,0.82);
uniform float texture_scale = 0.035;
varying vec2 world_xz;
varying vec3 world_pos;
varying vec3 world_normal;

// A chipped slab, its bevel and the short shadow beneath it. The cell
// stays fixed in world space while the lit facet follows the lamps.
vec2 foot_shard(vec2 point, vec2 light, float pixel) {
    vec3 h = fract(floor(point).xyx * vec3(0.1031,0.11369,0.13787));
    h += dot(h,h.yzx+19.19);
    vec3 seed = fract((h.xxy+h.yzz)*h.zyx);
    vec2 p = fract(point)-0.5+(seed.xy-0.5)*0.37;
    p.x += p.y*(seed.z-0.5)*0.65;
    vec2 q = abs(p);
    float d = max(max(q.x,q.y*1.25),(q.x+q.y)*0.78);
    float radius = 0.12+0.15*seed.z;
    float aa = clamp(pixel*0.36,0.018,0.09);
    float body = 1.0-smoothstep(radius-aa,radius+aa,d);
    float bevel = smoothstep(0.42*radius,radius,d);
    float face = clamp(dot(p,light)/radius,-1.0,1.0);
    float shadow = 1.0-smoothstep(radius,radius+aa+0.06,length(p+light*0.095));
    float top = 1.14+0.65*seed.y+0.48*face;
    float edge = 0.28+1.92*smoothstep(-0.15,0.68,face);
    return vec2(body*mix(top,edge,bevel),max(body,shadow*0.68));
}
// A flat broken crown, a bevel, and a tight footprint under the stone.
// Only the softer cast shadow shifts as the light moves.
float pebble_outline(vec2 p) {
    vec2 a = abs(vec2(p.x+0.22*p.y,p.y*1.21));
    return max(max(a.x,a.y),max(0.69*(a.x+a.y),0.87*a.x+0.53*p.y));
}

vec3 loose_pebble(vec2 p, vec2 light, float radius, float pixel, float grain) {
    float d = pebble_outline(p);
    float aa = max(0.065,pixel*0.42);
    float body = 1.0-smoothstep(radius-aa,radius+aa,d);
    float contact = 1.0-smoothstep(radius*0.85,radius*1.34+aa,d);
    float cast = 1.0-smoothstep(radius*0.66,radius*1.48+aa,pebble_outline(p+light*radius*0.85));
    float shade = (1.0-0.62*contact)*(1.0-0.43*cast);
    float face = dot(p,light)/radius;
    float bevel = smoothstep(0.50,0.74,d/radius-0.12*face);
    float ridge = (p.x+0.54*p.y)/radius+grain-0.5;
    float crown = 0.87+0.36*grain+0.39*smoothstep(-0.09,0.09,ridge);
    float facet = mix(crown,0.24+0.91*smoothstep(0.0,0.76,face),bevel);
    return mix(vec3(shade),vec3(0.93,1.04,1.15)*facet,body);
}

vec3 loose_stones(vec2 point, vec2 light, float pixel, float bank) {
    vec2 dip = fault_plane.xy;
    mat2 axes = mat2(dip,vec2(-dip.y,dip.x));
    vec2 grid = point*axes/23.0+fault_plane.w;
    vec3 site = stone_site(vec3(floor(grid),fault_plane.w+19.0));
    vec2 p = (fract(grid)-0.5+(site.xy-0.5)*0.46)*23.0;
    // Bank varies across a footprint. Fade the entire cluster towards the
    // path instead of slicing its silhouette at a hard density threshold.
    float density = 1.0-smoothstep(0.22,0.58,site.z-0.40*bank);
    if (density <= 0.0 || dot(p,p) > 36.0) {
        return vec3(1.0);
    }
    vec2 ray = light*axes;
    float size = 1.03+0.92*fract(site.y*13.7);
    vec3 stone = loose_pebble(p,ray,size,pixel,site.x);
    if (site.x > 0.31) {
        vec2 shift = vec2(2.85,site.z*3.0-1.6)*sign(site.y-0.5);
        stone *= loose_pebble((p-shift).yx,ray.yx,size*0.60,pixel,site.y);
    }
    if (site.y > 0.52 && pixel < 0.66) {
        vec2 shift = vec2(site.x*3.0-1.5,2.4);
        stone *= mix(vec3(1.0),loose_pebble(p-shift,ray,0.56,pixel,site.z),
                     1.0-smoothstep(0.32,0.66,pixel));
    }
    return mix(vec3(1.0),stone,density);
}

// Work in the elliptical footprint so the split starts beneath the sprite.
// Both lips follow the same fracture even when the headlamp turns.
// xy: fracture and lip. zw: exposed mineral and its recessed edge.
vec4 foot_fracture(vec2 q, vec4 foot, vec2 light, float fines, float pixel) {
    vec3 seed = stone_site(vec3(floor(foot.xy),fault_plane.w+31.0));
    vec2 axis = normalize(vec2((seed.x-0.5)*3.2,0.30+seed.y*0.56)+fault_plane.xy*0.22);
    vec2 side = vec2(-axis.y,axis.x);
    float t = dot(q,axis);
    float end = 1.35+0.69*seed.y;
    if (t < 0.26 || t > end) return vec4(0.0);
    float bend = abs(fract(t*(1.55+seed.z)+seed.y)*2.0-1.0)-0.5;
    float chip = abs(fract(t*5.7+seed.x)*2.0-1.0)-0.5;
    float line = (dot(q,side)+0.125*bend+0.042*chip)*foot.z+0.46*(fines-0.5);
    float fork = t-(0.68+0.46*seed.y);
    float split = line-fork*foot.z*sign(seed.z-0.5)*(0.58+0.32*seed.x);
    float taper = 1.0-smoothstep(0.64,end,t);
    float branch = smoothstep(0.0,0.07,fork)*(1.0-smoothstep(0.17,0.50,fork));
    float aa = max(0.045,pixel*0.47);
    float width = 0.06+0.18*taper;
    float cut = 1.0-smoothstep(width-aa,width+aa,abs(line));
    cut = max(cut,branch*(1.0-smoothstep(0.09-aa,0.09+aa,abs(split))));
    float facing = dot(light,side);
    float lip = 1.0-smoothstep(0.03,0.16+aa,abs(line+sign(facing)*(width+0.13)));
    float strength = foot.w*smoothstep(0.26,0.60,t)*sqrt(taper);
    // Broken lenses follow one side of the fissure. The bedding determines
    // the exposed face, while only its highlight responds to the lamp.
    float flank = dot(side,fault_plane.xy) < 0.0 ? -1.0 : 1.0;
    float across = line*flank-width;
    float seam = 0.0;
    float shadow = 0.0;
    if (across > -aa && across < 2.8) {
        float run = t*foot.z;
        float facet = abs(fract(run*(0.23+seed.z*0.16)+seed.y)*2.0-1.0);
        float vein = 0.30+1.23*taper*(0.54+seed.x)+0.56*chip;
        float edge = across-vein*(1.0-0.58*facet);
        float broken = smoothstep(0.08,0.40,fines+0.25*bend+0.32*(1.0-facet));
        float face = smoothstep(-aa,aa,across)*(1.0-smoothstep(-aa,aa,edge));
        seam = face*broken*(0.79+0.40*facet+0.54*max(0.0,facing*flank));
        shadow = broken*(1.0-smoothstep(0.04,0.28+aa,abs(edge-0.21)))*(1.0-face);
    }
    return vec4(cut,lip*abs(facing)*(1.0-cut),seam,shadow)*strength;
}

// Dust settles in broken lobes along the bedding. Overlapping rocks share
// a single bank so a cluster cannot brighten the same patch repeatedly.
vec4 rock_deposit(vec2 point, float fines, float drift, float pixel, vec2 light, float beam, float sweep) {
    vec2 dip = fault_plane.xy;
    float bank = 0.0;
    float ridge = 0.0;
    vec4 fracture = vec4(0.0);
    for (int i = 0; i < deposit_count; i++) {
        vec4 foot = deposit_feet[i];
        vec2 q = (point-foot.xy)/foot.z;
        if (abs(q.x)>2.0 || abs(q.y)>1.3) continue;
        float lee = dot(q,dip);
        float side = dot(q,vec2(-dip.y,dip.x));
        float lobe = 0.15*sin(side*6.0+fault_plane.w+drift*4.0)+0.13*lee;
        vec2 footprint = q*vec2(1.0,1.67);
        float d = length(footprint)-lobe-(fines-0.5)*0.32;
        if (pixel < 0.78 && dot(footprint,footprint) < 4.0) {
            fracture = max(fracture,foot_fracture(footprint,foot,light,fines,pixel));
        }
        float fill = foot.w*(1.0-smoothstep(0.82,1.62,d));
        bank = max(bank,fill);
        ridge = max(ridge,fill*smoothstep(0.65,0.98,d));
    }
    float grains = (fines-0.5)*(1.0-smoothstep(0.34,0.95,pixel));
    float dust = bank*(0.62+0.38*sediment)*(0.56+0.64*drift+0.46*grains);
    float streak = smoothstep(0.34,0.72,drift+0.65*grains);
    vec3 sand = vec3(1.0)+vec3(0.52,0.87,0.77)*dust
        + vec3(0.63,0.59,0.33)*ridge*(0.23+streak+grains)-0.33*(bank-ridge);
    float depth = (0.72+0.28*fault_strength)*(1.0-0.42*dust)*(1.0-smoothstep(0.33,0.78,pixel));
    vec3 vein = mix(vec3(1.17,2.52,1.08),vec3(0.62,1.81,2.46),smoothstep(0.37,0.72,drift));
    vec3 relief = vein*fracture.z-vec3(0.72*fracture.w);
    vec3 surface = sand*(1.0+depth*(0.46*fracture.y-0.79*fracture.x+relief*(1.0-fracture.x)));
    float glint = 0.0;
    if (beam > 0.0 && fracture.z > 0.0) {
        // Fixed facets catch the moving beam at slightly different angles.
        // The signed cross-beam coordinate keeps a stationary lamp still.
        float tilt = (fines-0.5)*0.46+0.15*sin(dot(point,dip)*1.78+fault_plane.w);
        float flash = 1.0-smoothstep(0.02,0.28+0.18*pixel,abs(sweep-tilt));
        glint = vein_glint*beam*flash*depth*sqrt(min(fracture.z,1.0))*(1.0-fracture.x);
    }
    return vec4(surface,glint);
}

void vertex() {
    world_pos = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
    world_xz = world_pos.xz;
    world_normal = MODEL_NORMAL_MATRIX * NORMAL;
}
void fragment() {
    float fog_visibility = 1.0;
    if (fog_enabled) {
        vec2 mask_uv = world_xz / fog_extent;
        if (any(lessThan(mask_uv, vec2(0.0))) || any(greaterThanEqual(mask_uv, vec2(1.0)))) { discard; }
        fog_visibility = smoothstep(0.5, 0.95, texture(fog_mask, mask_uv).r);
        if (fog_visibility <= 0.0) { discard; }
    }
    vec3 rock = vec3(1.0);
    if (use_texture) {
        if (floor_surface) {
            vec2 floor_uv = world_xz * texture_scale;
            vec3 primary = texture(rock_texture, floor_uv).rgb;
            vec3 shifted = texture(rock_texture, floor_uv + vec2(0.37, 0.61)).rgb;
            float blend = 0.16 + 0.10 * sin(world_xz.x * 0.027 + sin(world_xz.y * 0.033));
            if (vary_floor_pattern) {
                float patches = sin(dot(world_xz, vec2(0.009, 0.015))) * sin(dot(world_xz, vec2(-0.013, 0.007)));
                blend = smoothstep(-0.24, 0.28, patches);
            }
            rock = mix(primary, shifted, blend);
        } else {
            vec3 w = pow(abs(normalize(world_normal)), vec3(12.0));
            w /= max(dot(w, vec3(1.0)), 0.0001);
            vec3 p = world_pos * texture_scale;
            rock = texture(rock_texture, p.zy).rgb * w.x + texture(rock_texture, p.xz).rgb * w.y + texture(rock_texture, p.xy).rgb * w.z;
        }
    }
    ALBEDO = tint.rgb * rock;
    if (floor_surface && contact_enabled) {
        float contact = exp(-dot(world_xz - explorer_contact, world_xz - explorer_contact) / 14.0);
        AO = 1.0 - 0.58 * contact;
        AO_LIGHT_AFFECT = 0.8;
    }
    ROUGHNESS = 1.0;
    vec3 portal_floor_glow = vec3(0.0);
    vec3 lantern_floor_glow = vec3(0.0);
    vec2 raking_light = vec2(0.0);
    vec3 local_glow = vec3(0.0);
    vec3 mineral_reflection = vec3(0.0);
    vec3 ore_grain = vec3(0.0);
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
                raking_light -= axis * (core * fade * portal_floor_strength);
            }
        }
        if (!helmet_view && floor_surface) {
            vec3 beam_colour = cool_material ? cool_portal_colour : vec3(1.0, 0.68, 0.34);
            portal_floor_glow = mix(rock, vec3(0.39), 0.28) * beam_colour * ground_beam * portal_floor_strength * (cool_material ? 1.35 : 1.85);
        }
        float lamp = 0.0;
        float lantern_core = 0.0;
        for (int i = 0; i < lamp_count; i++) {
            vec4 source = lamp_pools[i];
            float d = length(world_xz - source.xy) / max(source.z, 1.0);
            lamp += (1.0 - smoothstep(0.0, 1.0, d)) * source.w;
            raking_light += (source.xy-world_xz) / max(2.0,length(source.xy-world_xz)) * (1.0-smoothstep(0.0,1.0,d))*source.w;
            lantern_core = max(lantern_core, (1.0 - smoothstep(0.08, 0.48, d)) * source.w);
        }
        lamp = min(lamp, 1.20);
        float surface_fade = floor_surface ? 1.0 : 0.94 * (1.0 - smoothstep(0.0, 92.0, abs(world_pos.y)));
        vec3 warm = vec3(1.0, 0.79, 0.55);
        float lamp_response = (lamp * 0.92) / (1.0 + lamp * 0.52);
        vec3 lamp_colour = cool_material ? vec3(1.0, 0.86, 0.66) : vec3(1.0, 0.75, 0.49);
        lantern_floor_glow = rock * lamp_colour * lamp_response * 0.76
            + mix(rock, vec3(0.48), 0.72) * vec3(1.0, 0.84, 0.62) * lantern_core * (cool_material ? 0.70 : 0.95);
        float mouth_response = (mouth * 1.02) / (1.0 + mouth * 0.34);
        float response = (lamp_response + mouth_response) * surface_fade;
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
                mineral_reflection += mineral_colours[i].rgb * intensity * source.w;
                ore_grain += mineral_colours[i].rgb * intensity;
            }
            mineral_reflection *= mix(rock, vec3(0.46), 0.62);
            if (blend_foot) {
                float fleck = texture(foot_texture,world_xz.yx*0.085).r;
                mineral_reflection *= 0.82 + smoothstep(0.29,0.65,fleck)*0.82;
            }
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
    vec4 weather = texture(weather_map, (world_xz - weather_origin) / weather_extent);
    vec3 shade = weather.rgb * room_tint;
    // Canvas tint is authored in display colour; spatial rendering may use linear colour.
    if (!OUTPUT_IS_SRGB) { shade = pow(max(shade, vec3(0.0)), vec3(2.2)); }
    // Keep the original floor pattern with a slightly earthier oxidized tone.
    float earth_value = dot(rock, vec3(0.30, 0.55, 0.15));
    vec3 earth = earth_value * vec3(1.25, 0.99, 0.77);
    vec2 headlamp_delta = world_xz - headlamp_origin;
    float reach = dot(headlamp_delta, headlamp_axis);
    float lateral = dot(headlamp_delta, vec2(-headlamp_axis.y, headlamp_axis.x));
    float side = abs(lateral);
    float spread = 7.0 + max(reach, 0.0) * 0.55;
    float range_limit = max(headlamp_range, 1.0);
    float headlamp = smoothstep(0.0, 8.0, reach) * (1.0 - smoothstep(0.36, 1.0, reach / range_limit))
        * (1.0 - smoothstep(spread * 0.14, spread, side)) * step(1.0,headlamp_range);
    // Soft near-field fill keeps the explorer's feet and nearby rock readable.
    float helmet_fill = (1.0 - smoothstep(3.0, 29.0, length(headlamp_delta))) * headlamp_strength * 0.85;
    vec3 headlamp_glow = mix(rock, vec3(0.32), 0.35) * vec3(0.88, 0.93, 1.0) * helmet_fill * 1.35;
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
    vec3 floor_colour = (cool_material || preserve_floor_colour) ? rock : mix(rock, earth, 0.18);
    ALBEDO = floor_colour * shade * 0.48 + lantern_floor_glow + portal_floor_glow + headlamp_glow + base_glow + mineral_reflection;
    if (wall_contact) {
        // Retain the floor grain where the beam crosses an already lit pool.
        if (!helmet_view && headlamp > 0.0) {
            float peak = max(ALBEDO.r,max(ALBEDO.g,ALBEDO.b));
            float excess = max(0.0,peak-0.64);
            float shoulder = 0.64 + excess/(1.0+excess/0.36);
            ALBEDO *= mix(1.0,min(1.0,shoulder/max(peak,0.001)),headlamp);
        }
        // The contour mask fades out at gallery thresholds. Leave the direct beams intact.
        float occlusion = smoothstep(0.12, 0.96, weather.a);
        float front = smoothstep(0.0, 0.58, (world_xz.y - foreground_light.x) * foreground_light.y) * foreground_light.z;
        ALBEDO -= (floor_colour * shade * 0.48 + lantern_floor_glow) * ((0.36 - 0.12 * front) * occlusion);
        if (sediment > 0.0) {
            float grit = texture(rock_texture, world_xz * texture_scale * 2.45).r;
            float apron = smoothstep(0.04, 0.75, weather.a * (0.72 + grit));
            ALBEDO *= mix(vec3(1.0), vec3(0.82, 0.74, 0.67) + vec3(0.42 * grit), sediment * apron);
            if (rock_apron && weather.a > 0.0) {
                vec3 fines = texture(rock_texture, world_xz.yx * texture_scale * 0.74 + vec2(0.31, 0.67)).rgb;
                float deposit = smoothstep(0.14, 0.76, weather.a * (0.55 + fines.r + grit));
                float depth = smoothstep(0.51, 0.98, weather.a);
                vec3 dust = vec3(0.87, 0.79, 0.72) + 0.53 * fines;
                ALBEDO *= mix(vec3(1.0), dust, deposit * sediment) * (1.0 - (0.22 - 0.12 * front) * depth);
            }
        }
        float shadow = 1.0 - smoothstep(0.15, 0.66, max(ALBEDO.r, max(ALBEDO.g, ALBEDO.b)));
        ALBEDO += floor_colour * vec3(0.29, 0.27, 0.24) * front * shadow;
    }
    if (fault_strength > 0.0) {
        vec2 layer = shale(world_xz);
        float relief = clamp(dot(raking_light, fault_plane.xy),-1.0,1.0);
        float edge = layer.x * (0.84+0.32*relief);
        vec3 clay = mix(vec3(1.0),vec3(0.88,0.96,1.08),layer.y*sediment);
        ALBEDO *= mix(clay*(1.0+edge),vec3(1.0),smoothstep(0.25,0.87,weather.a));
    }
    // Tiny flakes settle along the local bedding near exposed ore. Work in
    // world units and fade subpixel details before zooming out to the map.
    float grain_size = length(fwidth(world_xz));
    float ore_weight = max(ore_grain.r,max(ore_grain.g,ore_grain.b));
    if (wall_contact && !helmet_view && fault_plane.z > 0.0 && ore_weight > 0.055 && grain_size < 0.65) {
        vec2 dip = fault_plane.xy;
        vec2 bed = vec2(dot(world_xz,dip),dot(world_xz,vec2(-dip.y,dip.x))) / vec2(1.7,2.4);
        vec3 h = fract(floor(bed).xyx * vec3(0.1031,0.11369,0.13787));
        h += dot(h,h.yzx+19.19);
        vec3 seed = fract((h.xxy+h.yzz)*h.zyx);
        vec2 q = fract(bed)-0.5+(seed.xy-0.5)*0.43;
        q.x += q.y*(seed.x-0.5)*0.7;
        float shard = abs(q.x)*1.18+abs(q.y);
        float size = 0.12+0.16*seed.y;
        float pocket = sin(bed.x*0.87+bed.y*0.65+fault_plane.w);
        float cover = (1.0-smoothstep(size*0.63,size,shard))*smoothstep(0.68,0.94,seed.z+0.16*pocket);
        cover *= smoothstep(0.055,0.48,ore_weight)*(1.0-smoothstep(0.28,0.65,grain_size));
        vec3 glint = ore_grain/ore_weight * (0.32+0.45*headlamp+0.25*length(raking_light));
        ALBEDO = mix(ALBEDO, q.x < 0.0 ? ALBEDO*0.44 : ALBEDO+glint,cover);
    }
    EMISSION = vec3(0.0);
    if (blend_foot && weather.a > 0.0) {
        // Follow the contour, breaking up the deposit with the original stone grain.
        vec3 stone = texture(foot_texture, world_xz * 0.0115).rgb;
        float chips = texture(foot_texture, world_xz.yx * 0.057).r;
        float weight = smoothstep(0.16, 0.86, weather.a * (0.78 + chips + stone.r * 0.58));
        // The procedural floor also rises up to 1.8 units. Only apply the
        // raised rock treatment where the contour confirms wall contact.
        float root = smoothstep(0.10, 1.65, world_pos.y) * smoothstep(0.08, 0.55, weather.a);
        float shelter = max(root, smoothstep(0.55,0.98,weather.a));
        float scatter = smoothstep(0.08,0.56,chips + stone.r * 0.42);
        vec3 rubble = stone * vec3(0.83,0.58,0.45);
        if (garden_growth) {
            // Grow out from the contour, leaving the gallery breaks clear.
            float moss = smoothstep(0.0,0.09,stone.g-stone.r);
            float spread = smoothstep(0.025,0.34,weather.a*(0.7+chips*2.0));
            weight = max(weight,spread*moss);
            rubble = stone * vec3(0.81,0.95,0.76);
        }
        ALBEDO = mix(ALBEDO, rubble, max(root * 0.88, weight * (0.42 + scatter * 0.30)));
        ALBEDO *= 1.0 - shelter * (0.39 - 0.12 * scatter);
    }
    float shade_at_foot = 0.0;
    float apron_mask = 0.0;
    vec2 foot_light = raking_light/max(1.0,length(raking_light));
    if (foot_bounds.z > 0.0) {
        vec2 uv = (world_xz-foot_bounds.xy)/foot_bounds.zw;
        float base = texture(foot_mask,uv).r;
        float cast = texture(foot_mask,uv+foot_light*1.65/foot_bounds.zw).r;
        float grit = texture(foot_texture,world_xz.yx*0.034).r;
        apron_mask = smoothstep(0.13,0.68,weather.a*(0.72+grit)+base*0.42);
        shade_at_foot = max(base*0.54,cast*0.32)+0.14*base*base;
    }
    float pocket_cover = 1.0;
    float stone_bank = apron_mask;
    if (blend_foot && trail_count > 0) {
        // Worn ground follows known entrances, independent of camera or lamp range.
        float grit = texture(foot_texture,world_xz*0.028).r;
        float bed = texture(foot_texture,world_xz.yx*0.006).r;
        float wear = 0.0;
        float hollow = 0.0;
        float margin = 0.0;
        float silt = texture(strata_map,world_xz*0.025).r;
        float drift = texture(strata_map,world_xz.yx*0.006+fault_plane.w).r;
        float arch_shadow = 0.0;
        float entry_light = 0.0;
        float join_weight = 0.0;
        float join_bank = 0.0;
        float rock_weight = 0.0;
        float rock_bank = 0.0;
        int rock_lane = 0;
        for (int i=0; i<trail_count; i++) {
            vec4 lane = trails[i];
            // The final seven units of the socket belong to the room mesh.
            // Carry the unvisited gallery's fade back under the arch.
            vec4 throat = throats[i];
            vec2 delta = world_xz-lane.xy;
            float along = dot(delta,throat.xy);
            float across = abs(dot(delta,vec2(-throat.y,throat.x)));
            // Reflect light on the room side, even where the arch hides
            // the start of the painted beam or the ground is very dark.
            if ((lit_entries & (1 << i)) != 0) {
                float inward = -along;
                float width = clamp(throat.z, 6.0, 12.0);
                float reach = smoothstep(-1.0, 4.0, inward) *
                              (1.0 - smoothstep(width, width * 3.3, inward));
                float lateral = across / (width * 0.86 + max(inward, 0.0) * 0.23);
                entry_light = max(entry_light, reach * (1.0 - smoothstep(0.06, 1.0, lateral)));
            }
            float mask = 1.0-smoothstep(throat.z,throat.z+3.0,across);
            // Let the tunnel bed fan out under the last stretch of room trail.
            float width_here = throat.z+0.24*max(0.0,-along);
            float cover = smoothstep(-16.0,5.0,along)*(1.0-smoothstep(7.0,10.0,along))
                        *(1.0-smoothstep(width_here,width_here+3.0,across));
            if (cover > rock_weight) {
                rock_weight = cover;
                rock_bank = across/max(width_here,1.0);
                rock_lane = i;
            }
            float clear_path = 1.0-mask*(1.0-smoothstep(4.0,10.0,abs(along)));
            shade_at_foot *= clear_path;
            apron_mask *= clear_path;
            mask *= smoothstep(-5.0,7.0,along)*(1.0-smoothstep(7.0,10.0,along));
            arch_shadow = max(arch_shadow,mask*(1.0-throat.w));
            float weight = mask*smoothstep(-1.0,6.8,along);
            if (weight > join_weight) {
                join_weight = weight;
                join_bank = across/max(throat.z,1.0);
            }
            vec2 span = lane.xy - trail_hub;
            float span2 = max(dot(span,span),1.0);
            float t = clamp(dot(world_xz-trail_hub,span)/span2,0.0,1.0);
            vec2 side = vec2(-span.y,span.x)*inversesqrt(span2);
            vec2 offset = world_xz - (trail_hub + span*t + side*sin(t*3.14159)*lane.w);
            // Feather both sides differently. At intersections the most worn
            // path wins, so several entrances never add up to a bright spot.
            float run = dot(world_xz,span*inversesqrt(span2));
            float ripple = sin(run*0.21+lane.w+drift*4.0);
            float width = lane.z*(0.91+0.44*bed+0.32*drift+0.10*ripple);
            offset += side*(1.9*(silt-0.45)+0.87*ripple)*sin(t*3.14159);
            float d = length(offset)/width;
            float approach = smoothstep(0.0,0.42,t);
            float strength = mix(0.58,1.0,approach);
            wear = max(wear,(1.0-smoothstep(0.11,1.52,d))*strength);
            float shoulder = smoothstep(0.46,0.96,d)*(1.0-smoothstep(0.96,1.58,d));
            margin = max(margin,shoulder*approach*(0.55+0.45*ripple));
            hollow = max(hollow,smoothstep(0.78,1.0,t)*smoothstep(0.64,1.65,d)*(1.0-smoothstep(1.7,2.7,d)));
        }
        float crust = smoothstep(0.40,0.72,grit+bed*0.48);
        float dust = smoothstep(0.04,0.40,weather.a)*(1.0-smoothstep(0.40,0.85,weather.a));
        float worn = wear*(1.0-0.56*crust)*(0.78+0.36*silt);
        pocket_cover = (1.0-0.86*wear)*(1.0-rock_weight)*(1.0-arch_shadow);
        float skirt = margin*(1.0-smoothstep(0.17,0.62,wear))*(1.0-rock_weight);
        stone_bank = max(apron_mask,skirt);
        float deposit = smoothstep(0.23,0.73,drift*0.68+silt*0.32);
        // Expose lighter compacted clay on the worn centre, with broken
        // rust-coloured deposits where loose material collects either side.
        float polish = smoothstep(0.12,0.77,worn)*(1.0-rock_weight);
        float light = dot(ALBEDO,vec3(0.34,0.53,0.13));
        ALBEDO = mix(ALBEDO,light*vec3(1.45,0.89,0.56),0.32*polish);
        ALBEDO *= vec3(1.0) + vec3(0.34,0.63,0.70)*worn
                  + skirt*mix(vec3(-0.37,-0.41,-0.44),vec3(0.45,0.31,0.14),deposit)
                  + vec3(0.13,0.10,0.06)*dust - vec3(0.17*crust*dust+0.21*hollow*weather.a);
        apron_mask = max(apron_mask,skirt*deposit*0.52)*(1.0-0.74*worn);
        if (join_weight > 0.0) {
            ALBEDO = mix(ALBEDO,threshold_colour(world_xz,join_bank),join_weight);
            if (fog_enabled) {
                vec2 mist = texture(threshold_fog,world_xz/fog_extent).rg;
                float depth = tunnel_light(mist.g,0.0,length(headlamp_delta))*smoothstep(0.5,0.95,mist.r);
                arch_shadow += (1.0-arch_shadow)*join_weight*(1.0-depth);
            }
        }
        rock_weight *= 1.0-smoothstep(0.31,0.83,grain_size);
        if (rock_weight > 0.01 && trail_beds[rock_lane].z > 0.0) {
            vec2 ray = mix(vec2(0.36,1.0),normalize(headlamp_delta+vec2(0.001)),headlamp_strength);
            vec3 bedrock = gallery_floor_relief(world_xz,rock_bank,smoothstep(0.33,0.78,rock_bank),
                ray,grain_size,trail_beds[rock_lane],trail_traits[rock_lane]);
            ALBEDO *= mix(vec3(1.0),bedrock,rock_weight);
        }
        float entry_shade = 1.0 - smoothstep(0.18, 0.78, dot(ALBEDO,vec3(0.36,0.54,0.10)));
        vec3 reflection = cool_material ? cool_portal_colour : vec3(1.0,0.55,0.19);
        ALBEDO += reflection * entry_light * portal_floor_strength * entry_shade * (0.32 + grit * 0.23);
        ALBEDO = mix(ALBEDO,gallery_background.rgb,arch_shadow);
    }
    if (fault_plane.z > 0.0 && !helmet_view && grain_size < 1.0) {
        float cover = pocket_cover*(1.0-smoothstep(0.12,0.52,weather.a))
                    *(1.0-smoothstep(0.44,1.0,grain_size));
        vec2 light_dir = foot_light-vec2(0.16,0.23)-headlamp_axis*headlamp;
        light_dir /= max(1.0,length(light_dir));
        float fines = textureLod(strata_map,world_xz*0.025,0.0).r;
        float drift = textureLod(strata_map,world_xz.yx*0.006+fault_plane.w,0.0).r;
        if (deposit_count > 0) {
            float exposure = pocket_cover*(1.0-smoothstep(0.46,0.88,weather.a))
                           *(1.0-smoothstep(0.57,1.0,grain_size));
            vec4 deposit = rock_deposit(world_xz,fines,drift,grain_size,light_dir,headlamp,lateral/spread);
            ALBEDO *= mix(vec3(1.0),deposit.rgb,exposure);
            vec3 highlight = mix(vec3(1.0,0.86,0.62),vec3(0.76,0.92,1.0),smoothstep(0.37,0.72,drift));
            ALBEDO += highlight*max(vec3(0.0),vec3(1.0)-ALBEDO)*deposit.a*exposure;
        }
        vec3 pockets = room_floor_pockets(world_xz,light_dir,fines,drift,grain_size);
        ALBEDO *= mix(vec3(1.0),pockets,cover);
        float scatter = pocket_cover*(1.0-smoothstep(0.38,0.89,grain_size))
                      *(1.0-smoothstep(0.58,0.91,weather.a));
        if (scatter > 0.04) {
            vec3 stones = loose_stones(world_xz,light_dir,grain_size,stone_bank);
            ALBEDO *= mix(vec3(1.0),stones,scatter);
        }
    }
    if (apron_mask > 0.0 && grain_size < 1.0) {
        vec2 dip = fault_plane.xy;
        mat2 axes = mat2(dip,vec2(-dip.y,dip.x));
        vec2 bed = world_xz*axes;
        vec2 light = foot_light+vec2(-0.15,-0.28);
        vec2 large = foot_shard(bed/5.6,light*axes,grain_size/5.6);
        vec2 fines = foot_shard(world_xz.yx/2.6,light.yx,grain_size/2.6);
        float pocket = smoothstep(-0.52,0.69,sin(bed.y*0.43+fault_plane.w)+0.52*sin(bed.x*0.69));
        vec2 chips = large*pocket + fines*(1.0-large.y*pocket)*(1.0-smoothstep(0.42,0.82,grain_size));
        float cover = apron_mask*(0.64+0.36*sediment)*(1.0-smoothstep(0.58,1.0,grain_size));
        ALBEDO *= vec3(1.0)+cover*(vec3(1.12,1.02,0.96)*chips.x-vec3(0.83*chips.y)+vec3(0.08,0.04,0.01)*pocket);
    }
    if ((thermal_rock || organic_rock || amber_rock || core_rock) && headlamp > 0.0) {
        // The beam can land on the room side of a lit socket.
        float peak = max(ALBEDO.r,max(ALBEDO.g,ALBEDO.b));
        float excess = max(0.0,peak-0.44);
        float shoulder = (peak-excess+excess/(1.0+2.6*excess))/max(peak,0.0001);
        ALBEDO *= mix(1.0,shoulder,smoothstep(0.0,0.45,headlamp));
    }
    ALBEDO *= fog_visibility*(1.0-shade_at_foot);
    EMISSION *= fog_visibility;
}
