shader_type spatial;
render_mode unshaded, cull_disabled, depth_draw_never, shadows_disabled;

uniform sampler2D strata_map : filter_linear, repeat_enable;
varying vec2 ground;
varying vec2 geology;

void vertex() {
    // The depth correction moves the mesh along the camera ray. Sample
    // the original ground position so the grain stays fixed to the floor.
    ground = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xz + (INSTANCE_CUSTOM.xy - 0.5) * 8.0;
    geology = INSTANCE_CUSTOM.zw;
}

void fragment() {
    // Same pixel grid and sediment bands as gallery_pigment at floor height.
    vec2 p = floor(ground * 3.0) / 3.0;
    float fines = texture(strata_map, p * 0.025).r;
    float relief = texture(strata_map, p.yx * 0.006 + geology.x).r;
    float deposit = smoothstep(0.27, 0.71, relief * 0.7 + fines * 0.3);
    float dust = smoothstep(0.12, 0.82, mix(deposit, geology.y, 0.42));
    float grain = smoothstep(0.29, 0.63, fines);
    float impression = mix(0.28 + 0.44 * grain, 0.88 + 0.12 * grain, dust);
    // Loose dust forms a raised lip ahead of the toe. Bare rock does not.
    float lip = step(0.5, COLOR.r);
    ALBEDO = COLOR.rgb;
    ALPHA = COLOR.a * impression * mix(1.0, dust, lip);
}
