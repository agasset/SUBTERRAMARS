shader_type canvas_item;
uniform bool preview_all_drawn_visible = false;
uniform vec3 shadow_ink : source_color = vec3(0.188,0.157,0.220);
render_mode unshaded;
uniform sampler2D scene: hint_screen_texture, repeat_disable, filter_nearest;
uniform sampler2D revealed: repeat_disable, filter_linear;
uniform sampler2D previous_revealed: repeat_disable, filter_linear;
uniform float reveal_progress = 1.0;
uniform bool preserve_known = false;
uniform vec2 reveal_origin;
uniform vec2 reveal_forward;
uniform float reveal_radius = 1.0;
uniform vec4 reveal_bounds;
uniform float room_dim = 0.0;
uniform vec2 screen_origin;
uniform float zoom = 1.0;
uniform float iso_vertical_ratio = 0.57;
uniform vec2 grid_size;
uniform vec2 mask_offset;
uniform float cell_size = 10.0;
uniform vec2 helmet;
uniform vec2 beam_origin;
uniform vec2 facing;
uniform float beam_radius;
uniform bool beam_on = false;
uniform bool hostile_on = false;
uniform vec2 hostile;
uniform int light_count = 0;
uniform vec2 lamps[32];
uniform float radii[32];
uniform vec4 inks[32];
uniform int object_fill_count = 0;
uniform vec4 object_fill_bounds[48];
uniform int blocker_count = 0;
uniform vec3 blockers[8];
varying vec2 canvas_position;
float transmission(vec2 source, vec2 pixel) {
 vec2 ray=(pixel-source)/vec2(1.0,iso_vertical_ratio);
 float squared=max(dot(ray,ray),0.001);
 float visibility=1.0;
 for(int j=0;j<8;j++) {
  if(j>=blocker_count) break;
  vec2 offset=(blockers[j].xy-source)/vec2(1.0,iso_vertical_ratio);
  float t=dot(offset,ray)/squared;
  if(t>0.02 && t<0.97) {
   float distance_to_ray=length(offset-ray*t);
   visibility*=mix(0.22,1.0,smoothstep(blockers[j].z*0.65,blockers[j].z*1.25,distance_to_ray));
  }
 }
 return visibility;
}
void vertex() { canvas_position = VERTEX; }
void fragment() {
 // Keep the mask in the same logical coordinates as the game canvas,
 // including stretched windows and high-DPI displays.
 vec2 p = canvas_position;
 vec2 world = (p-screen_origin)/zoom; world.y /= iso_vertical_ratio;
 vec2 uv = (world+mask_offset)/(grid_size*cell_size);
 float known = texture(revealed, uv).r;
 float scan_wave=0.0;
 float beam_reveal=1.0;
 float room_reveal=1.0;
 float old_known=0.0;
 if (reveal_progress<1.0 || preserve_known) old_known=texture(previous_revealed,uv).r;
 vec2 room_edge=min(world-reveal_bounds.xy,reveal_bounds.zw-world);
 float room_area=smoothstep(0.0,24.0,min(room_edge.x,room_edge.y));
 float room_side=smoothstep(-12.0,28.0,dot(world-reveal_origin,reveal_forward));
 float old_visibility=smoothstep(0.51,0.94,old_known);
 float dim=preview_all_drawn_visible ? 0.0 : room_dim*room_area*(preserve_known ? 1.0-old_visibility : room_side);
 if(reveal_progress<1.0 && !preserve_known) {
  float distance_from_origin=length(world-reveal_origin);
  float eased=reveal_progress*reveal_progress*(2.0-reveal_progress);
  float front=mix(-8.0,reveal_radius+24.0,eased);
  float dissolve=1.0-smoothstep(front-24.0,front+8.0,distance_from_origin);
  known=mix(old_known,known,dissolve);
  beam_reveal=max(old_known,dissolve);
  float covered=room_area*mix(1.0,room_side,old_known);
  room_reveal=mix(1.0,dissolve,covered*(1.0-smoothstep(0.75,1.0,reveal_progress)));
  scan_wave=(1.0-smoothstep(0.0,5.0,abs(distance_from_origin-front)))*(1.0-reveal_progress)*0.18;
 }
 bool outside_mask=uv.x<0.0 || uv.y<0.0 || uv.x>1.0 || uv.y>1.0;
 float fog=outside_mask ? 0.0 : smoothstep(0.51,0.94,known);
 if(preserve_known && reveal_progress<1.0 && !outside_mask) {
  // Clear the remaining patches in place. The pattern is fixed to the cave floor.
  float patch=0.5+0.5*sin(world.x*0.046+sin(world.y*0.061))*cos(world.y*0.037-world.x*0.021);
  float dissolve=smoothstep(0.05+patch*0.20,0.70+patch*0.25,reveal_progress);
  fog=mix(old_visibility,max(old_visibility,fog),dissolve);
 }
 if (preview_all_drawn_visible) fog = 1.0;
 vec3 col = texture(scene,SCREEN_UV).rgb+vec3(0.1,0.8,0.9)*scan_wave;
 float illumination=preview_all_drawn_visible ? 0.46 : mix(0.72,0.27,dim);
 vec3 tint=vec3(0.0);
 for(int i=0;i<32;i++) {
  if(i>=light_count) break;
  vec2 d=(p-lamps[i])/vec2(radii[i],radii[i]*0.55);
  float strength=pow(max(0.0,1.0-length(d)),1.5);
  strength*=inks[i].a;
  strength*=0.97+0.03*sin(TIME*2.1+float(i)*1.7);
  if(strength>0.005) strength*=transmission(lamps[i],p);
  illumination+=strength*(preview_all_drawn_visible ? 1.55 : 0.68);
  tint+=inks[i].rgb*strength*(preview_all_drawn_visible ? 0.05 : 0.065);
 }
 float beam=0.0;
 if(beam_on) {
  vec2 delta=p-beam_origin;
  float dist=length(delta);
  float angle=dot(normalize(delta+vec2(0.0001)),normalize(facing));
  beam=smoothstep(0.80,0.96,angle)*(1.0-smoothstep(beam_radius*0.60,beam_radius,dist));
  if(beam>0.005) beam*=transmission(beam_origin,p);
  illumination+=beam*(preview_all_drawn_visible ? 1.18 : 0.86);
 }
 // The beam clears visual mist on every rendered surface, including elevated
 // walls whose screen pixels do not map back onto a revealed floor cell.
 fog=max(fog,smoothstep(0.02,0.60,beam)*beam_reveal);
 if (!preview_all_drawn_visible) fog*=room_reveal;
 // A soft readability floor for already-rendered objects. This changes
 // exposure only, never fog/discovery or wall opacity.
 float object_fill=0.0;
 for(int i=0;i<48;i++) {
  if(i>=object_fill_count) break;
  vec4 bounds=object_fill_bounds[i];
  float d=length((p-bounds.xy)/max(bounds.zw,vec2(1.0)));
  object_fill=max(object_fill,1.0-smoothstep(0.35,1.0,d));
 }
 illumination=mix(illumination,max(illumination,mix(0.90,0.35,dim)),object_fill*0.65);
 // Compress overlapping highlights instead of bleaching the sand white.
 float exposure=illumination<=1.0 ? illumination : 1.0+0.36*(1.0-exp(-(illumination-1.0)*1.7));
 float shade=1.0-smoothstep(0.45,1.05,illumination);
 vec3 base=mix(col,col*0.86+shadow_ink*0.14,shade*0.52);
 vec3 lit=base*exposure+tint*0.70+vec3(0.02,0.35,0.40)*beam*(preview_all_drawn_visible ? 0.12 : 0.32);
 lit=mix(lit,vec3(0.08,0.68,0.76),beam*(preview_all_drawn_visible ? 0.04 : 0.15));
 // The explorer is already known: fog must not crop its elevated helmet.
 float explorer=1.0-smoothstep(0.75,1.0,length((p-helmet)/vec2(6.0*zoom,9.0*zoom)));
 if (reveal_progress>=1.0) fog=max(fog,explorer);
 if(hostile_on) {
  float attacker=1.0-smoothstep(0.7,1.0,length((p-hostile)/vec2(14.0*zoom,11.0*zoom)));
  fog=max(fog,attacker);
 }
 float cloud=0.5+0.5*sin(world.x*0.095+sin(world.y*0.13)+TIME*0.18);
 vec3 mist=vec3(0.025,0.037,0.043)*(0.8+cloud*0.35);
 COLOR=vec4(mix(mist,lit,fog),1.0);
}
