// =============================================================================
// OverRushed — Mario Party / Nintendo First-Party Cel-Clay Shader (Godot 4.4)
// =============================================================================
// Properly physically normalized for Godot 4 Forward+ (LIGHT_COLOR / PI!)
// so colors stay rich, vibrant, razor-sharp, and NEVER clip to white or trigger
// accidental global bloom haze.
// =============================================================================

shader_type spatial;
render_mode blend_mix, depth_draw_opaque, cull_back, diffuse_toon, specular_toon;

uniform vec4 albedo_color : source_color = vec4(1.0, 1.0, 1.0, 1.0);
uniform vec4 secondary_color : source_color = vec4(0.85, 0.85, 0.85, 1.0);
uniform vec4 shadow_tint : source_color = vec4(0.32, 0.26, 0.52, 1.0);
uniform vec4 sss_color : source_color = vec4(1.0, 0.58, 0.46, 1.0);
uniform float sss_strength : hint_range(0.0, 1.0) = 0.22;
uniform vec4 rim_color : source_color = vec4(1.0, 0.96, 0.88, 1.0);
uniform float rim_strength : hint_range(0.0, 1.5) = 0.30;
uniform float rim_power : hint_range(1.0, 8.0) = 3.4;
uniform float specular_strength : hint_range(0.0, 1.5) = 0.22;
uniform float specular_shininess : hint_range(4.0, 128.0) = 42.0;
uniform vec4 emission_color : source_color = vec4(0.0, 0.0, 0.0, 1.0);
uniform float emission_strength : hint_range(0.0, 3.0) = 0.0;

uniform int pattern_mode = 0;
uniform float pattern_scale = 0.5;
uniform float flow_speed = 0.0;

varying vec3 world_pos;
varying vec3 world_normal;

float hash21(vec2 p) {
	p = fract(p * vec2(123.34, 456.21));
	p += dot(p, p + 45.32);
	return fract(p.x * p.y);
}

void vertex() {
	world_pos = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	world_normal = normalize((MODEL_MATRIX * vec4(NORMAL, 0.0)).xyz);
}

void fragment() {
	vec3 col = albedo_color.rgb;
	vec2 uv = world_pos.xz * pattern_scale;

	if (pattern_mode == 1) {
		// Mario Party Lush Checkered Meadow Turf + Crisp Tile Grooves + Tiny Clover/Daisies
		vec2 cell = floor(uv);
		float chk = mod(cell.x + cell.y, 2.0);
		col = mix(albedo_color.rgb, secondary_color.rgb, chk * 0.72);
		vec2 f = fract(uv);
		float groove = max(smoothstep(0.92, 0.98, f.x), smoothstep(0.92, 0.98, f.y));
		col *= 1.0 - groove * 0.14;
		// Subtle grass blade grain + occasional tiny pastel meadow flower
		float h = hash21(floor(uv * 3.0));
		float blade = step(0.84, h);
		col = mix(col, col * 1.14, blade * 0.35);
		float daisy = step(0.975, h);
		col = mix(col, vec3(0.98, 0.95, 0.72), daisy * 0.75);
	} else if (pattern_mode == 2) {
		// Crisp Frost Flagstones with Carved Grooves & Subtle Crystal Glints
		vec2 cell = floor(uv);
		float chk = mod(cell.x + cell.y, 2.0);
		col = mix(albedo_color.rgb, secondary_color.rgb, chk * 0.62);
		vec2 f = fract(uv);
		float border = max(smoothstep(0.90, 0.97, f.x), smoothstep(0.90, 0.97, f.y));
		col = mix(col, vec3(0.18, 0.46, 0.68), border * 0.58);
		float glint = smoothstep(0.05, 0.0, abs((f.x + f.y) - 0.65)) * step(0.22, f.x) * step(f.x, 0.52);
		col += vec3(0.14, 0.20, 0.24) * glint;
	} else if (pattern_mode == 3) {
		// Warm Honey-Oak Tavern Planks with Plank Seams & Nail Dots
		vec2 puv = vec2(uv.x * 0.55, uv.y * 1.6);
		float row = floor(puv.y);
		float shift = mod(row, 2.0) * 0.5;
		vec2 f = fract(vec2(puv.x + shift, puv.y));
		float shade = hash21(vec2(floor(puv.x + shift), row));
		col = mix(albedo_color.rgb, secondary_color.rgb, shade * 0.68);
		float seam = max(smoothstep(0.90, 0.97, f.y), smoothstep(0.94, 0.99, f.x));
		col = mix(col, vec3(0.24, 0.11, 0.05), seam * 0.72);
	} else if (pattern_mode == 4) {
		// Terracotta Sandstone Canyon Tiles
		vec2 cell = floor(uv);
		float chk = mod(cell.x + cell.y, 2.0);
		col = mix(albedo_color.rgb, secondary_color.rgb, chk * 0.62);
		vec2 f = fract(uv);
		float border = max(smoothstep(0.91, 0.98, f.x), smoothstep(0.91, 0.98, f.y));
		col = mix(col, vec3(0.36, 0.13, 0.06), border * 0.52);
	} else if (pattern_mode == 5) {
		// Crisp Mario Party Warm Caramel Cobblestone Road with Deep Mortar
		vec2 cuv = uv * 1.45;
		float row = floor(cuv.y);
		vec2 f = fract(vec2(cuv.x + mod(row, 2.0) * 0.5, cuv.y));
		vec2 d = abs(f - 0.5);
		float edge = smoothstep(0.35, 0.46, max(d.x, d.y));
		float stone_var = hash21(vec2(floor(cuv.x + mod(row, 2.0) * 0.5), row));
		vec3 stone_col = mix(albedo_color.rgb, secondary_color.rgb, stone_var * 0.62);
		col = mix(stone_col, stone_col * 0.50, edge);
	} else if (pattern_mode == 6) {
		// Delicate Mario Sunshine / Mario Party Tropical Ocean Ripples
		float t = TIME * flow_speed;
		float w1 = sin(uv.x * 5.2 + sin(uv.y * 3.4 + t * 1.6) * 1.2 + t * 0.9);
		float w2 = cos(uv.y * 5.8 - t * 1.8 + uv.x * 2.4);
		float wave = (w1 + w2) * 0.5;
		float band = smoothstep(0.18, 0.52, wave);
		float crest = smoothstep(0.76, 0.94, wave) * smoothstep(0.99, 0.88, wave);
		col = mix(albedo_color.rgb, secondary_color.rgb, band * 0.42);
		col = mix(col, vec3(0.62, 0.92, 1.0), crest * 0.58);
	} else if (pattern_mode == 7) {
		// Deep Volcanic Obsidian Crust + Glowing Molten Lava Veins
		float t = TIME * flow_speed;
		float v1 = sin(uv.x * 2.4 + t) * cos(uv.y * 2.2 - t * 0.7);
		float v2 = sin((uv.x + uv.y) * 3.1 - t * 1.1);
		float crack = smoothstep(0.28, 0.78, abs(v1 + v2 * 0.6));
		col = mix(albedo_color.rgb, secondary_color.rgb, 1.0 - crack);
		float hot = smoothstep(0.18, 0.0, abs(v1 + v2 * 0.6));
		EMISSION = vec3(1.0, 0.42, 0.05) * (0.45 + hot * 1.05);
	}

	// Sculptural top-down hemisphere shading on 3D characters & props
	if (pattern_mode == 0) {
		float hemi = clamp(world_normal.y * 0.5 + 0.5, 0.0, 1.0);
		col *= mix(vec3(0.84, 0.80, 0.94), vec3(1.06, 1.04, 1.00), hemi);
	}

	ALBEDO = col;
	ROUGHNESS = 0.74;
	METALLIC = 0.0;
	if (pattern_mode != 7) {
		EMISSION = emission_color.rgb * emission_strength;
	}
}

void light() {
	// CRITICAL Godot 4 Forward+ PBR Fix:
	// LIGHT_COLOR is pre-multiplied by PI! Dividing by PI restores true 1.0x exposure
	// and completely eliminates whiteout bleaching and global Bloom blur!
	vec3 light_col = LIGHT_COLOR / 3.14159265;
	float ndl = dot(NORMAL, LIGHT);

	// 1. Juicy Mario Party cel-clay ramp (sculpted, never harsh flat, never washed out)
	float band = smoothstep(-0.14, 0.14, ndl) * 0.62 + smoothstep(0.32, 0.62, ndl) * 0.38;
	float lit = clamp(band * ATTENUATION, 0.0, 1.0);
	vec3 shadow_col = ALBEDO * shadow_tint.rgb * 0.65;
	vec3 lit_col = ALBEDO * light_col;
	vec3 diffuse = mix(shadow_col, lit_col, lit);

	// 2. Warm subsurface terminator band for plush Nintendo figurine warmth
	float sss_band = exp(-pow((ndl - 0.08) * 4.2, 2.0)) * ATTENUATION;
	vec3 sss = ALBEDO * sss_color.rgb * light_col * sss_band * sss_strength;

	// 3. Crisp stylized lacquer/toy specular highlight
	vec3 half_vec = normalize(LIGHT + VIEW);
	float ndh = max(dot(NORMAL, half_vec), 0.0);
	float spec_raw = pow(ndh, specular_shininess);
	float spec_step = smoothstep(0.30, 0.52, spec_raw);
	vec3 spec = light_col * spec_step * specular_strength * ATTENUATION;

	// 4. Clean subtle rim highlight on silhouette edges
	float fresnel = pow(1.0 - clamp(dot(NORMAL, VIEW), 0.0, 1.0), rim_power);
	float rim_mask = smoothstep(0.24, 0.72, fresnel);
	vec3 rim = rim_color.rgb * light_col * rim_mask * rim_strength * (0.25 + 0.75 * lit);

	DIFFUSE_LIGHT += diffuse + sss + rim;
	SPECULAR_LIGHT += spec;
}
