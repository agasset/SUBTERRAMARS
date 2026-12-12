shader_type canvas_item;
render_mode unshaded;
uniform sampler2D rock_tex : source_color, filter_linear, repeat_enable;
uniform vec2 axis = vec2(0.0,1.0);
uniform vec2 player_local;
uniform float radius = 180.0;
uniform bool reveal = false;
varying vec2 p;
void vertex(){p=VERTEX;}
void fragment(){
 vec2 across=vec2(-axis.y,axis.x);
 vec2 uv=vec2(dot(p,axis)/460.0,dot(p,across)/165.0);
 vec2 mirrored=1.0-abs(fract(uv*0.5)*2.0-1.0);
 vec3 rock=texture(rock_tex,mirrored).rgb;
 float opacity=1.0;
 if(reveal){opacity=smoothstep(radius*0.72,radius,length(p-player_local));}
 COLOR=vec4(rock,opacity);
}
