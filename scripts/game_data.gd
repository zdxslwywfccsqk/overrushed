extends Node
# OverRushed v1.0 — Central Game Data, Hero Skill Trees, Critter Catalog,
# Enemy Specs, 3 Nintendo 2.5D Stages & Local JSON Persistence.
# Configured as Autoload singleton `GameData` (no `class_name`).

const MAX_HERO_LEVEL: int = 5
const HERO_STARTER_POINTS: int = 3
const HERO_POINTS_PER_LEVEL: int = 2
const MAX_DECK: int = 4

const HERO_SAVE_PATH: String = "user://overrushed_heroes.json"
const STARS_SAVE_PATH: String = "user://overrushed_stars.json"

const HERO_IDS: Array = ["koala", "kangaroo", "rabbit", "capybara", "platypus"]
const CRITTER_IDS: Array = ["frog", "dragon", "slime", "hedgehog", "greedfrog", "turtle"]
const STAGE_IDS: Array = [1, 2, 3]

# ==============================================================================
# 1. ANIMAL HEROES (Lv.1 -> Lv.5, KR 5-Skill Tree)
# ==============================================================================
const HERO_CATALOG: Dictionary = {
	"koala": {
		"id": "koala",
		"name": "巴顿 · 瞌睡考拉",
		"short": "考拉",
		"emoji": "🐨",
		"title": "樱粉毛衣大法师",
		"role": "爆发雷法 / 慢炖辅助",
		"color": Color(0.98, 0.78, 0.85, 1.0),
		"fur_color": Color(0.62, 0.64, 0.68, 1.0),
		"sweater_color": Color(0.98, 0.78, 0.85, 1.0),
		"accent": Color(0.98, 0.86, 0.32, 1.0),
		"base_speed": 6.1,
		"carry_mult": 0.86,
		"throw_mult": 1.05,
		"sleep_interval": 16.0,
		"sleep_duration": 5.0,
		"has_pouch": false,
		"can_throw_teammate": false,
		"immune_ice": false,
		"immune_wind": false,
		"can_swim": false,
		"passive_name": "嗜睡樱花法袍",
		"passive_desc": "每 16 秒原地打盹 5 秒；穿淡樱花粉针织毛衣的大法师，呼噜声可滋养附近魔兽。",
		"coop_name": "起床气双人天雷",
		"coop_desc": "双人合作：队友拍醒或抱起熟睡的考拉，立刻降下高伤范围天雷并震晕周围敌人！",
		"skills": [
			{
				"id": "lightning",
				"name": "起床气双人天雷",
				"icon": "⚡",
				"max_lv": 3,
				"desc": "被队友拍醒/抱起时释放范围天雷，伤害提升至 110 / 165 / 230 并附带眩晕。",
				"values": [110.0, 165.0, 230.0]
			},
			{
				"id": "slowcook",
				"name": "梦游微火慢炖",
				"icon": "🍲",
				"max_lv": 3,
				"desc": "靠近炒锅时烹饪速度提升 +25% / +45% / +70%，打盹期间也会自动翻锅不糊底。",
				"values": [0.25, 0.45, 0.70]
			},
			{
				"id": "snoreheal",
				"name": "呼噜治愈光环",
				"icon": "💤",
				"max_lv": 3,
				"desc": "打盹时每秒治疗附近胖石龟与幼龙护盾 14 / 24 / 38 点并回复魔兽弹药。",
				"values": [14.0, 24.0, 38.0]
			},
			{
				"id": "caffeine",
				"name": "冰萃提神特调",
				"icon": "☕",
				"max_lv": 3,
				"desc": "醒来后获得 5 秒疾跑加速 +22% / +34% / +48%，且推迟下次犯困 3 / 5 / 7 秒。",
				"values": [0.22, 0.34, 0.48]
			},
			{
				"id": "giant_tree",
				"name": "巨树尤加利圣域",
				"icon": "🌿",
				"max_lv": 3,
				"desc": "召唤尤加利雷树，范围内所有友方魔兽射速 +18% / +30% / +45% 并周期落雷。",
				"values": [0.18, 0.30, 0.45]
			}
		]
	},
	"kangaroo": {
		"id": "kangaroo",
		"name": "杰克 · 拳击袋鼠",
		"short": "袋鼠",
		"emoji": "🦘",
		"title": "重拳跨壑投递手",
		"role": "强力搬运 / 跨谷抛投",
		"color": Color(0.84, 0.52, 0.28, 1.0),
		"fur_color": Color(0.80, 0.48, 0.24, 1.0),
		"sweater_color": Color(0.88, 0.22, 0.22, 1.0),
		"accent": Color(0.98, 0.76, 0.20, 1.0),
		"base_speed": 6.9,
		"carry_mult": 1.0,
		"throw_mult": 1.30,
		"sleep_interval": 0.0,
		"sleep_duration": 0.0,
		"has_pouch": true,
		"can_throw_teammate": true,
		"immune_ice": false,
		"immune_wind": false,
		"can_swim": false,
		"passive_name": "冠军腹袋",
		"passive_desc": "搬运任何重物零减速，腹袋可额外收纳 1 份食材或炮弹，投掷距离 +30%。",
		"coop_name": "跨壑发射队友",
		"coop_desc": "双人合作：可直接抱起队友并将其精准发射跨越断桥、岩浆或峡谷！",
		"skills": [
			{
				"id": "uppercut",
				"name": "重拳升龙破盾",
				"icon": "🥊",
				"max_lv": 3,
				"desc": "近身勾拳击退敌人并削减 Boss 合体护盾 45 / 75 / 115 点。",
				"values": [45.0, 75.0, 115.0]
			},
			{
				"id": "riverhop",
				"name": "跨河弹簧跳",
				"icon": "🌊",
				"max_lv": 3,
				"desc": "冲刺跳跃可跃过更宽沟壑，冷却缩短至 5.5 / 4.2 / 3.0 秒并震飞落点敌人。",
				"values": [5.5, 4.2, 3.0]
			},
			{
				"id": "homerun",
				"name": "全垒打飞投",
				"icon": "⚾",
				"max_lv": 3,
				"desc": "投掷食材与队友射程再 +18% / +32% / +48%，命中魔兽时额外赋予暴击充能。",
				"values": [0.18, 0.32, 0.48]
			},
			{
				"id": "warmpouch",
				"name": "保温育儿袋",
				"icon": "🔥",
				"max_lv": 3,
				"desc": "腹袋中的爆炒辣椒永久保温，取出时伤害加成 +15% / +28% / +42%。",
				"values": [0.15, 0.28, 0.42]
			},
			{
				"id": "punch_storm",
				"name": "冠军连环拳风暴",
				"icon": "💥",
				"max_lv": 3,
				"desc": "连续挥出疾风重拳，对前方扇形敌人造成 120 / 180 / 260 点连击伤害。",
				"values": [120.0, 180.0, 260.0]
			}
		]
	},
	"rabbit": {
		"id": "rabbit",
		"name": "露比 · 闪电魔术兔",
		"short": "魔术兔",
		"emoji": "🐰",
		"title": "礼帽幻术速递师",
		"role": "极速接力 / 复制双核",
		"color": Color(0.96, 0.94, 0.98, 1.0),
		"fur_color": Color(0.97, 0.95, 0.98, 1.0),
		"sweater_color": Color(0.42, 0.24, 0.72, 1.0),
		"accent": Color(0.98, 0.78, 0.22, 1.0),
		"base_speed": 7.8,
		"carry_mult": 0.90,
		"throw_mult": 1.08,
		"sleep_interval": 0.0,
		"sleep_duration": 0.0,
		"has_pouch": false,
		"can_throw_teammate": false,
		"immune_ice": false,
		"immune_wind": false,
		"can_swim": false,
		"passive_name": "礼帽变戏法",
		"passive_desc": "全场最高移速，拾取或投出食材时有概率从礼帽中变出一份完全相同的复制品。",
		"coop_name": "黄金怀表双核接力",
		"coop_desc": "双人合作：接住队友抛来的食材时触发怀表奇迹，必定生成双份「双人合体核 combo_core」！",
		"skills": [
			{
				"id": "carrots",
				"name": "胡萝卜魔术飞镖",
				"icon": "🥕",
				"max_lv": 3,
				"desc": "奔跑与投掷时向最近敌人甩出 2 / 3 / 5 枚胡萝卜飞镖，每枚 24 点穿透伤。",
				"values": [2.0, 3.0, 5.0]
			},
			{
				"id": "hurry",
				"name": "赶时间兔跳",
				"icon": "⏱️",
				"max_lv": 3,
				"desc": "冲刺冷却缩减 -20% / -35% / -50%，冲刺后 2 秒内交互装弹瞬时完成。",
				"values": [0.20, 0.35, 0.50]
			},
			{
				"id": "hattrick",
				"name": "礼帽复制戏法",
				"icon": "🎩",
				"max_lv": 3,
				"desc": "投喂魔兽或取货时有 22% / 38% / 55% 概率凭空复制一份食材留在手中。",
				"values": [0.22, 0.38, 0.55]
			},
			{
				"id": "startrail",
				"name": "星尘加速轨",
				"icon": "✨",
				"max_lv": 3,
				"desc": "奔跑留下持续 4 秒的星尘路径，队友踩上获得 +20% / +32% / +45% 移速加成。",
				"values": [0.20, 0.32, 0.45]
			},
			{
				"id": "pocketwatch",
				"name": "黄金怀表双核",
				"icon": "🕰️",
				"max_lv": 3,
				"desc": "接力接住食材必定产出双份 combo_core，且合体核伤害增幅 +20% / +38% / +60%。",
				"values": [0.20, 0.38, 0.60]
			}
		]
	},
	"capybara": {
		"id": "capybara",
		"name": "阿豚 · 情绪稳定大师",
		"short": "水豚",
		"emoji": "🦫",
		"title": "顶橘禅意稳态宗师",
		"role": "免控光环 / 团队提速",
		"color": Color(0.68, 0.52, 0.36, 1.0),
		"fur_color": Color(0.62, 0.46, 0.32, 1.0),
		"sweater_color": Color(0.32, 0.66, 0.44, 1.0),
		"accent": Color(0.98, 0.58, 0.14, 1.0),
		"base_speed": 6.3,
		"carry_mult": 0.94,
		"throw_mult": 1.0,
		"sleep_interval": 0.0,
		"sleep_duration": 0.0,
		"has_pouch": false,
		"can_throw_teammate": false,
		"immune_ice": true,
		"immune_wind": true,
		"can_swim": false,
		"passive_name": "天塌不惊",
		"passive_desc": "完全免疫冰面打滑与峡谷狂风吹飞，头顶橘子稳如泰山。",
		"coop_name": "禅意稳态光环",
		"coop_desc": "双人合作：周围队友烹饪与重炮瞄准速度大幅提升，且唤醒瞌睡考拉的速度翻倍 (2x)！",
		"skills": [
			{
				"id": "zen_tea",
				"name": "佛系功夫热茶",
				"icon": "🍵",
				"max_lv": 3,
				"desc": "在炒锅与炮台旁泡茶，降低重炮过热风险并加速烹饪 +22% / +38% / +55%。",
				"values": [0.22, 0.38, 0.55]
			},
			{
				"id": "orange_aura",
				"name": "顶橘子稳态光环",
				"icon": "🍊",
				"max_lv": 3,
				"desc": "光环半径扩至 4.5 / 6.0 / 7.8m，范围内队友与魔兽攻速 +16% / +28% / +42% 且考拉唤醒 2x。",
				"values": [0.16, 0.28, 0.42]
			},
			{
				"id": "chill_carry",
				"name": "稳如磐石搬运",
				"icon": "🪨",
				"max_lv": 3,
				"desc": "搬运或操作双人重炮时完全无视击退，并给重炮提供 +15% / +28% / +45% 额外穿甲。",
				"values": [0.15, 0.28, 0.45]
			},
			{
				"id": "hot_spring",
				"name": "柚子温泉池",
				"icon": "♨️",
				"max_lv": 3,
				"desc": "周期生成温泉领域，持续回复胖石龟 20 / 34 / 52 HP/s 并减速踏入的敌人。",
				"values": [20.0, 34.0, 52.0]
			},
			{
				"id": "nirvana",
				"name": "万法归豚禅域",
				"icon": "☸️",
				"max_lv": 3,
				"desc": "展开全场镇定波动，使所有敌人在 3 / 4.5 / 6 秒内减速 45% 且停止破坏设施。",
				"values": [3.0, 4.5, 6.0]
			}
		]
	},
	"platypus": {
		"id": "platypus",
		"name": "佩里 · 两栖特工鸭嘴兽",
		"short": "鸭嘴兽",
		"emoji": "🦆",
		"title": "礼帽水陆特工",
		"role": "两栖潜行 / 剧毒冰核",
		"color": Color(0.16, 0.68, 0.66, 1.0),
		"fur_color": Color(0.14, 0.64, 0.62, 1.0),
		"sweater_color": Color(0.36, 0.24, 0.16, 1.0),
		"accent": Color(0.96, 0.56, 0.16, 1.0),
		"base_speed": 7.1,
		"carry_mult": 0.92,
		"throw_mult": 1.15,
		"sleep_interval": 0.0,
		"sleep_duration": 0.0,
		"has_pouch": false,
		"can_throw_teammate": false,
		"immune_ice": false,
		"immune_wind": false,
		"can_swim": true,
		"passive_name": "两栖特工潜游",
		"passive_desc": "天生可直接游过水流/沟壑，无需等桥；每次上岸时手头自动拎着一桶冰水！",
		"coop_name": "剧毒冰核特工接力",
		"coop_desc": "双人合作：将上岸自带的冰水抛给队友接力，立刻蜕变为「剧毒冰核 Toxic Ice Combo Core」！",
		"skills": [
			{
				"id": "venom_dart",
				"name": "剧毒尾刺镖",
				"icon": "🧪",
				"max_lv": 3,
				"desc": "剧毒冰核与普攻附带持续毒伤 22 / 36 / 54 DPS（持续 4 秒）并削弱护甲。",
				"values": [22.0, 36.0, 54.0]
			},
			{
				"id": "aqua_dash",
				"name": "水下涡轮潜行",
				"icon": "🌊",
				"max_lv": 3,
				"desc": "涉水与跨沟壑移速提升 +25% / +45% / +70%，上岸后保留 3 秒隐身疾速。",
				"values": [0.25, 0.45, 0.70]
			},
			{
				"id": "tail_slap",
				"name": "扁尾重拍震波",
				"icon": "💥",
				"max_lv": 3,
				"desc": "冲刺收尾拍击地面造成 65 / 100 / 145 点范围伤害并击退偷菜贼与野猪。",
				"values": [65.0, 100.0, 145.0]
			},
			{
				"id": "bounty_spy",
				"name": "特工赏金情报",
				"icon": "🕶️",
				"max_lv": 3,
				"desc": "击杀中毒敌人额外掉落 +4 / +7 / +11 金币，Boss 破盾额外掉落大金币袋。",
				"values": [4.0, 7.0, 11.0]
			},
			{
				"id": "secret_barrage",
				"name": "秘密特工冰毒齐射",
				"icon": "🎯",
				"max_lv": 3,
				"desc": "向周围发射 5 / 7 / 10 枚冰毒飞弹，冻结并剧毒侵蚀路径上所有地面与空中敌人。",
				"values": [5.0, 7.0, 10.0]
			}
		]
	}
}

# ==============================================================================
# 2. 6 LIVING CRITTER TURRETS (Strict Binary Reload & Heavy 2P Co-op Turrets)
# ==============================================================================
const CRITTER_CATALOG: Dictionary = {
	"frog": {
		"id": "frog",
		"name": "机枪噗噗蛙",
		"short": "噗噗蛙",
		"emoji": "🐸",
		"heavy": false,
		"is_roadblock": false,
		"cap": 2,
		"cost": 45,
		"upgrade_costs": [65, 110],
		"range": 8.4,
		"cd": [0.42, 0.34, 0.27],
		"dmg": [22, 32, 46],
		"pierce": [0.0, 0.0, 0.48],
		"max_ammo": [18, 26, 38],
		"ammo_type": "berry",
		"can_hit_air": true,
		"color": Color(0.28, 0.78, 0.36, 1.0),
		"desc": "高频速射小能手，喂 1 颗浆果即满弹匣；满级解锁穿透破甲弹。",
		"coop_tip": "单次投喂即刻装满超长弹匣，最适合应对热气球与高速偷菜贼。"
	},
	"dragon": {
		"id": "dragon",
		"name": "🔥 双人炎龙巨炮",
		"short": "炎龙炮",
		"emoji": "🐉",
		"heavy": true,
		"is_roadblock": false,
		"cap": 2,
		"cost": 90,
		"upgrade_costs": [95, 150],
		"range": 9.2,
		"raw_cd": 1.12,
		"fried_cd": 1.0,
		"cd": [1.12, 1.06, 1.0],
		"raw_charges": [6, 8, 11],
		"fried_charges": [7, 10, 13],
		"max_ammo": [6, 8, 11],
		"raw_dmg": [36, 48, 66],
		"fried_dmg": [90, 120, 160],
		"dmg": [36, 48, 66],
		"aoe": [2.6, 3.1, 3.6],
		"ammo_type": "chili_or_fried",
		"can_hit_air": true,
		"color": Color(0.95, 0.36, 0.18, 1.0),
		"desc": "双人重型火炮！喂生辣椒喷吐烈焰，喂爆炒辣椒则进化为超大范围熔岩龙息。",
		"coop_tip": "重炮需双人协同装填/瞄准，爆炒辣椒直接带来 2.5 倍毁灭级 AoE！"
	},
	"slime": {
		"id": "slime",
		"name": "炼金史莱姆",
		"short": "史莱姆",
		"emoji": "🟢",
		"heavy": false,
		"is_roadblock": false,
		"cap": 2,
		"cost": 65,
		"upgrade_costs": [75, 125],
		"range": 8.6,
		"cd": [1.22, 1.0, 0.84],
		"dmg": [26, 38, 54],
		"aoe": [2.4, 2.9, 3.4],
		"max_ammo": [12, 18, 26],
		"slow_pct": [0.35, 0.45, 0.55],
		"slow_dur": [2.4, 3.0, 3.6],
		"ammo_type": "water_or_berry",
		"can_hit_air": false,
		"color": Color(0.24, 0.82, 0.68, 1.0),
		"desc": "投掷黏液炸弹造成范围伤害并强力减速，喂冰水可触发霜冻黏液强化。",
		"coop_tip": "拖住狂暴野猪与盾骑士，给双人炎龙炮创造完美输出窗口。"
	},
	"hedgehog": {
		"id": "hedgehog",
		"name": "⚡ 闪电刺猬",
		"short": "闪电刺猬",
		"emoji": "🦔",
		"heavy": false,
		"is_roadblock": false,
		"cap": 2,
		"cost": 75,
		"upgrade_costs": [85, 135],
		"range": 8.8,
		"cd": [1.02, 0.86, 0.72],
		"dmg": [34, 48, 66],
		"jumps": [3, 4, 5],
		"max_ammo": [14, 20, 28],
		"ammo_type": "berry",
		"can_hit_air": true,
		"color": Color(0.98, 0.82, 0.22, 1.0),
		"desc": "释放高压连锁闪电，在 3 / 4 / 5 名地面与空中目标之间高速弹射。",
		"coop_tip": "无视护甲削弱对空对地全能，配合考拉天雷可触发超导增伤。"
	},
	"greedfrog": {
		"id": "greedfrog",
		"name": "💰 吞金巨炮蛙",
		"short": "吞金蛙",
		"emoji": "🪙",
		"heavy": true,
		"is_roadblock": false,
		"cap": 2,
		"cost": 100,
		"upgrade_costs": [105, 165],
		"range": 9.6,
		"cd": [1.18, 1.02, 0.88],
		"dmg": [34, 48, 66],
		"gold_cost": 20,
		"gold_dmg": [120, 168, 230],
		"aoe": [3.0, 3.5, 4.0],
		"max_ammo": [12, 16, 22],
		"ammo_type": "berry_or_gold",
		"can_hit_air": true,
		"color": Color(0.96, 0.72, 0.16, 1.0),
		"desc": "超远射程双人重炮！可消耗 20 金币发射巨型金币陨石炮，造成毁天灭地 AoE。",
		"coop_tip": "金币富余或 Boss 决战时，双人装填金弹一炮融化 Boss 护盾！"
	},
	"turtle": {
		"id": "turtle",
		"name": "瞌睡胖石龟",
		"short": "胖石龟",
		"emoji": "🐢",
		"heavy": false,
		"is_roadblock": true,
		"cap": 2,
		"cost": 55,
		"upgrade_costs": [70, 115],
		"range": 2.2,
		"max_hp": [130, 225, 350],
		"thorns": [0, 18, 32],
		"regen": [0, 4, 15],
		"block_count": [2, 3, 4],
		"ammo_type": "berry",
		"can_hit_air": false,
		"color": Color(0.45, 0.62, 0.42, 1.0),
		"desc": "部署在道路上的肉盾路障，拦停地面敌人；升星解锁荆棘反伤与自动回血。",
		"coop_tip": "喂食浆果立刻回满护甲，帮队友稳稳卡住狭路与桥头。"
	}
}

# ==============================================================================
# 3. 9 ENEMIES & CO-OP BOSSES
# ==============================================================================
const ENEMY_SPECS: Dictionary = {
	"grunt": {
		"id": "grunt",
		"name": "哥布林偷蛋贼",
		"short": "偷蛋贼",
		"emoji": "👺",
		"hp": 75.0,
		"speed": 2.35,
		"armor": 0.0,
		"gold": 12,
		"xp": 8,
		"damage": 1,
		"radius": 0.45,
		"scale": 1.0,
		"flying": false,
		"is_boss": false,
		"coop_shield_max": 0.0,
		"burns_turret": false,
		"steals_food": false,
		"charge_mult": 1.0,
		"color": Color(0.42, 0.74, 0.28, 1.0),
		"accent": Color(0.85, 0.28, 0.22, 1.0),
		"desc": "成群结队冲向幼龙窝的轻甲小兵。"
	},
	"knight": {
		"id": "knight",
		"name": "铁锅盾骑士",
		"short": "盾骑士",
		"emoji": "🛡️",
		"hp": 190.0,
		"speed": 1.60,
		"armor": 0.34,
		"gold": 20,
		"xp": 14,
		"damage": 2,
		"radius": 0.56,
		"scale": 1.15,
		"flying": false,
		"is_boss": false,
		"coop_shield_max": 0.0,
		"burns_turret": false,
		"steals_food": false,
		"charge_mult": 1.0,
		"color": Color(0.58, 0.64, 0.74, 1.0),
		"accent": Color(0.24, 0.48, 0.88, 1.0),
		"desc": "高护甲重装步兵，需破甲、连锁闪电或爆炒龙息快速融化。"
	},
	"arson": {
		"id": "arson",
		"name": "辣椒纵火犯",
		"short": "纵火犯",
		"emoji": "🔥",
		"hp": 115.0,
		"speed": 2.15,
		"armor": 0.08,
		"gold": 18,
		"xp": 13,
		"damage": 1,
		"radius": 0.48,
		"scale": 1.05,
		"flying": false,
		"is_boss": false,
		"coop_shield_max": 0.0,
		"burns_turret": true,
		"steals_food": false,
		"charge_mult": 1.0,
		"color": Color(0.94, 0.34, 0.16, 1.0),
		"accent": Color(0.98, 0.82, 0.22, 1.0),
		"desc": "路过魔兽炮台或炒锅时会点燃火焰，需及时提冰水灭火。"
	},
	"poacher": {
		"id": "poacher",
		"name": "狡猾偷菜贼",
		"short": "偷菜贼",
		"emoji": "🦝",
		"hp": 96.0,
		"speed": 2.90,
		"armor": 0.0,
		"gold": 22,
		"xp": 15,
		"damage": 1,
		"radius": 0.44,
		"scale": 0.96,
		"flying": false,
		"is_boss": false,
		"coop_shield_max": 0.0,
		"burns_turret": false,
		"steals_food": true,
		"charge_mult": 1.0,
		"color": Color(0.46, 0.34, 0.62, 1.0),
		"accent": Color(0.95, 0.72, 0.26, 1.0),
		"desc": "疾速潜行，会顺手偷走地上食材或炮台口粮，击杀后双倍返金。"
	},
	"balloon": {
		"id": "balloon",
		"name": "热气球投弹手",
		"short": "热气球",
		"emoji": "🎈",
		"hp": 112.0,
		"speed": 2.05,
		"armor": 0.0,
		"gold": 20,
		"xp": 14,
		"damage": 2,
		"radius": 0.54,
		"scale": 1.12,
		"flying": true,
		"is_boss": false,
		"coop_shield_max": 0.0,
		"burns_turret": false,
		"steals_food": false,
		"charge_mult": 1.0,
		"color": Color(0.94, 0.28, 0.44, 1.0),
		"accent": Color(0.98, 0.92, 0.42, 1.0),
		"desc": "无视断桥、岩浆与胖石龟路障的空中单位，需防空魔兽精准击落。"
	},
	"boar": {
		"id": "boar",
		"name": "狂暴冲锋野猪",
		"short": "狂暴野猪",
		"emoji": "🐗",
		"hp": 235.0,
		"speed": 2.65,
		"armor": 0.16,
		"gold": 26,
		"xp": 18,
		"damage": 2,
		"radius": 0.62,
		"scale": 1.24,
		"flying": false,
		"is_boss": false,
		"coop_shield_max": 0.0,
		"burns_turret": false,
		"steals_food": false,
		"charge_mult": 1.45,
		"color": Color(0.54, 0.32, 0.20, 1.0),
		"accent": Color(0.96, 0.90, 0.78, 1.0),
		"desc": "直道加速冲撞胖石龟，需史莱姆减速或双人重炮集火拦截。"
	},
	"boss": {
		"id": "boss",
		"name": "🦀 皇家断桥巨蟹",
		"short": "断桥巨蟹",
		"emoji": "🦀",
		"hp": 1350.0,
		"speed": 1.15,
		"armor": 0.22,
		"gold": 140,
		"xp": 80,
		"damage": 5,
		"radius": 1.05,
		"scale": 1.85,
		"flying": false,
		"is_boss": true,
		"coop_shield_max": 260.0,
		"burns_turret": false,
		"steals_food": false,
		"charge_mult": 1.0,
		"color": Color(0.92, 0.24, 0.20, 1.0),
		"accent": Color(0.98, 0.82, 0.26, 1.0),
		"desc": "第一关领主！自带 260 点双人合体护盾，巨钳可拍断木桥并震晕近身英雄。"
	},
	"boss_frost": {
		"id": "boss_frost",
		"name": "❄️ 寒霜酒桶领主",
		"short": "寒霜领主",
		"emoji": "❄️",
		"hp": 1850.0,
		"speed": 1.10,
		"armor": 0.25,
		"gold": 180,
		"xp": 110,
		"damage": 6,
		"radius": 1.12,
		"scale": 1.95,
		"flying": false,
		"is_boss": true,
		"coop_shield_max": 320.0,
		"burns_turret": false,
		"steals_food": false,
		"charge_mult": 1.0,
		"color": Color(0.32, 0.74, 0.96, 1.0),
		"accent": Color(0.92, 0.98, 1.0, 1.0),
		"desc": "第二关领主！拥有 320 点冰霜合体护盾，周期滚出霜冻酒桶冰封魔兽炮台。"
	},
	"boss_paladin": {
		"id": "boss_paladin",
		"name": "⚔️ 黄金屠龙圣骑士",
		"short": "屠龙圣骑",
		"emoji": "⚔️",
		"hp": 2450.0,
		"speed": 1.22,
		"armor": 0.30,
		"gold": 240,
		"xp": 160,
		"damage": 8,
		"radius": 1.16,
		"scale": 2.05,
		"flying": false,
		"is_boss": true,
		"coop_shield_max": 380.0,
		"burns_turret": false,
		"steals_food": false,
		"charge_mult": 1.2,
		"color": Color(0.96, 0.78, 0.22, 1.0),
		"accent": Color(0.98, 0.96, 0.88, 1.0),
		"desc": "终章领主！披挂 380 点圣光合体护盾，免疫普通击退并率领精锐军团直逼龙巢。"
	}
}

# ==============================================================================
# 4. 3 DISTINCT NINTENDO 2.5D STAGES (X in [-16, 16], Z in [-9.5, 9.5], Y = 0)
# ==============================================================================
const STAGES: Dictionary = {
	1: {
		"id": 1,
		"title": "断桥辣椒工坊",
		"short_name": "断桥工坊",
		"tag": "阳光牧场 · 跨河接力",
		"desc": "左右双岛隔溪相望，左岛备料爆炒、右岛筑炮守龙；拉动双侧桥闸与聚能铃打出完美双人接力！",
		"waves_label": "5 波",
		"boss_label": "🦀 皇家断桥巨蟹",
		"start_gold": 185,
		"chasm_type": "water",
		"sky_color": Color(0.38, 0.78, 0.94, 1.0),
		"ice_zone": null,
		"lava_heat_south": false,
		"wind_from_wave": 0,
		"spawns": [
			Vector3(-14.6, 0.0, -3.2),
			Vector3(-14.6, 0.0, 3.2)
		],
		"baby_dragon_pos": Vector3(14.2, 0.0, 0.0),
		"islands": [
			{"id": "left", "min_x": -13.5, "max_x": -2.2, "min_z": -5.2, "max_z": 5.2, "theme": "meadow"},
			{"id": "right", "min_x": 2.2, "max_x": 13.0, "min_z": -5.2, "max_z": 5.2, "theme": "meadow"}
		],
		"chasm_zones": [
			{"id": "river_mid", "min_x": -2.2, "max_x": 2.2, "min_z": -8.5, "max_z": 8.5, "type": "water"}
		],
		"bridges": [
			{
				"id": "bridge_mid",
				"min_x": -2.6,
				"max_x": 2.6,
				"min_z": -1.2,
				"max_z": 1.2,
				"dir": "h",
				"retractable": true,
				"open_by_default": true
			}
		],
		"path_top": [
			Vector3(-14.6, 0.0, -3.2),
			Vector3(-9.0, 0.0, -3.2),
			Vector3(-4.2, 0.0, -2.6),
			Vector3(-2.6, 0.0, -0.5),
			Vector3(2.6, 0.0, -0.5),
			Vector3(5.4, 0.0, -2.8),
			Vector3(10.6, 0.0, -2.8),
			Vector3(13.2, 0.0, -0.4),
			Vector3(14.2, 0.0, 0.0)
		],
		"path_bot": [
			Vector3(-14.6, 0.0, 3.2),
			Vector3(-9.0, 0.0, 3.2),
			Vector3(-4.2, 0.0, 2.6),
			Vector3(-2.6, 0.0, 0.5),
			Vector3(2.6, 0.0, 0.5),
			Vector3(5.4, 0.0, 2.8),
			Vector3(10.6, 0.0, 2.8),
			Vector3(13.2, 0.0, 0.4),
			Vector3(14.2, 0.0, 0.0)
		],
		"turret_pads": [
			{"id": "tp1", "pos": Vector3(-10.8, 0.0, -1.4), "island": "left"},
			{"id": "tp2", "pos": Vector3(-10.8, 0.0, 1.4), "island": "left"},
			{"id": "tp3", "pos": Vector3(-6.2, 0.0, -4.3), "island": "left"},
			{"id": "tp4", "pos": Vector3(-6.2, 0.0, 4.3), "island": "left"},
			{"id": "tp5", "pos": Vector3(5.6, 0.0, -4.4), "island": "right"},
			{"id": "tp6", "pos": Vector3(5.6, 0.0, 4.4), "island": "right"},
			{"id": "tp7", "pos": Vector3(9.4, 0.0, -1.2), "island": "right"},
			{"id": "tp8", "pos": Vector3(9.4, 0.0, 1.2), "island": "right"}
		],
		"road_pads": [
			{"id": "rp1", "pos": Vector3(-7.6, 0.0, -3.2), "lane": "top"},
			{"id": "rp2", "pos": Vector3(-7.6, 0.0, 3.2), "lane": "bot"},
			{"id": "rp3", "pos": Vector3(7.4, 0.0, -2.8), "lane": "top"},
			{"id": "rp4", "pos": Vector3(7.4, 0.0, 2.8), "lane": "bot"}
		],
		"stations": [
			{"id": "berry_box", "type": "berry_box", "label": "浆果篮", "pos": Vector3(-12.2, 0.0, -4.2), "island": "left"},
			{"id": "chili_box", "type": "chili_box", "label": "辣椒箱", "pos": Vector3(-12.2, 0.0, 4.2), "island": "left"},
			{"id": "wok_1", "type": "wok", "label": "爆炒锅①", "pos": Vector3(-7.6, 0.0, -0.9), "island": "left"},
			{"id": "water_well", "type": "water_well", "label": "冰水井", "pos": Vector3(-4.2, 0.0, 0.0), "island": "left"},
			{"id": "lever_l", "type": "lever", "label": "左桥闸", "pos": Vector3(-3.0, 0.0, -3.9), "island": "left", "bridge_id": "bridge_mid"},
			{"id": "bell_l", "type": "bell", "label": "左聚能铃", "pos": Vector3(-3.0, 0.0, 3.9), "island": "left"},
			{"id": "wok_2", "type": "wok", "label": "爆炒锅②", "pos": Vector3(6.8, 0.0, 0.0), "island": "right"},
			{"id": "lever_r", "type": "lever", "label": "右桥闸", "pos": Vector3(3.2, 0.0, -3.9), "island": "right", "bridge_id": "bridge_mid"},
			{"id": "bell_r", "type": "bell", "label": "右聚能铃", "pos": Vector3(3.2, 0.0, 3.9), "island": "right"}
		],
		"altar_center": Vector3(11.6, 0.0, 0.0),
		"altar_slots": [
			Vector3(11.6, 0.0, -1.1),
			Vector3(11.6, 0.0, 1.1),
			Vector3(10.5, 0.0, 0.0),
			Vector3(12.6, 0.0, 0.0)
		],
		"waves": [
			{
				"wave": 1,
				"title": "探路偷蛋贼",
				"prep_time": 12.0,
				"reward_gold": 35,
				"banner": "第 1 波 · 哥布林偷蛋贼来袭！先喂饱噗噗蛙！",
				"groups": [
					{"type": "grunt", "count": 5, "interval": 1.55, "lane": "top", "delay": 0.0},
					{"type": "grunt", "count": 4, "interval": 1.65, "lane": "bot", "delay": 2.4}
				]
			},
			{
				"wave": 2,
				"title": "铁锅与气球",
				"prep_time": 10.0,
				"reward_gold": 45,
				"banner": "第 2 波 · 铁锅盾骑士护航热气球进场！",
				"groups": [
					{"type": "knight", "count": 3, "interval": 2.4, "lane": "top", "delay": 0.0},
					{"type": "grunt", "count": 6, "interval": 1.25, "lane": "bot", "delay": 1.2},
					{"type": "balloon", "count": 3, "interval": 2.2, "lane": "top", "delay": 4.0}
				]
			},
			{
				"wave": 3,
				"title": "纵火窃贼双人组",
				"prep_time": 10.0,
				"reward_gold": 55,
				"banner": "第 3 波 · 辣椒纵火犯与偷菜贼混编突袭，小心失火！",
				"groups": [
					{"type": "arson", "count": 4, "interval": 1.9, "lane": "top", "delay": 0.0},
					{"type": "poacher", "count": 4, "interval": 1.7, "lane": "bot", "delay": 1.6},
					{"type": "knight", "count": 3, "interval": 2.2, "lane": "both", "delay": 4.8}
				]
			},
			{
				"wave": 4,
				"title": "野猪破桥冲锋",
				"prep_time": 10.0,
				"reward_gold": 65,
				"banner": "第 4 波 · 狂暴野猪领衔双路冲锋！准备爆炒辣椒！",
				"groups": [
					{"type": "boar", "count": 3, "interval": 2.5, "lane": "top", "delay": 0.0},
					{"type": "boar", "count": 3, "interval": 2.5, "lane": "bot", "delay": 1.5},
					{"type": "balloon", "count": 4, "interval": 1.8, "lane": "top", "delay": 3.5},
					{"type": "arson", "count": 3, "interval": 1.8, "lane": "bot", "delay": 5.5}
				]
			},
			{
				"wave": 5,
				"title": "皇家断桥巨蟹降临",
				"prep_time": 12.0,
				"reward_gold": 120,
				"banner": "最终波 · 🦀 皇家断桥巨蟹现身！双人敲铃破盾集火！",
				"groups": [
					{"type": "boss", "count": 1, "interval": 1.0, "lane": "top", "delay": 0.5},
					{"type": "knight", "count": 4, "interval": 2.1, "lane": "bot", "delay": 2.0},
					{"type": "grunt", "count": 8, "interval": 1.0, "lane": "both", "delay": 4.0},
					{"type": "balloon", "count": 4, "interval": 1.9, "lane": "top", "delay": 6.5}
				]
			}
		]
	},

	2: {
		"id": 2,
		"title": "冰火双岛酒馆",
		"short_name": "冰火酒馆",
		"tag": "极寒冰面 · 熔岩热浪",
		"desc": "南北横切双岛！北岛极寒打滑易失控，南岛岩浆炽热加快炒锅火候；借双竖桥跨熔岩投递！",
		"waves_label": "8 波",
		"boss_label": "❄️ 寒霜酒桶领主",
		"start_gold": 215,
		"chasm_type": "lava",
		"sky_color": Color(0.32, 0.42, 0.64, 1.0),
		"ice_zone": {
			"min_x": -13.5,
			"max_x": 12.8,
			"min_z": -5.6,
			"max_z": -1.3,
			"friction": 0.28
		},
		"lava_heat_south": true,
		"wind_from_wave": 0,
		"spawns": [
			Vector3(-14.6, 0.0, -3.5),
			Vector3(-14.6, 0.0, 3.5)
		],
		"baby_dragon_pos": Vector3(14.2, 0.0, 0.0),
		"islands": [
			{"id": "north", "min_x": -13.5, "max_x": 12.8, "min_z": -5.6, "max_z": -1.3, "theme": "frost"},
			{"id": "south", "min_x": -13.5, "max_x": 12.8, "min_z": 1.3, "max_z": 5.6, "theme": "lava"}
		],
		"chasm_zones": [
			{"id": "lava_mid", "min_x": -15.5, "max_x": 13.4, "min_z": -1.3, "max_z": 1.3, "type": "lava"}
		],
		"bridges": [
			{
				"id": "bridge_west",
				"min_x": -6.5,
				"max_x": -4.3,
				"min_z": -1.8,
				"max_z": 1.8,
				"dir": "v",
				"retractable": true,
				"open_by_default": true
			},
			{
				"id": "bridge_east",
				"min_x": 3.5,
				"max_x": 5.7,
				"min_z": -1.8,
				"max_z": 1.8,
				"dir": "v",
				"retractable": true,
				"open_by_default": true
			}
		],
		"path_top": [
			Vector3(-14.6, 0.0, -3.5),
			Vector3(-9.2, 0.0, -3.5),
			Vector3(-2.5, 0.0, -3.5),
			Vector3(4.6, 0.0, -3.5),
			Vector3(10.8, 0.0, -3.5),
			Vector3(13.2, 0.0, -1.0),
			Vector3(14.2, 0.0, 0.0)
		],
		"path_bot": [
			Vector3(-14.6, 0.0, 3.5),
			Vector3(-9.2, 0.0, 3.5),
			Vector3(-2.5, 0.0, 3.5),
			Vector3(4.6, 0.0, 3.5),
			Vector3(10.8, 0.0, 3.5),
			Vector3(13.2, 0.0, 1.0),
			Vector3(14.2, 0.0, 0.0)
		],
		"turret_pads": [
			{"id": "tp1", "pos": Vector3(-10.6, 0.0, -2.0), "island": "north"},
			{"id": "tp2", "pos": Vector3(-1.6, 0.0, -4.9), "island": "north"},
			{"id": "tp3", "pos": Vector3(3.4, 0.0, -4.9), "island": "north"},
			{"id": "tp4", "pos": Vector3(8.2, 0.0, -2.0), "island": "north"},
			{"id": "tp5", "pos": Vector3(-10.6, 0.0, 2.0), "island": "south"},
			{"id": "tp6", "pos": Vector3(-2.2, 0.0, 2.0), "island": "south"},
			{"id": "tp7", "pos": Vector3(1.2, 0.0, 4.9), "island": "south"},
			{"id": "tp8", "pos": Vector3(8.2, 0.0, 2.0), "island": "south"},
			{"id": "tp9", "pos": Vector3(11.6, 0.0, 4.9), "island": "south"}
		],
		"road_pads": [
			{"id": "rp1", "pos": Vector3(-8.0, 0.0, -3.5), "lane": "top"},
			{"id": "rp2", "pos": Vector3(7.2, 0.0, -3.5), "lane": "top"},
			{"id": "rp3", "pos": Vector3(-8.0, 0.0, 3.5), "lane": "bot"},
			{"id": "rp4", "pos": Vector3(7.2, 0.0, 3.5), "lane": "bot"}
		],
		"stations": [
			{"id": "berry_box", "type": "berry_box", "label": "冰原浆果箱", "pos": Vector3(-12.0, 0.0, -4.8), "island": "north"},
			{"id": "water_well", "type": "water_well", "label": "极寒冰井", "pos": Vector3(-8.2, 0.0, -5.0), "island": "north"},
			{"id": "lever_l", "type": "lever", "label": "西桥冰闸", "pos": Vector3(-4.0, 0.0, -2.0), "island": "north", "bridge_id": "bridge_west"},
			{"id": "wok_1", "type": "wok", "label": "霜酒炖锅", "pos": Vector3(1.2, 0.0, -2.0), "island": "north"},
			{"id": "bell_l", "type": "bell", "label": "北岸警铃", "pos": Vector3(6.2, 0.0, -5.0), "island": "north"},
			{"id": "chili_box", "type": "chili_box", "label": "熔岩辣椒箱", "pos": Vector3(-12.0, 0.0, 4.8), "island": "south"},
			{"id": "wok_2", "type": "wok", "label": "火山铁锅", "pos": Vector3(-8.2, 0.0, 5.0), "island": "south"},
			{"id": "lever_r", "type": "lever", "label": "东桥熔闸", "pos": Vector3(2.8, 0.0, 2.0), "island": "south", "bridge_id": "bridge_east"},
			{"id": "bell_r", "type": "bell", "label": "南岸警铃", "pos": Vector3(6.2, 0.0, 5.0), "island": "south"}
		],
		"altar_center": Vector3(11.4, 0.0, -2.4),
		"altar_slots": [
			Vector3(11.4, 0.0, -3.2),
			Vector3(11.4, 0.0, -1.6),
			Vector3(10.5, 0.0, -2.4),
			Vector3(12.3, 0.0, -2.4)
		],
		"waves": [
			{
				"wave": 1,
				"title": "冰火双路先锋",
				"prep_time": 12.0,
				"reward_gold": 40,
				"banner": "第 1 波 · 南北双路同时来袭！注意北岸冰面打滑！",
				"groups": [
					{"type": "grunt", "count": 6, "interval": 1.4, "lane": "top", "delay": 0.0},
					{"type": "grunt", "count": 6, "interval": 1.4, "lane": "bot", "delay": 1.0}
				]
			},
			{
				"wave": 2,
				"title": "熔岩纵火团",
				"prep_time": 10.0,
				"reward_gold": 48,
				"banner": "第 2 波 · 辣椒纵火犯趁南岛热浪点燃酒馆！",
				"groups": [
					{"type": "arson", "count": 5, "interval": 1.75, "lane": "bot", "delay": 0.0},
					{"type": "knight", "count": 4, "interval": 2.2, "lane": "top", "delay": 1.2}
				]
			},
			{
				"wave": 3,
				"title": "偷菜空袭",
				"prep_time": 10.0,
				"reward_gold": 56,
				"banner": "第 3 波 · 偷菜贼与热气球双向夹击！",
				"groups": [
					{"type": "poacher", "count": 5, "interval": 1.5, "lane": "top", "delay": 0.0},
					{"type": "balloon", "count": 5, "interval": 1.8, "lane": "bot", "delay": 1.5},
					{"type": "grunt", "count": 6, "interval": 1.1, "lane": "both", "delay": 4.2}
				]
			},
			{
				"wave": 4,
				"title": "寒冰铁甲阵",
				"prep_time": 10.0,
				"reward_gold": 64,
				"banner": "第 4 波 · 盾骑士掩护野猪猛冲冰道！",
				"groups": [
					{"type": "knight", "count": 5, "interval": 2.0, "lane": "top", "delay": 0.0},
					{"type": "boar", "count": 4, "interval": 2.2, "lane": "bot", "delay": 1.5},
					{"type": "arson", "count": 4, "interval": 1.8, "lane": "top", "delay": 4.5}
				]
			},
			{
				"wave": 5,
				"title": "酒馆大乱斗",
				"prep_time": 10.0,
				"reward_gold": 75,
				"banner": "第 5 波 · 全兵种混编猛攻！快利用南岛火山锅爆炒！",
				"groups": [
					{"type": "boar", "count": 4, "interval": 2.1, "lane": "top", "delay": 0.0},
					{"type": "poacher", "count": 5, "interval": 1.4, "lane": "bot", "delay": 1.0},
					{"type": "balloon", "count": 5, "interval": 1.6, "lane": "both", "delay": 3.0},
					{"type": "knight", "count": 4, "interval": 2.0, "lane": "bot", "delay": 5.5}
				]
			},
			{
				"wave": 6,
				"title": "烈焰重盾潮",
				"prep_time": 10.0,
				"reward_gold": 85,
				"banner": "第 6 波 · 纵火犯与重装野猪双线压境！",
				"groups": [
					{"type": "arson", "count": 6, "interval": 1.45, "lane": "both", "delay": 0.0},
					{"type": "boar", "count": 5, "interval": 1.9, "lane": "top", "delay": 1.8},
					{"type": "knight", "count": 5, "interval": 1.85, "lane": "bot", "delay": 3.0}
				]
			},
			{
				"wave": 7,
				"title": "霜风前哨战",
				"prep_time": 10.0,
				"reward_gold": 95,
				"banner": "第 7 波 · 领主亲卫队抵达，准备迎接寒霜领主！",
				"groups": [
					{"type": "knight", "count": 6, "interval": 1.7, "lane": "top", "delay": 0.0},
					{"type": "boar", "count": 5, "interval": 1.8, "lane": "bot", "delay": 1.2},
					{"type": "balloon", "count": 6, "interval": 1.5, "lane": "both", "delay": 3.2},
					{"type": "poacher", "count": 5, "interval": 1.35, "lane": "top", "delay": 5.0}
				]
			},
			{
				"wave": 8,
				"title": "寒霜酒桶领主降临",
				"prep_time": 12.0,
				"reward_gold": 160,
				"banner": "最终波 · ❄️ 寒霜酒桶领主登场！破除 320 点霜盾保卫幼龙！",
				"groups": [
					{"type": "boss_frost", "count": 1, "interval": 1.0, "lane": "top", "delay": 0.5},
					{"type": "boar", "count": 4, "interval": 2.0, "lane": "bot", "delay": 2.2},
					{"type": "arson", "count": 5, "interval": 1.6, "lane": "both", "delay": 4.2},
					{"type": "balloon", "count": 6, "interval": 1.6, "lane": "top", "delay": 6.5}
				]
			}
		]
	},

	3: {
		"id": 3,
		"title": "皇家三台大峡谷",
		"short_name": "三台峡谷",
		"tag": "红岩三台 · 第 5 波起狂风",
		"desc": "西、中、东三座红岩高台被双峡谷割裂，双错位 Z 字木桥串联 V 型沙路；第 5 波起峡谷罡风席卷全场！",
		"waves_label": "10 波",
		"boss_label": "⚔️ 黄金屠龙圣骑士",
		"start_gold": 245,
		"chasm_type": "canyon",
		"sky_color": Color(0.92, 0.64, 0.42, 1.0),
		"ice_zone": null,
		"lava_heat_south": false,
		"wind_from_wave": 5,
		"spawns": [
			Vector3(-15.0, 0.0, -3.4),
			Vector3(-15.0, 0.0, 3.4)
		],
		"baby_dragon_pos": Vector3(14.2, 0.0, 0.0),
		"islands": [
			{"id": "west", "min_x": -14.2, "max_x": -5.8, "min_z": -5.0, "max_z": 5.0, "theme": "terracotta"},
			{"id": "center", "min_x": -3.2, "max_x": 3.2, "min_z": -4.4, "max_z": 4.4, "theme": "terracotta"},
			{"id": "east", "min_x": 5.8, "max_x": 13.2, "min_z": -4.4, "max_z": 4.4, "theme": "terracotta"}
		],
		"chasm_zones": [
			{"id": "canyon_w", "min_x": -5.8, "max_x": -3.2, "min_z": -8.5, "max_z": 8.5, "type": "canyon"},
			{"id": "canyon_e", "min_x": 3.2, "max_x": 5.8, "min_z": -8.5, "max_z": 8.5, "type": "canyon"}
		],
		"bridges": [
			{
				"id": "west_mid",
				"min_x": -6.2,
				"max_x": -2.8,
				"min_z": -2.8,
				"max_z": -0.6,
				"dir": "h",
				"retractable": true,
				"open_by_default": true
			},
			{
				"id": "mid_east",
				"min_x": 2.8,
				"max_x": 6.2,
				"min_z": 0.6,
				"max_z": 2.8,
				"dir": "h",
				"retractable": true,
				"open_by_default": true
			}
		],
		"path_top": [
			Vector3(-15.0, 0.0, -3.4),
			Vector3(-10.6, 0.0, -3.0),
			Vector3(-6.4, 0.0, -1.7),
			Vector3(-2.6, 0.0, -1.7),
			Vector3(0.4, 0.0, -0.4),
			Vector3(2.8, 0.0, 1.7),
			Vector3(6.4, 0.0, 1.7),
			Vector3(10.6, 0.0, 0.8),
			Vector3(13.2, 0.0, 0.2),
			Vector3(14.2, 0.0, 0.0)
		],
		"path_bot": [
			Vector3(-15.0, 0.0, 3.4),
			Vector3(-10.6, 0.0, 2.4),
			Vector3(-7.4, 0.0, 0.6),
			Vector3(-6.2, 0.0, -1.7),
			Vector3(-2.6, 0.0, -1.7),
			Vector3(-0.4, 0.0, 0.8),
			Vector3(2.8, 0.0, 1.7),
			Vector3(6.4, 0.0, 1.7),
			Vector3(10.6, 0.0, -0.6),
			Vector3(13.2, 0.0, -0.2),
			Vector3(14.2, 0.0, 0.0)
		],
		"turret_pads": [
			{"id": "tp1", "pos": Vector3(-12.2, 0.0, -0.6), "island": "west"},
			{"id": "tp2", "pos": Vector3(-9.2, 0.0, -4.1), "island": "west"},
			{"id": "tp3", "pos": Vector3(-9.2, 0.0, 4.1), "island": "west"},
			{"id": "tp4", "pos": Vector3(-1.4, 0.0, -3.5), "island": "center"},
			{"id": "tp5", "pos": Vector3(1.6, 0.0, -3.1), "island": "center"},
			{"id": "tp6", "pos": Vector3(-1.4, 0.0, 3.4), "island": "center"},
			{"id": "tp7", "pos": Vector3(7.4, 0.0, -3.4), "island": "east"},
			{"id": "tp8", "pos": Vector3(8.2, 0.0, 3.5), "island": "east"}
		],
		"road_pads": [
			{"id": "rp1", "pos": Vector3(-10.6, 0.0, -3.0), "lane": "top"},
			{"id": "rp2", "pos": Vector3(-10.6, 0.0, 2.4), "lane": "bot"},
			{"id": "rp3", "pos": Vector3(-0.2, 0.0, -0.8), "lane": "top"},
			{"id": "rp4", "pos": Vector3(1.2, 0.0, 1.2), "lane": "bot"},
			{"id": "rp5", "pos": Vector3(9.4, 0.0, 1.0), "lane": "top"}
		],
		"stations": [
			{"id": "berry_box", "type": "berry_box", "label": "峡谷浆果箱", "pos": Vector3(-13.2, 0.0, -4.2), "island": "west"},
			{"id": "chili_box", "type": "chili_box", "label": "红岩辣椒箱", "pos": Vector3(-13.2, 0.0, 4.2), "island": "west"},
			{"id": "lever_l", "type": "lever", "label": "西峡桥闸", "pos": Vector3(-6.8, 0.0, -4.0), "island": "west", "bridge_id": "west_mid"},
			{"id": "wok_1", "type": "wok", "label": "西台砂锅", "pos": Vector3(-6.8, 0.0, 3.2), "island": "west"},
			{"id": "water_well", "type": "water_well", "label": "中台绿洲井", "pos": Vector3(1.8, 0.0, -1.0), "island": "center"},
			{"id": "bell_l", "type": "bell", "label": "中台风铃", "pos": Vector3(1.6, 0.0, 3.5), "island": "center"},
			{"id": "lever_r", "type": "lever", "label": "东峡桥闸", "pos": Vector3(6.6, 0.0, -0.6), "island": "east", "bridge_id": "mid_east"},
			{"id": "wok_2", "type": "wok", "label": "皇家御灶", "pos": Vector3(10.2, 0.0, -3.2), "island": "east"},
			{"id": "bell_r", "type": "bell", "label": "东台皇铃", "pos": Vector3(10.8, 0.0, 3.4), "island": "east"}
		],
		"altar_center": Vector3(11.8, 0.0, 0.0),
		"altar_slots": [
			Vector3(11.8, 0.0, -1.1),
			Vector3(11.8, 0.0, 1.1),
			Vector3(10.7, 0.0, 0.0),
			Vector3(12.8, 0.0, 0.0)
		],
		"waves": [
			{
				"wave": 1,
				"title": "红岩侦察队",
				"prep_time": 12.0,
				"reward_gold": 45,
				"banner": "第 1 波 · 敌人沿 V 型沙路涌入西台，趁早搭建跨谷火力网！",
				"groups": [
					{"type": "grunt", "count": 7, "interval": 1.3, "lane": "top", "delay": 0.0},
					{"type": "grunt", "count": 6, "interval": 1.35, "lane": "bot", "delay": 1.4}
				]
			},
			{
				"wave": 2,
				"title": "盾阵与窃贼",
				"prep_time": 10.0,
				"reward_gold": 52,
				"banner": "第 2 波 · 盾骑士配合偷菜贼直扑西峡木桥！",
				"groups": [
					{"type": "knight", "count": 4, "interval": 2.0, "lane": "top", "delay": 0.0},
					{"type": "poacher", "count": 5, "interval": 1.5, "lane": "bot", "delay": 1.2},
					{"type": "grunt", "count": 6, "interval": 1.15, "lane": "both", "delay": 3.8}
				]
			},
			{
				"wave": 3,
				"title": "峡谷空袭队",
				"prep_time": 10.0,
				"reward_gold": 60,
				"banner": "第 3 波 · 热气球越过双峡谷直飞东台，急需对空魔兽！",
				"groups": [
					{"type": "balloon", "count": 6, "interval": 1.65, "lane": "both", "delay": 0.0},
					{"type": "arson", "count": 5, "interval": 1.6, "lane": "top", "delay": 1.8},
					{"type": "knight", "count": 4, "interval": 2.1, "lane": "bot", "delay": 3.5}
				]
			},
			{
				"wave": 4,
				"title": "红岩野猪群",
				"prep_time": 10.0,
				"reward_gold": 68,
				"banner": "第 4 波 · 狂暴野猪冲锋三台！在中台布置胖石龟与史莱姆！",
				"groups": [
					{"type": "boar", "count": 5, "interval": 1.95, "lane": "top", "delay": 0.0},
					{"type": "boar", "count": 4, "interval": 2.1, "lane": "bot", "delay": 1.5},
					{"type": "poacher", "count": 5, "interval": 1.4, "lane": "both", "delay": 4.0}
				]
			},
			{
				"wave": 5,
				"title": "峡谷狂风初起",
				"prep_time": 10.0,
				"reward_gold": 80,
				"banner": "第 5 波 · 🌪️ 峡谷罡风刮起！注意站位防吹飞，水豚免疫狂风！",
				"groups": [
					{"type": "knight", "count": 5, "interval": 1.8, "lane": "top", "delay": 0.0},
					{"type": "arson", "count": 5, "interval": 1.55, "lane": "bot", "delay": 1.2},
					{"type": "balloon", "count": 6, "interval": 1.5, "lane": "both", "delay": 3.0},
					{"type": "boar", "count": 4, "interval": 2.0, "lane": "top", "delay": 5.0}
				]
			},
			{
				"wave": 6,
				"title": "风暴纵火潮",
				"prep_time": 10.0,
				"reward_gold": 88,
				"banner": "第 6 波 · 风助火势！纵火犯与偷菜贼疯狂骚扰中台绿洲！",
				"groups": [
					{"type": "arson", "count": 7, "interval": 1.35, "lane": "both", "delay": 0.0},
					{"type": "poacher", "count": 6, "interval": 1.3, "lane": "top", "delay": 1.6},
					{"type": "knight", "count": 6, "interval": 1.75, "lane": "bot", "delay": 3.2}
				]
			},
			{
				"wave": 7,
				"title": "前锋巨蟹返场",
				"prep_time": 11.0,
				"reward_gold": 115,
				"banner": "第 7 波 · 🦀 皇家断桥巨蟹率精锐先头部队攻占中台！",
				"groups": [
					{"type": "boss", "count": 1, "interval": 1.0, "lane": "top", "delay": 0.6},
					{"type": "boar", "count": 5, "interval": 1.85, "lane": "bot", "delay": 2.2},
					{"type": "balloon", "count": 6, "interval": 1.5, "lane": "both", "delay": 4.0}
				]
			},
			{
				"wave": 8,
				"title": "铁骑空降旅",
				"prep_time": 10.0,
				"reward_gold": 105,
				"banner": "第 8 波 · 重装盾骑与空投气球连绵不绝！",
				"groups": [
					{"type": "knight", "count": 7, "interval": 1.55, "lane": "top", "delay": 0.0},
					{"type": "boar", "count": 6, "interval": 1.75, "lane": "bot", "delay": 1.0},
					{"type": "balloon", "count": 8, "interval": 1.3, "lane": "both", "delay": 2.8},
					{"type": "arson", "count": 5, "interval": 1.5, "lane": "top", "delay": 5.0}
				]
			},
			{
				"wave": 9,
				"title": "皇家近卫总攻",
				"prep_time": 11.0,
				"reward_gold": 125,
				"banner": "第 9 波 · 圣骑士近卫军全线压上！备好金币与爆炒辣椒！",
				"groups": [
					{"type": "boar", "count": 7, "interval": 1.6, "lane": "both", "delay": 0.0},
					{"type": "knight", "count": 7, "interval": 1.55, "lane": "top", "delay": 1.2},
					{"type": "poacher", "count": 6, "interval": 1.25, "lane": "bot", "delay": 2.6},
					{"type": "balloon", "count": 7, "interval": 1.35, "lane": "both", "delay": 4.2}
				]
			},
			{
				"wave": 10,
				"title": "黄金屠龙圣骑士决战",
				"prep_time": 13.0,
				"reward_gold": 240,
				"banner": "终章决战 · ⚔️ 黄金屠龙圣骑士降临！齐心击碎 380 点圣盾守住幼龙！",
				"groups": [
					{"type": "boss_paladin", "count": 1, "interval": 1.0, "lane": "top", "delay": 0.8},
					{"type": "knight", "count": 6, "interval": 1.7, "lane": "bot", "delay": 2.4},
					{"type": "boar", "count": 6, "interval": 1.8, "lane": "top", "delay": 4.0},
					{"type": "balloon", "count": 7, "interval": 1.4, "lane": "both", "delay": 5.5},
					{"type": "arson", "count": 5, "interval": 1.5, "lane": "bot", "delay": 7.2}
				]
			}
		]
	}
}

# ==============================================================================
# RUNTIME PERSISTENCE & SESSION STATE
# ==============================================================================
var hero_progress: Dictionary = {}
var best_stars: Dictionary = {}

# Active run selections (read/written by Title, Lobby, and World scenes)
var selected_stage: int = 1
var p1_hero: String = "koala"
var p2_hero: String = "kangaroo"
var selected_deck: Array = ["frog", "dragon", "slime", "turtle"]
var is_two_player: bool = true


func _ready() -> void:
	load_all_progress()


func load_all_progress() -> void:
	load_hero_progress()
	load_best_stars()


# ==============================================================================
# HERO PROGRESSION & SKILL TREE API
# ==============================================================================
func xp_required(lv: int) -> int:
	if lv >= MAX_HERO_LEVEL:
		return 0
	match lv:
		1:
			return 120
		2:
			return 220
		3:
			return 360
		4:
			return 540
		_:
			return 120 + maxi(0, lv - 1) * 140


func _default_hero_progress(hid: String) -> Dictionary:
	var skills_map: Dictionary = {}
	if HERO_CATALOG.has(hid):
		var hero_def: Dictionary = HERO_CATALOG[hid]
		var skill_list: Array = hero_def["skills"]
		for sk in skill_list:
			var sid: String = String(sk["id"])
			skills_map[sid] = 0
	return {
		"level": 1,
		"xp": 0,
		"points": HERO_STARTER_POINTS,
		"skills": skills_map
	}


func _sanitize_hero_progress(hid: String, raw: Dictionary) -> Dictionary:
	var base: Dictionary = _default_hero_progress(hid)
	var lv: int = clampi(int(raw.get("level", 1)), 1, MAX_HERO_LEVEL)
	var xp_val: int = maxi(0, int(raw.get("xp", 0)))
	var total_budget: int = HERO_STARTER_POINTS + (lv - 1) * HERO_POINTS_PER_LEVEL

	var raw_skills: Dictionary = {}
	if raw.get("skills") is Dictionary:
		raw_skills = raw["skills"]

	var clean_skills: Dictionary = base["skills"]
	var spent: int = 0
	if HERO_CATALOG.has(hid):
		var hero_def: Dictionary = HERO_CATALOG[hid]
		var skill_list: Array = hero_def["skills"]
		for sk in skill_list:
			var sid: String = String(sk["id"])
			var max_lv: int = int(sk.get("max_lv", 3))
			var s_lv: int = clampi(int(raw_skills.get(sid, 0)), 0, max_lv)
			if spent + s_lv > total_budget:
				s_lv = maxi(0, total_budget - spent)
			clean_skills[sid] = s_lv
			spent += s_lv

	return {
		"level": lv,
		"xp": xp_val if lv < MAX_HERO_LEVEL else 0,
		"points": maxi(0, total_budget - spent),
		"skills": clean_skills
	}


func get_hero_progress(hid: String) -> Dictionary:
	if not HERO_CATALOG.has(hid):
		return _default_hero_progress("koala")
	if not hero_progress.has(hid):
		hero_progress[hid] = _default_hero_progress(hid)
	return hero_progress[hid]


func get_skill_def(hid: String, sid: String) -> Dictionary:
	if not HERO_CATALOG.has(hid):
		return {}
	var hero_def: Dictionary = HERO_CATALOG[hid]
	var skill_list: Array = hero_def["skills"]
	for sk in skill_list:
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
	for sk in skill_list:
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
		"xp_next": xp_required(cur_lv)
	}


func load_hero_progress() -> void:
	hero_progress.clear()
	var parsed: Dictionary = _read_json_dict(HERO_SAVE_PATH)
	for hid in HERO_IDS:
		var hid_str: String = String(hid)
		if parsed.has(hid_str) and parsed[hid_str] is Dictionary:
			hero_progress[hid_str] = _sanitize_hero_progress(hid_str, parsed[hid_str])
		else:
			hero_progress[hid_str] = _default_hero_progress(hid_str)


func save_hero_progress() -> void:
	_write_json_dict(HERO_SAVE_PATH, hero_progress)


# ==============================================================================
# STAGE STARS PERSISTENCE API
# ==============================================================================
func get_best_stars(stage_id: int) -> int:
	var key: String = str(stage_id)
	if best_stars.has(key):
		return clampi(int(best_stars[key]), 0, 3)
	if best_stars.has(stage_id):
		return clampi(int(best_stars[stage_id]), 0, 3)
	return 0


func save_best_stars(stage_id: int, stars: int) -> void:
	var clamped: int = clampi(stars, 0, 3)
	var prev: int = get_best_stars(stage_id)
	var key: String = str(stage_id)
	best_stars[key] = maxi(prev, clamped)
	_write_json_dict(STARS_SAVE_PATH, best_stars)


func get_total_stars() -> int:
	var total: int = 0
	for sid in STAGE_IDS:
		total += get_best_stars(int(sid))
	return total


func load_best_stars() -> void:
	best_stars.clear()
	var parsed: Dictionary = _read_json_dict(STARS_SAVE_PATH)
	for sid in STAGE_IDS:
		var key: String = str(sid)
		best_stars[key] = clampi(int(parsed.get(key, 0)), 0, 3)


# ==============================================================================
# CATALOG & STAGE LOOKUP HELPERS
# ==============================================================================
func get_hero(hid: String) -> Dictionary:
	return HERO_CATALOG.get(hid, HERO_CATALOG["koala"])


func get_critter(cid: String) -> Dictionary:
	return CRITTER_CATALOG.get(cid, CRITTER_CATALOG["frog"])


func get_enemy(eid: String) -> Dictionary:
	return ENEMY_SPECS.get(eid, ENEMY_SPECS["grunt"])


func get_stage(stage_id: int) -> Dictionary:
	return STAGES.get(stage_id, STAGES[1])


func is_point_on_island(stage_id: int, pos: Vector3) -> bool:
	var stage: Dictionary = get_stage(stage_id)
	var islands: Array = stage["islands"]
	for isl in islands:
		if pos.x >= float(isl["min_x"]) and pos.x <= float(isl["max_x"]) and pos.z >= float(isl["min_z"]) and pos.z <= float(isl["max_z"]):
			return true
	return false


func is_point_in_chasm(stage_id: int, pos: Vector3) -> bool:
	var stage: Dictionary = get_stage(stage_id)
	var chasms: Array = stage["chasm_zones"]
	for ch in chasms:
		if pos.x >= float(ch["min_x"]) and pos.x <= float(ch["max_x"]) and pos.z >= float(ch["min_z"]) and pos.z <= float(ch["max_z"]):
			return true
	return false


func is_point_on_ice(stage_id: int, pos: Vector3) -> bool:
	var stage: Dictionary = get_stage(stage_id)
	var iz = stage.get("ice_zone")
	if iz == null or not (iz is Dictionary):
		return false
	return pos.x >= float(iz["min_x"]) and pos.x <= float(iz["max_x"]) and pos.z >= float(iz["min_z"]) and pos.z <= float(iz["max_z"])


# ==============================================================================
# JSON FILE IO HELPERS
# ==============================================================================
func _read_json_dict(path: String) -> Dictionary:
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


func _write_json_dict(path: String, data: Dictionary) -> void:
	var file: FileAccess = FileAccess.open(path, FileAccess.WRITE)
	if file == null:
		return
	file.store_string(JSON.stringify(data, "\t"))
	file.close()
