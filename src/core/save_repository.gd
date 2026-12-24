class_name SaveRepository
extends RefCounted
## Local JSON persistence repository for hero progression and stage star records.

# === DEPENDENCIES ===
const Constants = preload("res://src/core/constants.gd")
const HeroCatalogRef = preload("res://src/data/hero_catalog.gd")


# === JSON FILE IO ===
static func read_json_dict(path: String) -> Dictionary:
	if not FileAccess.file_exists(path):
		return {}
	var file: FileAccess = FileAccess.open(path, FileAccess.READ)
	if file == null:
		return {}
	var text: String = file.get_as_text()
	file.close()
	if text.strip_edges().is_empty():
		return {}
	var json: JSON = JSON.new()
	var err: Error = json.parse(text)
	if err != OK:
		return {}
	if json.data is Dictionary:
		return json.data
	return {}


static func write_json_dict(path: String, data: Dictionary) -> void:
	var file: FileAccess = FileAccess.open(path, FileAccess.WRITE)
	if file == null:
		return
	file.store_string(JSON.stringify(data, "\t"))
	file.close()


# === HERO PROGRESS SANITIZATION ===
static func default_hero_progress(hid: String) -> Dictionary:
	var skills_map: Dictionary = {}
	if HeroCatalogRef.HEROES.has(hid):
		var hero_def: Dictionary = HeroCatalogRef.HEROES[hid]
		var skill_list: Array = hero_def["skills"]
		for sk: Dictionary in skill_list:
			var sid: String = String(sk["id"])
			skills_map[sid] = 0
	return {
		"level": 1,
		"xp": 0,
		"points": Constants.HERO_STARTER_POINTS,
		"skills": skills_map,
	}


static func sanitize_hero_progress(hid: String, raw: Dictionary) -> Dictionary:
	var base: Dictionary = default_hero_progress(hid)
	var lv: int = clampi(int(raw.get("level", 1)), 1, Constants.MAX_HERO_LEVEL)
	var xp_val: int = maxi(0, int(raw.get("xp", 0)))
	var total_budget: int = Constants.HERO_STARTER_POINTS + (lv - 1) * Constants.HERO_POINTS_PER_LEVEL

	var raw_skills: Dictionary = {}
	if raw.get("skills") is Dictionary:
		raw_skills = raw["skills"]

	var clean_skills: Dictionary = base["skills"]
	var spent: int = 0
	if HeroCatalogRef.HEROES.has(hid):
		var hero_def: Dictionary = HeroCatalogRef.HEROES[hid]
		var skill_list: Array = hero_def["skills"]
		for sk: Dictionary in skill_list:
			var sid: String = String(sk["id"])
			var max_lv: int = int(sk.get("max_lv", 3))
			var s_lv: int = clampi(int(raw_skills.get(sid, 0)), 0, max_lv)
			if spent + s_lv > total_budget:
				s_lv = maxi(0, total_budget - spent)
			clean_skills[sid] = s_lv
			spent += s_lv

	return {
		"level": lv,
		"xp": xp_val if lv < Constants.MAX_HERO_LEVEL else 0,
		"points": maxi(0, total_budget - spent),
		"skills": clean_skills,
	}


static func load_hero_progress(path: String = Constants.HERO_SAVE_PATH) -> Dictionary:
	var result: Dictionary = {}
	var parsed: Dictionary = read_json_dict(path)
	for hid_raw: Variant in Constants.HERO_IDS:
		var hid: String = String(hid_raw)
		if parsed.has(hid) and parsed[hid] is Dictionary:
			result[hid] = sanitize_hero_progress(hid, parsed[hid])
		else:
			result[hid] = default_hero_progress(hid)
	return result


static func save_hero_progress(progress: Dictionary, path: String = Constants.HERO_SAVE_PATH) -> void:
	write_json_dict(path, progress)


# === STAGE STARS PERSISTENCE ===
static func load_stage_stars(path: String = Constants.STARS_SAVE_PATH) -> Dictionary:
	var result: Dictionary = {}
	var parsed: Dictionary = read_json_dict(path)
	for sid_raw: Variant in Constants.STAGE_IDS:
		var key: String = str(int(sid_raw))
		result[key] = clampi(int(parsed.get(key, 0)), 0, Constants.MAX_STARS_PER_STAGE)
	return result


static func save_stage_stars(stars: Dictionary, path: String = Constants.STARS_SAVE_PATH) -> void:
	write_json_dict(path, stars)
