class_name UpgradeCatalog
extends RefCounted
## Inter-wave co-op upgrade card catalog offered between defense waves.

# === INTER-WAVE UPGRADE CARDS ===
const UPGRADES: Array = [
	{
		"id": "gold",
		"title": "🪙 双人奖金 (+100G)",
		"desc": "立即进账 100G，马上召唤重炮或升 Lv.3！",
		"effect": "gold",
		"value": 100.0,
	},
	{
		"id": "wok",
		"title": "🍳 猛火炒锅 (+60%速度)",
		"desc": "爆炒超级辣更快出锅，接力节奏拉满！",
		"effect": "cook_speed",
		"value": 1.6,
	},
	{
		"id": "speed",
		"title": "👟 疾风护符 (+18%移速)",
		"desc": "双英雄移速与隔河抛投距离大幅提升！",
		"effect": "speed_and_throw",
		"value": 1.18,
	},
]
