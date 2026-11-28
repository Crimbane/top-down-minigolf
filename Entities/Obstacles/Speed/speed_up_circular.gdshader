shader_type canvas_item;

uniform float speed = 1.0;
uniform float direction: hint_range(-1.0, 1.0, 2.0) = 1.0;
uniform float spacing = 0.35;

void fragment() {
    vec2 centered = UV - 0.5;  // (-0.5, -0.5) to (0.5, 0.5)
    vec2 corner = sign(centered); // -1 if < 0,    0 if 0,    1 if > 0
    
    float diag = dot(centered, corner * 0.5);
    
    float scrolled_diag = mod(diag + TIME * (speed / 2.0) * direction, spacing); // x % y
    
    vec2 uv = UV + corner * (scrolled_diag - diag);
    
    vec4 tex = texture(TEXTURE, uv);
    
	float circle_mask = step(0.5, distance(UV, vec2(0.5)));
	tex.a = mix(tex.a, 0.0, circle_mask);
	
    if (sign(uv - 0.5) != corner || uv.x < 0.0 || uv.x > 1.0 || uv.y < 0.0 || uv.y > 1.0) {
        tex.a = 0.0;
    }
    
    COLOR = tex;
}
