// =============================================================================
// OverRushed — Nintendo Storybook Ink Outline Pass Shader (Godot 4.4)
// =============================================================================
// Inverted-hull dark-plum outline pass applied via ShaderMaterial.next_pass.
// =============================================================================

shader_type spatial;
render_mode cull_front, unshaded;

uniform vec4 outline_color : source_color = vec4(0.14, 0.08, 0.20, 1.0);
uniform float outline_width : hint_range(0.0, 0.08) = 0.022;

void vertex() {
	VERTEX += NORMAL * outline_width;
}

void fragment() {
	ALBEDO = outline_color.rgb;
}
