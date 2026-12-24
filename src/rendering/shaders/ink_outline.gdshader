// =============================================================================
// OverRushed — Refined Mario Party Subtle Ink Outline Shader (Godot 4.4)
// =============================================================================

shader_type spatial;
render_mode cull_front, unshaded, depth_draw_opaque;

uniform vec4 outline_color : source_color = vec4(0.14, 0.08, 0.20, 1.0);
uniform float outline_width : hint_range(0.0, 0.12) = 0.015;

void vertex() {
	vec3 view_pos = (MODELVIEW_MATRIX * vec4(VERTEX, 1.0)).xyz;
	float dist = length(view_pos);
	float scale_comp = clamp(dist * 0.038, 0.45, 1.05);
	VERTEX += NORMAL * (outline_width * scale_comp);
}

void fragment() {
	ALBEDO = outline_color.rgb;
}
