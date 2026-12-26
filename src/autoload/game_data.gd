extends Node
## Autoload singleton facade (`GameData`) aggregating core constants, static data catalogs,
## dual-economy casino definitions, hero progression, stage star persistence, and spatial queries.

# === MODULE PRELOADS ===
const Constants = preload("res://src/core/constants.gd")
const SaveRepo = preload("res://src/core/save_repository.gd")
const HeroCatalogRef = preload("res://src/data/hero_catalog.gd")
const CritterCatalogRef = preload("res://src/data/critter_catalog.gd")
const EnemyCatalogRef = preload("res://src/data/enemy_catalog.gd")
const UpgradeCatalogRef = preload("res://src/data/upgrade_catalog.gd")
const StageCatalogRef = preload("res://src/data/stage_catalog.gd")
const StageCatalogExtRef = preload("res://src/data/stage_catalog_ext.gd")
const CasinoCatalogRef = preload("res://src/data/casino_catalog.gd")

# === PUBLIC CONSTANTS ===
const MAX_HERO_LEVEL: int = Constants.MAX_HERO_LEVEL
const HERO_STARTER_POINTS: int = Constants.HERO_STARTER_POINTS
const HERO_POINTS_PER_LEVEL: int = Constants.HERO_POINTS_PER_LEVEL
const HERO_XP_THRESHOLDS: Array[int] = Constants.HERO_XP_THRESHOLDS
const MAX_DECK: int = Constants.MAX_DECK
const MAX_PLAYER_TOWERS: int = Constants.MAX_PLAYER_TOWERS
const SLOT_MACHINE_COST_GEMS: int = Constants.SLOT_MACHINE_COST_GEMS
const ARCADE_COST_GOLD: int = Constants.ARCADE_COST_GOLD
const ARCADE_COOLDOWN_SEC: float = Constants.ARCADE_COOLDOWN_SEC
const SLOT_BULLET_TIME_SCALE: float = Constants.SLOT_BULLET_TIME_SCALE

const HERO_SAVE_PATH: String = Constants.HERO_SAVE_PATH
const STARS_SAVE_PATH: String = Constants.STARS_SAVE_PATH

const HERO_IDS: Array = Constants.HERO_IDS
const CRITTER_IDS: Array = Constants.CRITTER_IDS
const STAGE_IDS: Array = Constants.STAGE_IDS

const HERO_CATALOG: Dictionary = HeroCatalogRef.HEROES
const CRITTER_CATALOG: Dictionary = CritterCatalogRef.CRITTERS
const ENEMY_SPECS: Dictionary = EnemyCatalogRef.ENEMIES
const UPGRADES: Array = UpgradeCatalogRef.UPGRADES
var STAGES: Dictionary = {}
const SLOT_SYMBOLS: Array = CasinoCatalogRef.SLOT_SYMBOLS
const ARCADE_OUTCOMES: Array = CasinoCatalogRef.ARCADE_OUTCOMES

# === RUNTIME PERSISTENCE & SESSION STATE ===
var hero_progress: Dictionary = {}
var best_stars: Dictionary = {}

var selected_stage: int = Constants.DEFAULT_STAGE_ID
var p1_hero: String = Constants.DEFAULT_P1_HERO
var p2_hero: String = Constants.DEFAULT_P2_HERO
var p1_towers: Array = Constants.DEFAULT_P1_TOWERS.duplicate()
var p2_towers: Array = Constants.DEFAULT_P2_TOWERS.duplicate()
var selected_deck: Array = Constants.DEFAULT_DECK.duplicate()
var is_two_player: bool = true


# === LIFECYCLE ===
func _ready() -> void:
	STAGES = StageCatalogRef.STAGES.duplicate()
	var ext_st: Dictionary = StageCatalogExtRef.get_stages()
	for k: Variant in ext_st.keys():
		STAGES[k] = ext_st[k]
	load_all_progress()


func load_all_progress() -> void:
	load_hero_progress()
	load_best_stars()


# === HERO PROGRESSION & SKILL TREE ===
func xp_required(lv: int) -> int:
	if lv >= MAX_HERO_LEVEL:
		return 0
	if lv >= 1 and lv < HERO_XP_THRESHOLDS.size():
		return HERO_XP_THRESHOLDS[lv]
	return 120 + maxi(0, lv - 1) * 140


func get_hero_progress(hid: String) -> Dictionary:
	if not HERO_CATALOG.has(hid):
		return SaveRepo.default_hero_progress(Constants.DEFAULT_P1_HERO)
	if not hero_progress.has(hid):
		hero_progress[hid] = SaveRepo.default_hero_progress(hid)
	return hero_progress[hid]


func get_skill_def(hid: String, sid: String) -> Dictionary:
	if not HERO_CATALOG.has(hid):
		return {}
	var hero_def: Dictionary = HERO_CATALOG[hid]
	var skill_list: Array = hero_def["skills"]
	for sk: Dictionary in skill_list:
		if String(sk["id"]) == sid:
			return sk
	return {}


func get_skill_lv(hid: String, sid: String) -> int:
	var prog: Dictionary = get_hero_progress(hid)
	var skills_map: Dictionary = prog["skills"]
	return int(skills_map.get(sid, 0))


func get_skill_value(hid: String, sid: String, fallback: float = 0.0) -> float:
	var lv: int = get_skill_lv(hid, sid)
	if lv <= 0:
		return fallback
	var sk: Dictionary = get_skill_def(hid, sid)
	if sk.is_empty():
		return fallback
	var vals: Array = sk.get("values", [])
	var idx: int = clampi(lv - 1, 0, vals.size() - 1)
	if idx < 0 or vals.is_empty():
		return fallback
	return float(vals[idx])


func upgrade_skill(hid: String, sid: String) -> bool:
	if not HERO_CATALOG.has(hid):
		return false
	var sk: Dictionary = get_skill_def(hid, sid)
	if sk.is_empty():
		return false
	var prog: Dictionary = get_hero_progress(hid)
	var pts: int = int(prog["points"])
	if pts <= 0:
		return false
	var skills_map: Dictionary = prog["skills"]
	var cur_lv: int = int(skills_map.get(sid, 0))
	var max_lv: int = int(sk.get("max_lv", 3))
	if cur_lv >= max_lv:
		return false
	skills_map[sid] = cur_lv + 1
	prog["points"] = pts - 1
	prog["skills"] = skills_map
	hero_progress[hid] = prog
	save_hero_progress()
	return true


func reset_skills(hid: String) -> void:
	if not HERO_CATALOG.has(hid):
		return
	var prog: Dictionary = get_hero_progress(hid)
	var lv: int = clampi(int(prog["level"]), 1, MAX_HERO_LEVEL)
	var skills_map: Dictionary = {}
	var hero_def: Dictionary = HERO_CATALOG[hid]
	var skill_list: Array = hero_def["skills"]
	for sk: Dictionary in skill_list:
		skills_map[String(sk["id"])] = 0
	prog["skills"] = skills_map
	prog["points"] = HERO_STARTER_POINTS + (lv - 1) * HERO_POINTS_PER_LEVEL
	hero_progress[hid] = prog
	save_hero_progress()


func grant_hero_xp(hid: String, amt: int) -> Dictionary:
	var prog: Dictionary = get_hero_progress(hid)
	var old_lv: int = int(prog["level"])
	var cur_lv: int = old_lv
	var cur_xp: int = int(prog["xp"])
	var cur_pts: int = int(prog["points"])
	var gain: int = maxi(0, amt)
	var pts_gained: int = 0

	if cur_lv < MAX_HERO_LEVEL and gain > 0:
		cur_xp += gain
		while cur_lv < MAX_HERO_LEVEL:
			var req: int = xp_required(cur_lv)
			if req <= 0 or cur_xp < req:
				break
			cur_xp -= req
			cur_lv += 1
			cur_pts += HERO_POINTS_PER_LEVEL
			pts_gained += HERO_POINTS_PER_LEVEL
		if cur_lv >= MAX_HERO_LEVEL:
			cur_lv = MAX_HERO_LEVEL
			cur_xp = 0

	prog["level"] = cur_lv
	prog["xp"] = cur_xp
	prog["points"] = cur_pts
	hero_progress[hid] = prog
	save_hero_progress()

	return {
		"hero_id": hid,
		"xp_gained": gain,
		"old_level": old_lv,
		"new_level": cur_lv,
		"leveled_up": cur_lv > old_lv,
		"levels_gained": cur_lv - old_lv,
		"points_gained": pts_gained,
		"xp": cur_xp,
		"xp_next": xp_required(cur_lv),
	}


func load_hero_progress() -> void:
	hero_progress = SaveRepo.load_hero_progress(HERO_SAVE_PATH)


func save_hero_progress() -> void:
	SaveRepo.save_hero_progress(hero_progress, HERO_SAVE_PATH)


# === STAGE STARS PERSISTENCE ===
func get_best_stars(stage_id: int) -> int:
	var key: String = str(stage_id)
	if best_stars.has(key):
		return clampi(int(best_stars[key]), 0, Constants.MAX_STARS_PER_STAGE)
	if best_stars.has(stage_id):
		return clampi(int(best_stars[stage_id]), 0, Constants.MAX_STARS_PER_STAGE)
	return 0


func save_best_stars(stage_id: int, stars: int) -> void:
	var clamped: int = clampi(stars, 0, Constants.MAX_STARS_PER_STAGE)
	var prev: int = get_best_stars(stage_id)
	var key: String = str(stage_id)
	best_stars[key] = maxi(prev, clamped)
	SaveRepo.save_stage_stars(best_stars, STARS_SAVE_PATH)


func get_total_stars() -> int:
	var total: int = 0
	for sid_raw: Variant in STAGE_IDS:
		total += get_best_stars(int(sid_raw))
	return total


func load_best_stars() -> void:
	best_stars = SaveRepo.load_stage_stars(STARS_SAVE_PATH)


# === CATALOG & STAGE LOOKUP HELPERS ===
func get_hero(hid: String) -> Dictionary:
	return HERO_CATALOG.get(hid, HERO_CATALOG[Constants.DEFAULT_P1_HERO])


func get_critter(cid: String) -> Dictionary:
	return CRITTER_CATALOG.get(cid, CRITTER_CATALOG["frog"])


func get_tower_branches(cid: String) -> Array:
	var meta: Dictionary = get_critter(cid)
	var b_v: Variant = meta.get("branches", [])
	return b_v as Array if b_v is Array else []


func get_tower_branch_def(cid: String, branch_id: String) -> Dictionary:
	if branch_id == "":
		return {}
	for b_v: Variant in get_tower_branches(cid):
		var b: Dictionary = b_v as Dictionary
		if String(b.get("id", "")) == branch_id:
			return b
	return {}


func get_tower_skill_def(cid: String, branch_id: String, skill_id: String) -> Dictionary:
	var b: Dictionary = get_tower_branch_def(cid, branch_id)
	if b.is_empty():
		return {}
	for sk_v: Variant in b.get("skills", []):
		var sk: Dictionary = sk_v as Dictionary
		if String(sk.get("id", "")) == skill_id:
			return sk
	return {}


func get_enemy(eid: String) -> Dictionary:
	return ENEMY_SPECS.get(eid, ENEMY_SPECS["grunt"])


func get_stage(stage_id: int) -> Dictionary:
	return STAGES.get(stage_id, STAGES[Constants.DEFAULT_STAGE_ID])


func is_point_on_island(stage_id: int, pos: Vector3) -> bool:
	var stage: Dictionary = get_stage(stage_id)
	var islands: Array = stage["islands"]
	for isl: Dictionary in islands:
		if (
			pos.x >= float(isl["min_x"])
			and pos.x <= float(isl["max_x"])
			and pos.z >= float(isl["min_z"])
			and pos.z <= float(isl["max_z"])
		):
			return true
	return false


func is_point_in_chasm(stage_id: int, pos: Vector3) -> bool:
	var stage: Dictionary = get_stage(stage_id)
	var chasms: Array = stage["chasm_zones"]
	for ch: Dictionary in chasms:
		if (
			pos.x >= float(ch["min_x"])
			and pos.x <= float(ch["max_x"])
			and pos.z >= float(ch["min_z"])
			and pos.z <= float(ch["max_z"])
		):
			return true
	return false


func is_point_on_ice(stage_id: int, pos: Vector3) -> bool:
	var stage: Dictionary = get_stage(stage_id)
	var iz: Variant = stage.get("ice_zone")
	if iz == null or not (iz is Dictionary):
		return false
	var ice_dict: Dictionary = iz
	return (
		pos.x >= float(ice_dict["min_x"])
		and pos.x <= float(ice_dict["max_x"])
		and pos.z >= float(ice_dict["min_z"])
		and pos.z <= float(ice_dict["max_z"])
	)
