shader_type canvas_item;
uniform vec2 image_size = vec2(1492.0,1037.0);
uniform vec2 threshold;
uniform vec2 direction;
uniform vec2 tangent;
uniform float half_width = 85.0;
uniform float opening_height = 140.0;
uniform bool cutaway = false;
uniform bool enabled = true;
uniform bool debug_mask = false;
void fragment() {
    vec4 original = texture(TEXTURE, UV);
    vec2 p = UV * image_size - threshold;
    float cut = 0.0;
    if (cutaway) {
        float across = abs(dot(p,tangent));
        float outward = dot(p,direction);
        cut = (1.0-smoothstep(half_width-1.0,half_width+1.0,across))*smoothstep(-2.0,2.0,outward);
    } else {
        // Arch in the projected vertical wall, NOT a strip along the gallery.
        float x = p.x / max(abs(tangent.x),0.38);
        float h = -p.y + x * tangent.y * sign(tangent.x);
        float top = opening_height * (0.50 + 0.50*sqrt(max(0.0,1.0-pow(clamp(x/half_width,-1.0,1.0),2.0))));
        cut = (1.0-smoothstep(half_width-1.0,half_width+1.0,abs(x))) * smoothstep(-3.0,1.0,h) * (1.0-smoothstep(top-1.0,top+1.0,h));
    }
    if (!enabled) { cut = 0.0; }
    if (debug_mask) {
        COLOR = mix(original,vec4(0.1,0.9,1.0,original.a),cut*0.8);
    } else {
        COLOR = vec4(original.rgb,original.a*(1.0-cut));
    }
}
