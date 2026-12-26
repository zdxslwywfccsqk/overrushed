extends SceneTree
## Automated headless regression suite for OverRushed v3.0 (Animal Village vs Living Stone Spirits).
## Run via: tools/verify_godot.ps1 or:
##   Godot_v4.4.1-stable_win64_console.exe --headless --path . --script res://tests/smoke_test.gd


func _init() -> void:
	call_deferred("_run_suite")


func _run_suite() -> void:
	# Wait one frame so project.godot Autoloads (GameData, SoundFX, ModelFactory) are mounted.
	await process_frame
	var gd: Node = root.get_node("GameData")
	assert(gd != null, "GameData autoload must be mounted")

	var combat_sys: GDScript = load("res://src/gameplay/combat_system.gd") as GDScript
	var turret_sys: GDScript = load("res://src/gameplay/turret_system.gd") as GDScript
	var coop_sys: GDScript = load("res://src/gameplay/coop_system.gd") as GDScript
	var casino_sys: GDScript = load("res://src/gameplay/casino_system.gd") as GDScript
	var hero_sys: GDScript = load("res://src/gameplay/hero_system.gd") as GDScript
	var interact_sys: GDScript = load("res://src/gameplay/interaction_system.gd") as GDScript
	var asset_lib: GDScript = load("res://src/rendering/asset_library.gd") as GDScript

	# v6.0 CC0 Sculpted 3D Asset Verification (ensure real KayKit + Kenney models imported cleanly!)
	var required_cc0: Array[String] = [
		"tower_a_green", "weapon_ballista", "windmill_blue", "tower_crystals",
		"tower_catapult_red", "weapon_cannon", "mine_yellow", "wall_gate",
		"watermill_blue", "castle_green", "market_yellow", "well_blue",
		"stove_single", "slot_machine", "prize_wheel", "rock_a", "coffin",
		"crystal_large", "mountain_trees", "pet_koala",
	]
	for ak: String in required_cc0:
		if not asset_lib.has_model(ak):
			push_error("Missing imported CC0 3D asset: %s" % ak)
			quit(1)
			return
		var spawned_test: Node3D = asset_lib.spawn(ak, 1.5)
		if spawned_test == null:
			push_error("Failed to instantiate CC0 3D asset: %s" % ak)
			quit(1)
			return
		spawned_test.free()
	print("[TEST 0/7] v6.0 CC0 3D Asset Library verified (%d/20 core KayKit+Kenney GLTF/GLB models loaded OK)" % required_cc0.size())

	var main_scene: PackedScene = load("res://src/main/main.tscn") as PackedScene
	assert(main_scene != null, "Failed to load res://src/main/main.tscn")
	var ctrl: Node3D = main_scene.instantiate() as Node3D
	root.add_child(ctrl)
	await process_frame
	print("[TEST 1/6] v3.0 Animal Village title screen & 5-hero 3D showcase mounted OK")

	# Stage Select previews across all 12 Animal Villages (4 Chapters x 3 Stages: Meadow 1-3, Onsen 4-6, Windmill 7-9, Starlit 10-12)
	ctrl.show_screen("select")
	await process_frame
	for sid: int in range(1, 13):
		ctrl.selected_stage = sid
		ctrl.load_diorama(sid)
		ctrl.refresh_select_view()
		await process_frame
	assert(String(gd.get_stage(1)["theme"]) == "village_meadow" and String(gd.get_stage(3)["theme"]) == "village_meadow", "Chapter 1 (Stages 1-3) must share village_meadow theme")
	assert(String(gd.get_stage(4)["theme"]) == "village_onsen" and String(gd.get_stage(6)["theme"]) == "village_onsen", "Chapter 2 (Stages 4-6) must share village_onsen theme")
	assert(String(gd.get_stage(7)["theme"]) == "village_windmill" and String(gd.get_stage(9)["theme"]) == "village_windmill", "Chapter 3 (Stages 7-9) must share village_windmill theme")
	assert(String(gd.get_stage(10)["theme"]) == "village_starlit" and String(gd.get_stage(12)["theme"]) == "village_starlit", "Chapter 4 (Stages 10-12) must share village_starlit theme")
	assert((gd.get_stage(12)["waves"] as Array).size() == 20, "Stage 12 finale must have 20 waves")
	print("[TEST 2/7] All 12 Animal Village 2.5D dioramas & 4x3 chapter biome themes OK")

	# Hero Hall modal across all 5 heroes
	for hid_v: Variant in gd.HERO_IDS:
		ctrl.open_hero_hall(String(hid_v))
		await process_frame
	ctrl.close_hero_hall()
	print("[TEST 3/6] Hero Skill Hall verified for all 5 heroes OK")

	# Full combat + Asymmetric 2-tower direct build + Dual Economy + Slot Machine + Lucky Arcade across key Stages (1-12)
	for sid: int in [1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11, 12]:
		ctrl.selected_stage = sid
		ctrl.is_two_player = true
		ctrl.p1_hero_idx = (sid - 1) % 5
		ctrl.p2_hero_idx = sid % 5
		ctrl.p1_towers = ["frog", "hedgehog"]
		ctrl.p2_towers = ["dragon", "greedfrog"]
		ctrl.start_match()
		await process_frame

		for _f: int in range(15):
			ctrl.step_match(0.05)
			ctrl.sync_3d_scene(0.05)

		var p1: Dictionary = ctrl.ctx.state["players"][0]
		var p2: Dictionary = ctrl.ctx.state["players"][1]
		var pads: Array = ctrl.ctx.state["stage"]["turret_pads"]
		assert(pads.size() >= 10, "Each village must have at least 10 build plots")

		# Verify extra lanes spawn cleanly across multi-lane stages (4, 5, 11, 12)
		if sid == 4:
			combat_sys.spawn_enemy(ctrl.ctx, {"kind": "grunt", "lane": "south"})
		elif sid == 5:
			combat_sys.spawn_enemy(ctrl.ctx, {"kind": "grunt", "lane": "ne"})
			combat_sys.spawn_enemy(ctrl.ctx, {"kind": "grunt", "lane": "se"})
		elif sid == 11:
			combat_sys.spawn_enemy(ctrl.ctx, {"kind": "grunt", "lane": "west"})
			combat_sys.spawn_enemy(ctrl.ctx, {"kind": "grunt", "lane": "east"})
		elif sid == 12:
			combat_sys.spawn_enemy(ctrl.ctx, {"kind": "grunt", "lane": "south_gate"})

		# Direct build P1's 2nd tower on pad[1] & P2's 1st tower on pad[2]
		ctrl.ctx.state["gold"] = 500
		ctrl.ctx.state["gems"] = 9
		assert(not casino_sys.try_start_slot_spin(ctrl.ctx, p1, Vector3.ZERO), "Slot Machine must require 10 gems")
		ctrl.ctx.state["gems"] = 12
		var b1: bool = turret_sys.build_tower_at_pad(ctrl.ctx, p1, String(p1["towers"][1]), pads[1])
		var b2: bool = turret_sys.build_tower_at_pad(ctrl.ctx, p2, String(p2["towers"][0]), pads[2])
		assert(b1 and b2, "Direct build on village house plots must succeed")

		# Trigger 10-Gem Slot Machine (3-reel bullet-time) & claim reward
		var spun: bool = casino_sys.try_start_slot_spin(ctrl.ctx, p1, Vector3.ZERO)
		assert(spun and int(ctrl.ctx.state["gems"]) == 2, "Gem Slot Machine spin must cost exactly 10 gems")
		for _s: int in range(36):
			ctrl._slot_modal.update(0.06)
		ctrl._slot_modal.try_confirm()

		# Trigger Lucky Arcade House (50G random mystery)
		var arc: bool = casino_sys.play_lucky_arcade(ctrl.ctx, p2, Vector3.ZERO)
		assert(arc, "Lucky Arcade roll must succeed with >= 50G")

		# Spawn 10x-HP Stone Spirit Boss + Gem Pebble and test Co-op + Hero Basic & Signature Skills
		var boss_kind: String = "boss" if sid <= 2 else ("boss_frost" if sid == 4 else "boss_paladin")
		combat_sys.spawn_enemy(ctrl.ctx, {"kind": boss_kind, "lane": "top"})
		combat_sys.spawn_enemy(ctrl.ctx, {"kind": "gem_pebble", "lane": "bot"})
		var boss: Dictionary = ctrl.ctx.state["enemies"][-2]
		assert(float(boss["max_hp"]) >= 210000.0, "Boss HP must be 10x tanky (>= 210000)")
		boss["coop_shield_hp"] = boss["coop_shield_max"]

		var relay_item: String = coop_sys.trigger_relay_catch(ctrl.ctx, p2, "fried_chili")
		assert(relay_item == "combo_core", "Relay catch must forge combo_core")
		coop_sys.try_ring_bell(ctrl.ctx, p1, "left", Vector3(-6.0, 0.0, 0.0))
		coop_sys.try_ring_bell(ctrl.ctx, p2, "right", Vector3(6.0, 0.0, 0.0))
		hero_sys.do_hero_basic(ctrl.ctx, p1)
		hero_sys.do_hero_basic(ctrl.ctx, p2)
		hero_sys.do_hero_ult(ctrl.ctx, p1)
		hero_sys.do_hero_ult(ctrl.ctx, p2)
		interact_sys.do_pick_drop(ctrl.ctx, p1)
		coop_sys.trigger_dragon_sneeze(ctrl.ctx)

		for _f: int in range(12):
			ctrl.step_match(0.05)
			ctrl.sync_3d_scene(0.05)
		print("[TEST 4/7] Village %d combat + build + casino OK (plots=%d, critters=%d, boss_hp=%d)" % [
			sid,
			pads.size(),
			ctrl.ctx.state["critters"].size(),
			int(boss["max_hp"]),
		])

	# Verify 100 -> 10,000 HP Tier Pyramid, 26 Enemies, 1000G Start Gold, Monotonic 45-Wave Curves, & 60%-Maxed-Pad Economy
	assert(absf(combat_sys.get_wave_hp_multiplier(0, 1) - 1.0) < 0.001, "Stage 1 Wave 1 must stay exact 1.0x")
	assert(combat_sys.get_wave_hp_multiplier(4, 1) > 2.0, "Wave 5 multiplier must exceed 2.0x")
	assert(int(gd.get_enemy("grunt")["gold"]) == 15 and int(gd.get_enemy("boss")["gold"]) == 350, "v5.1 60%-pad economy bounties must be active")
	assert(float(gd.get_enemy("grunt")["hp"]) == 100.0 and float(gd.get_enemy("poacher")["hp"]) == 350.0 and float(gd.get_enemy("arson")["hp"]) == 800.0, "T1-T3 HP tiers must be 100 / 350 / 800")
	assert(float(gd.get_enemy("balloon")["hp"]) == 900.0 and float(gd.get_enemy("boar")["hp"]) == 4500.0 and float(gd.get_enemy("knight")["hp"]) == 10000.0 and float(gd.get_enemy("magma_driller")["hp"]) == 10000.0, "Mid-to-10000 HP tiers must match v5.1 roster")
	assert(float(gd.get_enemy("boss")["hp"]) == 210000.0 and float(gd.get_enemy("boss_frost")["hp"]) == 285000.0 and float(gd.get_enemy("boss_paladin")["hp"]) == 380000.0, "All 3 bosses must be 210k-380k HP")
	var seen_enemies: Dictionary = {}
	for sid_c: int in range(1, 13):
		var st_c: Dictionary = gd.get_stage(sid_c)
		assert(int(st_c["start_gold"]) == 1000, "Stage %d must start with 1000G" % sid_c)
		var prev_wave_hp: float = 0.0
		var stage_gold_total: float = float(st_c["start_gold"])
		var g_pace: float = combat_sys.get_stage_gold_pacing(sid_c)
		var waves_c: Array = st_c["waves"]
		for wi: int in range(waves_c.size()):
			var w_mult: float = combat_sys.get_wave_hp_multiplier(wi, sid_c)
			var w_hp: float = 0.0
			var w_dict: Dictionary = waves_c[wi] as Dictionary
			for grp_v: Variant in w_dict["groups"]:
				var grp: Dictionary = grp_v as Dictionary
				var gtype: String = String(grp["type"])
				seen_enemies[gtype] = true
				var ed: Dictionary = gd.get_enemy(gtype)
				var is_b: bool = bool(ed.get("is_boss", false))
				var mult_cnt: int = 1 if is_b else 3
				var unit_hp: float = float(ed["hp"]) * ((1.0 + 0.06 * float(sid_c - 1)) if is_b else w_mult)
				w_hp += unit_hp * float(int(grp["count"]) * mult_cnt)
				var unit_g: float = float(ed["gold"]) if is_b else float(maxi(6, int(round(float(ed["gold"]) * g_pace))))
				stage_gold_total += unit_g * float(int(grp["count"]) * mult_cnt)
			if wi < waves_c.size() - 1:
				stage_gold_total += float(w_dict.get("reward_gold", 0))
			if wi == 0 and sid_c == 1 and w_hp > 10000.0:
				push_error("Stage 1 Wave 1 total HP must be <= 10000, got %.0f" % w_hp)
				quit(1)
				return
			if sid_c <= 5 and w_hp <= prev_wave_hp:
				push_error("Stage %d Wave %d total HP (%.0f) must strictly progress over previous wave (%.0f)" % [sid_c, wi + 1, w_hp, prev_wave_hp])
				quit(1)
				return
			prev_wave_hp = w_hp
		var pad_cnt: int = (st_c["turret_pads"] as Array).size() + (st_c["road_pads"] as Array).size()
		var target_60pct_gold: float = float(pad_cnt) * 0.60 * 945.0
		print("   [ECON] Stage %d (%d pads, %d waves): total_gold=%.0fG vs 60%%-maxed target=%.0fG (%.1f Lv.5 towers)" % [
			sid_c, pad_cnt, waves_c.size(), stage_gold_total, target_60pct_gold, stage_gold_total / 945.0
		])
		if stage_gold_total < target_60pct_gold * 0.90 or stage_gold_total > target_60pct_gold * 2.15:
			push_error("Stage %d total gold %.0fG out of 60%%-pad budget range (target %.0fG)" % [sid_c, stage_gold_total, target_60pct_gold])
			quit(1)
			return
	var expected_22: Array[String] = [
		"grunt", "iron_shield", "poacher", "balloon", "arson",
		"splitter", "burrower", "moss_priest", "vine_seal",
		"nest_summoner", "hypno_chime", "bomber_stone", "knight",
		"frost_runner", "frost_mage", "jade_stealth", "gravity_golem", "boar",
		"coffin_golem", "emp_imp", "aegis_guard", "magma_driller",
	]
	for ek: String in expected_22:
		if not seen_enemies.has(ek):
			push_error("Enemy %s is missing from Stage 1-5 waves!" % ek)
			quit(1)
			return

	# Verify 3 sub-waves per wave (Stage 1 Wave 1 = 24 * 3 = 72 spawns) + new 10-gem tangible slot rewards!
	ctrl.selected_stage = 1
	ctrl.is_two_player = true
	ctrl.p1_towers = ["frog", "hedgehog"]
	ctrl.p2_towers = ["dragon", "greedfrog"]
	ctrl.start_match()
	await process_frame
	assert(ctrl.ctx.state["wave_spawns"].size() == 72, "Each wave must spawn 3 sub-waves (24 * 3 = 72 in Stage 1 Wave 1)")

	# Explicitly test 10-gem Slot rewards: miss & damage (+30%)
	var buffs_0: int = ctrl.ctx.state["active_buffs"].size()
	casino_sys.apply_slot_reward(ctrl.ctx, {"symbol_id": "miss", "tier": "miss", "station_pos": Vector3.ZERO})
	assert(ctrl.ctx.state["active_buffs"].size() == buffs_0, "Miss (Thanks for Playing) must grant 0 buffs")
	var dmg_before: float = float(ctrl.ctx.state["mods"]["damage_mult"])
	casino_sys.apply_slot_reward(ctrl.ctx, {"symbol_id": "damage", "tier": "pair", "station_pos": Vector3.ZERO})
	assert(absf(float(ctrl.ctx.state["mods"]["damage_mult"]) - (dmg_before + 0.30)) < 0.001, "Damage slot reward must grant +30% ATK")

	# (5) Verify 2x wave counts & boss count == 1
	var s1_w1_cnt: int = 0
	for g_v: Variant in gd.get_stage(1)["waves"][0]["groups"]:
		s1_w1_cnt += int((g_v as Dictionary)["count"])
	assert(s1_w1_cnt == 24, "Stage 1 Wave 1 must have 24 enemies (2x of 12)")
	var s1_boss_cnt: int = int(gd.get_stage(1)["waves"][4]["groups"][0]["count"])
	assert(s1_boss_cnt == 1, "Boss count must remain 1")

	# (1) Unlimited tower build: build 4 frog towers on 4 pads
	ctrl.ctx.state["gold"] = 5000
	var p1_t: Dictionary = ctrl.ctx.state["players"][0]
	var pads_t: Array = ctrl.ctx.state["stage"]["turret_pads"]
	for pi: int in range(2, 6):
		var built_ok: bool = turret_sys.build_tower_at_pad(ctrl.ctx, p1_t, "frog", pads_t[pi])
		assert(built_ok, "Unlimited tower build must allow >2 towers of same kind")
	assert(turret_sys.count_critter(ctrl.ctx.state, "frog") >= 4, "Must allow 4+ frog towers")

	# (2) Max tower upgrade Lv.5 across all 6 tower types
	for ck_v: Variant in gd.CRITTER_IDS:
		var cmeta: Dictionary = gd.get_critter(String(ck_v))
		assert((cmeta["upgrade_costs"] as Array).size() == 4, "Each tower must have 4 upgrade steps (Lv.1->5)")
	var test_frog: Dictionary = ctrl.ctx.state["critters"][0]
	assert(int(test_frog["level"]) == 1, "Fresh tower starts at Lv.1")
	for expected_lv: int in [2, 3, 4, 5]:
		assert(turret_sys.get_upgrade_cost(ctrl.ctx.state, test_frog) > 0, "Must have positive upgrade cost before Lv.5")
		turret_sys.upgrade_critter_level(test_frog)
		assert(int(test_frog["level"]) == expected_lv, "Tower must reach Lv.%d" % expected_lv)
	assert(turret_sys.get_upgrade_cost(ctrl.ctx.state, test_frog) == 0, "Lv.5 tower upgrade cost must be 0")
	turret_sys.upgrade_critter_level(test_frog)
	assert(int(test_frog["level"]) == 5, "Tower must cap at Lv.5")

	# (3) Partial refill (20% -> 100%) allowed, full (100%) blocked
	var max_a5: int = int(test_frog["max_ammo"])
	test_frog["ammo"] = maxi(1, int(floor(float(max_a5) * 0.2)))
	assert(not turret_sys.is_critter_full(test_frog, "raw_berry"), "20% ammo tower must not be full")
	var fed_partial: bool = turret_sys.feed_critter(ctrl.ctx, test_frog, "raw_berry", p1_t)
	assert(fed_partial and int(test_frog["ammo"]) == max_a5, "Feeding at 20% must top up to 100%")
	assert(turret_sys.is_critter_full(test_frog, "raw_berry"), "100% ammo tower must report full")
	var fed_full: bool = turret_sys.feed_critter(ctrl.ctx, test_frog, "raw_berry", p1_t)
	assert(not fed_full, "Feeding a 100% full tower must be rejected")

	# (4) Poacher tower theft escape: 0 treehouse HP lost, tower permanently gone
	var victim_pad: Dictionary = pads_t[6]
	var built_victim: bool = turret_sys.build_tower_at_pad(ctrl.ctx, p1_t, "hedgehog", victim_pad)
	assert(built_victim, "Victim tower must build on pad[6]")
	var victim_c: Dictionary = ctrl.ctx.state["critters"][-1]
	combat_sys.spawn_enemy(ctrl.ctx, {"kind": "poacher", "lane": "top"})
	var poacher: Dictionary = ctrl.ctx.state["enemies"][-1]
	poacher["x"] = float(victim_c["x"]) + 0.5
	poacher["z"] = float(victim_c["z"])
	var hp_before_theft: int = int(ctrl.ctx.state["base_hp"])
	var critters_before_theft: int = ctrl.ctx.state["critters"].size()
	# Step once so poacher steals victim_c
	combat_sys.update_combat(ctrl.ctx, 0.05)
	assert(poacher["carrying_critter"] == victim_c, "Poacher must steal adjacent placed tower")
	assert(String(victim_c["stolen_by"]) == String(poacher["id"]), "Stolen tower must track thief id")
	# Move poacher to final waypoint so it escapes with the stolen tower
	var ppath: Array = poacher["path"]
	var last_wp: Vector3 = ppath[ppath.size() - 1]
	poacher["wp"] = ppath.size() - 1
	poacher["x"] = last_wp.x
	poacher["z"] = last_wp.z
	combat_sys.update_combat(ctrl.ctx, 0.05)
	assert(int(ctrl.ctx.state["base_hp"]) == hp_before_theft, "Stolen tower escape must NOT reduce base_hp")
	assert(not ctrl.ctx.state["critters"].has(victim_c), "Stolen tower must NOT be returned on escape")
	assert(ctrl.ctx.state["critters"].size() == critters_before_theft - 1, "Critter count must decrease by 1 permanently")

	# (v4.0) Verify 5 core towers x 2 branches = 10 ultimate towers x 2 skills = 20 skills + 0.2x Workshop Modal
	assert(gd.CRITTER_IDS.size() == 5, "Must have 5 core towers (Single/Elemental/AoE/Intercept/Economy)")
	var total_branches: int = 0
	var total_skills: int = 0
	for cid_v: Variant in gd.CRITTER_IDS:
		var brs: Array = gd.get_tower_branches(String(cid_v))
		assert(brs.size() == 2, "Each core tower must have exactly 2 branches")
		total_branches += brs.size()
		for b_v: Variant in brs:
			var sks: Array = (b_v as Dictionary).get("skills", [])
			assert(sks.size() == 2, "Each branch must have exactly 2 upgradeable skills")
			total_skills += sks.size()
	assert(total_branches == 10 and total_skills == 20, "Must have 10 branches and 20 skills total")

	# Open 0.2x Workshop Modal on a Lv.3 tower, pick left branch (F), upgrade both skills (F/E), promote Lv.5 (R), close (G)
	ctrl.ctx.state["gold"] = 5000
	var ws_pad: Dictionary = pads_t[7]
	assert(turret_sys.build_tower_at_pad(ctrl.ctx, p1_t, "greedfrog", ws_pad), "Must build greedfrog for workshop test")
	var ws_c: Dictionary = ctrl.ctx.state["critters"][-1]
	turret_sys.upgrade_critter_level(ws_c) # Lv.2
	turret_sys.upgrade_critter_level(ws_c) # Lv.3
	assert(turret_sys.needs_branch_choice(ws_c), "Lv.3 tower must require branch choice")
	ctrl.ctx.open_tower_workshop(p1_t, ws_c)
	assert(ctrl._workshop_modal.is_open(), "Tower workshop modal must open on Lv.3 tower")
	# Pick right branch (lucky_treasury) via KEY_E
	ctrl._workshop_modal.handle_hotkey(KEY_E)
	assert(String(ws_c["branch"]) == "lucky_treasury" and int(ws_c["level"]) == 4, "Right branch must evolve greedfrog -> lucky_treasury Lv.4")
	# Upgrade Skill 1 (village_interest via F), Skill 2 (lucky_charm via E), and Lv.5 (via R)
	ctrl._workshop_modal.handle_hotkey(KEY_F)
	ctrl._workshop_modal.handle_hotkey(KEY_E)
	ctrl._workshop_modal.handle_hotkey(KEY_R)
	assert(turret_sys.get_tower_skill_lv(ws_c, "village_interest") == 1, "Skill 1 must upgrade to Lv.1")
	assert(turret_sys.get_tower_skill_lv(ws_c, "lucky_charm") == 1, "Skill 2 must upgrade to Lv.1")
	assert(int(ws_c["level"]) == 5, "Branched tower must promote to Lv.5")
	var luck_b: Dictionary = turret_sys.get_lucky_treasury_bonuses(ctrl.ctx.state)
	assert(int(luck_b["arcade_discount"]) >= 10 and float(luck_b["slot_luck"]) > 0.05, "Lucky Treasury must grant arcade discount & slot luck")
	ctrl._workshop_modal.handle_hotkey(KEY_G)
	assert(not ctrl._workshop_modal.is_open(), "Workshop modal must close on G")

	# Explicitly test 10-gem Slot build_towers (+2 Lv.2) & upgrade_towers (+2 levels on field)
	var cnt_before_b: int = ctrl.ctx.state["critters"].size()
	casino_sys.apply_slot_reward(ctrl.ctx, {"symbol_id": "build_towers", "tier": "pair", "station_pos": Vector3.ZERO})
	assert(ctrl.ctx.state["critters"].size() == cnt_before_b + 2, "Build Towers slot reward must build 2 free towers on empty pads")
	var lv_sum_before: int = 0
	for c_v: Variant in ctrl.ctx.state["critters"]:
		lv_sum_before += int((c_v as Dictionary)["level"])
	casino_sys.apply_slot_reward(ctrl.ctx, {"symbol_id": "upgrade_towers", "tier": "pair", "station_pos": Vector3.ZERO})
	var lv_sum_after: int = 0
	for c_v: Variant in ctrl.ctx.state["critters"]:
		lv_sum_after += int((c_v as Dictionary)["level"])
	assert(lv_sum_after == lv_sum_before + 2, "Upgrade Towers slot reward must level up 2 towers on field")

	# Render all 10 3D branch evolutions without errors
	for cid_v: Variant in gd.CRITTER_IDS:
		var cid_s: String = String(cid_v)
		for b_v: Variant in gd.get_tower_branches(cid_s):
			var bid_s: String = String((b_v as Dictionary)["id"])
			var tc: Dictionary = turret_sys.make_critter(ctrl.ctx, cid_s, 0.0, 0.0, "", 0)
			tc["level"] = 4
			tc["branch"] = bid_s
			tc["skills"] = {"acorn_guards": 3}
			ctrl.ctx.state["critters"].append(tc)
	ctrl.sync_3d_scene(0.05)
	print("[TEST 5/7] v4.0 5-Tower x 2-Branch x 2-Skill + 0.2x Workshop Modal + 10 3D Evolutions OK")

	# === v5.0 TESTS: All 26 Enemy 3D Models + Hardcore 3-Type Resistance + All 12 Mechanics ===
	ctrl.ctx.state["enemies"].clear()
	var all_26: Array[String] = expected_22.duplicate()
	all_26.append_array(["gem_pebble", "boss", "boss_frost", "boss_paladin"])
	for ek26: String in all_26:
		combat_sys.spawn_enemy(ctrl.ctx, {"kind": ek26, "lane": "top"})
	ctrl.sync_3d_scene(0.05)

	# Hardcore 3-type resistance check: iron_shield (92% phys_res, 0% elem_res) resists even armor_bypass!
	ctrl.ctx.state["enemies"].clear()
	combat_sys.spawn_enemy(ctrl.ctx, {"kind": "iron_shield", "lane": "top"})
	var sh_e: Dictionary = ctrl.ctx.state["enemies"][-1]
	var hp0_sh: float = float(sh_e["hp"])
	combat_sys.apply_damage(ctrl.ctx, sh_e, 100.0, {"dmg_type": "phys", "armor_bypass": 0.35})
	var phys_taken: float = hp0_sh - float(sh_e["hp"])
	var hp1_sh: float = float(sh_e["hp"])
	combat_sys.apply_damage(ctrl.ctx, sh_e, 100.0, {"dmg_type": "elem"})
	var elem_taken: float = hp1_sh - float(sh_e["hp"])
	if not (phys_taken <= 14.0 and elem_taken >= 95.0):
		push_error("Aggressive 92%% phys_res failed: phys_taken=%.1f elem_taken=%.1f" % [phys_taken, elem_taken])
		quit(1)
		return
	# Verify flat KR tower build cost (no 1.45x duplicate tax)
	var c_f1: int = turret_sys.get_summon_cost(ctrl.ctx.state, "frog")
	if c_f1 != 70:
		push_error("Flat KR frog build cost must remain 70G regardless of owned count, got %dG" % c_f1)
		quit(1)
		return

	# Burrow immunity & surface via hits_burrowed
	combat_sys.spawn_enemy(ctrl.ctx, {"kind": "burrower", "lane": "top", "x": 0.0, "z": 0.0})
	var bur_e: Dictionary = ctrl.ctx.state["enemies"][-1]
	bur_e["burrowed"] = true
	if not combat_sys.find_enemy_in_range(ctrl.ctx.state, 0.0, 0.0, 5.0).is_empty():
		var found_b: Dictionary = combat_sys.find_enemy_in_range(ctrl.ctx.state, 0.0, 0.0, 5.0)
		if found_b == bur_e:
			push_error("Burrowed enemy must not be targetable by find_enemy_in_range")
			quit(1)
			return
	var bur_hp0: float = float(bur_e["hp"])
	combat_sys.apply_damage(ctrl.ctx, bur_e, 100.0, {"dmg_type": "phys"})
	if float(bur_e["hp"]) != bur_hp0:
		push_error("Burrowed enemy must ignore normal non-burrow hits")
		quit(1)
		return
	combat_sys.apply_damage(ctrl.ctx, bur_e, 100.0, {"dmg_type": "blast", "hits_burrowed": true})
	if bool(bur_e["burrowed"]) or float(bur_e["hp"]) >= bur_hp0:
		push_error("hits_burrowed attack must surface and damage burrowed enemy")
		quit(1)
		return

	# Stealth untargetable + hero reveal
	ctrl.ctx.state["enemies"].clear()
	combat_sys.spawn_enemy(ctrl.ctx, {"kind": "jade_stealth", "lane": "top", "x": 15.0, "z": 10.0})
	var st_e: Dictionary = ctrl.ctx.state["enemies"][-1]
	if not bool(st_e["stealthed"]) or not combat_sys.find_enemy_in_range(ctrl.ctx.state, 15.0, 10.0, 5.0).is_empty():
		push_error("jade_stealth must start stealthed and untargetable")
		quit(1)
		return
	p1_t["x"] = 15.5
	p1_t["z"] = 10.0
	combat_sys.update_combat(ctrl.ctx, 0.05)
	if bool(st_e["stealthed"]):
		push_error("Hero proximity must reveal jade_stealth")
		quit(1)
		return

	# Coffin Golem death spawns 2 flying balloons
	ctrl.ctx.state["enemies"].clear()
	combat_sys.spawn_enemy(ctrl.ctx, {"kind": "coffin_golem", "lane": "top", "x": 0.0, "z": 0.0})
	var cof_e: Dictionary = ctrl.ctx.state["enemies"][-1]
	cof_e["hp"] = 0.0
	combat_sys.update_combat(ctrl.ctx, 0.05)
	var balloon_cnt: int = 0
	for ce_v: Variant in ctrl.ctx.state["enemies"]:
		if String((ce_v as Dictionary)["kind"]) == "balloon":
			balloon_cnt += 1
	if balloon_cnt != 2:
		push_error("coffin_golem death must spawn 2 flying balloons, got %d" % balloon_cnt)
		quit(1)
		return

	# Vine Seal + E/J smash + Hypno Chime sleep + teammate wake + EMP silence
	test_frog["sealed_timer"] = 7.0
	p1_t["x"] = float(test_frog["x"]) + 0.6
	p1_t["z"] = float(test_frog["z"])
	interact_sys.do_interact(ctrl.ctx, p1_t)
	if float(test_frog["sealed_timer"]) > 0.0:
		push_error("E/J interact must smash stone vines sealing a tower")
		quit(1)
		return
	var p2_t: Dictionary = ctrl.ctx.state["players"][1]
	p2_t["hero_id"] = "rabbit"
	p2_t["sleep_timer"] = 4.5
	p2_t["x"] = float(p1_t["x"]) + 0.8
	p2_t["z"] = float(p1_t["z"])
	interact_sys.do_interact(ctrl.ctx, p1_t)
	if float(p2_t["sleep_timer"]) > 0.0:
		push_error("Teammate E/J must wake hypnotized non-koala hero")
		quit(1)
		return
	p2_t["silence_timer"] = 4.0
	p2_t["ult_cd"] = 0.0
	hero_sys.do_hero_ult(ctrl.ctx, p2_t)
	if float(p2_t["ult_cd"]) > 0.0:
		push_error("Silenced hero must not cast signature ultimate")
		quit(1)
		return
	p2_t["silence_timer"] = 0.0

	# Hypno Chime close-range nerf check: 4.2 units must NOT sleep hero, 2.0 units sleeps <= 2.8s
	ctrl.ctx.state["enemies"].clear()
	combat_sys.spawn_enemy(ctrl.ctx, {"kind": "hypno_chime", "lane": "top", "x": 0.0, "z": 0.0})
	var hc_e: Dictionary = ctrl.ctx.state["enemies"][-1]
	hc_e["ability_cd"] = 0.0
	p1_t["sleep_timer"] = 0.0
	p1_t["x"] = 4.2
	p1_t["z"] = 0.0
	p2_t["sleep_timer"] = 0.0
	p2_t["x"] = 9.0
	p2_t["z"] = 0.0
	combat_sys.update_combat(ctrl.ctx, 0.05)
	if float(p1_t["sleep_timer"]) > 0.0:
		push_error("Nerfed hypno_chime must NOT hypnotize hero at 4.2 units (max range 2.8)")
		quit(1)
		return
	hc_e["ability_cd"] = 0.0
	p1_t["x"] = 1.8
	p1_t["z"] = 0.0
	combat_sys.update_combat(ctrl.ctx, 0.05)
	if float(p1_t["sleep_timer"]) <= 0.0 or float(p1_t["sleep_timer"]) > 2.85:
		push_error("Nerfed hypno_chime must hypnotize at 1.8 units for <= 2.8s, got %.2fs" % float(p1_t["sleep_timer"]))
		quit(1)
		return
	p1_t["sleep_timer"] = 0.0

	# Aegis Guard 35% damage reduction aura
	ctrl.ctx.state["enemies"].clear()
	combat_sys.spawn_enemy(ctrl.ctx, {"kind": "aegis_guard", "lane": "top", "x": 0.0, "z": 0.0})
	combat_sys.spawn_enemy(ctrl.ctx, {"kind": "grunt", "lane": "top", "x": 1.0, "z": 0.0})
	combat_sys.update_combat(ctrl.ctx, 0.05)
	var gr_e: Dictionary = ctrl.ctx.state["enemies"][-1]
	if not bool(gr_e.get("aegis_buffed", false)):
		push_error("Aegis Guard must grant aegis_buffed aura to nearby allies")
		quit(1)
		return
	print("[TEST 5.5/7] v5.0 26 Enemy 3D Models + Hardcore 3-Type Resistance + 12 TD Mechanics OK")

	# Verify seamless wave clear -> Gem bonus -> auto next wave (NO inter-wave upgrade modal!)
	ctrl.ctx.state["enemies"].clear()
	for idx: int in range(ctrl.ctx.state["spawned_flags"].size()):
		ctrl.ctx.state["spawned_flags"][idx] = true
	var gems_before: int = int(ctrl.ctx.state["gems"])
	ctrl.step_match(0.05)
	assert(bool(ctrl.ctx.state.get("wave_cleared_waiting", false)), "Wave clear must enter seamless breather without modal")
	assert(int(ctrl.ctx.state["gems"]) > gems_before, "Wave clear must grant Gems for Slot Machine")
	for _w: int in range(105):
		ctrl.step_match(0.05)
	assert(int(ctrl.ctx.state["wave_index"]) == 1, "Next wave must auto-start after breather")
	print("[TEST 6/7] Seamless wave clear -> Gem bonus -> auto next wave OK")

	# Clean teardown
	ctrl.show_screen("title")
	ctrl.queue_free()
	await process_frame
	await process_frame
	print("[TEST 7/7] Clean scene teardown OK")
	print("[PASS] ALL OVERRUSHED v5.0 ANIMAL VILLAGE REGRESSION TESTS PASSED!")
	quit(0)
