shader_type canvas_item;

uniform vec4 edge_color : source_color = vec4(1.0, 0.15, 0.1, 1.0);
uniform float intensity : hint_range(0.0, 1.0) = 0.0;
uniform float strobe_speed = 8.0;
uniform float edge_start = 0.9;
uniform float max_alpha = 0.5;

void fragment() {
	vec2 uv = UV * 2.0 - 1.0;
	float edge = smoothstep(edge_start, 1.5, length(uv));
	float pulse = 0.6 + 0.4 * sin(TIME * strobe_speed);
	COLOR = vec4(edge_color.rgb, edge * pulse * intensity * max_alpha);
}
