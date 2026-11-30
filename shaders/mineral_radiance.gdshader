shader_type canvas_item;
render_mode unshaded, blend_add;
void fragment() {
	vec4 rock = texture(TEXTURE, UV);
	// Amber mineral veins only; dark host rock remains non-emissive.
	float vein = smoothstep(0.38,0.82,rock.r) * smoothstep(0.06,0.28,rock.r-rock.b);
	float pulse = 0.82 + 0.18*sin(TIME*1.7+UV.y*5.0);
	COLOR = vec4(rock.rgb*vec3(0.65,0.48,0.22),rock.a*vein*pulse*0.52);
}
