shader_type canvas_item;
render_mode unshaded;
uniform int mask_count=0;
uniform vec4 mask_bounds[32];
uniform float mask_opacity[32];
// Shared projected room exclusion mask. Disabled for room-wall painters.
uniform bool room_exclusion_enabled = false;
uniform sampler2D room_exclusion_mask : filter_nearest, repeat_disable;
uniform vec2 room_exclusion_uv_scale = vec2(1.0);
varying vec2 image_position;
void vertex() { image_position=VERTEX; }
void fragment() {
	// Fragment COLOR already includes TEXTURE and vertex/modulate color.
	// Sampling again squares the rock RGB (and alpha), making roofs black.
	vec4 color=COLOR;
	float alpha=1.0;
	if (room_exclusion_enabled) {
		if (texture(room_exclusion_mask, UV * room_exclusion_uv_scale).a > 0.5) {
			alpha = 0.0;
		}
	}
	for (int i=0;i<32;i++) {
		if (i>=mask_count) break;
		vec2 d=(image_position-mask_bounds[i].xy)/max(mask_bounds[i].zw,vec2(0.001));
		if (abs(d.x)>=1.0 || abs(d.y)>=1.0) continue;
		alpha=min(alpha,mix(mask_opacity[i],1.0,smoothstep(0.48,1.0,length(d))));
	}
	COLOR=vec4(color.rgb,color.a*alpha);
}
