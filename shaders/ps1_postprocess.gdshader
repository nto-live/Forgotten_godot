shader_type canvas_item;
// PS1-era post-processing: color depth reduction + ordered dithering

uniform float color_depth : hint_range(2.0, 32.0) = 15.0; // 15-bit color (5-5-5)
uniform float dither_strength : hint_range(0.0, 1.0) = 0.4;

// 4x4 Bayer dithering matrix
float bayer4x4(vec2 pos) {
	int x = int(mod(pos.x, 4.0));
	int y = int(mod(pos.y, 4.0));
	int index = x + y * 4;
	float values[16] = float[16](
		0.0, 8.0, 2.0, 10.0,
		12.0, 4.0, 14.0, 6.0,
		3.0, 11.0, 1.0, 9.0,
		15.0, 7.0, 13.0, 5.0
	);
	return values[index] / 16.0 - 0.5;
}

void fragment() {
	vec4 col = texture(TEXTURE, UV);
	
	// Apply dithering before quantization
	float dither = bayer4x4(FRAGCOORD.xy) * dither_strength;
	col.rgb += vec3(dither) / color_depth;
	
	// Quantize to reduced color depth (simulates 15-bit 5-5-5 RGB)
	col.rgb = floor(col.rgb * color_depth + 0.5) / color_depth;
	
	COLOR = col;
}
