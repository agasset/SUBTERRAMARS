shader_type canvas_item;
render_mode unshaded;
uniform float damage = 0.0;
uniform float injury = 0.0;
uniform float hypoxia = 0.0;
uniform float strength = 0.55;
float seg(vec2 p, vec2 a, vec2 b){vec2 d=b-a;return length(p-a-d*clamp(dot(p-a,d)/max(dot(d,d),0.000001),0.0,1.0));}
float rnd(float x){return fract(sin(x*127.1+17.7)*43758.5453);}
void fragment(){
 vec2 aspect=vec2(SCREEN_PIXEL_SIZE.y/SCREEN_PIXEL_SIZE.x,1.0);
 vec2 p=UV*aspect;
 float edge=smoothstep(0.30,0.70,length((UV-0.5)*vec2(1.0,0.85)));
 float glass=0.0; float shadow=0.0;
 for(int i=0;i<4;i++){
  float f=float(i); float enable=smoothstep(f*0.21+0.02,f*0.21+0.19,damage);
  vec2 origin=vec2(mod(f,2.0)*0.86+0.07,0.18+rnd(f+3.0)*0.64)*aspect;
  for(int j=0;j<9;j++){
   float k=f*19.0+float(j); float ang=float(j)*0.698+rnd(k)*0.42;
   vec2 dir=vec2(cos(ang),sin(ang)); float reach=(0.045+rnd(k+9.0)*0.19)*(0.55+damage*0.45);
   vec2 a=origin; vec2 b=a+dir*reach*0.28; vec2 c=b+vec2(cos(ang+0.25),sin(ang+0.25))*reach*0.34;
   vec2 d=c+vec2(cos(ang-0.17),sin(ang-0.17))*reach*0.38;
   float dist=min(min(seg(p,a,b),seg(p,b,c)),seg(p,c,d));
   dist=min(dist,seg(p,b,b+vec2(cos(ang+0.85),sin(ang+0.85))*reach*0.24));
   dist=min(dist,seg(p,c,c+vec2(cos(ang-0.75),sin(ang-0.75))*reach*0.17));
   float w=SCREEN_PIXEL_SIZE.y*(0.55+rnd(k+5.0)*0.65);
   glass=max(glass,(1.0-smoothstep(w*0.25,w*1.6,dist))*enable*(0.35+rnd(k+2.0)*0.55));
   shadow=max(shadow,(1.0-smoothstep(w,w*3.0,dist))*enable*0.38);
  }
  float chip=1.0-smoothstep(0.001,0.006,length(p-origin)); glass=max(glass,chip*enable*0.7);
 }
 float shade=edge*hypoxia*0.58+shadow*strength;
 float red=edge*injury*0.32;
 glass*=strength*0.85;
 float alpha=clamp(shade+red+glass,0.0,0.82);
 vec3 rgb=(vec3(0.40,0.025,0.018)*red+vec3(0.78,0.88,0.92)*glass)/max(alpha,0.0001);
 COLOR=vec4(rgb,alpha);
}
