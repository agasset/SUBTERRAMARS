shader_type canvas_item;
render_mode unshaded;
uniform int mask_count=0;
uniform vec4 mask_bounds[32];
uniform float mask_opacity[32];
uniform int room_vertex_count=0;
uniform vec2 room_vertices[128];
varying vec2 image_position;
void vertex() { image_position=VERTEX; }
void fragment() {
	// Fragment COLOR already includes TEXTURE and vertex/modulate color.
	// Sampling again squares the rock RGB (and alpha), making roofs black.
	vec4 color=COLOR;
	float alpha=1.0;
 bool inside=false;
 for(int i=0;i<128;i++) {
  if(i>=room_vertex_count) break;
  int j=(i+1)%max(room_vertex_count,1);
  vec2 a=room_vertices[i]; vec2 b=room_vertices[j];
  if((a.y>image_position.y)!=(b.y>image_position.y)) {
   float crossing=(b.x-a.x)*(image_position.y-a.y)/(b.y-a.y)+a.x;
   if(image_position.x<crossing) inside=!inside;
  }
 }
 if(inside) alpha=0.0;
	for (int i=0;i<32;i++) {
		if (i>=mask_count) break;
		vec2 d=(image_position-mask_bounds[i].xy)/max(mask_bounds[i].zw,vec2(0.001));
		if (abs(d.x)>=1.0 || abs(d.y)>=1.0) continue;
		alpha=min(alpha,mix(mask_opacity[i],1.0,smoothstep(0.48,1.0,length(d))));
	}
	COLOR=vec4(color.rgb,color.a*alpha);
}
