shader_type spatial;
render_mode cull_disabled, specular_disabled;

uniform sampler2D rock_texture : source_color, filter_nearest, repeat_enable;
uniform float rock_scale = 0.019;
// OXIDAT_42: refined surface-local pixel art.
uniform bool oxidat41_pixel = false;
uniform float oxidat41_cell = 0.46;
uniform bool oxidat14_wall = false;
uniform bool oxidat21_displacement = false;
uniform float oxidat21_amplitude = 2.1;
uniform bool oxidat18_blocks = false;
uniform sampler2D oxidat15_normal : filter_linear_mipmap, repeat_enable;
uniform sampler2D oxidat15_height : filter_linear_mipmap, repeat_enable;
uniform float oxidat15_relief : hint_range(0.0, 2.0) = 0.85;
varying vec3 relief_axis_x;
varying vec3 relief_axis_y;
varying vec3 relief_axis_z;
uniform float saturation : hint_range(0.0, 1.0) = 0.42;
uniform bool neutral_rock = false;
uniform bool oxide_polish = false;
uniform bool crystal_preview = false;
uniform float strata_focus = 0.0;
uniform float brightness : hint_range(0.0, 1.0) = 0.82;
uniform vec3 oxide_tint : source_color = vec3(0.86, 0.80, 0.75);
uniform bool portal_floor_feather = false;
uniform float ceiling_bounce = 0.0;
uniform float ceiling_start = 10000.0;
uniform int wall_crack_count = 0;
uniform vec4 wall_crack_centers[8];
uniform vec4 wall_crack_bases[8];
uniform vec2 wall_crack_inward[8];
uniform sampler2D wall_crack_0 : source_color, filter_nearest, repeat_disable;
uniform sampler2D wall_crack_1 : source_color, filter_nearest, repeat_disable;
uniform sampler2D wall_crack_2 : source_color, filter_nearest, repeat_disable;
varying vec3 rock_position;
varying vec3 rock_normal;
varying vec4 rock_color;
varying float rock_strata_focus;

// OXIDAT_23: continuous, low-frequency coordinate warp shared by all maps.
vec3 oxidat23_coords(vec3 p) {
 vec3 q = p * (1.65 / 1.35);
 return q + 0.13 * vec3(sin(q.y*1.1 + q.z*0.7), sin(q.x*0.8 - q.z*0.9), sin(q.x*0.7 + q.y*0.8));
}

// OXIDAT_26: two spatially coherent scales of the original rock, with
// different bedding orientations. The old displacement is left untouched.
vec2 oxidat26_uv(vec2 uv, float angle, vec2 offset) {
 float c = cos(angle); float sn = sin(angle);
 return vec2(c*uv.x-sn*uv.y,sn*uv.x+c*uv.y)*0.63+offset;
}
float oxidat26_mix(vec3 p) {
 return smoothstep(-0.65,0.65,sin(p.x*1.35+p.z*1.1+p.y*0.8)+0.4*sin(p.z*2.7-p.y*1.8+p.x));
}
// OXIDAT_28: spatial cellular fractures, fixed in room coordinates.
// Local material detail only; no displacement or change to the opening mask.
vec3 oxidat28_hash(vec3 p) {
 return fract(sin(vec3(dot(p,vec3(127.1,311.7,74.7)),dot(p,vec3(269.5,183.3,246.1)),dot(p,vec3(113.5,271.9,124.6))))*43758.5453);
}
vec2 oxidat28_cells(vec3 p) {
 vec3 cell=floor(p); vec3 local=fract(p);
 float first=10.0; float second=10.0;
 for (int x=-1; x<=1; x++) {
  for (int y=-1; y<=1; y++) {
   for (int z=-1; z<=1; z++) {
    vec3 offset=vec3(float(x),float(y),float(z));
    vec3 delta=offset+0.15+0.70*oxidat28_hash(cell+offset)-local;
    float d=dot(delta,delta);
    if (d<first) { second=first; first=d; }
    else if (d<second) { second=d; }
   }
  }
 }
 return vec2(sqrt(first),sqrt(second)-sqrt(first));
}
void vertex() {
 relief_axis_x = normalize(MODELVIEW_MATRIX[0].xyz);
 relief_axis_y = normalize(MODELVIEW_MATRIX[1].xyz);
 relief_axis_z = normalize(MODELVIEW_MATRIX[2].xyz);
 rock_position = VERTEX * rock_scale;
 rock_normal = NORMAL;
 rock_color = COLOR;
 rock_strata_focus=max(strata_focus,UV.x);
 // Keep the undisplaced position and normal for all three material maps.
 // Negative UV.y encodes the wall envelope, never the floor or portal lip.
 if (oxidat21_displacement && UV.y < -0.00001) {
  vec3 w = pow(abs(normalize(NORMAL)), vec3(5.2));
  w /= max(dot(w,vec3(1.0)),0.0001);
  vec3 p = oxidat23_coords(rock_position);
  float h = textureLod(oxidat15_height, vec2(p.z,-p.y), 0.0).r*w.x
          + textureLod(oxidat15_height, vec2(p.x,p.z), 0.0).r*w.y
          + textureLod(oxidat15_height, vec2(p.x,-p.y), 0.0).r*w.z;
  VERTEX += normalize(NORMAL) * (h-0.35) * oxidat21_amplitude * clamp(-UV.y,0.0,1.0);
 }
}

void fragment() {
 vec3 pixel_pos = rock_position;
 if (oxidat41_pixel) {
  float cell = max(0.0001, oxidat41_cell * rock_scale);
  pixel_pos = (floor(rock_position / cell) + vec3(0.5)) * cell;
 }
 // Coverage is baked only at the floor contact of the carved underside.
 // Solid room faces keep ordinary opaque depth; original textures are intact.
 if (portal_floor_feather && rock_color.a < 0.999) {
  float coverage = fract(sin(dot(floor(FRAGCOORD.xy), vec2(12.9898,78.233))) * 43758.5453);
  if (rock_color.a <= coverage) discard;
 }
 vec3 weights = pow(abs(normalize(rock_normal)), vec3(oxide_polish ? 2.0 : 4.0));
 weights /= max(dot(weights, vec3(1.0)), 0.0001);
 vec3 stone = texture(rock_texture, rock_position.zy).rgb * weights.x
            + texture(rock_texture, rock_position.xz).rgb * weights.y
            + texture(rock_texture, rock_position.xy).rgb * weights.z;
 if (oxide_polish) {
  vec3 large_stone=texture(rock_texture,rock_position.zy*0.52).rgb*weights.x
                 +texture(rock_texture,rock_position.xz*0.52).rgb*weights.y
                 +texture(rock_texture,rock_position.xy*0.52).rgb*weights.z;
  stone=mix(stone,large_stone,0.44);
  // Quiet granular contrast so the large forms carry the scene.
  float local_value=dot(stone,vec3(0.2126,0.7152,0.0722));
  stone=mix(vec3(local_value*0.82+0.065),stone,0.76);
 }
 if (oxidat14_wall) {
  vec3 w = pow(abs(normalize(rock_normal)), vec3(oxidat21_displacement ? 5.2 : 8.0));
  w /= max(dot(w,vec3(1.0)),0.0001);
  vec3 pos = (oxidat21_displacement ? oxidat23_coords(pixel_pos) : pixel_pos * 1.65);
  stone = texture(rock_texture, vec2(pos.z,-pos.y)).rgb * w.x
        + texture(rock_texture, vec2(pos.x,pos.z)).rgb * w.y
        + texture(rock_texture, vec2(pos.x,-pos.y)).rgb * w.z;
  if (oxidat21_displacement) {
   vec3 alternate = texture(rock_texture,oxidat26_uv(vec2(pos.z,-pos.y),0.88,vec2(0.17,0.39))).rgb*w.x
                  + texture(rock_texture,oxidat26_uv(vec2(pos.x,pos.z),-0.64,vec2(0.41,0.13))).rgb*w.y
                  + texture(rock_texture,oxidat26_uv(vec2(pos.x,-pos.y),-0.78,vec2(0.23,0.61))).rgb*w.z;
   float blend = mix(0.54,0.89,oxidat26_mix(rock_position));
   stone = mix(stone,alternate,blend);
   float tone = dot(stone,vec3(0.2126,0.7152,0.0722));
   stone = mix(stone,vec3(tone)*vec3(1.22,0.94,0.80),0.18);
  }
 }
 float value = dot(stone, vec3(0.2126, 0.7152, 0.0722));
 if (neutral_rock) stone=vec3(value);
 // Broader strata with restrained microcontrast, preserving the original art.
 stone = mix(vec3(value),stone,0.86);
 float strata=0.94+0.06*sin(rock_position.y*5.0+sin(rock_position.x*2.0+rock_position.z*1.4));
 ALBEDO = mix(vec3(value), stone, saturation) * oxide_tint * brightness * rock_color.rgb * strata;
 // Baked indirect response for the high ceiling: retain the rock pattern
 // in deep shadow. Apertures and low walls receive none of this fill.
 float high_rock = smoothstep(ceiling_start, ceiling_start + 4.0, rock_position.y / rock_scale);
 float mineral_fill = 0.0;
 if (oxide_polish) {
  // Warm brown/rust strata stay within the approved oxidized-cave palette.
  // This is reflected colour, not lava fissures or a screen-space glow.
  vec3 p=rock_position/rock_scale;
  // Same spatial bedding as the mesh relief. Static mineral colour,
  // continuous across wall, crown and formations; no animated lava lines.
  float phase=p.y*0.34+p.z*0.085+p.x*0.025+sin(p.x*0.045+p.z*0.035)*1.25+0.28*sin(p.x*0.11-p.z*0.07)+0.55*sin(p.x*0.065-p.z*0.055+p.y*0.045);
  float bed=0.5+0.5*sin(phase);
  float focus=clamp(rock_strata_focus,0.0,1.0);
  vec3 earth=mix(vec3(0.86,0.82,0.78),vec3(0.78,0.72,0.64),focus);
  vec3 rust=mix(vec3(1.17,0.96,0.80),vec3(1.30,1.02,0.72),focus);
  if (neutral_rock) { earth=vec3(0.78,0.84,0.88); rust=vec3(1.08,1.13,1.16); }
  if (crystal_preview) { earth=vec3(0.73,0.84,0.91); rust=vec3(0.96,1.16,1.22); }
  vec3 pigment=mix(earth,rust,smoothstep(0.14,0.88,bed));
  // G07: soften the rust bands in the oxidized palette to match the props.
  float pigment_strength = (!neutral_rock && !crystal_preview) ? mix(0.76,0.86,focus) : mix(0.88,0.95,focus);
  ALBEDO*=mix(vec3(1.0),pigment,pigment_strength);
  float ribbons=0.5+0.5*sin(phase*2.0+0.35*sin(p.x*0.12+p.z*0.07));
  ALBEDO*=mix(vec3(1.0),mix(crystal_preview ? vec3(0.79,0.88,0.96) : vec3(0.91,0.85,0.77),crystal_preview ? vec3(0.96,1.12,1.18) : vec3(1.08,1.0,0.89),ribbons),0.35);
  float weather=0.65+0.35*sin(p.x*0.065-p.z*0.055);
  float ledge=smoothstep(0.87,0.995,bed)*weather*(0.45+0.55*smoothstep(-0.10,0.65,rock_normal.y));
  ALBEDO=mix(ALBEDO,ALBEDO*(crystal_preview ? vec3(0.91,1.18,1.26) : vec3(1.40,1.13,0.73)),ledge*0.48);
  // Mineral deposits stain the existing rock instead of tracing a contour.
  // Broad feathered bedding, broken by spatial variation and stone grain,
  // retains the original cracks, shadows and texture within the ochre.
  float deposit_grain=0.5+0.25*sin(p.x*0.21+p.z*0.17+sin(p.y*0.31))+0.25*sin(p.y*0.43-p.x*0.13+p.z*0.27);
  float gold_deposit=smoothstep(0.66,0.96,bed)*smoothstep(0.35,0.72,deposit_grain);
  gold_deposit*=0.35+0.65*smoothstep(0.08,0.28,value);
  ALBEDO*=mix(vec3(1.0),crystal_preview ? vec3(0.91,1.31,1.42) : neutral_rock ? vec3(1.18,1.23,1.28) : vec3(1.48,1.20,0.78),gold_deposit*0.60);
  mineral_fill=0.06*ledge+0.10*high_rock+0.60*focus;
  if (crystal_preview) mineral_fill=0.04*ledge+0.06*high_rock+0.28*focus;
 }
 if (oxidat14_wall) {
  ALBEDO = mix(vec3(value),stone,oxidat21_displacement ? 0.782 : 0.92) * mix(vec3(1.0),rock_color.rgb,0.28);
  mineral_fill = 0.2875;
  // OXIDAT_15: use the same coordinates and weights as the approved colour map.
  vec3 rw = pow(abs(normalize(rock_normal)), vec3(oxidat21_displacement ? 5.2 : 8.0));
  rw /= max(dot(rw,vec3(1.0)),0.0001);
  vec3 rp = (oxidat21_displacement ? oxidat23_coords(pixel_pos) : pixel_pos * 1.65);
  vec2 u0 = vec2(rp.z,-rp.y);
  vec2 u1 = vec2(rp.x,rp.z);
  vec2 u2 = vec2(rp.x,-rp.y);
  vec3 n0 = texture(oxidat15_normal,u0).rgb * 2.0 - 1.0;
  vec3 n1 = texture(oxidat15_normal,u1).rgb * 2.0 - 1.0;
  vec3 n2 = texture(oxidat15_normal,u2).rgb * 2.0 - 1.0;
  if (oxidat21_displacement) {
   vec3 a0=texture(oxidat15_normal,oxidat26_uv(u0,0.88,vec2(0.17,0.39))).rgb*2.0-1.0;
   vec3 a1=texture(oxidat15_normal,oxidat26_uv(u1,-0.64,vec2(0.41,0.13))).rgb*2.0-1.0;
   vec3 a2=texture(oxidat15_normal,oxidat26_uv(u2,-0.78,vec2(0.23,0.61))).rgb*2.0-1.0;
   float blend=mix(0.54,0.89,oxidat26_mix(rock_position));
   a0.xy=vec2(cos(0.88)*a0.x+sin(0.88)*a0.y,-sin(0.88)*a0.x+cos(0.88)*a0.y);
   a1.xy=vec2(cos(-0.64)*a1.x+sin(-0.64)*a1.y,-sin(-0.64)*a1.x+cos(-0.64)*a1.y);
   a2.xy=vec2(cos(-0.78)*a2.x+sin(-0.78)*a2.y,-sin(-0.78)*a2.x+cos(-0.78)*a2.y);
   n0=mix(n0,a0,blend); n1=mix(n1,a1,blend); n2=mix(n2,a2,blend);
  }
  vec3 slope = vec3(0.0,-n0.y,n0.x) * rw.x
             + vec3(n1.x,0.0,n1.y) * rw.y
             + vec3(n2.x,-n2.y,0.0) * rw.z;
  vec3 view_slope = relief_axis_x*slope.x + relief_axis_y*slope.y + relief_axis_z*slope.z;
  vec3 surface_normal = normalize(NORMAL);
  view_slope -= surface_normal * dot(view_slope,surface_normal);
  // OXIDAT_25: vary the optical relief without moving the mesh or portals.
  float relief_gain = 1.0;
  if (oxidat21_displacement) {
   vec3 bp = rock_position / max(rock_scale, 0.0001);
   float zones = 0.5 + 0.25*sin(bp.x*0.057 + bp.z*0.041 + bp.y*0.065)
                     + 0.25*sin(bp.z*0.081 - bp.x*0.034 - bp.y*0.052);
   relief_gain = mix(0.42, 0.70, smoothstep(0.15,0.85,zones));
   // The upper exposed surface is less deeply weathered than the wall.
   relief_gain *= mix(1.0,0.85,smoothstep(0.40,0.90,abs(normalize(rock_normal).y)));
  }
  if (oxidat41_pixel) {
  // OXIDAT_43: restrained facet-like optical normals, not mesh displacement.
  vec3 facet_slope = floor(view_slope * 6.0 + vec3(0.5)) / 6.0;
  view_slope = mix(view_slope, facet_slope, 0.62);
 }
 NORMAL = normalize(surface_normal + view_slope * oxidat15_relief * relief_gain);
  float relief_height = texture(oxidat15_height,u0).r * rw.x
                      + texture(oxidat15_height,u1).r * rw.y
                      + texture(oxidat15_height,u2).r * rw.z;
  if (oxidat21_displacement) {
   float alternate_h=texture(oxidat15_height,oxidat26_uv(u0,0.88,vec2(0.17,0.39))).r*rw.x
                    +texture(oxidat15_height,oxidat26_uv(u1,-0.64,vec2(0.41,0.13))).r*rw.y
                    +texture(oxidat15_height,oxidat26_uv(u2,-0.78,vec2(0.23,0.61))).r*rw.z;
   relief_height=mix(relief_height,alternate_h,mix(0.54,0.89,oxidat26_mix(rock_position)));
  }
  ALBEDO *= mix(oxidat21_displacement ? 0.95 : 0.91, oxidat21_displacement ? 1.05 : 1.12, smoothstep(0.12,0.88,relief_height));
  // OXIDAT_24: room-only shading. Keep the approved texture, UV mapping,
  // displacement, vertex coverage and portal geometry from OXIDAT_23.
  if (oxidat21_displacement) {
   vec3 base_pos = pixel_pos / max(rock_scale, 0.0001);
   float weather = 0.5 + 0.25 * sin(base_pos.x * 0.067 + base_pos.z * 0.049 + sin(base_pos.y * 0.075))
                       + 0.25 * sin(base_pos.z * 0.039 - base_pos.x * 0.053 + base_pos.y * 0.043);
   // Broad neutral variation breaks repeated texture without shifting hue.
   ALBEDO *= mix(0.94, 1.06, weather);
   // OXIDAT_27: broad crown weathering, continuous across the rounded lip.
   float crown_face=smoothstep(0.25,0.86,abs(normalize(rock_normal).y));
   float crown_weather=0.5+0.5*sin(base_pos.x*0.19+base_pos.z*0.13+0.7*sin(base_pos.z*0.21));
   ALBEDO*=mix(1.0,mix(0.89,1.04,crown_weather),crown_face*0.65);
   float recess = 1.0 - smoothstep(0.12, 0.48, relief_height);
   float ridge = smoothstep(0.45, 0.86, relief_height);
   ALBEDO *= 1.0 - 0.045 * recess + 0.022 * ridge;
   // Broken diagonal mineral weathering; no artificial glowing fissures.
   float vertical = 1.0 - smoothstep(0.30,0.82,abs(normalize(rock_normal).y));
   float phase = base_pos.x*0.14 - base_pos.z*0.17 + base_pos.y*0.085
                 + 0.6*sin(base_pos.z*0.11 + base_pos.y*0.09);
   float seam = pow(0.5+0.5*sin(phase), 7.0) * smoothstep(0.28,0.72,weather);
   ALBEDO *= 1.0 - 0.065 * seam * vertical;
   float lum = dot(ALBEDO, vec3(0.2126,0.7152,0.0722));
   float highlight = smoothstep(0.14,0.55,lum);
   ALBEDO = mix(ALBEDO,vec3(lum)*vec3(1.14,0.99,0.88),0.20*highlight);
   ALBEDO *= 1.0 - 0.15*highlight;
   // Irregular, locally interrupted fractures and ochre deposits.
   // Coarse structure and thin seams share the same 3D rock coordinates.
   vec3 geo=base_pos*vec3(0.080,0.102,0.080);
   geo+=0.19*vec3(sin(geo.y*2.7+geo.z),sin(geo.x*2.4-geo.z*1.7),sin(geo.y*2.1-geo.x));
   vec2 geology=oxidat28_cells(geo);
   float exposure=smoothstep(0.26,0.68,weather)*mix(0.38,1.0,vertical);
   float fissure=(1.0-smoothstep(0.012,0.065,geology.y))*exposure;
   float fracture_lip=(smoothstep(0.022,0.065,geology.y)-smoothstep(0.078,0.15,geology.y))*exposure;
   float vein=fracture_lip*smoothstep(0.42,0.72,relief_height);
   float face= (1.0-smoothstep(0.28,0.70,geology.x))*exposure;
   ALBEDO*=1.0-0.42*fissure+0.12*fracture_lip+0.065*face;
   ALBEDO*=mix(vec3(1.0),vec3(1.12,1.04,0.86),vein*0.52);
   mineral_fill*=1.0-0.30*fissure;
   // Fine local definition from the existing height map, no new texture.
   ALBEDO*=mix(0.965,1.045,smoothstep(0.27,0.72,relief_height));
   if (oxidat41_pixel) {
    // Stylize existing height facets without introducing larger pixel cells.
    float terrace = 0.0;
    terrace += 0.25 * smoothstep(0.23,0.28,relief_height);
    terrace += 0.25 * smoothstep(0.40,0.45,relief_height);
    terrace += 0.25 * smoothstep(0.57,0.62,relief_height);
    terrace += 0.25 * smoothstep(0.74,0.79,relief_height);
    ALBEDO *= mix(0.92,1.08,terrace);
   }
   // Reduce reflected fill in recesses, keeping the ceiling readable.
   mineral_fill *= 0.72 * (1.0 - 0.12 * recess);
   // Soft wall-to-ground contact, with irregular depth along the contour.
   // Do not touch the portal coverage or the actual floor geometry.
   float vertical_face = 1.0 - smoothstep(0.30, 0.82, abs(normalize(rock_normal).y));
   float contact_depth = mix(2.0, 4.0, weather);
   float contact = (1.0 - smoothstep(0.0, contact_depth, max(base_pos.y, 0.0))) * vertical_face;
   ALBEDO *= 1.0 - 0.10 * contact;
   mineral_fill *= 1.0 - 0.12 * contact;
  }
 }
 // The ceiling and formations use reflected fill to remain readable.
 // Apply it AFTER the mineral pigment, so it cannot wash out the bands
 // on the visor and stalactites while leaving only the lower wall coloured.
 if (oxidat18_blocks) {
  float face_light = clamp(dot(normalize(rock_normal),normalize(vec3(-0.3,0.9,-0.3)))*0.5+0.5,0.0,1.0);
  ALBEDO *= mix(0.80,1.25,face_light);
  mineral_fill = max(mineral_fill, mix(0.25,0.48,face_light));
 }
 EMISSION=ALBEDO*(ceiling_bounce*high_rock+mineral_fill);
 // Surface-local artwork follows the real wall faces and their occlusion.
 // Never project across openings, onto crowns, or onto the opposite face.
 for (int i = 0; i < 8; i++) {
  if (i >= wall_crack_count) break;
  vec3 offset = rock_position / rock_scale - wall_crack_centers[i].xyz;
  vec2 tangent = wall_crack_bases[i].xy;
  vec2 inward = wall_crack_inward[i];
  vec2 uv = vec2(dot(offset.xz, tangent) / wall_crack_bases[i].z + 0.5,
                 0.5 - offset.y / wall_crack_bases[i].w);
  if (dot(normalize(rock_normal).xz, inward) < 0.6 || abs(dot(offset.xz, inward)) > 1.4) continue;
  if (any(lessThan(uv, vec2(0.0))) || any(greaterThan(uv, vec2(1.0)))) continue;
  vec2 artwork_uv = vec2(uv.y, 1.0 - uv.x);
  vec4 crack = texture(wall_crack_0, artwork_uv);
  if (wall_crack_centers[i].w > 1.5) crack = texture(wall_crack_2, artwork_uv);
  else if (wall_crack_centers[i].w > 0.5) crack = texture(wall_crack_1, artwork_uv);
  float hot = smoothstep(0.18, 0.65, crack.r - crack.b);
  vec3 rock_ink = crack.rgb * vec3(0.76, 0.68, 0.62);
  ALBEDO = mix(ALBEDO, rock_ink, crack.a * 0.88);
  EMISSION += crack.rgb * hot * crack.a * 0.18;
 }
 // Oxidized room contact: feather the base of vertical rock into the floor.
 // Room crown materials have a positive ceiling datum; separate formations
 // and galleries retain their original shading.
 if (oxide_polish && !neutral_rock && !crystal_preview && ceiling_start > 0.0 && ceiling_start < 9999.0) {
  float height_above_floor = max(rock_position.y / max(rock_scale, 0.0001), 0.0);
  float vertical_face = 1.0 - smoothstep(0.35, 0.90, abs(normalize(rock_normal).y));
  float contact_depth = clamp(ceiling_start * 0.16, 2.0, 7.0);
  float contact = (1.0 - smoothstep(0.0, contact_depth, height_above_floor)) * vertical_face;
  ALBEDO *= mix(vec3(1.0), vec3(0.72, 0.65, 0.61), contact * 0.65);
  EMISSION *= 1.0 - contact * 0.38;
 }
 if (oxidat41_pixel) {
  // Quantize perceptual colour, then return to linear shading space.
  vec3 perceptual = sqrt(clamp(ALBEDO, vec3(0.0), vec3(1.0)));
  // Shared luminance bands retain the original warm hue rather than
  // posterizing the RGB channels independently into noisy coloured blocks.
  float perceptual_luma = dot(perceptual, vec3(0.2126,0.7152,0.0722));
  float band = floor(perceptual_luma * 23.0 + 0.5) / 23.0;
  vec3 stepped = clamp(perceptual * (mix(perceptual_luma,band,0.72) / max(perceptual_luma,0.0001)),vec3(0.0),vec3(1.0));
  vec3 old_albedo = ALBEDO;
  ALBEDO = stepped * stepped;
  EMISSION *= ALBEDO / max(old_albedo, vec3(0.015));
 }
 ROUGHNESS = 1.0;
 // PARTIAL_GALLERY_ALPHA
}
