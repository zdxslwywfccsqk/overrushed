// =============================================================================
// OverRushed — Refined Nintendo Dark-Plum Ink Outline Shader (Godot 4.4)
// =============================================================================
// Distance-stabilized inverted-hull cartoon outline with warm dark-plum ink.
// Keeps silhouettes super crisp at tabletop distance without turning thick up close.
// =============================================================================

shader_type spatial;
render_mode cull_front, unshaded, depth_draw_opaque;

uniform vec4 outline_color : source_color = vec4(0.16, 0.09, 0.22, 1.0);
uniform float outline_width : hint_range(0.0, 0.12) = 0.020;

void vertex() {
	vec3 view_pos = (MODELVIEW_MATRIX * vec4(VERTEX, 1.0)).xyz;
	float dist = length(view_pos);
	// Mild distance compensation: thinner in close-up portraits, crisp at diorama view
	float scale_comp = clamp(dist * 0.045, 0.55, 1.25);
	VERTEX += NORMAL * (outline_width * scale_comp);
}

void fragment() {
	ALBEDO = outline_color.rgb;
}
