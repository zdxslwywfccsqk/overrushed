class_name CombatSystem
extends RefCounted
## Wave scheduling, enemy spawning/AI, Boss co-op shields & abilities,
## homing/AoE projectiles, damage resolution, trees, and win/loss progression.
## Layer: Gameplay (Level 1 — depends only on MatchContext).


# === DEPENDENCIES ===

const MatchContextRef = preload("res://src/gameplay/match_context.gd")


# === CONSTANTS ===

const PROJECTILE_COLORS: Dictionary = {
	"seed": Color(0.50, 0.93, 0.60),
	"spicy_seed": Color(1.0, 0.62, 0.16),
	"rainbow_seed": Color(1.0, 0.42, 0.56),
	"raw_fire": Color(1.0, 0.48, 0.30),
	"super_fire": Color(1.0, 0.28, 0.18),
	"combo_fire": Color(1.0, 0.85, 0.30),
	"frost_blob": Color(0.28, 0.80, 0.92),
	"acid_blob": Color(0.68, 0.85, 0.12),
	"dual_blob": Color(0.75, 0.52, 0.98),
	"gold_cannon": Color(1.0, 0.82, 0.28),
	"carrot": Color(1.0, 0.52, 0.12),
	"glove": Color(0.92, 0.24, 0.28),
	"venom_dart": Color(0.18, 0.86, 0.76),
	"venom_bomb": Color(0.12, 0.76, 0.68),
	"koala_bolt": Color(1.0, 0.76, 0.62),
	"rabbit_card": Color(1.0, 0.86, 0.24),
	"plat_dart": Color(0.14, 0.94, 0.90),
	"kang_wave": Color(1.0, 0.28, 0.22),
}

const PROJECTILE_RADII: Dictionary = {
	"koala_bolt": 0.22,
	"rabbit_card": 0.23,
	"plat_dart": 0.18,
	"kang_wave": 0.28,
}

const MAP_MIN_X: float = -29.5
const MAP_MAX_X: float = 29.5
const MAP_MIN_Z: float = -17.0
const MAP_MAX_Z: float = 17.0
const SUBWAVE_COUNT: int = 3
const SUBWAVE_INTERVAL_SEC: float = 10.0


# === PUBLIC API ===

## Computes progressive non-boss HP gradient by wave (0-based) and stage (1-based).
## Stage 1 Wave 1 is 1.0x; scales smoothly across up to 20 waves without exploding late-game HP.
static func get_wave_hp_multiplier(wave_idx: int, stage_id: int) -> float:
	var w: float = float(maxi(0, wave_idx))
	var wave_mult: float = 1.0 + 0.18 * w + 0.025 * w * w
	var stage_mult: float = 1.0 + 0.06 * float(maxi(0, stage_id - 1))
	return wave_mult * stage_mult


## Per-stage kill bounty pacing so every stage (5 to 20 waves) yields enough gold to max ~60% of all map pads.
static func get_stage_gold_pacing(stage_id: int) -> float:
	match stage_id:
		1:
			return 1.00
		2:
			return 0.56
		3:
			return 0.50
		4:
			return 0.46
		5:
			return 0.34
		6:
			return 0.29
		7:
			return 0.26
		8:
			return 0.24
		9:
			return 0.22
		10:
			return 0.20
		11:
			return 0.18
		12:
			return 0.16
		_:
			return 0.22


## Initializes wave spawn timeline and triggers the wave banner announcement.
static func start_wave(ctx: MatchContextRef, wave_idx: int) -> void:
	var state: Dictionary = ctx.state
	state["wave_index"] = wave_idx
	state["wave_timer"] = 0.0
	state["wave_cleared_waiting"] = false
	state["next_wave_timer"] = 0.0
	state["banner_timer"] = 4.6

	var stage: Dictionary = state.get("stage", {})
	var waves: Array = stage.get("waves", [])
	var w: Dictionary = waves[wave_idx]
	var list: Array = []
	var groups: Array = w.get("groups", [])
	for grp_v in groups:
		var grp: Dictionary = grp_v
		var cnt: int = int(grp.get("count", 0))
		var iv: float = float(grp.get("interval", 1.0))
		var dly: float = float(grp.get("delay", 0.0))
		var lane_spec: String = String(grp.get("lane", "top"))
		var kind: String = String(grp.get("type", "grunt"))
		var edef: Dictionary = GameData.get_enemy(kind)
		var passes: int = 1 if bool(edef.get("is_boss", false)) else SUBWAVE_COUNT
		for sub_i in range(passes):
			var sub_offset: float = float(sub_i) * SUBWAVE_INTERVAL_SEC
			for i in range(cnt):
				var ln: String = lane_spec
				if ln == "both":
					ln = "top" if i % 2 == 0 else "bot"
				elif ln == "all":
					var lane_idx: int = i % 3
					ln = "top" if lane_idx == 0 else ("mid" if lane_idx == 1 else "bot")
				list.append({"t": sub_offset + dly + float(i) * iv, "lane": ln, "kind": kind})

	state["wave_spawns"] = list
	state["subwave_announced"] = 1
	var flags: Array = []
	flags.resize(list.size())
	flags.fill(false)
	state["spawned_flags"] = flags
	var sid: int = int(state.get("stage_id", 1))
	var grad: float = get_wave_hp_multiplier(wave_idx, sid)
	var grad_tag: String = " · 石精强度 ×%.2f" % grad if (wave_idx > 0 or sid > 1) else ""
	ctx.show_wave_banner(
		"第 %d / %d 波 · %s（3 轮连袭%s）" % [wave_idx + 1, waves.size(), String(w.get("title", "")), grad_tag],
		String(w.get("banner", ""))
	)


## Spawns an enemy from a wave spec entry and attaches its 3D rig to entities_root.
static func spawn_enemy(ctx: MatchContextRef, spec: Dictionary) -> void:
	var state: Dictionary = ctx.state
	var stage: Dictionary = state.get("stage", {})
	var lane: String = String(spec.get("lane", "top"))
	var path: Array = spec.get("path", []) as Array if (spec.has("path") and spec["path"] is Array) else _resolve_lane_path(stage, lane)
	if path.is_empty():
		return
	var kind: String = String(spec.get("kind", "grunt"))
	var def: Dictionary = GameData.get_enemy(kind)
	var is_boss: bool = bool(def.get("is_boss", false))
	var wave_idx: int = maxi(0, int(state.get("wave_index", 0)))
	var stage_id: int = maxi(1, int(state.get("stage_id", 1)))
	var diff_mult: float = float(state.get("enemy_hp_mult", 1.0))

	var hp: float
	var eff_armor: float = float(def.get("armor", 0.0))
	var eff_speed: float = float(def.get("speed", 2.0))
	if is_boss:
		var boss_stage_mult: float = 1.0 + 0.06 * float(stage_id - 1)
		hp = round(float(def.get("hp", 21000.0)) * diff_mult * boss_stage_mult)
	else:
		var grad_mult: float = get_wave_hp_multiplier(wave_idx, stage_id)
		hp = round(float(def.get("hp", 75.0)) * diff_mult * grad_mult)
		if kind != "gem_pebble":
			eff_speed = eff_speed * (1.0 + minf(0.18, float(wave_idx) * 0.015))

	var node: Node3D = ModelFactory.create_enemy_node(kind)
	var p0: Vector3 = path[0]
	var sx: float = float(spec.get("x", p0.x))
	var sz: float = float(spec.get("z", p0.z))
	var start_wp: int = int(spec.get("wp", 1 if path.size() > 1 else 0))
	start_wp = clampi(start_wp, 0, path.size() - 1)
	node.position = Vector3(sx, 0.0, sz)
	if is_instance_valid(ctx.entities_root):
		ctx.entities_root.add_child(node)

	var init_dx: float = 1.0
	var init_dz: float = 0.0
	if path.size() >= 2:
		var target_p: Vector3 = path[start_wp]
		var d0x: float = target_p.x - sx
		var d0z: float = target_p.z - sz
		var d0_len: float = sqrt(d0x * d0x + d0z * d0z)
		if d0_len > 0.001:
			init_dx = d0x / d0_len
			init_dz = d0z / d0_len

	var bd_raw: Variant = stage.get("baby_dragon_pos", path[path.size() - 1])
	var bd_pos: Vector3 = bd_raw as Vector3 if bd_raw is Vector3 else (path[path.size() - 1] as Vector3)

	var enemies: Array = state.get("enemies", [])
	enemies.append({
		"id": "en_%d" % ctx.alloc_id(),
		"kind": kind,
		"lane": lane,
		"path": path,
		"home_pos": bd_pos,
		"wp": start_wp,
		"x": sx,
		"z": sz,
		"dx": init_dx,
		"dz": init_dz,
		"hp": hp,
		"max_hp": hp,
		"speed": eff_speed,
		"armor": eff_armor,
		"phys_res": float(def.get("phys_res", 0.0)),
		"elem_res": float(def.get("elem_res", 0.0)),
		"blast_res": float(def.get("blast_res", 0.0)),
		"move_layer": String(def.get("move_layer", "ground")),
		"burrowed": false,
		"burrow_timer": 2.6 if bool(def.get("can_burrow", false)) else 0.0,
		"burrow_used": false,
		"stealthed": bool(def.get("stealth", false)),
		"aegis_buffed": false,
		"ability_cd": 2.4,
		"turtle_dmg": float(def.get("turtle_dmg", 11.0)),
		"knockback_immune": bool(def.get("knockback_immune", false)),
		"ice_boost": bool(def.get("ice_boost", false)),
		"dmg_base": int(def.get("damage", 1)),
		"gold": int(def.get("gold", 15)) if (is_boss or kind == "gem_pebble") else maxi(6, int(round(float(def.get("gold", 15)) * get_stage_gold_pacing(stage_id)))),
		"xp": int(def.get("xp", 8)),
		"res_warn_cd": 0.0,
		"flying": bool(def.get("flying", false)),
		"is_boss": is_boss,
		"coop_shield_hp": 0.0,
		"coop_shield_max": float(def.get("coop_shield_max", 0.0)),
		"shield_cd": 5.5 if is_boss else 999.0,
		"frost_cd": 6.5,
		"snip_done": false,
		"vuln_timer": 0.0,
		"stun_timer": 0.0,
		"slow_timer": 0.0,
		"slow_amt": 0.0,
		"acid_timer": 0.0,
		"bounty_mark": false,
		"attack_cd": 0.0,
		"ability_done": false,
		"carrying_critter": null,
		"fleeing": false,
		"hit_flash": 0.0,
		"node": node,
	})


## Spawns a homing or AoE projectile targeting `target` with optional combat modifiers.
static func spawn_projectile(
	ctx: MatchContextRef,
	kind: String,
	x: float,
	z: float,
	target: Dictionary,
	dmg: float,
	opts: Dictionary = {}
) -> void:
	var c: Color = PROJECTILE_COLORS.get(kind, Color(1.0, 0.85, 0.35))
	var aoe: float = float(opts.get("aoe", 0.0))

	var mi: MeshInstance3D = MeshInstance3D.new()
	var sm: SphereMesh = SphereMesh.new()
	var default_radius: float = 0.32 if aoe >= 2.2 else 0.19
	sm.radius = float(PROJECTILE_RADII.get(kind, default_radius))
	sm.height = sm.radius * 2.0
	mi.mesh = sm
	mi.material_override = ModelFactory.make_toon_mat(c, {"emission": c, "emission_strength": 0.65})
	if kind == "rabbit_card":
		mi.scale = Vector3(1.15, 0.38, 1.35)
	elif kind == "plat_dart":
		mi.scale = Vector3(1.45, 0.72, 0.72)
	elif kind == "kang_wave":
		mi.scale = Vector3(1.25, 0.85, 1.25)
	mi.position = Vector3(x, 0.95, z)
	if is_instance_valid(ctx.vfx_root):
		ctx.vfx_root.add_child(mi)

	var projectiles: Array = ctx.state.get("projectiles", [])
	projectiles.append({
		"kind": kind,
		"x": x,
		"z": z,
		"tx": float(target.get("x", x)),
		"tz": float(target.get("z", z)),
		"target": target,
		"speed": float(opts.get("speed", 15.0)),
		"dmg": dmg,
		"aoe": aoe,
		"armor_bypass": float(opts.get("armor_bypass", 0.0)),
		"slow": float(opts.get("slow", 0.0)),
		"apply_acid": bool(opts.get("apply_acid", false)),
		"status_dur": float(opts.get("status_dur", 4.0)),
		"knockback": float(opts.get("knockback", 0.0)),
		"stun_dur": float(opts.get("stun_dur", 0.0)),
		"impact_ring": float(opts.get("impact_ring", 0.0)),
		"impact_color": opts.get("impact_color", c),
		"bounty_mark": bool(opts.get("bounty_mark", false)),
		"bounty_gold_bonus": float(opts.get("bounty_gold_bonus", 0.0)),
		"bounty_gem_chance": float(opts.get("bounty_gem_chance", 0.0)),
		"shatter_count": int(opts.get("shatter_count", 0)),
		"hp_pct_dmg": float(opts.get("hp_pct_dmg", 0.0)),
		"shield_mult": float(opts.get("shield_mult", 0.0)),
		"honey_vuln": float(opts.get("honey_vuln", 0.0)),
		"magma_dps": float(opts.get("magma_dps", 0.0)),
		"magma_dur": float(opts.get("magma_dur", 0.0)),
		"dmg_type": String(opts.get("dmg_type", "phys")),
		"hits_burrowed": bool(opts.get("hits_burrowed", false)),
		"is_combo_ammo": bool(opts.get("is_combo_ammo", false)),
		"is_hero_skill": bool(opts.get("is_hero_skill", false)),
		"node": mi,
	})


## Spawns a glowing 3D magma pool hazard left behind by Lava Hearth Cannon shots.
static func spawn_lava_zone(ctx: MatchContextRef, x: float, z: float, radius: float, dps: float, dur: float) -> void:
	var state: Dictionary = ctx.state
	var zones: Array = state.get("lava_zones", [])
	if zones.size() >= 12:
		var old_z: Dictionary = zones.pop_front()
		var old_n: Variant = old_z.get("node", null)
		if is_instance_valid(old_n):
			(old_n as Node).queue_free()

	var mi: MeshInstance3D = MeshInstance3D.new()
	var cm: CylinderMesh = CylinderMesh.new()
	cm.top_radius = radius
	cm.bottom_radius = radius * 1.04
	cm.height = 0.08
	cm.radial_segments = 20
	mi.mesh = cm
	mi.material_override = ModelFactory.make_alpha_mat(
		Color(1.0, 0.34, 0.08, 0.70),
		Color(1.0, 0.44, 0.08),
		1.55,
		true,
		false
	)
	mi.position = Vector3(x, 0.06, z)
	if is_instance_valid(ctx.vfx_root):
		ctx.vfx_root.add_child(mi)
	zones.append({
		"x": x,
		"z": z,
		"radius": radius,
		"dps": dps,
		"life": dur,
		"max_life": dur,
		"node": mi,
	})
	state["lava_zones"] = zones


## Computes the dynamic minimum X bound for enemy knockback across standard and expanded stages.
static func get_stage_min_x(state: Dictionary) -> float:
	var min_x: float = MAP_MIN_X
	var stage: Dictionary = state.get("stage", {})
	var spawns: Array = stage.get("spawns", [])
	for sp_v in spawns:
		if sp_v is Vector3:
			min_x = minf(min_x, maxf(MAP_MIN_X, (sp_v as Vector3).x - 1.0))
	var islands: Array = stage.get("islands", [])
	for isl_v in islands:
		var isl: Dictionary = isl_v
		min_x = minf(min_x, maxf(MAP_MIN_X, float(isl.get("min_x", MAP_MIN_X)) - 1.0))
	return clampf(min_x, MAP_MIN_X, MAP_MAX_X)


## Forces an underground burrowed enemy to surface and briefly stuns it.
static func surface_burrowed_enemy(ctx: MatchContextRef, e: Dictionary, reason: String = "🕳️ 震出地面!") -> void:
	if not bool(e.get("burrowed", false)):
		return
	e["burrowed"] = false
	e["burrow_timer"] = 4.8
	e["stun_timer"] = maxf(float(e.get("stun_timer", 0.0)), 1.6)
	var ex: float = float(e.get("x", 0.0))
	var ez: float = float(e.get("z", 0.0))
	SoundFX.play("bonk")
	ctx.spawn_particles(ex, ez, Color(0.84, 0.64, 0.34), 12)
	ctx.spawn_shock_ring(ex, ez, 2.2, Color(0.92, 0.72, 0.36), 0.30)
	ctx.add_floater(ex, ez, reason, Color(1.0, 0.84, 0.36), 16)


## Pushes an enemy backward along its own path vector (-dx, -dz), clamped to the 60x35 grand map.
static func apply_knockback(e: Dictionary, dist: float) -> void:
	if dist <= 0.0 or bool(e.get("fleeing", false)) or bool(e.get("knockback_immune", false)):
		return
	var dir_x: float = float(e.get("dx", 1.0))
	var dir_z: float = float(e.get("dz", 0.0))
	var d_len: float = sqrt(dir_x * dir_x + dir_z * dir_z)
	if d_len > 0.001:
		dir_x /= d_len
		dir_z /= d_len
	else:
		dir_x = 1.0
		dir_z = 0.0
	e["x"] = clampf(float(e.get("x", 0.0)) - dir_x * dist, MAP_MIN_X, MAP_MAX_X)
	e["z"] = clampf(float(e.get("z", 0.0)) - dir_z * dist, MAP_MIN_Z, MAP_MAX_Z)


## Applies damage to an enemy, routing through burrow immunity, Boss co-op shields,
## hardcore 3-type resistance (phys/elem/blast/true), Aegis aura, and vulnerability crits.
static func apply_damage(ctx: MatchContextRef, e: Dictionary, raw_dmg: float, opts: Dictionary = {}) -> void:
	if float(e.get("hp", 0.0)) <= 0.0:
		return

	var dmg_type: String = String(opts.get("dmg_type", "phys"))
	if bool(e.get("burrowed", false)):
		if bool(opts.get("hits_burrowed", false)) or dmg_type == "true":
			surface_burrowed_enemy(ctx, e)
		else:
			return

	var state: Dictionary = ctx.state
	if bool(e.get("is_boss", false)) and float(e.get("coop_shield_hp", 0.0)) > 0.0:
		var mult: float = 2.6 if bool(opts.get("is_combo_ammo", false)) else (
			1.4 if bool(opts.get("is_hero_skill", false)) else 0.12
		)
		var shield_override: float = float(opts.get("shield_mult", 0.0))
		if shield_override > mult:
			mult = shield_override
		e["coop_shield_hp"] = maxf(0.0, float(e["coop_shield_hp"]) - raw_dmg * mult)
		e["hit_flash"] = 0.14
		if float(e["coop_shield_hp"]) <= 0.0:
			e["vuln_timer"] = 6.5
			e["stun_timer"] = maxf(float(e.get("stun_timer", 0.0)), 3.5)
			state["gold"] = int(state.get("gold", 0)) + 60
			state["shake"] = 0.45
			SoundFX.play("coop_bell_sync")
			var ex: float = float(e.get("x", 0.0))
			var ez: float = float(e.get("z", 0.0))
			ctx.spawn_particles(ex, ez, Color(1.0, 0.85, 0.30), 22)
			ctx.add_floater(ex, ez, "💥 Boss 护盾碎裂!! 暴击易伤 6.5s +60G!", Color(1.0, 0.85, 0.30), 20)
		return

	var crit: float = 2.2 if float(e.get("vuln_timer", 0.0)) > 0.0 else 1.0
	var honey_mult: float = 1.0 + (
		float(e.get("honey_vuln_amt", 0.0)) if float(e.get("honey_vuln_timer", 0.0)) > 0.0 else 0.0
	)
	var eff_res: float = 0.0
	if dmg_type == "phys":
		eff_res = float(e.get("phys_res", 0.0))
	elif dmg_type == "elem":
		eff_res = float(e.get("elem_res", 0.0))
	elif dmg_type == "blast":
		eff_res = float(e.get("blast_res", 0.0))
	elif dmg_type == "true":
		eff_res = 0.0
	if dmg_type != "true":
		if eff_res <= 0.0:
			eff_res = float(e.get("armor", 0.0))
		if eff_res > 0.0:
			var w_bump: float = minf(0.03, float(maxi(0, int(state.get("wave_index", 0)))) * 0.004)
			eff_res = minf(0.95, eff_res + w_bump)
		if float(e.get("acid_timer", 0.0)) > 0.0:
			eff_res *= 0.70
		var bypass: float = clampf(float(opts.get("armor_bypass", 0.0)), 0.0, 1.0)
		if bypass > 0.0:
			eff_res *= (1.0 - bypass * 0.15)
		if eff_res >= 0.72 and float(e.get("res_warn_cd", 0.0)) <= 0.0:
			e["res_warn_cd"] = 2.4
			var wtxt: String = "🛡️ 高物抗!" if dmg_type == "phys" else ("⚡ 高魔抗!" if dmg_type == "elem" else "🔥 高炮抗!")
			var wcol: Color = Color(0.84, 0.90, 0.98) if dmg_type == "phys" else (Color(0.36, 0.94, 1.0) if dmg_type == "elem" else Color(1.0, 0.44, 0.30))
			ctx.add_floater(float(e.get("x", 0.0)), float(e.get("z", 0.0)) - 0.35, wtxt, wcol, 13)

	var aegis_mult: float = 0.60 if (bool(e.get("aegis_buffed", false)) and dmg_type != "true") else 1.0
	var dmg: float = maxf(2.0, round(raw_dmg * crit * honey_mult * (1.0 - eff_res) * aegis_mult))
	var hp_pct: float = float(opts.get("hp_pct_dmg", 0.0))
	if hp_pct > 0.0:
		var pct_cap: float = 180.0 if bool(e.get("is_boss", false)) else 260.0
		dmg += minf(pct_cap, float(e.get("max_hp", 100.0)) * hp_pct)
	e["hp"] = float(e["hp"]) - dmg
	e["hit_flash"] = 0.12


## Returns the highest-priority visible threat on the battlefield (poacher with critter > Boss > furthest along route).
static func find_most_dangerous_enemy(state: Dictionary) -> Dictionary:
	var best: Dictionary = {}
	var best_sc: float = -1e9
	var enemies: Array = state.get("enemies", [])
	for e_v in enemies:
		var e: Dictionary = e_v
		if bool(e.get("burrowed", false)) or bool(e.get("stealthed", false)):
			continue
		var sc: float = (5000.0 if e.get("carrying_critter", null) != null else 0.0) \
			+ (800.0 if bool(e.get("is_boss", false)) else 0.0) \
			+ _enemy_progress_score(e)
		if sc > best_sc:
			best_sc = sc
			best = e
	return best


## Returns the highest-priority targetable enemy within `rng` world units of (x, z).
static func find_enemy_in_range(state: Dictionary, x: float, z: float, rng: float) -> Dictionary:
	var best: Dictionary = {}
	var best_sc: float = -1e9
	var origin: Vector2 = Vector2(x, z)
	var enemies: Array = state.get("enemies", [])
	for e_v in enemies:
		var e: Dictionary = e_v
		if bool(e.get("burrowed", false)) or bool(e.get("stealthed", false)):
			continue
		var ex: float = float(e.get("x", 0.0))
		var ez: float = float(e.get("z", 0.0))
		if origin.distance_to(Vector2(ex, ez)) <= rng:
			var sc: float = 99999.0 if e.get("carrying_critter", null) != null else _enemy_progress_score(e)
			if sc > best_sc:
				best_sc = sc
				best = e
	return best


## Advances wave spawns, inter-wave breathers, eucalyptus trees, enemy AI/Boss abilities, projectiles, and win/loss checks.
static func update_combat(ctx: MatchContextRef, dt: float) -> void:
	var state: Dictionary = ctx.state
	if bool(state.get("wave_cleared_waiting", false)):
		state["next_wave_timer"] = float(state.get("next_wave_timer", 0.0)) - dt
		if float(state["next_wave_timer"]) <= 0.0:
			state["wave_cleared_waiting"] = false
			state["next_wave_timer"] = 0.0
			start_wave(ctx, int(state.get("wave_index", 0)) + 1)
	_update_wave_spawns(ctx, dt)
	_update_trees(state, dt)
	_update_lava_zones(ctx, dt)
	_update_enemies(ctx, dt)
	_update_projectiles(ctx, dt)
	_check_wave_and_end_state(ctx)


static func _update_lava_zones(ctx: MatchContextRef, dt: float) -> void:
	var state: Dictionary = ctx.state
	var zones: Array = state.get("lava_zones", [])
	if zones.is_empty():
		return
	var enemies: Array = state.get("enemies", [])
	var keep: Array = []
	for z_v in zones:
		var lz: Dictionary = z_v
		lz["life"] = float(lz.get("life", 0.0)) - dt
		if float(lz["life"]) <= 0.0:
			var n_v: Variant = lz.get("node", null)
			if is_instance_valid(n_v):
				(n_v as Node).queue_free()
			continue
		var origin: Vector2 = Vector2(float(lz["x"]), float(lz["z"]))
		var rad: float = float(lz.get("radius", 2.8))
		var tick_dmg: float = float(lz.get("dps", 30.0)) * dt
		for e_v in enemies:
			var e: Dictionary = e_v
			if float(e.get("hp", 0.0)) <= 0.0 or bool(e.get("flying", false)):
				continue
			if origin.distance_to(Vector2(float(e.get("x", 0.0)), float(e.get("z", 0.0)))) <= rad:
				e["hp"] = float(e["hp"]) - tick_dmg
		var n_v: Variant = lz.get("node", null)
		if is_instance_valid(n_v):
			var frac: float = clampf(float(lz["life"]) / maxf(0.1, float(lz.get("max_life", 4.0))), 0.0, 1.0)
			(n_v as Node3D).scale = Vector3(0.85 + 0.15 * frac, 1.0, 0.85 + 0.15 * frac)
		keep.append(lz)
	state["lava_zones"] = keep


# === PRIVATE HELPERS ===

static func _update_wave_spawns(ctx: MatchContextRef, dt: float) -> void:
	var state: Dictionary = ctx.state
	state["wave_timer"] = float(state.get("wave_timer", 0.0)) + dt
	var wave_timer: float = float(state["wave_timer"])
	var announced: int = int(state.get("subwave_announced", 1))
	if announced < SUBWAVE_COUNT and wave_timer >= float(announced) * SUBWAVE_INTERVAL_SEC:
		announced += 1
		state["subwave_announced"] = announced
		var w_num: int = int(state.get("wave_index", 0)) + 1
		SoundFX.play("alert")
		ctx.add_floater(
			0.0,
			-6.0,
			"🌊 第 %d 波 · 第 %d / %d 轮石精潮来袭!" % [w_num, announced, SUBWAVE_COUNT],
			Color(1.0, 0.84, 0.30),
			19
		)
	var wspawns: Array = state.get("wave_spawns", [])
	var sflags: Array = state.get("spawned_flags", [])
	for i in range(wspawns.size()):
		if not bool(sflags[i]):
			var spec: Dictionary = wspawns[i]
			if wave_timer >= float(spec.get("t", 0.0)):
				sflags[i] = true
				spawn_enemy(ctx, spec)


static func _update_trees(state: Dictionary, dt: float) -> void:
	var keep_trees: Array = []
	var trees: Array = state.get("trees", [])
	for tr_v in trees:
		var tr: Dictionary = tr_v
		tr["life"] = float(tr.get("life", 0.0)) - dt
		if float(tr["life"]) <= 0.0:
			var node_v: Variant = tr.get("node", null)
			if is_instance_valid(node_v):
				(node_v as Node).queue_free()
		else:
			keep_trees.append(tr)
	state["trees"] = keep_trees


static func _update_enemies(ctx: MatchContextRef, dt: float) -> void:
	var state: Dictionary = ctx.state
	var alive_en: Array = []
	var enemies: Array = state.get("enemies", [])
	var zen_timer: float = float(state.get("zen_domain_timer", 0.0))
	var zen_dps: float = float(state.get("zen_domain_dps", 0.0))
	var freeze_timer: float = float(state.get("time_freeze_timer", 0.0))
	var mods: Dictionary = state.get("mods", {})
	var gold_mult: float = float(mods.get("gold_mult", 1.0))
	var stage_id: int = int(state.get("stage_id", 1))
	state["pending_enemy_spawns"] = []

	# Pre-pass: gather Aegis Guard aura sources & Stealth detector positions
	var aegis_sources: Array[Vector2] = []
	for ag_v in enemies:
		var ag: Dictionary = ag_v
		if String(ag.get("kind", "")) == "aegis_guard" and float(ag.get("hp", 0.0)) > 0.0:
			aegis_sources.append(Vector2(float(ag.get("x", 0.0)), float(ag.get("z", 0.0))))

	var detectors: Array = []
	for c_v in state.get("critters", []):
		var c: Dictionary = c_v
		if String(c.get("pad_id", "")) == "" or String(c.get("stolen_by", "")) != "":
			continue
		if String(c.get("kind", "")) == "turtle" and not bool(c.get("grumpy", false)):
			detectors.append({"pos": Vector2(float(c.get("x", 0.0)), float(c.get("z", 0.0))), "r": 4.8})
		elif String(c.get("branch", "")) == "alchemy_mill":
			detectors.append({"pos": Vector2(float(c.get("x", 0.0)), float(c.get("z", 0.0))), "r": 6.2})
	for pl_v in state.get("players", []):
		var pl: Dictionary = pl_v
		if float(pl.get("sleep_timer", 0.0)) <= 0.0:
			detectors.append({"pos": Vector2(float(pl.get("x", 0.0)), float(pl.get("z", 0.0))), "r": 4.5})

	for e_v in enemies:
		var e: Dictionary = e_v
		e["hit_flash"] = maxf(0.0, float(e.get("hit_flash", 0.0)) - dt)
		e["res_warn_cd"] = maxf(0.0, float(e.get("res_warn_cd", 0.0)) - dt)
		e["slow_timer"] = maxf(0.0, float(e.get("slow_timer", 0.0)) - dt)
		e["vuln_timer"] = maxf(0.0, float(e.get("vuln_timer", 0.0)) - dt)
		e["honey_vuln_timer"] = maxf(0.0, float(e.get("honey_vuln_timer", 0.0)) - dt)
		if float(e.get("acid_timer", 0.0)) > 0.0:
			e["acid_timer"] = maxf(0.0, float(e["acid_timer"]) - dt)
			e["hp"] = float(e["hp"]) - 12.0 * dt
		if zen_timer > 0.0 and zen_dps > 0.0:
			e["hp"] = float(e["hp"]) - zen_dps * dt

		if float(e.get("hp", 0.0)) <= 0.0:
			_handle_enemy_death(ctx, e, gold_mult)
			continue

		# Aegis Guard 35% damage reduction aura check
		var e2: Vector2 = Vector2(float(e.get("x", 0.0)), float(e.get("z", 0.0)))
		var got_aegis: bool = false
		if String(e.get("kind", "")) != "aegis_guard":
			for asrc in aegis_sources:
				if e2.distance_to(asrc) <= 4.8:
					got_aegis = true
					break
		e["aegis_buffed"] = got_aegis

		# Jade Stealth reveal check (turtle / hero / alchemy_mill)
		if bool(e.get("stealthed", false)):
			for det_v in detectors:
				var det: Dictionary = det_v
				if e2.distance_to(det["pos"] as Vector2) <= float(det["r"]):
					e["stealthed"] = false
					SoundFX.play("magic")
					ctx.spawn_particles(e2.x, e2.y, Color(0.32, 1.0, 0.80), 10)
					ctx.add_floater(e2.x, e2.y, "👁️ 破隐显形!", Color(0.42, 1.0, 0.84), 15)
					break

		if float(e.get("stun_timer", 0.0)) > 0.0:
			e["stun_timer"] = float(e["stun_timer"]) - dt
			_sync_carried_critter(e)
			alive_en.append(e)
			continue

		_update_enemy_abilities(ctx, e, dt)
		if float(e.get("hp", 0.0)) <= 0.0:
			_handle_enemy_death(ctx, e, gold_mult)
			continue

		var fmult: float = (0.22 if freeze_timer > 0.0 else 1.0) * (0.55 if zen_timer > 0.0 else 1.0)
		var smult: float = (1.0 - float(e.get("slow_amt", 0.0)) if float(e.get("slow_timer", 0.0)) > 0.0 else 1.0) * fmult
		if bool(e.get("ice_boost", false)) and GameData.is_point_on_ice(stage_id, Vector3(e2.x, 0.0, e2.y)):
			smult *= 1.45

		if not bool(e.get("is_boss", false)) and not bool(e.get("flying", false)):
			if _is_blocked_by_tree_or_turtle(ctx, e, fmult, dt):
				if float(e.get("hp", 0.0)) <= 0.0:
					_handle_enemy_death(ctx, e, gold_mult)
					continue
				_sync_carried_critter(e)
				alive_en.append(e)
				continue

		var path: Array = e["path"]
		var wp_idx: int = int(e.get("wp", 1))
		var wp: Vector3 = path[wp_idx]
		var ex: float = float(e.get("x", 0.0))
		var ez: float = float(e.get("z", 0.0))
		var dx: float = wp.x - ex
		var dz: float = wp.z - ez
		var dist: float = sqrt(dx * dx + dz * dz)
		if dist < 0.35:
			wp_idx += 1
			e["wp"] = wp_idx
			if wp_idx >= path.size():
				var stolen_v: Variant = e.get("carrying_critter", null)
				var stage_d: Dictionary = state.get("stage", {})
				var fallback_pos: Vector3 = e.get("home_pos", path[path.size() - 1]) as Vector3
				var bd_raw: Variant = stage_d.get("baby_dragon_pos", fallback_pos)
				var bd_pos: Vector3 = bd_raw as Vector3 if bd_raw is Vector3 else fallback_pos
				if stolen_v is Dictionary:
					# Tower stolen & escaped: ZERO treehouse HP loss, and tower is permanently lost (not returned)!
					var stolen_c: Dictionary = stolen_v as Dictionary
					var critters_arr: Array = state.get("critters", [])
					critters_arr.erase(stolen_c)
					var sc_node: Variant = stolen_c.get("node", null)
					if is_instance_valid(sc_node):
						(sc_node as Node).queue_free()
					e["carrying_critter"] = null
					SoundFX.play("alert")
					ctx.add_floater(ex, ez, "🧲 防御塔被磁石石精偷走了!", Color(1.0, 0.52, 0.72), 18)
				else:
					var dmg_base: int = int(e.get("dmg_base", 1))
					if dmg_base > 0:
						state["base_hp"] = maxi(0, int(state.get("base_hp", 0)) - dmg_base)
						state["dragon_hurt_timer"] = 0.8
						state["shake"] = 0.35
						SoundFX.play("alert")
						ctx.add_floater(bd_pos.x, bd_pos.z, "🌳 树屋受损! -%d" % dmg_base, Color(1.0, 0.30, 0.42), 19)
					else:
						ctx.add_floater(bd_pos.x, bd_pos.z, "💎 送财小石精溜走了!", Color(0.45, 0.92, 1.0), 17)
				var node_v: Variant = e.get("node", null)
				if is_instance_valid(node_v):
					(node_v as Node).queue_free()
				continue
		else:
			e["dx"] = dx / dist
			e["dz"] = dz / dist
			var carry_mult: float = 0.92 if e.get("carrying_critter", null) is Dictionary else 1.0
			var spd: float = float(e.get("speed", 2.0)) * smult * carry_mult * dt
			e["x"] = ex + float(e["dx"]) * spd
			e["z"] = ez + float(e["dz"]) * spd
		_sync_carried_critter(e)
		alive_en.append(e)

	state["enemies"] = alive_en
	var pending: Array = state.get("pending_enemy_spawns", [])
	if not pending.is_empty():
		state["pending_enemy_spawns"] = []
		for pspec_v in pending:
			spawn_enemy(ctx, pspec_v as Dictionary)


static func _handle_enemy_death(ctx: MatchContextRef, e: Dictionary, gold_mult: float) -> void:
	var state: Dictionary = ctx.state
	var is_boss: bool = bool(e.get("is_boss", false))
	state["kills"] = int(state.get("kills", 0)) + 1
	var bounty_bonus: float = maxf(
		0.5 if bool(e.get("bounty_mark", false)) else 0.0,
		float(e.get("bounty_gold_bonus", 0.0))
	)
	var gained: int = int(round(float(e.get("gold", 0)) * gold_mult * (1.0 + bounty_bonus)))
	state["gold"] = int(state.get("gold", 0)) + gained
	state["ult_energy"] = minf(100.0, float(state.get("ult_energy", 0.0)) + (30.0 if is_boss else 12.0))
	SoundFX.play("coin")

	var ex: float = float(e.get("x", 0.0))
	var ez: float = float(e.get("z", 0.0))
	ctx.add_floater(ex, ez, "+%dG" % gained, Color(1.0, 0.85, 0.35), 14)
	ctx.spawn_particles(
		ex,
		ez,
		Color(1.0, 0.85, 0.35) if is_boss else Color(1.0, 0.42, 0.56),
		20 if is_boss else 8
	)

	var kind: String = String(e.get("kind", "grunt"))
	var edef: Dictionary = GameData.get_enemy(kind)
	var gem_chance: float = float(edef.get("gem_chance", 0.0))
	var gem_drop: int = int(edef.get("gem_drop", 0))
	if gem_drop > 0 and (gem_chance >= 1.0 or randf() < gem_chance):
		var gem_reason: String = (
			"宝石石精!" if kind == "gem_pebble"
			else ("领主晶钻!" if is_boss else "晶钻掉落")
		)
		ctx.add_gems(gem_drop, ex, ez - 0.5, gem_reason)
	elif float(e.get("bounty_gem_chance", 0.0)) > 0.0 and randf() < float(e.get("bounty_gem_chance", 0.0)):
		ctx.add_gems(1, ex, ez - 0.5, "悬赏爆钻!")

	var xp_amt: int = int(e.get("xp", 0))
	var players: Array = state.get("players", [])
	for pl_v in players:
		var pl: Dictionary = pl_v
		ctx.award_xp(pl, xp_amt)

	var carried_v: Variant = e.get("carrying_critter", null)
	if carried_v is Dictionary:
		ctx.rescue_critter_to_pad(carried_v as Dictionary, null)
		e["carrying_critter"] = null

	# Death split / Coffin Golem air-spawn
	var split_kind: String = String(edef.get("split_kind", ""))
	var split_count: int = int(edef.get("split_count", 0))
	if split_kind != "" and split_count > 0:
		var pend: Array = state.get("pending_enemy_spawns", [])
		for si in range(split_count):
			var off_x: float = (float(si) - float(split_count - 1) * 0.5) * 0.55
			pend.append({
				"kind": split_kind,
				"lane": String(e.get("lane", "top")),
				"path": e.get("path", []),
				"wp": int(e.get("wp", 1)),
				"x": clampf(ex + off_x, MAP_MIN_X, MAP_MAX_X),
				"z": clampf(ez + randf_range(-0.35, 0.35), MAP_MIN_Z, MAP_MAX_Z),
			})
		state["pending_enemy_spawns"] = pend
		SoundFX.play("boom")
		ctx.spawn_shock_ring(ex, ez, 2.4, Color(0.46, 0.88, 1.0) if split_kind == "balloon" else Color(1.0, 0.66, 0.24), 0.34)
		ctx.add_floater(
			ex,
			ez,
			"⚰️ 石棺爆裂! 飞出 %d 只水晶石灵!" % split_count if split_kind == "balloon" else "💥 裂岩分裂 ×%d!" % split_count,
			Color(0.54, 0.90, 1.0) if split_kind == "balloon" else Color(1.0, 0.72, 0.28),
			16
		)

	# Bomber Stone death explosion (heavy barricade damage + hero stun/disarm)
	if bool(edef.get("explodes_on_death", false)):
		SoundFX.play("boom_big")
		state["shake"] = maxf(float(state.get("shake", 0.0)), 0.34)
		ctx.spawn_particles(ex, ez, Color(1.0, 0.34, 0.18), 18)
		ctx.spawn_shock_ring(ex, ez, 3.8, Color(1.0, 0.28, 0.16), 0.40)
		ctx.add_floater(ex, ez, "💣 火药石爆裂!!", Color(1.0, 0.32, 0.22), 18)
		var b_pos: Vector2 = Vector2(ex, ez)
		for c_v in state.get("critters", []):
			var c: Dictionary = c_v
			if String(c.get("kind", "")) == "turtle" and String(c.get("pad_id", "")) != "" \
			and not bool(c.get("grumpy", false)) and b_pos.distance_to(Vector2(float(c.get("x", 0.0)), float(c.get("z", 0.0)))) <= 3.8:
				if float(c.get("invuln_timer", 0.0)) <= 0.0:
					c["hp"] = maxf(0.0, float(c.get("hp", 0.0)) - 90.0)
					if float(c["hp"]) <= 0.0:
						c["grumpy"] = true
						ctx.add_floater(float(c.get("x", 0.0)), float(c.get("z", 0.0)), "🛡️ 哨所被炸损! 按E/J修复!", Color(1.0, 0.42, 0.54), 16)
		for pl_v in state.get("players", []):
			var pl: Dictionary = pl_v
			if b_pos.distance_to(Vector2(float(pl.get("x", 0.0)), float(pl.get("z", 0.0)))) <= 3.6:
				pl["stun_timer"] = maxf(float(pl.get("stun_timer", 0.0)), 1.4)
				var hv: Variant = pl.get("holding", null)
				if hv is Dictionary and String((hv as Dictionary).get("type", "")) == "item":
					ctx.spawn_ground_item(String((hv as Dictionary).get("kind", "raw_berry")), float(pl.get("x", 0.0)), float(pl.get("z", 0.0)))
					pl["holding"] = null
					ctx.sync_player_hold_visual(pl)

	var node_v: Variant = e.get("node", null)
	if is_instance_valid(node_v):
		(node_v as Node).queue_free()


static func _update_enemy_abilities(ctx: MatchContextRef, e: Dictionary, dt: float) -> void:
	var state: Dictionary = ctx.state
	var ex: float = float(e.get("x", 0.0))
	var ez: float = float(e.get("z", 0.0))
	var kind: String = String(e.get("kind", ""))
	var path: Array = e.get("path", [])
	var wp_idx: int = int(e.get("wp", 1))
	var in_arena: bool = absf(ex) <= 28.0 and absf(ez) <= 16.0

	# Boss periodic co-op resonance shield
	if bool(e.get("is_boss", false)) and float(e.get("coop_shield_hp", 0.0)) <= 0.0 \
	and float(e.get("vuln_timer", 0.0)) <= 0.0 and in_arena:
		e["shield_cd"] = float(e.get("shield_cd", 5.5)) - dt
		if float(e["shield_cd"]) <= 0.0:
			e["shield_cd"] = 13.5
			e["coop_shield_hp"] = float(e.get("coop_shield_max", 0.0))
			SoundFX.play("bell")
			ctx.spawn_shock_ring(ex, ez, 4.5, Color(0.30, 0.80, 1.0), 0.55)
			ctx.add_floater(ex, ez, "🛡️ Boss 开启双人共鸣护盾! 快敲双钟或用🌟合体弹破盾!", Color(1.0, 0.85, 0.32), 19)

	# Stage 1 Boss bridge snip
	var mid_wp: int = maxi(2, path.size() / 3)
	if kind == "boss" and not bool(e.get("snip_done", false)) and wp_idx >= mid_wp:
		e["snip_done"] = true
		var bridges: Array = state.get("bridges", [])
		for b_v in bridges:
			var b: Dictionary = b_v
			if not bool(b.get("broken", false)):
				b["broken"] = true
				b["repair"] = 0.0
				state["shake"] = 0.5
				SoundFX.play("boom_big")
				var bx: float = (float(b.get("min_x", 0.0)) + float(b.get("max_x", 0.0))) * 0.5
				var bz: float = (float(b.get("min_z", 0.0)) + float(b.get("max_z", 0.0))) * 0.5
				ctx.add_floater(bx, bz, "✂️ Boss 剪断木桥!!", Color(1.0, 0.30, 0.42), 19)
				break

	# Stage 2 Boss frost freeze
	if kind == "boss_frost" and in_arena:
		e["frost_cd"] = float(e.get("frost_cd", 6.5)) - dt
		if float(e["frost_cd"]) <= 0.0:
			e["frost_cd"] = 9.5
			var critters: Array = state.get("critters", [])
			for c_v in critters:
				var c: Dictionary = c_v
				if String(c.get("pad_id", "")) != "" and float(c.get("frozen_timer", 0.0)) <= 0.0:
					c["frozen_timer"] = 5.0
					SoundFX.play("splash")
					ctx.add_floater(float(c.get("x", 0.0)), float(c.get("z", 0.0)), "❄️ 被冰封! 按E/J砸冰!", Color(0.56, 0.88, 0.96), 16)
					break

	# Arsonist wok ignition
	if kind == "arson" and not bool(e.get("ability_done", false)) and in_arena:
		var woks: Array = state.get("woks", [])
		for w_v in woks:
			var w: Dictionary = w_v
			var wx: float = float(w.get("x", 0.0))
			var wz: float = float(w.get("z", 0.0))
			if not bool(w.get("on_fire", false)) and Vector2(ex, ez).distance_to(Vector2(wx, wz)) < 7.0:
				e["ability_done"] = true
				w["on_fire"] = true
				SoundFX.play("alert")
				ctx.add_floater(wx, wz, "🔥 纵火兵点火了! 快浇冰水!", Color(1.0, 0.30, 0.42), 16)
				break

	# Magnet Stone Imp (poacher) steals a nearby placed tower and hauls it off the map
	if kind == "poacher" and e.get("carrying_critter", null) == null and not bool(e.get("ability_done", false)) and in_arena:
		var critters: Array = state.get("critters", [])
		var best_c: Dictionary = {}
		var best_d: float = 3.8
		var e_pos: Vector2 = Vector2(ex, ez)
		for c_v in critters:
			var c: Dictionary = c_v
			if String(c.get("pad_id", "")) == "" or String(c.get("carried_by", "")) != "" \
			or String(c.get("stolen_by", "")) != "":
				continue
			var d: float = e_pos.distance_to(Vector2(float(c.get("x", 0.0)), float(c.get("z", 0.0))))
			if d < best_d:
				best_d = d
				best_c = c
		if not best_c.is_empty():
			best_c["stolen_by"] = String(e.get("id", ""))
			best_c["pad_id"] = ""
			best_c["aim_charge"] = 0.0
			best_c["x"] = ex
			best_c["z"] = ez
			var coop_d: Dictionary = state.get("coop", {})
			var hw_v: Variant = coop_d.get("heavy_waiting", null)
			if hw_v is Dictionary and (hw_v as Dictionary).get("critter", null) == best_c:
				coop_d["heavy_waiting"] = null
			e["carrying_critter"] = best_c
			e["fleeing"] = true
			e["ability_done"] = true
			SoundFX.play("alert")
			ctx.spawn_particles(ex, ez, Color(0.94, 0.32, 0.62), 12)
			ctx.add_floater(ex, ez, "🧲 磁石石精偷走了防御塔! 快拦下!", Color(1.0, 0.48, 0.68), 18)

	# === v5.0 NEW ENEMY MECHANICS ===
	var edef: Dictionary = GameData.get_enemy(kind)
	var e_pos2: Vector2 = Vector2(ex, ez)

	# Burrower (periodic underground burrow) & Magma Driller (below 65% HP forced burrow)
	if bool(edef.get("boss_burrow", false)):
		if bool(e.get("burrowed", false)):
			e["burrow_timer"] = float(e.get("burrow_timer", 0.0)) - dt
			if float(e["burrow_timer"]) <= 0.0:
				e["burrowed"] = false
				ctx.spawn_particles(ex, ez, Color(1.0, 0.48, 0.14), 12)
				ctx.add_floater(ex, ez, "🌋 钻岩巨兽破土而出!", Color(1.0, 0.56, 0.22), 16)
		elif not bool(e.get("burrow_used", false)) and in_arena \
		and float(e.get("hp", 1.0)) <= float(e.get("max_hp", 1.0)) * 0.65:
			e["burrow_used"] = true
			e["burrowed"] = true
			e["burrow_timer"] = 4.5
			SoundFX.play("boom")
			ctx.spawn_shock_ring(ex, ez, 2.8, Color(1.0, 0.44, 0.14), 0.38)
			ctx.add_floater(ex, ez, "🌋 钻岩巨兽潜入地底! 哨所/蒸汽波可震出!", Color(1.0, 0.54, 0.18), 17)
	elif bool(edef.get("can_burrow", false)) and in_arena:
		e["burrow_timer"] = float(e.get("burrow_timer", 2.6)) - dt
		if float(e["burrow_timer"]) <= 0.0:
			var now_b: bool = not bool(e.get("burrowed", false))
			e["burrowed"] = now_b
			e["burrow_timer"] = 3.0 if now_b else 3.4
			ctx.spawn_particles(ex, ez, Color(0.68, 0.50, 0.30), 8)
			if now_b:
				ctx.add_floater(ex, ez, "🕳️ 遁地潜行!", Color(0.88, 0.72, 0.44), 14)

	# Moss Priest: heals allies within 5.5 units by 12% max HP & cleanses slow
	if bool(edef.get("heals_allies", false)) and in_arena:
		e["ability_cd"] = float(e.get("ability_cd", 2.4)) - dt
		if float(e["ability_cd"]) <= 0.0:
			e["ability_cd"] = 3.4
			var healed: bool = false
			for ally_v in state.get("enemies", []):
				var ally: Dictionary = ally_v
				if float(ally.get("hp", 0.0)) <= 0.0:
					continue
				if e_pos2.distance_to(Vector2(float(ally.get("x", 0.0)), float(ally.get("z", 0.0)))) <= 5.5:
					var mhp: float = float(ally.get("max_hp", 100.0))
					if float(ally["hp"]) < mhp or float(ally.get("slow_timer", 0.0)) > 0.0:
						ally["hp"] = minf(mhp, float(ally["hp"]) + mhp * 0.12)
						ally["slow_timer"] = 0.0
						healed = true
			if healed:
				SoundFX.play("magic")
				ctx.spawn_shock_ring(ex, ez, 5.5, Color(0.46, 0.98, 0.42), 0.36)
				ctx.add_floater(ex, ez, "🌿 青苔治愈+净化减速!", Color(0.54, 1.0, 0.46), 15)

	# Vine Seal: seals nearest placed unsealed tower for 7.0s
	if bool(edef.get("seals_tower", false)) and in_arena:
		e["ability_cd"] = float(e.get("ability_cd", 2.4)) - dt
		if float(e["ability_cd"]) <= 0.0:
			var best_tc: Dictionary = {}
			var best_td: float = 5.8
			for c_v in state.get("critters", []):
				var c: Dictionary = c_v
				if String(c.get("pad_id", "")) == "" or String(c.get("stolen_by", "")) != "" \
				or float(c.get("sealed_timer", 0.0)) > 0.0:
					continue
				var d: float = e_pos2.distance_to(Vector2(float(c.get("x", 0.0)), float(c.get("z", 0.0))))
				if d < best_td:
					best_td = d
					best_tc = c
			if not best_tc.is_empty():
				e["ability_cd"] = 5.2
				best_tc["sealed_timer"] = 7.0
				SoundFX.play("alert")
				ctx.spawn_particles(float(best_tc.get("x", 0.0)), float(best_tc.get("z", 0.0)), Color(0.36, 0.92, 0.30), 12)
				ctx.add_floater(float(best_tc.get("x", 0.0)), float(best_tc.get("z", 0.0)), "🕸️ 防御塔被藤蔓封印! 按E/J砸碎!", Color(0.56, 1.0, 0.42), 16)

	# Frost Mage: freezes nearest placed tower or wok remotely for 6.0s
	if bool(edef.get("freezes_tower", false)) and in_arena:
		e["ability_cd"] = float(e.get("ability_cd", 2.4)) - dt
		if float(e["ability_cd"]) <= 0.0:
			var best_fc: Dictionary = {}
			var best_fd: float = 6.4
			for c_v in state.get("critters", []):
				var c: Dictionary = c_v
				if String(c.get("pad_id", "")) == "" or String(c.get("stolen_by", "")) != "" \
				or float(c.get("frozen_timer", 0.0)) > 0.0:
					continue
				var d: float = e_pos2.distance_to(Vector2(float(c.get("x", 0.0)), float(c.get("z", 0.0))))
				if d < best_fd:
					best_fd = d
					best_fc = c
			if not best_fc.is_empty():
				e["ability_cd"] = 5.5
				best_fc["frozen_timer"] = 6.0
				SoundFX.play("splash")
				ctx.spawn_particles(float(best_fc.get("x", 0.0)), float(best_fc.get("z", 0.0)), Color(0.46, 0.90, 1.0), 12)
				ctx.add_floater(float(best_fc.get("x", 0.0)), float(best_fc.get("z", 0.0)), "🧊 寒冰石巫封塔! 按E/J砸冰!", Color(0.56, 0.92, 1.0), 16)
			else:
				for w_v in state.get("woks", []):
					var w: Dictionary = w_v
					if float(w.get("frozen_timer", 0.0)) <= 0.0 \
					and e_pos2.distance_to(Vector2(float(w.get("x", 0.0)), float(w.get("z", 0.0)))) <= 6.4:
						e["ability_cd"] = 5.5
						w["frozen_timer"] = 6.0
						SoundFX.play("splash")
						ctx.add_floater(float(w.get("x", 0.0)), float(w.get("z", 0.0)), "🧊 灶房被冰封! 按E/J砸冰!", Color(0.56, 0.92, 1.0), 16)
						break

	# Nest Summoner: summons 2 grunts every 5.5s (cap 60 enemies)
	if bool(edef.get("summons_minions", false)) and in_arena:
		e["ability_cd"] = float(e.get("ability_cd", 2.8)) - dt
		if float(e["ability_cd"]) <= 0.0:
			e["ability_cd"] = 5.5
			var cur_total: int = (state.get("enemies", []) as Array).size() + (state.get("pending_enemy_spawns", []) as Array).size()
			if cur_total < 60:
				var pend: Array = state.get("pending_enemy_spawns", [])
				for mi in range(2):
					pend.append({
						"kind": "grunt",
						"lane": String(e.get("lane", "top")),
						"path": path,
						"wp": wp_idx,
						"x": clampf(ex + (0.45 if mi == 0 else -0.45), MAP_MIN_X, MAP_MAX_X),
						"z": clampf(ez + randf_range(-0.3, 0.3), MAP_MIN_Z, MAP_MAX_Z),
					})
				state["pending_enemy_spawns"] = pend
				SoundFX.play("summon")
				ctx.spawn_particles(ex, ez, Color(0.96, 0.48, 0.84), 10)
				ctx.add_floater(ex, ez, "🥚 召唤 2 只石精!", Color(0.98, 0.60, 0.88), 15)

	# Hypno Chime: hypnotizes nearest awake hero within close range (2.8 units) for 2.8s
	if bool(edef.get("hypnotizes_hero", false)) and in_arena:
		e["ability_cd"] = float(e.get("ability_cd", 3.4)) - dt
		if float(e["ability_cd"]) <= 0.0:
			for pl_v in state.get("players", []):
				var pl: Dictionary = pl_v
				if float(pl.get("sleep_timer", 0.0)) <= 0.0 \
				and e_pos2.distance_to(Vector2(float(pl.get("x", 0.0)), float(pl.get("z", 0.0)))) <= 2.8:
					e["ability_cd"] = 7.8
					pl["sleep_timer"] = 2.8
					pl["vel_x"] = 0.0
					pl["vel_z"] = 0.0
					SoundFX.play("snore")
					ctx.spawn_shock_ring(float(pl.get("x", 0.0)), float(pl.get("z", 0.0)), 2.0, Color(0.84, 0.50, 1.0), 0.34)
					ctx.add_floater(float(pl.get("x", 0.0)), float(pl.get("z", 0.0)), "💤 被风铃近身催眠! 队友按E/J拍醒!", Color(0.94, 0.68, 1.0), 17)
					break

	# EMP Imp: silences hero skills 4.0s & knocks held item to ground
	if bool(edef.get("disarms_hero", false)) and in_arena:
		e["ability_cd"] = float(e.get("ability_cd", 2.6)) - dt
		if float(e["ability_cd"]) <= 0.0:
			for pl_v in state.get("players", []):
				var pl: Dictionary = pl_v
				if e_pos2.distance_to(Vector2(float(pl.get("x", 0.0)), float(pl.get("z", 0.0)))) <= 5.8:
					e["ability_cd"] = 5.5
					pl["silence_timer"] = maxf(float(pl.get("silence_timer", 0.0)), 4.0)
					var hv: Variant = pl.get("holding", null)
					if hv is Dictionary and String((hv as Dictionary).get("type", "")) == "item":
						ctx.spawn_ground_item(String((hv as Dictionary).get("kind", "raw_berry")), float(pl.get("x", 0.0)), float(pl.get("z", 0.0)))
						pl["holding"] = null
						ctx.sync_player_hold_visual(pl)
					SoundFX.play("alert")
					ctx.spawn_shock_ring(float(pl.get("x", 0.0)), float(pl.get("z", 0.0)), 2.4, Color(1.0, 0.88, 0.24), 0.34)
					ctx.add_floater(float(pl.get("x", 0.0)), float(pl.get("z", 0.0)), "🌀 磁暴沉默4s+震落原料!", Color(1.0, 0.86, 0.28), 16)
					break


static func _sync_carried_critter(e: Dictionary) -> void:
	var carried_v: Variant = e.get("carrying_critter", null)
	if carried_v is Dictionary:
		var c: Dictionary = carried_v as Dictionary
		c["x"] = float(e.get("x", 0.0))
		c["z"] = float(e.get("z", 0.0))


static func _is_blocked_by_tree_or_turtle(ctx: MatchContextRef, e: Dictionary, fmult: float, dt: float) -> bool:
	var state: Dictionary = ctx.state
	var e_pos: Vector2 = Vector2(float(e.get("x", 0.0)), float(e.get("z", 0.0)))

	var trees: Array = state.get("trees", [])
	for tr_v in trees:
		var tr: Dictionary = tr_v
		if e_pos.distance_to(Vector2(float(tr.get("x", 0.0)), float(tr.get("z", 0.0)))) < 1.8:
			return true

	var critters: Array = state.get("critters", [])
	for c_v in critters:
		var c: Dictionary = c_v
		if String(c.get("kind", "")) == "turtle" and String(c.get("pad_id", "")) != "" \
		and not bool(c.get("grumpy", false)) and float(c.get("frozen_timer", 0.0)) <= 0.0 \
		and e_pos.distance_to(Vector2(float(c.get("x", 0.0)), float(c.get("z", 0.0)))) < 1.6:
			if bool(e.get("burrowed", false)):
				surface_burrowed_enemy(ctx, e, "🛡️ 橡木哨所震出遁地怪!")
			if bool(GameData.get_enemy(String(e.get("kind", ""))).get("explodes_on_death", false)):
				e["hp"] = 0.0
				return true
			e["attack_cd"] = float(e.get("attack_cd", 0.0)) - dt * fmult
			if float(e["attack_cd"]) <= 0.0:
				e["attack_cd"] = 0.85
				var hit_dmg: float = float(e.get("turtle_dmg", 11.0))
				if float(c.get("invuln_timer", 0.0)) > 0.0:
					hit_dmg = 0.0
				c["hp"] = float(c.get("hp", 0.0)) - hit_dmg
				var turtle_meta: Dictionary = GameData.get_critter("turtle")
				var thorns_arr: Array = turtle_meta["thorns"]
				var th_idx: int = clampi(int(c.get("level", 1)) - 1, 0, thorns_arr.size() - 1)
				var th: float = float(thorns_arr[th_idx])
				if th > 0.0:
					e["hp"] = float(e["hp"]) - th

				# Ironwood Fort branch skills: Quake Stakes & Golden Bell
				if String(c.get("branch", "")) == "ironwood_fort":
					var sks: Dictionary = c.get("skills", {})
					var q_lv: int = int(sks.get("quake_stakes", 0))
					if q_lv > 0:
						c["fort_hits"] = int(c.get("fort_hits", 0)) + 1
						var need_hits: int = maxi(4, 7 - q_lv)
						if int(c["fort_hits"]) >= need_hits:
							c["fort_hits"] = 0
							var q_dmg: float = 75.0 if q_lv == 1 else (130.0 if q_lv == 2 else 205.0)
							var cx_f: float = float(c.get("x", 0.0))
							var cz_f: float = float(c.get("z", 0.0))
							var c2_f: Vector2 = Vector2(cx_f, cz_f)
							for en_v in state.get("enemies", []):
								var en: Dictionary = en_v
								if float(en.get("hp", 0.0)) <= 0.0 or bool(en.get("flying", false)):
									continue
								if c2_f.distance_to(Vector2(float(en.get("x", 0.0)), float(en.get("z", 0.0)))) <= 4.2:
									apply_damage(ctx, en, q_dmg, {"armor_bypass": 0.45})
									en["stun_timer"] = maxf(float(en.get("stun_timer", 0.0)), 1.3)
									apply_knockback(en, 1.4)
							SoundFX.play("boom")
							ctx.spawn_shock_ring(cx_f, cz_f, 4.2, Color(0.92, 0.64, 0.22), 0.36)
							ctx.add_floater(cx_f, cz_f, "🪵 震地木桩! 眩晕震退!", Color(1.0, 0.80, 0.34), 16)
					var gb_lv: int = int(sks.get("golden_bell", 0))
					var max_hp_f: float = maxf(1.0, float(c.get("max_hp", 280.0)))
					if gb_lv > 0 and float(c["hp"]) < max_hp_f * 0.35 and float(c.get("invuln_cd", 0.0)) <= 0.0:
						var inv_d: float = 3.0 if gb_lv == 1 else (4.2 if gb_lv == 2 else 5.5)
						var heal_pct: float = 0.35 if gb_lv == 1 else (0.50 if gb_lv == 2 else 0.65)
						c["invuln_timer"] = inv_d
						c["invuln_cd"] = 18.0
						c["hp"] = minf(max_hp_f, float(c["hp"]) + max_hp_f * heal_pct)
						SoundFX.play("bell")
						ctx.spawn_shock_ring(float(c.get("x", 0.0)), float(c.get("z", 0.0)), 3.2, Color(1.0, 0.88, 0.28), 0.45)
						ctx.add_floater(float(c.get("x", 0.0)), float(c.get("z", 0.0)), "🔔 铁木金钟! 无敌护盾!", Color(1.0, 0.90, 0.36), 17)

				if float(c["hp"]) <= 0.0:
					c["hp"] = 0.0
					c["grumpy"] = true
					SoundFX.play("alert")
					ctx.add_floater(float(c.get("x", 0.0)), float(c.get("z", 0.0)), "🛡️ 橡木哨所受损! 按E/J敲铃修复!", Color(1.0, 0.56, 0.68), 16)
			return true

	return false


static func _update_projectiles(ctx: MatchContextRef, dt: float) -> void:
	var state: Dictionary = ctx.state
	var keep_pr: Array = []
	var projectiles: Array = state.get("projectiles", [])
	var enemies: Array = state.get("enemies", [])

	for pr_v in projectiles:
		var pr: Dictionary = pr_v
		var target_v: Variant = pr.get("target", null)
		if target_v is Dictionary and float((target_v as Dictionary).get("hp", 0.0)) > 0.0:
			var t_dict: Dictionary = target_v
			pr["tx"] = float(t_dict.get("x", pr["tx"]))
			pr["tz"] = float(t_dict.get("z", pr["tz"]))

		var px: float = float(pr.get("x", 0.0))
		var pz: float = float(pr.get("z", 0.0))
		var tx: float = float(pr.get("tx", 0.0))
		var tz: float = float(pr.get("tz", 0.0))
		var dx: float = tx - px
		var dz: float = tz - pz
		var d: float = sqrt(dx * dx + dz * dz)
		var spd: float = float(pr.get("speed", 15.0))

		if d <= spd * dt + 0.45:
			var aoe: float = float(pr.get("aoe", 0.0))
			if aoe > 0.0:
				var pkind: String = String(pr.get("kind", ""))
				SoundFX.play("boom_big" if pkind in ["super_fire", "combo_fire", "gold_cannon"] else "boom")
				ctx.spawn_particles(tx, tz, Color(1.0, 0.62, 0.22), 10)
				ctx.spawn_shock_ring(
					tx,
					tz,
					aoe,
					Color(1.0, 0.82, 0.28) if bool(pr.get("is_combo_ammo", false)) else Color(1.0, 0.48, 0.30),
					0.3
				)
				var impact: Vector2 = Vector2(tx, tz)
				for e_v in enemies:
					var e: Dictionary = e_v
					if impact.distance_to(Vector2(float(e.get("x", 0.0)), float(e.get("z", 0.0)))) <= aoe:
						apply_damage(ctx, e, float(pr.get("dmg", 0.0)), pr)
						if float(pr.get("knockback", 0.0)) > 0.0:
							apply_knockback(e, float(pr["knockback"]))
						if float(pr.get("stun_dur", 0.0)) > 0.0:
							e["stun_timer"] = maxf(float(e.get("stun_timer", 0.0)), float(pr["stun_dur"]))
						if float(pr.get("slow", 0.0)) > 0.0:
							e["slow_timer"] = maxf(float(e.get("slow_timer", 0.0)), float(pr.get("status_dur", 4.0)))
							e["slow_amt"] = maxf(float(e.get("slow_amt", 0.0)), float(pr["slow"]))
						if bool(pr.get("apply_acid", false)):
							e["acid_timer"] = maxf(float(e.get("acid_timer", 0.0)), float(pr.get("status_dur", 4.0)))
						if float(pr.get("bounty_gold_bonus", 0.0)) > 0.0:
							e["bounty_gold_bonus"] = maxf(float(e.get("bounty_gold_bonus", 0.0)), float(pr["bounty_gold_bonus"]))
							e["bounty_gem_chance"] = maxf(float(e.get("bounty_gem_chance", 0.0)), float(pr.get("bounty_gem_chance", 0.0)))
				if float(pr.get("magma_dps", 0.0)) > 0.0:
					spawn_lava_zone(ctx, tx, tz, maxf(2.4, aoe * 0.78), float(pr["magma_dps"]), float(pr.get("magma_dur", 4.0)))
			elif target_v is Dictionary and float((target_v as Dictionary).get("hp", 0.0)) > 0.0:
				var t_hit: Dictionary = target_v
				apply_damage(ctx, t_hit, float(pr.get("dmg", 0.0)), pr)
				if float(pr.get("knockback", 0.0)) > 0.0:
					apply_knockback(t_hit, float(pr["knockback"]))
				if float(pr.get("stun_dur", 0.0)) > 0.0:
					t_hit["stun_timer"] = maxf(float(t_hit.get("stun_timer", 0.0)), float(pr["stun_dur"]))
				if float(pr.get("slow", 0.0)) > 0.0:
					t_hit["slow_timer"] = maxf(float(t_hit.get("slow_timer", 0.0)), float(pr.get("status_dur", 4.0)))
					t_hit["slow_amt"] = maxf(float(t_hit.get("slow_amt", 0.0)), float(pr["slow"]))
				if float(pr.get("honey_vuln", 0.0)) > 0.0:
					t_hit["honey_vuln_timer"] = maxf(float(t_hit.get("honey_vuln_timer", 0.0)), 4.5)
					t_hit["honey_vuln_amt"] = maxf(float(t_hit.get("honey_vuln_amt", 0.0)), float(pr["honey_vuln"]))
				if bool(pr.get("bounty_mark", false)):
					t_hit["bounty_mark"] = true
				if float(pr.get("bounty_gold_bonus", 0.0)) > 0.0:
					t_hit["bounty_gold_bonus"] = maxf(float(t_hit.get("bounty_gold_bonus", 0.0)), float(pr["bounty_gold_bonus"]))
					t_hit["bounty_gem_chance"] = maxf(float(t_hit.get("bounty_gem_chance", 0.0)), float(pr.get("bounty_gem_chance", 0.0)))
				if bool(pr.get("apply_acid", false)):
					t_hit["acid_timer"] = maxf(float(t_hit.get("acid_timer", 0.0)), float(pr.get("status_dur", 4.0)))
				var shat: int = int(pr.get("shatter_count", 0))
				if shat > 0:
					var s_hits: int = 0
					var t_pos: Vector2 = Vector2(tx, tz)
					for cand_v in enemies:
						var cand: Dictionary = cand_v
						if cand == t_hit or float(cand.get("hp", 0.0)) <= 0.0:
							continue
						if t_pos.distance_to(Vector2(float(cand.get("x", 0.0)), float(cand.get("z", 0.0)))) <= 4.0:
							apply_damage(ctx, cand, float(pr.get("dmg", 0.0)) * 0.48, {"armor_bypass": float(pr.get("armor_bypass", 0.0))})
							ctx.spawn_particles(float(cand.get("x", 0.0)), float(cand.get("z", 0.0)), Color(0.56, 0.96, 0.44), 3)
							s_hits += 1
							if s_hits >= shat:
								break
				var imp_col: Color = pr.get("impact_color", Color(0.50, 0.93, 0.60))
				ctx.spawn_particles(tx, tz, imp_col, 5)
				if float(pr.get("impact_ring", 0.0)) > 0.0:
					ctx.spawn_shock_ring(tx, tz, float(pr["impact_ring"]), imp_col, 0.28)

			var node_v: Variant = pr.get("node", null)
			if is_instance_valid(node_v):
				(node_v as Node).queue_free()
		else:
			var nx: float = px + (dx / d) * spd * dt
			var nz: float = pz + (dz / d) * spd * dt
			pr["x"] = nx
			pr["z"] = nz
			var node_v: Variant = pr.get("node", null)
			if is_instance_valid(node_v):
				(node_v as Node3D).position = Vector3(nx, 0.95, nz)
			keep_pr.append(pr)

	state["projectiles"] = keep_pr


static func _check_wave_and_end_state(ctx: MatchContextRef) -> void:
	var state: Dictionary = ctx.state
	if int(state.get("base_hp", 0)) <= 0:
		ctx.end_game(false)
		return
	if bool(state.get("wave_cleared_waiting", false)):
		return

	var all_spawned: bool = true
	var sflags: Array = state.get("spawned_flags", [])
	for fl_v in sflags:
		if not bool(fl_v):
			all_spawned = false
			break

	var enemies: Array = state.get("enemies", [])
	if all_spawned and enemies.is_empty():
		var stage: Dictionary = state.get("stage", {})
		var waves: Array = stage.get("waves", [])
		var widx: int = int(state.get("wave_index", 0))
		var w_num: int = widx + 1
		var w: Dictionary = waves[widx]
		var bonus: int = int(w.get("reward_gold", 0))
		state["gold"] = int(state.get("gold", 0)) + bonus
		var gem_bonus: int = 3 if w_num >= 4 else 2
		var treasury_gems: int = 0
		for c_v in state.get("critters", []):
			var tc: Dictionary = c_v
			if String(tc.get("branch", "")) == "lucky_treasury" and String(tc.get("pad_id", "")) != "":
				var v_lv: int = int((tc.get("skills", {}) as Dictionary).get("village_interest", 0))
				if v_lv >= 2:
					treasury_gems += 1
		gem_bonus += mini(3, treasury_gems)
		ctx.add_gems(gem_bonus, 0.0, 0.0, "波次清剿奖励!")
		var players: Array = state.get("players", [])
		for pl_v in players:
			var pl: Dictionary = pl_v
			ctx.award_xp(pl, 35)
		if widx >= waves.size() - 1:
			ctx.end_game(true)
		else:
			state["next_wave_timer"] = 4.8
			state["wave_cleared_waiting"] = true
			state["banner_timer"] = 4.6
			SoundFX.play("win")
			ctx.show_wave_banner(
				"✨ 第 %d 波守住！+%dG +%d💎" % [w_num, bonus, gem_bonus],
				"快去 🎰 晶钻老虎机屋 抽本局强化！下一波即将来袭..."
			)


static func _resolve_lane_path(stage: Dictionary, lane: String) -> Array:
	var extra_v: Variant = stage.get("extra_paths", null)
	if extra_v is Dictionary and (extra_v as Dictionary).has(lane):
		var ep: Variant = (extra_v as Dictionary)[lane]
		if ep is Array and not (ep as Array).is_empty():
			return ep as Array
	var top_path: Array = stage.get("path_top", [])
	if lane == "top":
		return top_path
	if lane == "mid":
		var mid_v: Variant = stage.get("path_mid", null)
		if mid_v is Array and not (mid_v as Array).is_empty():
			return mid_v as Array
		return top_path
	if lane == "bot":
		var bot_v: Variant = stage.get("path_bot", null)
		if bot_v is Array and not (bot_v as Array).is_empty():
			return bot_v as Array
		return top_path
	return top_path


static func _enemy_progress_score(e: Dictionary) -> float:
	var path: Array = e.get("path", [])
	var psize: int = path.size()
	if psize <= 1:
		return float(e.get("x", 0.0)) * 20.0
	var wp_idx: int = clampi(int(e.get("wp", 1)), 0, psize - 1)
	var wp: Vector3 = path[wp_idx]
	var dist_to_wp: float = Vector2(float(e.get("x", 0.0)), float(e.get("z", 0.0))).distance_to(Vector2(wp.x, wp.z))
	return float(wp_idx) * 100.0 - dist_to_wp
