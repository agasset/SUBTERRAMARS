shader_type spatial;
render_mode cull_disabled, specular_disabled;

uniform sampler2D rock_texture : source_color, filter_nearest, repeat_enable;
uniform float rock_scale = 0.019;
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

void vertex() {
 rock_position = VERTEX * rock_scale;
 rock_normal = NORMAL;
 rock_color = COLOR;
 rock_strata_focus=max(strata_focus,UV.x);
}

void fragment() {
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
  ALBEDO*=mix(vec3(1.0),pigment,mix(0.88,0.95,focus));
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
 // The ceiling and formations use reflected fill to remain readable.
 // Apply it AFTER the mineral pigment, so it cannot wash out the bands
 // on the visor and stalactites while leaving only the lower wall coloured.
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
 ROUGHNESS = 1.0;
 // PARTIAL_GALLERY_ALPHA
}
