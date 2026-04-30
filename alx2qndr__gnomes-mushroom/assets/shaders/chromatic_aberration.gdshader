shader_type canvas_item;

uniform sampler2D SCREEN_TEXTURE : hint_screen_texture, filter_linear_mipmap;

uniform vec2 red_displacement = vec2(3.0, 0.0);
uniform vec2 green_displacement = vec2(0.0, 0.0);
uniform vec2 blue_displacement = vec2(-3.0, 0.0);

uniform float height: hint_range(0.0, 1.0, 0.1) = 0.7;
uniform float width: hint_range(0.0, 1.0, 0.1) = 0.5;

uniform float fade = 0.7;

void fragment()
{
	float shrink_width = 2.0 / width;
	float shrink_height = 2.0 / height;
	float aberration_distance = distance(vec2(UV.x * shrink_width, UV.y * shrink_height), vec2(0.5 * shrink_width, 0.5 * shrink_height));

	float red = texture(SCREEN_TEXTURE, SCREEN_UV + vec2(SCREEN_PIXEL_SIZE * red_displacement), 0.0).r;
	float green = texture(SCREEN_TEXTURE, SCREEN_UV + vec2(SCREEN_PIXEL_SIZE * green_displacement), 0.0).g;
	float blue = texture(SCREEN_TEXTURE, SCREEN_UV + vec2(SCREEN_PIXEL_SIZE * blue_displacement), 0.0).b;

	COLOR = vec4(red, green, blue, aberration_distance - fade);
}
