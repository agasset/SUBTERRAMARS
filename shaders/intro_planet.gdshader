shader_type canvas_item;
render_mode unshaded;

uniform sampler2D maps : source_color, filter_linear, repeat_disable;
uniform bool earth;
uniform float longitude;
uniform float tilt;

void fragment() {
	vec2 p = (UV - 0.5) * 2.16;
	float r = length(p);
	vec3 sun = normalize(vec3(-0.88, -0.5, 0.48));
	vec3 normal = vec3(p, sqrt(max(0.0, 1.0 - dot(p,p))));
	float light = dot(normal, sun);
	vec3 air = earth ? vec3(0.28,0.72,1.0) : vec3(1.0,0.56,0.27);
	float day = smoothstep(-0.15,0.42,light);
	float halo = exp(-65.0*max(0.0,r-1.0)) * (0.09+0.74*day);
	if (r > 1.0) {
		COLOR = vec4(air,halo);
	} else {
		// Inverse orthographic projection, with axial tilt and a moving meridian.
		vec2 xy = mat2(vec2(cos(tilt),sin(tilt)),vec2(-sin(tilt),cos(tilt))) * p;
		float u = fract(longitude + atan(xy.x,normal.z)/TAU);
		float v = clamp(0.5 + asin(clamp(xy.y,-1.0,1.0))/PI,0.006,0.994);
		vec3 surface = texture(maps,vec2(u,0.5*v+(earth ? 0.0 : 0.5))).rgb;
		float rim = pow(1.0-normal.z,3.0);
		vec3 dusk = vec3(0.018,0.035,0.075) + surface * 0.07;
		vec3 lit = surface * (0.46+0.59*max(light,0.0)) + air*0.07;
		vec3 result = mix(dusk,lit,day) + air*rim*(0.1+0.68*day);
		COLOR = vec4(result,1.0);
	}
}
