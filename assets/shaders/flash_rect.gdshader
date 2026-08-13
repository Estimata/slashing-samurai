shader_type canvas_item;

uniform float intensity : hint_range(0.0,1.5) = 0.0;
uniform float softness : hint_range(0.0,1.0) = 0.6;
uniform float pulse_strength : hint_range(0.0,1.0) = 0.0;
uniform float pulse_speed = 1.8;
uniform float collapse : hint_range(0.0,1.5) = 0.0;
uniform float death_glow : hint_range(0.0,1.0) = 0.0;
uniform vec3 death_color = vec3(0.28, 0.0, 0.0);

// BARU
uniform float desaturate : hint_range(0.0,1.0) = 0.0;
uniform float darkness : hint_range(0.0,1.0) = 0.0;
uniform sampler2D SCREEN_TEXTURE : hint_screen_texture, filter_linear_mipmap;

void fragment() {
	vec2 uv = UV - 0.5;
	float dist = length(uv) * 2.0;

	// --- Vignette & pulse (sama seperti sebelumnya) ---
	float vignette = smoothstep(softness, 1.0, dist);
	float pulse = sin(TIME * pulse_speed) * 0.5 + 0.5;
	float base_alpha = vignette * intensity * 0.7;
	float pulse_alpha = vignette * intensity * pulse * pulse_strength;
	float collapse_alpha = collapse * smoothstep(0.25, 1.0, dist);
	float alpha = max(base_alpha + pulse_alpha, collapse_alpha);

	float center = 1.0 - smoothstep(0.0, 0.6 + collapse * 0.15, dist);
	float glow = center * death_glow * 0.5;
	alpha = clamp(alpha + glow, 0.0, 1.0);

	vec3 base_color = vec3(0.55, 0.05, 0.05);
	vec3 color = mix(base_color, death_color, death_glow);

	// --- BARU: desaturasi + gelap layar di balik overlay ---
	vec4 screen = texture(SCREEN_TEXTURE, SCREEN_UV);
	float luma = dot(screen.rgb, vec3(0.299, 0.587, 0.114));
	vec3 desat = mix(screen.rgb, vec3(luma), desaturate);
	vec3 dimmed = desat * (1.0 - darkness * 0.85);

	// Blend overlay di atas layar yang sudah di-desat
	vec3 final_color = mix(dimmed, color, alpha);
	float final_alpha = max(alpha, desaturate * 0.01); // paksa render saat desat aktif

	COLOR = vec4(final_color, final_alpha);
}