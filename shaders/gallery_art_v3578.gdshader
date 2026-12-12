shader_type canvas_item;
render_mode unshaded;

// Independent gallery-art renderer. Reference images are sampled once per
// surface, never repeated. All geometry is defined in a common cross section.
uniform sampler2D floor_a : source_color, filter_linear, repeat_disable;
uniform sampler2D negative_a : source_color, filter_linear, repeat_disable;
uniform sampler2D positive_a : source_color, filter_linear, repeat_disable;
uniform sampler2D floor_b : source_color, filter_linear, repeat_disable;
uniform sampler2D negative_b : source_color, filter_linear, repeat_disable;
uniform sampler2D positive_b : source_color, filter_linear, repeat_disable;

uniform vec2 size_a;
uniform vec2 start_a;
uniform vec2 end_a;
uniform vec2 cross_a;
uniform vec2 floor_limits_a;
uniform vec2 outer_limits_a;
uniform bool swap_a = false;
uniform vec2 size_b;
uniform vec2 start_b;
uniform vec2 end_b;
uniform vec2 cross_b;
uniform vec2 floor_limits_b;
uniform vec2 outer_limits_b;
uniform bool swap_b = false;

uniform vec2 delta_px;
uniform vec2 side_px;
uniform float width_px = 170.0;
uniform vec2 extra_px = vec2(60.0);
uniform float art_mix = 0.0;
uniform bool show_floor = true;
uniform bool show_negative = true;
uniform bool show_positive = true;
uniform bool positive_in_front = true;
varying vec2 local_pos;

void vertex() {
	local_pos = VERTEX;
}

vec4 fetch_art(sampler2D tex, vec2 point, vec2 dimensions) {
	if (point.x < 0.0 || point.y < 0.0 || point.x > dimensions.x || point.y > dimensions.y) {
		return vec4(0.0);
	}
	vec2 uv = clamp(point / dimensions, 0.5 / dimensions, vec2(1.0) - 0.5 / dimensions);
	vec4 color = texture(tex, uv);
	return vec4(color.rgb * color.a, color.a);
}

vec4 composite(vec4 underneath, vec4 above) {
	return above + underneath * (1.0 - above.a);
}

// Map floor edges and outer silhouette separately. Increasing wall height
// moves the projected outer extent without moving the walking-floor edge.
float source_cross(float transverse, vec2 floor_limits, vec2 outer_limits, vec2 extra) {
	float half_width = width_px * 0.5;
	if (transverse < -half_width) {
		float f = clamp((-half_width - transverse) / max(extra.x, 0.001), 0.0, 1.0);
		return mix(floor_limits.x, outer_limits.x, f);
	}
	if (transverse > half_width) {
		float f = clamp((transverse - half_width) / max(extra.y, 0.001), 0.0, 1.0);
		return mix(floor_limits.y, outer_limits.y, f);
	}
	return mix(floor_limits.x, floor_limits.y, transverse / width_px + 0.5);
}

vec4 reference_art(
	sampler2D floor_tex, sampler2D negative_tex, sampler2D positive_tex,
	vec2 dimensions, vec2 start, vec2 end, vec2 cross_vector,
	vec2 floor_limits, vec2 outer_limits, bool swapped, float along, float transverse
) {
	float cross_value = swapped ? -transverse : transverse;
	vec2 ext = swapped ? extra_px.yx : extra_px;
	float src_y = source_cross(cross_value, floor_limits, outer_limits, ext);
	vec2 center = mix(start, end, along);
	vec2 p = center + cross_vector * src_y;
	vec4 floor_color = vec4(0.0);
	if (show_floor) {
		floor_color = fetch_art(floor_tex, p, dimensions);
		// The extracted source layers may have a few transparent edge pixels.
		// Continue the same source floor underneath the wall contacts only.
		if (abs(transverse) <= width_px * 0.5 && floor_color.a < 0.999) {
			float safer = mix(floor_limits.x, floor_limits.y,
				clamp(cross_value / width_px + 0.5, 0.10, 0.90));
			vec4 underlay = fetch_art(floor_tex, center + cross_vector * safer, dimensions);
			if (underlay.a < 0.999) {
				underlay = composite(fetch_art(floor_tex, center + cross_vector *
					(floor_limits.x + floor_limits.y) * 0.5, dimensions), underlay);
			}
			floor_color = composite(underlay, floor_color);
		}
	}
	vec4 neg_color = vec4(0.0);
	vec4 pos_color = vec4(0.0);
	if (show_negative) {
		if (swapped) {
			neg_color = fetch_art(positive_tex, p, dimensions);
		} else {
			neg_color = fetch_art(negative_tex, p, dimensions);
		}
	}
	if (show_positive) {
		if (swapped) {
			pos_color = fetch_art(negative_tex, p, dimensions);
		} else {
			pos_color = fetch_art(positive_tex, p, dimensions);
		}
	}
	if (positive_in_front) {
		return composite(composite(floor_color, neg_color), pos_color);
	}
	return composite(composite(floor_color, pos_color), neg_color);
}

void fragment() {
	float det = delta_px.x * side_px.y - delta_px.y * side_px.x;
	if (abs(det) < 0.0001) {
		COLOR = vec4(0.0);
	} else {
		float along = (local_pos.x * side_px.y - local_pos.y * side_px.x) / det + 0.5;
		float transverse = (delta_px.x * local_pos.y - delta_px.y * local_pos.x) / det;
		along = clamp(along, 0.0, 1.0);
		vec4 a = reference_art(floor_a, negative_a, positive_a, size_a, start_a, end_a,
			cross_a, floor_limits_a, outer_limits_a, swap_a, along, transverse);
		vec4 combined = a;
		if (art_mix > 0.0001) {
			vec4 b = reference_art(floor_b, negative_b, positive_b, size_b, start_b, end_b,
				cross_b, floor_limits_b, outer_limits_b, swap_b, along, transverse);
			combined = mix(a, b, art_mix);
		}
		if (combined.a > 0.0001) {
			COLOR = vec4(combined.rgb / combined.a, combined.a);
		} else {
			COLOR = vec4(0.0);
		}
	}
}
