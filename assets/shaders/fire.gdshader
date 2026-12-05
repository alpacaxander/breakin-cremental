shader_type canvas_item;
// The combo's fire (src/level/fx/fire.gd). The texture drawn holds one value per cell of the fire, 0 to 1, in
// red. Each cell shows as a square `fill` of its size in its middle, in the colour `lut` has for its value; a
// value of `hot` and up is lit fire and is pushed over the bloom threshold by `boost`, as Palette.lit does.

uniform sampler2D lut : source_color, filter_nearest;  // 256 x 1: the colour of each value, from fire.gd
uniform float fill = 0.33;  // the square's share of its cell, across and down
uniform float hot = 0.24;
uniform float boost = 4.0;

void fragment() {
	vec2 cells = vec2(textureSize(TEXTURE, 0));
	vec2 in_cell = abs(fract(UV * cells) - 0.5);
	if (max(in_cell.x, in_cell.y) > fill * 0.5) {
		discard;
	}
	float v = texelFetch(TEXTURE, ivec2(UV * cells), 0).r;
	vec4 c = texelFetch(lut, ivec2(clamp(int(v * 255.0), 0, 255), 0), 0);
	if (c.a <= 0.0) {
		discard;
	}
	if (v >= hot) {
		c.rgb *= boost;  // in linear light, as Palette.lit multiplies
	}
	COLOR = c;
}
