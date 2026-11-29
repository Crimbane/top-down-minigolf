shader_type canvas_item;

varying vec2 node_scale;
uniform vec2 sprite_scale = vec2(1.0, 1.0);

uniform float speed: hint_range(0.0, 1.0) = 1.0;
uniform vec2 direction = vec2(0.0, 1.0);

void vertex() {
	node_scale = vec2(length(MODEL_MATRIX[0].xy), length(MODEL_MATRIX[1].xy));
}

void fragment() {
	vec2 tiled_uv = (UV * node_scale) / max(sprite_scale, vec2(0.0001));
	COLOR = texture(TEXTURE, tiled_uv + direction * speed * TIME);
	
	if (COLOR.a == 0.0)
		COLOR.a = 0.1;
}
