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
		if bool(b.get("broken", false)):
			continue
		if String(b.get("dir", "h")) == "v":
			if x >= float(b.get("min_x", 0.0)) + 0.12 and x <= float(b.get("max_x", 0.0)) - 0.12 \
			and z >= float(b.get("min_z", 0.0)) - 0.5 and z <= float(b.get("max_z", 0.0)) + 0.5:
				return true
		else:
			if x >= float(b.get("min_x", 0.0)) - 0.5 and x <= float(b.get("max_x", 0.0)) + 0.5 \
			and z >= float(b.get("min_z", 0.0)) + 0.12 and z <= float(b.get("max_z", 0.0)) - 0.12:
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
