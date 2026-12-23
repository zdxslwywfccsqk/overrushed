/* ============================================================================
 * OverRushed (活体魔兽工坊) v0.4 — Animal Heroes + KR 5-Skill Tree + Economy
 * Heroes: Koala (Sleepy Archmage), Kangaroo (Boxing Courier), Rabbit (Flash Magician)
 * ============================================================================ */

(() => {
  "use strict";

  const Art = window.OverRushedArt;
  const Heroes = window.OverRushedHeroes;
  const Stages = window.OverRushedStages;
  const INK = Art.INK;
  const canvas = document.getElementById("game");
  const ctx = canvas.getContext("2d");
  const W = 1200;
  const H = 720;

  // High-DPI Retina scaling
  const DPR = Math.min(window.devicePixelRatio || 1, 2);
  canvas.width = Math.round(W * DPR);
  canvas.height = Math.round(H * DPR);
  ctx.setTransform(DPR, 0, 0, DPR, 0, 0);

  // Screens & Modals
  const screens = {
    title: document.getElementById("screen-title"),
    select: document.getElementById("screen-select"),
    play: document.getElementById("screen-play")
  };
  const modalHeroes = document.getElementById("modal-heroes");
  const modalCodex = document.getElementById("modal-codex");
  const modalControls = document.getElementById("modal-controls");
  const modalUpgrade = document.getElementById("modal-upgrade");
  const modalPause = document.getElementById("modal-pause");
  const modalEnd = document.getElementById("modal-end");

  // HUD refs
  const hudGold = document.getElementById("hud-gold");
  const hudWave = document.getElementById("hud-wave");
  const hudHp = document.getElementById("hud-hp");
  const hudUlt = document.getElementById("hud-ult");
  const hudUltChip = document.getElementById("hud-ult-chip");
  const hudKills = document.getElementById("hud-kills");

  // ==========================================================================
  // Synthesized Cartoon Sound Engine
  // ==========================================================================
  const Sound = (() => {
    let ac = null;
    let muted = false;

    function ensure() {
      if (muted) return null;
      if (!ac) {
        const AudioCtx = window.AudioContext || window.webkitAudioContext;
        if (AudioCtx) ac = new AudioCtx();
      }
      if (ac && ac.state === "suspended") ac.resume();
      return ac;
    }

    function tone(freq, dur, type = "triangle", vol = 0.12, slideTo = null) {
      const a = ensure();
      if (!a) return;
      const now = a.currentTime;
      const osc = a.createOscillator();
      const gain = a.createGain();
      osc.type = type;
      osc.frequency.setValueAtTime(freq, now);
      if (slideTo) osc.frequency.exponentialRampToValueAtTime(slideTo, now + dur);
      gain.gain.setValueAtTime(vol, now);
      gain.gain.exponentialRampToValueAtTime(0.001, now + dur);
      osc.connect(gain);
      gain.connect(a.destination);
      osc.start(now);
      osc.stop(now + dur);
    }

    function noise(dur, vol = 0.14, freq = 800) {
      const a = ensure();
      if (!a) return;
      const buf = a.createBuffer(1, Math.floor(a.sampleRate * dur), a.sampleRate);
      const data = buf.getChannelData(0);
      for (let i = 0; i < data.length; i++) data[i] = Math.random() * 2 - 1;
      const src = a.createBufferSource();
      src.buffer = buf;
      const filter = a.createBiquadFilter();
      filter.type = "bandpass";
      filter.frequency.value = freq;
      const gain = a.createGain();
      gain.gain.setValueAtTime(vol, a.currentTime);
      gain.gain.exponentialRampToValueAtTime(0.001, a.currentTime + dur);
      src.connect(filter);
      filter.connect(gain);
      gain.connect(a.destination);
      src.start();
    }

    return {
      isMuted() { return muted; },
      toggleMute() { muted = !muted; return muted; },
      click() { tone(480, 0.06, "triangle", 0.09, 640); },
      coin() { tone(980, 0.07, "sine", 0.09, 1320); },
      summon() { tone(330, 0.12, "triangle", 0.12, 660); setTimeout(() => tone(660, 0.16, "triangle", 0.12, 990), 80); },
      levelup() { [523, 659, 880, 1174].forEach((f, i) => setTimeout(() => tone(f, 0.14, "triangle", 0.11), i * 60)); },
      thunder() { noise(0.32, 0.24, 520); tone(420, 0.22, "sawtooth", 0.15, 70); },
      punch() { tone(160, 0.15, "square", 0.16, 55); noise(0.12, 0.18, 420); },
      magic() { tone(700, 0.12, "sine", 0.1, 1380); setTimeout(() => tone(920, 0.14, "triangle", 0.1, 1520), 65); },
      clock() { tone(880, 0.18, "sine", 0.12, 440); setTimeout(() => tone(660, 0.28, "sine", 0.12, 330), 120); },
      snore() { tone(180, 0.26, "sine", 0.08, 120); },
      pop() { tone(520, 0.06, "triangle", 0.08, 280); },
      pick() { tone(380, 0.07, "sine", 0.1, 620); },
      drop() { tone(300, 0.07, "sine", 0.09, 190); },
      toss() { tone(340, 0.11, "triangle", 0.11, 760); },
      chomp() { tone(260, 0.08, "square", 0.06, 460); setTimeout(() => tone(380, 0.08, "square", 0.05, 540), 65); },
      boom(big) { noise(big ? 0.3 : 0.16, big ? 0.2 : 0.12, big ? 220 : 420); tone(big ? 120 : 180, big ? 0.28 : 0.14, "sawtooth", 0.11, 42); },
      splash() { noise(0.24, 0.16, 1500); tone(500, 0.14, "sine", 0.08, 220); },
      bell() { tone(1046, 0.22, "sine", 0.12, 980); setTimeout(() => tone(1318, 0.24, "sine", 0.1, 1250), 70); },
      bonk() { tone(190, 0.12, "square", 0.14, 90); noise(0.08, 0.14, 600); },
      sizzle() { noise(0.14, 0.08, 2400); },
      alert() { tone(660, 0.12, "sawtooth", 0.1, 480); },
      sneeze() {
        tone(220, 0.25, "sawtooth", 0.14, 680);
        setTimeout(() => { noise(0.55, 0.28, 350); tone(160, 0.5, "sawtooth", 0.2, 55); }, 220);
      },
      win() { [523, 659, 784, 1046].forEach((f, i) => setTimeout(() => tone(f, 0.22, "triangle", 0.12), i * 110)); }
    };
  })();

  // ==========================================================================
  // Feature Flags (Shelved systems kept intact in code; hidden from live map)
  // ==========================================================================
  const FEATURE_FLAGS = {
    enableLv4Awakening: false, // 💎 Lv.4 传说觉醒（保留代码，暂不开启）
    enableFairyNest: false,    // ✨ 右岛小精灵巢（保留代码，暂不加入地图）
    enableFeastHorn: false     // 🎺 左岛黄金狂欢号角（保留代码，暂不加入地图）
  };
  const MAX_CRITTER_LEVEL = FEATURE_FLAGS.enableLv4Awakening ? 4 : 3;

  // ==========================================================================
  // 6-Critter Catalog (Pick up to 4! Binary Reload: Empty -> 1 Feed Full!)
  // ==========================================================================
  const MAX_DECK = 4;
  const CRITTER_CATALOG = {
    frog: {
      kind: "frog", name: "机枪噗噗蛙", short: "快射单体",
      sprite: "assets/sprites/critter_frog.png", cap: 2,
      summonCosts: [45, 75], upgradeCosts: [70, 125, 220],
      desc: "高速单体点杀！空弹喂 1 颗浆果满弹续航 18→26→38 发，已装弹不可重复喂。",
      stats: [
        { maxAmmo: 18, cd: 0.42, dmg: 22, pierce: 0 },
        { maxAmmo: 26, cd: 0.34, dmg: 32, pierce: 0 },
        { maxAmmo: 38, cd: 0.27, dmg: 46, pierce: 0.48 },
        { maxAmmo: 54, cd: 0.20, dmg: 68, pierce: 0.85 }
      ]
    },
    dragon: {
      kind: "dragon", name: "喷火胖小龙", short: "AOE破甲",
      sprite: "assets/sprites/critter_dragon.png", cap: 2,
      summonCosts: [60, 95], upgradeCosts: [80, 135, 240],
      desc: "空弹喂 1 次辣椒满装 6–13 发超长续航！爆炒辣轰破甲巨球，打空后才需再次喂食。",
      stats: [
        { rawChg: 6, friedChg: 7, rawDmg: 34, friedDmg: 85, heatScale: 1.0, aoe: 1.0, coolRate: 3.5 },
        { rawChg: 8, friedChg: 10, rawDmg: 46, friedDmg: 112, heatScale: 0.72, aoe: 1.18, coolRate: 6.5 },
        { rawChg: 11, friedChg: 13, rawDmg: 62, friedDmg: 148, heatScale: 0.52, aoe: 1.35, coolRate: 11.0 },
        { rawChg: 14, friedChg: 16, rawDmg: 88, friedDmg: 205, heatScale: 0.28, aoe: 1.55, coolRate: 18.0 }
      ]
    },
    slime: {
      kind: "slime", name: "炼金史莱姆", short: "寒霜/酸蚀",
      sprite: "assets/sprites/critter_slime.png", cap: 2,
      summonCosts: [55, 85], upgradeCosts: [75, 130, 225],
      desc: "空瓶喂冰水变寒霜减速、喂辣椒变强酸融甲！单次装弹可持续控场 12→18→26 发！",
      stats: [
        { maxAmmo: 12, cd: 1.25, dmg: 26, slow: 0.46, dur: 4.0, aoe: 82 },
        { maxAmmo: 18, cd: 1.02, dmg: 38, slow: 0.56, dur: 5.2, aoe: 100 },
        { maxAmmo: 26, cd: 0.84, dmg: 54, slow: 0.66, dur: 6.8, aoe: 118 },
        { maxAmmo: 38, cd: 0.68, dmg: 78, slow: 0.72, dur: 8.2, aoe: 138 }
      ]
    },
    hedgehog: {
      kind: "hedgehog", name: "闪电刺猬", short: "连锁感电",
      sprite: "assets/sprites/critter_hedgehog.png", cap: 2,
      summonCosts: [65, 100], upgradeCosts: [85, 145, 245],
      desc: "弹射连锁闪电（打减速怪 1.6 倍暴击！）空电喂冰水或浆果一次充满 14→20→28 发！",
      stats: [
        { maxAmmo: 14, cd: 1.05, dmg: 32, chains: 3, autoRegen: 0 },
        { maxAmmo: 20, cd: 0.88, dmg: 46, chains: 4, autoRegen: 0 },
        { maxAmmo: 28, cd: 0.74, dmg: 64, chains: 5, autoRegen: 0.35 },
        { maxAmmo: 40, cd: 0.58, dmg: 88, chains: 7, autoRegen: 0.9 }
      ]
    },
    greedfrog: {
      kind: "greedfrog", name: "吞金巨蛙", short: "吃钱核炮",
      sprite: "assets/sprites/critter_greedfrog.png", cap: 2,
      summonCosts: [75, 115], upgradeCosts: [90, 155, 260],
      desc: "喂浆果一次满装 12–22 发常规弹；打空后自动切为吞金模式，吃 20G 连轰破甲纯金巨炮！",
      stats: [
        { maxAmmo: 12, cd: 1.12, berryDmg: 40, goldDmg: 118, goldCost: 20, aoe: 98 },
        { maxAmmo: 16, cd: 0.96, berryDmg: 56, goldDmg: 165, goldCost: 20, aoe: 115 },
        { maxAmmo: 22, cd: 0.82, berryDmg: 78, goldDmg: 225, goldCost: 22, aoe: 132 },
        { maxAmmo: 30, cd: 0.65, berryDmg: 108, goldDmg: 315, goldCost: 25, aoe: 155 }
      ]
    },
    turtle: {
      kind: "turtle", name: "瞌睡胖石龟", short: "卡位反伤",
      sprite: "assets/sprites/critter_turtle.png", cap: 2,
      summonCosts: [40, 70], upgradeCosts: [65, 115, 200],
      desc: "放路上卡位拦怪！Lv.2 带反伤，Lv.3 拥有 330 HP 且脱战自动高速回血！",
      stats: [
        { maxHp: 120, thorns: 0, regen: 0 },
        { maxHp: 210, thorns: 16, regen: 3 },
        { maxHp: 330, thorns: 28, regen: 14 },
        { maxHp: 520, thorns: 48, regen: 30 }
      ]
    }
  };
  const ALL_CRITTER_KINDS = ["frog", "dragon", "slime", "hedgehog", "greedfrog", "turtle"];

  const STAGE_INFO = Stages.STAGES;

  const config = {
    stage: 1,
    deck: ["frog", "dragon", "hedgehog", "turtle"], // Pick up to 4 of 6!
    mode: "2p",
    diff: "normal",
    p1HeroIdx: 0, // koala
    p2HeroIdx: 1  // kangaroo
  };

  let activeHallHeroId = "koala";
  let pausedByHeroModal = false;

  function loadBestStars(stageId) {
    try { return Number(localStorage.getItem(`overrushed_stars_${stageId}`) || "0"); }
    catch { return 0; }
  }
  function saveBestStars(stageId, stars) {
    try {
      if (stars > loadBestStars(stageId)) localStorage.setItem(`overrushed_stars_${stageId}`, String(stars));
    } catch { /* ignore */ }
  }
  const renderStars = (n) => "★".repeat(n) + "☆".repeat(Math.max(0, 3 - n));

  // ==========================================================================
  // Screen Navigation, Title FX & KR Hero Hall UI
  // ==========================================================================
  let currentScreen = "title";
  function showScreen(name) {
    currentScreen = name;
    Object.entries(screens).forEach(([k, el]) => el.classList.toggle("active", k === name));
    if (name === "select") refreshSelectUI();
  }

  const titleFxCanvas = document.getElementById("title-fx");
  const titleFxCtx = titleFxCanvas.getContext("2d");
  const titleEmbers = Array.from({ length: 34 }, () => ({
    x: Math.random() * 1200, y: Math.random() * 675,
    r: 1.8 + Math.random() * 3.5, vy: 14 + Math.random() * 28,
    vx: (Math.random() - 0.5) * 16, phase: Math.random() * 6.28,
    color: Math.random() < 0.65 ? "#ffd166" : "#ff7b54"
  }));

  function updateTitleFx(dt, time) {
    if (currentScreen !== "title") return;
    titleFxCtx.clearRect(0, 0, 1200, 675);
    for (const e of titleEmbers) {
      e.y -= e.vy * dt;
      e.x += (e.vx + Math.sin(time * 2 + e.phase) * 10) * dt;
      if (e.y < -10) { e.y = 685; e.x = Math.random() * 1200; }
      titleFxCtx.save();
      titleFxCtx.globalAlpha = 0.45 + Math.sin(time * 4 + e.phase) * 0.35;
      titleFxCtx.fillStyle = e.color;
      titleFxCtx.beginPath(); titleFxCtx.arc(e.x, e.y, e.r, 0, Math.PI * 2); titleFxCtx.fill();
      titleFxCtx.restore();
    }
  }

  function openHeroHall(initialHeroId) {
    if (initialHeroId) activeHallHeroId = initialHeroId;
    if (currentScreen === "play" && state && state.phase === "playing" && !state.paused) {
      state.paused = true;
      pausedByHeroModal = true;
    } else {
      pausedByHeroModal = false;
    }
    renderHeroHall();
    modalHeroes.classList.remove("hidden");
  }

  function closeHeroHall() {
    modalHeroes.classList.add("hidden");
    if (pausedByHeroModal && state) {
      state.paused = false;
      pausedByHeroModal = false;
    }
    refreshSelectUI();
    if (state) updateHeroHudDom();
  }

  function renderHeroHall() {
    const tabsEl = document.getElementById("hero-tabs");
    tabsEl.innerHTML = "";
    Heroes.HERO_IDS.forEach(hid => {
      const meta = Heroes.HERO_CATALOG[hid];
      const pr = Heroes.getProgress(hid);
      const tab = document.createElement("div");
      tab.className = "hero-tab" + (hid === activeHallHeroId ? " active" : "");
      tab.innerHTML = `
        <img src="${meta.sprite}" alt="${meta.name}" />
        <span>${meta.name.split(" · ")[1]} (Lv.${pr.level})</span>
        ${pr.points > 0 ? `<span class="pt-dot">${pr.points}</span>` : ""}
      `;
      tab.onclick = () => { Sound.click(); activeHallHeroId = hid; renderHeroHall(); };
      tabsEl.appendChild(tab);
    });

    const meta = Heroes.HERO_CATALOG[activeHallHeroId];
    const pr = Heroes.getProgress(activeHallHeroId);
    const req = Heroes.xpRequired(pr.level);
    const isMaxLv = pr.level >= Heroes.MAX_HERO_LEVEL;
    const xpPct = isMaxLv ? 100 : Math.min(100, Math.round((pr.xp / req) * 100));
    const stars = (n) => "★".repeat(n) + "☆".repeat(5 - n);

    document.getElementById("hero-profile-box").innerHTML = `
      <div class="hero-profile-head">
        <img src="${meta.sprite}" alt="${meta.name}" />
        <div>
          <div class="hp-name">${meta.name}</div>
          <div class="hp-role">${meta.role}</div>
          <div class="hp-lv">Lv.${pr.level} / ${Heroes.MAX_HERO_LEVEL} ${isMaxLv ? "(已满级)" : `· XP ${pr.xp}/${req}`}</div>
          <div class="xp-bar"><div class="xp-bar-fill" style="width:${xpPct}%"></div></div>
        </div>
      </div>
      <div class="points-banner">
        <span>⭐ 可用英雄技能点</span>
        <span style="font-size:17px;">${pr.points} 点</span>
      </div>
      <div class="stat-mini-grid">
        <div class="stat-mini">移速 ${stars(meta.stats.speed)}</div>
        <div class="stat-mini">搬运 ${stars(meta.stats.carry)}</div>
        <div class="stat-mini">工坊 ${stars(meta.stats.craft)}</div>
        <div class="stat-mini">威力 ${stars(meta.stats.power)}</div>
      </div>
      <div class="passive-box">
        <strong>核心特性 · ${meta.passiveName}</strong>
        ${meta.passiveDesc}
      </div>
    `;

    const listEl = document.getElementById("skill-tree-list");
    listEl.innerHTML = "";
    meta.skills.forEach(sk => {
      const curLv = pr.skills[sk.id] || 0;
      const isMax = curLv >= sk.maxLv;
      const canAdd = !isMax && pr.points > 0;
      const pipsHtml = Array.from({ length: sk.maxLv }, (_, i) => `<span class="sk-pip ${i < curLv ? "on" : ""}"></span>`).join("");
      const curText = curLv > 0 ? `当前 Lv.${curLv}：${sk.tiers[curLv - 1]}` : "尚未解锁";
      const nextText = !isMax ? ` → 下一级：${sk.tiers[curLv]}` : "（已满级！）";

      const row = document.createElement("div");
      row.className = "skill-row";
      row.innerHTML = `
        <div>
          <div class="sk-head">
            <span class="sk-tag">${sk.slot}</span>
            <span class="sk-name">${sk.name}</span>
            <span class="sk-pips">${pipsHtml}</span>
          </div>
          <div class="sk-desc">${sk.desc}</div>
          <div class="sk-tiers">${curText}${nextText}</div>
        </div>
      `;
      const btn = document.createElement("button");
      btn.className = "c-btn " + (canAdd ? "c-btn-gold" : "c-btn-parchment") + " sk-add-btn";
      btn.disabled = !canAdd;
      btn.textContent = isMax ? "MAX" : "+ 加点";
      btn.onclick = () => {
        if (Heroes.upgradeSkill(activeHallHeroId, sk.id)) {
          Sound.levelup();
          renderHeroHall();
        }
      };
      row.appendChild(btn);
      listEl.appendChild(row);
    });
  }

  function buildDeckGrid() {
    const grid = document.getElementById("deck-grid");
    grid.innerHTML = "";
    ALL_CRITTER_KINDS.forEach(kind => {
      const meta = CRITTER_CATALOG[kind];
      const picked = config.deck.includes(kind);
      const card = document.createElement("div");
      card.className = "deck-card" + (picked ? " picked" : "");
      card.title = meta.desc;
      card.innerHTML = `
        <span class="deck-check">${picked ? "✓" : ""}</span>
        <img src="${meta.sprite}" alt="${meta.name}" />
        <strong>${meta.name}</strong>
        <small>${meta.short} · 限${meta.cap}</small>
      `;
      card.onclick = () => {
        Sound.click();
        if (config.deck.includes(kind)) {
          if (config.deck.length > 1) config.deck = config.deck.filter(k => k !== kind);
        } else if (config.deck.length < MAX_DECK) {
          config.deck.push(kind);
        } else {
          config.deck.shift();
          config.deck.push(kind);
        }
        refreshSelectUI();
      };
      grid.appendChild(card);
    });
  }

  function refreshSelectUI() {
    [1, 2, 3, 4, 5].forEach(sid => {
      const el = document.getElementById(`pin-stars-${sid}`);
      if (el) el.textContent = renderStars(loadBestStars(sid));
    });
    document.querySelectorAll(".map-pin").forEach(pin => {
      pin.classList.toggle("selected", Number(pin.dataset.stage) === config.stage);
    });

    const info = STAGE_INFO[config.stage];
    const curStars = loadBestStars(config.stage);
    document.getElementById("sel-stage-title").textContent = info.title;
    const tagEl = document.getElementById("sel-stage-tag");
    tagEl.textContent = info.tag;
    tagEl.classList.toggle("locked", !info.unlocked);
    document.getElementById("sel-stage-desc").textContent = info.desc;
    const bestText = curStars > 0 ? `最高：${renderStars(curStars)}` : "最高：未通关";
    document.getElementById("sel-stage-meta").innerHTML = `
      <span class="meta-chip">🌊 ${info.wavesLabel}</span>
      <span class="meta-chip">${info.bossLabel}</span>
      <span class="meta-chip">🪙 初始 ${info.startGold}G</span>
      <span class="meta-chip">${bestText}</span>
    `;

    buildDeckGrid();
    document.getElementById("deck-count-label").textContent = `已选 ${config.deck.length} / ${MAX_DECK}`;

    document.querySelectorAll(".opt-card[data-mode]").forEach(el => el.classList.toggle("active", el.dataset.mode === config.mode));
    document.querySelectorAll(".opt-card[data-diff]").forEach(el => el.classList.toggle("active", el.dataset.diff === config.diff));

    const h1Id = Heroes.HERO_IDS[config.p1HeroIdx];
    const h2Id = Heroes.HERO_IDS[config.p2HeroIdx];
    const h1 = Heroes.HERO_CATALOG[h1Id];
    const h2 = Heroes.HERO_CATALOG[h2Id];
    const pr1 = Heroes.getProgress(h1Id);
    const pr2 = Heroes.getProgress(h2Id);

    document.getElementById("img-p1").src = h1.sprite;
    document.getElementById("p1-hero-name").textContent = `P1 · ${h1.name.split(" · ")[1]}`;
    document.getElementById("p1-hero-sub").textContent = `Lv.${pr1.level} · 技能 Q / R`;

    document.getElementById("img-p2").src = h2.sprite;
    document.getElementById("p2-hero-name").textContent = `P2 · ${h2.name.split(" · ")[1]}`;
    document.getElementById("p2-hero-sub").textContent = `Lv.${pr2.level} · 技能 U / O`;
    document.getElementById("slot-p2").classList.toggle("disabled", config.mode === "1p");

    const totalPts = Heroes.HERO_IDS.reduce((acc, id) => acc + Heroes.getProgress(id).points, 0);
    const dotEl = document.getElementById("select-pt-dot");
    dotEl.textContent = String(totalPts);
    dotEl.style.display = totalPts > 0 ? "block" : "none";

    const launchBtn = document.getElementById("btn-launch-game");
    if (!info.unlocked) {
      launchBtn.disabled = true;
      launchBtn.textContent = "🔒 该章节开发中";
    } else if (config.deck.length < 1) {
      launchBtn.disabled = true;
      launchBtn.textContent = "请至少选 1 种防御塔";
    } else {
      launchBtn.disabled = false;
      launchBtn.textContent = config.mode === "2p" ? "⚔️ 双英雄守卫工坊！" : "⚔️ 单英雄挑战工坊！";
    }
  }

  function buildCodex() {
    const entries = [
      { img: "assets/sprites/critter_frog.png", name: "机枪噗噗蛙", desc: "喂浆果补弹。升级扩容至 30 发，Lv.3 金冠自带破甲！" },
      { img: "assets/sprites/critter_dragon.png", name: "喷火胖小龙", desc: "炒辣破甲，过热泼水。Lv.3 连喷 6 发超级火球！" },
      { img: "assets/sprites/critter_slime.png", name: "炼金史莱姆", desc: "喂水寒霜减速、喂辣强酸破甲，升级扩容至 22 发！" },
      { img: "assets/sprites/critter_hedgehog.png", name: "闪电刺猬", desc: "弹射连锁闪电，打减速怪 1.6 倍暴击！Lv.3 自动缓充！" },
      { img: "assets/sprites/critter_greedfrog.png", name: "吞金巨蛙", desc: "空弹自动吞 20G 连轰破甲纯金巨炮，专治金币溢出！" },
      { img: "assets/sprites/critter_turtle.png", name: "瞌睡胖石龟", desc: "卡位拦怪！Lv.2 反伤，Lv.3 自动高速回血！" },
      ...(FEATURE_FLAGS.enableFairyNest ? [{ img: "assets/sprites/prop_fairy.png", name: "自动小精灵", desc: "右岛花 95G/150G 召唤（最多2只），自动灭火喂魔兽！" }] : []),
      ...(FEATURE_FLAGS.enableFeastHorn ? [{ img: "assets/sprites/prop_horn.png", name: "狂欢号角", desc: "左岛 100G 无限吹响：全场满弹灭火+双倍攻速+幼龙回血！" }] : []),
      { img: "assets/sprites/enemy_balloon.png", name: "气球猎人", desc: "飞行单位，直接飞越石龟与桉树，需对空击落！" },
      { img: "assets/sprites/enemy_boar.png", name: "野猪冲锋手", desc: "极速突袭怪，测试石龟卡位与寒霜史莱姆减速！" },
      { img: "assets/sprites/enemy_boss_frost.png", name: "寒霜领主", desc: "第 2 关 Boss！扔冰桶冰封魔兽与锅，按 E/J 砸冰解冻！" },
      { img: "assets/sprites/enemy_boss_paladin.png", name: "黄金圣骑士", desc: "第 3 关 Boss！举起无敌黄金圣盾，需破甲技砸碎！" },
      { img: "assets/sprites/enemy_boss_spore.png", name: "毒孢菇王", desc: "第 4 关 Boss！周期喷撒毒孢召唤极速野猪群！" },
      { img: "assets/sprites/enemy_boss_obsidian.png", name: "黑曜魔龙王", desc: "第 5 关终极 Boss！兼具黑曜龙盾、点火与冰封吐息！" }
    ];
    const grid = document.getElementById("codex-grid");
    grid.innerHTML = "";
    entries.forEach(e => {
      const card = document.createElement("div");
      card.className = "codex-card";
      card.innerHTML = `<img src="${e.img}" alt="${e.name}" /><strong>${e.name}</strong><p>${e.desc}</p>`;
      grid.appendChild(card);
    });
  }

  // Active Stage Geometry (supports arbitrary multi-island & multi-bridge layouts!)
  let activeStage = STAGE_INFO[1];
  let PATH_TOP = activeStage.pathTop;
  let PATH_BOT = activeStage.pathBot;
  let ISLANDS = activeStage.islands;
  let CHASM_ZONES = activeStage.chasmZones;
  let ALTAR_CENTER = activeStage.altarCenter;
  const BABY_DRAGON = { x: 1096, y: 360 };
  let TURRET_PADS = activeStage.turretPads;
  let ROAD_PADS = activeStage.roadPads;
  let STATIONS = activeStage.stations;
  let ALTAR_SLOTS = activeStage.altarSlots;
  let WAVES = activeStage.waves;

  const PERK_POOL = [
    { id: "gold_windfall", title: "🪙 皇家悬赏金袋 (+95G)", desc: "金库立刻进账 95 金币，马上召唤或升满主力魔兽！", apply(s) { s.gold += 95; } },
    { id: "fast_wok", title: "🍳 猛火炼金锅（提速 50%）", desc: "爆炒辣椒从 2.0 秒缩短至 1.0 秒，出锅快如闪电！", apply(s) { s.mods.cookSpeed *= 1.9; } },
    { id: "discount_altar", title: "🏷️ 魔兽工坊八折券", desc: "本局后续所有【召唤魔兽】与【原地升级】费用永久打 8 折！", apply(s) { s.mods.costMult *= 0.8; } },
    { id: "mega_splash", title: "🪣 超级冰水溅射", desc: "冰水泼洒范围扩大 65%，一桶同时降温并扑灭周围所有火！", apply(s) { s.mods.splashRadius *= 1.65; } },
    { id: "swift_boots", title: "👟 疾风护符 + 强力抛投", desc: "全体英雄移速 +20%，隔河抛投飞得更远更稳！", apply(s) { s.mods.speedMult *= 1.2; s.mods.throwDist *= 1.2; } },
    { id: "hero_xp_tome", title: "📘 英雄特训秘籍 (+120 XP)", desc: "出战英雄立即获得大量经验值，快速升级拿 KR 技能点！", apply(s) { s.players.forEach(p => awardHeroXp(p, 120)); } }
  ];

  // ==========================================================================
  // Game State
  // ==========================================================================
  let state = null;
  let nextId = 1;
  const keysDown = new Set();
  const keysJustPressed = new Set();

  function makePlayer(id, heroId, x, y, fx) {
    const meta = Heroes.HERO_CATALOG[heroId];
    return {
      id, heroId,
      name: `P${id}·${meta.name.split(" · ")[1]}`,
      x, y, fx, fy: 0, glideVx: 0, glideVy: 0, moving: false,
      holding: null,
      pouch: null,        // Kangaroo 2nd inventory slot!
      pouchCook: 0,       // Warm-pouch auto-cook progress
      swingAnim: 0,
      stunTimer: 0,
      // Hero skill timers & states
      sk1Cd: 0,
      ultCd: 0,
      awakeTimer: 0,      // Koala drowsiness clock
      sleepTimer: 0,      // Koala sleeping duration
      snoreTick: 0,       // Koala pink dream healing wave tick
      zenTick: 0,         // Capybara hot-spring auto-refill tick
      rageTimer: 0,       // Koala wake-up rage buff
      boostTimer: 0,      // Teammate speed buff (rabbit trail / waking koala)
      boostMult: 1.0,
      wasInChasm: false
    };
  }

  function createInitialState() {
    activeStage = STAGE_INFO[config.stage] || STAGE_INFO[1];
    PATH_TOP = activeStage.pathTop;
    PATH_BOT = activeStage.pathBot;
    ISLANDS = activeStage.islands;
    CHASM_ZONES = activeStage.chasmZones;
    ALTAR_CENTER = activeStage.altarCenter;
    TURRET_PADS = activeStage.turretPads;
    ROAD_PADS = activeStage.roadPads;
    STATIONS = activeStage.stations.filter(st => {
      if (st.type === "gold_fairy" && !FEATURE_FLAGS.enableFairyNest) return false;
      if (st.type === "gold_horn" && !FEATURE_FLAGS.enableFeastHorn) return false;
      return true;
    });
    ALTAR_SLOTS = activeStage.altarSlots;
    WAVES = activeStage.waves;

    const isSolo = config.mode === "1p";
    const diffHp = config.diff === "chill" ? 0.82 : (config.diff === "chaos" ? 1.22 : 1.0);
    const diffHeat = config.diff === "chill" ? 0.78 : (config.diff === "chaos" ? 1.2 : 1.0);
    const maxHp = config.diff === "chill" ? 12 : (config.diff === "chaos" ? 8 : 10);
    const startGold = Math.round(activeStage.startGold * (config.diff === "chill" ? 1.25 : (config.diff === "chaos" ? 0.85 : 1.0)));

    const s = {
      stageId: activeStage.id,
      mode: config.mode, isSolo,
      deck: [...config.deck],
      gold: startGold, enemyHpMult: diffHp,
      phase: "playing", paused: false,
      time: 0, waveIndex: 0, waveTimer: 0, spawnedFlags: [],
      bannerText: WAVES[0].name, bannerSub: WAVES[0].hint, bannerTimer: 4.6,
      baseHp: maxHp, maxBaseHp: maxHp,
      ultEnergy: 0, leverLeftTimer: 0, leverRightTimer: 0, sneezeAnim: 0,
      timeFreezeTimer: 0,
      zenDomainTimer: 0,  // Capybara Ultimate: Absolute Zen Sanctuary!
      zenDomainDps: 0,
      feastTimer: 0,      // Golden Feast Horn 10s overdrive (shelved via FEATURE_FLAGS)
      fairies: [],        // Auto-Helper Fairies (shelved via FEATURE_FLAGS)
      windCooldown: 11.0, windActive: 0, windDir: 1,
      sporeCooldown: 10.0, sporeActive: 0,
      kills: 0,
      bridges: activeStage.bridges.map(b => ({ ...b, broken: false, repair: 100 })),
      shake: 0,
      mods: {
        cookSpeed: 1.0, heatMult: (isSolo ? 0.75 : 1.0) * diffHeat,
        ammoMult: isSolo ? 1.3 : 1.0, splashRadius: 122,
        speedMult: isSolo ? 1.12 : 1.0, throwDist: 1.0, costMult: 1.0, goldMult: 1.0
      },
      takenPerks: new Set(),
      players: [],
      woks: STATIONS.filter(st => st.type === "wok").map(st => ({
        id: st.id, x: st.x, y: st.y, content: null, progress: 0, onFire: false, frozenTimer: 0, cookBoost: 1.0
      })),
      critters: [], looseItems: [], flyingItems: [],
      enemies: [], projectiles: [],
      fxBolts: [], fxWaves: [], fxChains: [], trees: [],
      particles: [], floaters: []
    };

    const h1 = Heroes.HERO_IDS[config.p1HeroIdx];
    const h2 = Heroes.HERO_IDS[config.p2HeroIdx];
    const sp1 = activeStage.spawns[0] || { x: 245, y: 360, fx: 1 };
    const sp2 = activeStage.spawns[1] || { x: 740, y: 360, fx: -1 };
    s.players.push(makePlayer(1, h1, sp1.x, sp1.y, sp1.fx));
    if (!isSolo) s.players.push(makePlayer(2, h2, sp2.x, sp2.y, sp2.fx));

    const firstAttacker = s.deck.find(k => k !== "turtle") || s.deck[0];
    if (firstAttacker === "turtle") s.critters.push(makeCritter("turtle", ROAD_PADS[0].x, ROAD_PADS[0].y, ROAD_PADS[0].id));
    else s.critters.push(makeCritter(firstAttacker, TURRET_PADS[0].x, TURRET_PADS[0].y, TURRET_PADS[0].id));

    return s;
  }

  function makeCritter(kind, x, y, padId = null, spentGold = 0) {
    const st = CRITTER_CATALOG[kind].stats[0];
    const base = {
      id: nextId++, kind, level: 1, x, y, padId, spentGold,
      carriedBy: null, stolenBy: null,
      cooldown: 0, recoil: 0, onFire: false, frozenTimer: 0, bounce: Math.random() * 6.28
    };
    if (kind === "frog") return { ...base, ammo: st.maxAmmo, maxAmmo: st.maxAmmo, spicyTimer: 0 };
    if (kind === "dragon") return { ...base, charges: st.rawChg, chargeType: "raw_chili", heat: 0, overheated: false };
    if (kind === "slime") return { ...base, element: "frost", ammo: st.maxAmmo, maxAmmo: st.maxAmmo };
    if (kind === "hedgehog") return { ...base, ammo: st.maxAmmo, maxAmmo: st.maxAmmo, regenAcc: 0 };
    if (kind === "greedfrog") return { ...base, ammo: st.maxAmmo, maxAmmo: st.maxAmmo };
    return { ...base, hp: st.maxHp, maxHp: st.maxHp, grumpy: false };
  }

  function isCritterLoaded(c) {
    if (!c || c.kind === "turtle") return false;
    if (c.kind === "dragon") return c.charges > 0;
    return c.ammo > 0;
  }

  function countCritter(kind) { return state.critters.filter(c => c.kind === kind).length; }
  function getSummonCost(kind) {
    const meta = CRITTER_CATALOG[kind];
    const owned = countCritter(kind);
    if (owned >= meta.cap) return -1;
    return Math.round(meta.summonCosts[Math.min(owned, meta.summonCosts.length - 1)] * state.mods.costMult);
  }
  function getUpgradeCost(c) {
    if (!c || c.level >= MAX_CRITTER_LEVEL || c.carriedBy || c.stolenBy || !c.padId) return 0;
    return Math.round(CRITTER_CATALOG[c.kind].upgradeCosts[c.level - 1] * state.mods.costMult);
  }
  function getFairyCost() {
    if (state.fairies.length >= 2) return -1;
    return Math.round((state.fairies.length === 0 ? 95 : 150) * state.mods.costMult);
  }
  function getHornCost() {
    return Math.round(100 * state.mods.costMult);
  }

  const dist = (ax, ay, bx, by) => Math.hypot(ax - bx, ay - by);
  const clamp = (v, lo, hi) => Math.max(lo, Math.min(hi, v));

  function addFloater(x, y, text, color = "#fff6e8", size = 15.5) {
    state.floaters.push({ x, y, text, color, size, life: 1.25, maxLife: 1.25 });
  }
  function addParticles(x, y, color, count = 10, speed = 130, radius = 5) {
    for (let i = 0; i < count; i++) {
      const ang = Math.random() * Math.PI * 2;
      const spd = speed * (0.35 + Math.random() * 0.85);
      state.particles.push({
        x, y, vx: Math.cos(ang) * spd, vy: Math.sin(ang) * spd,
        color, r: radius * (0.6 + Math.random() * 0.7),
        life: 0.3 + Math.random() * 0.35, maxLife: 0.65
      });
    }
  }

  function awardHeroXp(p, amount) {
    const res = Heroes.grantXp(p.heroId, amount);
    if (res.leveledUp) {
      Sound.levelup();
      addParticles(p.x, p.y, "#ffd166", 22, 175, 6);
      addFloater(p.x, p.y - 46, `⭐ ${p.name} 升至 Lv.${res.level}！+2 技能点`, "#ffd166", 17);
    }
  }

  function isInAnyIsland(x, y, pad = 18) {
    for (const isl of ISLANDS) {
      if (x >= isl.x1 + pad && x <= isl.x2 - pad && y >= isl.y1 + pad && y <= isl.y2 - pad) return true;
    }
    return false;
  }

  function isInChasm(x, y) {
    if (isInAnyIsland(x, y, 14)) return false;
    for (const cz of CHASM_ZONES) {
      if (x >= cz.x1 - 8 && x <= cz.x2 + 8 && y >= cz.y1 - 8 && y <= cz.y2 + 8) return true;
    }
    return false;
  }

  function clampToNearestIsland(x, y, pad = 22) {
    if (isInAnyIsland(x, y, pad)) return { x, y };
    let bestPt = { x, y }, bestD = Infinity;
    for (const isl of ISLANDS) {
      const cx = clamp(x, isl.x1 + pad, isl.x2 - pad);
      const cy = clamp(y, isl.y1 + pad, isl.y2 - pad);
      const d = dist(x, y, cx, cy);
      if (d < bestD) { bestD = d; bestPt = { x: cx, y: cy }; }
    }
    return bestPt;
  }

  function isWalkable(x, y, p = null) {
    if (isInAnyIsland(x, y, 18)) return true;

    for (const b of state.bridges) {
      if (b.broken) continue;
      if (b.orientation === "v") {
        if (x >= b.x1 + 4 && x <= b.x2 - 4 && y >= b.y1 - 14 && y <= b.y2 + 14) return true;
      } else {
        if (x >= b.x1 - 14 && x <= b.x2 + 14 && y >= b.y1 + 4 && y <= b.y2 - 4) return true;
      }
    }

    // Kangaroo Skill 2 (袋鼠跨河大跳) OR Platypus innate Amphibious Swim: cross any chasm zone even if bridges are broken!
    const canCrossChasm = p && (
      p.heroId === "platypus" ||
      (p.heroId === "kangaroo" && Heroes.getSkillLv("kangaroo", "riverhop") >= 1)
    );
    if (canCrossChasm) {
      for (const cz of CHASM_ZONES) {
        if (x >= cz.x1 - 14 && x <= cz.x2 + 14 && y >= cz.y1 - 14 && y <= cz.y2 + 14) return true;
      }
    }
    return false;
  }

  // ==========================================================================
  // Hero Active Skill (Q / U) & Hero Ultimate Spell (R / O)
  // ==========================================================================
  function doHeroActive(p) {
    if (p.stunTimer > 0 || p.sleepTimer > 0) {
      if (p.sleepTimer > 0) addFloater(p.x, p.y - 34, "Zzz 考拉睡着中无法放技能!", "#ffb3c1", 13.5);
      return;
    }
    if (p.sk1Cd > 0) return;

    if (p.heroId === "koala") {
      const lv = Math.max(1, Heroes.getSkillLv("koala", "lightning"));
      const baseDmg = [140, 220, 320][lv - 1];
      const stunDur = [2.0, 2.4, 2.8][lv - 1];
      const caffLv = Heroes.getSkillLv("koala", "caffeine");
      const rageMult = p.rageTimer > 0 ? (caffLv >= 3 ? 1.7 : (caffLv >= 2 ? 1.4 : 1.2)) : 1.0;
      const dmg = Math.round(baseDmg * rageMult);
      const target = findMostDangerousEnemy();
      if (!target) { addFloater(p.x, p.y - 30, "场上暂无敌人", "#e0d0f5", 13); return; }

      p.sk1Cd = 8.0;
      state.shake = 0.28;
      Sound.thunder();
      state.fxBolts.push({ x: target.x, y: target.y, life: 0.45, maxLife: 0.45 });
      addParticles(target.x, target.y, "#ffd166", 24, 210, 6);
      addFloater(target.x, target.y - 40, `⚡ 桉树天雷! -${dmg}`, "#ffd166", 19);
      for (const e of state.enemies) {
        if (dist(target.x, target.y, e.x, e.y) <= 95) {
          applyDamage(e, dmg, 1.0); // 100% armor pierce!
          e.stunTimer = Math.max(e.stunTimer, stunDur);
          if (e.carryingCritter) { rescueCritter(e.carryingCritter, p); e.carryingCritter = null; }
        }
      }
      awardHeroXp(p, 8);
    } else if (p.heroId === "kangaroo") {
      const lv = Math.max(1, Heroes.getSkillLv("kangaroo", "uppercut"));
      const dmg = [75, 120, 175][lv - 1];
      const kb = [75, 105, 138][lv - 1];
      const stun = [1.6, 2.3, 3.0][lv - 1];
      p.sk1Cd = 7.0;
      p.swingAnim = 0.28;
      state.shake = 0.22;
      Sound.punch();
      const hitX = p.x + p.fx * 48, hitY = p.y + p.fy * 68;
      state.fxWaves.push({ x: hitX, y: hitY, r: 24, maxR: 155, color: "#ff5a36", life: 0.32, maxLife: 0.32 });
      let hitAny = false;
      for (const e of state.enemies) {
        if (dist(p.x, p.y, e.x, e.y) <= 185) {
          hitAny = true;
          applyDamage(e, dmg, 0.7);
          e.stunTimer = Math.max(e.stunTimer, stun);
          if (!e.fleeing) e.x = Math.max(10, e.x - kb);
          if (e.carryingCritter) { rescueCritter(e.carryingCritter, p); e.carryingCritter = null; }
        }
      }
      addFloater(p.x, p.y - 34, hitAny ? "🥊 隔栏重拳击飞!" : "🥊 隔栏重拳!", "#ff7b54", 16);
      awardHeroXp(p, 8);
    } else if (p.heroId === "rabbit") {
      const lv = Math.max(1, Heroes.getSkillLv("rabbit", "carrots"));
      const count = [4, 6, 9][lv - 1];
      const dmg = [38, 52, 68][lv - 1];
      if (state.enemies.length === 0) { addFloater(p.x, p.y - 30, "场上暂无敌人", "#e0d0f5", 13); return; }
      p.sk1Cd = 7.0;
      Sound.magic();
      addFloater(p.x, p.y - 34, `🥕 追踪胡萝卜 ×${count}!`, "#ff9f1c", 16);
      const sorted = [...state.enemies].sort((a, b) => (b.carryingCritter ? 1 : 0) - (a.carryingCritter ? 1 : 0) || a.hp - b.hp);
      for (let i = 0; i < count; i++) {
        const t = sorted[i % sorted.length];
        const spread = (i - (count - 1) / 2) * 14;
        state.projectiles.push({
          kind: "carrot", x: p.x + spread * 0.4, y: p.y - 12 + spread * 0.2,
          tx: t.x, ty: t.y, target: t, speed: 620, dmg, aoe: 0, armorBypass: 0.5, bountyMark: true
        });
      }
      awardHeroXp(p, 8);
    } else if (p.heroId === "capybara") {
      const lv = Math.max(1, Heroes.getSkillLv("capybara", "zen_tea"));
      const r = [210, 260, 320][lv - 1];
      const dmg = [65, 105, 155][lv - 1];
      const slowAmt = [0.45, 0.55, 0.65][lv - 1];
      p.sk1Cd = 8.0;
      Sound.bell();
      state.fxWaves.push({ x: p.x, y: p.y, r: 22, maxR: r, color: "#ffd166", life: 0.48, maxLife: 0.48 });
      addParticles(p.x, p.y, "#80ed99", 20, 175, 5);
      for (const c of state.critters) {
        if (dist(p.x, p.y, c.x, c.y) <= r) {
          c.onFire = false; c.frozenTimer = 0;
          if (c.kind === "dragon") { c.overheated = false; c.heat = 0; if (lv >= 3) c.charges = Math.min(8, c.charges + 2); }
          else if (c.kind === "turtle") { c.hp = Math.min(c.maxHp, c.hp + Math.round(c.maxHp * 0.28)); c.grumpy = false; }
          else if (lv >= 3 && c.maxAmmo) c.ammo = Math.min(c.maxAmmo, c.ammo + 3);
        }
      }
      for (const w of state.woks) {
        if (dist(p.x, p.y, w.x, w.y) <= r) { w.onFire = false; w.frozenTimer = 0; }
      }
      for (const e of state.enemies) {
        if (dist(p.x, p.y, e.x, e.y) <= r) {
          applyDamage(e, dmg, 1.0);
          e.slowTimer = Math.max(e.slowTimer, 4.5);
          e.slowAmt = Math.max(e.slowAmt, slowAmt);
        }
      }
      addFloater(p.x, p.y - 36, "🍊 头顶橘子禅波! 灭火破冰+稳态!", "#ffd166", 16.5);
      awardHeroXp(p, 9);
    } else if (p.heroId === "platypus") {
      const lv = Math.max(1, Heroes.getSkillLv("platypus", "venom_dart"));
      const spyLv = Heroes.getSkillLv("platypus", "bounty_spy");
      const count = [3, 4, 6][lv - 1];
      const dmg = [52, 74, 96][lv - 1];
      if (state.enemies.length === 0) { addFloater(p.x, p.y - 30, "场上暂无敌人", "#e0d0f5", 13); return; }
      p.sk1Cd = spyLv >= 3 ? 5.2 : 6.5;
      Sound.magic();
      addFloater(p.x, p.y - 34, `🦆 剧毒飞镖 ×${count}! 融甲破防!`, "#2dd4bf", 16);
      const sorted = [...state.enemies].sort((a, b) => (b.carryingCritter ? 1 : 0) - (a.carryingCritter ? 1 : 0) || b.x - a.x);
      for (let i = 0; i < count; i++) {
        const t = sorted[i % sorted.length];
        const spread = (i - (count - 1) / 2) * 14;
        state.projectiles.push({
          kind: "venom_dart", x: p.x + spread * 0.35, y: p.y - 10 + spread * 0.2,
          tx: t.x, ty: t.y, target: t, speed: 650, dmg, aoe: 0,
          armorBypass: 1.0, applyAcid: true, statusDur: 5.5,
          spyBonus: [0, 0.3, 0.55, 0.85][spyLv]
        });
      }
      awardHeroXp(p, 9);
    }
  }

  function doHeroUlt(p) {
    if (p.stunTimer > 0 || p.sleepTimer > 0) return;
    if (p.ultCd > 0) return;

    if (p.heroId === "koala") {
      const lv = Heroes.getSkillLv("koala", "giant_tree");
      if (lv <= 0) { addFloater(p.x, p.y - 32, "先去【英雄加点】解锁必杀技!", "#ffd166", 13.5); return; }
      const target = findMostDangerousEnemy();
      if (!target) return;
      p.ultCd = 22.0;
      const dmg = [180, 260, 360][lv - 1];
      const dur = [4.0, 5.5, 7.0][lv - 1];
      state.shake = 0.45;
      Sound.boom(true);
      state.trees.push({ x: target.x, y: target.y, life: dur, maxLife: dur });
      addParticles(target.x, target.y, "#52b788", 26, 200, 7);
      addFloater(target.x, target.y - 46, `🌳 巨型桉树降临! 卡路 ${dur}s`, "#80ed99", 19);
      for (const e of state.enemies) {
        if (dist(target.x, target.y, e.x, e.y) <= 125) {
          applyDamage(e, dmg, 1.0);
          e.stunTimer = Math.max(e.stunTimer, 1.5);
        }
      }
      awardHeroXp(p, 15);
    } else if (p.heroId === "kangaroo") {
      const lv = Heroes.getSkillLv("kangaroo", "punch_storm");
      if (lv <= 0) { addFloater(p.x, p.y - 32, "先去【英雄加点】解锁必杀技!", "#ffd166", 13.5); return; }
      if (state.enemies.length === 0) return;
      p.ultCd = 20.0;
      const count = [6, 9, 12][lv - 1];
      const dmg = [45, 58, 72][lv - 1];
      Sound.punch();
      state.shake = 0.35;
      addFloater(p.x, p.y - 42, `🥊 拳王风暴 ×${count} 连击!!`, "#ff5a36", 19);
      const sorted = [...state.enemies].sort((a, b) => b.x - a.x);
      for (let i = 0; i < count; i++) {
        const t = sorted[i % sorted.length];
        state.projectiles.push({
          kind: "glove", x: p.x + (Math.random() - 0.5) * 30, y: p.y + (Math.random() - 0.5) * 30,
          tx: t.x, ty: t.y, target: t, speed: 660, dmg, aoe: 45, armorBypass: 1.0, knockback: 55
        });
      }
      awardHeroXp(p, 15);
    } else if (p.heroId === "rabbit") {
      const lv = Heroes.getSkillLv("rabbit", "pocketwatch");
      if (lv <= 0) { addFloater(p.x, p.y - 32, "先去【英雄加点】解锁必杀技!", "#ffd166", 13.5); return; }
      p.ultCd = 24.0;
      const dur = [4.0, 5.5, 7.0][lv - 1];
      state.timeFreezeTimer = Math.max(state.timeFreezeTimer, dur);
      Sound.clock();
      state.fxWaves.push({ x: p.x, y: p.y, r: 20, maxR: 700, color: "#ffd166", life: 0.7, maxLife: 0.7 });
      addFloater(600, 290, `⏱️ 爱丽丝怀表！敌军冻结 ${dur}s · 工坊加速翻倍！`, "#ffd166", 21);
      awardHeroXp(p, 15);
    } else if (p.heroId === "capybara") {
      const lv = Heroes.getSkillLv("capybara", "nirvana");
      if (lv <= 0) { addFloater(p.x, p.y - 32, "先去【英雄加点】解锁必杀技!", "#ffd166", 13.5); return; }
      p.ultCd = 24.0;
      const dur = [5.0, 6.5, 8.0][lv - 1];
      const dps = [0, 28, 48][lv - 1];
      state.zenDomainTimer = Math.max(state.zenDomainTimer, dur);
      state.zenDomainDps = Math.max(state.zenDomainDps, dps);
      Sound.win();
      state.fxWaves.push({ x: 600, y: 360, r: 30, maxR: 680, color: "#80ed99", life: 0.75, maxLife: 0.75 });
      for (const c of state.critters) {
        c.onFire = false; c.frozenTimer = 0;
        if (c.kind === "dragon") { c.overheated = false; c.heat = 0; }
        if (c.kind === "turtle") { c.hp = Math.min(c.maxHp, c.hp + Math.round(c.maxHp * 0.4)); c.grumpy = false; }
      }
      for (const w of state.woks) { w.onFire = false; w.frozenTimer = 0; }
      addFloater(600, 285, `🦫 绝对情绪稳定领域 ${dur}s！全图灭火免疫 + 攻速+45%！`, "#80ed99", 20);
      awardHeroXp(p, 15);
    } else if (p.heroId === "platypus") {
      const lv = Heroes.getSkillLv("platypus", "secret_barrage");
      if (lv <= 0) { addFloater(p.x, p.y - 32, "先去【英雄加点】解锁必杀技!", "#ffd166", 13.5); return; }
      const spyLv = Heroes.getSkillLv("platypus", "bounty_spy");
      p.ultCd = spyLv >= 3 ? 16.8 : 21.0;
      const count = [5, 7, 9][lv - 1];
      const dmg = [95, 130, 175][lv - 1];
      Sound.boom(true);
      state.shake = 0.35;
      // Also splashes cooling water over every burning/overheated station!
      for (const c of state.critters) {
        c.onFire = false; if (c.kind === "dragon") { c.overheated = false; c.heat = 0; }
      }
      for (const w of state.woks) w.onFire = false;
      const sorted = [...state.enemies].sort((a, b) => b.x - a.x);
      for (let i = 0; i < count; i++) {
        const t = sorted.length > 0 ? sorted[i % sorted.length] : null;
        if (t) {
          state.projectiles.push({
            kind: "venom_bomb", x: p.x + (Math.random() - 0.5) * 40, y: p.y - 24,
            tx: t.x, ty: t.y, target: t, speed: 540, dmg, aoe: 96,
            armorBypass: 1.0, applyAcid: true, statusDur: 6.0,
            spyBonus: [0, 0.3, 0.55, 0.85][spyLv]
          });
        }
      }
      addFloater(600, 285, `🦆 特工毒水空投 ×${count}!! 全图灭火降温+剧毒轰炸!`, "#2dd4bf", 20);
      awardHeroXp(p, 15);
    }
  }

  function findMostDangerousEnemy() {
    let best = null, bestSc = -1;
    for (const e of state.enemies) {
      const sc = (e.carryingCritter ? 5000 : 0) + (e.kind === "boss" ? 800 : 0) + e.x;
      if (sc > bestSc) { bestSc = sc; best = e; }
    }
    return best;
  }

  // ==========================================================================
  // Player Workshop Actions (with Kangaroo Pouch, Rabbit Hat Trick, Koala Wake-Up!)
  // ==========================================================================
  function tryRabbitDuplicate(p, kind) {
    if (p.heroId !== "rabbit") return;
    const lv = Heroes.getSkillLv("rabbit", "hattrick");
    const prob = [0.25, 0.45, 0.65, 0.85][lv];
    if (Math.random() < prob) {
      const pt = clampToNearestIsland(p.x + (Math.random() - 0.5) * 44, p.y + (Math.random() - 0.5) * 34, 24);
      state.looseItems.push({ x: pt.x, y: pt.y, kind });
      Sound.magic();
      addParticles(p.x, p.y - 10, "#c084fc", 10, 110, 4);
      addFloater(p.x, p.y - 34, "🎩 买一送一!", "#e0aaff", 15);
    }
  }

  function popKangarooPouch(p) {
    if (p.heroId === "kangaroo" && !p.holding && p.pouch) {
      p.holding = { type: "item", kind: p.pouch };
      p.pouch = null;
      p.pouchCook = 0;
    }
  }

  function doPickDrop(p) {
    if (p.stunTimer > 0 || p.sleepTimer > 0) return;

    // Kangaroo Pouch stash when hands are already full!
    if (p.holding && p.heroId === "kangaroo" && !p.pouch) {
      // Check if standing right next to a cooked wok or dispenser to tuck into pouch!
      for (const w of state.woks) {
        if (w.content === "fried_chili" && dist(p.x, p.y, w.x, w.y) < 54) {
          p.pouch = "fried_chili"; p.pouchCook = 0;
          w.content = null; w.progress = 0;
          Sound.pick(); addFloater(p.x, p.y - 28, "🦘 爆炒辣入袋!", "#ffd166", 14);
          return;
        }
      }
      for (const st of STATIONS) {
        if (st.type === "dispenser" && dist(p.x, p.y, st.x, st.y) < 54) {
          p.pouch = st.gives; p.pouchCook = 0;
          Sound.pick(); addFloater(p.x, p.y - 28, "🦘 装进育儿袋!", "#ff9f1c", 14);
          return;
        }
      }
    }

    if (!p.holding) {
      for (const w of state.woks) {
        if (w.content === "fried_chili" && dist(p.x, p.y, w.x, w.y) < 58) {
          p.holding = { type: "item", kind: "fried_chili" };
          w.content = null; w.progress = 0;
          Sound.pick();
          tryRabbitDuplicate(p, "fried_chili");
          return;
        }
      }
      let bestItem = null, bestD = 56;
      for (const it of state.looseItems) {
        const d = dist(p.x, p.y, it.x, it.y);
        if (d < bestD) { bestD = d; bestItem = it; }
      }
      if (bestItem) {
        p.holding = { type: "item", kind: bestItem.kind };
        state.looseItems = state.looseItems.filter(i => i !== bestItem);
        Sound.pick(); return;
      }
      for (const st of STATIONS) {
        if (st.type === "dispenser" && dist(p.x, p.y, st.x, st.y) < 62) {
          p.holding = { type: "item", kind: st.gives };
          Sound.pick();
          if (st.gives !== "ice_water") tryRabbitDuplicate(p, st.gives);
          return;
        }
      }
      let bestC = null, bestCD = 118;
      for (const c of state.critters) {
        if (c.carriedBy || c.stolenBy) continue;
        const reach = c.kind === "turtle" ? 118 : 66;
        const d = dist(p.x, p.y, c.x, c.y);
        if (d < reach && d < bestCD) { bestCD = d; bestC = c; }
      }
      if (bestC) {
        bestC.carriedBy = p.id; bestC.padId = null;
        p.holding = { type: "critter", ref: bestC };
        Sound.pick(); addFloater(p.x, p.y - 26, "抱起魔兽!", "#ffd166", 14);
        return;
      }
      return;
    }

    if (p.holding.type === "item") {
      const kind = p.holding.kind;
      if (kind === "ice_water") {
        const nearConduct = state.critters.find(c => (c.kind === "slime" || c.kind === "hedgehog") && !isCritterLoaded(c) && !c.carriedBy && !c.stolenBy && !c.onFire && dist(p.x + p.fx * 18, p.y + p.fy * 18, c.x, c.y) < 72);
        const didCool = splashWaterAt(p.x + p.fx * 24, p.y + p.fy * 24);
        if (nearConduct) { feedCritter(nearConduct, "ice_water", p); p.holding = null; popKangarooPouch(p); return; }
        if (didCool) { p.holding = null; popKangarooPouch(p); awardHeroXp(p, 4); return; }
      }
      if (kind === "raw_chili") {
        for (const w of state.woks) {
          if (!w.content && !w.onFire && dist(p.x, p.y, w.x, w.y) < 62) {
            w.content = "raw_chili"; w.progress = 0;
            // Koala passive + slowcook bonus!
            w.cookBoost = p.heroId === "koala" ? (1.35 + [0, 0.45, 0.8, 1.2][Heroes.getSkillLv("koala", "slowcook")]) : 1.0;
            p.holding = null; Sound.sizzle();
            addFloater(w.x, w.y - 26, w.cookBoost > 1.3 ? "🐨 考拉神火爆炒!" : "下锅爆炒!", "#ff9f1c", 14);
            awardHeroXp(p, 4);
            popKangarooPouch(p);
            return;
          }
        }
      }
      const feedRes = tryFeedNearbyCritter(p.x + p.fx * 18, p.y + p.fy * 18, kind, 74, p);
      if (feedRes === true) {
        p.holding = null; popKangarooPouch(p); return;
      }
      if (feedRes === "loaded") return;
      const dropPt = clampToNearestIsland(p.x + p.fx * 24, p.y + p.fy * 24, 20);
      state.looseItems.push({ x: dropPt.x, y: dropPt.y, kind });
      p.holding = null; Sound.drop(); popKangarooPouch(p);
      return;
    }

    if (p.holding.type === "critter") {
      const c = p.holding.ref;
      const pads = c.kind === "turtle" ? ROAD_PADS : TURRET_PADS;
      const reach = c.kind === "turtle" ? 124 : 78;
      let bestPad = null, bestD = reach;
      for (const pad of pads) {
        if (state.critters.some(o => o !== c && o.padId === pad.id)) continue;
        const d = dist(p.x, p.y, pad.x, pad.y);
        if (d < bestD) { bestD = d; bestPad = pad; }
      }
      if (bestPad) {
        c.x = bestPad.x; c.y = bestPad.y; c.padId = bestPad.id;
        c.carriedBy = null; p.holding = null; Sound.drop();
        addFloater(c.x, c.y - 26, c.kind === "turtle" ? "石龟卡位!" : "魔兽就位!", "#80ed99", 15);
        popKangarooPouch(p);
        return;
      }
      c.x = p.x; c.y = p.y; c.padId = null; c.carriedBy = null;
      p.holding = null; Sound.drop(); popKangarooPouch(p);
    }
  }

  function doThrow(p) {
    if (p.stunTimer > 0 || p.sleepTimer > 0 || !p.holding) return;
    if (p.holding.type === "critter") {
      addFloater(p.x, p.y - 30, "小魔兽不能乱扔!", "#ff8fab", 13);
      return;
    }
    const kind = p.holding.kind;
    p.holding = null;
    const hMeta = Heroes.HERO_CATALOG[p.heroId];
    const hrLv = p.heroId === "kangaroo" ? Heroes.getSkillLv("kangaroo", "homerun") : 0;
    const hrSpeed = [1.0, 1.25, 1.45, 1.65][hrLv];
    const speed = 660 * hMeta.throwMult * hrSpeed * state.mods.throwDist;
    state.flyingItems.push({
      kind, ownerId: p.id, ownerHero: p.heroId, homerunLv: hrLv,
      x: p.x + p.fx * 18, y: p.y + p.fy * 18,
      vx: p.fx * speed, vy: p.fy * speed,
      t: 0, dur: 0.48
    });
    Sound.toss();
    popKangarooPouch(p);
  }

  function doInteract(p) {
    if (p.stunTimer > 0 || p.sleepTimer > 0) return;
    p.swingAnim = 0.22;

    // 0. WAKE UP SLEEPING KOALA TEAMMATE!
    for (const mate of state.players) {
      if (mate !== p && mate.sleepTimer > 0 && dist(p.x, p.y, mate.x, mate.y) < 76) {
        wakeUpKoala(mate, p);
        return;
      }
    }

    // 1. BONK Sack Poacher (Platypus Tail Slap boosts reach, damage & splash!)
    const tailLv = p.heroId === "platypus" ? Heroes.getSkillLv("platypus", "tail_slap") : 0;
    const bonkReach = tailLv >= 1 ? 192 : 132;
    const bonkDmg = tailLv >= 1 ? 90 : 46;
    const bonkStun = tailLv >= 2 ? 2.6 : 1.65;
    if (tailLv >= 3) splashWaterAt(p.x, p.y);
    let bonked = false;
    for (const e of state.enemies) {
      if (e.kind === "poacher" && dist(p.x, p.y, e.x, e.y) < bonkReach) {
        e.hp -= bonkDmg; e.stunTimer = bonkStun; bonked = true;
        Sound.bonk();
        addParticles(e.x, e.y, "#ffd166", 12, 160, 5);
        addFloater(e.x, e.y - 28, tailLv >= 1 ? "🦆 河狸尾神拍!" : "大木勺拍晕!", "#ffd166", 16);
        if (e.carryingCritter) { rescueCritter(e.carryingCritter, p); e.carryingCritter = null; }
        awardHeroXp(p, 8);
      }
    }
    if (bonked) return;

    // 2. Pull Red Ultimate Lever
    for (const st of STATIONS) {
      if (st.type === "lever" && dist(p.x, p.y, st.x, st.y) < 62) {
        if (state.ultEnergy >= 100) {
          Sound.bell();
          if (st.side === "left") {
            state.leverLeftTimer = 3.6;
            addFloater(st.x, st.y - 28, "左杆拉下! 快拉右杆!", "#ffd166", 15);
            if (state.isSolo) state.leverRightTimer = 3.6;
          } else {
            state.leverRightTimer = 3.6;
            addFloater(st.x, st.y - 28, "右杆拉下! 快拉左杆!", "#ffd166", 15);
            if (state.isSolo) state.leverLeftTimer = 3.6;
          }
          if (state.leverLeftTimer > 0 && state.leverRightTimer > 0) triggerDragonSneeze();
          return;
        } else {
          addFloater(st.x, st.y - 28, `全屏喷嚏充能 ${Math.floor(state.ultEnergy)}%/100%`, "#e0d0f5", 13.5);
          return;
        }
      }
    }

    // 2.5 Smash Frost Keg Ice Cubes on frozen critters or woks!
    for (const c of state.critters) {
      if (c.frozenTimer > 0 && dist(p.x, p.y, c.x, c.y) < 92) {
        c.frozenTimer = 0;
        Sound.bonk();
        addParticles(c.x, c.y, "#90e0ef", 16, 170, 5);
        addFloater(c.x, c.y - 32, "🔨 砸碎冰块解冻!", "#90e0ef", 16);
        awardHeroXp(p, 5);
        return;
      }
    }
    for (const w of state.woks) {
      if (w.frozenTimer > 0 && dist(p.x, p.y, w.x, w.y) < 76) {
        w.frozenTimer = 0;
        Sound.bonk();
        addParticles(w.x, w.y, "#90e0ef", 14, 150, 5);
        addFloater(w.x, w.y - 28, "🔨 锅解冻了!", "#90e0ef", 15);
        return;
      }
    }

    const hurryMult = p.heroId === "rabbit"
      ? [1.0, 1.5, 2.0, 2.5][Heroes.getSkillLv("rabbit", "hurry")]
      : (p.heroId === "platypus" && tailLv >= 2 ? 2.0 : 1.0);

    // 3. Repair any Broken Bridge
    for (const b of state.bridges) {
      const bcx = (b.x1 + b.x2) / 2, bcy = (b.y1 + b.y2) / 2;
      if (b.broken && dist(p.x, p.y, bcx, bcy) < 120) {
        b.repair = Math.min(100, b.repair + 34 * hurryMult);
        Sound.bonk();
        addParticles(bcx, bcy, "#deb887", 10, 120, 4);
        addFloater(bcx, bcy - 24, `敲修断桥 ${Math.round(b.repair)}%`, "#ffe5b4", 15);
        if (b.repair >= 100) {
          b.broken = false;
          addFloater(bcx, bcy - 44, "木桥修好了!", "#80ed99", 18);
          Sound.bell(); awardHeroXp(p, 10);
        }
        return;
      }
    }

    // 4. Repair Stone Turtle
    for (const c of state.critters) {
      if (c.kind === "turtle" && !c.carriedBy && dist(p.x, p.y, c.x, c.y) < 122) {
        if (c.grumpy || c.hp < c.maxHp * 0.78) {
          c.hp = Math.min(c.maxHp, c.hp + Math.round(c.maxHp * 0.42 * hurryMult));
          c.grumpy = false; Sound.bell();
          addParticles(c.x, c.y, "#80ed99", 10, 110, 4);
          addFloater(c.x, c.y - 28, "叮铃铃! 龟壳修好", "#80ed99", 15);
          awardHeroXp(p, 4);
          return;
        }
      }
    }

    // 4.5 Gold-Sink Stations: Golden Feast Horn (Left) & Auto-Helper Fairy Nest (Right) — gated by FEATURE_FLAGS
    for (const st of STATIONS) {
      if (FEATURE_FLAGS.enableFeastHorn && st.type === "gold_horn" && dist(p.x, p.y, st.x, st.y) < 62) {
        const cost = getHornCost();
        if (state.gold < cost) {
          Sound.alert(); addFloater(st.x, st.y - 28, `吹响号角需 ${cost}G!`, "#ffd166", 14); return;
        }
        state.gold -= cost;
        state.feastTimer = Math.max(state.feastTimer, 10.0);
        state.baseHp = Math.min(state.maxBaseHp, state.baseHp + 1);
        Sound.win();
        state.fxWaves.push({ x: st.x, y: st.y, r: 20, maxR: 520, color: "#ffd166", life: 0.6, maxLife: 0.6 });
        for (const c of state.critters) {
          c.onFire = false; c.frozenTimer = 0;
          if (c.kind === "dragon") { c.overheated = false; c.heat = 0; c.charges = Math.max(c.charges, 5); c.chargeType = "fried_chili"; }
          else if (c.kind === "turtle") { c.hp = c.maxHp; c.grumpy = false; }
          else if (c.maxAmmo) c.ammo = c.maxAmmo;
        }
        for (const w of state.woks) { w.onFire = false; w.frozenTimer = 0; }
        addFloater(600, 270, `🎺 黄金狂欢号角! (-${cost}G) 全魔兽满弹+攻速×2+幼龙+1HP!`, "#ffd166", 20);
        awardHeroXp(p, 10);
        return;
      }
      if (FEATURE_FLAGS.enableFairyNest && st.type === "gold_fairy" && dist(p.x, p.y, st.x, st.y) < 62) {
        const cost = getFairyCost();
        if (cost < 0) {
          Sound.alert(); addFloater(st.x, st.y - 28, "自动小精灵已满 (2/2)!", "#c084fc", 14); return;
        }
        if (state.gold < cost) {
          Sound.alert(); addFloater(st.x, st.y - 28, `召唤小精灵需 ${cost}G!`, "#ffd166", 14); return;
        }
        state.gold -= cost;
        state.fairies.push({
          id: nextId++, x: st.x, y: st.y - 14,
          tx: st.x, ty: st.y - 14, actCd: 0.6, phase: Math.random() * 6.28
        });
        Sound.summon();
        addParticles(st.x, st.y, "#c084fc", 20, 160, 5);
        addFloater(st.x, st.y - 34, `✨ 自动投喂小精灵加入! (-${cost}G)`, "#e0aaff", 17);
        awardHeroXp(p, 12);
        return;
      }
    }

    // 4.8 Dismiss / Refund Carried Critter at Summoning Altar (70% Gold Refund!)
    if (p.holding && p.holding.type === "critter" && dist(p.x, p.y, ALTAR_CENTER.x, ALTAR_CENTER.y) < 95) {
      const c = p.holding.ref;
      const refund = Math.max(20, Math.round((c.spentGold || CRITTER_CATALOG[c.kind].summonCosts[0]) * 0.7));
      state.critters = state.critters.filter(o => o !== c);
      p.holding = null;
      state.gold += refund;
      Sound.coin();
      addParticles(p.x, p.y, "#ffd166", 18, 150, 5);
      addFloater(p.x, p.y - 32, `♻️ 遣返退费 +${refund}G!`, "#ffd166", 16);
      popKangarooPouch(p);
      return;
    }

    // 5. Physical Summoning Altar (4 Runes!)
    if (!p.holding) {
      let bestAltar = null, bestAD = 52;
      for (const slot of ALTAR_SLOTS) {
        if (!state.deck[slot.idx]) continue;
        const d = dist(p.x, p.y, slot.x, slot.y);
        if (d < bestAD) { bestAD = d; bestAltar = slot; }
      }
      if (bestAltar) {
        const kind = state.deck[bestAltar.idx];
        if (kind) {
          const cost = getSummonCost(kind);
          const meta = CRITTER_CATALOG[kind];
          if (cost < 0) {
            Sound.alert(); addFloater(bestAltar.x, bestAltar.y - 28, `${meta.name}已达上限(${meta.cap})!`, "#ff8fab", 14);
          } else if (state.gold < cost) {
            Sound.alert(); addFloater(bestAltar.x, bestAltar.y - 28, `金币不足! 需 ${cost}G`, "#ffd166", 14);
          } else {
            state.gold -= cost;
            const nc = makeCritter(kind, p.x, p.y, null, cost);
            nc.carriedBy = p.id; state.critters.push(nc);
            p.holding = { type: "critter", ref: nc };
            Sound.summon();
            addParticles(bestAltar.x, bestAltar.y, "#ffd166", 18, 160, 5);
            addFloater(bestAltar.x, bestAltar.y - 32, `✨ 召唤${meta.name}! -${cost}G`, "#ffd166", 16);
            awardHeroXp(p, 8);
          }
          return;
        }
      }
    }

    // 6. Physical In-Place Upgrade (Scheme B)
    let upgTarget = null, upgD = 122;
    for (const c of state.critters) {
      const cost = getUpgradeCost(c);
      if (cost <= 0) continue;
      const reach = c.kind === "turtle" ? 122 : 76;
      const d = dist(p.x, p.y, c.x, c.y);
      if (d < reach && d < upgD) { upgD = d; upgTarget = c; }
    }
    if (upgTarget) {
      const cost = getUpgradeCost(upgTarget);
      if (state.gold >= cost) {
        state.gold -= cost; upgTarget.spentGold = (upgTarget.spentGold || 0) + cost;
        upgradeCritter(upgTarget); awardHeroXp(p, 12); return;
      } else {
        Sound.alert(); addFloater(upgTarget.x, upgTarget.y - 34, `升级需 ${cost}G`, "#ffd166", 14); return;
      }
    }

    // 7. Fan Wok
    for (const w of state.woks) {
      if (w.content === "raw_chili" && !w.onFire && dist(p.x, p.y, w.x, w.y) < 68) {
        w.progress = Math.min(1, w.progress + 0.35 * hurryMult);
        Sound.sizzle(); addParticles(w.x, w.y - 10, "#ff9f1c", 6, 90, 4); return;
      }
    }
  }

  function wakeUpKoala(koala, waker) {
    koala.sleepTimer = 0;
    koala.awakeTimer = 0;
    const caffLv = Heroes.getSkillLv("koala", "caffeine");
    if (caffLv >= 1) koala.rageTimer = 4.2;
    Sound.bonk();
    addParticles(koala.x, koala.y, "#ffd166", 14, 140, 5);
    if (waker) {
      waker.boostTimer = 2.5; waker.boostMult = 1.25;
      addFloater(koala.x, koala.y - 34, "👋 拍醒考拉! 起床气爆发!", "#ffd166", 16);
      awardHeroXp(waker, 6);
    } else if (caffLv >= 1) {
      addFloater(koala.x, koala.y - 34, "🐨 睡醒起床气狂暴!", "#ff7b54", 15);
    }
  }

  function upgradeCritter(c) {
    c.level += 1;
    const st = CRITTER_CATALOG[c.kind].stats[c.level - 1];
    if (c.kind === "frog" || c.kind === "slime" || c.kind === "hedgehog" || c.kind === "greedfrog") {
      c.maxAmmo = st.maxAmmo; c.ammo = c.maxAmmo;
    } else if (c.kind === "dragon") {
      c.heat = 0; c.overheated = false; c.onFire = false; c.charges = Math.max(c.charges, st.rawChg);
    } else if (c.kind === "turtle") {
      c.maxHp = st.maxHp; c.hp = st.maxHp; c.grumpy = false;
    }
    Sound.levelup();
    addParticles(c.x, c.y, c.level >= 4 ? "#c084fc" : "#ffd166", c.level >= 4 ? 32 : 24, 190, 6);
    addFloater(c.x, c.y - 44, c.level >= 4 ? `💎 传说觉醒 Lv.4！！` : `👑 升至 Lv.${c.level}！`, c.level >= 4 ? "#e0aaff" : "#ffd166", 19);
  }

  function feedCritter(c, kind, feeder = null) {
    // STRICT BINARY RELOAD: Cannot reload while already loaded! Wait until empty!
    if (isCritterLoaded(c)) {
      if (feeder) {
        Sound.alert();
        addFloater(c.x, c.y - 34, "已装弹! 等打空再补", "#ffd166", 13.5);
      }
      return false;
    }

    const st = CRITTER_CATALOG[c.kind].stats[c.level - 1];
    if (feeder) awardHeroXp(feeder, 4);
    if (c.kind === "frog") {
      c.ammo = c.maxAmmo;
      if (kind === "fried_chili") c.spicyTimer = 6.5;
      Sound.chomp(); addParticles(c.x, c.y, "#80ed99", 10, 110, 4);
      addFloater(c.x, c.y - 30, kind === "fried_chili" ? `🔥 狂喷满弹(${c.maxAmmo})!` : `满弹装填(${c.maxAmmo})`, "#80ed99", 14.5);
      return true;
    }
    if (c.kind === "dragon") {
      if (c.overheated || c.onFire || c.frozenTimer > 0) return false;
      const inLavaHot = (activeStage.lavaHeatRight && c.x > 600) || (activeStage.lavaHeatSouth && c.y > 360);
      const lavaMult = inLavaHot ? 1.14 : 1.0;
      let zenHeatMult = state.zenDomainTimer > 0 ? 0 : 1.0;
      for (const pl of state.players) {
        if (pl.heroId === "capybara") {
          const oaLv = Heroes.getSkillLv("capybara", "orange_aura");
          const zr = [175, 185, 235, 285][oaLv];
          if (dist(pl.x, pl.y, c.x, c.y) <= zr) {
            zenHeatMult = Math.min(zenHeatMult, oaLv >= 2 ? 0.45 : (oaLv >= 1 ? 0.65 : 0.72));
          }
        }
      }
      const koalaBonus = (feeder && feeder.heroId === "koala" && kind === "fried_chili") ? Heroes.getSkillLv("koala", "slowcook") : 0;
      if (kind === "fried_chili") {
        c.charges = st.friedChg + koalaBonus;
        c.chargeType = "fried_chili";
        c.heat = Math.min(100, c.heat + 24 * st.heatScale * state.mods.heatMult * lavaMult * zenHeatMult);
        addFloater(c.x, c.y - 30, `🔥 爆炒满装(${c.charges}发)!`, "#ff9f1c", 15);
      } else {
        c.charges = st.rawChg;
        c.chargeType = "raw_chili";
        c.heat = Math.min(100, c.heat + 16 * st.heatScale * state.mods.heatMult * lavaMult * zenHeatMult);
        addFloater(c.x, c.y - 30, `🌶 生辣满装(${c.charges}发)`, "#ffd166", 14);
      }
      Sound.chomp(); addParticles(c.x, c.y, "#ff7b54", 10, 120, 5);
      if (c.heat >= 100) {
        c.overheated = true; c.onFire = true; Sound.alert();
        addFloater(c.x, c.y - 46, "辣上头起火了!!", "#ff4d6d", 17);
      }
      return true;
    }
    if (c.kind === "slime") {
      if (kind === "ice_water") {
        c.element = "frost"; c.ammo = c.maxAmmo; Sound.splash();
        addParticles(c.x, c.y, "#48cae4", 12, 120, 4);
        addFloater(c.x, c.y - 32, `❄️ 寒霜满装(${c.maxAmmo})!`, "#48cae4", 15); return true;
      }
      if (kind === "raw_chili" || kind === "fried_chili") {
        c.element = "acid"; c.ammo = c.maxAmmo; Sound.chomp();
        addParticles(c.x, c.y, "#aacc00", 12, 120, 4);
        addFloater(c.x, c.y - 32, `🧪 强酸满装(${c.maxAmmo})!`, "#aacc00", 15); return true;
      }
      if (kind === "raw_berry") {
        c.ammo = c.maxAmmo; Sound.chomp();
        addParticles(c.x, c.y, "#b59bf7", 8, 100, 4);
        addFloater(c.x, c.y - 30, `泡泡满装(${c.maxAmmo})!`, "#c4afff", 14); return true;
      }
    }
    if (c.kind === "hedgehog") {
      if (kind === "raw_berry" || kind === "ice_water" || kind === "raw_chili" || kind === "fried_chili") {
        c.ammo = c.maxAmmo;
        Sound.magic();
        addParticles(c.x, c.y, "#ffd166", 12, 130, 4);
        addFloater(c.x, c.y - 30, `⚡ 满电充能(${c.maxAmmo})!`, "#ffd166", 14.5);
        return true;
      }
    }
    if (c.kind === "greedfrog") {
      if (kind === "raw_berry" || kind === "raw_chili" || kind === "fried_chili") {
        c.ammo = c.maxAmmo;
        Sound.chomp();
        addParticles(c.x, c.y, "#ffd166", 10, 120, 4);
        addFloater(c.x, c.y - 30, `满装常规弹(${c.maxAmmo})`, "#ffe599", 14);
        return true;
      }
    }
    return false;
  }

  function tryFeedNearbyCritter(x, y, kind, radius, feeder = null) {
    let bestEmpty = null, bestED = radius;
    let nearLoaded = null, bestLD = 60;
    for (const c of state.critters) {
      if (c.carriedBy || c.stolenBy || c.kind === "turtle" || c.frozenTimer > 0) continue;
      if (c.kind === "dragon" && (kind === "raw_berry" || c.overheated || c.onFire)) continue;
      if ((c.kind === "frog" || c.kind === "greedfrog") && kind === "ice_water") continue;
      const d = dist(x, y, c.x, c.y);
      if (!isCritterLoaded(c)) {
        if (d < bestED) { bestED = d; bestEmpty = c; }
      } else if (feeder && d < bestLD) {
        bestLD = d; nearLoaded = c;
      }
    }
    if (bestEmpty) return feedCritter(bestEmpty, kind, feeder);
    if (nearLoaded && feeder) {
      Sound.alert();
      addFloater(nearLoaded.x, nearLoaded.y - 34, "已装弹! 等打空再补", "#ffd166", 13.5);
      return "loaded";
    }
    return false;
  }

  function splashWaterAt(x, y) {
    const r = state.mods.splashRadius;
    let hit = false;
    for (const c of state.critters) {
      if (dist(x, y, c.x, c.y) <= r) {
        if (c.onFire || c.overheated || (c.kind === "dragon" && c.heat > 0)) {
          c.onFire = false;
          if (c.kind === "dragon") { c.overheated = false; c.heat = 0; }
          hit = true; addFloater(c.x, c.y - 32, "冰水降温!", "#48cae4", 16);
        }
      }
    }
    for (const w of state.woks) {
      if (w.onFire && dist(x, y, w.x, w.y) <= r) {
        w.onFire = false; hit = true; addFloater(w.x, w.y - 28, "锅灭火了!", "#48cae4", 15);
      }
    }
    Sound.splash(); addParticles(x, y, "#48cae4", 18, 170, 5);
    return hit;
  }

  function rescueCritter(c, nearPlayer) {
    c.stolenBy = null; c.carriedBy = null;
    const freePad = TURRET_PADS.find(p => !state.critters.some(o => o !== c && o.padId === p.id));
    if (freePad) { c.x = freePad.x; c.y = freePad.y; c.padId = freePad.id; }
    else if (nearPlayer) { c.x = nearPlayer.x; c.y = nearPlayer.y; c.padId = null; }
    else { c.x = 340; c.y = 360; c.padId = null; }
    addFloater(c.x, c.y - 28, "魔兽抢回来了!", "#80ed99", 16);
  }

  function triggerDragonSneeze() {
    state.ultEnergy = 0; state.leverLeftTimer = 0; state.leverRightTimer = 0;
    state.sneezeAnim = 1.6; state.shake = 0.65;
    Sound.sneeze();
    addFloater(BABY_DRAGON.x - 180, BABY_DRAGON.y - 60, "阿——嚏！！全屏龙息清场！！", "#ffd166", 26);
    for (const e of state.enemies) {
      const isB = e.isBoss;
      applyDamage(e, isB ? 300 : 240, 1.0);
      e.stunTimer = Math.max(e.stunTimer, 2.8);
      if (e.carryingCritter) { rescueCritter(e.carryingCritter, null); e.carryingCritter = null; }
      addParticles(e.x, e.y, "#ff9f1c", 14, 190, 6);
    }
    for (const c of state.critters) {
      c.onFire = false; c.frozenTimer = 0; if (c.kind === "dragon") { c.overheated = false; c.heat = 0; }
    }
    for (const w of state.woks) { w.onFire = false; w.frozenTimer = 0; }
  }

  // ==========================================================================
  // Main Simulation Update
  // ==========================================================================
  function spawnEnemy(spec) {
    const path = spec.lane === "top" ? PATH_TOP : PATH_BOT;
    const m = state.enemyHpMult;
    const base = {
      id: "enemy_" + nextId++, kind: spec.kind, lane: spec.lane, path, wp: 1,
      x: path[0].x, y: path[0].y,
      stunTimer: 0, slowTimer: 0, slowAmt: 0, acidTimer: 0, bountyMark: false,
      attackCd: 0, abilityDone: false, carryingCritter: null, fleeing: false, hitFlash: 0
    };
    const mk = (hp, speed, armor, r, dmg, ult, gold, extra = {}) => ({
      ...base, hp: Math.round(hp * m), maxHp: Math.round(hp * m),
      speed, armor, r, damageBase: dmg, ultGain: ult, goldBounty: gold, ...extra
    });
    if (spec.kind === "grunt") state.enemies.push(mk(58, 60, 0, 17, 1, 9, 12));
    else if (spec.kind === "knight") state.enemies.push(mk(170, 39, 0.72, 22, 2, 16, 24));
    else if (spec.kind === "arson") state.enemies.push(mk(74, 56, 0, 18, 1, 12, 16));
    else if (spec.kind === "poacher") state.enemies.push(mk(72, 76, 0, 18, 1, 14, 20));
    else if (spec.kind === "balloon") state.enemies.push(mk(80, 52, 0, 20, 1, 13, 18, { flying: true }));
    else if (spec.kind === "boar") state.enemies.push(mk(98, 94, 0.22, 20, 1, 14, 20));
    else if (spec.kind === "boss") state.enemies.push(mk(820, 26, 0.45, 36, 5, 30, 120, { isBoss: true, snipDone: false }));
    else if (spec.kind === "boss_frost") state.enemies.push(mk(1180, 24, 0.32, 38, 5, 35, 160, { isBoss: true, frostCd: 5.5 }));
    else if (spec.kind === "boss_paladin") state.enemies.push(mk(1650, 22, 0.42, 42, 6, 40, 220, { isBoss: true, shieldCd: 6.0, shieldHp: 0, maxShieldHp: 260 }));
    else if (spec.kind === "boss_spore") state.enemies.push(mk(1820, 22, 0.28, 42, 6, 42, 240, { isBoss: true, sporeCd: 6.5 }));
    else if (spec.kind === "boss_obsidian") state.enemies.push(mk(2750, 20, 0.44, 46, 8, 50, 360, { isBoss: true, shieldCd: 7.0, shieldHp: 0, maxShieldHp: 320, breathCd: 8.5 }));
  }

  function updateGame(dt) {
    if (!state || currentScreen !== "play" || state.paused || state.phase !== "playing") return;

    state.time += dt;
    if (state.shake > 0) state.shake = Math.max(0, state.shake - dt);
    if (state.bannerTimer > 0) state.bannerTimer = Math.max(0, state.bannerTimer - dt);
    if (state.sneezeAnim > 0) state.sneezeAnim = Math.max(0, state.sneezeAnim - dt);
    if (state.timeFreezeTimer > 0) state.timeFreezeTimer = Math.max(0, state.timeFreezeTimer - dt);
    if (state.zenDomainTimer > 0) state.zenDomainTimer = Math.max(0, state.zenDomainTimer - dt);
    if (state.feastTimer > 0) state.feastTimer = Math.max(0, state.feastTimer - dt);
    if (state.leverLeftTimer > 0) state.leverLeftTimer = Math.max(0, state.leverLeftTimer - dt);
    if (state.leverRightTimer > 0) state.leverRightTimer = Math.max(0, state.leverRightTimer - dt);

    // Update Permanent Auto-Helper Fairies (gated by FEATURE_FLAGS)
    if (FEATURE_FLAGS.enableFairyNest) updateFairies(dt);

    // Wave spawn
    const wave = WAVES[state.waveIndex];
    state.waveTimer += dt;
    wave.spawns.forEach((sp, idx) => {
      if (!state.spawnedFlags[idx] && state.waveTimer >= sp.t) {
        state.spawnedFlags[idx] = true;
        spawnEnemy(sp);
      }
    });

    // Update Heroes (Input + Koala Sleep + Kangaroo Warm Pouch + Rabbit Star Trail!)
    const p1 = state.players[0];
    if (p1) {
      let vx = 0, vy = 0;
      if (keysDown.has("KeyW")) vy -= 1;
      if (keysDown.has("KeyS")) vy += 1;
      if (keysDown.has("KeyA")) vx -= 1;
      if (keysDown.has("KeyD")) vx += 1;
      updateHeroPlayer(p1, vx, vy, dt);
      if (keysJustPressed.has("KeyF") || (state.isSolo && keysJustPressed.has("Space"))) doPickDrop(p1);
      if (keysJustPressed.has("KeyG")) doThrow(p1);
      if (keysJustPressed.has("KeyE")) doInteract(p1);
      if (keysJustPressed.has("KeyQ")) doHeroActive(p1);
      if (keysJustPressed.has("KeyR")) doHeroUlt(p1);
    }
    const p2 = state.players[1];
    if (p2) {
      let vx = 0, vy = 0;
      if (keysDown.has("ArrowUp")) vy -= 1;
      if (keysDown.has("ArrowDown")) vy += 1;
      if (keysDown.has("ArrowLeft")) vx -= 1;
      if (keysDown.has("ArrowRight")) vx += 1;
      updateHeroPlayer(p2, vx, vy, dt);
      if (keysJustPressed.has("KeyK") || keysJustPressed.has("Numpad1") || keysJustPressed.has("Comma")) doPickDrop(p2);
      if (keysJustPressed.has("KeyL") || keysJustPressed.has("Numpad2") || keysJustPressed.has("Period")) doThrow(p2);
      if (keysJustPressed.has("KeyJ") || keysJustPressed.has("Numpad3") || keysJustPressed.has("Slash")) doInteract(p2);
      if (keysJustPressed.has("KeyU") || keysJustPressed.has("Numpad0")) doHeroActive(p2);
      if (keysJustPressed.has("KeyO") || keysJustPressed.has("NumpadDecimal")) doHeroUlt(p2);
    }

    // Stage 3 Canyon Wind Gusts (active from waveIndex >= windFromWave)
    if (state.waveIndex >= activeStage.windFromWave) {
      if (state.windActive > 0) {
        state.windActive = Math.max(0, state.windActive - dt);
        for (const it of state.looseItems) {
          const nx = it.x + state.windDir * 52 * dt;
          if (isWalkable(nx, it.y)) it.x = nx;
        }
      } else {
        state.windCooldown -= dt;
        if (state.windCooldown <= 0) {
          state.windActive = 4.2;
          state.windCooldown = 14.5;
          state.windDir = Math.random() < 0.5 ? 1 : -1;
          Sound.alert();
          addFloater(600, 265, state.windDir > 0 ? "🌪️ 峡谷东风来袭 →→" : "🌪️ ←← 峡谷西风来袭", "#ffd166", 19);
        }
      }
    }

    // Stage 4 Bioluminescent Spore Mist (active from waveIndex >= sporeFromWave)
    if (state.waveIndex >= (activeStage.sporeFromWave ?? 99)) {
      if (state.sporeActive > 0) {
        state.sporeActive = Math.max(0, state.sporeActive - dt);
      } else {
        state.sporeCooldown -= dt;
        if (state.sporeCooldown <= 0) {
          state.sporeActive = 5.0;
          state.sporeCooldown = 16.0;
          Sound.alert();
          addFloater(600, 265, "🍄 幽光孢子雾弥漫! 移速略降(卡皮巴拉免疫)", "#c084fc", 18);
        }
      }
    }

    // Woks (Rabbit Alice Pocket-Watch doubles cooking speed; Capybara Zen Sanctuary keeps woks fire/ice-free!)
    const globalCookBoost = state.timeFreezeTimer > 0 ? 2.0 : 1.0;
    for (const w of state.woks) {
      if (state.sporeActive > 0) {
      ctx.save();
      ctx.fillStyle = "rgba(157, 78, 221, 0.14)";
      ctx.fillRect(0, 0, W, H);
      ctx.fillStyle = "rgba(224, 170, 255, 0.55)";
      for (let i = 0; i < 18; i++) {
        const sx = ((i * 137 + state.time * 42) % W);
        const sy = 140 + ((i * 89 + Math.sin(state.time * 2 + i) * 35) % 440);
        ctx.beginPath(); ctx.arc(sx, sy, 3.5 + (i % 3), 0, Math.PI * 2); ctx.fill();
      }
      ctx.restore();
    }
    if (state.zenDomainTimer > 0) { w.onFire = false; w.frozenTimer = 0; }
      if (w.frozenTimer > 0) { w.frozenTimer = Math.max(0, w.frozenTimer - dt); continue; }
      if (w.content === "raw_chili" && !w.onFire) {
        w.progress += (dt / 2.0) * state.mods.cookSpeed * (w.cookBoost || 1.0) * globalCookBoost;
        if (Math.random() < dt * 6) addParticles(w.x, w.y - 12, "#ff9f1c", 1, 48, 3.5);
        if (w.progress >= 1) {
          w.progress = 1; w.content = "fried_chili"; w.cookBoost = 1.0;
          Sound.bell(); addFloater(w.x, w.y - 28, "爆炒出锅!", "#ffd166", 15);
        }
      } else if (w.onFire && Math.random() < dt * 10) {
        addParticles(w.x, w.y - 12, "#ff4d6d", 1, 70, 5);
      }
    }

    // Flying items (incl. Kangaroo Homerun Explosion!)
    const keepFly = [];
    for (const f of state.flyingItems) {
      f.t += dt; f.x += f.vx * dt; f.y += f.vy * dt;
      let consumed = false;

      // Kangaroo Homerun: thrown fried_chili explodes on enemies!
      if (f.ownerHero === "kangaroo" && f.homerunLv >= 1 && f.kind === "fried_chili") {
        const hitE = state.enemies.find(e => dist(f.x, f.y, e.x, e.y) < 50);
        if (hitE) {
          const hdmg = [70, 115, 170][f.homerunLv - 1];
          Sound.boom(true);
          addParticles(hitE.x, hitE.y, "#ff7b54", 18, 180, 6);
          addFloater(hitE.x, hitE.y - 30, `🥊 全垒打爆辣! -${hdmg}`, "#ffd166", 16);
          for (const e of state.enemies) {
            if (dist(hitE.x, hitE.y, e.x, e.y) <= 95) applyDamage(e, hdmg, 1.0);
          }
          consumed = true;
        }
      }

      if (!consumed) {
        for (const p of state.players) {
          if (p.id !== f.ownerId && !p.holding && p.sleepTimer <= 0 && dist(f.x, f.y, p.x, p.y) < 42) {
            p.holding = { type: "item", kind: f.kind };
            Sound.pick(); addFloater(p.x, p.y - 26, "稳稳接住!", "#48cae4", 14);
            consumed = true; break;
          }
        }
      }
      if (!consumed && f.kind === "raw_chili") {
        for (const w of state.woks) {
          if (!w.content && !w.onFire && dist(f.x, f.y, w.x, w.y) < 46) {
            w.content = "raw_chili"; w.progress = 0;
            w.cookBoost = f.ownerHero === "koala" ? (1.35 + [0, 0.45, 0.8, 1.2][Heroes.getSkillLv("koala", "slowcook")]) : 1.0;
            Sound.sizzle(); addFloater(w.x, w.y - 24, "精准入锅!", "#ff9f1c", 14);
            consumed = true; break;
          }
        }
      }
      if (!consumed && f.kind === "ice_water") {
        const hitSlime = state.critters.find(c => (c.kind === "slime" || c.kind === "hedgehog") && !isCritterLoaded(c) && !c.carriedBy && !c.stolenBy && dist(f.x, f.y, c.x, c.y) < 48);
        if (hitSlime) { feedCritter(hitSlime, "ice_water"); splashWaterAt(f.x, f.y); consumed = true; }
      }
      if (!consumed && f.kind !== "ice_water" && tryFeedNearbyCritter(f.x, f.y, f.kind, 48) === true) consumed = true;
      if (!consumed && f.kind === "ice_water") {
        const hitHot = state.critters.some(c => (c.onFire || c.overheated) && dist(f.x, f.y, c.x, c.y) < 52) ||
                       state.woks.some(w => w.onFire && dist(f.x, f.y, w.x, w.y) < 52);
        if (hitHot || f.t >= f.dur) { splashWaterAt(f.x, f.y); consumed = true; }
      }
      if (!consumed && f.t >= f.dur) {
        const landPt = clampToNearestIsland(f.x, f.y, 24);
        state.looseItems.push({ x: landPt.x, y: landPt.y, kind: f.kind });
        Sound.drop(); consumed = true;
      }
      if (!consumed) keepFly.push(f);
    }
    state.flyingItems = keepFly;

    // Critters (with Koala awake aura + Rabbit Star Trail + Capybara Zen Sanctuary!)
    for (const c of state.critters) {
      c.bounce += dt * 4.5;
      if (c.recoil > 0) c.recoil = Math.max(0, c.recoil - dt * 5);
      if (state.sporeActive > 0) {
      ctx.save();
      ctx.fillStyle = "rgba(157, 78, 221, 0.14)";
      ctx.fillRect(0, 0, W, H);
      ctx.fillStyle = "rgba(224, 170, 255, 0.55)";
      for (let i = 0; i < 18; i++) {
        const sx = ((i * 137 + state.time * 42) % W);
        const sy = 140 + ((i * 89 + Math.sin(state.time * 2 + i) * 35) % 440);
        ctx.beginPath(); ctx.arc(sx, sy, 3.5 + (i % 3), 0, Math.PI * 2); ctx.fill();
      }
      ctx.restore();
    }
    if (state.zenDomainTimer > 0) {
        c.onFire = false; c.frozenTimer = 0;
        if (c.kind === "dragon") { c.overheated = false; c.heat = 0; }
      }
      if (c.frozenTimer > 0) { c.frozenTimer = Math.max(0, c.frozenTimer - dt); continue; }
      if (c.carriedBy || c.stolenBy || !c.padId) continue;
      if (c.onFire && Math.random() < dt * 11) addParticles(c.x, c.y - 10, "#ff4d6d", 1, 75, 5);

      let haste = (state.feastTimer > 0 ? 2.0 : 1.0) * (state.zenDomainTimer > 0 ? 1.45 : 1.0);
      for (const pl of state.players) {
        if (pl.heroId === "koala" && pl.sleepTimer <= 0 && dist(pl.x, pl.y, c.x, c.y) < 150) haste *= 1.2;
        if (pl.heroId === "rabbit" && dist(pl.x, pl.y, c.x, c.y) < 150) {
          const stLv = Heroes.getSkillLv("rabbit", "startrail");
          if (stLv > 0) haste *= [1, 1.15, 1.25, 1.38][stLv];
        }
        if (pl.heroId === "capybara" && dist(pl.x, pl.y, c.x, c.y) < 180) {
          const ccLv = Heroes.getSkillLv("capybara", "chill_carry");
          if (ccLv >= 2) haste *= ccLv >= 3 ? 1.24 : 1.12;
        }
      }
      if (c.cooldown > 0) c.cooldown -= dt * haste;

      const st = CRITTER_CATALOG[c.kind].stats[c.level - 1];
      if (c.kind === "turtle") {
        if (st.regen > 0 && !c.grumpy && c.hp < c.maxHp) c.hp = Math.min(c.maxHp, c.hp + st.regen * dt);
      } else if (c.kind === "frog") {
        if (c.spicyTimer > 0) c.spicyTimer -= dt;
        if (c.onFire || c.ammo <= 0 || c.cooldown > 0) continue;
        const target = findEnemyInRange(c.x, c.y, 275);
        if (target) {
          c.ammo -= 1; c.recoil = 1;
          c.cooldown = c.spicyTimer > 0 ? st.cd * 0.56 : st.cd;
          const isSpicy = c.spicyTimer > 0;
          state.projectiles.push({
            kind: isSpicy ? "spicy_seed" : "seed",
            x: c.x, y: c.y - 8, tx: target.x, ty: target.y, target,
            speed: 580, dmg: isSpicy ? Math.round(st.dmg * 1.45) : st.dmg,
            aoe: 0, armorBypass: isSpicy ? 1.0 : st.pierce
          });
          Sound.pop();
        }
      } else if (c.kind === "dragon") {
        const iz = activeStage.iceZone;
        const onIceCool = Boolean(iz && c.x >= iz.x1 - 24 && c.x <= iz.x2 + 24 && c.y >= iz.y1 - 24 && c.y <= iz.y2 + 24);
        const iceCoolBonus = onIceCool ? 1.65 : 1.0;
        if (!c.overheated && c.heat > 0) c.heat = Math.max(0, c.heat - dt * st.coolRate * iceCoolBonus);
        if (c.onFire || c.overheated || c.charges <= 0 || c.cooldown > 0) continue;
        const target = findEnemyInRange(c.x, c.y, 305);
        if (target) {
          c.charges -= 1; c.recoil = 1;
          const isSuper = c.chargeType === "fried_chili";
          c.cooldown = isSuper ? 1.02 : 1.15;
          state.projectiles.push({
            kind: isSuper ? "super_fire" : "raw_fire",
            x: c.x, y: c.y - 10, tx: target.x, ty: target.y, target,
            speed: 450, dmg: isSuper ? st.friedDmg : st.rawDmg,
            aoe: (isSuper ? 105 : 62) * st.aoe, armorBypass: isSuper ? 1.0 : 0
          });
          if (c.charges <= 0) c.chargeType = "raw_chili";
          Sound.pop();
        }
      } else if (c.kind === "slime") {
        if (c.onFire || c.ammo <= 0 || c.cooldown > 0) continue;
        const target = findEnemyInRange(c.x, c.y, 285);
        if (target) {
          c.ammo -= 1; c.recoil = 1; c.cooldown = st.cd;
          const isDual = c.level >= 4;
          state.projectiles.push({
            kind: isDual ? "dual_blob" : (c.element === "acid" ? "acid_blob" : "frost_blob"),
            x: c.x, y: c.y - 8, tx: target.x, ty: target.y, target,
            speed: 440, dmg: st.dmg, aoe: st.aoe,
            armorBypass: (isDual || c.element === "acid") ? 1.0 : 0.25,
            slow: (isDual || c.element === "frost") ? st.slow : 0,
            applyAcid: isDual || c.element === "acid",
            statusDur: st.dur
          });
          Sound.pop();
        }
      } else if (c.kind === "hedgehog") {
        // Lv.3 & Lv.4 slow electrostatic auto-recharge!
        if (st.autoRegen > 0 && c.ammo < c.maxAmmo) {
          c.regenAcc = (c.regenAcc || 0) + st.autoRegen * dt;
          if (c.regenAcc >= 1) { c.ammo = Math.min(c.maxAmmo, c.ammo + 1); c.regenAcc -= 1; }
        }
        if (c.onFire || c.ammo <= 0 || c.cooldown > 0) continue;
        const first = findEnemyInRange(c.x, c.y, 290);
        if (first) {
          c.ammo -= 1; c.recoil = 1; c.cooldown = st.cd;
          Sound.magic();
          const hitSet = new Set([first]);
          const pts = [{ x: c.x, y: c.y - 10 }, { x: first.x, y: first.y }];
          let cur = first;
          for (let step = 1; step < st.chains; step++) {
            let nxt = null, bestD = 185;
            for (const cand of state.enemies) {
              if (hitSet.has(cand) || cand.hp <= 0) continue;
              const d = dist(cur.x, cur.y, cand.x, cand.y);
              if (d < bestD) { bestD = d; nxt = cand; }
            }
            if (!nxt) break;
            hitSet.add(nxt);
            pts.push({ x: nxt.x, y: nxt.y });
            cur = nxt;
          }
          hitSet.forEach(en => {
            const shockBonus = en.slowTimer > 0 ? 1.6 : 1.0; // Frost + Lightning shock crit!
            applyDamage(en, Math.round(st.dmg * shockBonus), 0.55);
            if (shockBonus > 1 && Math.random() < 0.45) addFloater(en.x, en.y - 26, "⚡ 感电暴击!", "#48cae4", 13);
            addParticles(en.x, en.y, "#ffd166", 6, 110, 3.5);
          });
          state.fxChains.push({ pts, life: 0.28, maxLife: 0.28 });
        }
      } else if (c.kind === "greedfrog") {
        if (c.onFire || c.cooldown > 0) continue;
        const target = findEnemyInRange(c.x, c.y, 315);
        if (!target) continue;
        if (c.ammo > 0) {
          c.ammo -= 1; c.recoil = 1; c.cooldown = st.cd;
          state.projectiles.push({
            kind: "seed", x: c.x, y: c.y - 8, tx: target.x, ty: target.y, target,
            speed: 540, dmg: st.berryDmg, aoe: 45, armorBypass: 0.25
          });
          Sound.pop();
        } else if (state.gold >= st.goldCost) {
          // GOLD SINK MAGIC: Automatically eats gold to blast devastating armor-piercing Golden Cannonballs!
          state.gold -= st.goldCost;
          c.recoil = 1; c.cooldown = st.cd;
          state.projectiles.push({
            kind: "gold_cannon", x: c.x, y: c.y - 10, tx: target.x, ty: target.y, target,
            speed: 490, dmg: st.goldDmg, aoe: st.aoe, armorBypass: 1.0
          });
          Sound.coin();
          addFloater(c.x, c.y - 34, `🪙 -${st.goldCost}G 吞金巨炮!`, "#ffd166", 13.5);
        }
      }
    }

    // Giant Eucalyptus Tree Barricades
    for (const tr of state.trees) tr.life -= dt;
    state.trees = state.trees.filter(tr => tr.life > 0);

    // Enemies
    const alive = [];
    for (const e of state.enemies) {
      if (e.hitFlash > 0) e.hitFlash -= dt;
      if (e.slowTimer > 0) e.slowTimer = Math.max(0, e.slowTimer - dt);
      if (e.acidTimer > 0) { e.acidTimer = Math.max(0, e.acidTimer - dt); e.hp -= 12 * dt; }
      if (state.zenDomainTimer > 0 && state.zenDomainDps > 0) { e.hp -= state.zenDomainDps * dt; }

      if (e.hp <= 0) {
        state.kills += 1;
        const markMult = (e.bountyMark ? 1.5 : 1.0) + (e.spyMark || 0);
        const gained = Math.round(e.goldBounty * state.mods.goldMult * markMult);
        state.gold += gained;
        state.ultEnergy = Math.min(100, state.ultEnergy + e.ultGain);
        Sound.coin();
        const tag = e.bountyMark ? " 🥕赏金!" : (e.spyMark > 0 ? " 🦆情报金!" : "");
        addFloater(e.x, e.y - 24, `+${gained}G${tag}`, "#ffd166", 14.5);
        addParticles(e.x, e.y, e.isBoss ? "#ffd166" : "#ff6b8b", e.isBoss ? 34 : 12, 160, 6);
        state.players.forEach(pl => awardHeroXp(pl, e.isBoss ? 50 : 7));
        if (e.carryingCritter) { rescueCritter(e.carryingCritter, null); e.carryingCritter = null; }
        continue;
      }
      if (e.stunTimer > 0) { e.stunTimer -= dt; alive.push(e); continue; }

      // Boss 1 (Bridge-Snipper Crab): snips first intact bridge!
      if (e.kind === "boss" && !e.snipDone && e.x >= 500) {
        e.snipDone = true;
        const intact = state.bridges.find(b => !b.broken);
        if (intact) {
          intact.broken = true; intact.repair = 0; state.shake = 0.5;
          const bcx = (intact.x1 + intact.x2) / 2, bcy = (intact.y1 + intact.y2) / 2;
          Sound.boom(true); addParticles(bcx, bcy, "#c68b59", 26, 200, 7);
          addFloater(bcx, bcy - 44, "✂️ Boss 剪断木桥!! 隔河扔料或走另一座桥!", "#ff4d6d", 19);
          for (const p of state.players) {
            if (p.heroId !== "kangaroo" && p.heroId !== "platypus" && isInChasm(p.x, p.y)) {
              const safe = clampToNearestIsland(p.x, p.y, 26);
              p.x = safe.x; p.y = safe.y;
              addFloater(p.x, p.y - 26, "险些掉下去了!", "#ffd166", 14);
            }
          }
        }
      }

      // Boss 2 (Frost Keg Lord): periodically freezes 2 placed critters/woks in solid ice!
      if (e.kind === "boss_frost" && e.x >= 140) {
        e.frostCd -= dt;
        if (e.frostCd <= 0) {
          e.frostCd = 9.5;
          const targets = [
            ...state.critters.filter(c => c.padId && !c.carriedBy && c.frozenTimer <= 0),
            ...state.woks.filter(w => w.frozenTimer <= 0)
          ].sort(() => Math.random() - 0.5).slice(0, 2);
          if (targets.length > 0) {
            Sound.splash();
            state.fxWaves.push({ x: e.x, y: e.y, r: 20, maxR: 220, color: "#90e0ef", life: 0.45, maxLife: 0.45 });
            targets.forEach(tg => {
              tg.frozenTimer = 5.5;
              tg.onFire = false;
              addParticles(tg.x, tg.y, "#90e0ef", 14, 150, 5);
            });
            addFloater(e.x, e.y - 46, "❄️ 寒霜酒桶冰封! 快按E/J砸冰!", "#90e0ef", 18);
          }
        }
      }

      // Boss 3 & Boss 5: Golden Paladin / Obsidian Dragon Holy Shield!
      if ((e.kind === "boss_paladin" || e.kind === "boss_obsidian") && e.x >= 140 && e.shieldHp <= 0) {
        e.shieldCd -= dt;
        if (e.shieldCd <= 0) {
          e.shieldCd = 12.0;
          e.shieldHp = e.maxShieldHp;
          Sound.bell();
          state.fxWaves.push({ x: e.x, y: e.y, r: 24, maxR: 160, color: "#ffd166", life: 0.45, maxLife: 0.45 });
          addFloater(e.x, e.y - 54, "🛡️ 举起黄金圣盾! 用爆炒/酸/英雄技破盾!", "#ffd166", 19);
        }
      }

      // Boss 4 (Spore King): periodically bursts toxic spores & summons 2 fast Boar chargers!
      if (e.kind === "boss_spore" && e.x >= 130) {
        e.sporeCd -= dt;
        if (e.sporeCd <= 0) {
          e.sporeCd = 9.0;
          Sound.magic();
          state.fxWaves.push({ x: e.x, y: e.y, r: 24, maxR: 210, color: "#c084fc", life: 0.5, maxLife: 0.5 });
          addParticles(e.x, e.y, "#c084fc", 20, 175, 5);
          addFloater(e.x, e.y - 50, "🍄 毒孢菇王喷撒孢子! 召唤野猪群!", "#e0aaff", 18);
          spawnEnemy({ lane: "top", kind: "boar" });
          spawnEnemy({ lane: "bot", kind: "boar" });
        }
      }

      // Boss 5 (Obsidian Dread Dragon): periodically breathes Fire + Frost onto 2 workshop targets!
      if (e.kind === "boss_obsidian" && e.x >= 150) {
        e.breathCd -= dt;
        if (e.breathCd <= 0) {
          e.breathCd = 9.5;
          const targets = [
            ...state.critters.filter(c => c.padId && !c.carriedBy),
            ...state.woks
          ].sort(() => Math.random() - 0.5).slice(0, 2);
          if (targets.length > 0 && state.zenDomainTimer <= 0) {
            Sound.boom(true);
            targets.forEach((tg, i) => {
              if (i === 0) tg.onFire = true;
              else tg.frozenTimer = 4.5;
              addParticles(tg.x, tg.y, i === 0 ? "#ff4d6d" : "#90e0ef", 14, 150, 5);
            });
            addFloater(e.x, e.y - 60, "🐉 黑曜冰火吐息! 快灭火砸冰!", "#ff7b54", 19);
          }
        }
      }

      if (e.kind === "arson" && !e.abilityDone && e.x >= 320 && e.x <= 860) {
        const fireTargets = [
          ...state.woks.filter(w => !w.onFire),
          ...state.critters.filter(c => c.padId && c.kind !== "turtle" && !c.onFire)
        ];
        const nearTarget = fireTargets.find(t => dist(e.x, e.y, t.x, t.y) < 260);
        if (nearTarget) {
          e.abilityDone = true; nearTarget.onFire = true; Sound.alert();
          addParticles(nearTarget.x, nearTarget.y, "#ff4d6d", 14, 140, 5);
          addFloater(nearTarget.x, nearTarget.y - 30, "纵火兵点火了! 快浇冰水!", "#ff4d6d", 16);
        }
      }

      if (e.kind === "poacher" && !e.carryingCritter && !e.fleeing) {
        const victim = state.critters.find(c =>
          c.padId && c.kind !== "turtle" && !c.carriedBy && !c.stolenBy && dist(e.x, e.y, c.x, c.y) < 135
        );
        if (victim) {
          victim.padId = null; victim.stolenBy = e.id;
          e.carryingCritter = victim; e.fleeing = true; Sound.alert();
          addFloater(e.x, e.y - 32, "魔兽被扛走了! 快拍晕偷猎贼!", "#ff4d6d", 17);
        }
      }

      const freezeMult = (state.timeFreezeTimer > 0 ? 0.22 : 1.0) * (state.zenDomainTimer > 0 ? 0.55 : 1.0);
      const spdMult = (e.slowTimer > 0 ? (1 - e.slowAmt) : 1.0) * freezeMult;

      if (e.fleeing) {
        e.x -= e.speed * 0.72 * spdMult * dt;
        if (e.carryingCritter) { e.carryingCritter.x = e.x; e.carryingCritter.y = e.y - 26; }
        if (e.x < -30) {
          if (e.carryingCritter) { rescueCritter(e.carryingCritter, null); e.carryingCritter = null; }
          state.baseHp = Math.max(0, state.baseHp - 1);
          addFloater(140, e.y, "偷猎贼逃跑了! -1 耐受", "#ff4d6d", 16); continue;
        }
        alive.push(e); continue;
      }

      // Blocked by Koala's Giant Eucalyptus Tree (flying balloons & bosses bypass!)
      if (!e.isBoss && !e.flying && state.trees.some(tr => dist(e.x, e.y, tr.x, tr.y) < 58)) {
        alive.push(e); continue;
      }

      // Blocked by Sleepy Stone Turtle (flying balloons & bosses bypass!)
      let blocker = null;
      if (!e.isBoss && !e.flying) {
        for (const c of state.critters) {
          if (c.kind === "turtle" && c.padId && !c.grumpy && !c.carriedBy && c.frozenTimer <= 0 && dist(e.x, e.y, c.x, c.y) < 46) {
            blocker = c; break;
          }
        }
      }
      if (blocker) {
        e.attackCd -= dt * freezeMult;
        if (e.attackCd <= 0) {
          e.attackCd = 0.85;
          blocker.hp -= e.kind === "knight" ? 18 : 11;
          const tst = CRITTER_CATALOG.turtle.stats[blocker.level - 1];
          if (tst.thorns > 0) { e.hp -= tst.thorns; e.hitFlash = 0.1; addFloater(e.x, e.y - 22, `反伤 -${tst.thorns}`, "#80ed99", 12); }
          addParticles(blocker.x, blocker.y, "#ffe5b4", 4, 70, 3);
          if (blocker.hp <= 0) {
            blocker.hp = 0; blocker.grumpy = true; Sound.alert();
            addFloater(blocker.x, blocker.y - 32, "胖石龟罢工了! 快按E/J敲铃!", "#ff8fab", 16);
          }
        }
        alive.push(e); continue;
      }

      const wp = e.path[e.wp];
      const dx = wp.x - e.x, dy = wp.y - e.y, d = Math.hypot(dx, dy);
      if (d < 8) {
        e.wp += 1;
        if (e.wp >= e.path.length) {
          state.baseHp = Math.max(0, state.baseHp - e.damageBase);
          state.shake = 0.35; Sound.alert();
          addFloater(BABY_DRAGON.x - 50, BABY_DRAGON.y - 50, `吵醒幼龙! -${e.damageBase}`, "#ff4d6d", 19);
          continue;
        }
      } else {
        e.x += (dx / d) * e.speed * spdMult * dt;
        e.y += (dy / d) * e.speed * spdMult * dt;
      }
      alive.push(e);
    }
    state.enemies = alive;

    // Projectiles (incl. Rabbit Homing Carrots & Kangaroo Punch Storm Gloves!)
    const keepProj = [];
    for (const pr of state.projectiles) {
      if (pr.target && pr.target.hp > 0) { pr.tx = pr.target.x; pr.ty = pr.target.y; }
      const dx = pr.tx - pr.x, dy = pr.ty - pr.y, d = Math.hypot(dx, dy);
      if (d <= pr.speed * dt + 12) {
        if (pr.aoe > 0) {
          if (pr.kind === "frost_blob" || pr.kind === "acid_blob" || pr.kind === "dual_blob") Sound.splash();
          else if (pr.kind === "glove") Sound.punch();
          else Sound.boom(pr.kind === "super_fire" || pr.kind === "gold_cannon");
          if (pr.kind === "super_fire" || pr.kind === "gold_cannon") state.shake = Math.max(state.shake, 0.16);
          const pCol = pr.kind === "frost_blob" ? "#48cae4"
            : (pr.kind === "acid_blob" ? "#aacc00"
            : (pr.kind === "dual_blob" ? "#c084fc"
            : (pr.kind === "venom_bomb" ? "#2dd4bf"
            : (pr.kind === "gold_cannon" ? "#ffd166"
            : (pr.kind === "glove" ? "#ff4d6d" : "#ff9f1c")))));
          addParticles(pr.tx, pr.ty, pCol, (pr.kind === "super_fire" || pr.kind === "gold_cannon" || pr.kind === "venom_bomb") ? 22 : 12, 175, 5.5);
          for (const e of state.enemies) {
            if (dist(pr.tx, pr.ty, e.x, e.y) <= pr.aoe) {
              applyDamage(e, pr.dmg, pr.armorBypass || 0);
              if (pr.knockback && !e.fleeing) e.x = Math.max(10, e.x - pr.knockback);
              if (pr.slow > 0) { e.slowTimer = Math.max(e.slowTimer, pr.statusDur); e.slowAmt = Math.max(e.slowAmt, pr.slow); }
              if (pr.applyAcid || pr.kind === "acid_blob") e.acidTimer = Math.max(e.acidTimer, pr.statusDur);
              if (pr.spyBonus > 0) e.spyMark = Math.max(e.spyMark || 0, pr.spyBonus);
            }
          }
        } else if (pr.target && pr.target.hp > 0) {
          applyDamage(pr.target, pr.dmg, pr.armorBypass || 0);
          if (pr.bountyMark) pr.target.bountyMark = true;
          if (pr.applyAcid) pr.target.acidTimer = Math.max(pr.target.acidTimer, pr.statusDur || 5.0);
          if (pr.spyBonus > 0) pr.target.spyMark = Math.max(pr.target.spyMark || 0, pr.spyBonus);
          addParticles(pr.tx, pr.ty, pr.kind === "carrot" ? "#ff9f1c" : (pr.kind === "venom_dart" ? "#2dd4bf" : "#80ed99"), 6, 95, 3.5);
        }
      } else {
        pr.x += (dx / d) * pr.speed * dt;
        pr.y += (dy / d) * pr.speed * dt;
        keepProj.push(pr);
      }
    }
    state.projectiles = keepProj;

    // VFX & Particles
    for (const b of state.fxBolts) b.life -= dt;
    state.fxBolts = state.fxBolts.filter(b => b.life > 0);
    for (const wv of state.fxWaves) {
      wv.life -= dt;
      wv.r = wv.maxR * (1 - wv.life / wv.maxLife);
    }
    state.fxWaves = state.fxWaves.filter(w => w.life > 0);
    for (const ch of state.fxChains) ch.life -= dt;
    state.fxChains = state.fxChains.filter(ch => ch.life > 0);
    for (const pt of state.particles) { pt.x += pt.vx * dt; pt.y += pt.vy * dt; pt.vx *= 0.94; pt.vy *= 0.94; pt.life -= dt; }
    state.particles = state.particles.filter(p => p.life > 0);
    for (const fl of state.floaters) { fl.y -= 28 * dt; fl.life -= dt; }
    state.floaters = state.floaters.filter(f => f.life > 0);

    // Check Win / Lose / Next Wave
    if (state.baseHp <= 0) { endGame(false); return; }
    const allSpawned = state.spawnedFlags.filter(Boolean).length === wave.spawns.length;
    if (allSpawned && state.enemies.length === 0) {
      state.gold += wave.bonusGold;
      state.players.forEach(pl => awardHeroXp(pl, 32));
      if (state.waveIndex >= WAVES.length - 1) endGame(true);
      else openUpgradeModal(wave.bonusGold);
    }
    updateHud();
    updateHeroHudDom();
  }

  function updateFairies(dt) {
    for (const f of state.fairies) {
      f.phase += dt * 5;
      f.actCd -= dt;
      // Pick most urgent target: burning/frozen -> overheated dragon -> hungry critter -> hurt turtle!
      let target = state.critters.find(c => c.padId && (c.onFire || c.frozenTimer > 0))
        || state.woks.find(w => w.onFire || w.frozenTimer > 0)
        || state.critters.find(c => c.padId && c.kind === "dragon" && (c.overheated || c.heat > 60))
        || state.critters.find(c => c.padId && c.maxAmmo && c.ammo <= Math.floor(c.maxAmmo * 0.35) && c.kind !== "greedfrog")
        || state.critters.find(c => c.padId && c.kind === "dragon" && c.charges <= 1)
        || state.critters.find(c => c.padId && c.kind === "turtle" && (c.grumpy || c.hp < c.maxHp * 0.7));

      if (target) { f.tx = target.x; f.ty = target.y - 26; }
      else { f.tx = 567 + Math.cos(f.phase * 0.35) * 140; f.ty = 340 + Math.sin(f.phase * 0.5) * 60; }

      const dx = f.tx - f.x, dy = f.ty - f.y, d = Math.hypot(dx, dy);
      if (d > 8) { f.x += (dx / d) * Math.min(d, 260 * dt); f.y += (dy / d) * Math.min(d, 260 * dt); }

      if (target && d < 32 && f.actCd <= 0) {
        f.actCd = 2.6;
        if (target.onFire || target.frozenTimer > 0) {
          target.onFire = false; target.frozenTimer = 0;
          if (target.kind === "dragon") { target.overheated = false; target.heat = 0; }
          addParticles(target.x, target.y, "#48cae4", 12, 120, 4);
          addFloater(target.x, target.y - 34, "✨ 小精灵救场!", "#90e0ef", 13.5);
        } else if (target.kind === "dragon" && target.heat > 50) {
          target.heat = 0; target.overheated = false;
          addParticles(target.x, target.y, "#48cae4", 10, 110, 4);
          addFloater(target.x, target.y - 34, "✨ 小精灵降温!", "#90e0ef", 13);
        } else if (target.kind === "dragon") {
          target.charges += 2;
          addParticles(target.x, target.y, "#ffd166", 8, 100, 3.5);
          addFloater(target.x, target.y - 34, "✨ 小精灵投喂!", "#ffd166", 13);
        } else if (target.kind === "turtle") {
          target.hp = Math.min(target.maxHp, target.hp + Math.round(target.maxHp * 0.35));
          target.grumpy = false;
          addParticles(target.x, target.y, "#80ed99", 10, 100, 4);
          addFloater(target.x, target.y - 34, "✨ 小精灵安抚!", "#80ed99", 13);
        } else if (target.maxAmmo) {
          target.ammo = Math.min(target.maxAmmo, target.ammo + Math.ceil(target.maxAmmo * 0.55));
          addParticles(target.x, target.y, "#c084fc", 8, 100, 3.5);
          addFloater(target.x, target.y - 34, "✨ 小精灵补弹!", "#e0aaff", 13);
        }
      }
    }
  }

  function updateHeroPlayer(p, vx, vy, dt) {
    if (p.swingAnim > 0) p.swingAnim = Math.max(0, p.swingAnim - dt);
    if (p.sk1Cd > 0) p.sk1Cd = Math.max(0, p.sk1Cd - dt);
    if (p.ultCd > 0) p.ultCd = Math.max(0, p.ultCd - dt);
    if (p.rageTimer > 0) p.rageTimer = Math.max(0, p.rageTimer - dt);
    if (p.boostTimer > 0) p.boostTimer = Math.max(0, p.boostTimer - dt);

    // --- KOALA SLEEP MECHANIC ---
    if (p.heroId === "koala") {
      if (p.sleepTimer > 0) {
        // Capybara chill_carry Lv.1+ nearby helps sleeping Koala wake up 2x faster!
        const zenWakeMult = state.players.some(m => m.heroId === "capybara" && Heroes.getSkillLv("capybara", "chill_carry") >= 1 && dist(m.x, m.y, p.x, p.y) < 180) ? 2.0 : 1.0;
        p.sleepTimer -= dt * zenWakeMult;
        p.moving = false;
        // Skill 3: 呼噜美梦波 (heal & cool nearby critters while sleeping!)
        const snoreLv = Heroes.getSkillLv("koala", "snoreheal");
        if (snoreLv >= 1) {
          p.snoreTick += dt;
          if (p.snoreTick >= 0.85) {
            p.snoreTick = 0;
            const r = [170, 220, 280][snoreLv - 1];
            state.fxWaves.push({ x: p.x, y: p.y, r: 16, maxR: r, color: "#ff8fab", life: 0.45, maxLife: 0.45 });
            for (const c of state.critters) {
              if (dist(p.x, p.y, c.x, c.y) <= r) {
                c.onFire = false;
                if (c.kind === "dragon") { c.overheated = false; c.heat = Math.max(0, c.heat - (snoreLv >= 3 ? 45 : 25)); }
                if (snoreLv >= 2 && c.kind === "frog") c.ammo = Math.min(c.maxAmmo, c.ammo + snoreLv);
                if (snoreLv >= 2 && c.kind === "slime") c.ammo = Math.min(c.maxAmmo, c.ammo + 1);
                if (snoreLv >= 2 && c.kind === "turtle") { c.hp = Math.min(c.maxHp, c.hp + 14 * snoreLv); c.grumpy = false; }
              }
            }
            for (const w of state.woks) { if (w.onFire && dist(p.x, p.y, w.x, w.y) <= r) w.onFire = false; }
          }
        }
        if (p.sleepTimer <= 0) wakeUpKoala(p, null);
        return;
      } else {
        const maxAwake = 16 + Heroes.getSkillLv("koala", "caffeine") * 4;
        p.awakeTimer += dt;
        if (p.awakeTimer >= maxAwake) {
          p.sleepTimer = 5.0;
          p.snoreTick = 0;
          Sound.snore();
          addFloater(p.x, p.y - 36, "🐨 考拉困倒大睡! 队友按E/J拍醒!", "#ffb3c1", 16);
          return;
        }
      }
    }

    // --- KANGAROO WARM POUCH AUTO-COOK ---
    if (p.heroId === "kangaroo" && p.pouch === "raw_chili") {
      const wpLv = Heroes.getSkillLv("kangaroo", "warmpouch");
      if (wpLv >= 1) {
        const cookTime = [6.0, 4.2, 2.6][wpLv - 1];
        p.pouchCook += dt / cookTime;
        if (p.pouchCook >= 1) {
          p.pouch = "fried_chili"; p.pouchCook = 0;
          Sound.bell(); addFloater(p.x, p.y - 34, "🦘 育儿袋捂熟爆炒辣!", "#ffd166", 15);
        }
      }
    }

    // --- CAPYBARA PASSIVE ZEN AURA & HOT-SPRING AUTO-REFILL ---
    if (p.heroId === "capybara") {
      const oaLv = Heroes.getSkillLv("capybara", "orange_aura");
      const zr = [175, 185, 235, 285][oaLv];
      for (const c of state.critters) {
        if (dist(p.x, p.y, c.x, c.y) <= zr) {
          if (c.kind === "dragon" && c.heat > 0) c.heat = Math.max(0, c.heat - dt * (8 + oaLv * 5));
          if (oaLv >= 2 && c.kind === "turtle" && !c.grumpy && c.hp < c.maxHp) c.hp = Math.min(c.maxHp, c.hp + 10 * dt);
          if (oaLv >= 3 && c.onFire) { c.onFire = false; if (c.kind === "dragon") { c.overheated = false; c.heat = 0; } }
        }
      }
      if (oaLv >= 3) {
        for (const w of state.woks) { if (w.onFire && dist(p.x, p.y, w.x, w.y) <= zr) w.onFire = false; }
      }
      const hsLv = Heroes.getSkillLv("capybara", "hot_spring");
      if (hsLv >= 1) {
        const interval = [4.5, 3.4, 2.4][hsLv - 1];
        p.zenTick += dt;
        if (p.zenTick >= interval) {
          p.zenTick = 0;
          state.fxWaves.push({ x: p.x, y: p.y, r: 16, maxR: zr * 0.72, color: "#80ed99", life: 0.4, maxLife: 0.4 });
          for (const c of state.critters) {
            if (!c.padId || dist(p.x, p.y, c.x, c.y) > zr) continue;
            if (c.kind === "dragon") {
              c.heat = Math.max(0, c.heat - (hsLv >= 3 ? 45 : 22));
              if (c.overheated && c.heat <= 10) c.overheated = false;
              if (c.charges < 4) c.charges += 1;
            } else if (c.maxAmmo && c.ammo < c.maxAmmo) {
              c.ammo = Math.min(c.maxAmmo, c.ammo + hsLv);
            } else if (c.kind === "turtle" && c.hp < c.maxHp) {
              c.hp = Math.min(c.maxHp, c.hp + 16 * hsLv); c.grumpy = false;
            }
          }
        }
      }
    }

    if (p.stunTimer > 0) { p.stunTimer = Math.max(0, p.stunTimer - dt); p.moving = false; return; }

    p.moving = (vx !== 0 || vy !== 0);
    const meta = Heroes.HERO_CATALOG[p.heroId];
    let spd = meta.baseSpeed * state.mods.speedMult;
    if (p.rageTimer > 0) spd *= 1.38;
    if (p.boostTimer > 0) spd *= p.boostMult;
    if (state.timeFreezeTimer > 0) spd *= 1.75;
    if (p.heroId === "kangaroo" && Heroes.getSkillLv("kangaroo", "warmpouch") >= 3) spd *= 1.15;
    if (p.heroId === "capybara") {
      const ccLv = Heroes.getSkillLv("capybara", "chill_carry");
      if (ccLv >= 2) spd *= ccLv >= 3 ? 1.22 : 1.12;
    }
    if (p.heroId === "platypus") {
      if (Heroes.getSkillLv("platypus", "bounty_spy") >= 2) spd *= 1.1;
      const inChasmSwim = isInChasm(p.x, p.y);
      if (inChasmSwim) {
        const aqLv = Heroes.getSkillLv("platypus", "aqua_dash");
        spd *= [1.0, 1.25, 1.45, 1.65][aqLv];
        if (Math.random() < dt * 12) addParticles(p.x, p.y + 12, "#90e0ef", 1, 45, 3.5);
      }
    }
    if (state.sporeActive > 0 && p.heroId !== "capybara") spd *= 0.78;
    const carryMult = (p.heroId === "capybara" && Heroes.getSkillLv("capybara", "chill_carry") >= 1) ? 1.0 : meta.carryMult;
    if (p.holding && p.holding.type === "critter") spd *= carryMult;

    // Stage 2 Ice Zone: fun smooth ice glide momentum (Capybara is 100% Zen-immune to slipping!)
    const iz = activeStage.iceZone;
    const onIce = Boolean(p.heroId !== "capybara" && iz && p.x >= iz.x1 && p.x <= iz.x2 && p.y >= iz.y1 && p.y <= iz.y2);

    let moveVx = 0, moveVy = 0;
    if (p.moving) {
      const len = Math.hypot(vx, vy);
      vx /= len; vy /= len; p.fx = vx; p.fy = vy;
      moveVx = vx * spd * (onIce ? 1.16 : 1.0);
      moveVy = vy * spd * (onIce ? 1.16 : 1.0);
    }

    if (onIce) {
      const blend = Math.min(1, dt * 5.2);
      p.glideVx += (moveVx - p.glideVx) * blend;
      p.glideVy += (moveVy - p.glideVy) * blend;
      if (Math.hypot(p.glideVx, p.glideVy) > 35 && Math.random() < dt * 8) {
        addParticles(p.x, p.y + 14, "#caf0f8", 1, 30, 3);
      }
    } else {
      p.glideVx = moveVx;
      p.glideVy = moveVy;
    }

    // Stage 3 Canyon Wind gentle horizontal push (Capybara is 100% unbothered by wind!)
    const windPush = (state.windActive > 0 && p.heroId !== "capybara") ? state.windDir * 58 : 0;
    const totalVx = p.glideVx + windPush;
    const totalVy = p.glideVy;

    if (Math.abs(totalVx) > 1 || Math.abs(totalVy) > 1) {
      const nx = p.x + totalVx * dt, ny = p.y + totalVy * dt;
      if (isWalkable(nx, p.y, p)) p.x = nx;
      if (isWalkable(p.x, ny, p)) p.y = ny;

      // Rabbit Star Trail particles + Teammate speed buff
      if (p.moving && p.heroId === "rabbit" && Heroes.getSkillLv("rabbit", "startrail") >= 1) {
        if (Math.random() < dt * 10) addParticles(p.x, p.y + 12, "#e0aaff", 1, 35, 3.5);
        const stLv = Heroes.getSkillLv("rabbit", "startrail");
        for (const mate of state.players) {
          if (mate !== p && dist(p.x, p.y, mate.x, mate.y) < 145) {
            mate.boostTimer = 1.2; mate.boostMult = [1, 1.15, 1.25, 1.38][stLv];
          }
        }
      }

      // Kangaroo River-Hop landing vacuum/cool bonus!
      if (p.heroId === "kangaroo" && Heroes.getSkillLv("kangaroo", "riverhop") >= 1) {
        const inChasmNow = isInChasm(p.x, p.y);
        if (p.wasInChasm && !inChasmNow) {
          const rhLv = Heroes.getSkillLv("kangaroo", "riverhop");
          addParticles(p.x, p.y + 14, "#ffd166", 10, 120, 4);
          if (rhLv >= 2 && !p.pouch) {
            const nearIt = state.looseItems.find(it => dist(p.x, p.y, it.x, it.y) < 110);
            if (nearIt) {
              p.pouch = nearIt.kind;
              state.looseItems = state.looseItems.filter(i => i !== nearIt);
              addFloater(p.x, p.y - 30, "🦘 落地吸料入袋!", "#ffd166", 14);
            }
          }
          if (rhLv >= 3) splashWaterAt(p.x, p.y);
        }
        p.wasInChasm = inChasmNow;
      }

      // Platypus Amphibious Swim landing bonus (auto-grabs free Ice Water + splash cool!)
      if (p.heroId === "platypus") {
        const inChasmNow = isInChasm(p.x, p.y);
        if (p.wasInChasm && !inChasmNow) {
          const aqLv = Heroes.getSkillLv("platypus", "aqua_dash");
          addParticles(p.x, p.y + 12, "#48cae4", 12, 130, 4);
          if (!p.holding) {
            p.holding = { type: "item", kind: "ice_water" };
            Sound.splash();
            addFloater(p.x, p.y - 30, "🦆 上岸自带冰水!", "#90e0ef", 14);
          }
          if (aqLv >= 2) splashWaterAt(p.x, p.y);
          if (aqLv >= 3) {
            for (const c of state.critters) {
              if (c.padId && c.maxAmmo && dist(p.x, p.y, c.x, c.y) < 150) {
                c.ammo = Math.min(c.maxAmmo, c.ammo + 2);
              }
            }
          }
        }
        p.wasInChasm = inChasmNow;
      }
    }

    if (p.holding && p.holding.type === "critter") {
      p.holding.ref.x = p.x + p.fx * 22;
      p.holding.ref.y = p.y + p.fy * 14 - 12;
    }
  }

  function findEnemyInRange(x, y, range) {
    let best = null, bestScore = -1;
    for (const e of state.enemies) {
      if (dist(x, y, e.x, e.y) <= range) {
        const sc = e.carryingCritter ? 99999 : e.x;
        if (sc > bestScore) { bestScore = sc; best = e; }
      }
    }
    return best;
  }

  function applyDamage(e, rawDmg, armorBypass) {
    // Stage 3 Boss: Golden Dragon-Slayer Paladin's Radiant Holy Shield!
    if (e.shieldHp > 0) {
      const isBreaker = armorBypass >= 0.5 || e.acidTimer > 0;
      const shDmg = isBreaker ? Math.round(rawDmg * 2.2) : Math.max(2, Math.round(rawDmg * 0.12));
      e.shieldHp -= shDmg;
      e.hitFlash = 0.08;
      if (!isBreaker && Math.random() < 0.35) {
        addFloater(e.x, e.y - 36, "圣盾免疫! 用爆炒/酸/技能破盾!", "#ffd166", 12);
      }
      if (e.shieldHp <= 0) {
        e.shieldHp = 0;
        e.stunTimer = Math.max(e.stunTimer, 3.5);
        state.gold += 60;
        state.shake = 0.35;
        Sound.boom(true);
        addParticles(e.x, e.y, "#ffd166", 28, 220, 6);
        addFloater(e.x, e.y - 50, "💥 黄金圣盾碎裂!! 眩晕3.5s +60G!", "#ffd166", 19);
      }
      return;
    }

    const effArmor = e.acidTimer > 0 ? 0 : e.armor * (1 - armorBypass);
    const dmg = Math.max(3, Math.round(rawDmg * (1 - effArmor)));
    if (e.armor > 0 && effArmor > 0.45 && Math.random() < 0.35) {
      addFloater(e.x, e.y - 24, "叮当! 需破甲", "#ced4da", 11.5);
    } else if (e.armor > 0 && effArmor <= 0.1) {
      addFloater(e.x, e.y - 28, "破甲重击!", "#ffd166", 13.5);
    }
    e.hp -= dmg; e.hitFlash = 0.11;
  }

  // ==========================================================================
  // Modals & Live HUD Updates
  // ==========================================================================
  function openUpgradeModal(bonusGold) {
    state.phase = "upgrade"; Sound.win();
    const nextWave = WAVES[state.waveIndex + 1];
    document.getElementById("upgrade-title").textContent = `✨ ${WAVES[state.waveIndex].name} 守住！（奖金 +${bonusGold}G）`;
    document.getElementById("upgrade-next-hint").textContent = `下一波 · ${nextWave.name}：${nextWave.hint}`;

    const avail = PERK_POOL.filter(u => u.id === "gold_windfall" || u.id === "hero_xp_tome" || !state.takenPerks.has(u.id));
    const choices = [...avail].sort(() => Math.random() - 0.5).slice(0, 3);
    state.currentChoices = choices;

    const grid = document.getElementById("upgrade-grid");
    grid.innerHTML = "";
    choices.forEach((u, idx) => {
      const card = document.createElement("div");
      card.className = "upgrade-card";
      card.innerHTML = `<div class="u-key">按 [${idx + 1}] 或点击</div><div class="u-title">${u.title}</div><div class="u-desc">${u.desc}</div>`;
      card.onclick = () => chooseUpgrade(idx);
      grid.appendChild(card);
    });
    modalUpgrade.classList.remove("hidden");
  }

  function chooseUpgrade(idx) {
    if (!state || state.phase !== "upgrade") return;
    const chosen = state.currentChoices && state.currentChoices[idx];
    if (!chosen) return;
    chosen.apply(state);
    state.takenPerks.add(chosen.id);
    modalUpgrade.classList.add("hidden");

    state.waveIndex += 1; state.waveTimer = 0; state.spawnedFlags = [];
    state.phase = "playing";
    state.bannerText = WAVES[state.waveIndex].name;
    state.bannerSub = WAVES[state.waveIndex].hint;
    state.bannerTimer = 4.6;
    Sound.bell(); updateHud();
  }

  function endGame(won) {
    state.phase = won ? "won" : "lost";
    modalEnd.classList.remove("hidden");
    const starsEl = document.getElementById("end-stars");
    const titleEl = document.getElementById("end-title");
    const descEl = document.getElementById("end-desc");
    const nextBtn = document.getElementById("btn-end-next");

    if (won) {
      Sound.win();
      const ratio = state.baseHp / state.maxBaseHp;
      const stars = ratio >= 0.8 ? 3 : (ratio >= 0.45 ? 2 : 1);
      saveBestStars(config.stage, stars);
      titleEl.textContent = config.stage === 5 ? "🏆 全 5 关史诗大通关！你是传奇魔兽工坊主！" : `🎉 ${activeStage.shortName} 守卫成功！`;
      starsEl.textContent = renderStars(stars); starsEl.style.color = "#ffd166";
      descEl.textContent = `顶住全部 ${WAVES.length} 波攻势与关底 Boss，共击退 ${state.kills} 名敌人，余款 ${state.gold}G！英雄已获得经验与技能点！`;
      if (nextBtn) nextBtn.style.display = config.stage < 5 ? "inline-flex" : "none";
    } else {
      Sound.alert();
      titleEl.textContent = "😵 工坊沦陷！古龙幼崽被吵醒了";
      starsEl.textContent = "☆☆☆"; starsEl.style.color = "#8d99ae";
      descEl.textContent = `坚持到第 ${state.waveIndex + 1} / ${WAVES.length} 波，击退 ${state.kills} 名敌人。提示：多去英雄殿堂点技能，善用 Q/U 主动技和右岛召唤祭坛！`;
      if (nextBtn) nextBtn.style.display = "none";
    }
    updateHud();
  }

  function updateHud() {
    if (!state) return;
    hudGold.textContent = `${state.gold}G`;
    hudWave.textContent = `${state.waveIndex + 1} / ${WAVES.length}`;
    hudHp.textContent = `${state.baseHp} / ${state.maxBaseHp}`;
    const pct = Math.floor(state.ultEnergy);
    hudUlt.textContent = pct >= 100 ? "100% 拉红杆!" : `${pct}%`;
    hudUltChip.classList.toggle("ult-ready", pct >= 100);
    hudKills.textContent = String(state.kills);
  }

  function updateHeroHudDom() {
    if (!state) return;
    [0, 1].forEach(idx => {
      const card = document.getElementById(`hero-hud-p${idx + 1}`);
      const p = state.players[idx];
      if (!p) { card.classList.add("hidden"); return; }
      card.classList.remove("hidden");
      const meta = Heroes.HERO_CATALOG[p.heroId];
      const pr = Heroes.getProgress(p.heroId);
      const sk1Key = idx === 0 ? "Q" : "U";
      const ultKey = idx === 0 ? "R" : "O";
      const ultSkill = meta.skills[4];
      const ultLv = Heroes.getSkillLv(p.heroId, ultSkill.id);

      document.getElementById(`hh-img-${idx + 1}`).src = (p.heroId === "koala" && p.sleepTimer > 0) ? meta.sleepSprite : meta.sprite;
      document.getElementById(`hh-name-${idx + 1}`).textContent = `${p.name} · Lv.${pr.level}${pr.points > 0 ? ` (+${pr.points}点)` : ""}`;

      const sk1El = document.getElementById(`hh-sk1-${idx + 1}`);
      sk1El.textContent = p.sk1Cd <= 0 ? `${sk1Key} ${meta.skills[0].name}` : `${sk1Key} ${Math.ceil(p.sk1Cd)}s`;
      sk1El.className = "hh-pill" + (p.sk1Cd <= 0 ? " ready" : "");

      const ultEl = document.getElementById(`hh-ult-${idx + 1}`);
      if (ultLv <= 0) {
        ultEl.textContent = `${ultKey} 必杀(未点)`;
        ultEl.className = "hh-pill locked";
      } else if (p.ultCd <= 0) {
        ultEl.textContent = `${ultKey} ${ultSkill.name}`;
        ultEl.className = "hh-pill ready";
      } else {
        ultEl.textContent = `${ultKey} ${Math.ceil(p.ultCd)}s`;
        ultEl.className = "hh-pill";
      }

      const trEl = document.getElementById(`hh-trait-${idx + 1}`);
      if (p.heroId === "koala") {
        if (p.sleepTimer > 0) { trEl.textContent = `💤 睡着 ${p.sleepTimer.toFixed(1)}s`; trEl.className = "hh-pill sleep"; }
        else {
          const left = Math.max(0, 16 + Heroes.getSkillLv("koala", "caffeine") * 4 - p.awakeTimer);
          trEl.textContent = `清醒 ${Math.ceil(left)}s`; trEl.className = "hh-pill";
        }
      } else if (p.heroId === "kangaroo") {
        const pMap = { raw_berry: "浆果", raw_chili: "生辣", fried_chili: "爆炒辣", ice_water: "冰水" };
        trEl.textContent = `袋:${p.pouch ? pMap[p.pouch] : "空"}`; trEl.className = "hh-pill";
      } else if (p.heroId === "capybara") {
        trEl.textContent = state.zenDomainTimer > 0 ? `♨️ 领域 ${Math.ceil(state.zenDomainTimer)}s` : "🍊 情绪稳定";
        trEl.className = "hh-pill" + (state.zenDomainTimer > 0 ? " ready" : "");
      } else if (p.heroId === "platypus") {
        const inSwim = isInChasm(p.x, p.y);
        trEl.textContent = inSwim ? "🌊 潜水中" : "🦆 自由游河";
        trEl.className = "hh-pill" + (inSwim ? " ready" : "");
      } else {
        const prob = [25, 45, 65, 85][Heroes.getSkillLv("rabbit", "hattrick")];
        trEl.textContent = `🎩 复制${prob}%`; trEl.className = "hh-pill";
      }
    });
  }

  // ==========================================================================
  // Battlefield Rendering (with Koala Lightning, Giant Trees & Pocket Watch VFX!)
  // ==========================================================================
  function drawBattlefield() {
    if (currentScreen !== "play" || !state) return;
    ctx.save();
    if (state.shake > 0) {
      const mag = state.shake * 14;
      ctx.translate((Math.random() - 0.5) * mag, (Math.random() - 0.5) * mag);
    }

    drawBackdropAndBridge();
    drawPads();
    drawStationsAndAltar();
    drawLooseItems();
    drawTrees();
    drawCritters();
    drawEnemies();
    drawPlayers();
    if (FEATURE_FLAGS.enableFairyNest) drawFairies();
    drawFlyingItems();
    drawProjectiles();
    Art.drawBabyDragon(ctx, BABY_DRAGON.x, BABY_DRAGON.y, state.baseHp, state.maxBaseHp, state.time, state.sneezeAnim);
    drawHeroFx();
    drawParticles();
    drawFloaters();
    drawSneezeBeam();
    drawTimeFreezeOverlay();
    drawWaveBanner();

    ctx.restore();
  }

  function drawBackdropAndBridge() {
    if (Art.isReady(activeStage.mapKey)) ctx.drawImage(Art.images[activeStage.mapKey], 0, 0, W, H);
    else { ctx.fillStyle = "#2b4a3a"; ctx.fillRect(0, 0, W, H); }

    const t = state.time;

    // Stage 2 Glistening Ice Patch on Left Island!
    if (activeStage.iceZone) {
      const iz = activeStage.iceZone;
      ctx.save();
      ctx.fillStyle = "rgba(180, 238, 255, 0.22)";
      ctx.strokeStyle = "rgba(144, 224, 239, 0.65)";
      ctx.lineWidth = 2.5;
      Art.roundRect(ctx, iz.x1, iz.y1, iz.x2 - iz.x1, iz.y2 - iz.y1, 14);
      ctx.fill(); ctx.stroke();
      ctx.fillStyle = "rgba(255, 255, 255, 0.55)";
      ctx.font = "900 11px 'Microsoft YaHei'";
      ctx.textAlign = "center";
      ctx.fillText("❄️ 冰晶滑地 (火龙散热更快)", (iz.x1 + iz.x2) / 2, iz.y2 - 8);
      ctx.restore();
    }

    // Chasm ambient animation (Water ripples / Molten lava glow / Canyon mist)
    if (activeStage.chasmType === "lava") {
      ctx.fillStyle = "rgba(255, 235, 130, 0.55)";
      for (let i = 0; i < 6; i++) {
        const ly = 230 + ((i * 44 + t * 28) % 255);
        const lr = 4 + Math.sin(t * 5 + i) * 2.5;
        ctx.beginPath(); ctx.arc(556 + Math.sin(i * 2.3) * 18, ly, lr, 0, Math.PI * 2); ctx.fill();
      }
    } else if (activeStage.chasmType === "water") {
      ctx.strokeStyle = "rgba(202, 240, 248, 0.45)";
      ctx.lineWidth = 2.6; ctx.lineCap = "round";
      for (let i = 0; i < 6; i++) {
        const wy = 230 + ((i * 46 + t * 44) % 260);
        ctx.beginPath(); ctx.moveTo(548, wy); ctx.quadraticCurveTo(568, wy + 6, 588, wy); ctx.stroke();
      }
    }

    // Draw ALL Stage Bridges (Horizontal AND Vertical orientations supported cleanly!)
    for (const b of state.bridges) {
      const bcx = (b.x1 + b.x2) / 2, bcy = (b.y1 + b.y2) / 2;
      const isV = b.orientation === "v";
      if (!b.broken) {
        ctx.fillStyle = "rgba(18, 10, 30, 0.36)";
        Art.roundRect(ctx, b.x1 + 5, b.y1 + 6, b.x2 - b.x1 - 8, b.y2 - b.y1 - 4, 8); ctx.fill();
        ctx.fillStyle = activeStage.chasmType === "canyon" ? "#b0723b" : (activeStage.id === 5 ? "#7a5248" : "#c68642");
        ctx.strokeStyle = INK; ctx.lineWidth = 3.5;
        Art.roundRect(ctx, b.x1, b.y1, b.x2 - b.x1, b.y2 - b.y1, 7); ctx.fill(); ctx.stroke();
        ctx.strokeStyle = activeStage.id === 5 ? "#3f2622" : "#7a4a1e"; ctx.lineWidth = 2.5;
        if (isV) {
          for (let y = b.y1 + 16; y < b.y2 - 8; y += 18) {
            ctx.beginPath(); ctx.moveTo(b.x1 + 3, y); ctx.lineTo(b.x2 - 3, y); ctx.stroke();
          }
          ctx.strokeStyle = "#f4d58d"; ctx.lineWidth = 3.5;
          ctx.beginPath();
          ctx.moveTo(b.x1 + 5, b.y1 + 4); ctx.lineTo(b.x1 + 5, b.y2 - 4);
          ctx.moveTo(b.x2 - 5, b.y1 + 4); ctx.lineTo(b.x2 - 5, b.y2 - 4);
          ctx.stroke();
        } else {
          for (let x = b.x1 + 18; x < b.x2 - 8; x += 18) {
            ctx.beginPath(); ctx.moveTo(x, b.y1 + 3); ctx.lineTo(x, b.y2 - 3); ctx.stroke();
          }
          ctx.strokeStyle = "#f4d58d"; ctx.lineWidth = 3.5;
          ctx.beginPath();
          ctx.moveTo(b.x1 + 4, b.y1 + 5); ctx.lineTo(b.x2 - 4, b.y1 + 5);
          ctx.moveTo(b.x1 + 4, b.y2 - 5); ctx.lineTo(b.x2 - 4, b.y2 - 5);
          ctx.stroke();
        }
      } else {
        ctx.fillStyle = "#9c6630"; ctx.strokeStyle = INK; ctx.lineWidth = 3;
        if (isV) {
          ctx.fillRect(b.x1 + 6, b.y1, b.x2 - b.x1 - 12, 22); ctx.strokeRect(b.x1 + 6, b.y1, b.x2 - b.x1 - 12, 22);
          ctx.fillRect(b.x1 + 6, b.y2 - 22, b.x2 - b.x1 - 12, 22); ctx.strokeRect(b.x1 + 6, b.y2 - 22, b.x2 - b.x1 - 12, 22);
        } else {
          ctx.fillRect(b.x1, b.y1 + 6, 24, b.y2 - b.y1 - 12); ctx.strokeRect(b.x1, b.y1 + 6, 24, b.y2 - b.y1 - 12);
          ctx.fillRect(b.x2 - 24, b.y1 + 6, 24, b.y2 - b.y1 - 12); ctx.strokeRect(b.x2 - 24, b.y1 + 6, 24, b.y2 - b.y1 - 12);
        }
        Art.drawBubble(ctx, bcx, bcy - 14, "断桥! 隔河扔!", "#d90429");
        Art.drawBubble(ctx, bcx, bcy + 16, `按E/J修 ${Math.round(b.repair)}%`, "#b05b00");
      }
    }
  }

  function drawPads() {
    for (const p of TURRET_PADS) {
      ctx.fillStyle = "rgba(30, 19, 38, 0.36)";
      ctx.beginPath(); ctx.arc(p.x, p.y + 3, 27, 0, Math.PI * 2); ctx.fill();
      ctx.fillStyle = "rgba(255, 240, 200, 0.42)"; ctx.strokeStyle = "#5c3b21"; ctx.lineWidth = 2.8;
      ctx.beginPath(); ctx.arc(p.x, p.y, 24, 0, Math.PI * 2); ctx.fill(); ctx.stroke();
      ctx.strokeStyle = "#ffd166"; ctx.lineWidth = 2; ctx.setLineDash([5, 5]);
      ctx.beginPath(); ctx.arc(p.x, p.y, 18, 0, Math.PI * 2); ctx.stroke(); ctx.setLineDash([]);
    }
    for (const p of ROAD_PADS) {
      ctx.fillStyle = "rgba(128, 237, 153, 0.25)"; ctx.strokeStyle = "#80ed99"; ctx.lineWidth = 3;
      ctx.setLineDash([6, 4]); ctx.beginPath(); ctx.arc(p.x, p.y, 23, 0, Math.PI * 2); ctx.fill(); ctx.stroke(); ctx.setLineDash([]);
      ctx.font = "900 10.5px 'Microsoft YaHei'"; ctx.textAlign = "center"; ctx.strokeStyle = INK; ctx.lineWidth = 3;
      ctx.strokeText("石龟卡位", p.x, p.y + 4); ctx.fillStyle = "#fff8eb"; ctx.fillText("石龟卡位", p.x, p.y + 4);
    }
  }

  function drawStationsAndAltar() {
    ctx.save();
    ctx.fillStyle = "rgba(90, 24, 154, 0.22)"; ctx.strokeStyle = "rgba(255, 209, 102, 0.78)";
    ctx.lineWidth = 2.5; ctx.setLineDash([7, 5]);
    ctx.beginPath(); ctx.ellipse(ALTAR_CENTER.x, ALTAR_CENTER.y, 76, 68, 0, 0, Math.PI * 2); ctx.fill(); ctx.stroke(); ctx.setLineDash([]);
    ctx.font = "900 11px 'Microsoft YaHei'"; ctx.textAlign = "center"; ctx.strokeStyle = INK; ctx.lineWidth = 3;
    const carryingCritter = state.players.some(p => p.holding && p.holding.type === "critter" && dist(p.x, p.y, ALTAR_CENTER.x, ALTAR_CENTER.y) < 120);
    const altarTitle = carryingCritter ? "♻️ 按E/J遣返退70%钱" : "✨ 4格召唤祭坛 (E/J)";
    ctx.strokeText(altarTitle, ALTAR_CENTER.x, ALTAR_CENTER.y - 72); ctx.fillStyle = carryingCritter ? "#80ed99" : "#ffd166"; ctx.fillText(altarTitle, ALTAR_CENTER.x, ALTAR_CENTER.y - 72);
    ctx.restore();

    for (const slot of ALTAR_SLOTS) {
      const kind = state.deck[slot.idx]; if (!kind) continue;
      const meta = CRITTER_CATALOG[kind];
      const owned = countCritter(kind);
      const cost = getSummonCost(kind);
      const maxed = cost < 0;
      const canBuy = !maxed && state.gold >= cost;

      ctx.save();
      if (canBuy) {
        ctx.strokeStyle = "#ffd166"; ctx.lineWidth = 2.8;
        ctx.beginPath(); ctx.arc(slot.x, slot.y, 28 + Math.sin(state.time * 7 + slot.idx) * 2.2, 0, Math.PI * 2); ctx.stroke();
      }
      ctx.fillStyle = maxed ? "#495057" : (canBuy ? "#4a1c7a" : "#2e1f3d");
      ctx.strokeStyle = INK; ctx.lineWidth = 3;
      ctx.beginPath(); ctx.arc(slot.x, slot.y, 24, 0, Math.PI * 2); ctx.fill(); ctx.stroke();
      Art.drawSprite(ctx, "critter_" + kind, slot.x, slot.y - 2, 38, 38, { alpha: maxed ? 0.45 : (canBuy ? 1.0 : 0.72) });
      ctx.fillStyle = maxed ? "#d90429" : "#1e1326"; ctx.strokeStyle = "#ffd166"; ctx.lineWidth = 1.8;
      Art.roundRect(ctx, slot.x + 7, slot.y - 27, 24, 14, 5); ctx.fill(); ctx.stroke();
      ctx.fillStyle = "#fff"; ctx.font = "900 9.5px sans-serif"; ctx.textAlign = "center";
      ctx.fillText(`${owned}/${meta.cap}`, slot.x + 19, slot.y - 17);

      const priceTxt = maxed ? "已满" : `${cost}G`;
      ctx.font = "900 11px 'Microsoft YaHei'"; ctx.strokeStyle = INK; ctx.lineWidth = 3;
      ctx.strokeText(priceTxt, slot.x, slot.y + 32); ctx.fillStyle = maxed ? "#ff8fab" : (canBuy ? "#ffd166" : "#ced4da");
      ctx.fillText(priceTxt, slot.x, slot.y + 32);
      ctx.restore();
    }

    for (const st of STATIONS) {
      if (st.type === "gold_horn") {
        const cost = getHornCost();
        const canBuy = state.gold >= cost;
        ctx.save();
        if (canBuy) {
          ctx.strokeStyle = "#ffd166"; ctx.lineWidth = 2.8;
          ctx.beginPath(); ctx.arc(st.x, st.y, 28 + Math.sin(state.time * 6) * 2.5, 0, Math.PI * 2); ctx.stroke();
        }
        ctx.fillStyle = state.feastTimer > 0 ? "#e85d04" : "#4a1c7a";
        ctx.strokeStyle = INK; ctx.lineWidth = 3.2;
        ctx.beginPath(); ctx.arc(st.x, st.y, 24, 0, Math.PI * 2); ctx.fill(); ctx.stroke();
        Art.drawSprite(ctx, "prop_horn", st.x, st.y - 2, 42, 42, { alpha: canBuy ? 1 : 0.75 });
        ctx.font = "900 10.5px 'Microsoft YaHei'"; ctx.textAlign = "center"; ctx.strokeStyle = INK; ctx.lineWidth = 3;
        const hTxt = state.feastTimer > 0 ? `狂欢 ${Math.ceil(state.feastTimer)}s!` : `狂欢号角 ${cost}G`;
        ctx.strokeText(hTxt, st.x, st.y + 36); ctx.fillStyle = canBuy ? "#ffd166" : "#e0d0f5"; ctx.fillText(hTxt, st.x, st.y + 36);
        ctx.restore();
      } else if (st.type === "gold_fairy") {
        const cost = getFairyCost();
        const maxed = cost < 0;
        const canBuy = !maxed && state.gold >= cost;
        ctx.save();
        if (canBuy) {
          ctx.strokeStyle = "#c084fc"; ctx.lineWidth = 2.8;
          ctx.beginPath(); ctx.arc(st.x, st.y, 28 + Math.sin(state.time * 6 + 1) * 2.5, 0, Math.PI * 2); ctx.stroke();
        }
        ctx.fillStyle = maxed ? "#3a2652" : "#3c1a63";
        ctx.strokeStyle = INK; ctx.lineWidth = 3.2;
        ctx.beginPath(); ctx.arc(st.x, st.y, 24, 0, Math.PI * 2); ctx.fill(); ctx.stroke();
        Art.drawSprite(ctx, "prop_fairy", st.x, st.y - 2, 40, 40, { alpha: maxed ? 0.5 : 1 });
        ctx.font = "900 10.5px 'Microsoft YaHei'"; ctx.textAlign = "center"; ctx.strokeStyle = INK; ctx.lineWidth = 3;
        const fTxt = maxed ? `小精灵(2/2)` : `小精灵 ${cost}G`;
        ctx.strokeText(fTxt, st.x, st.y + 36); ctx.fillStyle = canBuy ? "#e0aaff" : "#ced4da"; ctx.fillText(fTxt, st.x, st.y + 36);
        ctx.restore();
      } else if (st.type === "dispenser") {
        ctx.fillStyle = "rgba(18, 10, 30, 0.34)";
        Art.roundRect(ctx, st.x - 29, st.y - 22, 58, 54, 13); ctx.fill();
        ctx.strokeStyle = INK; ctx.lineWidth = 3.5;
        if (st.gives === "ice_water") {
          ctx.fillStyle = "#8d99ae"; ctx.beginPath(); ctx.arc(st.x, st.y, 29, 0, Math.PI * 2); ctx.fill(); ctx.stroke();
          ctx.fillStyle = "#48cae4"; ctx.beginPath(); ctx.arc(st.x, st.y, 21, 0, Math.PI * 2); ctx.fill(); ctx.stroke();
          Art.drawItem(ctx, st.x, st.y - 2, "ice_water", 0.9, state.time);
        } else {
          ctx.fillStyle = st.gives === "raw_berry" ? "#7f4f24" : "#8c4a27";
          Art.roundRect(ctx, st.x - 28, st.y - 26, 56, 52, 12); ctx.fill(); ctx.stroke();
          ctx.fillStyle = st.gives === "raw_berry" ? "#3c2257" : "#4a1c1c";
          Art.roundRect(ctx, st.x - 21, st.y - 19, 42, 38, 8); ctx.fill();
          Art.drawItem(ctx, st.x, st.y, st.gives, 1.15, state.time);
        }
        ctx.font = "900 11.5px 'Microsoft YaHei'"; ctx.textAlign = "center"; ctx.strokeStyle = INK; ctx.lineWidth = 3.2;
        ctx.strokeText(st.label, st.x, st.y + 39); ctx.fillStyle = "#fff8eb"; ctx.fillText(st.label, st.x, st.y + 39);
      } else if (st.type === "lever") {
        const ready = state.ultEnergy >= 100;
        const pulled = st.side === "left" ? state.leverLeftTimer > 0 : state.leverRightTimer > 0;
        if (ready && !pulled) {
          ctx.strokeStyle = "#ffd166"; ctx.lineWidth = 3;
          ctx.beginPath(); ctx.arc(st.x, st.y, 26 + Math.sin(state.time * 10) * 5, 0, Math.PI * 2); ctx.stroke();
        }
        ctx.fillStyle = pulled ? "#52b788" : (ready ? "#ffb703" : "#6c587c");
        ctx.strokeStyle = INK; ctx.lineWidth = 3.2;
        ctx.beginPath(); ctx.arc(st.x, st.y, 21, 0, Math.PI * 2); ctx.fill(); ctx.stroke();
        const tilt = pulled ? 9 : -9;
        ctx.strokeStyle = "#ced4da"; ctx.lineWidth = 4.5;
        ctx.beginPath(); ctx.moveTo(st.x, st.y + 4); ctx.lineTo(st.x + tilt, st.y - 15); ctx.stroke();
        ctx.fillStyle = pulled ? "#80ed99" : "#e63946"; ctx.strokeStyle = INK; ctx.lineWidth = 2.8;
        ctx.beginPath(); ctx.arc(st.x + tilt, st.y - 17, 8.5, 0, Math.PI * 2); ctx.fill(); ctx.stroke();
        ctx.font = "900 11px 'Microsoft YaHei'"; ctx.textAlign = "center"; ctx.strokeStyle = INK; ctx.lineWidth = 3;
        const leverTxt = ready ? "大招满! 按E/J拉!" : `${st.label}(${Math.floor(state.ultEnergy)}%)`;
        ctx.strokeText(leverTxt, st.x, st.y + 36); ctx.fillStyle = ready ? "#ffd166" : "#e8daf5"; ctx.fillText(leverTxt, st.x, st.y + 36);
      }
    }

    for (const w of state.woks) {
      ctx.fillStyle = "#5c2c24"; ctx.strokeStyle = INK; ctx.lineWidth = 3.4;
      ctx.beginPath(); ctx.arc(w.x, w.y, 29, 0, Math.PI * 2); ctx.fill(); ctx.stroke();
      ctx.fillStyle = "#2b2538"; ctx.beginPath(); ctx.arc(w.x, w.y, 23, 0, Math.PI * 2); ctx.fill(); ctx.stroke();
      ctx.fillStyle = w.onFire ? "#d90429" : (w.content ? "#e85d04" : "#443a54");
      ctx.beginPath(); ctx.arc(w.x, w.y, 17, 0, Math.PI * 2); ctx.fill();
      if (w.onFire) Art.drawFire(ctx, w.x, w.y - 2, state.time, 1.1);
      else if (w.content === "raw_chili") {
        Art.drawItem(ctx, w.x, w.y, "raw_chili", 0.95, state.time);
        ctx.strokeStyle = "#80ed99"; ctx.lineWidth = 5;
        ctx.beginPath(); ctx.arc(w.x, w.y, 27, -Math.PI / 2, -Math.PI / 2 + Math.PI * 2 * w.progress); ctx.stroke();
      } else if (w.content === "fried_chili") Art.drawItem(ctx, w.x, w.y, "fried_chili", 1.1, state.time);
      if (w.frozenTimer > 0) Art.drawIceCube(ctx, w.x, w.y, 26, state.time);
      ctx.font = "900 11px 'Microsoft YaHei'"; ctx.textAlign = "center"; ctx.strokeStyle = INK; ctx.lineWidth = 3;
      const lbl = w.frozenTimer > 0 ? "被冰封! 按E/J砸" : (w.onFire ? "着火! 浇水" : (w.content === "fried_chili" ? "爆炒好了!" : "爆炒锅"));
      ctx.strokeText(lbl, w.x, w.y + 41); ctx.fillStyle = w.frozenTimer > 0 ? "#90e0ef" : (w.content === "fried_chili" ? "#ffd166" : "#fff5e1"); ctx.fillText(lbl, w.x, w.y + 41);
    }
  }

  function drawTrees() {
    for (const tr of state.trees) {
      ctx.save();
      ctx.translate(tr.x, tr.y);
      ctx.fillStyle = "rgba(18,10,30,0.38)";
      ctx.beginPath(); ctx.ellipse(0, 18, 38, 14, 0, 0, Math.PI * 2); ctx.fill();
      ctx.strokeStyle = INK; ctx.lineWidth = 3.5;
      ctx.fillStyle = "#7f4f24";
      Art.roundRect(ctx, -11, -10, 22, 28, 6); ctx.fill(); ctx.stroke();
      ctx.fillStyle = "#40916c";
      ctx.beginPath(); ctx.arc(0, -24, 30, 0, Math.PI * 2); ctx.fill(); ctx.stroke();
      ctx.fillStyle = "#74c69d";
      ctx.beginPath(); ctx.arc(-10, -30, 14, 0, Math.PI * 2); ctx.fill();
      Art.drawBar(ctx, 0, 26, 48, 6, tr.life / tr.maxLife, "#80ed99");
      ctx.restore();
    }
  }

  function drawLooseItems() { for (const it of state.looseItems) Art.drawItem(ctx, it.x, it.y, it.kind, 1.0, state.time); }
  function drawFlyingItems() {
    for (const f of state.flyingItems) {
      const arc = Math.sin((f.t / f.dur) * Math.PI) * 38;
      ctx.fillStyle = "rgba(15, 8, 24, 0.35)";
      ctx.beginPath(); ctx.ellipse(f.x, f.y + 9, 12, 6, 0, 0, Math.PI * 2); ctx.fill();
      Art.drawItem(ctx, f.x, f.y - arc, f.kind, 1.15, state.time);
    }
  }

  function drawCritters() {
    for (const c of state.critters) {
      let upgradeHint = 0;
      const upgCost = getUpgradeCost(c);
      if (upgCost > 0 && state.gold >= upgCost) {
        const reach = c.kind === "turtle" ? 124 : 78;
        const nearP = state.players.some(p => p.sleepTimer <= 0 && dist(p.x, p.y, c.x, c.y) < reach);
        if (nearP && !(c.kind === "turtle" && (c.grumpy || c.hp < c.maxHp * 0.78))) upgradeHint = upgCost;
      }
      Art.drawCritter(ctx, c, state.time, true, upgradeHint);
    }
  }

  function drawEnemies() { for (const e of state.enemies) Art.drawEnemy(ctx, e, state.time, true); }

  function drawPlayers() {
    for (const p of state.players) {
      const maxAwake = 16 + Heroes.getSkillLv("koala", "caffeine") * 4;
      const inChasm = isInChasm(p.x, p.y);
      const hopArc = (p.heroId === "kangaroo" && inChasm)
        ? 30 + Math.abs(Math.sin(state.time * 12)) * 16
        : 0;

      const swimming = p.heroId === "platypus" && inChasm;
      const zenAuraRadius = p.heroId === "capybara" ? [175, 185, 235, 285][Heroes.getSkillLv("capybara", "orange_aura")] : 0;

      Art.drawHero(ctx, p.x, p.y, {
        playerId: p.id, heroId: p.heroId,
        sleeping: p.sleepTimer > 0,
        sleepRatio: clamp(p.awakeTimer / maxAwake, 0, 1),
        rageTimer: p.rageTimer,
        hopArc,
        swimming,
        zenAuraRadius,
        pouchItem: p.pouch,
        fx: p.fx, fy: p.fy, name: p.name,
        swingAnim: p.swingAnim, moving: p.moving,
        time: state.time, scale: 1.0, showLabel: true
      });
      if (p.holding && p.holding.type === "item" && p.sleepTimer <= 0) {
        Art.drawItem(ctx, p.x + p.fx * 22, p.y + p.fy * 16 - 4 - hopArc, p.holding.kind, 0.95, state.time);
      }
    }
  }

  function drawFairies() {
    for (const f of state.fairies) {
      const fy = f.y + Math.sin(f.phase) * 5;
      ctx.save();
      ctx.fillStyle = "rgba(255, 215, 100, 0.28)";
      ctx.beginPath(); ctx.arc(f.x, fy, 24, 0, Math.PI * 2); ctx.fill();
      Art.drawSprite(ctx, "prop_fairy", f.x, fy, 46, 46);
      ctx.restore();
    }
  }

  function drawProjectiles() {
    for (const pr of state.projectiles) {
      ctx.save();
      ctx.translate(pr.x, pr.y);
      ctx.strokeStyle = INK; ctx.lineWidth = 2.8;
      if (pr.kind === "super_fire") {
        ctx.fillStyle = "#ff5a36"; ctx.beginPath(); ctx.arc(0, 0, 15, 0, Math.PI * 2); ctx.fill(); ctx.stroke();
        ctx.fillStyle = "#ffd166"; ctx.beginPath(); ctx.arc(0, 0, 8, 0, Math.PI * 2); ctx.fill();
      } else if (pr.kind === "gold_cannon") {
        ctx.fillStyle = "#ffd166"; ctx.beginPath(); ctx.arc(0, 0, 16, 0, Math.PI * 2); ctx.fill(); ctx.stroke();
        ctx.fillStyle = "#fff8eb"; ctx.beginPath(); ctx.arc(-4, -4, 5, 0, Math.PI * 2); ctx.fill();
      } else if (pr.kind === "raw_fire") {
        ctx.fillStyle = "#ff7b54"; ctx.beginPath(); ctx.arc(0, 0, 9.5, 0, Math.PI * 2); ctx.fill(); ctx.stroke();
      } else if (pr.kind === "frost_blob") {
        ctx.fillStyle = "#48cae4"; ctx.beginPath(); ctx.arc(0, 0, 11, 0, Math.PI * 2); ctx.fill(); ctx.stroke();
      } else if (pr.kind === "acid_blob") {
        ctx.fillStyle = "#aacc00"; ctx.beginPath(); ctx.arc(0, 0, 11, 0, Math.PI * 2); ctx.fill(); ctx.stroke();
      } else if (pr.kind === "dual_blob") {
        ctx.fillStyle = "#c084fc"; ctx.beginPath(); ctx.arc(0, 0, 13, 0, Math.PI * 2); ctx.fill(); ctx.stroke();
        ctx.fillStyle = "#48cae4"; ctx.beginPath(); ctx.arc(-4, -2, 5, 0, Math.PI * 2); ctx.fill();
        ctx.fillStyle = "#aacc00"; ctx.beginPath(); ctx.arc(4, 2, 5, 0, Math.PI * 2); ctx.fill();
      } else if (pr.kind === "venom_dart") {
        const ang = Math.atan2(pr.ty - pr.y, pr.tx - pr.x);
        ctx.rotate(ang);
        ctx.fillStyle = "#2dd4bf";
        ctx.beginPath(); ctx.moveTo(15, 0); ctx.lineTo(-9, -5); ctx.lineTo(-5, 0); ctx.lineTo(-9, 5); ctx.closePath(); ctx.fill(); ctx.stroke();
      } else if (pr.kind === "venom_bomb") {
        ctx.fillStyle = "#14b8a6"; ctx.beginPath(); ctx.arc(0, 0, 14, 0, Math.PI * 2); ctx.fill(); ctx.stroke();
        ctx.fillStyle = "#a7f3d0"; ctx.beginPath(); ctx.arc(-4, -4, 4.5, 0, Math.PI * 2); ctx.fill();
      } else if (pr.kind === "carrot") {
        const ang = Math.atan2(pr.ty - pr.y, pr.tx - pr.x);
        ctx.rotate(ang);
        ctx.fillStyle = "#ff7b00";
        ctx.beginPath(); ctx.moveTo(14, 0); ctx.lineTo(-10, -6); ctx.lineTo(-10, 6); ctx.closePath(); ctx.fill(); ctx.stroke();
        ctx.fillStyle = "#52b788"; ctx.fillRect(-15, -3, 6, 6);
      } else if (pr.kind === "glove") {
        ctx.fillStyle = "#e63946"; ctx.beginPath(); ctx.arc(0, 0, 13, 0, Math.PI * 2); ctx.fill(); ctx.stroke();
        ctx.fillStyle = "#ffd166"; ctx.fillRect(-5, 6, 10, 5);
      } else {
        ctx.fillStyle = pr.kind === "spicy_seed" ? "#ff9f1c" : "#80ed99";
        ctx.beginPath(); ctx.arc(0, 0, 7, 0, Math.PI * 2); ctx.fill(); ctx.stroke();
      }
      ctx.restore();
    }
  }

  function drawHeroFx() {
    // Koala Golden Lightning Bolts
    for (const b of state.fxBolts) {
      const a = b.life / b.maxLife;
      ctx.save();
      ctx.globalAlpha = a;
      ctx.strokeStyle = "#ffd166"; ctx.lineWidth = 10 * a; ctx.lineCap = "round";
      ctx.beginPath();
      ctx.moveTo(b.x - 16, 0); ctx.lineTo(b.x + 18, b.y * 0.35);
      ctx.lineTo(b.x - 14, b.y * 0.7); ctx.lineTo(b.x, b.y);
      ctx.stroke();
      ctx.strokeStyle = "#fff"; ctx.lineWidth = 4 * a; ctx.stroke();
      ctx.restore();
    }
    // Hedgehog Chain Lightning Arcs!
    for (const ch of state.fxChains) {
      const a = ch.life / ch.maxLife;
      ctx.save();
      ctx.globalAlpha = a;
      ctx.strokeStyle = "#48cae4"; ctx.lineWidth = 6 * a; ctx.lineCap = "round"; ctx.lineJoin = "round";
      ctx.beginPath();
      ch.pts.forEach((pt, idx) => (idx === 0 ? ctx.moveTo(pt.x, pt.y) : ctx.lineTo(pt.x, pt.y)));
      ctx.stroke();
      ctx.strokeStyle = "#fff8b8"; ctx.lineWidth = 2.5 * a; ctx.stroke();
      ctx.restore();
    }
    // Shockwaves & Healing Rings
    for (const wv of state.fxWaves) {
      ctx.save();
      ctx.globalAlpha = (wv.life / wv.maxLife) * 0.75;
      ctx.strokeStyle = wv.color; ctx.lineWidth = 5;
      ctx.beginPath(); ctx.arc(wv.x, wv.y, wv.r, 0, Math.PI * 2); ctx.stroke();
      ctx.restore();
    }
  }

  function drawTimeFreezeOverlay() {
    if (state.windActive > 0) {
      ctx.save();
      ctx.strokeStyle = "rgba(255, 232, 180, 0.42)";
      ctx.lineWidth = 3; ctx.lineCap = "round";
      for (let i = 0; i < 14; i++) {
        const wy = 200 + (i * 25) % 320;
        const wx = ((state.time * 520 * state.windDir + i * 190) % 1200 + 1200) % 1200;
        ctx.beginPath(); ctx.moveTo(wx, wy); ctx.lineTo(wx + state.windDir * 72, wy); ctx.stroke();
      }
      ctx.restore();
    }
    if (state.sporeActive > 0) {
      ctx.save();
      ctx.fillStyle = "rgba(157, 78, 221, 0.14)";
      ctx.fillRect(0, 0, W, H);
      ctx.fillStyle = "rgba(224, 170, 255, 0.55)";
      for (let i = 0; i < 18; i++) {
        const sx = ((i * 137 + state.time * 42) % W);
        const sy = 140 + ((i * 89 + Math.sin(state.time * 2 + i) * 35) % 440);
        ctx.beginPath(); ctx.arc(sx, sy, 3.5 + (i % 3), 0, Math.PI * 2); ctx.fill();
      }
      ctx.restore();
    }
    if (state.zenDomainTimer > 0) {
      ctx.save();
      ctx.strokeStyle = "rgba(128, 237, 153, 0.55)";
      ctx.lineWidth = 12;
      ctx.strokeRect(6, 6, W - 12, H - 12);
      ctx.restore();
    }
    if (state.timeFreezeTimer <= 0) return;
    ctx.save();
    ctx.strokeStyle = "rgba(255, 209, 102, 0.55)";
    ctx.lineWidth = 14;
    ctx.strokeRect(7, 7, W - 14, H - 14);
    ctx.restore();
  }

  function drawSneezeBeam() {
    if (state.sneezeAnim <= 0) return;
    const alpha = Math.min(1, state.sneezeAnim / 0.8);
    ctx.save(); ctx.globalAlpha = alpha * 0.68;
    const grad = ctx.createLinearGradient(BABY_DRAGON.x, 360, 0, 360);
    grad.addColorStop(0, "#ffd166"); grad.addColorStop(0.5, "#ff7b54"); grad.addColorStop(1, "rgba(255, 77, 109, 0)");
    ctx.fillStyle = grad;
    ctx.beginPath(); ctx.moveTo(BABY_DRAGON.x - 35, 330); ctx.lineTo(0, 36); ctx.lineTo(0, 684); ctx.lineTo(BABY_DRAGON.x - 35, 390);
    ctx.closePath(); ctx.fill(); ctx.restore();
  }

  function drawParticles() {
    for (const p of state.particles) {
      ctx.save(); ctx.globalAlpha = Math.max(0, p.life / p.maxLife);
      ctx.fillStyle = p.color; ctx.beginPath(); ctx.arc(p.x, p.y, p.r, 0, Math.PI * 2); ctx.fill(); ctx.restore();
    }
  }

  function drawFloaters() {
    ctx.textAlign = "center";
    for (const f of state.floaters) {
      ctx.save(); ctx.globalAlpha = Math.min(1, (f.life / f.maxLife) * 1.4);
      ctx.font = `900 ${f.size}px 'Microsoft YaHei', sans-serif`;
      ctx.strokeStyle = INK; ctx.lineWidth = 4.5; ctx.strokeText(f.text, f.x, f.y);
      ctx.fillStyle = f.color; ctx.fillText(f.text, f.x, f.y); ctx.restore();
    }
  }

  function drawWaveBanner() {
    if (!state || state.bannerTimer <= 0) return;
    const alpha = Math.min(1, state.bannerTimer);
    ctx.save(); ctx.globalAlpha = alpha;
    ctx.fillStyle = "rgba(255, 244, 221, 0.96)"; ctx.strokeStyle = INK; ctx.lineWidth = 4;
    Art.roundRect(ctx, 210, 56, 780, 68, 16); ctx.fill(); ctx.stroke();
    ctx.textAlign = "center"; ctx.fillStyle = "#9d221c"; ctx.font = "900 19px 'Microsoft YaHei'";
    ctx.fillText(state.bannerText, 600, 83);
    ctx.fillStyle = "#3a2652"; ctx.font = "700 13.5px 'Microsoft YaHei'";
    ctx.fillText(state.bannerSub, 600, 108); ctx.restore();
  }

  // ==========================================================================
  // UI Event Wiring
  // ==========================================================================
  function syncMuteButtons() {
    const m = Sound.isMuted();
    document.getElementById("btn-title-mute").textContent = m ? "🔇 已静音" : "🔊 音效开";
    document.getElementById("btn-play-mute").textContent = m ? "🔇 静音" : "🔊 音效";
  }

  function startMatch() {
    state = createInitialState();
    modalUpgrade.classList.add("hidden");
    modalPause.classList.add("hidden");
    modalEnd.classList.add("hidden");
    modalHeroes.classList.add("hidden");
    showScreen("play");
    updateHud();
    updateHeroHudDom();
    Sound.bell();
  }

  document.getElementById("btn-go-select").onclick = () => { Sound.click(); showScreen("select"); };
  document.getElementById("btn-back-title").onclick = () => { Sound.click(); showScreen("title"); };
  document.getElementById("btn-title-heroes").onclick = () => { Sound.click(); openHeroHall(Heroes.HERO_IDS[config.p1HeroIdx]); };
  document.getElementById("btn-select-heroes").onclick = () => { Sound.click(); openHeroHall(Heroes.HERO_IDS[config.p1HeroIdx]); };
  document.getElementById("btn-play-heroes").onclick = () => { Sound.click(); openHeroHall(state ? state.players[0].heroId : "koala"); };
  document.getElementById("btn-pause-heroes").onclick = () => { Sound.click(); modalPause.classList.add("hidden"); openHeroHall(state ? state.players[0].heroId : "koala"); };
  document.getElementById("btn-end-heroes").onclick = () => { Sound.click(); openHeroHall(Heroes.HERO_IDS[config.p1HeroIdx]); };
  document.getElementById("btn-close-heroes").onclick = () => { Sound.click(); closeHeroHall(); };
  document.getElementById("btn-reset-skills").onclick = () => {
    Sound.bell(); Heroes.resetSkills(activeHallHeroId); renderHeroHall();
  };

  document.getElementById("btn-open-codex").onclick = () => { Sound.click(); modalCodex.classList.remove("hidden"); };
  document.getElementById("btn-open-controls").onclick = () => { Sound.click(); modalControls.classList.remove("hidden"); };
  document.querySelectorAll("[data-close]").forEach(btn => {
    btn.onclick = () => { Sound.click(); document.getElementById(btn.dataset.close).classList.add("hidden"); };
  });

  document.querySelectorAll(".map-pin").forEach(pin => {
    pin.onclick = () => { Sound.click(); config.stage = Number(pin.dataset.stage); refreshSelectUI(); };
  });
  document.querySelectorAll(".opt-card[data-mode]").forEach(el => {
    el.onclick = () => { Sound.click(); config.mode = el.dataset.mode; refreshSelectUI(); };
  });
  document.querySelectorAll(".opt-card[data-diff]").forEach(el => {
    el.onclick = () => { Sound.click(); config.diff = el.dataset.diff; refreshSelectUI(); };
  });
  document.getElementById("slot-p1").onclick = () => {
    Sound.click(); config.p1HeroIdx = (config.p1HeroIdx + 1) % Heroes.HERO_IDS.length; refreshSelectUI();
  };
  document.getElementById("slot-p2").onclick = () => {
    Sound.click(); config.p2HeroIdx = (config.p2HeroIdx + 1) % Heroes.HERO_IDS.length; refreshSelectUI();
  };

  document.getElementById("btn-launch-game").onclick = () => {
    if (STAGE_INFO[config.stage].unlocked && config.deck.length >= 1) startMatch();
  };

  document.getElementById("btn-title-mute").onclick = () => { Sound.toggleMute(); syncMuteButtons(); };
  document.getElementById("btn-play-mute").onclick = () => { Sound.toggleMute(); syncMuteButtons(); };
  document.getElementById("btn-play-pause").onclick = () => {
    if (!state || state.phase !== "playing") return;
    state.paused = true; modalPause.classList.remove("hidden");
  };
  document.getElementById("btn-play-map").onclick = () => {
    Sound.click();
    modalPause.classList.add("hidden"); modalEnd.classList.add("hidden"); modalUpgrade.classList.add("hidden");
    showScreen("select");
  };
  document.getElementById("btn-resume").onclick = () => {
    Sound.click(); if (state) state.paused = false; modalPause.classList.add("hidden");
  };
  document.getElementById("btn-pause-restart").onclick = () => startMatch();
  document.getElementById("btn-pause-map").onclick = () => {
    Sound.click(); modalPause.classList.add("hidden"); showScreen("select");
  };
  document.getElementById("btn-end-replay").onclick = () => startMatch();
  document.getElementById("btn-end-next").onclick = () => {
    if (config.stage < 5) { config.stage += 1; startMatch(); }
  };
  document.getElementById("btn-end-map").onclick = () => {
    Sound.click(); modalEnd.classList.add("hidden"); showScreen("select");
  };

  window.addEventListener("keydown", (ev) => {
    if (["ArrowUp", "ArrowDown", "ArrowLeft", "ArrowRight", "Space"].includes(ev.code)) ev.preventDefault();
    if (!keysDown.has(ev.code)) keysJustPressed.add(ev.code);
    keysDown.add(ev.code);

    if (currentScreen === "play" && state) {
      if (state.phase === "upgrade") {
        if (ev.code === "Digit1" || ev.code === "Numpad1") chooseUpgrade(0);
        if (ev.code === "Digit2" || ev.code === "Numpad2") chooseUpgrade(1);
        if (ev.code === "Digit3" || ev.code === "Numpad3") chooseUpgrade(2);
      } else if (ev.code === "Escape" || ev.code === "KeyP") {
        if (!modalHeroes.classList.contains("hidden")) { closeHeroHall(); return; }
        if (state.phase === "playing") {
          state.paused = !state.paused;
          modalPause.classList.toggle("hidden", !state.paused);
        }
      }
    }
  });
  window.addEventListener("keyup", (ev) => keysDown.delete(ev.code));

  buildCodex();
  refreshSelectUI();
  syncMuteButtons();

  let lastTs = performance.now();
  let uiClock = 0;
  function mainLoop(ts) {
    const dt = Math.min(0.05, (ts - lastTs) / 1000);
    lastTs = ts; uiClock += dt;
    updateTitleFx(dt, uiClock);
    updateGame(dt);
    drawBattlefield();
    keysJustPressed.clear();
    requestAnimationFrame(mainLoop);
  }
  requestAnimationFrame(mainLoop);
})();
