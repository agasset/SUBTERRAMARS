shader_type canvas_item;
render_mode unshaded;

uniform vec2 tile;
uniform vec4 eye_a;
uniform vec4 eye_b;
uniform float shut;
uniform float clock;

vec3 eyelid(vec3 skin, vec2 p, vec4 eye, sampler2D atlas, vec2 texel) {
	vec2 q = (p - eye.xy) / eye.zw;
	if (shut <= 0.0 || abs(q.x) > 1.0 || abs(q.y) > 1.6) return skin;
	float curve = 1.0 - q.x*q.x;
	float rim = mix(-1.16, 0.92, shut) * curve + 0.14*q.x;
	float mask = smoothstep(0.0,0.27,curve) * smoothstep(-1.6,-0.83,q.y)
		* (1.0-smoothstep(rim+0.12,rim+0.36,q.y)) * smoothstep(0.0,0.3,shut);
	// Borrow a patch of cheek texture, keeping the pixel grain across the lid.
	vec2 sample_at = eye.xy + eye.zw*vec2(q.x*0.68,2.4+q.y*0.48);
	vec3 lid = texture(atlas,(tile+sample_at)*texel).rgb;
	float highlight = max(0.0,1.0-dot(q*vec2(1.0,0.84),q*vec2(1.0,0.84)));
	lid *= 0.48+0.42*highlight;
	lid *= 0.14+0.86*smoothstep(0.08,0.32,abs(q.y-rim));
	return mix(skin,lid,mask);
}

void fragment() {
	vec2 p = floor(UV * 512.0) + 0.5;
	vec3 face = texture(TEXTURE,(tile+p)*TEXTURE_PIXEL_SIZE).rgb;
	face = eyelid(face,p,eye_a,TEXTURE,TEXTURE_PIXEL_SIZE);
	face = eyelid(face,p,eye_b,TEXTURE,TEXTURE_PIXEL_SIZE);
	float fade = 1.0-smoothstep(0.32,0.50,length((UV-vec2(0.50,0.40))*vec2(1.0,0.85)));
	float shine = 1.0-smoothstep(0.0,0.15,abs(UV.x+0.34*UV.y-clock*0.18));
	vec3 glass = face * vec3(0.72,1.05,1.19) + vec3(0.02,0.12,0.17)*(0.4+shine);
	COLOR = vec4(glass,fade*smoothstep(0.3,1.9,clock)*(0.81+0.07*sin(clock*1.7)));
}
