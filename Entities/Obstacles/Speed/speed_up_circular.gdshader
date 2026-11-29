shader_type canvas_item;

varying vec2 node_scale;
uniform vec2 sprite_scale = vec2(1.0);

uniform float speed: hint_range(0.0, 1.0) = 1.0;
uniform float direction: hint_range(-1.0, 1.0, 2.0) = 1.0;
uniform float spacing: hint_range(0.5, 5.0) = 0.7;

// Inner radius in world pixels (independent of node scale and texture size)
uniform float inner_radius_px : hint_range(0.0, 500.0) = 24.0;

void vertex() {
	node_scale = vec2(length(MODEL_MATRIX[0].xy), length(MODEL_MATRIX[1].xy));
}

vec4 sample_arrow(sampler2D tex_sampler, vec2 tile_pos, vec2 is_pos) {
	vec2 bounds = step(vec2(0.0), tile_pos) * step(tile_pos, vec2(1.0));
	vec2 local_uv = mix(1.0 - tile_pos, tile_pos, is_pos);
	vec2 tiled_uv = (is_pos + clamp(local_uv, 0.0, 1.0)) * 0.5;
	
	vec4 tex = texture(tex_sampler, tiled_uv);
	tex.a *= bounds.x * bounds.y;
	return tex;
}

void fragment() {
	vec2 centered = UV - 0.5;
	vec2 is_pos = step(vec2(0.0), centered);
	float safe_spacing = max(spacing, 0.35);

	// Scale-independent diagonal scroll position
	vec2 scaled_pos = (centered * node_scale * 2.0) / max(sprite_scale, vec2(0.0001));
	vec2 scroll_pos = abs(scaled_pos) + TIME * speed * direction;
	vec2 base_pos = scroll_pos - floor((scroll_pos.x + scroll_pos.y) / (2.0 * safe_spacing)) * safe_spacing;

	// Sample and blend previous, current, and next diagonal slots without loops
	vec4 a0 = sample_arrow(TEXTURE, base_pos + safe_spacing, is_pos);
	vec4 a1 = sample_arrow(TEXTURE, base_pos, is_pos);
	vec4 a2 = sample_arrow(TEXTURE, base_pos - safe_spacing, is_pos);
	vec4 combined = mix(mix(a0, a1, a1.a), a2, a2.a);
	if (combined.a == 0.0)
		combined.a = 0.1;

	// Convert centered UV to true world pixel distance
	vec2 texture_size = 1.0 / TEXTURE_PIXEL_SIZE;
	vec2 world_pixel_pos = centered * texture_size * node_scale;
	float pixel_dist = length(world_pixel_pos);

	// Outer radius remains in UV space (0.5); inner radius is fixed in world pixels
	float uv_dist = length(centered);
	float ring_mask = step(inner_radius_px, pixel_dist) * step(uv_dist, 0.5);

	COLOR = vec4(combined.rgb, combined.a * ring_mask);
}