class_name NavigationSystem
extends RefCounted
## Pure spatial navigation helpers for islands, bridges, and chasm traversal.
## Layer: Gameplay (Level 0 — zero gameplay module dependencies).


# === PUBLIC API ===

## Returns true when (x, z) lies strictly inside any stage island with margin `pad`.
static func is_in_island(state: Dictionary, x: float, z: float, pad: float = 0.5) -> bool:
	var stage: Dictionary = state.get("stage", {})
	var islands: Array = stage.get("islands", [])
	for isl_v in islands:
		var isl: Dictionary = isl_v
		if x >= float(isl.get("min_x", 0.0)) + pad and x <= float(isl.get("max_x", 0.0)) - pad \
		and z >= float(isl.get("min_z", 0.0)) + pad and z <= float(isl.get("max_z", 0.0)) - pad:
			return true
	return false


## Returns true when (x, z) is outside island solid ground and inside any chasm zone.
static func is_in_chasm(state: Dictionary, x: float, z: float) -> bool:
	if is_in_island(state, x, z, 0.42):
		return false
	var stage: Dictionary = state.get("stage", {})
	var chasm_zones: Array = stage.get("chasm_zones", [])
	for cz_v in chasm_zones:
		var cz: Dictionary = cz_v
		if x >= float(cz.get("min_x", 0.0)) - 0.3 and x <= float(cz.get("max_x", 0.0)) + 0.3 \
		and z >= float(cz.get("min_z", 0.0)) - 0.3 and z <= float(cz.get("max_z", 0.0)) + 0.3:
			return true
	return false


## Returns true when (x, z) is walkable for `player` (islands, intact bridges, or hero chasm crossing).
static func is_walkable(state: Dictionary, x: float, z: float, player: Dictionary = {}) -> bool:
	if is_in_island(state, x, z, 0.48):
		return true

	var bridges: Array = state.get("bridges", [])
	for b_v in bridges:
		var b: Dictionary = b_v
		if _is_on_intact_bridge(b, x, z):
			return true

	if not player.is_empty():
		var hero_id: String = String(player.get("hero_id", ""))
		var can_cross: bool = (hero_id == "platypus") or (
			hero_id == "kangaroo" and GameData.get_skill_lv("kangaroo", "riverhop") >= 1
		)
		if can_cross:
			var stage: Dictionary = state.get("stage", {})
			var chasm_zones: Array = stage.get("chasm_zones", [])
			for cz_v in chasm_zones:
				var cz: Dictionary = cz_v
				if x >= float(cz.get("min_x", 0.0)) - 0.5 and x <= float(cz.get("max_x", 0.0)) + 0.5 \
				and z >= float(cz.get("min_z", 0.0)) - 0.5 and z <= float(cz.get("max_z", 0.0)) + 0.5:
					return true

	return false


## Returns the grounded world Y elevation at (x, z) for smooth bridge ramps, swimming, or island turf.
static func get_surface_y(state: Dictionary, x: float, z: float, player: Dictionary = {}) -> float:
	var bridges: Array = state.get("bridges", [])
	var ramp_len: float = 0.75
	var deck_height: float = 0.10
	for b_v in bridges:
		var b: Dictionary = b_v
		if not _is_on_intact_bridge(b, x, z):
			continue
		if String(b.get("dir", "h")) == "v":
			var start_z: float = float(b.get("min_z", 0.0)) - 0.35
			var end_z: float = float(b.get("max_z", 0.0)) + 0.35
			var d_end: float = minf(z - start_z, end_z - z)
			return deck_height * smoothstep(0.0, ramp_len, d_end)
		else:
			var start_x: float = float(b.get("min_x", 0.0)) - 0.35
			var end_x: float = float(b.get("max_x", 0.0)) + 0.35
			var d_end: float = minf(x - start_x, end_x - x)
			return deck_height * smoothstep(0.0, ramp_len, d_end)

	if not player.is_empty():
		var is_swimming: bool = bool(player.get("swimming", false)) or String(player.get("hero_id", "")) == "platypus"
		if is_swimming and is_in_chasm(state, x, z):
			return -0.22

	return 0.0


## Projects (x, z) onto the nearest walkable island rectangle with inset margin `pad`.
static func clamp_to_nearest_island(state: Dictionary, x: float, z: float, pad: float = 0.6) -> Vector2:
	if is_in_island(state, x, z, pad):
		return Vector2(x, z)

	var best: Vector2 = Vector2(x, z)
	var best_d: float = 1e9
	var stage: Dictionary = state.get("stage", {})
	var islands: Array = stage.get("islands", [])
	for isl_v in islands:
		var isl: Dictionary = isl_v
		var cx: float = clampf(x, float(isl.get("min_x", 0.0)) + pad, float(isl.get("max_x", 0.0)) - pad)
		var cz: float = clampf(z, float(isl.get("min_z", 0.0)) + pad, float(isl.get("max_z", 0.0)) - pad)
		var d: float = Vector2(x, z).distance_to(Vector2(cx, cz))
		if d < best_d:
			best_d = d
			best = Vector2(cx, cz)
	return best


# === PRIVATE HELPERS ===

static func _is_on_intact_bridge(b: Dictionary, x: float, z: float) -> bool:
	if bool(b.get("broken", false)):
		return false
	if String(b.get("dir", "h")) == "v":
		return x >= float(b.get("min_x", 0.0)) + 0.32 and x <= float(b.get("max_x", 0.0)) - 0.32 \
		and z >= float(b.get("min_z", 0.0)) - 0.35 and z <= float(b.get("max_z", 0.0)) + 0.35
	return x >= float(b.get("min_x", 0.0)) - 0.35 and x <= float(b.get("max_x", 0.0)) + 0.35 \
	and z >= float(b.get("min_z", 0.0)) + 0.32 and z <= float(b.get("max_z", 0.0)) - 0.32
