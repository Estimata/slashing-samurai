shader_type canvas_item;

// Titik awal dan akhir garis tebasan, dalam UV space (0.0 - 1.0)
uniform vec2 cut_start = vec2(0.0, 0.0);
uniform vec2 cut_end   = vec2(0.0, 0.0);

// true  → render sisi positif (kiri garis arah cut)
// false → render sisi negatif (kanan garis arah tebasan)
uniform bool keep_positive_side = true;

// Lebar feathering (soft edge) di sekitar garis potongan, dalam UV units
// 0.0 = hard cut, > 0.0 = edge halus / fade
uniform float feather = 0.0;

void fragment() {
    vec4 tex = texture(TEXTURE, UV);

    // Vektor arah garis tebasan
    vec2 line_dir = cut_end - cut_start;

    // Vektor dari cut_start ke pixel saat ini (dalam UV space)
    vec2 to_pixel = UV - cut_start;

    // Flip Y karena UV space Godot: Y=0 di atas, Y=1 di bawah
    // Cross product butuh sistem koordinat konsisten
    vec2 line_dir_f = vec2(line_dir.x, -line_dir.y);
    vec2 to_pixel_f = vec2(to_pixel.x, -to_pixel.y);

    // Cross product 2D: positif = pixel di kiri garis, negatif = di kanan
    float cross_val = line_dir_f.x * to_pixel_f.y - line_dir_f.y * to_pixel_f.x;

    // Normalisasi cross_val dengan panjang garis agar feather dalam UV units
    float line_len = length(line_dir_f);
    float signed_dist = cross_val / max(line_len, 0.0001);

    float alpha = tex.a;

    if (feather <= 0.0) {
        // Hard cut: langsung discard pixel di sisi yang salah
        if (keep_positive_side) {
            if (signed_dist < 0.0) {
                alpha = 0.0;
            }
        } else {
            if (signed_dist > 0.0) {
                alpha = 0.0;
            }
        }
    } else {
        // Soft edge: fade alpha berdasarkan jarak ke garis
        float mask;
        if (keep_positive_side) {
            mask = smoothstep(-feather, feather, signed_dist);
        } else {
            mask = smoothstep(feather, -feather, signed_dist);
        }
        alpha *= mask;
    }

    COLOR = vec4(tex.rgb, alpha);
}