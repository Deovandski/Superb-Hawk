// Makes the flat sky of the 2014 backgrounds (#99d9ea) see-through, so v2's sky, clouds and far hills show behind.
// The pictures themselves are not changed.
shader_type canvas_item;

const vec3 SKY = vec3(153.0, 217.0, 234.0) / 255.0;

void fragment() {
	// In Godot 4, COLOR already holds the texture colour times the vertex colour here.
	vec4 c = COLOR;
	float d = distance(texture(TEXTURE, UV).rgb, SKY);
	c.a *= smoothstep(0.03, 0.09, d);
	COLOR = c;
}
