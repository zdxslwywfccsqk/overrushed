class_name MatchContext
extends RefCounted
## Shared runtime container for an active match so gameplay systems remain
## cleanly decoupled from scene-tree controllers and UI views.
## Layer: Gameplay (Level 0 — depends only on NavigationSystem).


# === DEPENDENCIES ===

const NavigationSystemRef = preload("res://src/gameplay/navigation_system.gd")


# === PUBLIC MEMBERS ===

var state: Dictionary = {}
var entities_root: Node3D = null
var vfx_root: Node3D = null
var altar_preview_root: Node3D = null
var vfx: Variant = null
var next_id: int = 1

## Callbacks wired by GameController:
## - on_floater(x: float, z: float, text: String, col: Color, font_sz: int)
## - on_wave_banner(title: String, subtitle: String)
## - on_open_upgrade(bonus_gold: int)
## - on_open_slot_machine(p: Dictionary, roll: Dictionary)
## - on_end_game(won: bool)
var on_floater: Callable = Callable()
var on_wave_banner: Callable = Callable()
var on_open_upgrade: Callable = Callable()
var on_open_slot_machine: Callable = Callable()
var on_open_tower_workshop: Callable = Callable()
var on_end_game: Callable = Callable()


# === PUBLIC API ===

## Allocates a monotonically increasing entity ID for the current match.
func alloc_id() -> int:
	var id_val: int = next_id
	next_id += 1
	return id_val


## Emits floating world-space feedback text through the UI callback.
func add_floater(x: float, z: float, text: String, col: Color = Color(1.0, 0.96, 0.88), font_sz: int = 16) -> void:
	if on_floater.is_valid():
		on_floater.call(x, z, text, col, font_sz)


## Displays the wave announcement banner through the UI callback.
func show_wave_banner(title: String, subtitle: String) -> void:
	if on_wave_banner.is_valid():
		on_wave_banner.call(title, subtitle)


## Triggers the inter-wave upgrade modal through the UI callback.
func open_upgrade(bonus_gold: int) -> void:
	if on_open_upgrade.is_valid():
		on_open_upgrade.call(bonus_gold)


## Triggers the 3-reel Gem Slot Machine modal through the UI callback.
func open_slot_machine(p: Dictionary, roll: Dictionary) -> void:
	if on_open_slot_machine.is_valid():
		on_open_slot_machine.call(p, roll)


## Triggers the 0.2x bullet-time Tower Workshop modal (Lv.4 branch choice / branch skills & Lv.5).
func open_tower_workshop(p: Dictionary, c: Dictionary) -> void:
	if on_open_tower_workshop.is_valid():
		on_open_tower_workshop.call(p, c)


## Increments the match crystal gem balance and emits a sparkling cyan floater.
func add_gems(amt: int, x: float = 0.0, z: float = 0.0, reason: String = "") -> void:
	if amt <= 0:
		return
	state["gems"] = int(state.get("gems", 0)) + amt
	spawn_particles(x, z, Color(0.32, 0.92, 1.0), 10)
	var msg: String = ("+%d💎 %s" % [amt, reason]).strip_edges()
	add_floater(x, z, msg, Color(0.32, 0.92, 1.0), 17)


## Triggers end-of-match flow (victory or defeat) through the UI callback.
func end_game(won: bool) -> void:
	if on_end_game.is_valid():
		on_end_game.call(won)


## Null-safe VFX helper: spawns a burst of 3D particles via VfxManager.
func spawn_particles(x: float, z: float, col: Color, count: int = 10) -> void:
	if vfx != null and vfx.has_method("spawn_particles"):
		vfx.spawn_particles(x, z, col, count)


## Null-safe VFX helper: spawns an expanding 3D shockwave ring via VfxManager.
func spawn_shock_ring(x: float, z: float, max_r: float, col: Color, dur: float = 0.45) -> void:
	if vfx != null and vfx.has_method("spawn_shock_ring"):
		vfx.spawn_shock_ring(x, z, max_r, col, dur)


## Null-safe VFX helper: spawns a vertical lightning pillar via VfxManager.
func spawn_lightning_bolt(x: float, z: float, col: Color = Color(1.0, 0.85, 0.35)) -> void:
	if vfx != null and vfx.has_method("spawn_lightning_bolt"):
		vfx.spawn_lightning_bolt(x, z, col)


## Grants XP to a hero and triggers level-up audio, particles, and floater.
func award_xp(p: Dictionary, amt: int) -> void:
	var hero_id: String = String(p.get("hero_id", ""))
	if hero_id == "":
		return
	var res: Dictionary = GameData.grant_hero_xp(hero_id, amt)
	if bool(res.get("leveled_up", false)):
		SoundFX.play("levelup")
		var px: float = float(p.get("x", 0.0))
		var pz: float = float(p.get("z", 0.0))
		spawn_particles(px, pz, Color(1.0, 0.85, 0.35), 16)
		add_floater(
			px,
			pz,
			"⭐ %s 升至 Lv.%d! +2 技能点" % [String(p.get("name", "")), int(res.get("new_level", 1))],
			Color(1.0, 0.85, 0.35),
			18
		)


## Synchronizes a player's 3D held-item and pouch-item visual attachments.
func sync_player_hold_visual(p: Dictionary) -> void:
	var node_v: Variant = p.get("node", null)
	if not is_instance_valid(node_v):
		return
	var node: Node3D = node_v
	var awake: Node = node.get_node_or_null("AwakeGroup")
	if awake == null:
		return

	var hold_anchor: Node = awake.get_node_or_null("HoldAnchor")
	if hold_anchor != null:
		_clear_children(hold_anchor)
		var holding_v: Variant = p.get("holding", null)
		if holding_v is Dictionary:
			var holding: Dictionary = holding_v
			if String(holding.get("type", "")) == "item":
				var it_node: Node3D = ModelFactory.create_item_node(String(holding.get("kind", "")))
				it_node.scale = Vector3.ONE * 1.05
				hold_anchor.add_child(it_node)

	var pouch_anchor: Node = awake.get_node_or_null("PouchAnchor")
	if pouch_anchor != null:
		_clear_children(pouch_anchor)
		var pouch_kind: String = String(p.get("pouch", ""))
		if pouch_kind != "":
			var pn: Node3D = ModelFactory.create_item_node(pouch_kind)
			pn.scale = Vector3.ONE * 0.68
			pouch_anchor.add_child(pn)


## Spawns a pickupable item on the nearest island surface and registers it in state.
func spawn_ground_item(kind: String, x: float, z: float, relay_owner: int = 0) -> Dictionary:
	var pt: Vector2 = NavigationSystemRef.clamp_to_nearest_island(state, x, z, 0.7)
	var node: Node3D = ModelFactory.create_item_node(kind)
	node.position = Vector3(pt.x, 0.10, pt.y)
	if is_instance_valid(entities_root):
		entities_root.add_child(node)
	var item: Dictionary = {
		"id": alloc_id(),
		"kind": kind,
		"x": pt.x,
		"z": pt.y,
		"relay_owner": relay_owner,
		"relay_timer": 1.8 if relay_owner > 0 else 0.0,
		"node": node,
	}
	var loose_items: Array = state.get("loose_items", [])
	loose_items.append(item)
	return item


## Removes a ground item from state and frees its 3D scene node.
func remove_ground_item(it: Dictionary) -> void:
	var node_v: Variant = it.get("node", null)
	if is_instance_valid(node_v):
		(node_v as Node).queue_free()
	var loose_items: Array = state.get("loose_items", [])
	loose_items.erase(it)


## Returns a stolen critter to the first unoccupied turret pad, or safely onto an island.
## Placed on MatchContext so CombatSystem can rescue critters without preloading TurretSystem.
func rescue_critter_to_pad(c: Dictionary, near_p: Variant = null) -> void:
	c["stolen_by"] = ""
	c["carried_by"] = ""
	var stage: Dictionary = state.get("stage", {})
	var is_road: bool = String(c.get("kind", "")) == "turtle"
	var target_pads: Array = stage.get("road_pads", []) if is_road else stage.get("turret_pads", [])
	var critters: Array = state.get("critters", [])
	for pad_v in target_pads:
		var pad: Dictionary = pad_v
		var pad_id: String = String(pad.get("id", ""))
		var occ: bool = false
		for o_v in critters:
			var o: Dictionary = o_v
			if o != c and String(o.get("pad_id", "")) == pad_id:
				occ = true
				break
		if not occ:
			var pv: Vector3 = pad["pos"]
			c["x"] = pv.x
			c["z"] = pv.z
			c["pad_id"] = pad_id
			add_floater(pv.x, pv.z, "✨ 防御塔夺回来了!", Color(0.50, 0.93, 0.60), 16)
			return

	var fx: float = float((near_p as Dictionary).get("x", 0.0)) if near_p is Dictionary else 0.0
	var fz: float = float((near_p as Dictionary).get("z", 0.0)) if near_p is Dictionary else 0.0
	var pt: Vector2 = NavigationSystemRef.clamp_to_nearest_island(state, fx, fz, 0.8)
	c["x"] = pt.x
	c["z"] = pt.y
	c["pad_id"] = ""


# === PRIVATE HELPERS ===

func _clear_children(node: Node) -> void:
	for ch in node.get_children():
		ch.queue_free()
