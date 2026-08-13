shader_type canvas_item;

uniform vec4 knob_color : source_color = vec4(1.0, 1.0, 1.0, 0.5);

void fragment() {
    vec2 uv = UV - vec2(0.5);
    float circle = step(length(uv), 0.5);

    COLOR = vec4(knob_color.rgb, circle * knob_color.a);
}