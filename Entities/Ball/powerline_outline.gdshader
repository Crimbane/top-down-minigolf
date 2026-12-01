shader_type canvas_item;

uniform sampler2D screen_texture : hint_screen_texture, repeat_disable, filter_nearest;
uniform vec4 outline_color : source_color = vec4(1.0, 1.0, 1.0, 1.0);
uniform float outline_width : hint_range(1.0, 16.0, 0.5) = 2.0;

void fragment() {
	vec4 base = textureLod(screen_texture, SCREEN_UV, 0.0);
	// Restore un-premultiplied RGB from CanvasGroup buffer
	if (base.a > 0.0001) {
		base.rgb /= base.a;
	}

	vec2 px = SCREEN_PIXEL_SIZE * outline_width;
	float max_alpha = 0.0;

	// Sample 8 directions around the pixel
	for (int x = -1; x <= 1; x++) {
		for (int y = -1; y <= 1; y++) {
			if (x == 0 && y == 0) continue;
			vec2 offset = normalize(vec2(float(x), float(y))) * px;
			max_alpha = max(max_alpha, textureLod(screen_texture, SCREEN_UV + offset, 0.0).a);
		}
	}

	// Force neighbor detection to binary 1.0 whenever any Line2D pixel (even low-alpha) is nearby
	float has_neighbor = step(0.001, max_alpha);
	// Strictly mask out the interior of the Line2D so the outline only draws around the outside
	float is_inside = step(0.001, base.a);
	float outline_mask = has_neighbor * (1.0 - is_inside);

	// Output either the original semi-transparent Line2D or the 100% opaque outline
	COLOR = mix(base, outline_color, outline_mask);
	COLOR.a = mix(base.a, outline_color.a, outline_mask);
}