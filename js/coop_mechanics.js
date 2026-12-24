/* ============================================================================
 * OverRushed v1.0 — Mandatory 2P Dynamic Co-op Mechanics & Nintendo Audio Engine
 * Classic <script> module exporting window.OverRushedCoop (NO ES modules)
 *
 * Expected `fx` callback contract (all optional, gracefully no-oped if omitted):
 *   - fx.addFloater(x, z, text, color)
 *   - fx.addParticles(x, z, color, count)
 *   - fx.applyDamage(enemy, dmg, opts)   // opts: { isComboAmmo, isHeroSkill, armorBypass, isTrueDamage, source }
 *   - fx.dist(a, b)                      // optional distance helper
 *   - fx.addGold(amount)                 // optional gold award hook (falls back to state.gold += amount)
 *   - fx.spawnGroundItem(kind, x, z)     // optional bonus ground item spawner
 *   - fx.healDragon(amount)              // optional baby dragon heal hook
 * ============================================================================ */

window.OverRushedCoop = (() => {
  "use strict";

  /* --------------------------------------------------------------------------
   * 1. Nintendo-Style Cartoon WebAudio Sound Engine (`Sound`)
   * -------------------------------------------------------------------------- */
  const Sound = (() => {
    let ctx = null;
    let masterGain = null;
    let noiseBuf = null;
    let muted = false;

    function getCtx() {
      if (muted) return null;
      if (typeof window === "undefined") return null;
      const AC = window.AudioContext || window.webkitAudioContext;
      if (!AC) return null;
      try {
        if (!ctx) {
          ctx = new AC();
          const comp = ctx.createDynamicsCompressor();
          comp.threshold.value = -14;
          comp.knee.value = 18;
          comp.ratio.value = 6;
          comp.attack.value = 0.004;
          comp.release.value = 0.14;

          masterGain = ctx.createGain();
          masterGain.gain.value = 0.42;
          masterGain.connect(comp);
          comp.connect(ctx.destination);
        }
        if (ctx.state === "suspended") {
          ctx.resume().catch(() => {});
        }
        return ctx;
      } catch (_err) {
        return null;
      }
    }

    function getNoiseBuffer(ac) {
      if (noiseBuf && noiseBuf.sampleRate === ac.sampleRate) return noiseBuf;
      const len = Math.floor(ac.sampleRate * 1.2);
      const buf = ac.createBuffer(1, len, ac.sampleRate);
      const data = buf.getChannelData(0);
      for (let i = 0; i < len; i++) {
        data[i] = Math.random() * 2 - 1;
      }
      noiseBuf = buf;
      return buf;
    }

    // Play a pitched oscillator note with optional glide & gentle envelope
    function tone(ac, opts) {
      const {
        type = "triangle",
        freq = 440,
        endFreq = null,
        start = 0,
        dur = 0.14,
        vol = 0.25,
        attack = 0.008,
        detune = 0
      } = opts;
      const t0 = ac.currentTime + start;
      const osc = ac.createOscillator();
      const gain = ac.createGain();
      osc.type = type;
      osc.frequency.setValueAtTime(Math.max(20, freq), t0);
      if (endFreq !== null) {
        osc.frequency.exponentialRampToValueAtTime(Math.max(20, endFreq), t0 + dur);
      }
      if (detune) osc.detune.setValueAtTime(detune, t0);

      gain.gain.setValueAtTime(0.0001, t0);
      gain.gain.linearRampToValueAtTime(vol, t0 + Math.min(attack, dur * 0.4));
      gain.gain.exponentialRampToValueAtTime(0.0001, t0 + dur);

      osc.connect(gain);
      gain.connect(masterGain);
      osc.start(t0);
      osc.stop(t0 + dur + 0.02);
    }

    // Play filtered white noise burst
    function noise(ac, opts) {
      const {
        start = 0,
        dur = 0.16,
        vol = 0.2,
        filterType = "bandpass",
        freq = 1200,
        endFreq = null,
        q = 1.2
      } = opts;
      const t0 = ac.currentTime + start;
      const src = ac.createBufferSource();
      src.buffer = getNoiseBuffer(ac);
      const filter = ac.createBiquadFilter();
      filter.type = filterType;
      filter.Q.value = q;
      filter.frequency.setValueAtTime(Math.max(40, freq), t0);
      if (endFreq !== null) {
        filter.frequency.exponentialRampToValueAtTime(Math.max(40, endFreq), t0 + dur);
      }
      const gain = ac.createGain();
      gain.gain.setValueAtTime(0.0001, t0);
      gain.gain.linearRampToValueAtTime(vol, t0 + 0.01);
      gain.gain.exponentialRampToValueAtTime(0.0001, t0 + dur);

      src.connect(filter);
      filter.connect(gain);
      gain.connect(masterGain);
      src.start(t0);
      src.stop(t0 + dur + 0.03);
    }

    // Play an arpeggio sequence
    function arp(ac, freqs, step, dur, type = "triangle", vol = 0.22, startOffset = 0) {
      for (let i = 0; i < freqs.length; i++) {
        tone(ac, {
          type,
          freq: freqs[i],
          start: startOffset + i * step,
          dur,
          vol
        });
      }
    }

    const api = {
      get isMuted() {
        return muted;
      },
      set isMuted(v) {
        muted = !!v;
      },
      toggleMute() {
        muted = !muted;
        if (!muted) api.click();
        return muted;
      },

      // Crisp Nintendo wooden bubble tap
      click() {
        const ac = getCtx();
        if (!ac) return;
        tone(ac, { type: "triangle", freq: 680, endFreq: 980, dur: 0.055, vol: 0.22 });
        tone(ac, { type: "sine", freq: 1120, endFreq: 840, start: 0.015, dur: 0.045, vol: 0.12 });
      },

      // Classic bright 2-note Nintendo coin chime (B5 -> E6)
      coin() {
        const ac = getCtx();
        if (!ac) return;
        tone(ac, { type: "square", freq: 987.77, dur: 0.085, vol: 0.16 });
        tone(ac, { type: "square", freq: 1318.51, start: 0.075, dur: 0.28, vol: 0.18 });
        tone(ac, { type: "triangle", freq: 2637.02, start: 0.075, dur: 0.22, vol: 0.1 });
      },

      // Magical playful turret/critter summon sparkle
      summon() {
        const ac = getCtx();
        if (!ac) return;
        arp(ac, [392, 523.25, 659.25, 783.99, 1046.5], 0.048, 0.22, "triangle", 0.2);
        arp(ac, [783.99, 1046.5, 1318.5], 0.055, 0.2, "sine", 0.12, 0.08);
      },

      // Joyous Nintendo level-up fanfare
      levelup() {
        const ac = getCtx();
        if (!ac) return;
        const notes = [523.25, 659.25, 783.99, 1046.5, 1318.51];
        arp(ac, notes, 0.065, 0.22, "square", 0.13);
        arp(ac, notes, 0.065, 0.28, "triangle", 0.22);
        tone(ac, { type: "sine", freq: 1567.98, start: 0.32, dur: 0.38, vol: 0.18 });
      },

      // Crisp cartoon thunderbolt crack + bass rumble
      thunder() {
        const ac = getCtx();
        if (!ac) return;
        noise(ac, { dur: 0.12, vol: 0.34, filterType: "highpass", freq: 1800, endFreq: 400 });
        noise(ac, { start: 0.04, dur: 0.42, vol: 0.28, filterType: "lowpass", freq: 650, endFreq: 120 });
        tone(ac, { type: "sawtooth", freq: 150, endFreq: 42, dur: 0.34, vol: 0.2 });
      },

      // Snappy cartoon brawler punch
      punch() {
        const ac = getCtx();
        if (!ac) return;
        tone(ac, { type: "triangle", freq: 210, endFreq: 55, dur: 0.11, vol: 0.34 });
        noise(ac, { dur: 0.065, vol: 0.22, filterType: "bandpass", freq: 950, q: 1.4 });
      },

      // Sparkling fairy/wand magic chime
      magic() {
        const ac = getCtx();
        if (!ac) return;
        const notes = [880, 1174.66, 1396.91, 1760];
        arp(ac, notes, 0.042, 0.22, "sine", 0.18);
        tone(ac, { type: "triangle", freq: 660, endFreq: 1320, dur: 0.24, vol: 0.14 });
      },

      // Wooden pocket-watch tick-tock
      clock() {
        const ac = getCtx();
        if (!ac) return;
        tone(ac, { type: "triangle", freq: 1180, endFreq: 860, dur: 0.045, vol: 0.24 });
        tone(ac, { type: "triangle", freq: 920, endFreq: 680, start: 0.12, dur: 0.045, vol: 0.2 });
      },

      // Comical sleepy critter snore
      snore() {
        const ac = getCtx();
        if (!ac) return;
        tone(ac, { type: "sawtooth", freq: 125, endFreq: 92, dur: 0.28, vol: 0.11 });
        tone(ac, { type: "triangle", freq: 145, endFreq: 185, start: 0.32, dur: 0.22, vol: 0.12 });
      },

      // Bouncy Nintendo bubble pop
      pop() {
        const ac = getCtx();
        if (!ac) return;
        tone(ac, { type: "sine", freq: 280, endFreq: 760, dur: 0.085, vol: 0.26 });
      },

      // Cheerful pickup chirp
      pick() {
        const ac = getCtx();
        if (!ac) return;
        tone(ac, { type: "triangle", freq: 523.25, endFreq: 783.99, dur: 0.09, vol: 0.24 });
        tone(ac, { type: "sine", freq: 1046.5, start: 0.04, dur: 0.08, vol: 0.14 });
      },

      // Soft descending set-down thud
      drop() {
        const ac = getCtx();
        if (!ac) return;
        tone(ac, { type: "triangle", freq: 420, endFreq: 190, dur: 0.11, vol: 0.25 });
        tone(ac, { type: "sine", freq: 150, endFreq: 85, dur: 0.09, vol: 0.22 });
      },

      // Breezy upward throw whoosh
      toss() {
        const ac = getCtx();
        if (!ac) return;
        tone(ac, { type: "sine", freq: 340, endFreq: 880, dur: 0.14, vol: 0.2 });
        noise(ac, { dur: 0.13, vol: 0.14, filterType: "bandpass", freq: 700, endFreq: 2100, q: 1.8 });
      },

      // Playful double crunch/chomp when feeding critters
      chomp() {
        const ac = getCtx();
        if (!ac) return;
        tone(ac, { type: "triangle", freq: 340, endFreq: 130, dur: 0.075, vol: 0.24 });
        noise(ac, { dur: 0.055, vol: 0.18, filterType: "bandpass", freq: 1400, q: 1.5 });
        tone(ac, { type: "triangle", freq: 410, endFreq: 150, start: 0.09, dur: 0.08, vol: 0.24 });
        noise(ac, { start: 0.09, dur: 0.06, vol: 0.18, filterType: "bandpass", freq: 1600, q: 1.5 });
      },

      // Cartoon explosion (pass big=true for boss/mega blasts)
      boom(big = false) {
        const ac = getCtx();
        if (!ac) return;
        const dur = big ? 0.52 : 0.28;
        const baseFreq = big ? 135 : 170;
        const endFreq = big ? 28 : 44;
        tone(ac, { type: "triangle", freq: baseFreq, endFreq, dur, vol: big ? 0.42 : 0.3 });
        tone(ac, { type: "sawtooth", freq: baseFreq * 0.7, endFreq: endFreq * 0.9, dur: dur * 0.85, vol: big ? 0.2 : 0.14 });
        noise(ac, { dur, vol: big ? 0.36 : 0.24, filterType: "lowpass", freq: big ? 1100 : 1400, endFreq: 140 });
      },

      // Bubbly water splash for Ice Bucket / River
      splash() {
        const ac = getCtx();
        if (!ac) return;
        noise(ac, { dur: 0.24, vol: 0.22, filterType: "bandpass", freq: 1200, endFreq: 2600, q: 1.1 });
        tone(ac, { type: "sine", freq: 480, endFreq: 960, start: 0.03, dur: 0.08, vol: 0.16 });
        tone(ac, { type: "sine", freq: 620, endFreq: 1240, start: 0.09, dur: 0.09, vol: 0.14 });
      },

      // Bright resonant metallic bell chime
      bell() {
        const ac = getCtx();
        if (!ac) return;
        tone(ac, { type: "sine", freq: 880, dur: 0.55, vol: 0.26 });
        tone(ac, { type: "triangle", freq: 1760, dur: 0.42, vol: 0.14 });
        tone(ac, { type: "sine", freq: 2428, dur: 0.28, vol: 0.08 });
      },

      // Hollow cartoon mallet/coconut bonk
      bonk() {
        const ac = getCtx();
        if (!ac) return;
        tone(ac, { type: "triangle", freq: 390, endFreq: 140, dur: 0.12, vol: 0.32 });
        tone(ac, { type: "sine", freq: 640, endFreq: 280, dur: 0.07, vol: 0.18 });
      },

      // Frying pan highpass crisp sizzle
      sizzle() {
        const ac = getCtx();
        if (!ac) return;
        noise(ac, { dur: 0.28, vol: 0.2, filterType: "highpass", freq: 3200, endFreq: 4800, q: 0.9 });
      },

      // Urgent Nintendo warning beep
      alert() {
        const ac = getCtx();
        if (!ac) return;
        tone(ac, { type: "square", freq: 880, dur: 0.085, vol: 0.15 });
        tone(ac, { type: "square", freq: 1174.66, start: 0.1, dur: 0.09, vol: 0.17 });
        tone(ac, { type: "square", freq: 880, start: 0.21, dur: 0.11, vol: 0.15 });
      },

      // Cute dragon/chili sneeze ("ah-ah-CHOO!")
      sneeze() {
        const ac = getCtx();
        if (!ac) return;
        tone(ac, { type: "triangle", freq: 320, endFreq: 520, dur: 0.09, vol: 0.18 });
        tone(ac, { type: "triangle", freq: 440, endFreq: 760, start: 0.11, dur: 0.09, vol: 0.2 });
        noise(ac, { start: 0.22, dur: 0.22, vol: 0.32, filterType: "bandpass", freq: 2400, endFreq: 680, q: 1.0 });
        tone(ac, { type: "sawtooth", freq: 520, endFreq: 140, start: 0.22, dur: 0.18, vol: 0.16 });
      },

      // Celebratory Nintendo victory fanfare melody
      win() {
        const ac = getCtx();
        if (!ac) return;
        const seq = [
          { f: 392.0, t: 0.0, d: 0.12 },
          { f: 523.25, t: 0.11, d: 0.12 },
          { f: 659.25, t: 0.22, d: 0.12 },
          { f: 783.99, t: 0.33, d: 0.22 },
          { f: 659.25, t: 0.54, d: 0.12 },
          { f: 783.99, t: 0.66, d: 0.14 },
          { f: 1046.5, t: 0.80, d: 0.55 }
        ];
        for (let i = 0; i < seq.length; i++) {
          const n = seq[i];
          tone(ac, { type: "square", freq: n.f, start: n.t, dur: n.d, vol: 0.14 });
          tone(ac, { type: "triangle", freq: n.f * 0.5, start: n.t, dur: n.d, vol: 0.18 });
        }
        tone(ac, { type: "sine", freq: 1318.51, start: 0.80, dur: 0.52, vol: 0.14 });
        tone(ac, { type: "sine", freq: 1567.98, start: 0.80, dur: 0.52, vol: 0.12 });
      },

      /* ---- 4 Brand-New Co-op Signature SFX ---- */

      // 1) Sparkly Nintendo rising arpeggio when P1 throws & P2 catches -> 🌟 Combo Core!
      relayCombo() {
        const ac = getCtx();
        if (!ac) return;
        const notes = [587.33, 739.99, 880.0, 1174.66, 1479.98, 1760.0];
        arp(ac, notes, 0.042, 0.24, "triangle", 0.22);
        arp(ac, [1174.66, 1479.98, 1760.0, 2349.32], 0.048, 0.26, "sine", 0.14, 0.06);
        tone(ac, { type: "square", freq: 1760.0, start: 0.22, dur: 0.28, vol: 0.09 });
      },

      // 2) Warm resonant chord when P1 & P2 link to lift a Heavy Turret!
      heavyLink() {
        const ac = getCtx();
        if (!ac) return;
        // Solid lock-in thump + warm Cmaj9 Nintendo power chord
        tone(ac, { type: "triangle", freq: 165, endFreq: 245, dur: 0.14, vol: 0.28 });
        const chord = [261.63, 329.63, 392.0, 493.88, 587.33];
        for (let i = 0; i < chord.length; i++) {
          tone(ac, {
            type: i < 2 ? "triangle" : "sine",
            freq: chord[i],
            start: 0.04 + i * 0.022,
            dur: 0.42,
            vol: 0.17
          });
        }
      },

      // 3) Epic twin-bell cathedral chime + crystalline shatter when both bells ring together!
      coopBellSync() {
        const ac = getCtx();
        if (!ac) return;
        // Twin harmonic bells (A4 + E5 + A5 + C#6 + E6)
        const bellFreqs = [440, 659.25, 880, 1108.73, 1318.51, 1760];
        for (let i = 0; i < bellFreqs.length; i++) {
          tone(ac, {
            type: i % 2 === 0 ? "sine" : "triangle",
            freq: bellFreqs[i],
            detune: i % 2 === 0 ? -5 : 6,
            start: i * 0.018,
            dur: 0.95 - i * 0.08,
            vol: 0.22 - i * 0.022
          });
        }
        // Deep resonant gong/shockwave
        tone(ac, { type: "triangle", freq: 146.83, endFreq: 73.42, start: 0.03, dur: 0.65, vol: 0.34 });
        // Crystalline shield shatter sparkles
        noise(ac, { start: 0.08, dur: 0.26, vol: 0.22, filterType: "highpass", freq: 2800, endFreq: 5200 });
        arp(ac, [1760, 2217.46, 2637.02, 3520], 0.035, 0.2, "sine", 0.12, 0.12);
      },

      // 4) Heroic dual-hero combo fanfare when Q & U fire within 2.6s!
      dualUltimate() {
        const ac = getCtx();
        if (!ac) return;
        // Rising heroic brass-synth cadence (D5 - F#5 - A5 -> D6 chord!)
        const fanfare = [
          { f: 587.33, t: 0.0, d: 0.11 },
          { f: 739.99, t: 0.09, d: 0.11 },
          { f: 880.0, t: 0.18, d: 0.12 },
          { f: 1174.66, t: 0.29, d: 0.62 }
        ];
        for (let i = 0; i < fanfare.length; i++) {
          const n = fanfare[i];
          tone(ac, { type: "sawtooth", freq: n.f, start: n.t, dur: n.d, vol: 0.13 });
          tone(ac, { type: "triangle", freq: n.f, start: n.t, dur: n.d, vol: 0.2 });
          tone(ac, { type: "square", freq: n.f * 0.5, start: n.t, dur: n.d, vol: 0.1 });
        }
        // Rainbow shimmer chord on peak
        const peakChord = [1479.98, 1760.0, 2349.32];
        for (let i = 0; i < peakChord.length; i++) {
          tone(ac, { type: "sine", freq: peakChord[i], start: 0.30 + i * 0.03, dur: 0.58, vol: 0.14 });
        }
        // Impact skybeam boom
        tone(ac, { type: "triangle", freq: 180, endFreq: 38, start: 0.28, dur: 0.48, vol: 0.36 });
        noise(ac, { start: 0.28, dur: 0.35, vol: 0.24, filterType: "bandpass", freq: 1600, endFreq: 420 });
      }
    };

    return api;
  })();

  /* --------------------------------------------------------------------------
   * Internal Helpers
   * -------------------------------------------------------------------------- */
  const RELAY_TRANSFORMABLE = new Set([
    "raw_chili",
    "fried_chili",
    "ice_water",
    "raw_berry"
  ]);

  const HEAVY_CRITTER_TYPES = new Set(["dragon", "greedfrog"]);

  function ensureCoop(state) {
    if (!state.coop) state.coop = createCoopState();
    return state.coop;
  }

  function xzDist(ax, az, bx, bz) {
    return Math.hypot((ax || 0) - (bx || 0), (az || 0) - (bz || 0));
  }

  function entityDist(a, b, fx) {
    if (!a || !b) return Infinity;
    if (fx && typeof fx.dist === "function" && fx.dist.length <= 2) {
      const d = fx.dist(a, b);
      if (typeof d === "number" && !Number.isNaN(d)) return d;
    }
    return xzDist(a.x, a.z, b.x, b.z);
  }

  function getPlayersList(state) {
    if (!state || !state.players) return [];
    return Array.isArray(state.players) ? state.players : Object.values(state.players);
  }

  function findPlayerById(state, id) {
    const players = getPlayersList(state);
    for (let i = 0; i < players.length; i++) {
      if (players[i] && players[i].id === id) return players[i];
    }
    return null;
  }

  function getCrittersList(state) {
    if (!state) return [];
    if (Array.isArray(state.critters)) return state.critters;
    if (Array.isArray(state.turrets)) return state.turrets;
    return [];
  }

  function findCritterById(state, id) {
    const list = getCrittersList(state);
    for (let i = 0; i < list.length; i++) {
      if (list[i] && list[i].id === id) return list[i];
    }
    return null;
  }

  function getTurretPads(state) {
    if (!state) return [];
    if (Array.isArray(state.turretPads)) return state.turretPads;
    if (Array.isArray(state.pads)) return state.pads;
    if (state.map && Array.isArray(state.map.turretPads)) return state.map.turretPads;
    return [];
  }

  function isHeavyCritter(critter) {
    if (!critter) return false;
    if (critter.isHeavy) return true;
    const t = critter.type || critter.kind || critter.critterType || "";
    return HEAVY_CRITTER_TYPES.has(t);
  }

  function emitFloater(fx, x, z, text, color = "#ffd166") {
    if (fx && typeof fx.addFloater === "function") {
      fx.addFloater(x, z, text, color);
    }
  }

  function emitParticles(fx, x, z, color, count = 12) {
    if (fx && typeof fx.addParticles === "function") {
      fx.addParticles(x, z, color, count);
    }
  }

  function emitRainbowBurst(fx, x, z, countPerColor = 5) {
    const colors = ["#ffd166", "#4cc9f0", "#ff6b8b", "#80ed99", "#b5179e"];
    for (let i = 0; i < colors.length; i++) {
      emitParticles(fx, x, z, colors[i], countPerColor);
    }
  }

  function awardGold(state, amount, fx) {
    if (!amount) return;
    if (fx && typeof fx.addGold === "function") {
      fx.addGold(amount);
    } else if (state && typeof state.gold === "number") {
      state.gold += amount;
    }
  }

  function isRabbitWatchActive(state, catcher) {
    if (!state) return false;
    if (
      (state.pocketWatchTimer && state.pocketWatchTimer > 0) ||
      (state.rabbitWatchTimer && state.rabbitWatchTimer > 0) ||
      (state.timeSlowTimer && state.timeSlowTimer > 0) ||
      (state.watchActiveTimer && state.watchActiveTimer > 0)
    ) {
      return true;
    }
    const players = getPlayersList(state);
    for (let i = 0; i < players.length; i++) {
      const p = players[i];
      if (!p) continue;
      const heroKey = p.heroId || p.hero || p.role || "";
      if (
        (heroKey === "rabbit" || heroKey === "bunny") &&
        ((p.skillActiveTimer && p.skillActiveTimer > 0) ||
          (p.skillTimer && p.skillTimer > 0) ||
          (p.buffTimer && p.buffTimer > 0) ||
          p.watchActive)
      ) {
        return true;
      }
    }
    if (catcher && catcher.watchActive) return true;
    return false;
  }

  /* --------------------------------------------------------------------------
   * 2. Co-op State Factory & Frame Tick
   * -------------------------------------------------------------------------- */
  function createCoopState() {
    return {
      heavyCarrier: null,       // null or { critter, p1Id, p2Id, linkTime }
      heavyWaiting: null,       // null or { critterId, playerId, timer, x, z }
      bellLeftTimer: 0,         // Twin Co-op Bell Tower left sync window (2.8s)
      bellRightTimer: 0,        // Twin Co-op Bell Tower right sync window (2.8s)
      bellSyncCd: 0,            // Brief anti-double-trigger cooldown
      bellSyncFlash: 0,         // Visual shockwave timer
      p1SkillCastTime: -99,     // Last skill cast timestamp for P1
      p2SkillCastTime: -99,     // Last skill cast timestamp for P2
      dualComboCd: 0,           // Cooldown for Dual Ultimate (12.0s)
      dualUltimateFlash: 0,     // Visual rainbow skybeam shockwave timer
      aimingTurret: {},         // { [playerId]: critterId }
      _aimExpiry: {},           // internal TTL map for active aim-charge
      comboCount: 0,            // Total co-op actions triggered
      relayCount: 0,            // Partner throw-and-catch Combo Cores created
      syncBreaks: 0,            // Boss shields shattered / Twin Bell syncs
      heavyLifts: 0,            // Heavy turrets lifted together
      dualUlts: 0,              // Dual Hero Ultimates triggered
      synergyScore: 0,          // Match Co-op Synergy Score for HUD / Victory screen
      synergyTimer: 0,          // Visual tether glow boost timer
      elapsed: 0,               // Internal monotonic clock
      _carryStamp: -1           // Prevents duplicate carry integration if both update functions called
    };
  }

  function updateCoopState(state, dt, fx) {
    if (!state) return;
    const coop = ensureCoop(state);
    const step = Math.max(0, Math.min(0.1, dt || 0));
    coop.elapsed += step;

    if (coop.bellLeftTimer > 0) coop.bellLeftTimer = Math.max(0, coop.bellLeftTimer - step);
    if (coop.bellRightTimer > 0) coop.bellRightTimer = Math.max(0, coop.bellRightTimer - step);
    if (coop.bellSyncCd > 0) coop.bellSyncCd = Math.max(0, coop.bellSyncCd - step);
    if (coop.bellSyncFlash > 0) coop.bellSyncFlash = Math.max(0, coop.bellSyncFlash - step);
    if (coop.dualComboCd > 0) coop.dualComboCd = Math.max(0, coop.dualComboCd - step);
    if (coop.dualUltimateFlash > 0) coop.dualUltimateFlash = Math.max(0, coop.dualUltimateFlash - step);
    if (coop.synergyTimer > 0) coop.synergyTimer = Math.max(0, coop.synergyTimer - step);

    // Tick Heavy Lift Waiting state
    if (coop.heavyWaiting) {
      coop.heavyWaiting.timer -= step;
      const waiter = findPlayerById(state, coop.heavyWaiting.playerId);
      const critter = findCritterById(state, coop.heavyWaiting.critterId);
      if (!waiter || !critter || critter.carriedBy) {
        coop.heavyWaiting = null;
      } else if (entityDist(waiter, critter, fx) > 3.6) {
        coop.heavyWaiting = null;
      } else if (coop.heavyWaiting.timer <= 0) {
        emitFloater(fx, critter.x, critter.z, "😮‍💨 等太久了，先松手!", "#ffd166");
        coop.heavyWaiting = null;
      } else {
        coop.heavyWaiting.x = critter.x;
        coop.heavyWaiting.z = critter.z;
      }
    }

    // Tick Aim-Charge expirations & gentle charge decay on un-aimed critters
    const aimKeys = Object.keys(coop._aimExpiry || {});
    for (let i = 0; i < aimKeys.length; i++) {
      const pid = aimKeys[i];
      coop._aimExpiry[pid] -= step;
      if (coop._aimExpiry[pid] <= 0) {
        const cid = coop.aimingTurret[pid];
        if (cid != null) {
          const c = findCritterById(state, cid);
          if (c && String(c.aimedBy) === String(pid)) {
            c.aimedBy = null;
          }
        }
        delete coop.aimingTurret[pid];
        delete coop._aimExpiry[pid];
      }
    }

    const critters = getCrittersList(state);
    for (let i = 0; i < critters.length; i++) {
      const c = critters[i];
      if (!c) continue;
      if (c.aimBoostTimer > 0) {
        c.aimBoostTimer = Math.max(0, c.aimBoostTimer - step);
      } else if (c.aimCharge > 0) {
        c.aimCharge = Math.max(0, c.aimCharge - step * 0.65);
        if (c.aimCharge <= 0) {
          c.aimFireRateMult = 1;
          c.aimDmgMult = 1;
        }
      }
    }

    // Also update heavy carry if active (guarded by _carryStamp so direct calls won't double-apply)
    if (coop.heavyCarrier) {
      updateHeavyCarry(state, step, fx);
    }
  }

  /* --------------------------------------------------------------------------
   * 3. Partner Relay Catch -> 🌟 Combo Core (`onRelayCatch`)
   * -------------------------------------------------------------------------- */
  function onRelayCatch(state, catcher, flyingItem, fx) {
    const coop = ensureCoop(state);
    const rawKind = (flyingItem && (flyingItem.kind || flyingItem.type)) || "raw_berry";
    const ownerId = flyingItem ? flyingItem.ownerId : null;
    const isPartnerCatch =
      ownerId !== null &&
      ownerId !== undefined &&
      catcher &&
      ownerId !== catcher.id;

    if (isPartnerCatch && (RELAY_TRANSFORMABLE.has(rawKind) || rawKind === "combo_core")) {
      Sound.relayCombo();
      coop.relayCount += 1;
      coop.comboCount += 1;
      coop.synergyScore += 25;
      coop.synergyTimer = Math.max(coop.synergyTimer, 4.5);

      const cx = catcher.x || 0;
      const cz = catcher.z || 0;
      emitRainbowBurst(fx, cx, cz, 5);
      emitFloater(fx, cx, cz, "🌟 接力共鸣! 合体超能弹!", "#ffd166");

      // Bonus Combo Core at catcher's feet when Rabbit Pocket Watch is active!
      if (isRabbitWatchActive(state, catcher)) {
        const bx = cx + 0.55;
        const bz = cz + 0.35;
        if (fx && typeof fx.spawnGroundItem === "function") {
          fx.spawnGroundItem("combo_core", bx, bz);
        } else if (Array.isArray(state.groundItems)) {
          state.groundItems.push({
            id: "relay_bonus_" + Math.floor(coop.elapsed * 1000) + "_" + coop.relayCount,
            kind: "combo_core",
            x: bx,
            z: bz,
            bonus: true
          });
        }
        emitParticles(fx, bx, bz, "#90e0ef", 12);
        emitFloater(fx, bx, bz, "⏱️ 怀表双倍! 额外合体弹!", "#90e0ef");
      }

      return "combo_core";
    }

    Sound.pick();
    return rawKind;
  }

  /* --------------------------------------------------------------------------
   * 4. Mandatory 2P Heavy Turret Lift & Carry
   * -------------------------------------------------------------------------- */
  function tryStartOrReleaseHeavyLift(state, player, critter, fx) {
    const coop = ensureCoop(state);
    if (!player) return { action: "noop" };

    // Case 1: Currently carrying a Heavy Turret together -> Attempt to place down!
    if (coop.heavyCarrier) {
      const hc = coop.heavyCarrier;
      if (player.id === hc.p1Id || player.id === hc.p2Id) {
        const p1 = findPlayerById(state, hc.p1Id);
        const p2 = findPlayerById(state, hc.p2Id);
        const carried = hc.critter;
        const mx = p1 && p2 ? (p1.x + p2.x) * 0.5 : (player.x || 0);
        const mz = p1 && p2 ? (p1.z + p2.z) * 0.5 : (player.z || 0);

        const pads = getTurretPads(state);
        const critters = getCrittersList(state);
        let bestPad = null;
        let bestDist = 2.8;

        for (let i = 0; i < pads.length; i++) {
          const pad = pads[i];
          if (!pad) continue;
          const occupiedByOther = critters.some(
            c => c && c !== carried && !c.carriedBy && c.padId === pad.id
          );
          if (occupiedByOther) continue;
          const d = xzDist(mx, mz, pad.x, pad.z);
          if (d <= bestDist) {
            bestDist = d;
            bestPad = pad;
          }
        }

        if (bestPad) {
          carried.x = bestPad.x;
          carried.z = bestPad.z;
          carried.padId = bestPad.id;
          carried.carriedBy = null;
          if (p1 && p1.holding && p1.holding.type === "heavy_coop") p1.holding = null;
          if (p2 && p2.holding && p2.holding.type === "heavy_coop") p2.holding = null;
          coop.heavyCarrier = null;
          coop.heavyWaiting = null;

          Sound.drop();
          emitParticles(fx, bestPad.x, bestPad.z, "#ffd166", 16);
          emitFloater(fx, bestPad.x, bestPad.z, "🏗️ 重型炮台稳稳安放!", "#80ed99");
          return { action: "placed", critter: carried, pad: bestPad };
        }

        Sound.bonk();
        emitFloater(fx, mx, mz, "⚠️ 附近没有空闲炮台底座! 抬到圆盘上放下!", "#ff9f1c");
        return { action: "no_pad" };
      }
    }

    // Case 2: Starting or joining a heavy lift
    if (!critter || !isHeavyCritter(critter)) {
      return { action: "not_heavy" };
    }

    // Check if another player is already waiting on this exact heavy turret
    if (coop.heavyWaiting && coop.heavyWaiting.critterId === critter.id) {
      if (coop.heavyWaiting.playerId === player.id) {
        coop.heavyWaiting.timer = 4.5;
        Sound.bonk();
        emitFloater(fx, critter.x, critter.z, "🤝 太重了! 快叫队友一起来抬!", "#ffd166");
        return { action: "waiting", waiting: coop.heavyWaiting };
      }

      const partner = findPlayerById(state, coop.heavyWaiting.playerId);
      const partnerNear = partner && entityDist(partner, critter, fx) <= 3.2;
      const selfNear = entityDist(player, critter, fx) <= 3.2;
      const partnerFree = partner && !partner.holding;

      if (partnerNear && selfNear && partnerFree) {
        coop.heavyCarrier = {
          critter,
          p1Id: partner.id,
          p2Id: player.id,
          linkTime: coop.elapsed
        };
        coop.heavyWaiting = null;

        critter.carriedBy = "coop";
        critter.padId = null;
        partner.holding = { type: "heavy_coop", ref: critter };
        player.holding = { type: "heavy_coop", ref: critter };

        coop.heavyLifts += 1;
        coop.comboCount += 1;
        coop.synergyScore += 20;
        coop.synergyTimer = Math.max(coop.synergyTimer, 5.0);

        Sound.heavyLink();
        emitParticles(fx, critter.x, critter.z, "#ffd166", 20);
        emitParticles(fx, critter.x, critter.z, "#4cc9f0", 12);
        emitFloater(fx, critter.x, critter.z, "💪 双人合力抬起! 一起搬到新底座!", "#ffd166");
        return { action: "lifted", critter, p1Id: partner.id, p2Id: player.id };
      }
    }

    // First player grabbing heavy turret -> enter waiting window (4.5s)
    coop.heavyWaiting = {
      critterId: critter.id,
      playerId: player.id,
      timer: 4.5,
      x: critter.x,
      z: critter.z
    };
    Sound.bonk();
    emitParticles(fx, critter.x, critter.z, "#ff6b8b", 8);
    emitFloater(fx, critter.x, critter.z, "🤝 太重了! 快叫队友一起来抬!", "#ffd166");
    return { action: "waiting", waiting: coop.heavyWaiting };
  }

  function updateHeavyCarry(state, dt, fx) {
    if (!state || !state.coop || !state.coop.heavyCarrier) return;
    const coop = state.coop;

    // Prevent double physics step if both updateCoopState and updateHeavyCarry are called same frame
    const frameStamp = typeof state.time === "number" ? state.time : coop.elapsed;
    if (coop._carryStamp === frameStamp) return;
    coop._carryStamp = frameStamp;

    const hc = coop.heavyCarrier;
    const p1 = findPlayerById(state, hc.p1Id);
    const p2 = findPlayerById(state, hc.p2Id);
    const critter = hc.critter;

    if (!p1 || !p2 || !critter || critter.carriedBy !== "coop") {
      if (p1 && p1.holding && p1.holding.type === "heavy_coop") p1.holding = null;
      if (p2 && p2.holding && p2.holding.type === "heavy_coop") p2.holding = null;
      coop.heavyCarrier = null;
      return;
    }

    const step = Math.max(0.001, Math.min(0.1, dt || 0.016));
    const dx = p2.x - p1.x;
    const dz = p2.z - p1.z;
    const d = Math.hypot(dx, dz);
    const MAX_TETHER = 3.2;

    // Gentle Overcooked-style rubber-band tether when drifting > 3.2m apart
    if (d > MAX_TETHER && d > 0.0001) {
      const excess = d - MAX_TETHER;
      const nx = dx / d;
      const nz = dz / d;
      const softPull = Math.min(excess * 0.5, excess * Math.min(1, step * 9.0));
      p1.x += nx * softPull;
      p1.z += nz * softPull;
      p2.x -= nx * softPull;
      p2.z -= nz * softPull;

      // Hard elastic cap beyond 4.2m so players never desync across the arena
      const dAfter = Math.hypot(p2.x - p1.x, p2.z - p1.z);
      if (dAfter > 4.2) {
        const hardPull = (dAfter - 4.2) * 0.5;
        p1.x += nx * hardPull;
        p1.z += nz * hardPull;
        p2.x -= nx * hardPull;
        p2.z -= nz * hardPull;
      }
    }

    // Smoothly float carried heavy turret at the midpoint between P1 & P2
    const mx = (p1.x + p2.x) * 0.5;
    const mz = (p1.z + p2.z) * 0.5;
    const lerp = Math.min(1, step * 16);
    critter.x = critter.x + (mx - critter.x) * lerp;
    critter.z = critter.z + (mz - critter.z) * lerp;
    coop.synergyTimer = Math.max(coop.synergyTimer, 0.5);
  }

  /* --------------------------------------------------------------------------
   * 5. Heavy Turret Aim-Charge Co-op Assist (`tryAimChargeTurret`)
   * -------------------------------------------------------------------------- */
  function tryAimChargeTurret(state, player, critter, dtOrFx, maybeFx) {
    const coop = ensureCoop(state);
    if (!player) return { aiming: false, charge: 0 };

    // Support both (state, player, critter, dt, fx) and (state, player, critter, fx)
    let dt = 1 / 60;
    let fx = maybeFx;
    if (typeof dtOrFx === "number") {
      dt = Math.max(0.001, Math.min(0.1, dtOrFx));
    } else if (dtOrFx && typeof dtOrFx === "object") {
      fx = dtOrFx;
    }

    if (!critter || critter.carriedBy || entityDist(player, critter, fx) > 2.8) {
      const prevId = coop.aimingTurret[player.id];
      if (prevId != null) {
        const prevC = findCritterById(state, prevId);
        if (prevC && prevC.aimedBy === player.id) prevC.aimedBy = null;
        delete coop.aimingTurret[player.id];
        delete coop._aimExpiry[player.id];
      }
      return { aiming: false, charge: 0 };
    }

    const prevCharge = critter.aimCharge || 0;
    const chargeRate = isHeavyCritter(critter) ? 0.9 : 0.75;
    const nextCharge = Math.min(1, prevCharge + dt * chargeRate);

    coop.aimingTurret[player.id] = critter.id;
    coop._aimExpiry[player.id] = 0.28;
    coop.synergyTimer = Math.max(coop.synergyTimer, 0.35);

    critter.aimedBy = player.id;
    critter.aimCharge = nextCharge;
    critter.aimBoostTimer = 0.35;
    critter.aimFireRateMult = 1 + 0.65 * nextCharge;
    critter.aimDmgMult = 1 + 0.45 * nextCharge;

    // Steer turret aim direction toward player's facing if provided
    if (typeof player.facingX === "number" && typeof player.facingZ === "number") {
      if (Math.hypot(player.facingX, player.facingZ) > 0.1) {
        critter.aimAngle = Math.atan2(player.facingX, player.facingZ);
      }
    } else if (typeof player.facing === "number") {
      critter.aimAngle = player.facing;
    }

    if (prevCharge < 1 && nextCharge >= 1) {
      Sound.magic();
      coop.synergyScore += 10;
      emitParticles(fx, critter.x, critter.z, "#4cc9f0", 14);
      emitFloater(fx, critter.x, critter.z, "🎯 满蓄力锁敌! 射速伤害飙升!", "#4cc9f0");
    }

    return {
      aiming: true,
      critterId: critter.id,
      charge: nextCharge,
      fullCharged: nextCharge >= 1,
      fireRateMult: critter.aimFireRateMult,
      dmgMult: critter.aimDmgMult
    };
  }

  /* --------------------------------------------------------------------------
   * 6. Twin Co-op Bell Towers (`tryRingCoopBell`)
   * -------------------------------------------------------------------------- */
  function tryRingCoopBell(state, player, side, stationPos, fx) {
    const coop = ensureCoop(state);
    const normSide =
      side === "left" || side === "L" || side === 0 ? "left" : "right";
    const bx = stationPos && stationPos.x != null ? stationPos.x : (player ? player.x : 0);
    const bz = stationPos && stationPos.z != null ? stationPos.z : (player ? player.z : 0);

    if (coop.bellSyncCd > 0) {
      Sound.bell();
      emitFloater(fx, bx, bz, "🔔 钟声回荡中...", "#90e0ef");
      return { synced: false, onCooldown: true };
    }

    Sound.bell();
    emitParticles(fx, bx, bz, "#ffd166", 14);

    // 1P Solo Mode fallback: single bell at 60% power with explicit educational note
    if (state.isSolo) {
      coop.bellSyncCd = 5.0;
      coop.bellSyncFlash = 1.1;
      Sound.coopBellSync();
      emitFloater(
        fx,
        bx,
        bz,
        "🔔 单人模式仅削弱一半护盾，双人敲双钟直接破盾!",
        "#ffd166"
      );

      const enemies = state.enemies || [];
      for (let i = 0; i < enemies.length; i++) {
        const e = enemies[i];
        if (!e || e.dead || e.hp <= 0) continue;
        e.stunTimer = Math.max(e.stunTimer || 0, 2.1); // 60% of 3.5s
        if (e.coopShieldHp > 0) {
          const maxS = e.coopShieldMax || e.maxCoopShieldHp || e.coopShieldHp;
          const dmg = Math.ceil(maxS * 0.5);
          e.coopShieldHp = Math.max(0, e.coopShieldHp - dmg);
          emitParticles(fx, e.x, e.z, "#ffd166", 12);
          if (e.coopShieldHp <= 0) {
            e.vulnTimer = Math.max(e.vulnTimer || 0, 4.0);
            e.vulnMult = 2.0;
            emitFloater(fx, e.x, e.z, "💥 护盾击破!", "#ffd166");
          }
        }
      }
      awardGold(state, 25, fx);
      return { synced: false, soloWeakened: true, goldAwarded: 25 };
    }

    // 2P Mode: activate bell timer (2.8s sync window)
    if (normSide === "left") {
      coop.bellLeftTimer = 2.8;
    } else {
      coop.bellRightTimer = 2.8;
    }

    // Check if BOTH bells are ringing simultaneously!
    if (coop.bellLeftTimer > 0 && coop.bellRightTimer > 0) {
      coop.bellLeftTimer = 0;
      coop.bellRightTimer = 0;
      coop.bellSyncCd = 2.2;
      coop.bellSyncFlash = 1.9;
      coop.syncBreaks += 1;
      coop.comboCount += 1;
      coop.synergyScore += 60;
      coop.synergyTimer = Math.max(coop.synergyTimer, 6.0);

      Sound.coopBellSync();
      awardGold(state, 50, fx);
      emitRainbowBurst(fx, bx, bz, 6);
      emitFloater(fx, bx, bz, "🔔 双钟共鸣震荡!! 护盾粉碎! +50G", "#ffd166");

      const enemies = state.enemies || [];
      let shatteredCount = 0;
      for (let i = 0; i < enemies.length; i++) {
        const e = enemies[i];
        if (!e || e.dead || e.hp <= 0) continue;
        e.stunTimer = Math.max(e.stunTimer || 0, 3.5);
        if (e.coopShieldHp > 0 || e.isBoss) {
          const hadShield = e.coopShieldHp > 0;
          e.coopShieldHp = 0;
          e.vulnTimer = Math.max(e.vulnTimer || 0, 6.5);
          e.vulnMult = 2.5;
          if (hadShield) shatteredCount++;
          emitParticles(fx, e.x, e.z, "#ffd166", 24);
          emitParticles(fx, e.x, e.z, "#fff3b0", 14);
          emitFloater(
            fx,
            e.x,
            e.z,
            hadShield ? "💥 双人护盾粉碎! 2.5×虚弱暴击!" : "💫 双钟震晕 3.5s!",
            "#ffd166"
          );
        } else {
          emitParticles(fx, e.x, e.z, "#4cc9f0", 8);
        }
      }

      return { synced: true, goldAwarded: 50, shatteredCount };
    }

    // Only one bell active so far — call out to partner!
    emitFloater(
      fx,
      bx,
      bz,
      normSide === "left"
        ? "🔔 左钟敲响! 2.8秒内快敲右钟共鸣!"
        : "🔔 右钟敲响! 2.8秒内快敲左钟共鸣!",
      "#4cc9f0"
    );
    return {
      synced: false,
      waitingSide: normSide === "left" ? "right" : "left",
      timer: 2.8
    };
  }

  /* --------------------------------------------------------------------------
   * 7. Simultaneous Hero Skill Combo: 「双雄合击·虹光天罚」 (`registerHeroSkillCast`)
   * -------------------------------------------------------------------------- */
  function registerHeroSkillCast(state, player, fx) {
    const coop = ensureCoop(state);
    if (!player) return { triggered: false };

    const now = typeof state.time === "number" ? state.time : coop.elapsed;
    const isP1 =
      player.id === 1 ||
      player.id === "p1" ||
      player.id === "P1" ||
      player.index === 0;

    if (isP1) {
      coop.p1SkillCastTime = now;
    } else {
      coop.p2SkillCastTime = now;
    }

    const otherTime = isP1 ? coop.p2SkillCastTime : coop.p1SkillCastTime;
    const delta = Math.abs(now - otherTime);

    if (otherTime > -50 && delta <= 2.6 && coop.dualComboCd <= 0) {
      coop.dualComboCd = 12.0;
      coop.p1SkillCastTime = -99;
      coop.p2SkillCastTime = -99;
      coop.dualUltimateFlash = 2.4;
      coop.dualUlts += 1;
      coop.comboCount += 1;
      coop.synergyScore += 80;
      coop.synergyTimer = Math.max(coop.synergyTimer, 7.0);

      Sound.dualUltimate();

      // Anchor announcement at midpoint of P1 & P2 when both exist
      const players = getPlayersList(state);
      let cx = player.x || 0;
      let cz = player.z || 0;
      if (players.length >= 2 && players[0] && players[1]) {
        cx = (players[0].x + players[1].x) * 0.5;
        cz = (players[0].z + players[1].z) * 0.5;
      }
      emitRainbowBurst(fx, cx, cz, 8);
      emitFloater(
        fx,
        cx,
        cz,
        "🌈 双雄合击·虹光天罚!! 全屏180真伤 + 破盾220 + 幼龙回血!",
        "#ff6b8b"
      );

      // Blast EVERY enemy on screen for 180 true damage + 220 Boss shield damage
      const enemies = state.enemies || [];
      let hitCount = 0;
      for (let i = 0; i < enemies.length; i++) {
        const e = enemies[i];
        if (!e || e.dead || e.hp <= 0) continue;
        hitCount++;

        if (e.coopShieldHp > 0) {
          e.coopShieldHp = Math.max(0, e.coopShieldHp - 220);
          if (e.coopShieldHp <= 0) {
            e.vulnTimer = Math.max(e.vulnTimer || 0, 6.5);
            e.stunTimer = Math.max(e.stunTimer || 0, 3.5);
            coop.syncBreaks += 1;
            awardGold(state, 60, fx);
            emitParticles(fx, e.x, e.z, "#ffd166", 22);
            emitFloater(fx, e.x, e.z, "💥 虹光破盾! +60G!", "#ffd166");
          }
        }

        if (fx && typeof fx.applyDamage === "function") {
          fx.applyDamage(e, 180, {
            isHeroSkill: true,
            armorBypass: true,
            isTrueDamage: true,
            source: "dual_ultimate"
          });
        } else {
          e.hp = Math.max(0, e.hp - 180);
        }

        emitRainbowBurst(fx, e.x, e.z, 4);
      }

      // Heal Baby Dragon +1 HP
      if (fx && typeof fx.healDragon === "function") {
        fx.healDragon(1);
      } else if (state.base && typeof state.base.hp === "number") {
        const cap = state.base.maxHp || 10;
        state.base.hp = Math.min(cap, state.base.hp + 1);
      } else if (typeof state.dragonHp === "number") {
        const cap = state.dragonMaxHp || state.maxDragonHp || 10;
        state.dragonHp = Math.min(cap, state.dragonHp + 1);
      } else if (typeof state.baseHp === "number") {
        const cap = state.baseMaxHp || state.maxBaseHp || 10;
        state.baseHp = Math.min(cap, state.baseHp + 1);
      } else if (typeof state.hp === "number") {
        const cap = state.maxHp || 10;
        state.hp = Math.min(cap, state.hp + 1);
      }

      return {
        triggered: true,
        damage: 180,
        shieldDamage: 220,
        healed: 1,
        hitCount
      };
    }

    if (coop.dualComboCd <= 0) {
      emitFloater(
        fx,
        player.x || 0,
        player.z || 0,
        "✨ 队友2.6秒内释放技能可触发双雄合击!",
        "#90e0ef"
      );
    }

    return {
      triggered: false,
      windowRemaining: 2.6,
      dualComboCd: coop.dualComboCd
    };
  }

  /* --------------------------------------------------------------------------
   * 8. Boss Co-op Shield Damage Evaluator (`evaluateBossShieldHit`)
   * -------------------------------------------------------------------------- */
  function evaluateBossShieldHit(enemy, rawDmg, opts = {}, fx = null) {
    const baseDmg = Math.max(0, rawDmg || 0);
    if (!enemy) {
      return {
        finalDmg: baseDmg,
        hpDmg: baseDmg,
        shieldDmg: 0,
        shattered: false,
        goldReward: 0,
        isCrit: false
      };
    }

    const {
      isComboAmmo = false,
      isHeroSkill = false,
      armorBypass = false,
      isTrueDamage = false
    } = opts || {};

    // True damage (e.g., Dual Ultimate) bypasses Co-op Shield straight to HP
    if (isTrueDamage) {
      const mult = enemy.vulnTimer > 0 ? (enemy.vulnMult || 2.2) : 1;
      const finalDmg = Math.round(baseDmg * mult);
      return {
        finalDmg,
        hpDmg: finalDmg,
        shieldDmg: 0,
        shattered: false,
        goldReward: 0,
        isCrit: enemy.vulnTimer > 0
      };
    }

    // Active Boss Co-op Shield
    if (enemy.coopShieldHp > 0) {
      let shieldDmg = 0;
      let hpDmg = 0;

      if (isComboAmmo) {
        // 🌟 Co-op Combo Core deals 2.6× massive shield damage!
        shieldDmg = Math.round(baseDmg * 2.6);
        hpDmg = Math.round(baseDmg * 0.45);
        emitParticles(fx, enemy.x, enemy.z, "#ffd166", 12);
        emitFloater(fx, enemy.x, enemy.z, `🌟 合体弹破盾 -${shieldDmg}!`, "#ffd166");
      } else if (isHeroSkill) {
        // Hero skills deal 1.4× shield damage!
        shieldDmg = Math.round(baseDmg * 1.4);
        hpDmg = Math.round(baseDmg * 0.25);
        emitParticles(fx, enemy.x, enemy.z, "#4cc9f0", 9);
      } else {
        // Regular solo turret shots only deal 10% chip damage
        const chipFactor = armorBypass ? 0.15 : 0.1;
        shieldDmg = Math.max(1, Math.round(baseDmg * chipFactor));
        hpDmg = Math.max(1, Math.round(baseDmg * chipFactor));

        const nowMs = Date.now();
        if (!enemy._lastShieldHintMs || nowMs - enemy._lastShieldHintMs > 1800) {
          enemy._lastShieldHintMs = nowMs;
          emitFloater(
            fx,
            enemy.x,
            enemy.z,
            "🛡️ 双人护盾! 用合体弹/敲双钟/双雄技能破盾!",
            "#4cc9f0"
          );
        }
      }

      enemy.coopShieldHp = Math.max(0, enemy.coopShieldHp - shieldDmg);
      let shattered = false;
      let goldReward = 0;

      if (enemy.coopShieldHp <= 0) {
        shattered = true;
        goldReward = 60;
        enemy.vulnTimer = Math.max(enemy.vulnTimer || 0, 6.5);
        enemy.vulnMult = Math.max(enemy.vulnMult || 0, 2.2);
        enemy.stunTimer = Math.max(enemy.stunTimer || 0, 3.5);

        Sound.coopBellSync();
        emitParticles(fx, enemy.x, enemy.z, "#ffd166", 26);
        emitParticles(fx, enemy.x, enemy.z, "#fff3b0", 14);
        emitFloater(fx, enemy.x, enemy.z, "💥 护盾粉碎! 虚弱暴击期 +60G!", "#ffd166");
        if (fx && typeof fx.addGold === "function") {
          fx.addGold(60);
        } else if (opts && opts.state && typeof opts.state.gold === "number") {
          opts.state.gold += 60;
        }
      }

      return {
        finalDmg: hpDmg,
        hpDmg,
        shieldDmg,
        shattered,
        goldReward,
        isCrit: isComboAmmo
      };
    }

    // Post-break Vulnerability window (2.2× crit damage, or 2.5× from Twin Bell Sync!)
    if (enemy.vulnTimer > 0) {
      const mult = enemy.vulnMult || 2.2;
      const finalDmg = Math.round(baseDmg * mult);
      return {
        finalDmg,
        hpDmg: finalDmg,
        shieldDmg: 0,
        shattered: false,
        goldReward: 0,
        isCrit: true
      };
    }

    return {
      finalDmg: baseDmg,
      hpDmg: baseDmg,
      shieldDmg: 0,
      shattered: false,
      goldReward: 0,
      isCrit: false
    };
  }

  /* --------------------------------------------------------------------------
   * 9. 3D Co-op Visual Effects (`createCoopVisuals` & `updateCoopVisuals`)
   * -------------------------------------------------------------------------- */
  function createCoopVisuals(scene) {
    const root = new THREE.Group();
    root.name = "CoopVisualsRoot";
    if (scene) scene.add(root);

    const OR3D = window.OverRushed3D;
    const makeRingSafe = (innerR, outerR, color, opacity) => {
      if (OR3D && typeof OR3D.makeRing === "function") {
        return OR3D.makeRing(innerR, outerR, color, opacity);
      }
      const g = new THREE.RingGeometry(innerR, outerR, 28);
      g.rotateX(-Math.PI / 2);
      const m = new THREE.MeshBasicMaterial({
        color,
        transparent: true,
        opacity,
        side: THREE.DoubleSide,
        depthWrite: false
      });
      const mesh = new THREE.Mesh(g, m);
      mesh.position.y = 0.05;
      return mesh;
    };

    // --- A. Golden Energy Tether Beam between P1 & P2 ---
    const tetherGroup = new THREE.Group();
    tetherGroup.visible = false;
    root.add(tetherGroup);

    const beamGeo = new THREE.CylinderGeometry(0.075, 0.075, 1, 10, 1, true);
    beamGeo.rotateX(Math.PI / 2);
    const beamMat = new THREE.MeshBasicMaterial({
      color: 0xffd166,
      transparent: true,
      opacity: 0.85,
      depthWrite: false
    });
    const beamCore = new THREE.Mesh(beamGeo, beamMat);
    tetherGroup.add(beamCore);

    const auraGeo = new THREE.CylinderGeometry(0.17, 0.17, 1, 10, 1, true);
    auraGeo.rotateX(Math.PI / 2);
    const auraMat = new THREE.MeshBasicMaterial({
      color: 0xfff3b0,
      transparent: true,
      opacity: 0.34,
      blending: THREE.AdditiveBlending,
      depthWrite: false
    });
    const beamAura = new THREE.Mesh(auraGeo, auraMat);
    tetherGroup.add(beamAura);

    // 6 orbiting sparkle gems traveling along the golden tether
    const sparkleColors = [0xffd166, 0x4cc9f0, 0xff6b8b, 0xffd166, 0x80ed99, 0xfff3b0];
    const sparkleGeo = new THREE.OctahedronGeometry(0.11, 0);
    const sparkles = [];
    for (let i = 0; i < sparkleColors.length; i++) {
      const mat = new THREE.MeshBasicMaterial({
        color: sparkleColors[i],
        transparent: true,
        opacity: 0.92
      });
      const sp = new THREE.Mesh(sparkleGeo, mat);
      tetherGroup.add(sp);
      sparkles.push(sp);
    }

    // Ground anchor rings under P1 and P2 when linked
    const anchorP1 = makeRingSafe(0.52, 0.68, 0xffd166, 0.8);
    const anchorP2 = makeRingSafe(0.52, 0.68, 0x4cc9f0, 0.8);
    anchorP1.visible = false;
    anchorP2.visible = false;
    root.add(anchorP1);
    root.add(anchorP2);

    // Midpoint drop-zone indicator when carrying a Heavy Turret
    const midDropRing = makeRingSafe(0.55, 0.78, 0xffbe0b, 0.75);
    midDropRing.visible = false;
    root.add(midDropRing);

    // --- B. Relay Catch Aim Arc Rings Pool (for flying thrown items) ---
    const RELAY_POOL_SIZE = 8;
    const relayPool = [];
    const diamondGeo = new THREE.OctahedronGeometry(0.16, 0);
    const dotGeo = new THREE.SphereGeometry(0.07, 8, 8);

    for (let i = 0; i < RELAY_POOL_SIZE; i++) {
      const holder = new THREE.Group();
      holder.visible = false;

      const outerRing = makeRingSafe(0.62, 0.82, 0x4cc9f0, 0.9);
      const innerRing = makeRingSafe(0.28, 0.42, 0xffd166, 0.92);
      innerRing.position.y = 0.065;

      const markerMat = new THREE.MeshBasicMaterial({
        color: 0xffd166,
        transparent: true,
        opacity: 0.95
      });
      const marker = new THREE.Mesh(diamondGeo, markerMat);
      marker.position.y = 0.65;

      holder.add(outerRing);
      holder.add(innerRing);
      holder.add(marker);

      // 5 arc-trail dots connecting item -> landing spot
      const arcDots = [];
      for (let k = 0; k < 5; k++) {
        const dMat = new THREE.MeshBasicMaterial({
          color: k % 2 === 0 ? 0xffd166 : 0x4cc9f0,
          transparent: true,
          opacity: 0.75
        });
        const dot = new THREE.Mesh(dotGeo, dMat);
        dot.visible = false;
        root.add(dot);
        arcDots.push(dot);
      }

      root.add(holder);
      relayPool.push({ holder, outerRing, innerRing, marker, arcDots });
    }

    // --- C. Heavy-Lift Waiting Beacon ---
    const waitGroup = new THREE.Group();
    waitGroup.visible = false;
    const waitRingOuter = makeRingSafe(0.88, 1.12, 0xff6b8b, 0.88);
    const waitRingInner = makeRingSafe(0.58, 0.72, 0xffd166, 0.85);
    waitRingInner.position.y = 0.06;
    const waitBeacon = new THREE.Mesh(
      new THREE.OctahedronGeometry(0.2, 0),
      new THREE.MeshBasicMaterial({ color: 0xffd166 })
    );
    waitBeacon.position.y = 1.85;
    waitGroup.add(waitRingOuter, waitRingInner, waitBeacon);
    root.add(waitGroup);

    // --- D. Co-op Shockwave Ring (Twin Bell Sync & Dual Ultimate) ---
    const shockMat = new THREE.MeshBasicMaterial({
      color: 0xffd166,
      transparent: true,
      opacity: 0.0,
      side: THREE.DoubleSide,
      blending: THREE.AdditiveBlending,
      depthWrite: false
    });
    const shockGeo = new THREE.RingGeometry(0.72, 1.0, 48);
    shockGeo.rotateX(-Math.PI / 2);
    const shockRing = new THREE.Mesh(shockGeo, shockMat);
    shockRing.position.y = 0.12;
    shockRing.visible = false;
    root.add(shockRing);

    return {
      root,
      tetherGroup,
      beamCore,
      beamMat,
      beamAura,
      auraMat,
      sparkles,
      anchorP1,
      anchorP2,
      midDropRing,
      relayPool,
      waitGroup,
      waitRingOuter,
      waitBeacon,
      shockRing,
      shockMat
    };
  }

  function updateCoopVisuals(coopVis, state, time) {
    if (!coopVis || !state) return;
    const coop = state.coop;
    const t = typeof time === "number" ? time : (coop ? coop.elapsed : 0);
    const players = getPlayersList(state);

    // --- 1. Update Golden Energy Tether Beam ---
    const p1 = players[0];
    const p2 = players[1];
    const isHeavyCarry = !!(coop && coop.heavyCarrier);
    let showTether = false;

    if (p1 && p2) {
      const dx = p2.x - p1.x;
      const dz = p2.z - p1.z;
      const dist = Math.hypot(dx, dz);
      const synergyDist = coop && coop.synergyTimer > 0 ? 7.2 : 4.4;

      if (isHeavyCarry || (dist > 0.25 && dist <= synergyDist)) {
        showTether = true;
        const mx = (p1.x + p2.x) * 0.5;
        const mz = (p1.z + p2.z) * 0.5;
        const beamY = isHeavyCarry ? 0.92 : 0.68;

        coopVis.tetherGroup.visible = true;
        coopVis.tetherGroup.position.set(mx, beamY, mz);
        coopVis.tetherGroup.rotation.y = Math.atan2(dx, dz);

        const len = Math.max(0.1, dist);
        const pulse = 1 + Math.sin(t * (isHeavyCarry ? 12 : 6)) * 0.18;
        const thickness = (isHeavyCarry ? 1.45 : 0.88) * pulse;

        coopVis.beamCore.scale.set(thickness, thickness, len);
        coopVis.beamAura.scale.set(thickness * 1.35, thickness * 1.35, len);

        if (isHeavyCarry) {
          coopVis.beamMat.color.setHex(0xffbe0b);
          coopVis.beamMat.opacity = 0.92;
          coopVis.auraMat.color.setHex(0xffd166);
          coopVis.auraMat.opacity = 0.45;
        } else {
          const proximity = 1 - Math.min(1, dist / synergyDist);
          coopVis.beamMat.color.setHex(0xffd166);
          coopVis.beamMat.opacity = 0.35 + proximity * 0.42;
          coopVis.auraMat.color.setHex(0x4cc9f0);
          coopVis.auraMat.opacity = 0.16 + proximity * 0.22;
        }

        // Orbiting sparkles spiraling along the beam's local Z axis
        const speed = isHeavyCarry ? 2.4 : 1.15;
        const orbitR = isHeavyCarry ? 0.32 : 0.22;
        for (let i = 0; i < coopVis.sparkles.length; i++) {
          const sp = coopVis.sparkles[i];
          const phase = ((t * speed + i / coopVis.sparkles.length) % 1) - 0.5;
          const angle = t * (isHeavyCarry ? 9 : 5) + i * 1.05;
          sp.position.set(
            Math.cos(angle) * orbitR,
            Math.sin(angle) * orbitR,
            phase * len
          );
          sp.rotation.set(t * 4 + i, t * 5, 0);
          const sc = isHeavyCarry ? 1.15 : 0.78;
          sp.scale.setScalar(sc);
        }

        // Anchor rings under P1 & P2
        coopVis.anchorP1.visible = true;
        coopVis.anchorP1.position.set(p1.x, 0.05, p1.z);
        coopVis.anchorP1.scale.setScalar(0.95 + Math.sin(t * 7) * 0.08);

        coopVis.anchorP2.visible = true;
        coopVis.anchorP2.position.set(p2.x, 0.05, p2.z);
        coopVis.anchorP2.scale.setScalar(0.95 + Math.cos(t * 7) * 0.08);

        // Midpoint heavy-drop target halo
        coopVis.midDropRing.visible = isHeavyCarry;
        if (isHeavyCarry) {
          coopVis.midDropRing.position.set(mx, 0.055, mz);
          const ds = 1 + Math.sin(t * 9) * 0.12;
          coopVis.midDropRing.scale.setScalar(ds);
        }
      }
    }

    if (!showTether) {
      coopVis.tetherGroup.visible = false;
      coopVis.anchorP1.visible = false;
      coopVis.anchorP2.visible = false;
      coopVis.midDropRing.visible = false;
    }

    // --- 2. Update Relay Catch Aim Rings under flying thrown items ---
    const flyingList = state.flyingItems || state.thrownItems || [];
    let poolIdx = 0;

    for (let i = 0; i < flyingList.length && poolIdx < coopVis.relayPool.length; i++) {
      const item = flyingList[i];
      if (!item) continue;
      const kind = item.kind || item.type || "";
      const isRelayCandidate =
        item.ownerId != null &&
        (RELAY_TRANSFORMABLE.has(kind) || kind === "combo_core");
      if (!isRelayCandidate) continue;

      const slot = coopVis.relayPool[poolIdx++];
      slot.holder.visible = true;

      // Determine landing spot: explicit targetX/Z, else extrapolate from vx/vz, else current x/z
      let tx = item.targetX != null ? item.targetX : item.tx;
      let tz = item.targetZ != null ? item.targetZ : item.tz;
      if (tx == null || tz == null) {
        if (typeof item.vx === "number" && typeof item.vz === "number") {
          const rem = item.life != null ? Math.min(0.65, Math.max(0.1, item.life)) : 0.35;
          tx = (item.x || 0) + item.vx * rem;
          tz = (item.z || 0) + item.vz * rem;
        } else {
          tx = item.x || 0;
          tz = item.z || 0;
        }
      }

      slot.holder.position.set(tx, 0, tz);
      const pulse = 1 + Math.sin(t * 11 + i) * 0.12;
      slot.outerRing.scale.setScalar(pulse);
      slot.innerRing.rotation.z = t * 4.2;
      slot.marker.position.y = 0.62 + Math.sin(t * 9 + i) * 0.16;
      slot.marker.rotation.y = t * 4.5;

      // Parabolic arc dots from flying item to landing spot
      const ix = item.x || tx;
      const iy = item.y != null ? item.y : 0.7;
      const iz = item.z || tz;
      const arcDist = xzDist(ix, iz, tx, tz);

      for (let k = 0; k < slot.arcDots.length; k++) {
        const dot = slot.arcDots[k];
        if (arcDist < 0.25) {
          dot.visible = false;
        } else {
          dot.visible = true;
          const frac = (k + 1) / (slot.arcDots.length + 1);
          const px = ix + (tx - ix) * frac;
          const pz = iz + (tz - iz) * frac;
          const py = iy * (1 - frac) + Math.sin(frac * Math.PI) * 0.65 + 0.12;
          dot.position.set(px, py, pz);
          dot.scale.setScalar(0.85 + Math.sin(t * 10 + k) * 0.2);
        }
      }
    }

    // Hide unused relay slots
    for (let i = poolIdx; i < coopVis.relayPool.length; i++) {
      const slot = coopVis.relayPool[i];
      slot.holder.visible = false;
      for (let k = 0; k < slot.arcDots.length; k++) {
        slot.arcDots[k].visible = false;
      }
    }

    // --- 3. Update Heavy-Lift Waiting Beacon ---
    if (coop && coop.heavyWaiting) {
      coopVis.waitGroup.visible = true;
      coopVis.waitGroup.position.set(coop.heavyWaiting.x || 0, 0, coop.heavyWaiting.z || 0);
      const wPulse = 1 + Math.sin(t * 10) * 0.15;
      coopVis.waitRingOuter.scale.setScalar(wPulse);
      coopVis.waitBeacon.position.y = 1.85 + Math.sin(t * 8) * 0.22;
      coopVis.waitBeacon.rotation.y = t * 5;
    } else {
      coopVis.waitGroup.visible = false;
    }

    // --- 4. Update Twin Bell / Dual Ultimate Shockwave Ring ---
    const bellFlash = coop ? coop.bellSyncFlash : 0;
    const ultFlash = coop ? coop.dualUltimateFlash : 0;
    if (ultFlash > 0 || bellFlash > 0) {
      const isUlt = ultFlash >= bellFlash;
      const maxDur = isUlt ? 2.4 : 1.9;
      const rem = isUlt ? ultFlash : bellFlash;
      const progress = 1 - Math.max(0, Math.min(1, rem / maxDur));

      coopVis.shockRing.visible = true;
      coopVis.shockRing.position.set(0, 0.12, 0);
      const radius = 1.5 + progress * 22.0;
      coopVis.shockRing.scale.setScalar(radius);
      coopVis.shockMat.opacity = Math.max(0, (1 - progress) * 0.85);
      coopVis.shockMat.color.setHex(
        isUlt
          ? (Math.floor(t * 12) % 2 === 0 ? 0xff6b8b : 0x4cc9f0)
          : 0xffd166
      );
    } else {
      coopVis.shockRing.visible = false;
    }
  }

  return {
    Sound,
    createCoopState,
    updateCoopState,
    onRelayCatch,
    tryStartOrReleaseHeavyLift,
    updateHeavyCarry,
    tryAimChargeTurret,
    tryRingCoopBell,
    registerHeroSkillCast,
    evaluateBossShieldHit,
    createCoopVisuals,
    updateCoopVisuals
  };
})();
