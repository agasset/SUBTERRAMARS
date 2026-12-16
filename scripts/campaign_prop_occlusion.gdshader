shader_type canvas_item;

uniform sampler2D wall_mask : filter_linear, repeat_disable;
uniform bool cool_material = false;

void fragment() {
	vec4 mask = texture(wall_mask, SCREEN_UV);
	COLOR.a *= 1.0 - mask.r;
	float receives_light = mask.g * (1.0 - mask.b);
	vec3 shade = cool_material ? vec3(0.20,0.23,0.28) : vec3(0.24,0.22,0.20);
	vec3 highlight = cool_material ? vec3(1.10,1.10,1.15) : vec3(1.22,1.06,0.86);
	vec3 light = mix(shade,highlight,mask.a);
	COLOR.rgb *= mix(vec3(1.0),light,receives_light);
}
