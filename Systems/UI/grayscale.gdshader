shader_type canvas_item;

uniform bool enabled = true;

void fragment() {
	float gray = dot(COLOR.rgb, vec3(0.299, 0.587, 0.114));
	if (enabled)
		COLOR.rgb = mix(COLOR.rgb, vec3(gray), 1.) * 0.5;
}
