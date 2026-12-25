class_name AssetLibrary
extends RefCounted
## Cached CC0 3D GLB/GLTF model loader and auto-normalizer for OverRushed v6.0.
## Loads Blender-sculpted KayKit & Kenney CC0 3D models, computes recursive AABBs,
## grounds models flush to y = 0.0, scales to exact world height, and preserves
## crisp anisotropic UV textures with optional PBR tinting.

const MODELS: Dictionary = {
	# === KayKit Medieval Hexagon Pack 1.0 (CC0) ===
	"tower_archery_green": "res://assets/models/kaykit/medieval/building_archeryrange_green.gltf",
	"tower_a_green": "res://assets/models/kaykit/medieval/building_tower_A_green.gltf",
	"tower_b_green": "res://assets/models/kaykit/medieval/building_tower_B_green.gltf",
	"tower_b_blue": "res://assets/models/kaykit/medieval/building_tower_B_blue.gltf",
	"tower_b_yellow": "res://assets/models/kaykit/medieval/building_tower_B_yellow.gltf",
	"tower_base_yellow": "res://assets/models/kaykit/medieval/building_tower_base_yellow.gltf",
	"tower_catapult_red": "res://assets/models/kaykit/medieval/building_tower_catapult_red.gltf",
	"tower_catapult_yellow": "res://assets/models/kaykit/medieval/building_tower_catapult_yellow.gltf",
	"windmill_blue": "res://assets/models/kaykit/medieval/building_windmill_blue.gltf",
	"watermill_blue": "res://assets/models/kaykit/medieval/building_watermill_blue.gltf",
	"blacksmith_red": "res://assets/models/kaykit/medieval/building_blacksmith_red.gltf",
	"lumbermill_blue": "res://assets/models/kaykit/medieval/building_lumbermill_blue.gltf",
	"barracks_green": "res://assets/models/kaykit/medieval/building_barracks_green.gltf",
	"barracks_red": "res://assets/models/kaykit/medieval/building_barracks_red.gltf",
	"mine_yellow": "res://assets/models/kaykit/medieval/building_mine_yellow.gltf",
	"market_yellow": "res://assets/models/kaykit/medieval/building_market_yellow.gltf",
	"tavern_yellow": "res://assets/models/kaykit/medieval/building_tavern_yellow.gltf",
	"castle_green": "res://assets/models/kaykit/medieval/building_castle_green.gltf",
	"well_blue": "res://assets/models/kaykit/medieval/building_well_blue.gltf",
	"church_blue": "res://assets/models/kaykit/medieval/building_church_blue.gltf",
	"home_a_green": "res://assets/models/kaykit/medieval/building_home_A_green.gltf",
	"home_b_green": "res://assets/models/kaykit/medieval/building_home_B_green.gltf",
	"home_a_blue": "res://assets/models/kaykit/medieval/building_home_A_blue.gltf",
	"home_a_red": "res://assets/models/kaykit/medieval/building_home_A_red.gltf",
	"home_b_red": "res://assets/models/kaykit/medieval/building_home_B_red.gltf",
	"home_a_yellow": "res://assets/models/kaykit/medieval/building_home_A_yellow.gltf",
	"bridge_a": "res://assets/models/kaykit/medieval/building_bridge_A.gltf",
	"fence_wood": "res://assets/models/kaykit/medieval/fence_wood_straight.gltf",
	"wall_gate": "res://assets/models/kaykit/medieval/wall_straight_gate.gltf",
	"wall_corner_gate": "res://assets/models/kaykit/medieval/wall_corner_A_gate.gltf",
	"tree_a": "res://assets/models/kaykit/medieval/tree_single_A.gltf",
	"tree_b": "res://assets/models/kaykit/medieval/tree_single_B.gltf",
	"trees_a_large": "res://assets/models/kaykit/medieval/trees_A_large.gltf",
	"trees_b_large": "res://assets/models/kaykit/medieval/trees_B_large.gltf",
	"rock_a": "res://assets/models/kaykit/medieval/rock_single_A.gltf",
	"rock_b": "res://assets/models/kaykit/medieval/rock_single_B.gltf",
	"rock_c": "res://assets/models/kaykit/medieval/rock_single_C.gltf",
	"rock_d": "res://assets/models/kaykit/medieval/rock_single_D.gltf",
	"rock_e": "res://assets/models/kaykit/medieval/rock_single_E.gltf",
	"hills_trees": "res://assets/models/kaykit/medieval/hills_A_trees.gltf",
	"mountain_trees": "res://assets/models/kaykit/medieval/mountain_A_grass_trees.gltf",
	"cloud_big": "res://assets/models/kaykit/medieval/cloud_big.gltf",
	"barrel": "res://assets/models/kaykit/medieval/barrel.gltf",
	"wheelbarrow": "res://assets/models/kaykit/medieval/wheelbarrow.gltf",
	"crate_med": "res://assets/models/kaykit/medieval/crate_A_big.gltf",
	"flag_yellow": "res://assets/models/kaykit/medieval/flag_yellow.gltf",
	"flag_red": "res://assets/models/kaykit/medieval/flag_red.gltf",
	"flag_blue": "res://assets/models/kaykit/medieval/flag_blue.gltf",

	# === KayKit Restaurant Bits 1.0 (CC0) ===
	"stove_single": "res://assets/models/kaykit/restaurant/stove_single.gltf",
	"pan_a": "res://assets/models/kaykit/restaurant/pan_A.gltf",
	"pot_stew": "res://assets/models/kaykit/restaurant/pot_A_stew.gltf",
	"crate_tomatoes": "res://assets/models/kaykit/restaurant/crate_tomatoes.gltf",
	"crate_carrots": "res://assets/models/kaykit/restaurant/crate_carrots.gltf",
	"crate_rest": "res://assets/models/kaykit/restaurant/crate.gltf",

	# === Kenney Tower Defense Kit (CC0) ===
	"weapon_ballista": "res://assets/models/kenney/tower-defense-kit/weapon-ballista.glb",
	"weapon_cannon": "res://assets/models/kenney/tower-defense-kit/weapon-cannon.glb",
	"weapon_catapult": "res://assets/models/kenney/tower-defense-kit/weapon-catapult.glb",
	"weapon_turret": "res://assets/models/kenney/tower-defense-kit/weapon-turret.glb",
	"tower_crystals": "res://assets/models/kenney/tower-defense-kit/tower-round-crystals.glb",
	"crystal_large": "res://assets/models/kenney/tower-defense-kit/detail-crystal-large.glb",
	"snow_crystal_large": "res://assets/models/kenney/tower-defense-kit/snow-detail-crystal-large.glb",
	"td_rocks_large": "res://assets/models/kenney/tower-defense-kit/detail-rocks-large.glb",
	"snow_rocks_large": "res://assets/models/kenney/tower-defense-kit/snow-detail-rocks-large.glb",
	"td_tree_large": "res://assets/models/kenney/tower-defense-kit/detail-tree-large.glb",
	"snow_tree_large": "res://assets/models/kenney/tower-defense-kit/snow-detail-tree-large.glb",
	"ufo_a": "res://assets/models/kenney/tower-defense-kit/enemy-ufo-a.glb",
	"ufo_b": "res://assets/models/kenney/tower-defense-kit/enemy-ufo-b.glb",
	"ufo_c": "res://assets/models/kenney/tower-defense-kit/enemy-ufo-c.glb",
	"boulder_ammo": "res://assets/models/kenney/tower-defense-kit/weapon-ammo-boulder.glb",

	# === Kenney Mini Arcade (CC0) ===
	"slot_machine": "res://assets/models/kenney/mini-arcade/gambling-machine.glb",
	"prize_wheel": "res://assets/models/kenney/mini-arcade/prize-wheel.glb",
	"arcade_machine": "res://assets/models/kenney/mini-arcade/arcade-machine.glb",

	# === Kenney Cube Pets (CC0) ===
	"pet_koala": "res://assets/models/kenney/cube-pets/animal-koala.glb",
	"pet_bunny": "res://assets/models/kenney/cube-pets/animal-bunny.glb",
	"pet_beaver": "res://assets/models/kenney/cube-pets/animal-beaver.glb",
	"pet_bee": "res://assets/models/kenney/cube-pets/animal-bee.glb",
	"pet_fox": "res://assets/models/kenney/cube-pets/animal-fox.glb",

	# === Kenney Graveyard Kit (CC0) ===
	"coffin": "res://assets/models/kenney/graveyard-kit/coffin.glb",
	"altar_stone": "res://assets/models/kenney/graveyard-kit/altar-stone.glb",
	"fire_basket": "res://assets/models/kenney/graveyard-kit/fire-basket.glb",
	"gravestone": "res://assets/models/kenney/graveyard-kit/gravestone-bevel.glb",
	"stone_column": "res://assets/models/kenney/graveyard-kit/column-large.glb",

	# === Kenney Nature Kit (CC0) ===
	"flower_red": "res://assets/models/kenney/nature-kit/flower_redA.glb",
	"flower_yellow": "res://assets/models/kenney/nature-kit/flower_yellowA.glb",
	"flower_purple": "res://assets/models/kenney/nature-kit/flower_purpleA.glb",
	"mushroom_red": "res://assets/models/kenney/nature-kit/mushroom_redGroup.glb",
	"nature_rock_a": "res://assets/models/kenney/nature-kit/rock_largeA.glb",
	"nature_rock_c": "res://assets/models/kenney/nature-kit/rock_largeC.glb",
	"nature_rock_tall_a": "res://assets/models/kenney/nature-kit/rock_tallA.glb",
	"nature_rock_tall_c": "res://assets/models/kenney/nature-kit/rock_tallC.glb",
	"campfire": "res://assets/models/kenney/nature-kit/campfire_stones.glb",
	"wood_bridge": "res://assets/models/kenney/nature-kit/bridge_woodRound.glb",
}

static var _scene_cache: Dictionary = {}
static var _bounds_cache: Dictionary = {}


static func has_model(key: String) -> bool:
	if not MODELS.has(key):
		return false
	return ResourceLoader.exists(String(MODELS[key]))


static func _get_packed(key: String) -> PackedScene:
	if _scene_cache.has(key):
		return _scene_cache[key] as PackedScene
	if not MODELS.has(key):
		return null
	var path: String = String(MODELS[key])
	if not ResourceLoader.exists(path):
		return null
	var res: Resource = load(path)
	if res is PackedScene:
		_scene_cache[key] = res
		return res as PackedScene
	return null


## Spawns a normalized Node3D wrapper containing the sculpted CC0 3D model `key`,
## auto-centered on X/Z, grounded flush at y = 0.0, and uniformly scaled to `target_height`.
## Optional `opts`: { "tint": Color, "emission": Color, "emission_energy": float, "yaw": float, "scale_vec": Vector3, "cast_shadow": bool }
static func spawn(key: String, target_height: float = 1.6, opts: Dictionary = {}) -> Node3D:
	var packed: PackedScene = _get_packed(key)
	if packed == null:
		return null
	var inst: Node = packed.instantiate()
	if not (inst is Node3D):
		if inst != null:
			inst.free()
		return null

	var model: Node3D = inst as Node3D
	var wrapper: Node3D = Node3D.new()
	wrapper.name = "Asset_%s" % key

	var aabb: AABB = _get_cached_bounds(key, model)
	var h: float = maxf(0.05, aabb.size.y)
	var horiz: float = maxf(0.05, maxf(aabb.size.x, aabb.size.z))
	var max_w: float = float(opts.get("max_width", target_height * 1.45))
	var uni_s: float = minf(target_height / h, max_w / horiz)
	var center: Vector3 = aabb.position + aabb.size * 0.5
	var extra_scl: Vector3 = opts.get("scale_vec", Vector3.ONE) as Vector3
	var final_s: Vector3 = Vector3(uni_s * extra_scl.x, uni_s * extra_scl.y, uni_s * extra_scl.z)

	model.scale = final_s
	model.position = Vector3(
		-center.x * final_s.x,
		-aabb.position.y * final_s.y,
		-center.z * final_s.z
	)

	var has_tint: bool = opts.has("tint")
	var tint: Color = opts.get("tint", Color.WHITE) as Color
	var emit_col: Color = opts.get("emission", Color.BLACK) as Color
	var emit_en: float = float(opts.get("emission_energy", 0.0))
	var cast_sh: bool = bool(opts.get("cast_shadow", true))
	_polish_meshes(model, has_tint, tint, emit_col, emit_en, cast_sh)

	wrapper.add_child(model)
	if opts.has("yaw"):
		wrapper.rotation.y = float(opts["yaw"])
	return wrapper


static func _get_cached_bounds(key: String, model: Node3D) -> AABB:
	if _bounds_cache.has(key):
		return _bounds_cache[key] as AABB
	var state_box: Array = [false, AABB()]
	_accumulate_aabb(model, Transform3D.IDENTITY, state_box)
	var out: AABB = state_box[1] as AABB if bool(state_box[0]) else AABB(Vector3(-0.5, 0.0, -0.5), Vector3(1.0, 1.0, 1.0))
	_bounds_cache[key] = out
	return out


static func _accumulate_aabb(node: Node, parent_xform: Transform3D, state_box: Array) -> void:
	var xform: Transform3D = parent_xform
	if node is Node3D:
		xform = parent_xform * (node as Node3D).transform
	if node is MeshInstance3D:
		var mi: MeshInstance3D = node as MeshInstance3D
		if mi.mesh != null:
			var local_aabb: AABB = mi.mesh.get_aabb()
			var world_aabb: AABB = xform * local_aabb
			if not bool(state_box[0]):
				state_box[0] = true
				state_box[1] = world_aabb
			else:
				state_box[1] = (state_box[1] as AABB).merge(world_aabb)
	for child in node.get_children():
		_accumulate_aabb(child, xform, state_box)


static func _polish_meshes(
	node: Node,
	has_tint: bool,
	tint: Color,
	emit_col: Color,
	emit_en: float,
	cast_sh: bool
) -> void:
	if DisplayServer.get_name() == "headless":
		return
	if node is MeshInstance3D:
		var mi: MeshInstance3D = node as MeshInstance3D
		mi.cast_shadow = (
			GeometryInstance3D.SHADOW_CASTING_SETTING_ON
			if cast_sh
			else GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		)
		if mi.mesh != null:
			var scnt: int = mi.mesh.get_surface_count()
			for si: int in range(scnt):
				var mat: Material = mi.get_active_material(si)
				if mat is StandardMaterial3D:
					var dup: StandardMaterial3D = (mat as StandardMaterial3D).duplicate() as StandardMaterial3D
					dup.texture_filter = BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS_ANISOTROPIC
					dup.roughness = clampf(dup.roughness, 0.58, 0.88)
					dup.metallic = minf(dup.metallic, 0.14)
					if has_tint:
						dup.albedo_color = dup.albedo_color * tint
					elif dup.albedo_texture == null and dup.albedo_color.get_luminance() > 0.82:
						dup.albedo_color = dup.albedo_color * Color(0.86, 0.85, 0.82, 1.0)
					if emit_en > 0.0:
						dup.emission_enabled = true
						dup.emission = emit_col
						dup.emission_energy_multiplier = emit_en
					mi.set_surface_override_material(si, dup)
	for child in node.get_children():
		_polish_meshes(child, has_tint, tint, emit_col, emit_en, cast_sh)
