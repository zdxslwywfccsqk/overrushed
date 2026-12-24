class_name CasinoCatalog
extends RefCounted
## Immutable catalog of 3-reel Gem Slot Machine symbols and Lucky Arcade weighted outcomes.

# === 3-REEL GEM SLOT MACHINE SYMBOLS ===
const SLOT_SYMBOLS: Array = [
	{
		"id": "damage",
		"icon": "⚔️",
		"name": "狂暴尖牙",
		"color": Color(0.96, 0.30, 0.34, 1.0),
		"single_desc": "全塔伤害 +12%",
		"pair_desc": "全塔伤害 +25%",
		"jackpot_desc": "777三连！全塔伤害 +55%！",
	},
	{
		"id": "haste",
		"icon": "⚡",
		"name": "极速风车",
		"color": Color(0.28, 0.84, 1.0, 1.0),
		"single_desc": "全塔攻速 +10%",
		"pair_desc": "全塔攻速 +22%",
		"jackpot_desc": "777三连！全塔攻速 +48%！",
	},
	{
		"id": "greed",
		"icon": "🪙",
		"name": "黄金橡果",
		"color": Color(1.0, 0.82, 0.24, 1.0),
		"single_desc": "杀怪金币 +15% 并赠 40G",
		"pair_desc": "杀怪金币 +35% 且建塔9折",
		"jackpot_desc": "777三连！杀怪双倍金币 + 赠送 150G！",
	},
	{
		"id": "feast",
		"icon": "🌶️",
		"name": "满弹盛宴",
		"color": Color(1.0, 0.56, 0.18, 1.0),
		"single_desc": "爆炒提速 25% + 全塔补弹",
		"pair_desc": "爆炒提速 50% + 全村塔瞬间满弹",
		"jackpot_desc": "777三连！全村合体超载满弹 + 攻速 +20%！",
	},
	{
		"id": "crown",
		"icon": "👑",
		"name": "工匠晋升",
		"color": Color(0.76, 0.44, 1.0, 1.0),
		"single_desc": "全村屋舍塔补弹 + 赠 60G",
		"pair_desc": "随机免费升级 1 座塔（无塔则 +100G）",
		"jackpot_desc": "777三连！随机连升 2 座塔 + 返 1 晶钻！",
	},
	{
		"id": "meteor",
		"icon": "☄️",
		"name": "星陨净世",
		"color": Color(0.42, 0.94, 0.58, 1.0),
		"single_desc": "星陨轰击全图石精",
		"pair_desc": "天降星陨重创全图石精 + 树屋回 1 血",
		"jackpot_desc": "777三连！超级星陨清场 + 树屋回 2 血！",
	},
]

# === LUCKY ARCADE HOUSE WEIGHTED OUTCOMES (50G) ===
const ARCADE_OUTCOMES: Array = [
	{
		"id": "gold_jackpot",
		"weight": 24,
		"icon": "🪙",
		"title": "🪙 幸运金库大爆击!",
		"color": Color(1.0, 0.84, 0.24, 1.0),
		"desc": "金库喷涌 110~165G 闪亮金币！",
	},
	{
		"id": "gem_fountain",
		"weight": 26,
		"icon": "💎",
		"title": "💎 晶钻喷泉喷发!",
		"color": Color(0.32, 0.88, 1.0, 1.0),
		"desc": "喷泉迸发 +2~4 💎 晶钻！",
	},
	{
		"id": "village_frenzy",
		"weight": 20,
		"icon": "⚡",
		"title": "⚡ 全村狂欢满弹!",
		"color": Color(1.0, 0.58, 0.18, 1.0),
		"desc": "全村屋舍塔瞬间满弹 + 10 秒全村极速狂欢与英雄加速！",
	},
	{
		"id": "free_tower",
		"weight": 18,
		"icon": "🏠",
		"title": "🏠 天降 Lv.2 神秘屋舍塔!",
		"color": Color(0.76, 0.48, 1.0, 1.0),
		"desc": "在最近空屋舍地基免费建起一座 Lv.2 神秘小动物炮塔！",
	},
	{
		"id": "treasure_pebble",
		"weight": 12,
		"icon": "💎",
		"title": "💎 刷出送财宝石石精!",
		"color": Color(0.42, 0.96, 0.62, 1.0),
		"desc": "退还 25G，并召唤无害的送财宝石石精（击碎爆 120G + 2💎）！",
	},
]
