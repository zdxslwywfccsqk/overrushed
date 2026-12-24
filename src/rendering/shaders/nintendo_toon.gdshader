// =============================================================================
// OverRushed — Nintendo Toybox Cel/Toon Spatial Shader (Godot 4.4)
// =============================================================================
// Crisp stepped clay shading, warm Fresnel rim glow, royal-indigo shadow tint,
// and razor-sharp procedural world-space surface patterns (ZERO Z-fighting!).
//
// Pattern modes:
//   0 = solid
//   1 = grass_tiles   (lush Nintendo meadow checkered tiles + clover dots)
//   2 = ice_flags     (crisp frost flagstones with diamond glints)
//   3 = wood_planks   (warm honey-oak tavern planks)
//   4 = canyon_stone  (terracotta sandstone canyon tiles)
//   5 = cobble_road   (chunky cobblestone road)
//   6 = water_waves   (flowing turquoise cartoon water ripples)
//   7 = lava_veins    (deep volcanic obsidian crust + glowing molten veins)
// =============================================================================

shader_type spatial;
render_mode blend_mix, depth_draw_opaque, cull_back, diffuse_toon, specular_toon;

uniform vec4 albedo_color : source_color = vec4(1.0, 1.0, 1.0, 1.0);
uniform vec4 secondary_color : source_color = vec4(0.85, 0.85, 0.85, 1.0);
uniform vec4 shadow_tint : source_color = vec4(0.30, 0.24, 0.48, 1.0);
uniform vec4 rim_color : source_color = vec4(1.0, 0.96, 0.86, 1.0);
uniform float rim_strength : hint_range(0.0, 1.5) = 0.32;
uniform float rim_power : hint_range(1.0, 8.0) = 3.2;
uniform vec4 emission_color : source_color = vec4(0.0, 0.0, 0.0, 1.0);
uniform float emission_strength : hint_range(0.0, 3.0) = 0.0;

uniform int pattern_mode = 0;
uniform float pattern_scale = 0.5;
uniform float flow_speed = 0.0;

varying vec3 world_pos;

float hash21(vec2 p) {
	p = fract(p * vec2(123.34, 456.21));
	p += dot(p, p + 45.32);
	return fract(p.x * p.y);
}

void vertex() {
	world_pos = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
}

void fragment() {
	vec3 col = albedo_color.rgb;
	vec2 uv = world_pos.xz * pattern_scale;

	if (pattern_mode == 1) {
		// Lush Nintendo Meadow Checkered Tiles + Clover Dots
		vec2 cell = floor(uv);
		float chk = mod(cell.x + cell.y, 2.0);
		col = mix(albedo_color.rgb, secondary_color.rgb, chk * 0.65);
		vec2 f = fract(uv);
		float seam = step(0.95, f.x) + step(0.95, f.y);
		col *= 1.0 - min(seam, 1.0) * 0.08;
		float speck = step(0.92, hash21(floor(uv * 3.0)));
		col = mix(col, vec3(0.55, 0.92, 0.45), speck * 0.35);
	} else if (pattern_mode == 2) {
		// Crisp Frost Flagstones with Diamond Glints
		vec2 cell = floor(uv);
		float chk = mod(cell.x + cell.y, 2.0);
		col = mix(albedo_color.rgb, secondary_color.rgb, chk * 0.55);
		vec2 f = fract(uv);
		float border = max(step(0.93, f.x), step(0.93, f.y));
		col = mix(col, vec3(0.22, 0.54, 0.72), border * 0.55);
		float glint = smoothstep(0.06, 0.0, abs((f.x + f.y) - 0.65)) * step(0.2, f.x) * step(f.x, 0.55);
		col += vec3(0.22, 0.28, 0.32) * glint;
	} else if (pattern_mode == 3) {
		// Warm Honey-Oak Tavern Planks
		vec2 puv = vec2(uv.x * 0.55, uv.y * 1.6);
		float row = floor(puv.y);
		float shift = mod(row, 2.0) * 0.5;
		vec2 f = fract(vec2(puv.x + shift, puv.y));
		float shade = hash21(vec2(floor(puv.x + shift), row));
		col = mix(albedo_color.rgb, secondary_color.rgb, shade * 0.65);
		float seam = max(step(0.93, f.y), step(0.96, f.x));
		col = mix(col, vec3(0.28, 0.14, 0.06), seam * 0.65);
	} else if (pattern_mode == 4) {
		// Terracotta Sandstone Canyon Tiles
		vec2 cell = floor(uv);
		float chk = mod(cell.x + cell.y, 2.0);
		col = mix(albedo_color.rgb, secondary_color.rgb, chk * 0.55);
		vec2 f = fract(uv);
		float border = max(step(0.94, f.x), step(0.94, f.y));
		col = mix(col, vec3(0.42, 0.16, 0.08), border * 0.45);
	} else if (pattern_mode == 5) {
		// Chunky Cobblestone Road
		vec2 cuv = uv * 1.45;
		float row = floor(cuv.y);
		vec2 f = fract(vec2(cuv.x + mod(row, 2.0) * 0.5, cuv.y));
		vec2 d = abs(f - 0.5);
		float edge = smoothstep(0.38, 0.48, max(d.x, d.y));
		float stone_var = hash21(vec2(floor(cuv.x + mod(row, 2.0) * 0.5), row));
		vec3 stone_col = mix(albedo_color.rgb, secondary_color.rgb, stone_var * 0.55);
		col = mix(stone_col, stone_col * 0.62, edge);
	} else if (pattern_mode == 6) {
		// Flowing Turquoise Cartoon Water Ripples
		float t = TIME * flow_speed;
		float w1 = sin(uv.x * 4.5 + sin(uv.y * 3.0 + t * 2.0) * 1.4 + t * 1.2);
		float w2 = cos(uv.y * 5.0 - t * 2.4 + uv.x * 2.0);
		float foam = smoothstep(0.68, 0.92, (w1 + w2) * 0.5);
		col = mix(albedo_color.rgb, secondary_color.rgb, foam * 0.72);
	} else if (pattern_mode == 7) {
		// Deep Volcanic Obsidian Crust + Glowing Molten Lava Veins
		float t = TIME * flow_speed;
		float v1 = sin(uv.x * 2.4 + t) * cos(uv.y * 2.2 - t * 0.7);
		float v2 = sin((uv.x + uv.y) * 3.1 - t * 1.1);
		float crack = smoothstep(0.28, 0.78, abs(v1 + v2 * 0.6));
		col = mix(albedo_color.rgb, secondary_color.rgb, 1.0 - crack);
		float hot = smoothstep(0.18, 0.0, abs(v1 + v2 * 0.6));
		EMISSION = vec3(1.0, 0.42, 0.05) * (0.45 + hot * 1.1);
	}

	ALBEDO = col;
	ROUGHNESS = 0.85;
	METALLIC = 0.0;
	if (pattern_mode != 7) {
		EMISSION = emission_color.rgb * emission_strength;
	}
}

void light() {
	float ndl = dot(NORMAL, LIGHT);
	// Soft 3-step Nintendo cel shading (never muddy, never clipped white)
	float band = smoothstep(-0.08, 0.08, ndl) * 0.55 + smoothstep(0.38, 0.56, ndl) * 0.45;
	float lit = band * ATTENUATION;
	vec3 shadow_col = ALBEDO * shadow_tint.rgb;
	vec3 lit_col = ALBEDO * LIGHT_COLOR;
	vec3 diffuse = mix(shadow_col, lit_col, lit);

	// Crisp Nintendo Fresnel Rim Glow on silhouette edges
	float fresnel = pow(1.0 - clamp(dot(NORMAL, VIEW), 0.0, 1.0), rim_power);
	vec3 rim = rim_color.rgb * fresnel * rim_strength * (0.35 + 0.65 * lit);

	DIFFUSE_LIGHT += diffuse + rim;
}
