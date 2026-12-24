class_name SfxLibrary
extends RefCounted
## Procedural Nintendo-style SFX clip library for OverRushed.
## Synthesizes all 27 in-memory `AudioStreamWAV` clips (23 core cartoon SFX +
## 4 signature 2P co-op sounds) via `PcmSynth` with zero external audio assets.

const Synth = preload("res://src/audio/pcm_synth.gd")


# === PUBLIC LIBRARY BUILDER ===

static func build_all_clips() -> Dictionary:
	var clips: Dictionary = {}

	# Core Nintendo Cartoon SFX (23)
	clips["click"] = Synth.synth_chirp(820.0, 1240.0, 0.055, Synth.WAVE_TRI, 42.0, 0.58, 0.14, 0.55)
	clips["coin"] = Synth.synth_notes(
		PackedFloat32Array([987.77, 1318.51]),
		PackedFloat32Array([0.068, 0.175]),
		Synth.WAVE_BELL_PULSE, 0.25, 0.35, 0.62, 0.42
	)
	clips["summon"] = _build_summon()
	clips["levelup"] = Synth.synth_notes(
		PackedFloat32Array([523.25, 659.25, 783.99, 1046.50]),
		PackedFloat32Array([0.065, 0.065, 0.065, 0.165]),
		Synth.WAVE_BELL_PULSE, 0.30, 0.32, 0.60, 0.40
	)
	clips["thunder"] = _build_thunder()
	clips["punch"] = Synth.synth_chirp(270.0, 62.0, 0.115, Synth.WAVE_SINE, 24.0, 0.78, 0.48, 0.28)
	clips["magic"] = Synth.synth_notes(
		PackedFloat32Array([1046.50, 1318.51, 1567.98, 2093.00]),
		PackedFloat32Array([0.055, 0.055, 0.055, 0.135]),
		Synth.WAVE_SINE, 0.50, 0.45, 0.54, 0.55
	)
	clips["clock"] = _build_clock()
	clips["snore"] = _build_snore()
	clips["pop"] = Synth.synth_chirp(290.0, 920.0, 0.072, Synth.WAVE_SINE, 30.0, 0.70, 0.05, 0.60)
	clips["pick"] = Synth.synth_notes(
		PackedFloat32Array([440.0, 659.25]),
		PackedFloat32Array([0.036, 0.054]),
		Synth.WAVE_TRI, 0.50, 0.18, 0.64, 0.60
	)
	clips["drop"] = Synth.synth_chirp(410.0, 175.0, 0.095, Synth.WAVE_TRI, 25.0, 0.68, 0.08, 0.40)
	clips["toss"] = Synth.synth_chirp(360.0, 860.0, 0.155, Synth.WAVE_SINE, 14.0, 0.58, 0.22, 0.24)
	clips["chomp"] = _build_chomp()
	clips["boom"] = _build_boom(false)
	clips["boom_big"] = _build_boom(true)
	clips["splash"] = _build_splash()
	clips["bell"] = _build_bell()
	clips["bonk"] = _build_bonk()
	clips["sizzle"] = _build_sizzle()
	clips["alert"] = Synth.synth_notes(
		PackedFloat32Array([880.0, 1174.66]),
		PackedFloat32Array([0.090, 0.125]),
		Synth.WAVE_PULSE, 0.35, 0.20, 0.58, 0.35
	)
	clips["sneeze"] = _build_sneeze()
	clips["win"] = _build_win()

	# Signature 2P Co-op Sounds (4)
	clips["relay_combo"] = _build_relay_combo()
	clips["heavy_link"] = _build_heavy_link()
	clips["coop_bell_sync"] = _build_coop_bell_sync()
	clips["dual_ultimate"] = _build_dual_ultimate()

	return clips


# === BESPOKE CORE CARTOON SFX BUILDERS ===

static func _build_summon() -> AudioStreamWAV:
	var sr: int = Synth.SAMPLE_RATE
	var inv_sr: float = Synth.INV_SR
	var n: int = int(0.28 * sr)
	var buf: PackedByteArray = Synth.alloc_pcm(n)

	var p1: float = 0.0
	var p2: float = 0.0
	var pv: float = 0.0
	var freq: float = 310.0
	var freq_mul: float = pow(980.0 / 310.0, 1.0 / float(n))
	var env: float = 1.0
	var env_mul: float = exp(-5.2 * inv_sr)
	var fade_in: int = 44
	var fade_out: int = 160

	for i: int in range(n):
		pv += 18.0 * inv_sr
		if pv >= 1.0:
			pv -= 1.0
		var f_cur: float = freq * (1.0 + 0.035 * sin(pv * TAU))
		freq *= freq_mul

		p1 += f_cur * inv_sr
		if p1 >= 1.0:
			p1 -= 1.0
		p2 += f_cur * 2.0 * inv_sr
		if p2 >= 1.0:
			p2 -= 1.0

		var tri: float = 1.0 - 4.0 * absf(p1 - 0.5)
		var bell: float = sin(p2 * TAU)
		var s: float = tri * 0.62 + bell * 0.38

		var w: float = env * 0.64
		if i < fade_in:
			w *= float(i) / float(fade_in)
		elif i > n - fade_out:
			w *= float(n - i) / float(fade_out)

		buf.encode_s16(i * 2, clampi(int(s * w * 31128.0), -31128, 31128))
		env *= env_mul

	return Synth.to_wav(buf)


static func _build_thunder() -> AudioStreamWAV:
	var sr: int = Synth.SAMPLE_RATE
	var inv_sr: float = Synth.INV_SR
	var inv_rng: float = Synth.INV_RNG_HALF
	var n: int = int(0.42 * sr)
	var buf: PackedByteArray = Synth.alloc_pcm(n)

	var rng: int = 918273
	var lp_rumble: float = 0.0
	var lp_crack: float = 0.0
	var p_sub: float = 0.0
	var f_sub: float = 105.0
	var f_mul: float = pow(38.0 / 105.0, 1.0 / float(n))
	var env_crack: float = 1.0
	var crack_mul: float = exp(-28.0 * inv_sr)
	var env_rumble: float = 1.0
	var rumble_mul: float = exp(-5.2 * inv_sr)
	var fade_out: int = 240

	for i: int in range(n):
		rng = (rng * 1664525 + 1013904223) & 0x7FFFFFFF
		var nz: float = float(rng) * inv_rng - 1.0

		lp_crack += 0.45 * (nz - lp_crack)
		lp_rumble += 0.065 * (nz - lp_rumble)

		p_sub += f_sub * inv_sr
		if p_sub >= 1.0:
			p_sub -= 1.0
		f_sub *= f_mul

		var flutter: float = 0.78 + 0.22 * sin(float(i) * inv_sr * TAU * 14.0)
		var s: float = lp_crack * env_crack * 0.72 + (lp_rumble * 1.9 * flutter + sin(p_sub * TAU) * 0.48) * env_rumble

		var w: float = 0.80
		if i < 22:
			w *= float(i) / 22.0
		elif i > n - fade_out:
			w *= float(n - i) / float(fade_out)

		buf.encode_s16(i * 2, clampi(int(s * w * 31128.0), -31128, 31128))
		env_crack *= crack_mul
		env_rumble *= rumble_mul

	return Synth.to_wav(buf)


static func _build_clock() -> AudioStreamWAV:
	var sr: int = Synth.SAMPLE_RATE
	var inv_sr: float = Synth.INV_SR
	var inv_rng: float = Synth.INV_RNG_HALF
	var n: int = int(0.115 * sr)
	var buf: PackedByteArray = Synth.alloc_pcm(n)

	var split: int = int(0.055 * sr)
	var p: float = 0.0
	var p2: float = 0.0
	var env: float = 1.0
	var decay_mul: float = exp(-95.0 * inv_sr)
	var rng: int = 445566

	for i: int in range(n):
		var local_i: int = i if i < split else (i - split)
		if i == split:
			env = 0.85
			p = 0.0
			p2 = 0.0
		var f: float = 1480.0 if i < split else 1080.0
		p += f * inv_sr
		if p >= 1.0:
			p -= 1.0
		p2 += f * 2.52 * inv_sr
		if p2 >= 1.0:
			p2 -= 1.0

		rng = (rng * 1664525 + 1013904223) & 0x7FFFFFFF
		var nz: float = float(rng) * inv_rng - 1.0
		var click_nz: float = nz * (0.28 if local_i < 40 else 0.0)
		var wood: float = sin(p * TAU) * 0.75 + sin(p2 * TAU) * 0.25
		var s: float = (wood + click_nz) * env * 0.72

		if local_i < 16:
			s *= float(local_i) / 16.0
		buf.encode_s16(i * 2, clampi(int(s * 31128.0), -31128, 31128))
		env *= decay_mul

	return Synth.to_wav(buf)


static func _build_snore() -> AudioStreamWAV:
	var sr: int = Synth.SAMPLE_RATE
	var inv_sr: float = Synth.INV_SR
	var inv_rng: float = Synth.INV_RNG_HALF
	var n: int = int(0.34 * sr)
	var buf: PackedByteArray = Synth.alloc_pcm(n)

	var p: float = 0.0
	var p_mod: float = 0.0
	var freq: float = 142.0
	var freq_mul: float = pow(96.0 / 142.0, 1.0 / float(n))
	var rng: int = 776655
	var lp: float = 0.0
	var lp_n: float = 0.0
	var atk: int = int(0.055 * sr)
	var rel: int = int(0.090 * sr)

	for i: int in range(n):
		p += freq * inv_sr
		if p >= 1.0:
			p -= 1.0
		freq *= freq_mul

		p_mod += 23.0 * inv_sr
		if p_mod >= 1.0:
			p_mod -= 1.0
		var flutter: float = 0.55 + 0.45 * sin(p_mod * TAU)

		var saw: float = 2.0 * p - 1.0
		lp += 0.14 * (saw - lp)

		rng = (rng * 1664525 + 1013904223) & 0x7FFFFFFF
		var nz: float = float(rng) * inv_rng - 1.0
		lp_n += 0.12 * (nz - lp_n)

		var s: float = (lp * 0.78 + sin(p * TAU) * 0.35 + lp_n * 0.42) * flutter
		var w: float = 0.68
		if i < atk:
			w *= float(i) / float(atk)
		elif i > n - rel:
			w *= float(n - i) / float(rel)

		buf.encode_s16(i * 2, clampi(int(s * w * 31128.0), -31128, 31128))

	return Synth.to_wav(buf)


static func _build_chomp() -> AudioStreamWAV:
	var sr: int = Synth.SAMPLE_RATE
	var inv_sr: float = Synth.INV_SR
	var inv_rng: float = Synth.INV_RNG_HALF
	var n: int = int(0.135 * sr)
	var buf: PackedByteArray = Synth.alloc_pcm(n)

	var split: int = int(0.052 * sr)
	var rng: int = 314159
	var p: float = 0.0
	var freq: float = 340.0
	var env: float = 1.0
	var env_mul: float = exp(-48.0 * inv_sr)
	var lp1: float = 0.0
	var lp2: float = 0.0

	for i: int in range(n):
		var local_i: int = i if i < split else (i - split)
		if i == split:
			env = 1.0
			freq = 280.0
			p = 0.0

		freq *= 0.9985
		p += freq * inv_sr
		if p >= 1.0:
			p -= 1.0

		rng = (rng * 1664525 + 1013904223) & 0x7FFFFFFF
		var nz: float = float(rng) * inv_rng - 1.0
		lp1 += 0.55 * (nz - lp1)
		lp2 += 0.14 * (lp1 - lp2)
		var crunch: float = (lp1 - lp2) * 1.9

		var bite: float = (1.0 - 4.0 * absf(p - 0.5)) * 0.55 + crunch * 0.65
		var w: float = env * 0.78
		if local_i < 16:
			w *= float(local_i) / 16.0
		elif i > n - 64:
			w *= float(n - i) / 64.0

		buf.encode_s16(i * 2, clampi(int(bite * w * 31128.0), -31128, 31128))
		env *= env_mul

	return Synth.to_wav(buf)


static func _build_boom(big: bool) -> AudioStreamWAV:
	var sr: int = Synth.SAMPLE_RATE
	var inv_sr: float = Synth.INV_SR
	var inv_rng: float = Synth.INV_RNG_HALF
	var dur: float = 0.46 if big else 0.27
	var n: int = int(dur * sr)
	var buf: PackedByteArray = Synth.alloc_pcm(n)

	var rng: int = 882211 if big else 551122
	var p_sub: float = 0.0
	var f_sub: float = 132.0 if big else 160.0
	var f_end: float = 28.0 if big else 40.0
	var f_mul: float = pow(f_end / f_sub, 1.0 / float(n))

	var env_sub: float = 1.0
	var sub_mul: float = exp((-5.5 if big else -10.5) * inv_sr)
	var env_nz: float = 1.0
	var nz_mul: float = exp((-4.8 if big else -9.0) * inv_sr)
	var lp_n: float = 0.0
	var lp_alpha: float = 0.14 if big else 0.22
	var fade_out: int = 240 if big else 140

	for i: int in range(n):
		p_sub += f_sub * inv_sr
		if p_sub >= 1.0:
			p_sub -= 1.0
		f_sub *= f_mul

		rng = (rng * 1664525 + 1013904223) & 0x7FFFFFFF
		var nz: float = float(rng) * inv_rng - 1.0
		lp_n += lp_alpha * (nz - lp_n)

		var punch: float = sin(p_sub * TAU) * env_sub * (0.82 if big else 0.72)
		var crack: float = nz * (0.45 if i < 260 else 0.0)
		var roar: float = lp_n * env_nz * (1.75 if big else 1.45)
		var s: float = punch + roar + crack

		var w: float = 0.84 if big else 0.78
		if i < 20:
			w *= float(i) / 20.0
		elif i > n - fade_out:
			w *= float(n - i) / float(fade_out)

		buf.encode_s16(i * 2, clampi(int(s * w * 31128.0), -31128, 31128))
		env_sub *= sub_mul
		env_nz *= nz_mul

	return Synth.to_wav(buf)


static func _build_splash() -> AudioStreamWAV:
	var sr: int = Synth.SAMPLE_RATE
	var inv_sr: float = Synth.INV_SR
	var inv_rng: float = Synth.INV_RNG_HALF
	var n: int = int(0.24 * sr)
	var buf: PackedByteArray = Synth.alloc_pcm(n)

	var rng: int = 246810
	var lp1: float = 0.0
	var lp2: float = 0.0
	var env_n: float = 1.0
	var env_mul: float = exp(-10.5 * inv_sr)

	var pb: float = 0.0
	var fb: float = 420.0
	var b1_start: int = int(0.03 * sr)
	var b2_start: int = int(0.095 * sr)
	var b3_start: int = int(0.155 * sr)
	var b_len: int = int(0.045 * sr)

	for i: int in range(n):
		rng = (rng * 1664525 + 1013904223) & 0x7FFFFFFF
		var nz: float = float(rng) * inv_rng - 1.0
		var sweep: float = 0.58 - 0.32 * (float(i) / float(n))
		lp1 += sweep * (nz - lp1)
		lp2 += 0.09 * (lp1 - lp2)
		var water: float = (lp1 - lp2) * env_n * 1.25

		var bubble: float = 0.0
		var bi: int = -1
		if i >= b1_start and i < b1_start + b_len:
			bi = i - b1_start
			fb = 380.0 + float(bi) * 0.45
		elif i >= b2_start and i < b2_start + b_len:
			bi = i - b2_start
			fb = 520.0 + float(bi) * 0.52
		elif i >= b3_start and i < b3_start + b_len:
			bi = i - b3_start
			fb = 640.0 + float(bi) * 0.55

		if bi >= 0:
			pb += fb * inv_sr
			if pb >= 1.0:
				pb -= 1.0
			var bw: float = sin(float(bi) / float(b_len) * PI)
			bubble = sin(pb * TAU) * bw * 0.36

		var s: float = water + bubble
		var w: float = 0.72
		if i < 36:
			w *= float(i) / 36.0
		elif i > n - 140:
			w *= float(n - i) / 140.0

		buf.encode_s16(i * 2, clampi(int(s * w * 31128.0), -31128, 31128))
		env_n *= env_mul

	return Synth.to_wav(buf)


static func _build_bell() -> AudioStreamWAV:
	var sr: int = Synth.SAMPLE_RATE
	var inv_sr: float = Synth.INV_SR
	var n: int = int(0.35 * sr)
	var buf: PackedByteArray = Synth.alloc_pcm(n)

	var p1: float = 0.0
	var p2: float = 0.0
	var p3: float = 0.0
	var p4: float = 0.0
	var dp1: float = 1046.50 * inv_sr
	var dp2: float = 2093.00 * inv_sr
	var dp3: float = 2888.34 * inv_sr
	var dp4: float = 4259.25 * inv_sr

	var e1: float = 1.0
	var e2: float = 1.0
	var e3: float = 1.0
	var m1: float = exp(-7.2 * inv_sr)
	var m2: float = exp(-12.5 * inv_sr)
	var m3: float = exp(-22.0 * inv_sr)
	var fade_out: int = 180

	for i: int in range(n):
		p1 += dp1
		if p1 >= 1.0:
			p1 -= 1.0
		p2 += dp2
		if p2 >= 1.0:
			p2 -= 1.0
		p3 += dp3
		if p3 >= 1.0:
			p3 -= 1.0
		p4 += dp4
		if p4 >= 1.0:
			p4 -= 1.0

		var s: float = (
			sin(p1 * TAU) * 0.52 * e1
			+ sin(p2 * TAU) * 0.28 * e2
			+ sin(p3 * TAU) * 0.16 * e3
			+ sin(p4 * TAU) * 0.08 * e3
		)
		var w: float = 0.78
		if i < 18:
			w *= float(i) / 18.0
		elif i > n - fade_out:
			w *= float(n - i) / float(fade_out)

		buf.encode_s16(i * 2, clampi(int(s * w * 31128.0), -31128, 31128))
		e1 *= m1
		e2 *= m2
		e3 *= m3

	return Synth.to_wav(buf)


static func _build_bonk() -> AudioStreamWAV:
	var sr: int = Synth.SAMPLE_RATE
	var inv_sr: float = Synth.INV_SR
	var n: int = int(0.145 * sr)
	var buf: PackedByteArray = Synth.alloc_pcm(n)

	var p1: float = 0.0
	var p2: float = 0.0
	var env: float = 1.0
	var env_mul: float = exp(-20.0 * inv_sr)
	var mid: int = int(0.042 * sr)

	for i: int in range(n):
		# Hollow coconut dip-and-rebound pitch contour
		var f: float = 415.0
		if i < mid:
			var u: float = float(i) / float(mid)
			f = lerpf(560.0, 295.0, u)
		else:
			var u2: float = float(i - mid) / float(n - mid)
			f = lerpf(295.0, 415.0, minf(1.0, u2 * 1.4))

		p1 += f * inv_sr
		if p1 >= 1.0:
			p1 -= 1.0
		p2 += f * 2.42 * inv_sr
		if p2 >= 1.0:
			p2 -= 1.0

		var body: float = (1.0 - 4.0 * absf(p1 - 0.5)) * 0.70 + sin(p1 * TAU) * 0.22
		var hollow: float = sin(p2 * TAU) * 0.24 * (1.0 if i < mid else 0.35)
		var s: float = (body + hollow) * env * 0.76

		if i < 18:
			s *= float(i) / 18.0
		elif i > n - 80:
			s *= float(n - i) / 80.0

		buf.encode_s16(i * 2, clampi(int(s * 31128.0), -31128, 31128))
		env *= env_mul

	return Synth.to_wav(buf)


static func _build_sizzle() -> AudioStreamWAV:
	var sr: int = Synth.SAMPLE_RATE
	var inv_rng: float = Synth.INV_RNG_HALF
	var n: int = int(0.26 * sr)
	var buf: PackedByteArray = Synth.alloc_pcm(n)

	var rng: int = 604219
	var lp: float = 0.0
	var atk: int = int(0.025 * sr)
	var rel: int = int(0.070 * sr)

	for i: int in range(n):
		rng = (rng * 1664525 + 1013904223) & 0x7FFFFFFF
		var nz: float = float(rng) * inv_rng - 1.0
		lp += 0.28 * (nz - lp)
		var hp: float = nz - lp

		var crackle: float = 0.0
		if (rng & 0xFF) == 17:
			crackle = (1.0 if (rng & 0x100) != 0 else -1.0) * 0.55

		var s: float = hp * 0.48 + crackle
		var w: float = 0.76
		if i < atk:
			w *= float(i) / float(atk)
		elif i > n - rel:
			w *= float(n - i) / float(rel)

		buf.encode_s16(i * 2, clampi(int(s * w * 31128.0), -31128, 31128))

	return Synth.to_wav(buf)


static func _build_sneeze() -> AudioStreamWAV:
	var sr: int = Synth.SAMPLE_RATE
	var inv_sr: float = Synth.INV_SR
	var inv_rng: float = Synth.INV_RNG_HALF
	var n: int = int(0.22 * sr)
	var buf: PackedByteArray = Synth.alloc_pcm(n)

	var split: int = int(0.068 * sr)
	var rng: int = 991133
	var p: float = 0.0
	var lp1: float = 0.0
	var lp2: float = 0.0
	var env_choo: float = 1.0
	var choo_mul: float = exp(-18.0 * inv_sr)

	for i: int in range(n):
		rng = (rng * 1664525 + 1013904223) & 0x7FFFFFFF
		var nz: float = float(rng) * inv_rng - 1.0

		var s: float = 0.0
		if i < split:
			var u: float = float(i) / float(split)
			var f_in: float = lerpf(480.0, 760.0, u)
			p += f_in * inv_sr
			if p >= 1.0:
				p -= 1.0
			var env_in: float = sin(u * PI)
			s = (sin(p * TAU) * 0.35 + nz * 0.14) * env_in * 0.58
		else:
			var ci: int = i - split
			var u2: float = float(ci) / float(n - split)
			var f_out: float = lerpf(920.0, 320.0, u2)
			p += f_out * inv_sr
			if p >= 1.0:
				p -= 1.0
			lp1 += 0.62 * (nz - lp1)
			lp2 += 0.18 * (lp1 - lp2)
			var air: float = (lp1 - lp2) * 1.7
			s = (air * 0.68 + sin(p * TAU) * 0.42) * env_choo * 0.78
			if ci < 20:
				s *= float(ci) / 20.0
			elif i > n - 96:
				s *= float(n - i) / 96.0
			env_choo *= choo_mul

		buf.encode_s16(i * 2, clampi(int(s * 31128.0), -31128, 31128))

	return Synth.to_wav(buf)


static func _build_win() -> AudioStreamWAV:
	var sr: int = Synth.SAMPLE_RATE
	var inv_sr: float = Synth.INV_SR
	var notes: PackedFloat32Array = PackedFloat32Array([523.25, 659.25, 783.99, 1046.50])
	var note_dur: float = 0.068
	var note_len: int = int(note_dur * sr)
	var chord_len: int = int(0.25 * sr)
	var total: int = notes.size() * note_len + chord_len
	var buf: PackedByteArray = Synth.alloc_pcm(total)

	var cursor: int = 0
	var lp: float = 0.0
	for k: int in range(notes.size()):
		var f: float = notes[k]
		var dp: float = f * inv_sr
		var p: float = 0.0
		var env: float = 1.0
		var em: float = exp(-12.0 * inv_sr)
		for i: int in range(note_len):
			p += dp
			if p >= 1.0:
				p -= 1.0
			var sq: float = 1.0 if p < 0.30 else -1.0
			lp += 0.38 * (sq - lp)
			var s: float = (lp * 0.60 + sin(p * TAU) * 0.40) * env * 0.56
			if i < 24:
				s *= float(i) / 24.0
			elif i > note_len - 40:
				s *= float(note_len - i) / 40.0
			buf.encode_s16((cursor + i) * 2, clampi(int(s * 31128.0), -31128, 31128))
			env *= em
		cursor += note_len

	# Radiant finale chord: C5 + E5 + G5 + C6
	var p1: float = 0.0
	var p2: float = 0.0
	var p3: float = 0.0
	var p4: float = 0.0
	var dp1: float = 523.25 * inv_sr
	var dp2: float = 659.25 * inv_sr
	var dp3: float = 783.99 * inv_sr
	var dp4: float = 1046.50 * inv_sr
	var env_c: float = 1.0
	var em_c: float = exp(-4.8 * inv_sr)
	var lp_c: float = 0.0
	var fade_out: int = 240

	for i: int in range(chord_len):
		p1 += dp1
		if p1 >= 1.0:
			p1 -= 1.0
		p2 += dp2
		if p2 >= 1.0:
			p2 -= 1.0
		p3 += dp3
		if p3 >= 1.0:
			p3 -= 1.0
		p4 += dp4
		if p4 >= 1.0:
			p4 -= 1.0

		var sq_sum: float = (
			(1.0 if p1 < 0.32 else -1.0) * 0.30
			+ (1.0 if p2 < 0.32 else -1.0) * 0.24
			+ (1.0 if p3 < 0.32 else -1.0) * 0.24
			+ (1.0 if p4 < 0.32 else -1.0) * 0.22
		)
		lp_c += 0.32 * (sq_sum - lp_c)
		var sparkle: float = sin(p4 * TAU) * 0.28 + sin(p3 * TAU) * 0.16
		var s: float = (lp_c * 0.72 + sparkle) * env_c * 0.68
		if i < 36:
			s *= float(i) / 36.0
		elif i > chord_len - fade_out:
			s *= float(chord_len - i) / float(fade_out)
		buf.encode_s16((cursor + i) * 2, clampi(int(s * 31128.0), -31128, 31128))
		env_c *= em_c

	return Synth.to_wav(buf)


# === SIGNATURE 2P CO-OP SFX BUILDERS ===

static func _build_relay_combo() -> AudioStreamWAV:
	var sr: int = Synth.SAMPLE_RATE
	var inv_sr: float = Synth.INV_SR
	var freqs: PackedFloat32Array = PackedFloat32Array([523.25, 659.25, 783.99, 1046.50, 1318.51])
	var durs: PackedFloat32Array = PackedFloat32Array([0.052, 0.052, 0.052, 0.058, 0.135])
	var total: int = 0
	var lens: PackedInt32Array = PackedInt32Array()
	lens.resize(freqs.size())
	for k: int in range(freqs.size()):
		lens[k] = int(durs[k] * sr)
		total += lens[k]

	var buf: PackedByteArray = Synth.alloc_pcm(total)

	var cursor: int = 0
	var lp: float = 0.0
	for k: int in range(freqs.size()):
		var f: float = freqs[k]
		var ns: int = lens[k]
		var is_last: bool = (k == freqs.size() - 1)
		var p1: float = 0.0
		var p2: float = 0.0
		var p3: float = 0.0
		var dp1: float = f * inv_sr
		var dp2: float = dp1 * 2.0
		var dp3: float = dp1 * 3.0
		var env: float = 1.0
		var em: float = exp((-10.0 if is_last else -18.0) * inv_sr)
		var env_hi: float = 1.0
		var em_hi: float = exp(-28.0 * inv_sr)
		var rel: int = 120 if is_last else 36

		for i: int in range(ns):
			p1 += dp1
			if p1 >= 1.0:
				p1 -= 1.0
			p2 += dp2
			if p2 >= 1.0:
				p2 -= 1.0
			p3 += dp3
			if p3 >= 1.0:
				p3 -= 1.0

			var sq: float = 1.0 if p1 < 0.25 else -1.0
			lp += 0.44 * (sq - lp)
			var chime: float = sin(p1 * TAU) * 0.42 + sin(p2 * TAU) * 0.30 + sin(p3 * TAU) * 0.14 * env_hi
			var s: float = (lp * 0.46 + chime) * env * 0.64

			if i < 20:
				s *= float(i) / 20.0
			elif i > ns - rel:
				s *= float(ns - i) / float(rel)

			buf.encode_s16((cursor + i) * 2, clampi(int(s * 31128.0), -31128, 31128))
			env *= em
			env_hi *= em_hi
		cursor += ns

	return Synth.to_wav(buf)


static func _build_heavy_link() -> AudioStreamWAV:
	var sr: int = Synth.SAMPLE_RATE
	var inv_sr: float = Synth.INV_SR
	var n: int = int(0.36 * sr)
	var buf: PackedByteArray = Synth.alloc_pcm(n)

	var p_sub: float = 0.0
	var f_sub: float = 130.81
	var p1: float = 0.0
	var p2: float = 0.0
	var p3: float = 0.0
	var p4: float = 0.0
	var dp1: float = 261.63 * inv_sr
	var dp2: float = 392.00 * inv_sr
	var dp3: float = 523.25 * inv_sr
	var dp4: float = 659.25 * inv_sr

	var env: float = 1.0
	var em: float = exp(-4.8 * inv_sr)
	var env_sub: float = 1.0
	var em_sub: float = exp(-14.0 * inv_sr)
	var lp: float = 0.0
	var atk: int = int(0.018 * sr)
	var fade_out: int = 240

	for i: int in range(n):
		p_sub += f_sub * inv_sr
		if p_sub >= 1.0:
			p_sub -= 1.0
		p1 += dp1
		if p1 >= 1.0:
			p1 -= 1.0
		p2 += dp2
		if p2 >= 1.0:
			p2 -= 1.0
		p3 += dp3
		if p3 >= 1.0:
			p3 -= 1.0
		p4 += dp4
		if p4 >= 1.0:
			p4 -= 1.0

		var raw: float = (
			(2.0 * p1 - 1.0) * 0.30
			+ (2.0 * p2 - 1.0) * 0.28
			+ (1.0 if p3 < 0.35 else -1.0) * 0.24
			+ (1.0 - 4.0 * absf(p4 - 0.5)) * 0.24
		)
		var cutoff: float = 0.16 + 0.24 * minf(1.0, float(i) * inv_sr * 12.0)
		lp += cutoff * (raw - lp)

		var warm_body: float = sin(p1 * TAU) * 0.30 + sin(p2 * TAU) * 0.22 + sin(p3 * TAU) * 0.18
		var sub_hit: float = sin(p_sub * TAU) * 0.42 * env_sub
		var s: float = (lp * 0.72 + warm_body * 0.55) * env + sub_hit

		var w: float = 0.78
		if i < atk:
			w *= float(i) / float(atk)
		elif i > n - fade_out:
			w *= float(n - i) / float(fade_out)

		buf.encode_s16(i * 2, clampi(int(s * w * 31128.0), -31128, 31128))
		env *= em
		env_sub *= em_sub

	return Synth.to_wav(buf)


static func _build_coop_bell_sync() -> AudioStreamWAV:
	var sr: int = Synth.SAMPLE_RATE
	var inv_sr: float = Synth.INV_SR
	var inv_rng: float = Synth.INV_RNG_HALF
	var n: int = int(0.48 * sr)
	var buf: PackedByteArray = Synth.alloc_pcm(n)

	var p_gong: float = 0.0
	var p_b1: float = 0.0
	var p_b2: float = 0.0
	var p_b3: float = 0.0
	var p_sh1: float = 0.0
	var p_sh2: float = 0.0

	var dp_gong: float = 220.0 * inv_sr
	var dp_b1: float = 880.0 * inv_sr
	var dp_b2: float = 1108.73 * inv_sr
	var dp_b3: float = 1318.51 * inv_sr
	var dp_sh1: float = 2637.02 * inv_sr
	var dp_sh2: float = 3520.00 * inv_sr

	var e_gong: float = 1.0
	var m_gong: float = exp(-4.2 * inv_sr)
	var e_bell: float = 1.0
	var m_bell: float = exp(-5.6 * inv_sr)
	var e_shim: float = 1.0
	var m_shim: float = exp(-9.5 * inv_sr)

	var rng: int = 515020
	var lp_s: float = 0.0
	var fade_out: int = 320

	for i: int in range(n):
		p_gong += dp_gong
		if p_gong >= 1.0:
			p_gong -= 1.0
		p_b1 += dp_b1
		if p_b1 >= 1.0:
			p_b1 -= 1.0
		p_b2 += dp_b2
		if p_b2 >= 1.0:
			p_b2 -= 1.0
		p_b3 += dp_b3
		if p_b3 >= 1.0:
			p_b3 -= 1.0
		p_sh1 += dp_sh1
		if p_sh1 >= 1.0:
			p_sh1 -= 1.0
		p_sh2 += dp_sh2
		if p_sh2 >= 1.0:
			p_sh2 -= 1.0

		rng = (rng * 1664525 + 1013904223) & 0x7FFFFFFF
		var nz: float = float(rng) * inv_rng - 1.0
		lp_s += 0.22 * (nz - lp_s)
		var hi_nz: float = (nz - lp_s) * 0.26 * e_shim

		var shim_pulse: float = 0.65 + 0.35 * sin(float(i) * inv_sr * TAU * 16.0)

		var gong: float = (sin(p_gong * TAU) * 0.44 + sin(p_gong * 2.0 * TAU) * 0.22) * e_gong
		var twin_bells: float = (
			sin(p_b1 * TAU) * 0.32
			+ sin(p_b2 * TAU) * 0.26
			+ sin(p_b3 * TAU) * 0.24
		) * e_bell
		var crystal: float = (sin(p_sh1 * TAU) * 0.16 + sin(p_sh2 * TAU) * 0.12) * shim_pulse * e_shim + hi_nz

		var s: float = gong + twin_bells + crystal
		var w: float = 0.78
		if i < 24:
			w *= float(i) / 24.0
		elif i > n - fade_out:
			w *= float(n - i) / float(fade_out)

		buf.encode_s16(i * 2, clampi(int(s * w * 31128.0), -31128, 31128))
		e_gong *= m_gong
		e_bell *= m_bell
		e_shim *= m_shim

	return Synth.to_wav(buf)


static func _build_dual_ultimate() -> AudioStreamWAV:
	var sr: int = Synth.SAMPLE_RATE
	var inv_sr: float = Synth.INV_SR
	var pickup: PackedFloat32Array = PackedFloat32Array([392.00, 523.25, 659.25, 783.99])
	var step_len: int = int(0.052 * sr)
	var chord_len: int = int(0.312 * sr)
	var total: int = pickup.size() * step_len + chord_len
	var buf: PackedByteArray = Synth.alloc_pcm(total)

	var cursor: int = 0
	var lp: float = 0.0
	for k: int in range(pickup.size()):
		var f: float = pickup[k]
		var dp: float = f * inv_sr
		var dp2: float = dp * 2.0
		var p: float = 0.0
		var p2: float = 0.0
		var env: float = 1.0
		var em: float = exp(-10.0 * inv_sr)
		for i: int in range(step_len):
			p += dp
			if p >= 1.0:
				p -= 1.0
			p2 += dp2
			if p2 >= 1.0:
				p2 -= 1.0
			var brass: float = (1.0 if p < 0.28 else -1.0) * 0.65 + (2.0 * p - 1.0) * 0.35
			lp += 0.34 * (brass - lp)
			var s: float = (lp * 0.70 + sin(p2 * TAU) * 0.22) * env * 0.64
			if i < 20:
				s *= float(i) / 20.0
			elif i > step_len - 28:
				s *= float(step_len - i) / 28.0
			buf.encode_s16((cursor + i) * 2, clampi(int(s * 31128.0), -31128, 31128))
			env *= em
		cursor += step_len

	# Heroic soaring chord: C4 + G4 + C5 + E5 + G5 + D6 (+ sub C3 impact)
	var p_sub: float = 0.0
	var p1: float = 0.0
	var p2: float = 0.0
	var p3: float = 0.0
	var p4: float = 0.0
	var p5: float = 0.0
	var dp_sub: float = 130.81 * inv_sr
	var dp1: float = 261.63 * inv_sr
	var dp2: float = 392.00 * inv_sr
	var dp3: float = 523.25 * inv_sr
	var dp4: float = 659.25 * inv_sr
	var dp5: float = 1174.66 * inv_sr

	var env_c: float = 1.0
	var em_c: float = exp(-4.2 * inv_sr)
	var env_sub: float = 1.0
	var em_sub: float = exp(-11.0 * inv_sr)
	var lp_c: float = 0.0
	var fade_out: int = 280

	for i: int in range(chord_len):
		p_sub += dp_sub
		if p_sub >= 1.0:
			p_sub -= 1.0
		p1 += dp1
		if p1 >= 1.0:
			p1 -= 1.0
		p2 += dp2
		if p2 >= 1.0:
			p2 -= 1.0
		p3 += dp3
		if p3 >= 1.0:
			p3 -= 1.0
		p4 += dp4
		if p4 >= 1.0:
			p4 -= 1.0
		p5 += dp5
		if p5 >= 1.0:
			p5 -= 1.0

		var brass_stack: float = (
			(2.0 * p1 - 1.0) * 0.24
			+ (2.0 * p2 - 1.0) * 0.22
			+ (1.0 if p3 < 0.30 else -1.0) * 0.24
			+ (1.0 if p4 < 0.30 else -1.0) * 0.20
		)
		var lp_a: float = 0.22 + 0.22 * minf(1.0, float(i) * inv_sr * 10.0)
		lp_c += lp_a * (brass_stack - lp_c)

		var gleam: float = sin(p3 * TAU) * 0.20 + sin(p5 * TAU) * 0.22
		var sub: float = sin(p_sub * TAU) * 0.36 * env_sub
		var s: float = (lp_c * 0.78 + gleam) * env_c + sub

		var w: float = 0.78
		if i < 28:
			w *= float(i) / 28.0
		elif i > chord_len - fade_out:
			w *= float(chord_len - i) / float(fade_out)

		buf.encode_s16((cursor + i) * 2, clampi(int(s * w * 31128.0), -31128, 31128))
		env_c *= em_c
		env_sub *= em_sub

	return Synth.to_wav(buf)
