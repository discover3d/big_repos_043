shader_type canvas_item;

uniform float strength: hint_range(0, 20.0, 0.01) = 16;

void fragment() 
{
	vec4 screen = texture(TEXTURE, SCREEN_UV);
	vec2 resolution = 1.0 / SCREEN_PIXEL_SIZE;
	vec2 uv = FRAGCOORD.xy / resolution.xy;

	float x = (uv.x + 4.0 ) * (uv.y + 4.0 ) * (TIME * 10.0);
	screen = screen+vec4(mod((mod(x, 13.0) ) * (mod(x, 123.0) ), 0.01) - 0.005) * strength;

	screen = 1.0 - screen;
	COLOR = screen;
}