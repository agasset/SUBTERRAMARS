shader_type canvas_item;
uniform bool preview_all_drawn_visible = false;
// The spatial mesh already discards undiscovered geometry.
uniform bool geometry_owns_fog = false;
uniform vec4 spatial_background : source_color;
uniform vec3 shadow_ink : source_color = vec3(0.188,0.157,0.220);
render_mode unshaded;
uniform sampler2D scene: hint_screen_texture, repeat_disable, filter_nearest;
uniform sampler2D revealed: repeat_disable, filter_linear;
uniform sampler2D previous_revealed: repeat_disable, filter_linear;
uniform float reveal_progress = 1.0;
uniform int drone_reveal_count = 0;
uniform vec4 drone_reveal_paths[8];
uniform vec2 reveal_origin;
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
uniform bool spatial_beam = false;
uniform bool hostile_on = false;
uniform vec2 hostile;
uniform int light_count = 0;
uniform vec2 lamps[32];
uniform int fixture_bits = 0;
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
 float old_known=texture(previous_revealed,uv).r;
 vec2 room_edge=min(world-reveal_bounds.xy,reveal_bounds.zw-world);
 float room_area=smoothstep(0.0,24.0,min(room_edge.x,room_edge.y));
 float old_visibility=smoothstep(0.51,0.94,old_known);
 float dim=preview_all_drawn_visible ? 0.0 : room_dim*room_area*(1.0-old_visibility);
 bool outside_mask=uv.x<0.0 || uv.y<0.0 || uv.x>1.0 || uv.y>1.0;
 float fog=outside_mask ? 0.0 : smoothstep(0.51,0.94,known);
 if(!geometry_owns_fog && reveal_progress<1.0 && !outside_mask) {
  // Keep the visible floor and dissolve only the newly revealed area.
  float eased=reveal_progress*reveal_progress*(2.0-reveal_progress);
  float front=mix(4.5*cell_size,reveal_radius+24.0,eased);
  float dissolve=1.0-smoothstep(front-18.0,front+18.0,length(world-reveal_origin));
  if (drone_reveal_count > 0) {
   float swept = 0.0;
   for (int i=0; i<8; i++) {
    if (i>=drone_reveal_count) break;
    vec2 a=drone_reveal_paths[i].xy;
    vec2 b=drone_reveal_paths[i].zw;
    vec2 d=(b-a)/max(zoom,0.001);
    vec2 q=(p-a)/max(zoom,0.001);
    q.y/=max(iso_vertical_ratio,0.1);
    d.y/=max(iso_vertical_ratio,0.1);
    float t=clamp(dot(q,d)/max(dot(d,d),0.001),0.0,1.0);
    float dist=length(q-d*t);
    float radius=cell_size*5.0;
    swept=max(swept,1.0-smoothstep(radius*0.65,radius,dist));
   }
   dissolve=max(swept,smoothstep(0.72,1.0,reveal_progress));
  }
  fog=mix(fog,mix(old_visibility,max(old_visibility,fog),dissolve),room_area);
 }
 if (preview_all_drawn_visible) fog = 1.0;
 vec3 col = texture(scene,SCREEN_UV).rgb;
 float illumination=preview_all_drawn_visible ? 0.46 : mix(0.72,0.27,dim);
 vec3 tint=vec3(0.0);
 float glass=0.0;
 float bloom=0.0;
 float fixture_fill=0.0;
 for(int i=0;i<32;i++) {
  if(i>=light_count) break;
  bool fixture=(fixture_bits & (1 << i)) != 0;
  if (fixture) {
   vec2 local=(p-lamps[i])/zoom;
   float r2=dot(local,local);
   if(r2<64.0) {
    float power=smoothstep(0.0,0.58,inks[i].a)*smoothstep(1.6,3.2,zoom);
    glass=max(glass,power*(1.0-smoothstep(1.4,2.1,r2)));
    bloom=max(bloom,power*exp(-r2*0.095));
   }
  }
  vec2 d=(p-lamps[i])/vec2(radii[i],radii[i]*0.55);
  if(dot(d,d)>=1.0) continue;
  float strength=pow(max(0.0,1.0-length(d)),preview_all_drawn_visible ? 1.5 : 1.30);
  strength*=inks[i].a;
  strength*=0.97+0.03*sin(TIME*2.1+float(i)*1.7);
  if(strength>0.005) strength*=transmission(lamps[i],p);
  // The spatial floor already blends the overlapping pools. Restore only
  // the missing exposure here, once, even between closely spaced posts.
  if(fixture) {
   fixture_fill=max(fixture_fill,strength);
   continue;
  }
  illumination+=strength*(preview_all_drawn_visible ? 1.55 : 0.80);
  tint+=inks[i].rgb*strength*(preview_all_drawn_visible ? 0.05 : 0.075);
 }
 illumination=max(illumination,mix(illumination,1.0,smoothstep(0.0,0.55,fixture_fill)));
 float beam=0.0;
 // The 3D surfaces already carry the light. Adjust exposure only, without
 // adding colour to empty pixels or expanding the discovery mask.
 if(spatial_beam) {
  vec2 offset=(p-beam_origin)/vec2(1.0,iso_vertical_ratio);
  vec2 axis=normalize(facing+vec2(0.00001));
  float along=dot(offset,axis);
  float side=abs(dot(offset,vec2(-axis.y,axis.x)));
  float width=8.0*zoom+max(0.0,along)*0.55;
  float cone=(1.0-smoothstep(0.12,1.0,side/width))*smoothstep(0.0,8.0*zoom,along);
  cone*=1.0-smoothstep(0.36,1.0,along/(beam_radius*2.0));
  float local=1.0-smoothstep(3.0,26.0,length(offset)/zoom);
  illumination=max(illumination,mix(illumination,1.0,max(cone,local*0.8)));
 }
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
 fog=max(fog,smoothstep(0.02,0.60,beam));
 // A soft readability floor for already-rendered objects. This changes
 // exposure only, never fog/discovery or wall opacity.
 // Smoothstep is monotone. Only the nearest normalized ellipse matters.
 float nearest_fill_sq=1.0;
 for(int i=0;i<48;i++) {
  if(i>=object_fill_count) break;
  vec4 bounds=object_fill_bounds[i];
  vec2 relative=(p-bounds.xy)/max(bounds.zw,vec2(1.0));
  nearest_fill_sq=min(nearest_fill_sq,dot(relative,relative));
 }
 float object_fill=1.0-smoothstep(0.35,1.0,sqrt(nearest_fill_sq));
 illumination=mix(illumination,max(illumination,mix(0.90,0.35,dim)),object_fill*0.65);
 // Compress overlapping highlights instead of bleaching the sand white.
 float exposure=illumination<=1.0 ? illumination : 1.0+(preview_all_drawn_visible ? 0.36 : 0.30)*(1.0-exp(-(illumination-1.0)*1.7));
 float shade=1.0-smoothstep(0.45,1.05,illumination);
 vec3 base=mix(col,col*0.86+shadow_ink*0.14,shade*0.52);
 vec3 lit=base*exposure+tint*0.70+vec3(0.02,0.35,0.40)*beam*(preview_all_drawn_visible ? 0.12 : 0.32);
 lit=mix(lit,vec3(0.08,0.68,0.76),beam*(preview_all_drawn_visible ? 0.04 : 0.15));
 // Only restore bright pane pixels. The sprite pass owns the metalwork and wall cutout.
 float pane=glass*smoothstep(0.48,0.85,col.g);
 lit=max(lit,col*pane);
 lit+=vec3(1.0,0.58,0.19)*bloom*0.24*smoothstep(0.04,0.24,col.r);
 if (geometry_owns_fog) {
  // The rectangular reveal bounds include empty space. Fade unlit
  // silhouettes into the same exposed background as outside the bounds.
  if (dim>0.0 && illumination<0.72) {
   vec3 bg=spatial_background.rgb;
   float bg_shade=1.0-smoothstep(0.45,1.05,0.72);
   vec3 backdrop=mix(bg,bg*0.86+shadow_ink*0.14,bg_shade*0.52)*0.72;
   // Raise only the missing ambient component, preserving low-contrast
   // rock detail at the threshold instead of clipping it to a solid colour.
   vec3 local_bg=mix(bg,bg*0.86+shadow_ink*0.14,shade*0.52)*exposure;
   lit+=max(backdrop-local_bg,vec3(0.0))*(1.0-smoothstep(0.08,0.22,length(lit)));
  }
  COLOR=vec4(lit,1.0);
 } else {
 // The explorer is already known: fog must not crop its elevated helmet.
 float explorer=1.0-smoothstep(0.75,1.0,length((p-helmet)/vec2(6.0*zoom,9.0*zoom)));
 fog=max(fog,explorer);
 if(hostile_on) {
  float attacker=1.0-smoothstep(0.7,1.0,length((p-hostile)/vec2(14.0*zoom,11.0*zoom)));
  fog=max(fog,attacker);
 }
 float cloud=0.5+0.5*sin(world.x*0.095+sin(world.y*0.13)+TIME*0.18);
 vec3 mist=vec3(0.025,0.037,0.043)*(0.8+cloud*0.35);
 COLOR=vec4(mix(mist,lit,fog),1.0);
 }
}
