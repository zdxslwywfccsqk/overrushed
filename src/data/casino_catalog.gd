class_name CasinoCatalog
extends RefCounted
## Immutable catalog of OverRushed v4.2 10-Gem 3-Reel Slot Machine symbols
## (tangible on-field power swings + Thanks for Playing miss) and Lucky Arcade outcomes.

# === 10-GEM 3-REEL SLOT MACHINE SYMBOLS ===
const SLOT_SYMBOLS: Array = [
	{
		"id": "damage",
		"icon": "⚔️",
		"name": "全塔强攻",
		"color": Color(0.96, 0.30, 0.34, 1.0),
		"single_desc": "所有防御塔攻击力 +30%！",
		"pair_desc": "所有防御塔攻击力 +30%！",
		"jackpot_desc": "777三连！所有防御塔攻击力 +60%！",
	},
	{
		"id": "build_towers",
		"icon": "🏠",
		"name": "空降塔群",
		"color": Color(0.32, 0.86, 0.56, 1.0),
		"single_desc": "在空地基免费建造 2 座 Lv.2 防御塔！",
		"pair_desc": "在空地基免费建造 2 座 Lv.2 防御塔！",
		"jackpot_desc": "777三连！在空地基免费建造 3 座 Lv.3 防御塔！",
	},
	{
		"id": "upgrade_towers",
		"icon": "👑",
		"name": "全塔升星",
		"color": Color(0.76, 0.44, 1.0, 1.0),
		"single_desc": "场上随机 2 座防御塔免费 +1 级！",
		"pair_desc": "场上随机 2 座防御塔免费 +1 级！",
		"jackpot_desc": "777三连！全场所有可升级防御塔统一 +1 级！",
	},
	{
		"id": "haste",
		"icon": "⚡",
		"name": "极速满弹",
		"color": Color(0.28, 0.84, 1.0, 1.0),
		"single_desc": "所有防御塔攻速 +30% & 全塔瞬间满弹！",
		"pair_desc": "所有防御塔攻速 +30% & 全塔瞬间满弹！",
		"jackpot_desc": "777三连！所有防御塔攻速 +55% & 全塔合体超载满弹！",
	},
	{
		"id": "gold_rush",
		"icon": "💰",
		"name": "金库狂潮",
		"color": Color(1.0, 0.82, 0.24, 1.0),
		"single_desc": "立刻获得 +260G & 树屋恢复 +2 HP！",
		"pair_desc": "立刻获得 +260G & 树屋恢复 +2 HP！",
		"jackpot_desc": "777三连！立刻获得 +520G & 树屋 +3 HP & 返 4💎！",
	},
	{
		"id": "miss",
		"icon": "💨",
		"name": "谢谢惠顾",
		"color": Color(0.56, 0.54, 0.64, 1.0),
		"single_desc": "谢谢惠顾！这次手气差了一点点，下次一定出大奖！",
		"pair_desc": "谢谢惠顾！这次手气差了一点点，下次一定出大奖！",
		"jackpot_desc": "谢谢惠顾！三连空包，快去建幸运摇钱屋转运！",
	},
]

# === LUCKY ARCADE HOUSE WEIGHTED OUTCOMES (50G) ===
const ARCADE_OUTCOMES: Array = [
	{
		"id": "gold_jackpot",
		"weight": 22,
		"icon": "🪙",
		"title": "🪙 幸运金库大爆击!",
		"color": Color(1.0, 0.84, 0.24, 1.0),
		"desc": "金库喷涌 110~165G 闪亮金币！",
	},
	{
		"id": "gem_fountain",
		"weight": 30,
		"icon": "💎",
		"title": "💎 晶钻喷泉喷发!",
		"color": Color(0.32, 0.88, 1.0, 1.0),
		"desc": "喷泉迸发 +3~5 💎 晶钻！",
	},
	{
		"id": "village_frenzy",
		"weight": 18,
		"icon": "⚡",
		"title": "⚡ 全村狂欢满弹!",
		"color": Color(1.0, 0.58, 0.18, 1.0),
		"desc": "全村屋舍塔瞬间满弹 + 10 秒全村极速狂欢与英雄加速！",
	},
	{
		"id": "free_tower",
		"weight": 18,
		"icon": "🏠",
		"title": "🏠 天降 Lv.2 神秘防御塔!",
		"color": Color(0.76, 0.48, 1.0, 1.0),
		"desc": "在最近空屋舍地基免费建起一座 Lv.2 神秘防御塔！",
	},
	{
		"id": "treasure_pebble",
		"weight": 12,
		"icon": "💎",
		"title": "💎 刷出送财宝石石精!",
		"color": Color(0.42, 0.96, 0.62, 1.0),
		"desc": "退还 25G，并召唤无害的送财宝石石精（击碎爆 60G + 3💎）！",
	},
]
