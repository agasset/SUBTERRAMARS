shader_type canvas_item;
render_mode unshaded;
uniform vec2 screen_origin;
uniform vec2 screen_scale = vec2(1.0);
uniform int lamp_count = 0;
uniform vec4 lamp_pools[16];
uniform int mouth_count = 0;
uniform vec4 mouth_positions[20];
uniform vec4 mouth_axes[20];
uniform int mineral_count = 0;
uniform vec4 mineral_pools[16];
uniform vec4 mineral_colours[16];
varying vec2 draw_pos;
void vertex() { draw_pos = VERTEX; }
void fragment() {
    vec2 p = (draw_pos-screen_origin)/max(screen_scale,vec2(0.001));
    float lamps = 0.0;
    for(int i=0;i<lamp_count;i++) {
        vec4 l=lamp_pools[i];
        lamps += (1.0-smoothstep(0.0,1.0,length(p-l.xy)/max(l.z,1.0)))*l.w;
    }
    float mouths=0.0;
    for(int i=0;i<mouth_count;i++) {
        vec4 l=mouth_positions[i]; vec2 a=mouth_axes[i].xy; vec2 d=p-l.xy;
        mouths=max(mouths,1.0-smoothstep(0.0,1.0,length(vec2(dot(d,a)/max(l.z,1.0),dot(d,vec2(-a.y,a.x))/max(l.w,1.0)))));
    }
    float lamp_response = lamps / (1.0 + lamps * 0.48);
    float mouth_response = mouths * 1.08 / (1.0 + mouths * 0.32);
    vec3 illumination = vec3(0.52) + vec3(0.56,0.47,0.37) * (lamp_response + mouth_response);
    for(int i=0;i<mineral_count;i++) {
        vec4 l=mineral_pools[i];
        illumination+=mineral_colours[i].rgb*l.w*(1.0-smoothstep(0.0,1.0,length(p-l.xy)/max(l.z,1.0)));
    }
    COLOR.rgb *= clamp(illumination,vec3(0.0),vec3(1.25));
}
