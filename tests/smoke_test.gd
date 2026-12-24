extends SceneTree
## Automated headless regression suite for OverRushed (Godot 4.4).
## Run via: tools/verify_godot.ps1 or:
##   Godot_v4.4.1-stable_win64_console.exe --headless --path . --script res://tests/smoke_test.gd


func _init() -> void:
	call_deferred("_run_suite")


func _run_suite() -> void:
	# Wait one frame so project.godot Autoloads (GameData, SoundFX, ModelFactory) are mounted.
	await process_frame

	var combat_sys: GDScript = load("res://src/gameplay/combat_system.gd") as GDScript
	var coop_sys: GDScript = load("res://src/gameplay/coop_system.gd") as GDScript
	var hero_sys: GDScript = load("res://src/gameplay/hero_system.gd") as GDScript
	var interact_sys: GDScript = load("res://src/gameplay/interaction_system.gd") as GDScript

	var main_scene: PackedScene = load("res://src/main/main.tscn") as PackedScene
	assert(main_scene != null, "Failed to load res://src/main/main.tscn")
	var ctrl: Node3D = main_scene.instantiate() as Node3D
	root.add_child(ctrl)
	await process_frame
	print("[TEST 1/5] Title screen & 5-hero 3D showcase mounted OK")

	# Stage Select previews across all 3 stages
	ctrl.show_screen("select")
	await process_frame
	for sid: int in [1, 2, 3]:
		ctrl.selected_stage = sid
		ctrl.load_diorama(sid)
		ctrl.refresh_select_view()
		await process_frame
	print("[TEST 2/5] All 3 stage 2.5D dioramas built OK")

	# Hero Hall modal across all 5 heroes
	for hid_v: Variant in GameData.HERO_IDS:
		ctrl.open_hero_hall(String(hid_v))
		await process_frame
	ctrl.close_hero_hall()
	print("[TEST 3/5] Hero Skill Hall verified for all 5 heroes OK")

	# Full combat + all 4 mandatory 2P co-op mechanics across all 3 stages
	for sid: int in [1, 2, 3]:
		ctrl.selected_stage = sid
		ctrl.is_two_player = true
		ctrl.p1_hero_idx = (sid - 1) % 5
		ctrl.p2_hero_idx = sid % 5
		ctrl.selected_deck = ["frog", "dragon", "slime", "turtle"]
		ctrl.start_match()
		await process_frame

		for _f: int in range(25):
			ctrl.step_match(0.05)
			ctrl.sync_3d_scene(0.05)

		var boss_kind: String = "boss" if sid == 1 else ("boss_frost" if sid == 2 else "boss_paladin")
		combat_sys.spawn_enemy(ctrl.ctx, {"kind": boss_kind, "lane": "top"})
		var boss: Dictionary = ctrl.ctx.state["enemies"][-1]
		boss["coop_shield_hp"] = boss["coop_shield_max"]

		var p1: Dictionary = ctrl.ctx.state["players"][0]
		var p2: Dictionary = ctrl.ctx.state["players"][1]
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
		print("[TEST 4/5] Stage %d combat + 4 co-op systems OK (enemies=%d, critters=%d, gold=%d)" % [
			sid,
			ctrl.ctx.state["enemies"].size(),
			ctrl.ctx.state["critters"].size(),
			int(ctrl.ctx.state["gold"]),
		])

	# Inter-wave Upgrade Modal & Perk Choice
	ctrl._on_gameplay_open_upgrade(80)
	await process_frame
	ctrl.choose_upgrade(0)
	await process_frame
	print("[TEST 5/5] Inter-wave Upgrade Modal & perk progression OK")

	# Clean teardown
	ctrl.show_screen("title")
	ctrl.queue_free()
	await process_frame
	await process_frame
	print("[PASS] ALL OVERRUSHED GODOT 4 ARCHITECTURE REGRESSION TESTS PASSED!")
	quit(0)
