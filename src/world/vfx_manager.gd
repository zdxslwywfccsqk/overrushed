class_name VfxManager
extends RefCounted

## OverRushed — 3D Visual Effects & Co-op Tether Manager (Godot 4.4)
## Manages transient 3D particle bursts, expanding shockwave rings, lightning bolts,
## and the glowing 3D Co-op Tether Beam connecting P1 and P2 during Heavy Carry.

# === STATE ===
var vfx_root: Node3D = null
var tether_beam: MeshInstance3D = null
var tether_mat: StandardMaterial3D = null
var _particles: Array = []
var _rings: Array = []
var _bolts: Array = []


# === LIFECYCLE ===
func setup(parent_vfx_root: Node3D, scene_root: Node3D) -> void:
	vfx_root = parent_vfx_root

	if is_instance_valid(tether_beam):
		tether_beam.queue_free()
		tether_beam = null

	tether_beam = MeshInstance3D.new()
	var cyl: CylinderMesh = CylinderMesh.new()
	cyl.top_radius = 0.09
	cyl.bottom_radius = 0.09
	cyl.height = 1.0
	tether_beam.mesh = cyl

	tether_mat = StandardMaterial3D.new()
	tether_mat.albedo_color = Color(1.0, 0.85, 0.35, 0.88)
	tether_mat.emission_enabled = true
	tether_mat.emission = Color(1.0, 0.80, 0.25)
	tether_mat.emission_energy_multiplier = 1.4
	tether_mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	tether_mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	tether_beam.material_override = tether_mat
	tether_beam.visible = false

	if is_instance_valid(scene_root):
		scene_root.add_child(tether_beam)


func clear() -> void:
	for pt_v in _particles:
		var pt: Dictionary = pt_v
		var nd: Node3D = pt.get("node", null)
		if is_instance_valid(nd):
			nd.queue_free()
	_particles.clear()

	for r_v in _rings:
		var r: Dictionary = r_v
		var nd: Node3D = r.get("node", null)
		if is_instance_valid(nd):
			nd.queue_free()
	_rings.clear()

	for b_v in _bolts:
		var b: Dictionary = b_v
		var nd: Node3D = b.get("node", null)
		if is_instance_valid(nd):
			nd.queue_free()
	_bolts.clear()

	if is_instance_valid(vfx_root):
		for ch in vfx_root.get_children():
			ch.queue_free()

	if is_instance_valid(tether_beam):
		tether_beam.visible = false


# === VFX SPAWNERS ===
func spawn_particles(x: float, z: float, col: Color, count: int = 10) -> void:
	if not is_instance_valid(vfx_root):
		return
	var mat: StandardMaterial3D = StandardMaterial3D.new()
	mat.albedo_color = col
	mat.emission_enabled = true
	mat.emission = col
	mat.emission_energy_multiplier = 0.7
	mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED

	var sm: SphereMesh = SphereMesh.new()
	sm.radius = 0.11
	sm.height = 0.22
	sm.radial_segments = 6
	sm.rings = 4

	for _i in range(count):
		var mi: MeshInstance3D = MeshInstance3D.new()
		mi.mesh = sm
		mi.material_override = mat
		mi.position = Vector3(x, 0.55 + randf() * 0.4, z)
		vfx_root.add_child(mi)
		var ang: float = randf() * TAU
		var spd: float = randf_range(1.6, 4.8)
		_particles.append({
			"node": mi,
			"vx": cos(ang) * spd,
			"vy": randf_range(2.2, 5.2),
			"vz": sin(ang) * spd,
			"life": randf_range(0.35, 0.7),
			"max_life": 0.7,
		})


func spawn_shock_ring(x: float, z: float, max_r: float, col: Color, dur: float = 0.45) -> void:
	if not is_instance_valid(vfx_root):
		return
	var mi: MeshInstance3D = MeshInstance3D.new()
	var tm: TorusMesh = TorusMesh.new()
	tm.inner_radius = 0.78
	tm.outer_radius = 1.0
	mi.mesh = tm

	var mat: StandardMaterial3D = StandardMaterial3D.new()
	mat.albedo_color = col
	mat.emission_enabled = true
	mat.emission = col
	mat.emission_energy_multiplier = 1.2
	mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	mi.material_override = mat
	mi.position = Vector3(x, 0.16, z)
	mi.scale = Vector3(0.4, 0.25, 0.4)
	vfx_root.add_child(mi)

	_rings.append({
		"node": mi,
		"mat": mat,
		"max_r": max_r,
		"life": dur,
		"max_life": dur,
	})


func spawn_lightning_bolt(x: float, z: float, col: Color = Color(1.0, 0.85, 0.30)) -> void:
	if not is_instance_valid(vfx_root):
		return
	var mi: MeshInstance3D = MeshInstance3D.new()
	var cm: CylinderMesh = CylinderMesh.new()
	cm.top_radius = 0.14
	cm.bottom_radius = 0.28
	cm.height = 12.0
	mi.mesh = cm

	var mat: StandardMaterial3D = StandardMaterial3D.new()
	mat.albedo_color = col
	mat.emission_enabled = true
	mat.emission = col
	mat.emission_energy_multiplier = 2.0
	mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	mi.material_override = mat
	mi.position = Vector3(x, 6.0, z)
	vfx_root.add_child(mi)

	_bolts.append({
		"node": mi,
		"mat": mat,
		"life": 0.36,
		"max_life": 0.36,
	})


# === PER-FRAME UPDATES ===
func update_tether(
	active: bool,
	p1_pos: Vector3 = Vector3.ZERO,
	p2_pos: Vector3 = Vector3.ZERO
) -> void:
	if not is_instance_valid(tether_beam):
		return
	if not active:
		tether_beam.visible = false
		return
	var diff: Vector3 = p2_pos - p1_pos
	var len_d: float = maxf(0.1, diff.length())
	tether_beam.visible = true
	tether_beam.position = (p1_pos + p2_pos) * 0.5
	tether_beam.scale = Vector3(1.0, len_d, 1.0)
	tether_beam.rotation = Vector3(0.0, -atan2(diff.z, diff.x), PI * 0.5)


func update(dt: float) -> void:
	var keep_particles: Array = []
	for pt_v in _particles:
		var pt: Dictionary = pt_v
		var life: float = float(pt["life"]) - dt
		pt["life"] = life
		var nd: Node3D = pt["node"]
		if life <= 0.0:
			if is_instance_valid(nd):
				nd.queue_free()
		elif is_instance_valid(nd):
			var vy: float = float(pt["vy"]) - 9.8 * dt
			pt["vy"] = vy
			nd.position += Vector3(float(pt["vx"]) * dt, vy * dt, float(pt["vz"]) * dt)
			nd.position.y = maxf(0.08, nd.position.y)
			nd.scale = Vector3.ONE * maxf(0.05, life / float(pt["max_life"]))
			keep_particles.append(pt)
	_particles = keep_particles

	var keep_rings: Array = []
	for r_v in _rings:
		var r: Dictionary = r_v
		var life: float = float(r["life"]) - dt
		r["life"] = life
		var nd: Node3D = r["node"]
		if life <= 0.0:
			if is_instance_valid(nd):
				nd.queue_free()
		elif is_instance_valid(nd):
			var prog: float = 1.0 - life / float(r["max_life"])
			var rad: float = 0.4 + prog * float(r["max_r"])
			nd.scale = Vector3(rad, 0.25, rad)
			var mat: StandardMaterial3D = r["mat"]
			mat.albedo_color.a = (1.0 - prog) * 0.85
			keep_rings.append(r)
	_rings = keep_rings

	var keep_bolts: Array = []
	for b_v in _bolts:
		var b: Dictionary = b_v
		var life: float = float(b["life"]) - dt
		b["life"] = life
		var nd: Node3D = b["node"]
		if life <= 0.0:
			if is_instance_valid(nd):
				nd.queue_free()
		elif is_instance_valid(nd):
			var mat: StandardMaterial3D = b["mat"]
			mat.albedo_color.a = life / float(b["max_life"])
			keep_bolts.append(b)
	_bolts = keep_bolts
