shader_type canvas_item;

uniform float direction: hint_range(-1.0, 1.0, 2.0) = 1.0;
uniform float speed: hint_range(0.0, 4.0) = 1.0;
uniform sampler2D noise: repeat_enable;

varying vec4 modulate;

void vertex() {
	modulate = COLOR;
	
	VERTEX += VERTEX * sin(TIME * 2.) * 0.1;
}

void fragment() {
	float edge_fade = smoothstep(0.5, 0.1, distance(UV, vec2(0.5)));
	float noise_alpha = texture(noise, UV + vec2(TIME * 0.1)).r * 5.;
	COLOR.a = edge_fade * noise_alpha;
	
	float angle = TIME * speed * direction;
	mat2 rotation = mat2(vec2(sin(angle), -cos(angle)), vec2(cos(angle), sin(angle)));
	
	vec2 center = vec2(0.5);
	vec2 rotated_uv = (UV - center) * rotation + center;
	
	COLOR.rgb = texture(TEXTURE, rotated_uv).rgb * modulate.rgb * vec3(1.25) / edge_fade;
}
