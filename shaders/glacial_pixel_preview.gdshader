shader_type canvas_item;
render_mode unshaded, blend_disabled;
uniform sampler2D scene : hint_screen_texture, repeat_disable, filter_nearest;
uniform int style : hint_range(1,3) = 2;
uniform vec4 status_bounds;
float lum(vec3 c) { return dot(c,vec3(0.25,0.64,0.11)); }
vec3 sample_at(vec2 uv) { return textureLod(scene,uv,0.0).rgb; }
void fragment(){
	vec2 px=SCREEN_UV/SCREEN_PIXEL_SIZE;
	if(all(greaterThanEqual(px,status_bounds.xy)) && all(lessThan(px,status_bounds.zw))){
		COLOR=vec4(sample_at(SCREEN_UV),1.0);
	}else{
		bool soft=style==1;
		bool retro=style==3;
		float cell=retro?4.0:2.0;
		vec2 step_uv=cell*SCREEN_PIXEL_SIZE;
		vec2 id=floor(px/cell);
		vec2 uv=(id+0.5)*step_uv;
		vec2 o=SCREEN_PIXEL_SIZE*(retro?1.5:0.5);
		vec3 mid=sample_at(uv);
		vec3 box=(sample_at(uv+o)+sample_at(uv-o)+sample_at(uv+vec2(o.x,-o.y))+sample_at(uv+vec2(-o.x,o.y)))*0.25;
		vec3 col=mix(mid,box,soft?0.85:0.72);
		vec3 a=sample_at(uv+vec2(step_uv.x,0));
		vec3 b=sample_at(uv-vec2(step_uv.x,0));
		vec3 c=sample_at(uv+vec2(0,step_uv.y));
		vec3 d=sample_at(uv-vec2(0,step_uv.y));
		vec3 mean=(a+b+c+d)*0.25;
		float y=lum(col);
		float edge=lum(max(max(a,b),max(c,d)))-y;
		// Prefer the dark side of a boundary. Keep point lights intact.
		float ink=smoothstep(0.095,0.38,edge)*(1.0-smoothstep(0.26,0.65,y));
		float power=soft?0.22:(retro?0.59:0.48);
		col+=clamp(col-mean,vec3(-0.085),vec3(0.105))*power;
		col*=1.0-ink*power*0.52;
		col=mix(vec3(lum(col)),col,1.0+power*0.24);
		float light=smoothstep(0.20,0.85,y);
		col+=power*light*(1.0-light)*vec3(0.115,0.085,0.055);
		col+=power*vec3(0.005,0.026,0.064)*smoothstep(0.02,0.22,y)*(1.0-light);
		float levels=soft?48.0:(retro?10.0:20.0);
		float pattern=mod(id.x+id.y,2.0)-0.5;
		vec3 lifted=sqrt(clamp(col,vec3(0.0),vec3(1.0)));
		vec3 bands=floor(lifted*levels+0.5+pattern*(retro?0.32:0.045))/levels;
		col=mix(col,bands*bands,soft?0.6:1.0);
		col=mix(sample_at(SCREEN_UV),col,smoothstep(0.038,0.092,y)*(soft?0.58:1.0));
		COLOR=vec4(clamp(col,vec3(0.0),vec3(1.0)),1.0);
	}
}
