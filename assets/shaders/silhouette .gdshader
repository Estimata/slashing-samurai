shader_type canvas_item;

uniform sampler2D character_texture; // Texture dari SubViewport
uniform vec4 silhouette_color : source_color = vec4(0.0, 0.0, 0.0, 1.0);
uniform vec4 outline_color : source_color = vec4(1.0, 1.0, 1.0, 1.0);
uniform float outline_thickness : hint_range(0.0, 10.0) = 2.0;

void fragment() {
    vec4 foreground = texture(TEXTURE, UV);
    
    // Pakai SCREEN_UV agar posisi karakter match dengan posisi di layar
    vec2 uv = SCREEN_UV;
    vec4 char_sample = texture(character_texture, uv);
    
    vec2 texel = outline_thickness / vec2(textureSize(character_texture, 0));
    
    float alpha_up    = texture(character_texture, uv + vec2(0.0,  -texel.y)).a;
    float alpha_down  = texture(character_texture, uv + vec2(0.0,   texel.y)).a;
    float alpha_left  = texture(character_texture, uv + vec2(-texel.x, 0.0)).a;
    float alpha_right = texture(character_texture, uv + vec2( texel.x, 0.0)).a;
    
    float max_neighbor = max(max(alpha_up, alpha_down), max(alpha_left, alpha_right));
    
    bool is_behind_foreground = foreground.a > 0.1; // Karakter tertutup foreground
    bool is_silhouette = (char_sample.a > 0.1) && is_behind_foreground;
    bool is_outline    = (char_sample.a < 0.1) && (max_neighbor > 0.1) && is_behind_foreground;

    if (is_silhouette) {
        COLOR = silhouette_color;
    } else if (is_outline) {
        COLOR = outline_color;
    } else {
        COLOR = foreground; // Transparan tetap transparan
    }
}