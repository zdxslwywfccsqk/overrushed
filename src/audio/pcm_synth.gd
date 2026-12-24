class_name PcmSynth
extends RefCounted
## Pure static 16-bit mono PCM waveform synthesis utilities for procedural SFX.
## Generates zero-dependency `AudioStreamWAV` buffers at 22,050 Hz using fast
## oscillators, exponential envelopes, one-pole low-pass filters, and arpeggios.

const SAMPLE_RATE: int = 22050
const INV_SR: float = 1.0 / 22050.0
const INV_RNG_HALF: float = 2.0 / 2147483647.0
const PCM_PEAK: float = 31128.0
const PCM_MAX: int = 31128

const WAVE_SINE: int = 0
const WAVE_TRI: int = 1
const WAVE_PULSE: int = 2
const WAVE_BELL_PULSE: int = 3


# === PCM BUFFER & WAV CONVERSION ===

static func to_wav(data: PackedByteArray) -> AudioStreamWAV:
	var wav: AudioStreamWAV = AudioStreamWAV.new()
	wav.format = AudioStreamWAV.FORMAT_16_BITS
	wav.mix_rate = SAMPLE_RATE
	wav.stereo = false
	wav.data = data
	return wav


static func alloc_pcm(sample_count: int) -> PackedByteArray:
	var buf: PackedByteArray = PackedByteArray()
	buf.resize(maxi(1, sample_count) * 2)
	return buf


static func encode_sample(buf: PackedByteArray, index: int, value: float) -> void:
	buf.encode_s16(index * 2, clampi(int(value * PCM_PEAK), -PCM_MAX, PCM_MAX))


# === OSCILLATORS, ENVELOPES & FILTERS ===

static func osc_sine(phase: float) -> float:
	return sin(phase * TAU)


static func osc_tri(phase: float) -> float:
	return 1.0 - 4.0 * absf(phase - 0.5)


static func osc_saw(phase: float) -> float:
	return 2.0 * phase - 1.0


static func osc_pulse(phase: float, duty: float = 0.5) -> float:
	return 1.0 if phase < duty else -1.0


static func decay_mul(decay_rate: float) -> float:
	return exp(-decay_rate * INV_SR)


static func fade_window(i: int, length: int, fade_in: int, fade_out: int) -> float:
	if fade_in > 0 and i < fade_in:
		return float(i) / float(fade_in)
	if fade_out > 0 and i > length - fade_out:
		return float(length - i) / float(fade_out)
	return 1.0


static func lp_step(prev: float, input: float, alpha: float) -> float:
	return prev + alpha * (input - prev)


# === REUSABLE CHIRP & ARPEGGIO SYNTHESIZERS ===

static func synth_chirp(
	f0: float,
	f1: float,
	dur: float,
	wave: int,
	decay: float,
	gain: float,
	noise_mix: float = 0.0,
	lp_alpha: float = 0.35
) -> AudioStreamWAV:
	var n: int = maxi(1, int(dur * SAMPLE_RATE))
	var buf: PackedByteArray = alloc_pcm(n)

	var freq: float = f0
	var freq_mul: float = pow(maxf(1.0, f1) / maxf(1.0, f0), 1.0 / float(n))
	var env: float = 1.0
	var env_mul: float = exp(-decay * INV_SR)
	var p: float = 0.0
	var lp_n: float = 0.0
	var rng: int = 135791 + int(f0 * 17.0)
	var fade_in: int = maxi(1, mini(36, n >> 2))
	var fade_out: int = maxi(1, mini(64, n >> 2))

	for i: int in range(n):
		p += freq * INV_SR
		if p >= 1.0:
			p -= 1.0
		freq *= freq_mul

		var osc: float = 0.0
		if wave == WAVE_SINE:
			osc = sin(p * TAU)
		elif wave == WAVE_TRI:
			osc = 1.0 - 4.0 * absf(p - 0.5)
		else:
			osc = 1.0 if p < 0.35 else -1.0

		var s: float = osc
		if noise_mix > 0.0:
			rng = (rng * 1664525 + 1013904223) & 0x7FFFFFFF
			var nz: float = float(rng) * INV_RNG_HALF - 1.0
			lp_n += lp_alpha * (nz - lp_n)
			s = osc * (1.0 - noise_mix) + lp_n * noise_mix * 1.4

		var w: float = env * gain
		if i < fade_in:
			w *= float(i) / float(fade_in)
		elif i > n - fade_out:
			w *= float(n - i) / float(fade_out)

		buf.encode_s16(i * 2, clampi(int(s * w * PCM_PEAK), -PCM_MAX, PCM_MAX))
		env *= env_mul

	return to_wav(buf)


static func synth_notes(
	freqs: PackedFloat32Array,
	durs: PackedFloat32Array,
	wave: int,
	duty: float,
	shimmer: float,
	gain: float,
	lp_alpha: float
) -> AudioStreamWAV:
	var count: int = mini(freqs.size(), durs.size())
	var total_samples: int = 0
	var note_samples: PackedInt32Array = PackedInt32Array()
	note_samples.resize(count)
	for k: int in range(count):
		var ns: int = maxi(1, int(durs[k] * SAMPLE_RATE))
		note_samples[k] = ns
		total_samples += ns

	var buf: PackedByteArray = alloc_pcm(total_samples)

	var cursor: int = 0
	var lp: float = 0.0
	for k: int in range(count):
		var f: float = freqs[k]
		var ns: int = note_samples[k]
		var is_last: bool = (k == count - 1)
		var decay_rate: float = (10.5 if is_last else 16.0) / maxf(0.05, durs[k] * 4.0)
		var env: float = 1.0
		var env_mul: float = exp(-decay_rate * INV_SR)
		var p: float = 0.0
		var p2: float = 0.0
		var dp: float = f * INV_SR
		var dp2: float = dp * 2.0
		var atk: int = maxi(1, mini(36, ns >> 2))
		var rel: int = maxi(1, mini(72, ns >> 2))

		for i: int in range(ns):
			p += dp
			if p >= 1.0:
				p -= 1.0
			p2 += dp2
			if p2 >= 1.0:
				p2 -= 1.0

			var raw: float = 0.0
			if wave == WAVE_SINE:
				raw = sin(p * TAU) + shimmer * 0.45 * sin(p2 * TAU)
			elif wave == WAVE_TRI:
				raw = (1.0 - 4.0 * absf(p - 0.5)) + shimmer * 0.35 * sin(p2 * TAU)
			elif wave == WAVE_PULSE:
				var sq: float = 1.0 if p < duty else -1.0
				lp += lp_alpha * (sq - lp)
				raw = lp + shimmer * 0.25 * sin(p2 * TAU)
			else:
				var sq2: float = 1.0 if p < duty else -1.0
				lp += lp_alpha * (sq2 - lp)
				raw = lp * 0.62 + sin(p * TAU) * 0.38 + shimmer * 0.35 * sin(p2 * TAU)

			var w: float = env * gain
			if i < atk:
				w *= float(i) / float(atk)
			elif i > ns - rel:
				w *= float(ns - i) / float(rel)

			buf.encode_s16((cursor + i) * 2, clampi(int(raw * w * PCM_PEAK), -PCM_MAX, PCM_MAX))
			env *= env_mul
		cursor += ns

	return to_wav(buf)
