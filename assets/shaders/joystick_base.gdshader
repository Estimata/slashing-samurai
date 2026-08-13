shader_type canvas_item;

uniform vec4 border_color : source_color = vec4(1.0, 1.0, 1.0, 0.4);
uniform float border_width : hint_range(0.01, 0.1) = 0.04;

void fragment() {
    vec2 uv = UV - vec2(0.5);
    float dist = length(uv);

    float outer = step(dist, 0.5);
    float inner = step(dist, 0.5 - border_width);
    float border = outer - inner;

    COLOR = vec4(border_color.rgb, border * border_color.a);
}