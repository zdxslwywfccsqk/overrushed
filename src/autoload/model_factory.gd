extends Node
## Autoload singleton (`ModelFactory`) facade over the modular rendering layer.
## Delegates material, hero, critter, enemy, and item construction to dedicated
## static library modules while preserving a clean, unified public API.

const MatLib = preload("res://src/rendering/material_library.gd")
const Heroes = preload("res://src/rendering/hero_models.gd")
const Critters = preload("res://src/rendering/critter_models.gd")
const Enemies = preload("res://src/rendering/enemy_models.gd")
const Items = preload("res://src/rendering/item_models.gd")


# === MATERIAL, MESH, LABEL & 3D BAR FACADE ===

func make_toon_mat(albedo: Color, opts: Dictionary = {}) -> ShaderMaterial:
	return MatLib.make_toon_mat(albedo, opts)


func make_alpha_mat(
	albedo: Color,
	emission: Color = Color.BLACK,
	emission_energy: float = 0.0,
	unshaded: bool = false,
	cull_disabled: bool = false,
	no_depth_test: bool = false
) -> StandardMaterial3D:
	return MatLib.make_alpha_mat(albedo, emission, emission_energy, unshaded, cull_disabled, no_depth_test)


func add_mesh(
	parent: Node3D,
	mesh: Mesh,
	mat: Material,
	pos: Vector3 = Vector3.ZERO,
	rot: Vector3 = Vector3.ZERO,
	scl: Vector3 = Vector3.ONE,
	cast_shadow: bool = true
) -> MeshInstance3D:
	return MatLib.add_mesh(parent, mesh, mat, pos, rot, scl, cast_shadow)


func make_3d_bar(
	width: float = 1.15,
	height: float = 0.14,
	fill_col: Color = Color(0.50, 0.93, 0.60)
) -> Node3D:
	return MatLib.make_3d_bar(width, height, fill_col)


func update_bar(bar: Node3D, ratio: float, col: Variant = null) -> void:
	MatLib.update_bar(bar, ratio, col)


func make_label3d(
	text: String,
	color: Color = Color(1.0, 0.96, 0.86),
	outline_col: Color = Color(0.14, 0.08, 0.20),
	pixel_size: float = 0.0085
) -> Label3D:
	return MatLib.make_label3d(text, color, outline_col, pixel_size)


# === HEROES ===

func create_hero_node(hero_id: String, player_id: int = 1) -> Node3D:
	return Heroes.create_hero_node(hero_id, player_id)


func animate_hero(node: Node3D, p: Dictionary, dt: float, t: float) -> void:
	Heroes.animate_hero(node, p, dt, t)


# === CRITTERS ===

func create_critter_node(kind: String) -> Node3D:
	return Critters.create_critter_node(kind)


func animate_critter(node: Node3D, c: Dictionary, dt: float, t: float, upgrade_cost: int) -> void:
	Critters.animate_critter(node, c, dt, t, upgrade_cost)


# === ENEMIES & CO-OP BOSSES ===

func create_enemy_node(kind: String) -> Node3D:
	return Enemies.create_enemy_node(kind)


func animate_enemy(node: Node3D, e: Dictionary, dt: float, t: float) -> void:
	Enemies.animate_enemy(node, e, dt, t)


# === CARRYABLE ITEMS ===

func create_item_node(kind: String) -> Node3D:
	return Items.create_item_node(kind)
