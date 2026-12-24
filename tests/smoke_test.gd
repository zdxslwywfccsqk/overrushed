extends SceneTree
## Automated headless regression suite for OverRushed v3.0 (Animal Village vs Living Stone Spirits).
## Run via: tools/verify_godot.ps1 or:
##   Godot_v4.4.1-stable_win64_console.exe --headless --path . --script res://tests/smoke_test.gd


func _init() -> void:
	call_deferred("_run_suite")


func _run_suite() -> void:
	# Wait one frame so project.godot Autoloads (GameData, SoundFX, ModelFactory) are mounted.
	await process_frame

	var combat_sys: GDScript = load("res://src/gameplay/combat_system.gd") as GDScript
	var turret_sys: GDScript = load("res://src/gameplay/turret_system.gd") as GDScript
	var coop_sys: GDScript = load("res://src/gameplay/coop_system.gd") as GDScript
	var casino_sys: GDScript = load("res://src/gameplay/casino_system.gd") as GDScript
	var hero_sys: GDScript = load("res://src/gameplay/hero_system.gd") as GDScript
	var interact_sys: GDScript = load("res://src/gameplay/interaction_system.gd") as GDScript

	var main_scene: PackedScene = load("res://src/main/main.tscn") as PackedScene
	assert(main_scene != null, "Failed to load res://src/main/main.tscn")
	var ctrl: Node3D = main_scene.instantiate() as Node3D
	root.add_child(ctrl)
	await process_frame
	print("[TEST 1/6] v3.0 Animal Village title screen & 5-hero 3D showcase mounted OK")

	# Stage Select previews across all 3 Animal Villages
	ctrl.show_screen("select")
	await process_frame
	for sid: int in [1, 2, 3]:
		ctrl.selected_stage = sid
		ctrl.load_diorama(sid)
		ctrl.refresh_select_view()
		await process_frame
	print("[TEST 2/6] All 3 Animal Village 2.5D dioramas built OK")

	# Hero Hall modal across all 5 heroes
	for hid_v: Variant in GameData.HERO_IDS:
		ctrl.open_hero_hall(String(hid_v))
		await process_frame
	ctrl.close_hero_hall()
	print("[TEST 3/6] Hero Skill Hall verified for all 5 heroes OK")

	# Full combat + Asymmetric 2-tower direct build + Dual Economy + Slot Machine + Lucky Arcade
	for sid: int in [1, 2, 3]:
		ctrl.selected_stage = sid
		ctrl.is_two_player = true
		ctrl.p1_hero_idx = (sid - 1) % 5
		ctrl.p2_hero_idx = sid % 5
		ctrl.p1_towers = ["frog", "slime"]
		ctrl.p2_towers = ["dragon", "hedgehog"]
		ctrl.start_match()
		await process_frame

		for _f: int in range(20):
			ctrl.step_match(0.05)
			ctrl.sync_3d_scene(0.05)

		var p1: Dictionary = ctrl.ctx.state["players"][0]
		var p2: Dictionary = ctrl.ctx.state["players"][1]
		var pads: Array = ctrl.ctx.state["stage"]["turret_pads"]
		assert(pads.size() >= 10, "Each village must have at least 10 build plots")

		# Direct build P1's 2nd tower on pad[1] & P2's 1st tower on pad[2]
		ctrl.ctx.state["gold"] = 500
		ctrl.ctx.state["gems"] = 6
		var b1: bool = turret_sys.build_tower_at_pad(ctrl.ctx, p1, String(p1["towers"][1]), pads[1])
		var b2: bool = turret_sys.build_tower_at_pad(ctrl.ctx, p2, String(p2["towers"][0]), pads[2])
		assert(b1 and b2, "Direct build on village house plots must succeed")

		# Trigger Gem Slot Machine (3-reel bullet-time) & claim reward
		var spun: bool = casino_sys.try_start_slot_spin(ctrl.ctx, p1, Vector3.ZERO)
		assert(spun, "Gem Slot Machine spin must succeed with >= 2 gems")
		for _s: int in range(36):
			ctrl._slot_modal.update(0.06)
		ctrl._slot_modal.try_confirm()
		assert(int(ctrl.ctx.state["slot_buff_count"]) >= 1, "Slot reward must register active buff")

		# Trigger Lucky Arcade House (50G random mystery)
		var arc: bool = casino_sys.play_lucky_arcade(ctrl.ctx, p2, Vector3.ZERO)
		assert(arc, "Lucky Arcade roll must succeed with >= 50G")

		# Spawn Stone Spirit Boss + Gem Pebble and test Co-op + Hero Basic & Signature Skills
		var boss_kind: String = "boss" if sid == 1 else ("boss_frost" if sid == 2 else "boss_paladin")
		combat_sys.spawn_enemy(ctrl.ctx, {"kind": boss_kind, "lane": "top"})
		combat_sys.spawn_enemy(ctrl.ctx, {"kind": "gem_pebble", "lane": "bot"})
		var boss: Dictionary = ctrl.ctx.state["enemies"][-2]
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

		for _f: int in range(15):
			ctrl.step_match(0.05)
			ctrl.sync_3d_scene(0.05)
		print("[TEST 4/6] Village %d combat + build + casino OK (plots=%d, critters=%d, gold=%d, gems=%d, buffs=%d)" % [
			sid,
			pads.size(),
			ctrl.ctx.state["critters"].size(),
			int(ctrl.ctx.state["gold"]),
			int(ctrl.ctx.state["gems"]),
			int(ctrl.ctx.state["slot_buff_count"]),
		])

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
	print("[TEST 5/6] Seamless wave clear -> Gem bonus -> auto next wave OK")

	# Clean teardown
	ctrl.show_screen("title")
	ctrl.queue_free()
	await process_frame
	await process_frame
	print("[TEST 6/6] Clean scene teardown OK")
	print("[PASS] ALL OVERRUSHED v3.0 ANIMAL VILLAGE REGRESSION TESTS PASSED!")
	quit(0)
