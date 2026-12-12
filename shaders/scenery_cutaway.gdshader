shader_type canvas_item;
render_mode unshaded;
uniform int mask_count=0;
uniform vec4 mask_bounds[32];
uniform float mask_opacity[32];
// Shared projected room exclusion mask. Disabled for room-wall painters.
uniform bool room_exclusion_enabled = false;
uniform sampler2D room_exclusion_mask : filter_nearest, repeat_disable;
uniform vec2 room_exclusion_uv_scale = vec2(1.0);
// OXIDAT_49: per-gallery, alpha-accurate protection of at most two rear mouth sprites.
uniform int oxide49_mouth_guard_count = 0;
uniform sampler2D oxide49_guard_a : filter_linear, repeat_disable;
uniform sampler2D oxide49_guard_b : filter_linear, repeat_disable;
uniform vec3 oxide49_guard_a_u;
uniform vec3 oxide49_guard_a_v;
uniform vec3 oxide49_guard_b_u;
uniform vec3 oxide49_guard_b_v;
uniform float oxide51_mesh_scale = 1.0;
// OXIDAT_69: grade only oxidized gallery roofs, not room walls.
uniform bool oxide69_roof_grade = false;
varying vec2 image_position;
vec2 oxide49_uv(vec3 u, vec3 v, vec2 p) {
	return vec2(dot(u, vec3(p, 1.0)), dot(v, vec3(p, 1.0)));
}
bool oxide49_inside(vec2 uv) {
	return all(greaterThanEqual(uv, vec2(0.0))) && all(lessThanEqual(uv, vec2(1.0)));
}
// Preserve screen-pixel coordinates for all existing mouth guards and cutaways.
void vertex() { image_position=VERTEX * oxide51_mesh_scale; }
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
	if (oxide49_mouth_guard_count > 0) {
		vec2 uv_a = oxide49_uv(oxide49_guard_a_u, oxide49_guard_a_v, image_position);
		if (oxide49_inside(uv_a)) {
			alpha *= 1.0 - smoothstep(0.08, 0.78, texture(oxide49_guard_a, uv_a).a);
		}
	}
	if (oxide49_mouth_guard_count > 1) {
		vec2 uv_b = oxide49_uv(oxide49_guard_b_u, oxide49_guard_b_v, image_position);
		if (oxide49_inside(uv_b)) {
			alpha *= 1.0 - smoothstep(0.08, 0.78, texture(oxide49_guard_b, uv_b).a);
		}
	}
	// Lift dark roof midtones, retain texture detail and original opacity.
	if (oxide69_roof_grade) {
		color.rgb = clamp(pow(max(color.rgb, vec3(0.0)), vec3(0.78)) * vec3(1.13, 1.12, 1.10), vec3(0.0), vec3(1.0));
	}
	COLOR=vec4(color.rgb,color.a*alpha);
}
