shader_type canvas_item;

uniform float progress : hint_range(0.0, 2.0) = 0.0;
uniform vec4 slash_color : source_color = vec4(1.0, 0.95, 0.7, 1.0);
uniform float glow_intensity : hint_range(0.0, 5.0) = 2.0;
uniform float glow_spread : hint_range(0.001, 0.2) = 0.08;
uniform float tail_length : hint_range(0.0, 1.0) = 0.35;

// Alpha minimum ekor setelah tebasan lewat (0 = hilang, 1 = tetap penuh)
uniform float tail_min_alpha : hint_range(0.0, 1.0) = 0.15;

void fragment() {
	vec2 uv = UV;
	vec4 tex = texture(TEXTURE, uv);

	// Sembunyikan pixel yang belum dicapai progress
	float visible = step(uv.x, progress);

	// Ekor: fade dari 1.0 ke tail_min_alpha (bukan ke 0)
	float tail_start = progress - tail_length;
	float tail_fade  = smoothstep(tail_start, progress, uv.x);
	float tail_alpha = mix(tail_min_alpha, 1.0, tail_fade);

	// Glow di ujung tebasan
	float dist_to_tip = progress - uv.x;
	float glow = exp(-(dist_to_tip * dist_to_tip) / (glow_spread * glow_spread));
	glow *= glow_intensity;

	// Vertical fade: tepi atas/bawah lebih tipis
	float vert_fade = 1.0 - pow(abs(uv.y - 0.5) * 2.0, 3.0);

	vec3 final_rgb   = tex.rgb + slash_color.rgb * glow * tex.a;
	float final_alpha = tex.a * visible * tail_alpha * vert_fade;

	COLOR = vec4(final_rgb, final_alpha);
}