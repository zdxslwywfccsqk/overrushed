class_name TerrainTextures
extends RefCounted
## High-clarity 512x512 seamless procedural painted terrain & cobblestone materials for OverRushed v6.0.
## Replaces flat solid-color ground grids with rich storybook painterly grass, autumn onsen moss,
## rounded cobblestone village roads, and crystalline frost flagstones using 16x anisotropic filtering.

static var _mat_cache: Dictionary = {}


static func get_ground_material(biome: String) -> StandardMaterial3D:
	var key: String = "ground_%s" % biome
	if _mat_cache.has(key):
		return _mat_cache[key] as StandardMaterial3D
	var img: Image = _bake_ground_image(biome)
	var tex: ImageTexture = ImageTexture.create_from_image(img)
	var mat: StandardMaterial3D = StandardMaterial3D.new()
	mat.albedo_texture = tex
	mat.texture_filter = BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS_ANISOTROPIC
	mat.uv1_triplanar = true
	mat.uv1_world_triplanar = true
	mat.uv1_scale = Vector3(0.09, 0.09, 0.09)
	mat.roughness = 0.95
	mat.metallic = 0.0
	mat.metallic_specular = 0.05
	_mat_cache[key] = mat
	return mat


static func get_road_material(biome: String) -> StandardMaterial3D:
	var key: String = "road_%s" % biome
	if _mat_cache.has(key):
		return _mat_cache[key] as StandardMaterial3D
	var img: Image = _bake_cobble_image(biome)
	var tex: ImageTexture = ImageTexture.create_from_image(img)
	var mat: StandardMaterial3D = StandardMaterial3D.new()
	mat.albedo_texture = tex
	mat.texture_filter = BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS_ANISOTROPIC
	mat.uv1_triplanar = true
	mat.uv1_world_triplanar = true
	mat.uv1_scale = Vector3(0.28, 0.28, 0.28)
	mat.roughness = 0.86
	mat.metallic = 0.0
	mat.metallic_specular = 0.12
	_mat_cache[key] = mat
	return mat


static func get_ice_material() -> StandardMaterial3D:
	var key: String = "frost_ice"
	if _mat_cache.has(key):
		return _mat_cache[key] as StandardMaterial3D
	var img: Image = _bake_ice_image()
	var tex: ImageTexture = ImageTexture.create_from_image(img)
	var mat: StandardMaterial3D = StandardMaterial3D.new()
	mat.albedo_texture = tex
	mat.texture_filter = BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS_ANISOTROPIC
	mat.uv1_triplanar = true
	mat.uv1_world_triplanar = true
	mat.uv1_scale = Vector3(0.18, 0.18, 0.18)
	mat.roughness = 0.68
	mat.metallic = 0.02
	mat.metallic_specular = 0.16
	_mat_cache[key] = mat
	return mat


static func _bake_ground_image(biome: String) -> Image:
	var sz: int = 256
	var img: Image = Image.create(sz, sz, false, Image.FORMAT_RGB8)
	var c_base: Color = Color(0.32, 0.66, 0.26)
	var c_rich: Color = Color(0.23, 0.54, 0.20)
	var c_sun: Color = Color(0.45, 0.76, 0.31)
	var c_speck_a: Color = Color(0.98, 0.96, 0.84)
	var c_speck_b: Color = Color(0.98, 0.82, 0.28)
	if biome == "onsen":
		c_base = Color(0.46, 0.54, 0.27)
		c_rich = Color(0.34, 0.43, 0.20)
		c_sun = Color(0.62, 0.48, 0.24)
		c_speck_a = Color(0.92, 0.32, 0.16)
		c_speck_b = Color(0.98, 0.62, 0.18)
	elif biome == "windmill":
		c_base = Color(0.80, 0.56, 0.32)
		c_rich = Color(0.68, 0.43, 0.23)
		c_sun = Color(0.90, 0.68, 0.42)
		c_speck_a = Color(0.96, 0.86, 0.66)
		c_speck_b = Color(0.56, 0.70, 0.30)
	elif biome == "starlit":
		c_base = Color(0.24, 0.32, 0.48)
		c_rich = Color(0.17, 0.23, 0.38)
		c_sun = Color(0.34, 0.40, 0.58)
		c_speck_a = Color(0.74, 0.88, 1.0)
		c_speck_b = Color(0.86, 0.62, 1.0)

	# Seamless periodic noise for painterly storybook grass hills
	for y: int in range(sz):
		var v: float = float(y) / float(sz) * TAU
		for x: int in range(sz):
			var u: float = float(x) / float(sz) * TAU
			var n1: float = sin(u * 2.0 + cos(v * 2.0)) * 0.5 + 0.5
			var n2: float = sin(u * 3.0 - v * 2.0 + sin(u * 2.0 + v * 3.0)) * 0.5 + 0.5
			var col: Color = c_rich.lerp(c_base, n1 * 0.62 + n2 * 0.38)
			if n2 > 0.68:
				col = col.lerp(c_sun, (n2 - 0.68) * 1.15)
			img.set_pixel(x, y, col)

	# Paint crisp hand-crafted grass blade tufts & tiny meadow daisies / autumn maple leaves
	var rng: RandomNumberGenerator = RandomNumberGenerator.new()
	rng.seed = 4201 if biome == "meadow" else (4202 if biome == "onsen" else 4203)
	for _i: int in range(280):
		var bx: int = rng.randi_range(0, sz - 1)
		var by: int = rng.randi_range(0, sz - 1)
		var bcol: Color = c_sun.lightened(0.06) if rng.randf() > 0.45 else c_rich.darkened(0.10)
		for dy: int in range(4):
			var px: int = (bx + (dy / 2)) % sz
			var py: int = (by + dy) % sz
			img.set_pixel(px, py, bcol)
	for _j: int in range(34):
		var fx: int = rng.randi_range(0, sz - 1)
		var fy: int = rng.randi_range(0, sz - 1)
		var fcol: Color = c_speck_a if rng.randf() > 0.45 else c_speck_b
		for dx: int in range(-1, 2):
			for dy: int in range(-1, 2):
				if abs(dx) + abs(dy) <= 1:
					img.set_pixel((fx + dx + sz) % sz, (fy + dy + sz) % sz, fcol)

	img.generate_mipmaps()
	return img


static func _bake_cobble_image(biome: String) -> Image:
	var sz: int = 256
	var img: Image = Image.create(sz, sz, false, Image.FORMAT_RGB8)
	var mortar: Color = Color(0.46, 0.36, 0.24)
	var st_a: Color = Color(0.84, 0.72, 0.52)
	var st_b: Color = Color(0.76, 0.63, 0.43)
	var st_hi: Color = Color(0.92, 0.83, 0.64)
	if biome == "onsen":
		mortar = Color(0.32, 0.34, 0.42)
		st_a = Color(0.64, 0.66, 0.74)
		st_b = Color(0.54, 0.56, 0.65)
		st_hi = Color(0.76, 0.78, 0.86)
	elif biome == "windmill":
		mortar = Color(0.46, 0.26, 0.16)
		st_a = Color(0.88, 0.72, 0.50)
		st_b = Color(0.78, 0.60, 0.38)
		st_hi = Color(0.96, 0.85, 0.66)
	elif biome == "starlit":
		mortar = Color(0.22, 0.18, 0.34)
		st_a = Color(0.54, 0.50, 0.72)
		st_b = Color(0.44, 0.40, 0.62)
		st_hi = Color(0.72, 0.68, 0.90)

	var rows: int = 8
	var cols: int = 6
	var row_h: float = float(sz) / float(rows)
	var col_w: float = float(sz) / float(cols)

	for y: int in range(sz):
		var ry: int = int(floor(float(y) / row_h))
		var fy: float = fposmod(float(y), row_h) / row_h
		var x_shift: float = col_w * 0.5 if (ry % 2 == 1) else 0.0
		for x: int in range(sz):
			var sx: float = fposmod(float(x) + x_shift, float(sz))
			var cx: int = int(floor(sx / col_w))
			var fx: float = fposmod(sx, col_w) / col_w

			# Rounded cobblestone distance from brick edge
			var dx: float = absf(fx - 0.5) * 2.0
			var dy: float = absf(fy - 0.5) * 2.0
			var edge: float = maxf(dx, dy) + 0.18 * (dx * dy)
			var h_val: float = fposmod(sin(float(cx * 37 + ry * 91)) * 43758.5453, 1.0)
			if edge > 0.90:
				img.set_pixel(x, y, mortar)
			else:
				var base_c: Color = st_b.lerp(st_a, h_val)
				# Soft bevel highlight on top-left of each stone slab
				var bevel: float = clampf((0.5 - fy) * 0.35 + (0.5 - fx) * 0.20, -0.10, 0.16)
				if bevel > 0.0:
					base_c = base_c.lerp(st_hi, bevel * 2.2)
				else:
					base_c = base_c.darkened(-bevel * 1.4)
				img.set_pixel(x, y, base_c)

	img.generate_mipmaps()
	return img


static func _bake_ice_image() -> Image:
	var sz: int = 256
	var img: Image = Image.create(sz, sz, false, Image.FORMAT_RGB8)
	var c_deep: Color = Color(0.46, 0.74, 0.90)
	var c_mid: Color = Color(0.60, 0.84, 0.95)
	var c_hi: Color = Color(0.80, 0.94, 0.99)
	for y: int in range(sz):
		var v: float = float(y) / float(sz) * TAU
		for x: int in range(sz):
			var u: float = float(x) / float(sz) * TAU
			var w: float = sin(u * 2.0 + v * 2.0) * 0.5 + 0.5
			var streak: float = absf(sin(u * 6.0 - v * 6.0 + sin(u * 2.0)))
			var col: Color = c_deep.lerp(c_mid, w)
			if streak > 0.93:
				col = col.lerp(c_hi, (streak - 0.93) * 10.0)
			img.set_pixel(x, y, col)
	img.generate_mipmaps()
	return img
