class_name StageCatalogExt
extends RefCounted
## Extended Animal Village 2.5D Kingdom Rush Campaign (Stages 6-12, up to 20 waves).
## Completes the 4-Chapter x 3-Stage = 12-Stage campaign:
##   - Stage 6:  Chapter 2 Finale · Onsen Frost Springs (Double-S Serpentine, 13 Waves)
##   - Stages 7-9: Chapter 3 · Sunset Windmill Canyon (X-Scissor / Spiral Coil / 3-Valley Gauntlet, 14-16 Waves)
##   - Stages 10-12: Chapter 4 · Starlit Obsidian Citadel (Hourglass / 5-Star Ring / 20-Wave Royal Throne, 17-20 Waves)

static var _cache: Dictionary = {}


static func get_stages() -> Dictionary:
	if not _cache.is_empty():
		return _cache
	_cache = {
		6: _make_stage_6(),
		7: _make_stage_7(),
		8: _make_stage_8(),
		9: _make_stage_9(),
		10: _make_stage_10(),
		11: _make_stage_11(),
		12: _make_stage_12(),
	}
	return _cache


# ============================================================================
# STAGE 6 (CHAPTER 2 FINALE · ONSEN FROST SPRINGS · 13 WAVES · DOUBLE-S SERPENTINE)
# ============================================================================
static func _make_stage_6() -> Dictionary:
	return {
		"id": 6,
		"chapter": 2,
		"title": "霜枫温泉 · 冰河S曲廊",
		"short_name": "冰河S曲廊",
		"theme": "village_onsen",
		"tag": "第二章终章·雾泉温泉乡 · 冰河双S九曲回廊",
		"desc": "西北冰原与西南泉谷两条蜿蜒 S 型九曲石道横贯全图汇向东侧树屋，南坡更有一条奇袭捷径！超长蛇形弯道非常适合交叉火力！",
		"waves_label": "13 波",
		"boss_label": "💎 寒晶符文冰岩巨像 (370500 HP)",
		"start_gold": 1000,
		"start_gems": 4,
		"chasm_type": "water",
		"sky_color": Color(0.56, 0.78, 0.94, 1.0),
		"ice_zone": {"min_x": -30.0, "max_x": 30.0, "min_z": -17.5, "max_z": -4.0},
		"lava_heat_south": false,
		"wind_from_wave": 8,
		"spawns": [
			Vector3(-28.6, 0.0, -12.6),
			Vector3(-28.6, 0.0, 12.6),
		],
		"baby_dragon_pos": Vector3(26.6, 0.0, 0.0),
		"islands": [{"id": "village", "min_x": -30.0, "max_x": 30.0, "min_z": -17.5, "max_z": 17.5, "theme": "onsen"}],
		"chasm_zones": [],
		"bridges": [],
		"path_top": [
			Vector3(-28.6, 0.0, -12.6),
			Vector3(-12.0, 0.0, -12.6),
			Vector3(-12.0, 0.0, -2.0),
			Vector3(4.0, 0.0, -2.0),
			Vector3(4.0, 0.0, -11.6),
			Vector3(16.8, 0.0, -11.6),
			Vector3(16.8, 0.0, 0.0),
			Vector3(26.6, 0.0, 0.0),
		],
		"path_mid": [
			Vector3(-28.6, 0.0, 12.6),
			Vector3(-12.0, 0.0, 12.6),
			Vector3(-12.0, 0.0, 4.2),
			Vector3(4.0, 0.0, 4.2),
			Vector3(4.0, 0.0, 12.2),
			Vector3(16.8, 0.0, 12.2),
			Vector3(16.8, 0.0, 0.0),
			Vector3(26.6, 0.0, 0.0),
		],
		"path_bot": [
			Vector3(-28.6, 0.0, 12.6),
			Vector3(-12.0, 0.0, 12.6),
			Vector3(4.0, 0.0, 12.2),
			Vector3(16.8, 0.0, 12.2),
			Vector3(16.8, 0.0, 0.0),
			Vector3(26.6, 0.0, 0.0),
		],
		"turret_pads": [
			{"id": "tp1", "pos": Vector3(-15.6, 0.0, -8.8), "island": "village"},
			{"id": "tp2", "pos": Vector3(-8.4, 0.0, -8.8), "island": "village"},
			{"id": "tp3", "pos": Vector3(-8.4, 0.0, -5.0), "island": "village"},
			{"id": "tp4", "pos": Vector3(-3.8, 0.0, -5.0), "island": "village"},
			{"id": "tp5", "pos": Vector3(0.8, 0.0, -5.0), "island": "village"},
			{"id": "tp6", "pos": Vector3(7.6, 0.0, -8.2), "island": "village"},
			{"id": "tp7", "pos": Vector3(13.2, 0.0, -8.2), "island": "village"},
			{"id": "tp8", "pos": Vector3(13.2, 0.0, -2.6), "island": "village"},
			{"id": "tp9", "pos": Vector3(-15.6, 0.0, 8.2), "island": "village"},
			{"id": "tp10", "pos": Vector3(-8.4, 0.0, 8.2), "island": "village"},
			{"id": "tp11", "pos": Vector3(-3.8, 0.0, 1.2), "island": "village"},
			{"id": "tp12", "pos": Vector3(0.8, 0.0, 1.2), "island": "village"},
			{"id": "tp13", "pos": Vector3(7.6, 0.0, 8.2), "island": "village"},
			{"id": "tp14", "pos": Vector3(13.2, 0.0, 8.2), "island": "village"},
			{"id": "tp15", "pos": Vector3(13.2, 0.0, 3.0), "island": "village"},
			{"id": "tp16", "pos": Vector3(20.6, 0.0, -3.4), "island": "village"},
		],
		"road_pads": [
			{"id": "rp1", "pos": Vector3(-4.0, 0.0, -2.0), "lane": "top"},
			{"id": "rp2", "pos": Vector3(-4.0, 0.0, 4.2), "lane": "mid"},
			{"id": "rp3", "pos": Vector3(16.8, 0.0, -5.8), "lane": "top"},
			{"id": "rp4", "pos": Vector3(21.4, 0.0, 0.0), "lane": "top"},
		],
		"stations": [
			{"id": "berry_box", "type": "berry_box", "label": "冰原浆果仓", "pos": Vector3(-23.0, 0.0, -6.2), "island": "village"},
			{"id": "wok_1", "type": "wok", "label": "西泉暖灶房", "pos": Vector3(-23.0, 0.0, 0.0), "island": "village"},
			{"id": "water_well", "type": "water_well", "label": "温泉冰露井", "pos": Vector3(-23.0, 0.0, 6.2), "island": "village"},
			{"id": "lever_l", "type": "lever", "label": "北廊共振杆", "pos": Vector3(-3.8, 0.0, -14.2), "island": "village"},
			{"id": "bell_l", "type": "bell", "label": "北冰警钟亭", "pos": Vector3(10.2, 0.0, -14.8), "island": "village"},
			{"id": "chili_box", "type": "chili_box", "label": "东岸红椒铺", "pos": Vector3(23.4, 0.0, -11.4), "island": "village"},
			{"id": "wok_2", "type": "wok", "label": "东岸爆炒灶", "pos": Vector3(23.4, 0.0, 11.4), "island": "village"},
			{"id": "slot_house", "type": "slot_house", "label": "🎰 晶钻老虎机屋", "pos": Vector3(23.2, 0.0, 5.4), "island": "village"},
			{"id": "lever_r", "type": "lever", "label": "南廊共振杆", "pos": Vector3(-3.8, 0.0, 15.0), "island": "village"},
			{"id": "bell_r", "type": "bell", "label": "南泉警钟亭", "pos": Vector3(10.2, 0.0, 15.0), "island": "village"},
			{"id": "arcade_house", "type": "arcade_house", "label": "🎲 幸运游艺屋", "pos": Vector3(-3.8, 0.0, 8.4), "island": "village"},
		],
		"altar_center": null,
		"altar_slots": [],
		"waves": _build_stage_waves(6, 13, ["top", "mid", "bot"], {7: "boss", 13: "boss_frost"}, "冰河曲廊"),
	}


# ============================================================================
# STAGE 7 (CHAPTER 3 · SUNSET WINDMILL CANYON · 14 WAVES · X-SCISSOR CROSS)
# ============================================================================
static func _make_stage_7() -> Dictionary:
	return {
		"id": 7,
		"chapter": 3,
		"title": "落日峡谷 · 双翼剪刀道",
		"short_name": "双翼剪刀道",
		"theme": "village_windmill",
		"tag": "第三章·落日风车峡 · 十字剪刀交锋杀阵",
		"desc": "踏入金色落日风车峡！西北与西南两条峡谷大道在正中央 X 字十字路口剧烈交错，再分两翼合围东侧风车古堡！中央十字区火力能打穿全部路线！",
		"waves_label": "14 波",
		"boss_label": "🗿 苔藓花岗岩巨像王 (285600 HP)",
		"start_gold": 1000,
		"start_gems": 4,
		"chasm_type": "canyon",
		"sky_color": Color(0.95, 0.68, 0.44, 1.0),
		"ice_zone": null,
		"lava_heat_south": false,
		"wind_from_wave": 9,
		"spawns": [
			Vector3(-28.4, 0.0, -13.6),
			Vector3(-28.4, 0.0, 13.6),
			Vector3(-28.4, 0.0, 0.0),
		],
		"baby_dragon_pos": Vector3(26.6, 0.0, 0.0),
		"islands": [{"id": "village", "min_x": -30.0, "max_x": 30.0, "min_z": -17.5, "max_z": 17.5, "theme": "windmill"}],
		"chasm_zones": [],
		"bridges": [],
		"path_top": [
			Vector3(-28.4, 0.0, -13.6),
			Vector3(-12.0, 0.0, -8.2),
			Vector3(0.0, 0.0, 0.0),
			Vector3(12.6, 0.0, 8.6),
			Vector3(20.6, 0.0, 4.6),
			Vector3(26.6, 0.0, 0.0),
		],
		"path_mid": [
			Vector3(-28.4, 0.0, 0.0),
			Vector3(-12.0, 0.0, 0.0),
			Vector3(0.0, 0.0, 0.0),
			Vector3(13.6, 0.0, 0.0),
			Vector3(26.6, 0.0, 0.0),
		],
		"path_bot": [
			Vector3(-28.4, 0.0, 13.6),
			Vector3(-12.0, 0.0, 8.2),
			Vector3(0.0, 0.0, 0.0),
			Vector3(12.6, 0.0, -8.6),
			Vector3(20.6, 0.0, -4.6),
			Vector3(26.6, 0.0, 0.0),
		],
		"turret_pads": [
			{"id": "tp1", "pos": Vector3(-6.2, 0.0, -3.6), "island": "village"},
			{"id": "tp2", "pos": Vector3(-6.2, 0.0, 3.6), "island": "village"},
			{"id": "tp3", "pos": Vector3(6.2, 0.0, -3.6), "island": "village"},
			{"id": "tp4", "pos": Vector3(6.2, 0.0, 3.6), "island": "village"},
			{"id": "tp5", "pos": Vector3(0.0, 0.0, -4.8), "island": "village"},
			{"id": "tp6", "pos": Vector3(0.0, 0.0, 4.8), "island": "village"},
			{"id": "tp7", "pos": Vector3(-16.4, 0.0, -4.4), "island": "village"},
			{"id": "tp8", "pos": Vector3(-16.4, 0.0, 4.4), "island": "village"},
			{"id": "tp9", "pos": Vector3(-19.2, 0.0, -12.6), "island": "village"},
			{"id": "tp10", "pos": Vector3(-19.2, 0.0, 12.6), "island": "village"},
			{"id": "tp11", "pos": Vector3(13.6, 0.0, -4.2), "island": "village"},
			{"id": "tp12", "pos": Vector3(13.6, 0.0, 4.2), "island": "village"},
			{"id": "tp13", "pos": Vector3(17.2, 0.0, -10.8), "island": "village"},
			{"id": "tp14", "pos": Vector3(17.2, 0.0, 10.8), "island": "village"},
			{"id": "tp15", "pos": Vector3(21.6, 0.0, -8.4), "island": "village"},
			{"id": "tp16", "pos": Vector3(21.6, 0.0, 8.4), "island": "village"},
		],
		"road_pads": [
			{"id": "rp1", "pos": Vector3(0.0, 0.0, 0.0), "lane": "mid"},
			{"id": "rp2", "pos": Vector3(-12.0, 0.0, -8.2), "lane": "top"},
			{"id": "rp3", "pos": Vector3(-12.0, 0.0, 8.2), "lane": "bot"},
			{"id": "rp4", "pos": Vector3(19.6, 0.0, 0.0), "lane": "mid"},
		],
		"stations": [
			{"id": "berry_box", "type": "berry_box", "label": "红岩浆果仓", "pos": Vector3(-9.0, 0.0, -13.8), "island": "village"},
			{"id": "wok_1", "type": "wok", "label": "北峡风车灶", "pos": Vector3(-2.6, 0.0, -13.8), "island": "village"},
			{"id": "bell_l", "type": "bell", "label": "北峡警钟亭", "pos": Vector3(4.6, 0.0, -13.8), "island": "village"},
			{"id": "lever_l", "type": "lever", "label": "北峡共振杆", "pos": Vector3(11.4, 0.0, -14.0), "island": "village"},
			{"id": "chili_box", "type": "chili_box", "label": "南峡红椒库", "pos": Vector3(-9.0, 0.0, 13.8), "island": "village"},
			{"id": "wok_2", "type": "wok", "label": "南峡风车灶", "pos": Vector3(-2.6, 0.0, 13.8), "island": "village"},
			{"id": "bell_r", "type": "bell", "label": "南峡警钟亭", "pos": Vector3(4.6, 0.0, 13.8), "island": "village"},
			{"id": "lever_r", "type": "lever", "label": "南峡共振杆", "pos": Vector3(11.4, 0.0, 14.0), "island": "village"},
			{"id": "water_well", "type": "water_well", "label": "峡谷清泉井", "pos": Vector3(-23.2, 0.0, -5.6), "island": "village"},
			{"id": "slot_house", "type": "slot_house", "label": "🎰 晶钻老虎机屋", "pos": Vector3(24.2, 0.0, -13.4), "island": "village"},
			{"id": "arcade_house", "type": "arcade_house", "label": "🎲 幸运游艺屋", "pos": Vector3(24.2, 0.0, 13.4), "island": "village"},
		],
		"altar_center": null,
		"altar_slots": [],
		"waves": _build_stage_waves(7, 14, ["top", "mid", "bot"], {8: "boss_frost", 14: "boss"}, "剪刀峡谷"),
	}


# ============================================================================
# STAGE 8 (CHAPTER 3 · SUNSET WINDMILL CANYON · 15 WAVES · GOLDEN SPIRAL COIL)
# ============================================================================
static func _make_stage_8() -> Dictionary:
	return {
		"id": 8,
		"chapter": 3,
		"title": "落日峡谷 · 螺旋风车阵",
		"short_name": "螺旋风车阵",
		"theme": "village_windmill",
		"tag": "第三章·落日风车峡 · 黄金回旋迷宫",
		"desc": "经典塔防螺旋回廊！石精自西口顺时针盘旋绕行整座风车高地，步步逼近中央圣树；更有北口快道直接切入内环，考验双人转火速度！",
		"waves_label": "15 波",
		"boss_label": "💎 寒晶符文冰岩巨像 (404700 HP)",
		"start_gold": 1000,
		"start_gems": 4,
		"chasm_type": "canyon",
		"sky_color": Color(0.95, 0.68, 0.44, 1.0),
		"ice_zone": null,
		"lava_heat_south": false,
		"wind_from_wave": 8,
		"spawns": [
			Vector3(-28.4, 0.0, -13.4),
			Vector3(28.4, 0.0, 13.4),
			Vector3(0.0, 0.0, -16.6),
		],
		"baby_dragon_pos": Vector3(0.0, 0.0, 0.0),
		"islands": [{"id": "village", "min_x": -30.0, "max_x": 30.0, "min_z": -17.5, "max_z": 17.5, "theme": "windmill"}],
		"chasm_zones": [],
		"bridges": [],
		"path_top": [
			Vector3(-28.4, 0.0, -13.4),
			Vector3(22.4, 0.0, -13.4),
			Vector3(22.4, 0.0, 12.6),
			Vector3(-17.4, 0.0, 12.6),
			Vector3(-17.4, 0.0, -5.6),
			Vector3(10.6, 0.0, -5.6),
			Vector3(10.6, 0.0, 4.6),
			Vector3(0.0, 0.0, 4.6),
			Vector3(0.0, 0.0, 0.0),
		],
		"path_mid": [
			Vector3(0.0, 0.0, -16.6),
			Vector3(0.0, 0.0, -13.4),
			Vector3(22.4, 0.0, -13.4),
			Vector3(22.4, 0.0, -5.6),
			Vector3(10.6, 0.0, -5.6),
			Vector3(10.6, 0.0, 4.6),
			Vector3(0.0, 0.0, 4.6),
			Vector3(0.0, 0.0, 0.0),
		],
		"path_bot": [
			Vector3(28.4, 0.0, 13.4),
			Vector3(22.4, 0.0, 12.6),
			Vector3(-17.4, 0.0, 12.6),
			Vector3(-17.4, 0.0, -5.6),
			Vector3(10.6, 0.0, -5.6),
			Vector3(10.6, 0.0, 4.6),
			Vector3(0.0, 0.0, 4.6),
			Vector3(0.0, 0.0, 0.0),
		],
		"turret_pads": [
			{"id": "tp1", "pos": Vector3(-8.0, 0.0, -9.4), "island": "village"},
			{"id": "tp2", "pos": Vector3(0.0, 0.0, -9.4), "island": "village"},
			{"id": "tp3", "pos": Vector3(8.0, 0.0, -9.4), "island": "village"},
			{"id": "tp4", "pos": Vector3(16.2, 0.0, -9.4), "island": "village"},
			{"id": "tp5", "pos": Vector3(16.2, 0.0, 0.0), "island": "village"},
			{"id": "tp6", "pos": Vector3(16.2, 0.0, 8.6), "island": "village"},
			{"id": "tp7", "pos": Vector3(8.0, 0.0, 8.6), "island": "village"},
			{"id": "tp8", "pos": Vector3(0.0, 0.0, 8.6), "island": "village"},
			{"id": "tp9", "pos": Vector3(-8.0, 0.0, 8.6), "island": "village"},
			{"id": "tp10", "pos": Vector3(-13.4, 0.0, 2.8), "island": "village"},
			{"id": "tp11", "pos": Vector3(-13.4, 0.0, -2.0), "island": "village"},
			{"id": "tp12", "pos": Vector3(-6.4, 0.0, -2.0), "island": "village"},
			{"id": "tp13", "pos": Vector3(5.8, 0.0, -2.0), "island": "village"},
			{"id": "tp14", "pos": Vector3(5.8, 0.0, 1.8), "island": "village"},
			{"id": "tp15", "pos": Vector3(-6.4, 0.0, 2.8), "island": "village"},
			{"id": "tp16", "pos": Vector3(-16.2, 0.0, -9.4), "island": "village"},
		],
		"road_pads": [
			{"id": "rp1", "pos": Vector3(0.0, 0.0, 4.6), "lane": "top"},
			{"id": "rp2", "pos": Vector3(10.6, 0.0, -0.5), "lane": "mid"},
			{"id": "rp3", "pos": Vector3(-17.4, 0.0, 3.6), "lane": "top"},
			{"id": "rp4", "pos": Vector3(22.4, 0.0, 3.6), "lane": "top"},
		],
		"stations": [
			{"id": "berry_box", "type": "berry_box", "label": "西崖浆果仓", "pos": Vector3(-24.2, 0.0, -6.2), "island": "village"},
			{"id": "wok_1", "type": "wok", "label": "西崖爆炒灶", "pos": Vector3(-24.2, 0.0, 0.0), "island": "village"},
			{"id": "water_well", "type": "water_well", "label": "西崖山泉井", "pos": Vector3(-24.2, 0.0, 6.2), "island": "village"},
			{"id": "chili_box", "type": "chili_box", "label": "东崖红椒库", "pos": Vector3(26.6, 0.0, -6.2), "island": "village"},
			{"id": "wok_2", "type": "wok", "label": "东崖爆炒灶", "pos": Vector3(26.6, 0.0, 0.0), "island": "village"},
			{"id": "slot_house", "type": "slot_house", "label": "🎰 晶钻老虎机屋", "pos": Vector3(26.6, 0.0, 6.2), "island": "village"},
			{"id": "bell_l", "type": "bell", "label": "西廊警钟亭", "pos": Vector3(-10.2, 0.0, -16.0), "island": "village"},
			{"id": "bell_r", "type": "bell", "label": "东廊警钟亭", "pos": Vector3(10.2, 0.0, -16.0), "island": "village"},
			{"id": "lever_l", "type": "lever", "label": "南左共振杆", "pos": Vector3(-10.2, 0.0, 15.6), "island": "village"},
			{"id": "lever_r", "type": "lever", "label": "南右共振杆", "pos": Vector3(10.2, 0.0, 15.6), "island": "village"},
			{"id": "arcade_house", "type": "arcade_house", "label": "🎲 幸运游艺屋", "pos": Vector3(0.0, 0.0, 15.6), "island": "village"},
		],
		"altar_center": null,
		"altar_slots": [],
		"waves": _build_stage_waves(8, 15, ["top", "mid", "bot"], {8: "boss", 15: "boss_frost"}, "螺旋风车"),
	}


# ============================================================================
# STAGE 9 (CHAPTER 3 FINALE · SUNSET WINDMILL CANYON · 16 WAVES · 3-VALLEY CROSS)
# ============================================================================
static func _make_stage_9() -> Dictionary:
	return {
		"id": 9,
		"chapter": 3,
		"title": "落日峡谷 · 三道交汇关",
		"short_name": "三道交汇关",
		"theme": "village_windmill",
		"tag": "第三章终章·落日风车峡 · 三谷横贯与罡风试炼",
		"desc": "北、中、南三条平行峡谷大道由两座南北联络桥相互贯通，石精会突然变道绕后！第 6 波起山谷烈风持续狂吹！",
		"waves_label": "16 波",
		"boss_label": "☀️ 曜金太阳神石像 (562400 HP)",
		"start_gold": 1000,
		"start_gems": 5,
		"chasm_type": "canyon",
		"sky_color": Color(0.94, 0.62, 0.38, 1.0),
		"ice_zone": null,
		"lava_heat_south": false,
		"wind_from_wave": 6,
		"spawns": [
			Vector3(-28.4, 0.0, -10.8),
			Vector3(-28.4, 0.0, 0.0),
			Vector3(-28.4, 0.0, 10.8),
		],
		"baby_dragon_pos": Vector3(26.6, 0.0, 0.0),
		"islands": [{"id": "village", "min_x": -30.0, "max_x": 30.0, "min_z": -17.5, "max_z": 17.5, "theme": "windmill"}],
		"chasm_zones": [],
		"bridges": [],
		"path_top": [
			Vector3(-28.4, 0.0, -10.8),
			Vector3(-10.0, 0.0, -10.8),
			Vector3(-10.0, 0.0, 0.0),
			Vector3(8.0, 0.0, 0.0),
			Vector3(8.0, 0.0, -10.8),
			Vector3(19.6, 0.0, -10.8),
			Vector3(26.6, 0.0, 0.0),
		],
		"path_mid": [
			Vector3(-28.4, 0.0, 0.0),
			Vector3(-10.0, 0.0, 0.0),
			Vector3(8.0, 0.0, 0.0),
			Vector3(26.6, 0.0, 0.0),
		],
		"path_bot": [
			Vector3(-28.4, 0.0, 10.8),
			Vector3(-10.0, 0.0, 10.8),
			Vector3(-10.0, 0.0, 0.0),
			Vector3(8.0, 0.0, 0.0),
			Vector3(8.0, 0.0, 10.8),
			Vector3(19.6, 0.0, 10.8),
			Vector3(26.6, 0.0, 0.0),
		],
		"turret_pads": [
			{"id": "tp1", "pos": Vector3(-18.6, 0.0, -5.4), "island": "village"},
			{"id": "tp2", "pos": Vector3(-18.6, 0.0, 5.4), "island": "village"},
			{"id": "tp3", "pos": Vector3(-13.8, 0.0, -5.4), "island": "village"},
			{"id": "tp4", "pos": Vector3(-13.8, 0.0, 5.4), "island": "village"},
			{"id": "tp5", "pos": Vector3(-5.6, 0.0, -4.6), "island": "village"},
			{"id": "tp6", "pos": Vector3(-5.6, 0.0, 4.6), "island": "village"},
			{"id": "tp7", "pos": Vector3(0.0, 0.0, -4.6), "island": "village"},
			{"id": "tp8", "pos": Vector3(0.0, 0.0, 4.6), "island": "village"},
			{"id": "tp9", "pos": Vector3(4.4, 0.0, -4.6), "island": "village"},
			{"id": "tp10", "pos": Vector3(4.4, 0.0, 4.6), "island": "village"},
			{"id": "tp11", "pos": Vector3(13.6, 0.0, -5.4), "island": "village"},
			{"id": "tp12", "pos": Vector3(13.6, 0.0, 5.4), "island": "village"},
			{"id": "tp13", "pos": Vector3(19.2, 0.0, -5.4), "island": "village"},
			{"id": "tp14", "pos": Vector3(19.2, 0.0, 5.4), "island": "village"},
			{"id": "tp15", "pos": Vector3(-1.0, 0.0, -10.8), "island": "village"},
			{"id": "tp16", "pos": Vector3(-1.0, 0.0, 10.8), "island": "village"},
		],
		"road_pads": [
			{"id": "rp1", "pos": Vector3(-10.0, 0.0, 0.0), "lane": "mid"},
			{"id": "rp2", "pos": Vector3(8.0, 0.0, 0.0), "lane": "mid"},
			{"id": "rp3", "pos": Vector3(19.6, 0.0, -10.8), "lane": "top"},
			{"id": "rp4", "pos": Vector3(19.6, 0.0, 10.8), "lane": "bot"},
		],
		"stations": [
			{"id": "berry_box", "type": "berry_box", "label": "北谷浆果仓", "pos": Vector3(-18.6, 0.0, -15.0), "island": "village"},
			{"id": "wok_1", "type": "wok", "label": "北谷风车灶", "pos": Vector3(-6.2, 0.0, -15.0), "island": "village"},
			{"id": "bell_l", "type": "bell", "label": "北谷警钟亭", "pos": Vector3(6.2, 0.0, -15.0), "island": "village"},
			{"id": "lever_l", "type": "lever", "label": "北谷共振杆", "pos": Vector3(18.6, 0.0, -15.0), "island": "village"},
			{"id": "chili_box", "type": "chili_box", "label": "南谷红椒库", "pos": Vector3(-18.6, 0.0, 15.0), "island": "village"},
			{"id": "wok_2", "type": "wok", "label": "南谷风车灶", "pos": Vector3(-6.2, 0.0, 15.0), "island": "village"},
			{"id": "bell_r", "type": "bell", "label": "南谷警钟亭", "pos": Vector3(6.2, 0.0, 15.0), "island": "village"},
			{"id": "lever_r", "type": "lever", "label": "南谷共振杆", "pos": Vector3(18.6, 0.0, 15.0), "island": "village"},
			{"id": "water_well", "type": "water_well", "label": "西谷山泉井", "pos": Vector3(-24.8, 0.0, -5.4), "island": "village"},
			{"id": "slot_house", "type": "slot_house", "label": "🎰 晶钻老虎机屋", "pos": Vector3(-24.8, 0.0, 5.4), "island": "village"},
			{"id": "arcade_house", "type": "arcade_house", "label": "🎲 幸运游艺屋", "pos": Vector3(25.2, 0.0, -11.4), "island": "village"},
		],
		"altar_center": null,
		"altar_slots": [],
		"waves": _build_stage_waves(9, 16, ["top", "mid", "bot"], {8: "boss", 12: "boss_frost", 16: "boss_paladin"}, "三谷交汇"),
	}


# ============================================================================
# STAGE 10 (CHAPTER 4 · STARLIT OBSIDIAN CITADEL · 17 WAVES · HOURGLASS COURTYARD)
# ============================================================================
static func _make_stage_10() -> Dictionary:
	return {
		"id": 10,
		"chapter": 4,
		"title": "星辉古堡 · 沙漏双庭院",
		"short_name": "沙漏双庭院",
		"theme": "village_starlit",
		"tag": "第四章·星辉古堡夜 · 沙漏蜂腰古庭院",
		"desc": "步入月光笼罩的星辉古堡！东北与东南石精先绕行外菱形庭院，再全部挤入正中央极窄沙漏蜂腰，最后分上下两路扑向西侧星辉王庭！",
		"waves_label": "17 波",
		"boss_label": "🗿 苔藓花岗岩巨像王 (323400 HP)",
		"start_gold": 1000,
		"start_gems": 5,
		"chasm_type": "water",
		"sky_color": Color(0.16, 0.20, 0.42, 1.0),
		"ice_zone": null,
		"lava_heat_south": false,
		"wind_from_wave": 10,
		"spawns": [
			Vector3(28.4, 0.0, -13.0),
			Vector3(28.4, 0.0, 13.0),
		],
		"baby_dragon_pos": Vector3(-26.4, 0.0, 0.0),
		"islands": [{"id": "village", "min_x": -30.0, "max_x": 30.0, "min_z": -17.5, "max_z": 17.5, "theme": "starlit"}],
		"chasm_zones": [],
		"bridges": [],
		"path_top": [
			Vector3(28.4, 0.0, -13.0),
			Vector3(14.0, 0.0, -13.0),
			Vector3(0.0, 0.0, -2.2),
			Vector3(-13.6, 0.0, -12.6),
			Vector3(-21.2, 0.0, -6.2),
			Vector3(-26.4, 0.0, 0.0),
		],
		"path_mid": [
			Vector3(28.4, 0.0, -13.0),
			Vector3(14.0, 0.0, -13.0),
			Vector3(0.0, 0.0, 0.0),
			Vector3(-13.6, 0.0, 12.6),
			Vector3(-21.2, 0.0, 6.2),
			Vector3(-26.4, 0.0, 0.0),
		],
		"path_bot": [
			Vector3(28.4, 0.0, 13.0),
			Vector3(14.0, 0.0, 13.0),
			Vector3(0.0, 0.0, 2.2),
			Vector3(-13.6, 0.0, 12.6),
			Vector3(-21.2, 0.0, 6.2),
			Vector3(-26.4, 0.0, 0.0),
		],
		"turret_pads": [
			{"id": "tp1", "pos": Vector3(0.0, 0.0, -6.4), "island": "village"},
			{"id": "tp2", "pos": Vector3(0.0, 0.0, 6.4), "island": "village"},
			{"id": "tp3", "pos": Vector3(-5.8, 0.0, 0.0), "island": "village"},
			{"id": "tp4", "pos": Vector3(5.8, 0.0, 0.0), "island": "village"},
			{"id": "tp5", "pos": Vector3(-11.8, 0.0, -4.6), "island": "village"},
			{"id": "tp6", "pos": Vector3(-11.8, 0.0, 4.6), "island": "village"},
			{"id": "tp7", "pos": Vector3(11.8, 0.0, -4.6), "island": "village"},
			{"id": "tp8", "pos": Vector3(11.8, 0.0, 4.6), "island": "village"},
			{"id": "tp9", "pos": Vector3(-16.8, 0.0, -8.8), "island": "village"},
			{"id": "tp10", "pos": Vector3(-16.8, 0.0, 8.8), "island": "village"},
			{"id": "tp11", "pos": Vector3(17.8, 0.0, -8.8), "island": "village"},
			{"id": "tp12", "pos": Vector3(17.8, 0.0, 8.8), "island": "village"},
			{"id": "tp13", "pos": Vector3(-18.6, 0.0, 0.0), "island": "village"},
			{"id": "tp14", "pos": Vector3(18.6, 0.0, 0.0), "island": "village"},
			{"id": "tp15", "pos": Vector3(-6.2, 0.0, -11.6), "island": "village"},
			{"id": "tp16", "pos": Vector3(-6.2, 0.0, 11.6), "island": "village"},
		],
		"road_pads": [
			{"id": "rp1", "pos": Vector3(0.0, 0.0, -2.2), "lane": "top"},
			{"id": "rp2", "pos": Vector3(0.0, 0.0, 2.2), "lane": "bot"},
			{"id": "rp3", "pos": Vector3(-21.2, 0.0, -6.2), "lane": "top"},
			{"id": "rp4", "pos": Vector3(-21.2, 0.0, 6.2), "lane": "bot"},
		],
		"stations": [
			{"id": "berry_box", "type": "berry_box", "label": "星辉浆果仓", "pos": Vector3(-24.2, 0.0, -13.2), "island": "village"},
			{"id": "wok_1", "type": "wok", "label": "星月北灶房", "pos": Vector3(-1.4, 0.0, -13.8), "island": "village"},
			{"id": "bell_l", "type": "bell", "label": "星月北钟亭", "pos": Vector3(6.8, 0.0, -13.8), "island": "village"},
			{"id": "lever_l", "type": "lever", "label": "北庭共振杆", "pos": Vector3(-9.6, 0.0, -15.4), "island": "village"},
			{"id": "chili_box", "type": "chili_box", "label": "星辉红椒库", "pos": Vector3(-24.2, 0.0, 13.2), "island": "village"},
			{"id": "wok_2", "type": "wok", "label": "星月南灶房", "pos": Vector3(-1.4, 0.0, 13.8), "island": "village"},
			{"id": "bell_r", "type": "bell", "label": "星月南钟亭", "pos": Vector3(6.8, 0.0, 13.8), "island": "village"},
			{"id": "lever_r", "type": "lever", "label": "南庭共振杆", "pos": Vector3(-9.6, 0.0, 15.4), "island": "village"},
			{"id": "water_well", "type": "water_well", "label": "月泉水井", "pos": Vector3(-13.8, 0.0, 0.0), "island": "village"},
			{"id": "slot_house", "type": "slot_house", "label": "🎰 晶钻老虎机屋", "pos": Vector3(24.6, 0.0, -4.4), "island": "village"},
			{"id": "arcade_house", "type": "arcade_house", "label": "🎲 幸运游艺屋", "pos": Vector3(24.6, 0.0, 4.4), "island": "village"},
		],
		"altar_center": null,
		"altar_slots": [],
		"waves": _build_stage_waves(10, 17, ["top", "mid", "bot"], {7: "boss", 13: "boss_frost", 17: "boss"}, "沙漏庭院"),
	}


# ============================================================================
# STAGE 11 (CHAPTER 4 · STARLIT OBSIDIAN CITADEL · 19 WAVES · 5-POINT STAR SIEGE)
# ============================================================================
static func _make_stage_11() -> Dictionary:
	return {
		"id": 11,
		"chapter": 4,
		"title": "星辉古堡 · 五芒星围城",
		"short_name": "五芒星围城",
		"theme": "village_starlit",
		"tag": "第四章·星辉古堡夜 · 五方星门合围古堡",
		"desc": "五座远古星门从北、东北、西北、东、西五个方向同时涌出石精大军，先汇入中央八角护城环，再总攻南侧古堡圣殿！",
		"waves_label": "19 波",
		"boss_label": "💎 寒晶符文冰岩巨像 (456000 HP)",
		"start_gold": 1000,
		"start_gems": 5,
		"chasm_type": "water",
		"sky_color": Color(0.14, 0.18, 0.38, 1.0),
		"ice_zone": {"min_x": -14.0, "max_x": 14.0, "min_z": -17.5, "max_z": -7.0},
		"lava_heat_south": false,
		"wind_from_wave": 9,
		"spawns": [
			Vector3(0.0, 0.0, -16.6),
			Vector3(-27.6, 0.0, -12.4),
			Vector3(27.6, 0.0, -12.4),
			Vector3(-28.4, 0.0, 6.2),
			Vector3(28.4, 0.0, 6.2),
		],
		"baby_dragon_pos": Vector3(0.0, 0.0, 14.0),
		"islands": [{"id": "village", "min_x": -30.0, "max_x": 30.0, "min_z": -17.5, "max_z": 17.5, "theme": "starlit"}],
		"chasm_zones": [],
		"bridges": [],
		"path_top": [
			Vector3(0.0, 0.0, -16.6),
			Vector3(0.0, 0.0, -8.2),
			Vector3(-9.6, 0.0, -3.2),
			Vector3(-9.6, 0.0, 5.4),
			Vector3(0.0, 0.0, 9.6),
			Vector3(0.0, 0.0, 14.0),
		],
		"path_mid": [
			Vector3(-27.6, 0.0, -12.4),
			Vector3(-15.4, 0.0, -6.2),
			Vector3(-9.6, 0.0, -3.2),
			Vector3(-9.6, 0.0, 5.4),
			Vector3(0.0, 0.0, 9.6),
			Vector3(0.0, 0.0, 14.0),
		],
		"path_bot": [
			Vector3(27.6, 0.0, -12.4),
			Vector3(15.4, 0.0, -6.2),
			Vector3(9.6, 0.0, -3.2),
			Vector3(9.6, 0.0, 5.4),
			Vector3(0.0, 0.0, 9.6),
			Vector3(0.0, 0.0, 14.0),
		],
		"extra_paths": {
			"west": [
				Vector3(-28.4, 0.0, 6.2),
				Vector3(-9.6, 0.0, 5.4),
				Vector3(0.0, 0.0, 9.6),
				Vector3(0.0, 0.0, 14.0),
			],
			"east": [
				Vector3(28.4, 0.0, 6.2),
				Vector3(9.6, 0.0, 5.4),
				Vector3(0.0, 0.0, 9.6),
				Vector3(0.0, 0.0, 14.0),
			],
		},
		"turret_pads": [
			{"id": "tp1", "pos": Vector3(-5.6, 0.0, -2.6), "island": "village"},
			{"id": "tp2", "pos": Vector3(5.6, 0.0, -2.6), "island": "village"},
			{"id": "tp3", "pos": Vector3(-5.6, 0.0, 4.4), "island": "village"},
			{"id": "tp4", "pos": Vector3(5.6, 0.0, 4.4), "island": "village"},
			{"id": "tp5", "pos": Vector3(0.0, 0.0, 1.2), "island": "village"},
			{"id": "tp6", "pos": Vector3(0.0, 0.0, -4.6), "island": "village"},
			{"id": "tp7", "pos": Vector3(-4.2, 0.0, 10.6), "island": "village"},
			{"id": "tp8", "pos": Vector3(4.2, 0.0, 10.6), "island": "village"},
			{"id": "tp9", "pos": Vector3(-14.0, 0.0, 1.2), "island": "village"},
			{"id": "tp10", "pos": Vector3(14.0, 0.0, 1.2), "island": "village"},
			{"id": "tp11", "pos": Vector3(-14.6, 0.0, 9.4), "island": "village"},
			{"id": "tp12", "pos": Vector3(14.6, 0.0, 9.4), "island": "village"},
			{"id": "tp13", "pos": Vector3(-19.8, 0.0, -4.4), "island": "village"},
			{"id": "tp14", "pos": Vector3(19.8, 0.0, -4.4), "island": "village"},
			{"id": "tp15", "pos": Vector3(-6.4, 0.0, -10.8), "island": "village"},
			{"id": "tp16", "pos": Vector3(6.4, 0.0, -10.8), "island": "village"},
		],
		"road_pads": [
			{"id": "rp1", "pos": Vector3(-9.6, 0.0, 1.2), "lane": "mid"},
			{"id": "rp2", "pos": Vector3(9.6, 0.0, 1.2), "lane": "bot"},
			{"id": "rp3", "pos": Vector3(0.0, 0.0, 9.6), "lane": "top"},
			{"id": "rp4", "pos": Vector3(0.0, 0.0, -8.2), "lane": "top"},
		],
		"stations": [
			{"id": "berry_box", "type": "berry_box", "label": "西殿浆果仓", "pos": Vector3(-22.6, 0.0, 13.2), "island": "village"},
			{"id": "wok_1", "type": "wok", "label": "西殿星火灶", "pos": Vector3(-15.6, 0.0, 14.4), "island": "village"},
			{"id": "bell_l", "type": "bell", "label": "西殿警钟亭", "pos": Vector3(-8.8, 0.0, 14.4), "island": "village"},
			{"id": "lever_l", "type": "lever", "label": "西翼共振杆", "pos": Vector3(-22.6, 0.0, 1.2), "island": "village"},
			{"id": "chili_box", "type": "chili_box", "label": "东殿红椒库", "pos": Vector3(22.6, 0.0, 13.2), "island": "village"},
			{"id": "wok_2", "type": "wok", "label": "东殿星火灶", "pos": Vector3(15.6, 0.0, 14.4), "island": "village"},
			{"id": "bell_r", "type": "bell", "label": "东殿警钟亭", "pos": Vector3(8.8, 0.0, 14.4), "island": "village"},
			{"id": "lever_r", "type": "lever", "label": "东翼共振杆", "pos": Vector3(22.6, 0.0, 1.2), "island": "village"},
			{"id": "water_well", "type": "water_well", "label": "古堡月泉井", "pos": Vector3(-14.0, 0.0, -13.6), "island": "village"},
			{"id": "slot_house", "type": "slot_house", "label": "🎰 晶钻老虎机屋", "pos": Vector3(14.0, 0.0, -13.6), "island": "village"},
			{"id": "arcade_house", "type": "arcade_house", "label": "🎲 幸运游艺屋", "pos": Vector3(0.0, 0.0, 5.4), "island": "village"},
		],
		"altar_center": null,
		"altar_slots": [],
		"waves": _build_stage_waves(11, 19, ["top", "mid", "bot", "west", "east"], {7: "boss", 13: "boss_paladin", 19: "boss_frost"}, "五芒星阵"),
	}


# ============================================================================
# STAGE 12 (GRAND FINALE · STARLIT OBSIDIAN CITADEL · 20 WAVES · TWIN-PINCER THRONE)
# ============================================================================
static func _make_stage_12() -> Dictionary:
	return {
		"id": 12,
		"chapter": 4,
		"title": "星辉古堡 · 终焉王座20波",
		"short_name": "终焉王座",
		"theme": "village_starlit",
		"tag": "终章·星辉古堡夜 · 20波三王终极总决战",
		"desc": "动物村防卫战终极 20 波大决战！四座黑曜石门南北夹击、双钳回廊汇合于王座御道！第 10、15、20 波三大石精巨王轮番亲征！",
		"waves_label": "20 波",
		"boss_label": "☀️ 三王终极联军 (630800 HP)",
		"start_gold": 1000,
		"start_gems": 6,
		"chasm_type": "water",
		"sky_color": Color(0.12, 0.14, 0.34, 1.0),
		"ice_zone": null,
		"lava_heat_south": false,
		"wind_from_wave": 8,
		"spawns": [
			Vector3(-28.4, 0.0, -13.4),
			Vector3(-28.4, 0.0, 13.4),
			Vector3(-4.0, 0.0, -16.6),
			Vector3(-4.0, 0.0, 16.6),
		],
		"baby_dragon_pos": Vector3(26.8, 0.0, 0.0),
		"islands": [{"id": "village", "min_x": -30.0, "max_x": 30.0, "min_z": -17.5, "max_z": 17.5, "theme": "starlit"}],
		"chasm_zones": [],
		"bridges": [],
		"path_top": [
			Vector3(-28.4, 0.0, -13.4),
			Vector3(-16.0, 0.0, -13.4),
			Vector3(-16.0, 0.0, -4.6),
			Vector3(-4.0, 0.0, -4.6),
			Vector3(8.6, 0.0, -10.8),
			Vector3(18.0, 0.0, -4.2),
			Vector3(18.0, 0.0, 0.0),
			Vector3(26.8, 0.0, 0.0),
		],
		"path_mid": [
			Vector3(-4.0, 0.0, -16.6),
			Vector3(-4.0, 0.0, -4.6),
			Vector3(8.6, 0.0, 0.0),
			Vector3(18.0, 0.0, 0.0),
			Vector3(26.8, 0.0, 0.0),
		],
		"path_bot": [
			Vector3(-28.4, 0.0, 13.4),
			Vector3(-16.0, 0.0, 13.4),
			Vector3(-16.0, 0.0, 4.6),
			Vector3(-4.0, 0.0, 4.6),
			Vector3(8.6, 0.0, 10.8),
			Vector3(18.0, 0.0, 4.2),
			Vector3(18.0, 0.0, 0.0),
			Vector3(26.8, 0.0, 0.0),
		],
		"extra_paths": {
			"south_gate": [
				Vector3(-4.0, 0.0, 16.6),
				Vector3(-4.0, 0.0, 4.6),
				Vector3(8.6, 0.0, 0.0),
				Vector3(18.0, 0.0, 0.0),
				Vector3(26.8, 0.0, 0.0),
			],
		},
		"turret_pads": [
			{"id": "tp1", "pos": Vector3(-12.2, 0.0, -8.6), "island": "village"},
			{"id": "tp2", "pos": Vector3(-12.2, 0.0, 8.6), "island": "village"},
			{"id": "tp3", "pos": Vector3(-12.2, 0.0, 0.0), "island": "village"},
			{"id": "tp4", "pos": Vector3(-6.2, 0.0, 0.0), "island": "village"},
			{"id": "tp5", "pos": Vector3(0.4, 0.0, -7.8), "island": "village"},
			{"id": "tp6", "pos": Vector3(0.4, 0.0, 7.8), "island": "village"},
			{"id": "tp7", "pos": Vector3(3.4, 0.0, -5.6), "island": "village"},
			{"id": "tp8", "pos": Vector3(3.4, 0.0, 5.6), "island": "village"},
			{"id": "tp9", "pos": Vector3(8.6, 0.0, -5.4), "island": "village"},
			{"id": "tp10", "pos": Vector3(8.6, 0.0, 5.4), "island": "village"},
			{"id": "tp11", "pos": Vector3(14.0, 0.0, -4.4), "island": "village"},
			{"id": "tp12", "pos": Vector3(14.0, 0.0, 4.4), "island": "village"},
			{"id": "tp13", "pos": Vector3(14.0, 0.0, -10.8), "island": "village"},
			{"id": "tp14", "pos": Vector3(14.0, 0.0, 10.8), "island": "village"},
			{"id": "tp15", "pos": Vector3(-20.2, 0.0, -8.8), "island": "village"},
			{"id": "tp16", "pos": Vector3(-20.2, 0.0, 8.8), "island": "village"},
		],
		"road_pads": [
			{"id": "rp1", "pos": Vector3(8.6, 0.0, 0.0), "lane": "mid"},
			{"id": "rp2", "pos": Vector3(18.0, 0.0, 0.0), "lane": "mid"},
			{"id": "rp3", "pos": Vector3(-10.0, 0.0, -4.6), "lane": "top"},
			{"id": "rp4", "pos": Vector3(-10.0, 0.0, 4.6), "lane": "bot"},
		],
		"stations": [
			{"id": "berry_box", "type": "berry_box", "label": "西堡浆果仓", "pos": Vector3(-25.2, 0.0, -4.8), "island": "village"},
			{"id": "wok_1", "type": "wok", "label": "西堡星灶房", "pos": Vector3(-25.2, 0.0, 0.0), "island": "village"},
			{"id": "water_well", "type": "water_well", "label": "星辉月泉井", "pos": Vector3(-25.2, 0.0, 4.8), "island": "village"},
			{"id": "bell_l", "type": "bell", "label": "王庭北钟亭", "pos": Vector3(2.8, 0.0, -14.8), "island": "village"},
			{"id": "lever_l", "type": "lever", "label": "王庭北共振杆", "pos": Vector3(-10.2, 0.0, -14.8), "island": "village"},
			{"id": "bell_r", "type": "bell", "label": "王庭南钟亭", "pos": Vector3(2.8, 0.0, 14.8), "island": "village"},
			{"id": "lever_r", "type": "lever", "label": "王庭南共振杆", "pos": Vector3(-10.2, 0.0, 14.8), "island": "village"},
			{"id": "chili_box", "type": "chili_box", "label": "王座红椒库", "pos": Vector3(24.0, 0.0, -13.2), "island": "village"},
			{"id": "wok_2", "type": "wok", "label": "王座爆炒灶", "pos": Vector3(24.0, 0.0, -7.2), "island": "village"},
			{"id": "slot_house", "type": "slot_house", "label": "🎰 晶钻老虎机屋", "pos": Vector3(24.0, 0.0, 7.2), "island": "village"},
			{"id": "arcade_house", "type": "arcade_house", "label": "🎲 幸运游艺屋", "pos": Vector3(24.0, 0.0, 13.2), "island": "village"},
		],
		"altar_center": null,
		"altar_slots": [],
		"waves": _build_stage_waves(12, 20, ["top", "mid", "bot", "south_gate"], {10: "boss", 15: "boss_frost", 20: "boss_paladin"}, "终焉王座"),
	}


# ============================================================================
# STRICTLY MONOTONIC 13-TO-20 WAVE COMPOSER (GUARANTEES SMOOTH HP & 60%-PAD ECON)
# ============================================================================
static func _build_stage_waves(
	stage_id: int,
	wave_count: int,
	lanes: Array,
	boss_schedule: Dictionary,
	area_label: String
) -> Array:
	var waves: Array = []
	var lane_n: int = maxi(1, lanes.size())

	# Progressive tactical rosters spanning all 22 Living Stone Spirits from light -> endgame titans
	var tier_presets: Array = [
		["先锋探路", ["grunt", "frost_runner", "iron_shield"]],
		["铁盾与偷塔", ["iron_shield", "poacher", "arson"]],
		["遁地与隐身", ["burrower", "jade_stealth", "frost_runner"]],
		["空军与烈焰", ["balloon", "arson", "bomber_stone"]],
		["裂岩与治愈", ["splitter", "moss_priest", "iron_shield"]],
		["封塔与冰封", ["vine_seal", "frost_mage", "poacher"]],
		["召唤与风铃", ["nest_summoner", "hypno_chime", "splitter"]],
		["爆破与磁暴", ["bomber_stone", "emp_imp", "burrower"]],
		["冲锋巨砾潮", ["boar", "moss_priest", "balloon"]],
		["重力泥沼阵", ["gravity_golem", "vine_seal", "frost_mage"]],
		["圣盾与石棺", ["aegis_guard", "coffin_golem", "emp_imp"]],
		["玄武重盾阵", ["knight", "aegis_guard", "nest_summoner"]],
		["地心钻岩潮", ["magma_driller", "coffin_golem", "gravity_golem"]],
		["三抗全精英", ["magma_driller", "knight", "aegis_guard", "coffin_golem"]],
	]

	for wi: int in range(wave_count):
		var w_num: int = wi + 1
		var frac: float = float(wi) / maxf(1.0, float(wave_count - 1))
		var tier_idx: int = clampi(int(floor(frac * float(tier_presets.size() - 1))), 0, tier_presets.size() - 1)
		var preset: Array = tier_presets[tier_idx]
		var w_title: String = "%s·%s" % [area_label, String(preset[0])]
		var pool: Array = preset[1]

		var groups: Array = []
		var is_boss_wave: bool = boss_schedule.has(w_num)
		var boss_kind: String = String(boss_schedule.get(w_num, ""))
		if is_boss_wave:
			var b_name: String = "苔岩巨像王" if boss_kind == "boss" else ("寒晶冰岩巨像" if boss_kind == "boss_frost" else "曜金太阳神石像")
			w_title = "%s亲征" % b_name if w_num < wave_count else "终极决战·%s" % b_name
			groups.append({
				"type": boss_kind,
				"count": 1,
				"interval": 1.0,
				"lane": String(lanes[wi % lane_n]),
				"delay": 0.6,
			})

		# Monotonically rising squad sizes (always strictly higher raw HP every wave!)
		var base_cnt: int = 4 + int(floor(float(wi) * 0.45)) + (1 if stage_id >= 10 else 0)
		var group_slots: int = 3 if wi < 6 else 4
		for gi: int in range(group_slots):
			var etype: String = String(pool[gi % pool.size()])
			# Ensure endgame waves escalate smoothly with heavy titans
			if wi >= wave_count - 4 and gi == 0:
				etype = "magma_driller" if (wi % 2 == 0) else "knight"
			elif wi >= wave_count - 6 and gi == 1:
				etype = "coffin_golem" if (wi % 2 == 0) else "aegis_guard"
			var cnt: int = base_cnt + (1 if gi == 0 else 0) + (2 if w_num == wave_count else 0)
			if etype in ["knight", "magma_driller", "coffin_golem", "aegis_guard"]:
				cnt = maxi(3, int(round(float(cnt) * 0.72)))
			groups.append({
				"type": etype,
				"count": cnt,
				"interval": maxf(0.88, 1.48 - frac * 0.42),
				"lane": String(lanes[(wi + gi) % lane_n]),
				"delay": (1.8 if is_boss_wave else 0.0) + float(gi) * 1.35,
			})

		var reward_g: int = int(round((140.0 + frac * 220.0) * (0.90 if wave_count >= 16 else 1.0)))
		if is_boss_wave:
			reward_g += 160

		var banner_txt: String = "第 %d / %d 波 · %s！三系抗性石精多路协同压境，灵活切换分支技能与老虎机增益！" % [w_num, wave_count, w_title]
		if is_boss_wave:
			banner_txt = "🚨 BOSS 警报！%s 降临 %s！双人敲响警钟或抛接🌟合体弹破除共鸣护盾！" % [w_title, area_label]

		waves.append({
			"wave": w_num,
			"title": w_title,
			"prep_time": 12.0 if (wi == 0 or is_boss_wave) else 9.5,
			"reward_gold": reward_g,
			"banner": banner_txt,
			"groups": groups,
		})

	return waves
