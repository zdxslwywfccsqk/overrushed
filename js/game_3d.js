/* ============================================================================
 * OverRushed v1.0 — Nintendo 2.5D Three.js Main Engine & Mandatory 2P Co-op Loop
 * Integrates: toon_utils.js, maps_3d.js, heroes_3d.js, critters_3d.js,
 *             enemies_3d.js, coop_mechanics.js
 * ============================================================================ */

(() => {
  "use strict";

  const R3D = window.OverRushed3D;
  const Maps = window.OverRushedMaps3D;
  const Heroes = window.OverRushedHeroes3D;
  const Critters = window.OverRushedCritters3D;
  const Enemies = window.OverRushedEnemies3D;
  const Coop = window.OverRushedCoop;
  const Sound = Coop.Sound;

  // ==========================================================================
  // DOM References
  // ==========================================================================
  const canvas = document.getElementById("canvas-3d");
  const floatersLayer = document.getElementById("floaters-layer");
  const screens = {
    title: document.getElementById("screen-title"),
    select: document.getElementById("screen-select"),
    play: document.getElementById("screen-play")
  };
  const modalHeroes = document.getElementById("modal-heroes");
  const modalCoop = document.getElementById("modal-coop");
  const modalControls = document.getElementById("modal-controls");
  const modalUpgrade = document.getElementById("modal-upgrade");
  const modalPause = document.getElementById("modal-pause");
  const modalEnd = document.getElementById("modal-end");

  const hudGold = document.getElementById("hud-gold");
  const hudWave = document.getElementById("hud-wave");
  const hudHp = document.getElementById("hud-hp");
  const hudCoop = document.getElementById("hud-coop");
  const hudUlt = document.getElementById("hud-ult");
  const hudUltChip = document.getElementById("hud-ult-chip");
  const hudKills = document.getElementById("hud-kills");
  const waveBannerEl = document.getElementById("wave-banner");
  const wbTitleEl = document.getElementById("wb-title");
  const wbSubEl = document.getElementById("wb-sub");
  const coopAlertEl = document.getElementById("coop-alert");

  // ==========================================================================
  // Three.js Nintendo 2.5D Toybox Scene, Camera & Lighting Setup
  // ==========================================================================
  const renderer = new THREE.WebGLRenderer({ canvas, antialias: true, powerPreference: "high-performance" });
  renderer.setPixelRatio(Math.min(window.devicePixelRatio || 1, 2));
  renderer.setSize(window.innerWidth, window.innerHeight);
  renderer.shadowMap.enabled = true;
  renderer.shadowMap.type = THREE.PCFSoftShadowMap;

  const scene = new THREE.Scene();
  scene.background = new THREE.Color(0x5ec2eb);
  scene.fog = new THREE.Fog(0x7dd2f4, 65, 135);

  const camera = new THREE.PerspectiveCamera(34, window.innerWidth / window.innerHeight, 2.0, 125);
  const CAM_BASE_POS = new THREE.Vector3(0, 25.0, 21.8);
  const CAM_LOOK = new THREE.Vector3(0, -0.3, 0.65);
  camera.position.copy(CAM_BASE_POS);
  camera.lookAt(CAM_LOOK);

  // Calibrated Nintendo Toybox 3-Point Lighting (Rich saturation, zero overexposure, zero shadow acne!)
  const hemiLight = new THREE.HemisphereLight(0xfff6e5, 0x3b4876, 0.56);
  scene.add(hemiLight);

  const sunLight = new THREE.DirectionalLight(0xfff1cc, 0.78);
  sunLight.position.set(14, 28, 16);
  sunLight.castShadow = true;
  sunLight.shadow.mapSize.width = 2048;
  sunLight.shadow.mapSize.height = 2048;
  sunLight.shadow.camera.near = 6;
  sunLight.shadow.camera.far = 75;
  sunLight.shadow.camera.left = -22;
  sunLight.shadow.camera.right = 22;
  sunLight.shadow.camera.top = 16;
  sunLight.shadow.camera.bottom = -16;
  sunLight.shadow.bias = -0.0003;
  sunLight.shadow.normalBias = 0.05;
  scene.add(sunLight);

  const rimLight = new THREE.DirectionalLight(0x7ad7f0, 0.24);
  rimLight.position.set(-16, 12, -14);
  scene.add(rimLight);

  // Dynamic Scene Groups (cleared cleanly on stage/match reload)
  let currentDiorama = null;
  let currentDioramaStageId = null;
  const entitiesGroup = new THREE.Group();
  scene.add(entitiesGroup);
  const vfxGroup = new THREE.Group();
  scene.add(vfxGroup);
  const showcaseGroup = new THREE.Group();
  scene.add(showcaseGroup);
  const altarPreviewGroup = new THREE.Group();
  scene.add(altarPreviewGroup);

  const coopVisuals = Coop.createCoopVisuals(scene);

  window.addEventListener("resize", () => {
    camera.aspect = window.innerWidth / window.innerHeight;
    camera.updateProjectionMatrix();
    renderer.setSize(window.innerWidth, window.innerHeight);
  });

  // ==========================================================================
  // Config & Persistent Progress
  // ==========================================================================
  const config = {
    stage: 1,
    deck: ["frog", "dragon", "hedgehog", "turtle"],
    mode: "2p",
    diff: "normal",
    p1HeroIdx: 0, // koala (sakura pink sweater!)
    p2HeroIdx: 1  // kangaroo
  };

  let currentScreen = "title";
  let activeHallHeroId = "koala";
  let pausedByHeroModal = false;
  let state = null;
  let nextId = 1;
  const keysDown = new Set();
  const keysJustPressed = new Set();

  function loadBestStars(stageId) {
    try { return Number(localStorage.getItem(`overrushed_v1_stars_${stageId}`) || "0"); }
    catch { return 0; }
  }
  function saveBestStars(stageId, stars) {
    try {
      if (stars > loadBestStars(stageId)) localStorage.setItem(`overrushed_v1_stars_${stageId}`, String(stars));
    } catch { /* ignore */ }
  }
  const renderStars = (n) => "★".repeat(n) + "☆".repeat(Math.max(0, 3 - n));

  // ==========================================================================
  // Diorama & Title Hero Showcase Management
  // ==========================================================================
  function clearGroup(grp) {
    while (grp.children.length > 0) {
      grp.remove(grp.children[0]);
    }
  }

  function loadStageDiorama(stageId) {
    if (currentDioramaStageId === stageId && currentDiorama) return;
    if (currentDiorama && currentDiorama.root) {
      scene.remove(currentDiorama.root);
    }
    currentDiorama = Maps.buildStageDiorama(scene, stageId);
    currentDioramaStageId = stageId;
    const st = Maps.STAGES[stageId];
    scene.background = new THREE.Color(st.skyColor || 0x5ec2eb);
    scene.fog = new THREE.Fog(st.fogColor || 0x7dd2f4, 65, 135);
  }

  const showcaseHeroes = [];
  function buildTitleShowcase() {
    clearGroup(showcaseGroup);
    showcaseHeroes.length = 0;
    const positions = [
      [-6.5, 0, -1.6], [-4.2, 0, 1.4], [-1.0, 0, -0.3], [4.5, 0, -1.2], [7.2, 0, 1.6]
    ];
    Heroes.HERO_IDS.forEach((hid, idx) => {
      const m = Heroes.createHeroMesh(hid, idx % 2 === 0 ? 1 : 2);
      const [px, py, pz] = positions[idx];
      m.position.set(px, py, pz);
      showcaseGroup.add(m);
      showcaseHeroes.push({ mesh: m, heroId: hid, phase: idx * 1.3 });
    });
  }

  function showScreen(name) {
    currentScreen = name;
    Object.entries(screens).forEach(([k, el]) => el.classList.toggle("active", k === name));
    showcaseGroup.visible = (name === "title");
    if (name === "title") {
      clearGroup(entitiesGroup);
      clearGroup(vfxGroup);
      clearGroup(altarPreviewGroup);
      floatersLayer.innerHTML = "";
      loadStageDiorama(1);
      if (showcaseHeroes.length === 0) buildTitleShowcase();
    } else if (name === "select") {
      clearGroup(entitiesGroup);
      clearGroup(vfxGroup);
      clearGroup(altarPreviewGroup);
      floatersLayer.innerHTML = "";
      loadStageDiorama(config.stage);
      refreshSelectUI();
    }
  }

  // ==========================================================================
  // Pre-Match & Hero Hall UI
  // ==========================================================================
  function buildStageCards() {
    const wrap = document.getElementById("stage-cards");
    wrap.innerHTML = "";
    [1, 2, 3].forEach(sid => {
      const s = Maps.STAGES[sid];
      const stars = loadBestStars(sid);
      const btn = document.createElement("button");
      btn.className = "stage-card-btn" + (config.stage === sid ? " selected" : "");
      btn.innerHTML = `
        <div class="sc-top"><span>第 ${sid} 关 · ${s.wavesLabel}</span><span>${renderStars(stars)}</span></div>
        <div class="sc-name">${s.shortName}</div>
        <div class="sc-sub">${s.bossLabel} · ${s.tag}</div>
      `;
      btn.onclick = () => {
        Sound.click();
        config.stage = sid;
        loadStageDiorama(sid);
        refreshSelectUI();
      };
      wrap.appendChild(btn);
    });
  }

  function buildDeckGrid() {
    const grid = document.getElementById("deck-grid");
    grid.innerHTML = "";
    Critters.ALL_KINDS.forEach(kind => {
      const meta = Critters.CATALOG[kind];
      const picked = config.deck.includes(kind);
      const card = document.createElement("div");
      card.className = "deck-card" + (picked ? " picked" : "");
      card.title = `${meta.desc}\n${meta.comboDesc}`;
      card.innerHTML = `
        ${meta.heavy ? `<span class="heavy-tag">双人重炮</span>` : ""}
        <span class="deck-check">${picked ? "✓" : ""}</span>
        <div class="dc-emoji">${meta.icon}</div>
        <strong>${meta.shortName}</strong>
        <small>${meta.role} · ${meta.cost}G</small>
      `;
      card.onclick = () => {
        Sound.click();
        if (config.deck.includes(kind)) {
          if (config.deck.length > 1) config.deck = config.deck.filter(k => k !== kind);
        } else if (config.deck.length < Critters.MAX_DECK) {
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
    buildStageCards();
    const info = Maps.STAGES[config.stage];
    const stars = loadBestStars(config.stage);
    document.getElementById("sel-stage-title").textContent = info.title;
    document.getElementById("sel-stage-tag").textContent = info.tag;
    document.getElementById("sel-stage-desc").textContent = info.desc;
    document.getElementById("sel-stage-meta").innerHTML = `
      <span class="meta-chip">🌊 ${info.wavesLabel}</span>
      <span class="meta-chip">${info.bossLabel}</span>
      <span class="meta-chip">🪙 初始 ${info.startGold}G</span>
      <span class="meta-chip">最高 ${stars > 0 ? renderStars(stars) : "未通关"}</span>
    `;

    buildDeckGrid();
    document.getElementById("deck-count-label").textContent = `已选 ${config.deck.length} / ${Critters.MAX_DECK}`;

    document.querySelectorAll(".opt-card[data-mode]").forEach(el => el.classList.toggle("active", el.dataset.mode === config.mode));
    document.querySelectorAll(".opt-card[data-diff]").forEach(el => el.classList.toggle("active", el.dataset.diff === config.diff));

    const h1Id = Heroes.HERO_IDS[config.p1HeroIdx];
    const h2Id = Heroes.HERO_IDS[config.p2HeroIdx];
    const h1 = Heroes.HERO_CATALOG[h1Id];
    const h2 = Heroes.HERO_CATALOG[h2Id];
    const pr1 = Heroes.getProgress(h1Id);
    const pr2 = Heroes.getProgress(h2Id);

    document.getElementById("p1-emoji").textContent = h1.emoji;
    document.getElementById("p1-hero-name").textContent = `P1 · ${h1.shortName}`;
    document.getElementById("p1-hero-sub").textContent = `Lv.${pr1.level} · 技能 Q / R`;

    document.getElementById("p2-emoji").textContent = h2.emoji;
    document.getElementById("p2-hero-name").textContent = `P2 · ${h2.shortName}`;
    document.getElementById("p2-hero-sub").textContent = `Lv.${pr2.level} · 技能 U / O`;
    document.getElementById("slot-p2").classList.toggle("disabled", config.mode === "1p");

    const totalPts = Heroes.HERO_IDS.reduce((acc, id) => acc + Heroes.getProgress(id).points, 0);
    const dot = document.getElementById("select-pt-dot");
    dot.textContent = String(totalPts);
    dot.style.display = totalPts > 0 ? "inline-block" : "none";

    document.getElementById("btn-launch-game").textContent =
      config.mode === "2p" ? "⚔️ 双人协作守卫工坊！" : "⚔️ 单人试玩工坊！";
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
    if (currentScreen === "select") refreshSelectUI();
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
      tab.innerHTML = `<span>${meta.emoji} ${meta.shortName} (Lv.${pr.level})</span>${pr.points > 0 ? `<span class="pt-dot">${pr.points}</span>` : ""}`;
      tab.onclick = () => { Sound.click(); activeHallHeroId = hid; renderHeroHall(); };
      tabsEl.appendChild(tab);
    });

    const meta = Heroes.HERO_CATALOG[activeHallHeroId];
    const pr = Heroes.getProgress(activeHallHeroId);
    const req = Heroes.xpRequired(pr.level);
    const isMax = pr.level >= Heroes.MAX_HERO_LEVEL;
    const xpPct = isMax ? 100 : Math.min(100, Math.round((pr.xp / Math.max(1, req)) * 100));

    document.getElementById("hero-profile-box").innerHTML = `
      <div class="hp-head">
        <div class="hp-big-emoji">${meta.emoji}</div>
        <div>
          <div class="hp-name">${meta.name}</div>
          <div class="hp-role">${meta.role}</div>
          <div class="hp-lv">Lv.${pr.level} / ${Heroes.MAX_HERO_LEVEL} ${isMax ? "(满级)" : `· XP ${pr.xp}/${req}`}</div>
          <div class="xp-bar"><div class="xp-bar-fill" style="width:${xpPct}%"></div></div>
        </div>
      </div>
      <div class="points-banner"><span>⭐ 可用技能点</span><span>${pr.points} 点</span></div>
      <div class="stat-mini-grid">
        <div class="stat-mini">移速 ${meta.stats.speed}</div>
        <div class="stat-mini">搬运 ${meta.stats.carry}</div>
        <div class="stat-mini">工坊 ${meta.stats.craft}</div>
        <div class="stat-mini">战力 ${meta.stats.power}</div>
      </div>
      <div class="passive-box"><strong>核心被动 · ${meta.passiveName}</strong>${meta.passiveDesc}</div>
      <div class="coop-synergy-box"><strong>双人强连携</strong>${meta.coopHint}</div>
    `;

    const listEl = document.getElementById("skill-tree-list");
    listEl.innerHTML = "";
    meta.skills.forEach(sk => {
      const curLv = pr.skills[sk.id] || 0;
      const maxed = curLv >= sk.maxLv;
      const canAdd = !maxed && pr.points > 0;
      const pips = Array.from({ length: sk.maxLv }, (_, i) => `<span class="sk-pip ${i < curLv ? "on" : ""}"></span>`).join("");
      const curTxt = curLv > 0 ? `当前 Lv.${curLv}：${sk.tiers[curLv - 1]}` : "未解锁";
      const nextTxt = !maxed ? ` → 下一级：${sk.tiers[curLv]}` : "（已满级）";
      const row = document.createElement("div");
      row.className = "skill-row";
      row.innerHTML = `
        <div>
          <div class="sk-head">
            <span class="sk-tag">${sk.slot}</span>
            <span class="sk-name">${sk.name}</span>
            <span class="sk-pips">${pips}</span>
          </div>
          <div class="sk-desc">${sk.desc}</div>
          <div class="sk-tiers">${curTxt}${nextTxt}</div>
        </div>
      `;
      const btn = document.createElement("button");
      btn.className = "n-btn n-btn-xs " + (canAdd ? "n-btn-gold" : "n-btn-cream");
      btn.disabled = !canAdd;
      btn.textContent = maxed ? "MAX" : "+ 加点";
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

  // ==========================================================================
  // Floating Text (3D -> 2D Screen Projection) & 3D Particles / VFX
  // ==========================================================================
  const _projVec = new THREE.Vector3();
  function worldToScreen(x, y, z) {
    _projVec.set(x, y, z).project(camera);
    return {
      x: (_projVec.x * 0.5 + 0.5) * window.innerWidth,
      y: (-_projVec.y * 0.5 + 0.5) * window.innerHeight
    };
  }

  function addFloater(x, z, text, color = "#fff6e8", size = 16) {
    if (!state) return;
    const el = document.createElement("div");
    el.className = "floater-item";
    el.textContent = text;
    el.style.color = color;
    el.style.fontSize = `${size}px`;
    floatersLayer.appendChild(el);
    state.floaters.push({ x, y: 1.85, z, el, life: 1.3, maxLife: 1.3 });
  }

  const PARTICLE_GEO = new THREE.SphereGeometry(0.12, 6, 6);
  function addParticles(x, z, color, count = 10, speed = 4.2) {
    if (!state) return;
    const hex = typeof color === "string" ? parseInt(color.replace("#", ""), 16) : color;
    const mat = R3D.makeBasicMat(hex || 0xffd166);
    for (let i = 0; i < count; i++) {
      const mesh = new THREE.Mesh(PARTICLE_GEO, mat);
      const ang = Math.random() * Math.PI * 2;
      const spd = speed * (0.35 + Math.random() * 0.85);
      mesh.position.set(x, 0.55 + Math.random() * 0.4, z);
      vfxGroup.add(mesh);
      state.particles.push({
        mesh,
        vx: Math.cos(ang) * spd,
        vy: 2.2 + Math.random() * 3.0,
        vz: Math.sin(ang) * spd,
        life: 0.38 + Math.random() * 0.35,
        maxLife: 0.72
      });
    }
  }

  function addShockRingVfx(x, z, maxR, colorHex, dur = 0.48) {
    const ring = R3D.makeRing(0.75, 1.0, colorHex, 0.85);
    ring.position.set(x, 0.14, z);
    vfxGroup.add(ring);
    state.fxRings.push({ mesh: ring, maxR, life: dur, maxLife: dur });
  }

  function addLightningBoltVfx(x, z, colorHex = 0xffd166) {
    const geo = new THREE.CylinderGeometry(0.14, 0.28, 12, 6);
    const mat = R3D.makeBasicMat(colorHex, { transparent: true, opacity: 0.92 });
    const bolt = new THREE.Mesh(geo, mat);
    bolt.position.set(x, 6, z);
    vfxGroup.add(bolt);
    state.fxBolts.push({ mesh: bolt, mat, life: 0.36, maxLife: 0.36 });
  }

  function addChainArcVfx(points, colorHex = 0x4cc9f0) {
    const grp = new THREE.Group();
    const mat = R3D.makeBasicMat(colorHex);
    for (let i = 0; i < points.length - 1; i++) {
      const a = points[i], b = points[i + 1];
      const dx = b.x - a.x, dz = b.z - a.z;
      const len = Math.hypot(dx, dz);
      const seg = new THREE.Mesh(new THREE.CylinderGeometry(0.07, 0.07, Math.max(0.1, len), 5), mat);
      seg.position.set((a.x + b.x) / 2, 0.9, (a.z + b.z) / 2);
      seg.rotation.z = Math.PI / 2;
      seg.rotation.y = -Math.atan2(dz, dx);
      grp.add(seg);
    }
    vfxGroup.add(grp);
    state.fxChains.push({ mesh: grp, life: 0.26, maxLife: 0.26 });
  }

  const distXZ = (ax, az, bx, bz) => Math.hypot(ax - bx, az - bz);
  const clamp = (v, lo, hi) => Math.max(lo, Math.min(hi, v));

  // ==========================================================================
  // Walkability, Chasms & Island Helpers (World X/Z Coordinates)
  // ==========================================================================
  function isInAnyIsland(x, z, pad = 0.55) {
    for (const isl of state.stage.islands) {
      if (x >= isl.x1 + pad && x <= isl.x2 - pad && z >= isl.z1 + pad && z <= isl.z2 - pad) return true;
    }
    return false;
  }

  function isInChasm(x, z) {
    if (isInAnyIsland(x, z, 0.45)) return false;
    for (const cz of state.stage.chasmZones) {
      if (x >= cz.x1 - 0.3 && x <= cz.x2 + 0.3 && z >= cz.z1 - 0.3 && z <= cz.z2 + 0.3) return true;
    }
    return false;
  }

  function clampToNearestIsland(x, z, pad = 0.65) {
    if (isInAnyIsland(x, z, pad)) return { x, z };
    let best = { x, z }, bestD = Infinity;
    for (const isl of state.stage.islands) {
      const cx = clamp(x, isl.x1 + pad, isl.x2 - pad);
      const cz = clamp(z, isl.z1 + pad, isl.z2 - pad);
      const d = distXZ(x, z, cx, cz);
      if (d < bestD) { bestD = d; best = { x: cx, z: cz }; }
    }
    return best;
  }

  function isWalkable(x, z, p = null) {
    if (isInAnyIsland(x, z, 0.52)) return true;
    for (const b of state.bridges) {
      if (b.broken) continue;
      if (b.orientation === "v") {
        if (x >= b.x1 + 0.15 && x <= b.x2 - 0.15 && z >= b.z1 - 0.45 && z <= b.z2 + 0.45) return true;
      } else {
        if (x >= b.x1 - 0.45 && x <= b.x2 + 0.45 && z >= b.z1 + 0.15 && z <= b.z2 - 0.15) return true;
      }
    }
    const canCross = p && (
      p.heroId === "platypus" ||
      (p.heroId === "kangaroo" && Heroes.getSkillLv("kangaroo", "riverhop") >= 1)
    );
    if (canCross) {
      for (const cz of state.stage.chasmZones) {
        if (x >= cz.x1 - 0.45 && x <= cz.x2 + 0.45 && z >= cz.z1 - 0.45 && z <= cz.z2 + 0.45) return true;
      }
    }
    return false;
  }

  // ==========================================================================
  // Match Initialization & 3D Entity Creation
  // ==========================================================================
  const PERK_POOL = [
    { id: "gold_windfall", title: "🪙 皇家双人奖金 (+100G)", desc: "金库立刻进账 100 金币，火速召唤重炮或升满 Lv.3 金冠！", apply(s) { s.gold += 100; } },
    { id: "fast_wok", title: "🍳 猛火炼金灶（提速 60%）", desc: "爆炒超级辣更快出锅，双人接力抛投节奏拉满！", apply(s) { s.mods.cookSpeed *= 1.65; } },
    { id: "discount_altar", title: "🏷️ 魔兽祭坛八折券", desc: "本局后续所有【召唤魔兽】与【原地升级】永久打 8 折！", apply(s) { s.mods.costMult *= 0.8; } },
    { id: "mega_splash", title: "🪣 超级冰水溅射", desc: "冰水灭火降温范围扩大 60%，一桶救全岛！", apply(s) { s.mods.splashRadius *= 1.6; } },
    { id: "swift_boots", title: "👟 疾风护符 + 强力抛投", desc: "双英雄移速 +18%，隔河抛投合体弹更远更稳！", apply(s) { s.mods.speedMult *= 1.18; s.mods.throwDist *= 1.18; } },
    { id: "hero_xp_tome", title: "📘 双雄特训秘籍 (+120 XP)", desc: "出战英雄立即获得大量经验值，马上升级解锁 KR 技能！", apply(s) { s.players.forEach(p => awardHeroXp(p, 120)); } }
  ];

  function createMatchState() {
    const stage = Maps.STAGES[config.stage] || Maps.STAGES[1];
    loadStageDiorama(stage.id);
    clearGroup(entitiesGroup);
    clearGroup(vfxGroup);
    clearGroup(altarPreviewGroup);
    floatersLayer.innerHTML = "";

    const isSolo = config.mode === "1p";
    const diffHp = config.diff === "chill" ? 0.82 : (config.diff === "chaos" ? 1.22 : 1.0);
    const diffHeat = config.diff === "chill" ? 0.78 : (config.diff === "chaos" ? 1.2 : 1.0);
    const maxHp = config.diff === "chill" ? 12 : (config.diff === "chaos" ? 8 : 10);
    const startGold = Math.round(stage.startGold * (config.diff === "chill" ? 1.25 : (config.diff === "chaos" ? 0.85 : 1.0)));

    const s = {
      stage,
      stageId: stage.id,
      mode: config.mode,
      isSolo,
      deck: [...config.deck],
      gold: startGold,
      enemyHpMult: diffHp,
      phase: "playing",
      paused: false,
      time: 0,
      waveIndex: 0,
      waveTimer: 0,
      spawnedFlags: [],
      bannerTimer: 4.8,
      baseHp: maxHp,
      maxBaseHp: maxHp,
      ultEnergy: 0,
      leverLeftTimer: 0,
      leverRightTimer: 0,
      dragonSneezeTimer: 0,
      dragonHurtTimer: 0,
      timeFreezeTimer: 0,
      zenDomainTimer: 0,
      zenDomainDps: 0,
      windCooldown: 11.0,
      windActive: 0,
      windDir: 1,
      kills: 0,
      shake: 0,
      coop: Coop.createCoopState(),
      bridges: stage.bridges.map(b => ({ ...b, broken: false, repair: 100 })),
      woks: stage.stations.filter(st => st.type === "wok").map(st => ({
        id: st.id, x: st.x, z: st.z, item: null, progress: 0, onFire: false, frozenTimer: 0, cookBoost: 1.0
      })),
      mods: {
        cookSpeed: 1.0, heatMult: (isSolo ? 0.75 : 1.0) * diffHeat,
        splashRadius: 3.4, speedMult: isSolo ? 1.12 : 1.0,
        throwDist: 1.0, costMult: 1.0, goldMult: 1.0
      },
      takenPerks: new Set(),
      players: [],
      critters: [],
      looseItems: [],
      flyingItems: [],
      enemies: [],
      projectiles: [],
      trees: [],
      particles: [],
      fxRings: [],
      fxBolts: [],
      fxChains: [],
      floaters: []
    };

    // Spawn Heroes
    const h1 = Heroes.HERO_IDS[config.p1HeroIdx];
    const h2 = Heroes.HERO_IDS[config.p2HeroIdx];
    const sp1 = stage.spawns[0] || { x: -6, z: 0, fx: 1 };
    const sp2 = stage.spawns[1] || { x: 6, z: 0, fx: -1 };
    s.players.push(createPlayerEntity(1, h1, sp1.x, sp1.z, sp1.fx || 1));
    if (!isSolo) s.players.push(createPlayerEntity(2, h2, sp2.x, sp2.z, sp2.fx || -1));

    // Build 4-Rune Altar mini 3D previews + price tags
    s.altarTags = [];
    stage.altarSlots.forEach(slot => {
      const kind = s.deck[slot.idx];
      if (!kind) return;
      const preview = Critters.createCritterMesh(kind);
      preview.scale.setScalar(0.54);
      preview.position.set(slot.x, 0.45, slot.z);
      if (preview.userData.rig) {
        if (preview.userData.rig.bar) preview.userData.rig.bar.visible = false;
        if (preview.userData.rig.tag) preview.userData.rig.tag.visible = false;
      }
      altarPreviewGroup.add(preview);
      const tag = R3D.makeBillboardTag(`${Critters.CATALOG[kind].shortName} ${Critters.CATALOG[kind].cost}G`, "#2f1f44", "#ffd166");
      tag.position.set(slot.x, 1.55, slot.z);
      tag.scale.set(2.15, 0.52, 1);
      altarPreviewGroup.add(tag);
      s.altarTags.push({ idx: slot.idx, kind, preview, tag });
    });

    // Starter critter on Pad 0!
    const starterKind = s.deck.find(k => !Critters.CATALOG[k].isRoadblock) || s.deck[0];
    const starterPad = Critters.CATALOG[starterKind].isRoadblock ? stage.roadPads[0] : stage.turretPads[0];
    const starter = createCritterEntity(starterKind, starterPad.x, starterPad.z, starterPad.id, 0);
    s.critters.push(starter);

    showWaveBanner(stage.waves[0].name, stage.waves[0].hint);
    return s;
  }

  function createPlayerEntity(id, heroId, x, z, fx) {
    const meta = Heroes.HERO_CATALOG[heroId];
    const mesh = Heroes.createHeroMesh(heroId, id);
    mesh.position.set(x, 0, z);
    entitiesGroup.add(mesh);
    return {
      id, heroId,
      name: `P${id}·${meta.shortName}`,
      x, z, fx, fz: 0.01, glideVx: 0, glideVz: 0, moving: false,
      holding: null, // null | {type:"item", kind, mesh} | {type:"critter", ref} | {type:"heavy_coop", ref} | {type:"teammate", ref}
      carriedByTeammate: null,
      launchFly: null, // when Kangaroo launches teammate across chasm!
      pouch: null, pouchCook: 0,
      swingAnim: 0, stunTimer: 0,
      sk1Cd: 0, ultCd: 0,
      awakeTimer: 0, sleepTimer: 0, snoreTick: 0, zenTick: 0,
      rageTimer: 0, boostTimer: 0, boostMult: 1.0,
      wasInChasm: false,
      mesh
    };
  }

  function createCritterEntity(kind, x, z, padId = null, spentGold = 0) {
    const meta = Critters.CATALOG[kind];
    const mesh = Critters.createCritterMesh(kind);
    mesh.position.set(x, 0, z);
    entitiesGroup.add(mesh);
    const base = {
      id: nextId++, kind, level: 1, x, z, padId, spentGold,
      isHeavy: Boolean(meta.heavy),
      carriedBy: null, stolenBy: null,
      cooldown: 0, recoil: 0, aimYaw: 0,
      aimCharge: 0, aimFireRateMult: 1, aimDmgMult: 1,
      comboPowered: false,
      onFire: false, frozenTimer: 0,
      mesh
    };
    if (kind === "dragon") return { ...base, charges: meta.rawCharges[0], maxAmmo: meta.friedCharges[0], chargeType: "raw_chili", heat: 0, overheated: false };
    if (kind === "turtle") return { ...base, hp: meta.maxHp[0], maxHp: meta.maxHp[0], grumpy: false };
    if (kind === "slime") return { ...base, element: "frost", ammo: meta.ammoPerFeed[0], maxAmmo: meta.ammoPerFeed[0] };
    return { ...base, ammo: meta.ammoPerFeed[0], maxAmmo: meta.ammoPerFeed[0], spicyTimer: 0 };
  }

  function syncPlayerHoldMesh(p) {
    const anchor = p.mesh && p.mesh.userData.rig && p.mesh.userData.rig.holdAnchor;
    if (!anchor) return;
    while (anchor.children.length > 0) anchor.remove(anchor.children[0]);
    if (p.holding && p.holding.type === "item") {
      const m = R3D.createItemMesh(p.holding.kind);
      m.scale.setScalar(1.05);
      anchor.add(m);
    }
    const pouchAnchor = p.mesh.userData.rig.pouchAnchor;
    if (pouchAnchor) {
      while (pouchAnchor.children.length > 0) pouchAnchor.remove(pouchAnchor.children[0]);
      if (p.pouch) {
        const pm = R3D.createItemMesh(p.pouch);
        pm.scale.setScalar(0.68);
        pouchAnchor.add(pm);
      }
    }
  }

  function spawnGroundItem(kind, x, z, relayOwnerId = null) {
    const pt = clampToNearestIsland(x, z, 0.7);
    const mesh = R3D.createItemMesh(kind);
    mesh.position.set(pt.x, 0.08, pt.z);
    entitiesGroup.add(mesh);
    state.looseItems.push({
      id: nextId++, kind, x: pt.x, z: pt.z,
      relayOwnerId, relayTimer: relayOwnerId ? 1.8 : 0,
      mesh
    });
  }

  function removeGroundItem(it) {
    if (it.mesh) entitiesGroup.remove(it.mesh);
    state.looseItems = state.looseItems.filter(o => o !== it);
  }

  // Shared fx callback bundle for OverRushedCoop
  const coopFx = {
    addFloater: (x, z, text, color) => addFloater(x, z, text, color, 16),
    addParticles: (x, z, color, count) => addParticles(x, z, color, count, 4.5),
    applyDamage: (enemy, dmg, opts) => applyDamage(enemy, dmg, opts),
    dist: (a, b) => Math.hypot((a.x || 0) - (b.x || 0), (a.z || 0) - (b.z || 0)),
    addGold: (amt) => { if (state) state.gold += amt; },
    spawnGroundItem: (kind, x, z) => spawnGroundItem(kind, x, z),
    healDragon: (amt) => { if (state) state.baseHp = Math.min(state.maxBaseHp, state.baseHp + amt); }
  };

  function countCritter(kind) { return state.critters.filter(c => c.kind === kind).length; }
  function getSummonCost(kind) {
    const meta = Critters.CATALOG[kind];
    const owned = countCritter(kind);
    if (owned >= meta.cap) return -1;
    return Math.round(meta.cost * (owned === 0 ? 1.0 : 1.45) * state.mods.costMult);
  }
  function getUpgradeCost(c) {
    if (!c || c.level >= 3 || c.carriedBy || c.stolenBy || !c.padId) return 0;
    return Math.round(Critters.CATALOG[c.kind].upgradeCosts[c.level - 1] * state.mods.costMult);
  }

  function awardHeroXp(p, amt) {
    const res = Heroes.grantXp(p.heroId, amt);
    if (res.leveledUp) {
      Sound.levelup();
      addParticles(p.x, p.z, 0xffd166, 18, 5);
      addFloater(p.x, p.z, `⭐ ${p.name} 升至 Lv.${res.level}! +2 技能点`, "#ffd166", 18);
    }
  }

  function showWaveBanner(title, sub) {
    wbTitleEl.textContent = title;
    wbSubEl.textContent = sub;
    waveBannerEl.classList.remove("hidden");
    if (state) state.bannerTimer = 4.8;
  }

  // ==========================================================================
  // Hero Active Skill (Q/U) & Ultimate (R/O) + Dual-Hero Combo Synergy!
  // ==========================================================================
  function findMostDangerousEnemy() {
    let best = null, bestSc = -1e9;
    for (const e of state.enemies) {
      const sc = (e.carryingCritter ? 5000 : 0) + (e.isBoss ? 800 : 0) + e.x * 20;
      if (sc > bestSc) { bestSc = sc; best = e; }
    }
    return best;
  }

  function doHeroActive(p) {
    if (p.stunTimer > 0 || p.sleepTimer > 0 || p.carriedByTeammate) {
      if (p.sleepTimer > 0) addFloater(p.x, p.z, "💤 考拉睡着中! 快叫队友拍醒!", "#ffb3c1", 14);
      return;
    }
    if (p.sk1Cd > 0) return;

    // Register with Co-op Engine for 「🌈 双雄合击·虹光天罚」 (Q + U within 2.6s)!
    Coop.registerHeroSkillCast(state, p, coopFx);

    if (p.heroId === "koala") {
      const lv = Math.max(1, Heroes.getSkillLv("koala", "lightning"));
      const baseDmg = [120, 185, 270][lv - 1];
      const rageMult = p.rageTimer > 0 ? 1.65 : 1.0;
      const dmg = Math.round(baseDmg * rageMult);
      const target = findMostDangerousEnemy();
      if (!target) { addFloater(p.x, p.z, "场上暂无敌人", "#e0d0f5", 13); return; }
      p.sk1Cd = 8.0;
      state.shake = 0.3;
      Sound.thunder();
      addLightningBoltVfx(target.x, target.z, 0xffd166);
      addShockRingVfx(target.x, target.z, 3.6, 0xffd166, 0.42);
      addParticles(target.x, target.z, 0xffd166, 18, 5);
      addFloater(target.x, target.z, `⚡ 桉树天雷! -${dmg}`, "#ffd166", 19);
      for (const e of state.enemies) {
        if (distXZ(target.x, target.z, e.x, e.z) <= 3.6) {
          applyDamage(e, dmg, { isHeroSkill: true, armorBypass: 1.0 });
          e.stunTimer = Math.max(e.stunTimer, 2.0 + lv * 0.4);
          if (e.carryingCritter) { rescueCritter(e.carryingCritter, p); e.carryingCritter = null; }
        }
      }
      awardHeroXp(p, 9);
    } else if (p.heroId === "kangaroo") {
      const lv = Math.max(1, Heroes.getSkillLv("kangaroo", "uppercut"));
      const dmg = [85, 130, 185][lv - 1];
      p.sk1Cd = 7.0; p.swingAnim = 0.3; state.shake = 0.25;
      Sound.punch();
      addShockRingVfx(p.x + p.fx * 1.4, p.z + p.fz * 1.4, 5.2, 0xff5a36, 0.35);
      for (const e of state.enemies) {
        if (distXZ(p.x, p.z, e.x, e.z) <= 5.8) {
          applyDamage(e, dmg, { isHeroSkill: true, armorBypass: 0.75 });
          e.stunTimer = Math.max(e.stunTimer, 1.8 + lv * 0.5);
          if (!e.fleeing) e.x = Math.max(-16, e.x - 2.4);
          if (e.carryingCritter) { rescueCritter(e.carryingCritter, p); e.carryingCritter = null; }
        }
      }
      addFloater(p.x, p.z, "🥊 隔栏重拳轰飞!", "#ff7b54", 17);
      awardHeroXp(p, 9);
    } else if (p.heroId === "rabbit") {
      const lv = Math.max(1, Heroes.getSkillLv("rabbit", "carrots"));
      const count = [4, 6, 9][lv - 1];
      const dmg = [42, 58, 76][lv - 1];
      if (state.enemies.length === 0) { addFloater(p.x, p.z, "场上暂无敌人", "#e0d0f5", 13); return; }
      p.sk1Cd = 7.0; Sound.magic();
      addFloater(p.x, p.z, `🥕 追踪胡萝卜 ×${count}!`, "#ff9f1c", 17);
      const sorted = [...state.enemies].sort((a, b) => (b.carryingCritter ? 1 : 0) - (a.carryingCritter ? 1 : 0) || a.hp - b.hp);
      for (let i = 0; i < count; i++) {
        spawnProjectile("carrot", p.x, p.z, sorted[i % sorted.length], dmg, { speed: 18, armorBypass: 0.6, isHeroSkill: true, bountyMark: true });
      }
      awardHeroXp(p, 9);
    } else if (p.heroId === "capybara") {
      const lv = Math.max(1, Heroes.getSkillLv("capybara", "zen_tea"));
      const r = [6.2, 7.6, 9.2][lv - 1];
      const dmg = [75, 118, 168][lv - 1];
      p.sk1Cd = 8.0; Sound.bell();
      addShockRingVfx(p.x, p.z, r, 0xffd166, 0.5);
      addParticles(p.x, p.z, 0x80ed99, 18, 5);
      for (const c of state.critters) {
        if (distXZ(p.x, p.z, c.x, c.z) <= r) {
          c.onFire = false; c.frozenTimer = 0;
          if (c.kind === "dragon") { c.overheated = false; c.heat = 0; }
          if (c.kind === "turtle") { c.hp = Math.min(c.maxHp, c.hp + Math.round(c.maxHp * 0.3)); c.grumpy = false; }
        }
      }
      for (const w of state.woks) { if (distXZ(p.x, p.z, w.x, w.z) <= r) { w.onFire = false; w.frozenTimer = 0; } }
      for (const e of state.enemies) {
        if (distXZ(p.x, p.z, e.x, e.z) <= r) {
          applyDamage(e, dmg, { isHeroSkill: true, armorBypass: 1.0 });
          e.slowTimer = Math.max(e.slowTimer, 4.5);
          e.slowAmt = Math.max(e.slowAmt, 0.52);
        }
      }
      addFloater(p.x, p.z, "🍊 头顶橘子禅波! 灭火破冰+稳态!", "#ffd166", 17);
      awardHeroXp(p, 9);
    } else if (p.heroId === "platypus") {
      const lv = Math.max(1, Heroes.getSkillLv("platypus", "venom_dart"));
      const spyLv = Heroes.getSkillLv("platypus", "bounty_spy");
      const count = [3, 4, 6][lv - 1];
      const dmg = [58, 82, 108][lv - 1];
      if (state.enemies.length === 0) { addFloater(p.x, p.z, "场上暂无敌人", "#e0d0f5", 13); return; }
      p.sk1Cd = spyLv >= 3 ? 5.2 : 6.5; Sound.magic();
      addFloater(p.x, p.z, `🦆 剧毒飞镖 ×${count}! 融甲破防!`, "#2dd4bf", 17);
      const sorted = [...state.enemies].sort((a, b) => (b.carryingCritter ? 1 : 0) - (a.carryingCritter ? 1 : 0) || b.x - a.x);
      for (let i = 0; i < count; i++) {
        spawnProjectile("venom_dart", p.x, p.z, sorted[i % sorted.length], dmg, {
          speed: 19, armorBypass: 1.0, applyAcid: true, statusDur: 5.5, isHeroSkill: true,
          spyBonus: [0, 0.3, 0.55, 0.85][spyLv]
        });
      }
      awardHeroXp(p, 9);
    }
  }

  function doHeroUlt(p) {
    if (p.stunTimer > 0 || p.sleepTimer > 0 || p.ultCd > 0 || p.carriedByTeammate) return;
    const meta = Heroes.HERO_CATALOG[p.heroId];
    const ultSkill = meta.skills[4];
    const lv = Heroes.getSkillLv(p.heroId, ultSkill.id);
    if (lv <= 0) { addFloater(p.x, p.z, "先点【⭐ 技能加点】解锁必杀技!", "#ffd166", 14); return; }

    if (p.heroId === "koala") {
      const target = findMostDangerousEnemy();
      if (!target) return;
      p.ultCd = 22.0; state.shake = 0.4; Sound.boom(true);
      const dmg = [200, 290, 390][lv - 1];
      const dur = [4.5, 6.0, 7.5][lv - 1];
      const treeGrp = new THREE.Group();
      treeGrp.position.set(target.x, 0, target.z);
      R3D.addPart(treeGrp, new THREE.CylinderGeometry(0.28, 0.38, 1.4, 8), R3D.makeToonMat(0x8f562b), [0, 0.7, 0]);
      R3D.addPart(treeGrp, new THREE.DodecahedronGeometry(1.05, 1), R3D.makeToonMat(0x40916c), [0, 1.85, 0]);
      vfxGroup.add(treeGrp);
      state.trees.push({ x: target.x, z: target.z, life: dur, maxLife: dur, mesh: treeGrp });
      addShockRingVfx(target.x, target.z, 4.2, 0x80ed99, 0.5);
      for (const e of state.enemies) {
        if (distXZ(target.x, target.z, e.x, e.z) <= 4.2) {
          applyDamage(e, dmg, { isHeroSkill: true, armorBypass: 1.0 });
          e.stunTimer = Math.max(e.stunTimer, 1.8);
        }
      }
      addFloater(target.x, target.z, `🌳 巨型桉树降临! 卡路 ${dur}s`, "#80ed99", 19);
    } else if (p.heroId === "kangaroo") {
      if (state.enemies.length === 0) return;
      p.ultCd = 20.0; Sound.punch(); state.shake = 0.35;
      const count = [6, 9, 12][lv - 1], dmg = [52, 68, 86][lv - 1];
      const sorted = [...state.enemies].sort((a, b) => b.x - a.x);
      for (let i = 0; i < count; i++) {
        spawnProjectile("glove", p.x, p.z, sorted[i % sorted.length], dmg, { speed: 19, aoe: 1.8, armorBypass: 1.0, knockback: 1.8, isHeroSkill: true });
      }
      addFloater(p.x, p.z, `🥊 拳王风暴 ×${count}!!`, "#ff5a36", 19);
    } else if (p.heroId === "rabbit") {
      p.ultCd = 24.0;
      const dur = [4.5, 6.0, 7.5][lv - 1];
      state.timeFreezeTimer = Math.max(state.timeFreezeTimer, dur);
      Sound.clock();
      addShockRingVfx(p.x, p.z, 18, 0xffd166, 0.7);
      addFloater(0, 0, `⏱️ 爱丽丝怀表 ${dur}s! 接力抛投双倍出🌟合体弹!`, "#ffd166", 20);
    } else if (p.heroId === "capybara") {
      p.ultCd = 24.0;
      const dur = [5.5, 7.0, 8.5][lv - 1];
      state.zenDomainTimer = Math.max(state.zenDomainTimer, dur);
      state.zenDomainDps = [0, 32, 54][lv - 1];
      Sound.win();
      addShockRingVfx(0, 0, 18, 0x80ed99, 0.75);
      for (const c of state.critters) { c.onFire = false; c.frozenTimer = 0; if (c.kind === "dragon") { c.overheated = false; c.heat = 0; } }
      for (const w of state.woks) { w.onFire = false; w.frozenTimer = 0; }
      addFloater(0, 0, `🦫 绝对情绪稳定领域 ${dur}s! 全图免疫+攻速+45%!`, "#80ed99", 20);
    } else if (p.heroId === "platypus") {
      p.ultCd = 21.0; Sound.boom(true); state.shake = 0.35;
      const count = [5, 7, 9][lv - 1], dmg = [105, 145, 195][lv - 1];
      for (const c of state.critters) { c.onFire = false; if (c.kind === "dragon") { c.overheated = false; c.heat = 0; } }
      for (const w of state.woks) w.onFire = false;
      const sorted = [...state.enemies].sort((a, b) => b.x - a.x);
      for (let i = 0; i < count; i++) {
        if (sorted.length > 0) {
          spawnProjectile("venom_bomb", p.x, p.z, sorted[i % sorted.length], dmg, { speed: 16, aoe: 3.2, armorBypass: 1.0, applyAcid: true, statusDur: 6.0, isHeroSkill: true });
        }
      }
      addFloater(0, 0, `🦆 特工毒水空投 ×${count}!! 全图灭火+剧毒轰炸!`, "#2dd4bf", 20);
    }
    awardHeroXp(p, 15);
  }

  // ==========================================================================
  // Player Grab / Drop / Feed / Heavy 2P Lift / Teammate Launch (F / K)
  // ==========================================================================
  function tryRabbitDuplicate(p, kind) {
    if (p.heroId !== "rabbit") return;
    const lv = Heroes.getSkillLv("rabbit", "hattrick");
    const prob = [0.25, 0.45, 0.65, 0.85][lv];
    if (Math.random() < prob) {
      spawnGroundItem(kind, p.x + (Math.random() - 0.5) * 1.4, p.z + (Math.random() - 0.5) * 1.4);
      Sound.magic();
      addFloater(p.x, p.z, "🎩 买一送一!", "#e0aaff", 15);
    }
  }

  function popKangarooPouch(p) {
    if (p.heroId === "kangaroo" && !p.holding && p.pouch) {
      p.holding = { type: "item", kind: p.pouch };
      p.pouch = null; p.pouchCook = 0;
      syncPlayerHoldMesh(p);
    }
  }

  function doPickDrop(p) {
    if (p.stunTimer > 0 || p.sleepTimer > 0 || p.carriedByTeammate || p.launchFly) return;

    // 0. If currently doing 2P Heavy Carry -> Release together!
    if (p.holding && p.holding.type === "heavy_coop") {
      Coop.tryStartOrReleaseHeavyLift(state, p, p.holding.ref, coopFx);
      state.players.forEach(syncPlayerHoldMesh);
      return;
    }

    // 0.5 If Kangaroo is carrying teammate -> set teammate down gently
    if (p.holding && p.holding.type === "teammate") {
      const mate = p.holding.ref;
      mate.carriedByTeammate = null;
      const pt = clampToNearestIsland(p.x + p.fx * 1.1, p.z + p.fz * 1.1, 0.6);
      mate.x = pt.x; mate.z = pt.z;
      p.holding = null; Sound.drop();
      return;
    }

    // Kangaroo pouch stash when hands full
    if (p.holding && p.holding.type === "item" && p.heroId === "kangaroo" && !p.pouch) {
      for (const w of state.woks) {
        if (w.item === "fried_chili" && distXZ(p.x, p.z, w.x, w.z) < 2.0) {
          p.pouch = "fried_chili"; p.pouchCook = 0; w.item = null; w.progress = 0;
          Sound.pick(); addFloater(p.x, p.z, "🦘 爆炒辣入袋!", "#ffd166", 14);
          syncPlayerHoldMesh(p); return;
        }
      }
      for (const st of state.stage.stations) {
        if (st.type === "dispenser" && distXZ(p.x, p.z, st.x, st.z) < 2.0) {
          p.pouch = st.gives; p.pouchCook = 0;
          Sound.pick(); addFloater(p.x, p.z, "🦘 装进育儿袋!", "#ff9f1c", 14);
          syncPlayerHoldMesh(p); return;
        }
      }
    }

    // EMPTY HANDS: Pick up from Wok / Ground (with Relay Catch!) / Dispenser / Critter (1P or Heavy 2P!) / Kangaroo Teammate!
    if (!p.holding) {
      // 1. Cooked Wok
      for (const w of state.woks) {
        if (w.item === "fried_chili" && distXZ(p.x, p.z, w.x, w.z) < 2.1) {
          p.holding = { type: "item", kind: "fried_chili" };
          w.item = null; w.progress = 0;
          Sound.pick(); syncPlayerHoldMesh(p);
          tryRabbitDuplicate(p, "fried_chili");
          return;
        }
      }
      // 2. Ground Item (if thrown by partner within 1.8s -> 🌟 Relay Combo Core!)
      let bestIt = null, bestD = 2.0;
      for (const it of state.looseItems) {
        const d = distXZ(p.x, p.z, it.x, it.z);
        if (d < bestD) { bestD = d; bestIt = it; }
      }
      if (bestIt) {
        let kind = bestIt.kind;
        if (bestIt.relayOwnerId && bestIt.relayOwnerId !== p.id && bestIt.relayTimer > 0) {
          kind = Coop.onRelayCatch(state, p, { kind, ownerId: bestIt.relayOwnerId }, coopFx);
        } else {
          Sound.pick();
        }
        p.holding = { type: "item", kind };
        removeGroundItem(bestIt);
        syncPlayerHoldMesh(p);
        return;
      }
      // 3. Dispenser Crate / Ice Well
      for (const st of state.stage.stations) {
        if (st.type === "dispenser" && distXZ(p.x, p.z, st.x, st.z) < 2.2) {
          p.holding = { type: "item", kind: st.gives };
          Sound.pick(); syncPlayerHoldMesh(p);
          if (st.gives !== "ice_water") tryRabbitDuplicate(p, st.gives);
          return;
        }
      }
      // 4. Critter (Light -> 1P lift; Heavy -> Mandatory 2P Twin-Lift!)
      let bestC = null, bestCD = 3.2;
      for (const c of state.critters) {
        if (c.carriedBy || c.stolenBy) continue;
        const reach = c.kind === "turtle" ? 3.4 : 2.3;
        const d = distXZ(p.x, p.z, c.x, c.z);
        if (d < reach && d < bestCD) { bestCD = d; bestC = c; }
      }
      if (bestC) {
        if (bestC.isHeavy && !state.isSolo) {
          Coop.tryStartOrReleaseHeavyLift(state, p, bestC, coopFx);
          return;
        }
        bestC.carriedBy = p.id; bestC.padId = null;
        p.holding = { type: "critter", ref: bestC };
        Sound.pick(); addFloater(p.x, p.z, "抱起魔兽!", "#ffd166", 14);
        return;
      }
      // 5. Kangaroo Teammate Scoop (Co-op Hero Launch!) OR Waking Koala Carry!
      for (const mate of state.players) {
        if (mate === p || mate.carriedByTeammate || mate.launchFly) continue;
        if (distXZ(p.x, p.z, mate.x, mate.z) < 2.0) {
          if (mate.sleepTimer > 0) {
            wakeUpKoalaCoop(mate, p);
            return;
          }
          if (p.heroId === "kangaroo") {
            mate.carriedByTeammate = p.id;
            p.holding = { type: "teammate", ref: mate };
            Sound.pick();
            addFloater(p.x, p.z, "🦘 抱起队友! 按G/L发射过河!", "#ffd166", 16);
            return;
          }
        }
      }
      return;
    }

    // HOLDING ITEM: Splash / Cook / Binary Feed / Drop
    if (p.holding.type === "item") {
      const kind = p.holding.kind;
      const fxPos = p.x + p.fx * 0.9, fzPos = p.z + p.fz * 0.9;

      if (kind === "ice_water") {
        const nearEmptyConduct = state.critters.find(c => (c.kind === "slime" || c.kind === "hedgehog") && !Critters.isCritterLoaded(c) && !c.carriedBy && !c.stolenBy && !c.onFire && distXZ(fxPos, fzPos, c.x, c.z) < 2.5);
        const didCool = splashWaterAt(fxPos, fzPos);
        if (nearEmptyConduct) {
          feedCritter(nearEmptyConduct, "ice_water", p);
          p.holding = null; syncPlayerHoldMesh(p); popKangarooPouch(p); return;
        }
        if (didCool) {
          p.holding = null; syncPlayerHoldMesh(p); popKangarooPouch(p); awardHeroXp(p, 4); return;
        }
      }
      if (kind === "raw_chili") {
        for (const w of state.woks) {
          if (!w.item && !w.onFire && w.frozenTimer <= 0 && distXZ(p.x, p.z, w.x, w.z) < 2.2) {
            w.item = "raw_chili"; w.progress = 0;
            w.cookBoost = p.heroId === "koala" ? (1.35 + [0, 0.35, 0.65, 1.0][Heroes.getSkillLv("koala", "slowcook")]) : 1.0;
            p.holding = null; syncPlayerHoldMesh(p); Sound.sizzle();
            addFloater(w.x, w.z, "🔥 下锅爆炒!", "#ff9f1c", 14);
            awardHeroXp(p, 4); popKangarooPouch(p); return;
          }
        }
      }
      const feedRes = tryFeedNearbyCritter(fxPos, fzPos, kind, 2.6, p);
      if (feedRes === true) { p.holding = null; syncPlayerHoldMesh(p); popKangarooPouch(p); return; }
      if (feedRes === "loaded") return;

      spawnGroundItem(kind, fxPos, fzPos);
      p.holding = null; syncPlayerHoldMesh(p); Sound.drop(); popKangarooPouch(p);
      return;
    }

    // HOLDING LIGHT CRITTER: Place on Pad
    if (p.holding.type === "critter") {
      const c = p.holding.ref;
      const pads = c.kind === "turtle" ? state.stage.roadPads : state.stage.turretPads;
      const reach = c.kind === "turtle" ? 3.8 : 2.6;
      let bestPad = null, bestD = reach;
      for (const pad of pads) {
        if (state.critters.some(o => o !== c && o.padId === pad.id)) continue;
        const d = distXZ(p.x, p.z, pad.x, pad.z);
        if (d < bestD) { bestD = d; bestPad = pad; }
      }
      if (bestPad) {
        c.x = bestPad.x; c.z = bestPad.z; c.padId = bestPad.id;
        c.carriedBy = null; p.holding = null; Sound.drop();
        addFloater(c.x, c.z, c.kind === "turtle" ? "🐢 石龟卡位!" : "✨ 魔兽就位!", "#80ed99", 15);
        popKangarooPouch(p);
        return;
      }
      const pt = clampToNearestIsland(p.x, p.z, 0.7);
      c.x = pt.x; c.z = pt.z; c.padId = null; c.carriedBy = null;
      p.holding = null; Sound.drop(); popKangarooPouch(p);
    }
  }

  function doThrow(p) {
    if (p.stunTimer > 0 || p.sleepTimer > 0 || !p.holding || p.carriedByTeammate) return;

    // Kangaroo Teammate Launch across Chasm!
    if (p.holding.type === "teammate") {
      const mate = p.holding.ref;
      mate.carriedByTeammate = null;
      p.holding = null;
      const dest = clampToNearestIsland(p.x + p.fx * 9.5, p.z + p.fz * 9.5, 0.8);
      mate.launchFly = { sx: p.x, sz: p.z, tx: dest.x, tz: dest.z, t: 0, dur: 0.55 };
      Sound.toss();
      addFloater(p.x, p.z, "🦘 袋鼠弹射队友!!", "#ffd166", 18);
      return;
    }

    if (p.holding.type !== "item") {
      addFloater(p.x, p.z, "小魔兽不能乱扔!", "#ff8fab", 13);
      return;
    }
    const kind = p.holding.kind;
    p.holding = null;
    syncPlayerHoldMesh(p);
    const hMeta = Heroes.HERO_CATALOG[p.heroId];
    const hrLv = p.heroId === "kangaroo" ? Heroes.getSkillLv("kangaroo", "homerun") : 0;
    const speed = 17.5 * hMeta.throwMult * [1, 1.2, 1.4, 1.6][hrLv] * state.mods.throwDist;
    const mesh = R3D.createItemMesh(kind);
    mesh.position.set(p.x + p.fx * 0.7, 0.9, p.z + p.fz * 0.7);
    entitiesGroup.add(mesh);
    const dur = 0.52;
    const tx = p.x + p.fx * (0.7 + speed * dur);
    const tz = p.z + p.fz * (0.7 + speed * dur);
    const landPt = clampToNearestIsland(tx, tz, 0.7);
    state.flyingItems.push({
      id: nextId++, kind, ownerId: p.id, ownerHero: p.heroId, homerunLv: hrLv,
      x: p.x + p.fx * 0.7, z: p.z + p.fz * 0.7,
      vx: p.fx * speed, vz: p.fz * speed,
      targetX: landPt.x, targetZ: landPt.z,
      t: 0, dur, mesh
    });
    Sound.toss();
    popKangarooPouch(p);
  }

  // ==========================================================================
  // Player Interact (E / J): Wake Koala, Ring Co-op Bell, Pull Lever, Summon, Upgrade, Bonk, Repair
  // ==========================================================================
  function doInteract(p) {
    if (p.stunTimer > 0 || p.sleepTimer > 0 || p.carriedByTeammate) return;
    p.swingAnim = 0.24;

    // 0. WAKE UP SLEEPING KOALA -> 「⚡ 起床气双人天雷」!
    for (const mate of state.players) {
      if (mate !== p && mate.sleepTimer > 0 && distXZ(p.x, p.z, mate.x, mate.z) < 2.6) {
        wakeUpKoalaCoop(mate, p);
        return;
      }
    }

    // 1. BONK Sack Poacher
    const tailLv = p.heroId === "platypus" ? Heroes.getSkillLv("platypus", "tail_slap") : 0;
    const bonkReach = tailLv >= 1 ? 5.2 : 3.8;
    let bonked = false;
    for (const e of state.enemies) {
      if (e.kind === "poacher" && distXZ(p.x, p.z, e.x, e.z) < bonkReach) {
        e.hp -= tailLv >= 1 ? 95 : 52;
        e.stunTimer = tailLv >= 2 ? 2.6 : 1.7;
        bonked = true; Sound.bonk();
        addParticles(e.x, e.z, 0xffd166, 12, 4.5);
        addFloater(e.x, e.z, "🔨 拍晕偷猎贼!", "#ffd166", 16);
        if (e.carryingCritter) { rescueCritter(e.carryingCritter, p); e.carryingCritter = null; }
        awardHeroXp(p, 8);
      }
    }
    if (bonked) return;

    // 2. RING TWIN CO-OP BELL TOWER (Boss Shield Break!)
    for (const st of state.stage.stations) {
      if (st.type === "coop_bell" && distXZ(p.x, p.z, st.x, st.z) < 2.4) {
        Coop.tryRingCoopBell(state, p, st.side, st, coopFx);
        awardHeroXp(p, 6);
        return;
      }
    }

    // 3. PULL TWIN RED ULTIMATE LEVER
    for (const st of state.stage.stations) {
      if (st.type === "lever" && distXZ(p.x, p.z, st.x, st.z) < 2.2) {
        if (state.ultEnergy >= 100) {
          Sound.bell();
          if (st.side === "left") {
            state.leverLeftTimer = 3.8;
            addFloater(st.x, st.z, "🔴 左杆拉下! 快拉右杆!", "#ffd166", 16);
            if (state.isSolo) state.leverRightTimer = 3.8;
          } else {
            state.leverRightTimer = 3.8;
            addFloater(st.x, st.z, "🔴 右杆拉下! 快拉左杆!", "#ffd166", 16);
            if (state.isSolo) state.leverLeftTimer = 3.8;
          }
          if (state.leverLeftTimer > 0 && state.leverRightTimer > 0) triggerDragonSneeze();
          return;
        } else {
          addFloater(st.x, st.z, `喷嚏充能 ${Math.floor(state.ultEnergy)}%/100%`, "#e0d0f5", 13.5);
          return;
        }
      }
    }

    // 4. Smash Frost Ice on Critters & Woks
    for (const c of state.critters) {
      if (c.frozenTimer > 0 && distXZ(p.x, p.z, c.x, c.z) < 2.8) {
        c.frozenTimer = 0; Sound.bonk();
        addParticles(c.x, c.z, 0x90e0ef, 14, 4.5);
        addFloater(c.x, c.z, "🔨 砸冰解冻!", "#90e0ef", 16);
        return;
      }
    }
    for (const w of state.woks) {
      if (w.frozenTimer > 0 && distXZ(p.x, p.z, w.x, w.z) < 2.4) {
        w.frozenTimer = 0; Sound.bonk();
        addParticles(w.x, w.z, 0x90e0ef, 12, 4);
        addFloater(w.x, w.z, "🔨 炒锅解冻!", "#90e0ef", 15);
        return;
      }
    }

    const hurryMult = p.heroId === "rabbit" ? [1, 1.5, 2.0, 2.5][Heroes.getSkillLv("rabbit", "hurry")] : (tailLv >= 2 ? 2.0 : 1.0);

    // 5. Repair Broken Bridge
    for (const b of state.bridges) {
      const bcx = (b.x1 + b.x2) / 2, bcz = (b.z1 + b.z2) / 2;
      if (b.broken && distXZ(p.x, p.z, bcx, bcz) < 3.8) {
        b.repair = Math.min(100, b.repair + 35 * hurryMult);
        Sound.bonk();
        addParticles(bcx, bcz, 0xd99b56, 10, 4);
        addFloater(bcx, bcz, `🔧 抢修木桥 ${Math.round(b.repair)}%`, "#ffe5b4", 15);
        if (b.repair >= 100) {
          b.broken = false; Sound.bell();
          addFloater(bcx, bcz, "✨ 木桥修好了!", "#80ed99", 18);
          awardHeroXp(p, 10);
        }
        return;
      }
    }

    // 6. Repair Stone Turtle
    for (const c of state.critters) {
      if (c.kind === "turtle" && !c.carriedBy && distXZ(p.x, p.z, c.x, c.z) < 3.6) {
        if (c.grumpy || c.hp < c.maxHp * 0.78) {
          c.hp = Math.min(c.maxHp, c.hp + Math.round(c.maxHp * 0.45 * hurryMult));
          c.grumpy = false; Sound.bell();
          addParticles(c.x, c.z, 0x80ed99, 10, 4);
          addFloater(c.x, c.z, "🔔 龟壳修好!", "#80ed99", 15);
          return;
        }
      }
    }

    // 7. Dismiss / 70% Refund Carried Critter at Summoning Altar
    if (p.holding && (p.holding.type === "critter" || p.holding.type === "heavy_coop") &&
        distXZ(p.x, p.z, state.stage.altarCenter.x, state.stage.altarCenter.z) < 3.2) {
      const c = p.holding.ref;
      const refund = Math.max(25, Math.round((c.spentGold || Critters.CATALOG[c.kind].cost) * 0.7));
      if (p.holding.type === "heavy_coop") {
        state.coop.heavyCarrier = null;
        state.players.forEach(pl => { if (pl.holding && pl.holding.ref === c) pl.holding = null; });
      } else {
        p.holding = null;
      }
      if (c.mesh) entitiesGroup.remove(c.mesh);
      state.critters = state.critters.filter(o => o !== c);
      state.gold += refund; Sound.coin();
      addParticles(p.x, p.z, 0xffd166, 16, 4.5);
      addFloater(p.x, p.z, `♻️ 遣返退费 +${refund}G!`, "#ffd166", 16);
      return;
    }

    // 8. 4-Rune Summoning Altar
    if (!p.holding) {
      let bestSlot = null, bestSD = 1.95;
      for (const slot of state.stage.altarSlots) {
        if (!state.deck[slot.idx]) continue;
        const d = distXZ(p.x, p.z, slot.x, slot.z);
        if (d < bestSD) { bestSD = d; bestSlot = slot; }
      }
      if (bestSlot) {
        const kind = state.deck[bestSlot.idx];
        const cost = getSummonCost(kind);
        const meta = Critters.CATALOG[kind];
        if (cost < 0) {
          Sound.alert(); addFloater(bestSlot.x, bestSlot.z, `${meta.shortName}已达上限(${meta.cap})!`, "#ff8fab", 14);
        } else if (state.gold < cost) {
          Sound.alert(); addFloater(bestSlot.x, bestSlot.z, `金币不足! 需 ${cost}G`, "#ffd166", 14);
        } else {
          state.gold -= cost;
          // Heavy turrets spawn cleanly onto nearest free turretPad (ready for 2P lift if you want to move them!)
          const pads = meta.isRoadblock ? state.stage.roadPads : state.stage.turretPads;
          const freePad = pads.find(pad => !state.critters.some(o => o.padId === pad.id));
          if (meta.heavy && freePad) {
            const nc = createCritterEntity(kind, freePad.x, freePad.z, freePad.id, cost);
            state.critters.push(nc);
            addFloater(freePad.x, freePad.z, `🔥 召唤重炮 ${meta.shortName}! 换位需双人合抬!`, "#ffd166", 16);
          } else {
            const nc = createCritterEntity(kind, p.x, p.z, null, cost);
            nc.carriedBy = p.id; state.critters.push(nc);
            p.holding = { type: "critter", ref: nc };
            addFloater(bestSlot.x, bestSlot.z, `✨ 召唤 ${meta.shortName}! -${cost}G`, "#ffd166", 16);
          }
          Sound.summon();
          addParticles(bestSlot.x, bestSlot.z, 0xffd166, 16, 4.5);
          awardHeroXp(p, 8);
        }
        return;
      }
    }

    // 9. In-Place Upgrade (Lv.1 -> Lv.3)
    let upgC = null, upgD = 3.4;
    for (const c of state.critters) {
      const cost = getUpgradeCost(c);
      if (cost <= 0) continue;
      const reach = c.kind === "turtle" ? 3.4 : 2.3;
      const d = distXZ(p.x, p.z, c.x, c.z);
      if (d < reach && d < upgD) { upgD = d; upgC = c; }
    }
    if (upgC) {
      const cost = getUpgradeCost(upgC);
      if (state.gold >= cost) {
        state.gold -= cost; upgC.spentGold = (upgC.spentGold || 0) + cost;
        upgradeCritter(upgC); awardHeroXp(p, 12);
        return;
      } else {
        Sound.alert(); addFloater(upgC.x, upgC.z, `升级需 ${cost}G`, "#ffd166", 14);
        return;
      }
    }

    // 10. Fan Wok
    for (const w of state.woks) {
      if (w.item === "raw_chili" && !w.onFire && distXZ(p.x, p.z, w.x, w.z) < 2.3) {
        w.progress = Math.min(1, w.progress + 0.35 * hurryMult);
        Sound.sizzle(); addParticles(w.x, w.z, 0xff9f1c, 6, 3);
        return;
      }
    }
  }

  function wakeUpKoalaCoop(koala, waker) {
    koala.sleepTimer = 0; koala.awakeTimer = 0;
    koala.rageTimer = 4.5;
    Sound.thunder();
    addParticles(koala.x, koala.z, 0xffd166, 20, 5);
    if (waker) {
      waker.boostTimer = 3.5; waker.boostMult = 1.32;
      state.coop.comboCount += 1;
      state.coop.synergyScore += 25;
      addFloater(koala.x, koala.z, "⚡ 拍醒考拉! 起床气双人天雷!!", "#ffd166", 18);
      const t = findMostDangerousEnemy();
      if (t) {
        addLightningBoltVfx(t.x, t.z, 0xfac8dc);
        applyDamage(t, 165, { isHeroSkill: true, isComboAmmo: true, armorBypass: 1.0 });
        t.stunTimer = Math.max(t.stunTimer, 2.2);
      }
      awardHeroXp(waker, 8);
    }
  }

  function upgradeCritter(c) {
    c.level += 1;
    const meta = Critters.CATALOG[c.kind];
    const idx = c.level - 1;
    if (c.kind === "dragon") {
      c.heat = 0; c.overheated = false; c.onFire = false;
      c.charges = meta.friedCharges[idx]; c.maxAmmo = meta.friedCharges[idx];
    } else if (c.kind === "turtle") {
      c.maxHp = meta.maxHp[idx]; c.hp = c.maxHp; c.grumpy = false;
    } else {
      c.maxAmmo = meta.ammoPerFeed[idx]; c.ammo = c.maxAmmo;
    }
    Sound.levelup();
    addParticles(c.x, c.z, 0xffd166, 22, 5);
    addFloater(c.x, c.z, `👑 升至 Lv.${c.level}!`, "#ffd166", 18);
  }

  // ==========================================================================
  // Binary Reload System + 🌟 Combo Core Resonance
  // ==========================================================================
  function feedCritter(c, kind, feeder = null) {
    const isCombo = kind === "combo_core";
    // STRICT BINARY RELOAD: Loaded turrets reject normal food, EXCEPT 🌟 combo_core always supercharges!
    if (!isCombo && Critters.isCritterLoaded(c)) {
      if (feeder) { Sound.alert(); addFloater(c.x, c.z, "已装弹! 等打空再补", "#ffd166", 14); }
      return false;
    }

    const meta = Critters.CATALOG[c.kind];
    const idx = c.level - 1;
    if (feeder) awardHeroXp(feeder, isCombo ? 10 : 4);

    // Check Co-op Aim+Load Overdrive on Heavy Turret!
    const isAimed = (c.aimCharge || 0) >= 0.35;
    if (isAimed && c.isHeavy) {
      state.coop.comboCount += 1;
      state.coop.synergyScore += 30;
      addFloater(c.x, c.z, "🔥 双人瞄准+装弹 · 3×合体超载!!", "#ffd166", 18);
      Sound.heavyLink();
    }

    if (isCombo) {
      c.comboPowered = true;
      c.onFire = false; c.frozenTimer = 0;
      if (c.kind === "dragon") {
        c.heat = 0; c.overheated = false;
        c.charges = meta.comboCharges[idx]; c.maxAmmo = c.charges; c.chargeType = "combo_core";
      } else if (c.kind === "turtle") {
        c.hp = c.maxHp; c.grumpy = false;
        addShockRingVfx(c.x, c.z, 4.0, 0xffd166, 0.45);
        for (const e of state.enemies) { if (distXZ(c.x, c.z, e.x, e.z) <= 4.0) e.stunTimer = Math.max(e.stunTimer, 2.5); }
      } else {
        c.ammo = meta.ammoPerFeed[idx]; c.maxAmmo = c.ammo;
      }
      Sound.relayCombo();
      addParticles(c.x, c.z, 0xffd166, 20, 5);
      addFloater(c.x, c.z, `🌟 合体超载装填!! (${meta.shortName})`, "#ffd166", 17.5);
      return true;
    }

    c.comboPowered = false;
    if (c.kind === "frog") {
      c.ammo = meta.ammoPerFeed[idx]; c.maxAmmo = c.ammo;
      if (kind === "fried_chili") c.spicyTimer = 6.5;
      Sound.chomp(); addParticles(c.x, c.z, 0x80ed99, 10, 4);
      addFloater(c.x, c.z, `满弹装填(${c.ammo})`, "#80ed99", 14.5);
      return true;
    }
    if (c.kind === "dragon") {
      if (c.overheated || c.onFire || c.frozenTimer > 0) return false;
      const heatMult = (state.zenDomainTimer > 0 ? 0 : 1) * (state.stage.lavaHeatSouth && c.z > 0 ? 1.15 : 1.0) * state.mods.heatMult;
      if (kind === "fried_chili") {
        c.charges = meta.friedCharges[idx]; c.maxAmmo = c.charges; c.chargeType = "fried_chili";
        c.heat = Math.min(100, c.heat + 24 * heatMult);
        addFloater(c.x, c.z, `🔥 爆炒满装(${c.charges}发)!`, "#ff9f1c", 15);
      } else {
        c.charges = meta.rawCharges[idx]; c.maxAmmo = c.charges; c.chargeType = "raw_chili";
        c.heat = Math.min(100, c.heat + 16 * heatMult);
        addFloater(c.x, c.z, `🌶 生辣满装(${c.charges}发)`, "#ffd166", 14);
      }
      Sound.chomp(); addParticles(c.x, c.z, 0xff7b54, 10, 4);
      if (c.heat >= 100) { c.overheated = true; c.onFire = true; Sound.alert(); addFloater(c.x, c.z, "🔥 火龙过热起火! 快浇冰水!", "#ff4d6d", 17); }
      return true;
    }
    if (c.kind === "slime") {
      c.ammo = meta.ammoPerFeed[idx]; c.maxAmmo = c.ammo;
      if (kind === "ice_water") { c.element = "frost"; Sound.splash(); addFloater(c.x, c.z, `❄️ 寒霜满装(${c.ammo})`, "#48cae4", 15); }
      else { c.element = "acid"; Sound.chomp(); addFloater(c.x, c.z, `🧪 强酸满装(${c.ammo})`, "#aacc00", 15); }
      return true;
    }
    if (c.kind === "hedgehog") {
      c.ammo = meta.ammoPerFeed[idx]; c.maxAmmo = c.ammo; Sound.magic();
      addFloater(c.x, c.z, `⚡ 满电充能(${c.ammo})`, "#ffd166", 14.5);
      return true;
    }
    if (c.kind === "greedfrog") {
      c.ammo = meta.ammoPerFeed[idx]; c.maxAmmo = c.ammo; Sound.chomp();
      addFloater(c.x, c.z, `常规弹满装(${c.ammo})`, "#ffe599", 14);
      return true;
    }
    return false;
  }

  function tryFeedNearbyCritter(x, z, kind, radius, feeder = null) {
    const isCombo = kind === "combo_core";
    let bestEmpty = null, bestED = radius;
    let nearLoaded = null, bestLD = 2.0;
    for (const c of state.critters) {
      if (c.carriedBy || c.stolenBy || c.frozenTimer > 0) continue;
      if (c.kind === "turtle" && !isCombo) continue;
      if (!isCombo && c.kind === "dragon" && (kind === "raw_berry" || c.overheated || c.onFire)) continue;
      if (!isCombo && (c.kind === "frog" || c.kind === "greedfrog") && kind === "ice_water") continue;
      const d = distXZ(x, z, c.x, c.z);
      if (isCombo || !Critters.isCritterLoaded(c)) {
        if (d < bestED) { bestED = d; bestEmpty = c; }
      } else if (feeder && d < bestLD) {
        bestLD = d; nearLoaded = c;
      }
    }
    if (bestEmpty) return feedCritter(bestEmpty, kind, feeder);
    if (nearLoaded && feeder) {
      Sound.alert();
      addFloater(nearLoaded.x, nearLoaded.z, "已装弹! 等打空再补", "#ffd166", 14);
      return "loaded";
    }
    return false;
  }

  function splashWaterAt(x, z) {
    const r = state.mods.splashRadius;
    let hit = false;
    for (const c of state.critters) {
      if (distXZ(x, z, c.x, c.z) <= r) {
        if (c.onFire || c.overheated || (c.kind === "dragon" && c.heat > 0)) {
          c.onFire = false;
          if (c.kind === "dragon") { c.overheated = false; c.heat = 0; }
          hit = true; addFloater(c.x, c.z, "💧 冰水降温!", "#48cae4", 15);
        }
      }
    }
    for (const w of state.woks) {
      if (w.onFire && distXZ(x, z, w.x, w.z) <= r) {
        w.onFire = false; hit = true; addFloater(w.x, w.z, "💧 炒锅灭火!", "#48cae4", 15);
      }
    }
    Sound.splash();
    addParticles(x, z, 0x48cae4, 14, 4.5);
    addShockRingVfx(x, z, r, 0x48cae4, 0.35);
    return hit;
  }

  function rescueCritter(c, nearPlayer) {
    c.stolenBy = null; c.carriedBy = null;
    const freePad = state.stage.turretPads.find(pad => !state.critters.some(o => o !== c && o.padId === pad.id));
    if (freePad) { c.x = freePad.x; c.z = freePad.z; c.padId = freePad.id; }
    else { const pt = clampToNearestIsland(nearPlayer ? nearPlayer.x : 0, nearPlayer ? nearPlayer.z : 0, 0.8); c.x = pt.x; c.z = pt.z; c.padId = null; }
    addFloater(c.x, c.z, "✨ 魔兽抢回来了!", "#80ed99", 16);
  }

  function triggerDragonSneeze() {
    state.ultEnergy = 0; state.leverLeftTimer = 0; state.leverRightTimer = 0;
    state.dragonSneezeTimer = 1.8; state.shake = 0.65;
    Sound.sneeze();
    addFloater(0, 0, "🔥 阿——嚏!! 古龙全屏龙息清场!!", "#ffd166", 24);
    for (const e of state.enemies) {
      applyDamage(e, e.isBoss ? 320 : 260, { isHeroSkill: true, isComboAmmo: true, armorBypass: 1.0 });
      e.stunTimer = Math.max(e.stunTimer, 2.8);
      if (e.carryingCritter) { rescueCritter(e.carryingCritter, null); e.carryingCritter = null; }
      addParticles(e.x, e.z, 0xff9f1c, 10, 5);
    }
    for (const c of state.critters) { c.onFire = false; c.frozenTimer = 0; if (c.kind === "dragon") { c.overheated = false; c.heat = 0; } }
    for (const w of state.woks) { w.onFire = false; w.frozenTimer = 0; }
  }

  // ==========================================================================
  // Enemies, Projectiles & Combat
  // ==========================================================================
  function spawnEnemy(spec) {
    const path = spec.lane === "top" ? state.stage.pathTop : state.stage.pathBot;
    const def = Enemies.ENEMY_SPECS[spec.kind] || Enemies.ENEMY_SPECS.grunt;
    const hp = Math.round(def.hp * state.enemyHpMult);
    const mesh = Enemies.createEnemyMesh(spec.kind);
    mesh.position.set(path[0].x, 0, path[0].z);
    entitiesGroup.add(mesh);

    state.enemies.push({
      id: "en_" + nextId++,
      kind: spec.kind,
      lane: spec.lane,
      path, wp: 1,
      x: path[0].x, z: path[0].z,
      dx: 1, dz: 0,
      hp, maxHp: hp,
      speed: def.speed,
      armor: def.armor || 0,
      r: def.r || 0.55,
      dmgBase: def.dmgBase || 1,
      ultGain: def.ultGain || 10,
      gold: def.gold || 15,
      flying: Boolean(def.flying),
      isBoss: Boolean(def.isBoss),
      coopShieldHp: 0,
      coopShieldMax: def.coopShieldMax || 0,
      shieldCd: def.isBoss ? 5.0 : 999,
      frostCd: 6.5,
      snipDone: false,
      vulnTimer: 0, vulnMult: 2.2,
      stunTimer: 0, slowTimer: 0, slowAmt: 0, acidTimer: 0,
      bountyMark: false, spyMark: 0,
      attackCd: 0, abilityDone: false,
      carryingCritter: null, fleeing: false, hitFlash: 0,
      mesh
    });
  }

  function spawnProjectile(kind, x, z, target, dmg, opts = {}) {
    const colorMap = {
      seed: 0x80ed99, spicy_seed: 0xff9f1c, rainbow_seed: 0xff6b8b,
      raw_fire: 0xff7b54, super_fire: 0xff4d2e, combo_fire: 0xffd166,
      frost_blob: 0x48cae4, acid_blob: 0xaacc00, dual_blob: 0xc084fc,
      gold_cannon: 0xffd166, carrot: 0xff7b00, glove: 0xe63946,
      venom_dart: 0x2dd4bf, venom_bomb: 0x14b8a6
    };
    const r = (opts.aoe && opts.aoe >= 2.2) ? 0.34 : 0.20;
    const mesh = new THREE.Mesh(
      new THREE.SphereGeometry(r, 10, 8),
      R3D.makeToonMat(colorMap[kind] || 0xffd166, { emissive: colorMap[kind] || 0xffd166, emissiveIntensity: 0.45 })
    );
    mesh.position.set(x, 0.95, z);
    vfxGroup.add(mesh);
    state.projectiles.push({
      kind, x, z, tx: target.x, tz: target.z, target,
      speed: opts.speed || 15,
      dmg, aoe: opts.aoe || 0,
      armorBypass: opts.armorBypass || 0,
      slow: opts.slow || 0,
      applyAcid: Boolean(opts.applyAcid),
      statusDur: opts.statusDur || 4.0,
      knockback: opts.knockback || 0,
      bountyMark: Boolean(opts.bountyMark),
      spyBonus: opts.spyBonus || 0,
      isComboAmmo: Boolean(opts.isComboAmmo),
      isHeroSkill: Boolean(opts.isHeroSkill),
      mesh
    });
  }

  function applyDamage(e, rawDmg, opts = {}) {
    if (!e || e.hp <= 0) return;
    // Check Boss Co-op Resonance Shield & Vulnerability Crit!
    if (e.isBoss && (e.coopShieldHp > 0 || e.vulnTimer > 0)) {
      const res = Coop.evaluateBossShieldHit(e, rawDmg, opts, coopFx);
      e.hitFlash = 0.14;
      if (res.shattered) state.shake = 0.45;
      if (res.hpDmg <= 0) return;
      rawDmg = res.hpDmg;
    }
    const effArmor = e.acidTimer > 0 ? 0 : e.armor * (1 - (opts.armorBypass || 0));
    const dmg = Math.max(3, Math.round(rawDmg * (1 - effArmor)));
    e.hp -= dmg;
    e.hitFlash = 0.12;
  }

  // ==========================================================================
  // Main Simulation Update Loop
  // ==========================================================================
  function updateMatch(dt) {
    if (!state || currentScreen !== "play" || state.paused || state.phase !== "playing") return;

    state.time += dt;
    if (state.shake > 0) state.shake = Math.max(0, state.shake - dt);
    if (state.bannerTimer > 0) {
      state.bannerTimer = Math.max(0, state.bannerTimer - dt);
      if (state.bannerTimer <= 0) waveBannerEl.classList.add("hidden");
    }
    if (state.dragonSneezeTimer > 0) state.dragonSneezeTimer = Math.max(0, state.dragonSneezeTimer - dt);
    if (state.dragonHurtTimer > 0) state.dragonHurtTimer = Math.max(0, state.dragonHurtTimer - dt);
    if (state.timeFreezeTimer > 0) state.timeFreezeTimer = Math.max(0, state.timeFreezeTimer - dt);
    if (state.zenDomainTimer > 0) state.zenDomainTimer = Math.max(0, state.zenDomainTimer - dt);
    if (state.leverLeftTimer > 0) state.leverLeftTimer = Math.max(0, state.leverLeftTimer - dt);
    if (state.leverRightTimer > 0) state.leverRightTimer = Math.max(0, state.leverRightTimer - dt);

    Coop.updateCoopState(state, dt, coopFx);

    // Wave Spawner
    const wave = state.stage.waves[state.waveIndex];
    state.waveTimer += dt;
    wave.spawns.forEach((sp, idx) => {
      if (!state.spawnedFlags[idx] && state.waveTimer >= sp.t) {
        state.spawnedFlags[idx] = true;
        spawnEnemy(sp);
      }
    });

    // Player Input & Hero Passives
    const p1 = state.players[0];
    if (p1) {
      let vx = 0, vz = 0;
      if (keysDown.has("KeyW")) vz -= 1;
      if (keysDown.has("KeyS")) vz += 1;
      if (keysDown.has("KeyA")) vx -= 1;
      if (keysDown.has("KeyD")) vx += 1;
      updatePlayer(p1, vx, vz, keysDown.has("KeyE"), dt);
      if (keysJustPressed.has("KeyF") || (state.isSolo && keysJustPressed.has("Space"))) doPickDrop(p1);
      if (keysJustPressed.has("KeyG")) doThrow(p1);
      if (keysJustPressed.has("KeyE")) doInteract(p1);
      if (keysJustPressed.has("KeyQ")) doHeroActive(p1);
      if (keysJustPressed.has("KeyR")) doHeroUlt(p1);
    }
    const p2 = state.players[1];
    if (p2) {
      let vx = 0, vz = 0;
      if (keysDown.has("ArrowUp")) vz -= 1;
      if (keysDown.has("ArrowDown")) vz += 1;
      if (keysDown.has("ArrowLeft")) vx -= 1;
      if (keysDown.has("ArrowRight")) vx += 1;
      updatePlayer(p2, vx, vz, keysDown.has("KeyJ") || keysDown.has("Numpad3"), dt);
      if (keysJustPressed.has("KeyK") || keysJustPressed.has("Numpad1") || keysJustPressed.has("Comma")) doPickDrop(p2);
      if (keysJustPressed.has("KeyL") || keysJustPressed.has("Numpad2") || keysJustPressed.has("Period")) doThrow(p2);
      if (keysJustPressed.has("KeyJ") || keysJustPressed.has("Numpad3") || keysJustPressed.has("Slash")) doInteract(p2);
      if (keysJustPressed.has("KeyU") || keysJustPressed.has("Numpad0")) doHeroActive(p2);
      if (keysJustPressed.has("KeyO") || keysJustPressed.has("NumpadDecimal")) doHeroUlt(p2);
    }

    // Update 2P Heavy Turret Carry Midpoint & Soft Tether
    Coop.updateHeavyCarry(state, dt, coopFx);

    // Canyon Wind (Stage 3 Wave 6+)
    if (state.waveIndex >= (state.stage.windFromWave ?? 99)) {
      if (state.windActive > 0) state.windActive = Math.max(0, state.windActive - dt);
      else {
        state.windCooldown -= dt;
        if (state.windCooldown <= 0) {
          state.windActive = 4.2; state.windCooldown = 14.5;
          state.windDir = Math.random() < 0.5 ? 1 : -1;
          Sound.alert();
          addFloater(0, 0, state.windDir > 0 ? "🌪️ 峡谷东风 →→" : "🌪️ ←← 峡谷西风", "#ffd166", 19);
        }
      }
    }

    // Woks
    const globalCookBoost = state.timeFreezeTimer > 0 ? 2.0 : 1.0;
    for (const w of state.woks) {
      if (state.zenDomainTimer > 0) { w.onFire = false; w.frozenTimer = 0; }
      if (w.frozenTimer > 0) { w.frozenTimer = Math.max(0, w.frozenTimer - dt); continue; }
      if (w.item === "raw_chili" && !w.onFire) {
        const capyBoost = state.players.some(pl => pl.heroId === "capybara" && distXZ(pl.x, pl.z, w.x, w.z) < 4.5) ? 1.45 : 1.0;
        w.progress += (dt / 2.0) * state.mods.cookSpeed * (w.cookBoost || 1.0) * globalCookBoost * capyBoost;
        if (w.progress >= 1) {
          w.progress = 1; w.item = "fried_chili"; w.cookBoost = 1.0;
          Sound.bell(); addFloater(w.x, w.z, "🌶️ 爆炒出锅!", "#ffd166", 15);
        }
      }
    }

    // Loose Items Relay Window
    for (const it of state.looseItems) {
      if (it.relayTimer > 0) it.relayTimer = Math.max(0, it.relayTimer - dt);
      if (it.mesh) it.mesh.rotation.y += dt * 1.8;
    }

    // Flying Thrown Items (Mid-Air Relay Catch -> 🌟 Combo Core!)
    const keepFly = [];
    for (const f of state.flyingItems) {
      f.t += dt;
      f.x += f.vx * dt;
      f.z += f.vz * dt;
      const frac = Math.min(1, f.t / f.dur);
      const arcY = 0.75 + Math.sin(frac * Math.PI) * 2.2;
      if (f.mesh) {
        f.mesh.position.set(f.x, arcY, f.z);
        f.mesh.rotation.y += dt * 8;
      }

      let consumed = false;
      // 1. Mid-air partner catch -> 🌟 CO-OP RELAY COMBO CORE!
      for (const pl of state.players) {
        if (pl.id !== f.ownerId && !pl.holding && pl.sleepTimer <= 0 && !pl.carriedByTeammate && distXZ(f.x, f.z, pl.x, pl.z) < 1.55) {
          const newKind = Coop.onRelayCatch(state, pl, f, coopFx);
          pl.holding = { type: "item", kind: newKind };
          syncPlayerHoldMesh(pl);
          consumed = true; break;
        }
      }
      // 2. Kangaroo Homerun Explosion
      if (!consumed && f.ownerHero === "kangaroo" && f.homerunLv >= 1 && (f.kind === "fried_chili" || f.kind === "combo_core")) {
        const hitE = state.enemies.find(e => distXZ(f.x, f.z, e.x, e.z) < 1.5);
        if (hitE) {
          const hdmg = [80, 125, 180][f.homerunLv - 1];
          Sound.boom(true); addParticles(hitE.x, hitE.z, 0xff7b54, 16, 5);
          for (const e of state.enemies) {
            if (distXZ(hitE.x, hitE.z, e.x, e.z) <= 3.0) applyDamage(e, hdmg, { isHeroSkill: true, isComboAmmo: f.kind === "combo_core", armorBypass: 1.0 });
          }
          consumed = true;
        }
      }
      // 3. Land in Wok / Critter / Splash
      if (!consumed && f.kind === "raw_chili") {
        for (const w of state.woks) {
          if (!w.item && !w.onFire && distXZ(f.x, f.z, w.x, w.z) < 1.5) {
            w.item = "raw_chili"; w.progress = 0; Sound.sizzle();
            addFloater(w.x, w.z, "🎯 精准入锅!", "#ff9f1c", 14);
            consumed = true; break;
          }
        }
      }
      if (!consumed && f.kind !== "ice_water" && tryFeedNearbyCritter(f.x, f.z, f.kind, 1.55) === true) consumed = true;
      if (!consumed && f.kind === "ice_water" && (f.t >= f.dur || state.critters.some(c => (c.onFire || c.overheated) && distXZ(f.x, f.z, c.x, c.z) < 1.7))) {
        splashWaterAt(f.x, f.z); consumed = true;
      }
      if (!consumed && f.t >= f.dur) {
        spawnGroundItem(f.kind, f.x, f.z, f.ownerId);
        Sound.drop(); consumed = true;
      }

      if (consumed) { if (f.mesh) entitiesGroup.remove(f.mesh); }
      else keepFly.push(f);
    }
    state.flyingItems = keepFly;

    // Critters Update & Firing
    for (const c of state.critters) {
      if (c.recoil > 0) c.recoil = Math.max(0, c.recoil - dt * 5);
      if (state.zenDomainTimer > 0) { c.onFire = false; c.frozenTimer = 0; if (c.kind === "dragon") { c.overheated = false; c.heat = 0; } }
      if (c.frozenTimer > 0) { c.frozenTimer = Math.max(0, c.frozenTimer - dt); continue; }
      if (c.carriedBy || c.stolenBy || !c.padId) continue;

      // Decay aimCharge when nobody is actively aiming it
      const beingAimed = Object.values(state.coop.aimingTurret || {}).includes(c.id);
      if (!beingAimed) {
        c.aimCharge = Math.max(0, (c.aimCharge || 0) - dt * 0.55);
        c.aimFireRateMult = 1 + c.aimCharge * 0.65;
        c.aimDmgMult = 1 + c.aimCharge * 0.85;
      }

      let haste = (state.zenDomainTimer > 0 ? 1.45 : 1.0) * (c.aimFireRateMult || 1.0);
      for (const pl of state.players) {
        if (pl.heroId === "koala" && pl.sleepTimer <= 0 && distXZ(pl.x, pl.z, c.x, c.z) < 4.5) haste *= 1.22;
        if (pl.heroId === "rabbit" && distXZ(pl.x, pl.z, c.x, c.z) < 4.5) {
          const stLv = Heroes.getSkillLv("rabbit", "startrail");
          if (stLv > 0) haste *= [1, 1.15, 1.25, 1.38][stLv];
        }
      }
      if (c.cooldown > 0) c.cooldown -= dt * haste;

      const meta = Critters.CATALOG[c.kind];
      const idx = c.level - 1;
      const dmgMult = (c.aimDmgMult || 1.0) * (c.comboPowered ? 1.45 : 1.0);

      if (c.kind === "turtle") {
        const reg = meta.regen[idx];
        if (reg > 0 && !c.grumpy && c.hp < c.maxHp) c.hp = Math.min(c.maxHp, c.hp + reg * dt);
      } else if (c.kind === "frog") {
        if (c.spicyTimer > 0) c.spicyTimer -= dt;
        if (c.onFire || c.ammo <= 0 || c.cooldown > 0) continue;
        const t = findEnemyInRange(c.x, c.z, meta.range);
        if (t) {
          c.ammo -= 1; c.recoil = 1; c.aimYaw = Math.atan2(t.x - c.x, t.z - c.z);
          c.cooldown = c.spicyTimer > 0 ? meta.cd[idx] * 0.62 : meta.cd[idx];
          const isC = c.comboPowered;
          spawnProjectile(isC ? "rainbow_seed" : (c.spicyTimer > 0 ? "spicy_seed" : "seed"), c.x, c.z, t,
            Math.round(meta.dmg[idx] * dmgMult * (c.spicyTimer > 0 ? 1.35 : 1)),
            { speed: 17, aoe: isC ? meta.comboAoe : 0, armorBypass: isC ? 1.0 : meta.pierce[idx], isComboAmmo: isC });
          if (c.ammo <= 0) c.comboPowered = false;
          Sound.pop();
        }
      } else if (c.kind === "dragon") {
        const iz = state.stage.iceZone;
        const onIce = Boolean(iz && c.x >= iz.x1 && c.x <= iz.x2 && c.z >= iz.z1 && c.z <= iz.z2);
        if (!c.overheated && c.heat > 0) c.heat = Math.max(0, c.heat - dt * (onIce ? 8.5 : 4.5));
        if (c.onFire || c.overheated || c.charges <= 0 || c.cooldown > 0) continue;
        const t = findEnemyInRange(c.x, c.z, meta.range);
        if (t) {
          c.charges -= 1; c.recoil = 1; c.aimYaw = Math.atan2(t.x - c.x, t.z - c.z);
          const isC = c.comboPowered || c.chargeType === "combo_core";
          const isSuper = isC || c.chargeType === "fried_chili";
          c.cooldown = isSuper ? meta.friedCd : meta.rawCd;
          const base = isSuper ? meta.friedDmg[idx] : meta.rawDmg[idx];
          const overMult = (c.aimCharge >= 0.45 ? 1.75 : 1.0);
          spawnProjectile(isC ? "combo_fire" : (isSuper ? "super_fire" : "raw_fire"), c.x, c.z, t,
            Math.round(base * dmgMult * overMult),
            { speed: 13.5, aoe: meta.aoe[idx], armorBypass: isSuper ? 1.0 : 0.15, isComboAmmo: isC || c.aimCharge >= 0.45 });
          if (c.charges <= 0) { c.chargeType = "raw_chili"; c.comboPowered = false; }
          Sound.pop();
        }
      } else if (c.kind === "slime") {
        if (c.onFire || c.ammo <= 0 || c.cooldown > 0) continue;
        const t = findEnemyInRange(c.x, c.z, meta.range);
        if (t) {
          c.ammo -= 1; c.recoil = 1; c.aimYaw = Math.atan2(t.x - c.x, t.z - c.z);
          c.cooldown = meta.cd[idx];
          const isC = c.comboPowered;
          spawnProjectile(isC ? "dual_blob" : (c.element === "acid" ? "acid_blob" : "frost_blob"), c.x, c.z, t,
            Math.round(meta.dmg[idx] * dmgMult),
            { speed: 13, aoe: meta.aoe[idx], armorBypass: (isC || c.element === "acid") ? 1.0 : 0.25,
              slow: (isC || c.element === "frost") ? meta.slowFactor : 0,
              applyAcid: isC || c.element === "acid", statusDur: meta.meltDuration, isComboAmmo: isC });
          if (c.ammo <= 0) c.comboPowered = false;
          Sound.pop();
        }
      } else if (c.kind === "hedgehog") {
        if (c.onFire || c.ammo <= 0 || c.cooldown > 0) continue;
        const first = findEnemyInRange(c.x, c.z, meta.range);
        if (first) {
          c.ammo -= 1; c.recoil = 1; c.aimYaw = Math.atan2(first.x - c.x, first.z - c.z);
          c.cooldown = meta.cd[idx];
          Sound.magic();
          const isC = c.comboPowered;
          const jumps = isC ? meta.comboJumps : meta.jumps[idx];
          const hitSet = new Set([first]);
          const pts = [{ x: c.x, z: c.z }, { x: first.x, z: first.z }];
          let cur = first;
          for (let step = 1; step < jumps; step++) {
            let nxt = null, bestD = 5.2;
            for (const cand of state.enemies) {
              if (hitSet.has(cand) || cand.hp <= 0) continue;
              const d = distXZ(cur.x, cur.z, cand.x, cand.z);
              if (d < bestD) { bestD = d; nxt = cand; }
            }
            if (!nxt) break;
            hitSet.add(nxt); pts.push({ x: nxt.x, z: nxt.z }); cur = nxt;
          }
          hitSet.forEach(en => {
            const shock = en.slowTimer > 0 ? meta.shockCritVsSlow : 1.0;
            applyDamage(en, Math.round(meta.dmg[idx] * dmgMult * shock), { armorBypass: isC ? 1.0 : 0.55, isComboAmmo: isC });
            addParticles(en.x, en.z, 0xffd166, 5, 3.5);
          });
          addChainArcVfx(pts, isC ? 0xffd166 : 0x4cc9f0);
          if (c.ammo <= 0) c.comboPowered = false;
        }
      } else if (c.kind === "greedfrog") {
        if (c.onFire || c.cooldown > 0) continue;
        const t = findEnemyInRange(c.x, c.z, meta.range);
        if (!t) continue;
        const isC = c.comboPowered;
        if (isC && c.ammo > 0) {
          c.ammo -= 1; c.recoil = 1; c.aimYaw = Math.atan2(t.x - c.x, t.z - c.z);
          c.cooldown = meta.cd[idx];
          spawnProjectile("gold_cannon", c.x, c.z, t, Math.round(meta.goldDmg[idx] * dmgMult), {
            speed: 14.5, aoe: meta.aoe[idx], armorBypass: 1.0, isComboAmmo: true
          });
          if (c.ammo <= 0) c.comboPowered = false;
          Sound.coin();
        } else if (c.ammo > 0) {
          c.ammo -= 1; c.recoil = 1; c.aimYaw = Math.atan2(t.x - c.x, t.z - c.z);
          c.cooldown = meta.cd[idx];
          spawnProjectile("seed", c.x, c.z, t, Math.round(meta.dmg[idx] * dmgMult), { speed: 15, aoe: 1.6, armorBypass: 0.25 });
          Sound.pop();
        } else if (state.gold >= meta.goldCostPerShot) {
          state.gold -= meta.goldCostPerShot; c.recoil = 1; c.aimYaw = Math.atan2(t.x - c.x, t.z - c.z);
          c.cooldown = meta.cd[idx];
          spawnProjectile("gold_cannon", c.x, c.z, t, Math.round(meta.goldDmg[idx] * dmgMult), {
            speed: 14.5, aoe: meta.aoe[idx], armorBypass: 1.0, isComboAmmo: c.aimCharge >= 0.4
          });
          Sound.coin();
          addFloater(c.x, c.z, `🪙 -${meta.goldCostPerShot}G 吞金炮!`, "#ffd166", 13.5);
        }
      }
    }

    // Eucalyptus Trees
    const keepTrees = [];
    for (const tr of state.trees) {
      tr.life -= dt;
      if (tr.life <= 0) vfxGroup.remove(tr.mesh);
      else keepTrees.push(tr);
    }
    state.trees = keepTrees;

    // Enemies
    const aliveEnemies = [];
    for (const e of state.enemies) {
      if (e.hitFlash > 0) e.hitFlash -= dt;
      if (e.slowTimer > 0) e.slowTimer = Math.max(0, e.slowTimer - dt);
      if (e.vulnTimer > 0) e.vulnTimer = Math.max(0, e.vulnTimer - dt);
      if (e.acidTimer > 0) { e.acidTimer = Math.max(0, e.acidTimer - dt); e.hp -= 12 * dt; }
      if (state.zenDomainTimer > 0 && state.zenDomainDps > 0) e.hp -= state.zenDomainDps * dt;

      if (e.hp <= 0) {
        state.kills += 1;
        const mult = (e.bountyMark ? 1.5 : 1.0) + (e.spyMark || 0);
        const gained = Math.round(e.gold * state.mods.goldMult * mult);
        state.gold += gained;
        state.ultEnergy = Math.min(100, state.ultEnergy + e.ultGain);
        Sound.coin();
        addFloater(e.x, e.z, `+${gained}G`, "#ffd166", 14.5);
        addParticles(e.x, e.z, e.isBoss ? 0xffd166 : 0xff6b8b, e.isBoss ? 26 : 10, 5);
        state.players.forEach(pl => awardHeroXp(pl, e.isBoss ? 55 : 8));
        if (e.carryingCritter) { rescueCritter(e.carryingCritter, null); e.carryingCritter = null; }
        entitiesGroup.remove(e.mesh);
        continue;
      }

      if (e.stunTimer > 0) { e.stunTimer -= dt; aliveEnemies.push(e); continue; }

      // Boss Co-op Resonance Shield Periodic Activation!
      if (e.isBoss && e.coopShieldHp <= 0 && e.vulnTimer <= 0 && e.x > -10) {
        e.shieldCd -= dt;
        if (e.shieldCd <= 0) {
          e.shieldCd = 13.5;
          e.coopShieldHp = e.coopShieldMax;
          Sound.bell();
          addShockRingVfx(e.x, e.z, 4.5, 0x4cc9f0, 0.55);
          addFloater(e.x, e.z, "🛡️ Boss 展开双人共鸣护盾!! 快同步敲双钟或用🌟合体弹破盾!", "#ffd166", 19);
        }
      }

      // Boss 1 Crab: Snip first intact bridge!
      if (e.kind === "boss" && !e.snipDone && e.x >= -1.0) {
        e.snipDone = true;
        const intact = state.bridges.find(b => !b.broken);
        if (intact) {
          intact.broken = true; intact.repair = 0; state.shake = 0.5; Sound.boom(true);
          const bcx = (intact.x1 + intact.x2) / 2, bcz = (intact.z1 + intact.z2) / 2;
          addParticles(bcx, bcz, 0xd99b56, 20, 5.5);
          addFloater(bcx, bcz, "✂️ Boss 剪断木桥!! 隔河抛接或抢修!", "#ff4d6d", 19);
          for (const pl of state.players) {
            if (pl.heroId !== "kangaroo" && pl.heroId !== "platypus" && isInChasm(pl.x, pl.z)) {
              const safe = clampToNearestIsland(pl.x, pl.z, 0.8);
              pl.x = safe.x; pl.z = safe.z;
            }
          }
        }
      }

      // Boss 2 Frost Lord: Freeze 2 turrets/woks
      if (e.kind === "boss_frost" && e.x >= -8) {
        e.frostCd -= dt;
        if (e.frostCd <= 0) {
          e.frostCd = 9.5;
          const tgs = [...state.critters.filter(c => c.padId && !c.carriedBy && c.frozenTimer <= 0), ...state.woks.filter(w => w.frozenTimer <= 0)].sort(() => Math.random() - 0.5).slice(0, 2);
          if (tgs.length > 0 && state.zenDomainTimer <= 0) {
            Sound.splash();
            tgs.forEach(tg => { tg.frozenTimer = 5.5; tg.onFire = false; addParticles(tg.x, tg.z, 0x90e0ef, 12, 4); });
            addFloater(e.x, e.z, "❄️ 寒霜冰封! 按E/J砸冰!", "#90e0ef", 17);
          }
        }
      }

      // Arsonist fire
      if (e.kind === "arson" && !e.abilityDone && e.x >= -8 && e.x <= 8) {
        const tgs = [...state.woks.filter(w => !w.onFire), ...state.critters.filter(c => c.padId && c.kind !== "turtle" && !c.onFire)];
        const near = tgs.find(t => distXZ(e.x, e.z, t.x, t.z) < 7.2);
        if (near && state.zenDomainTimer <= 0) {
          e.abilityDone = true; near.onFire = true; Sound.alert();
          addFloater(near.x, near.z, "🔥 纵火兵点火了! 快浇冰水!", "#ff4d6d", 16);
        }
      }

      // Poacher steal
      if (e.kind === "poacher" && !e.carryingCritter && !e.fleeing) {
        const victim = state.critters.find(c => c.padId && !c.isHeavy && c.kind !== "turtle" && !c.carriedBy && !c.stolenBy && distXZ(e.x, e.z, c.x, c.z) < 4.2);
        if (victim) {
          victim.padId = null; victim.stolenBy = e.id; e.carryingCritter = victim; e.fleeing = true;
          Sound.alert(); addFloater(e.x, e.z, "😱 魔兽被扛走了! 快按E/J拍晕偷猎贼!", "#ff4d6d", 17);
        }
      }

      const freezeMult = (state.timeFreezeTimer > 0 ? 0.22 : 1.0) * (state.zenDomainTimer > 0 ? 0.55 : 1.0);
      const spdMult = (e.slowTimer > 0 ? (1 - e.slowAmt) : 1.0) * freezeMult;

      if (e.fleeing) {
        e.dx = -1; e.dz = 0;
        e.x -= e.speed * 0.72 * spdMult * dt;
        if (e.carryingCritter) { e.carryingCritter.x = e.x; e.carryingCritter.z = e.z; }
        if (e.x < -17.5) {
          if (e.carryingCritter) { rescueCritter(e.carryingCritter, null); e.carryingCritter = null; }
          state.baseHp = Math.max(0, state.baseHp - 1);
          entitiesGroup.remove(e.mesh); continue;
        }
        aliveEnemies.push(e); continue;
      }

      // Blocked by Eucalyptus Tree or Stone Turtle
      if (!e.isBoss && !e.flying && state.trees.some(tr => distXZ(e.x, e.z, tr.x, tr.z) < 1.8)) {
        aliveEnemies.push(e); continue;
      }
      let blocker = null;
      if (!e.isBoss && !e.flying) {
        blocker = state.critters.find(c => c.kind === "turtle" && c.padId && !c.grumpy && !c.carriedBy && c.frozenTimer <= 0 && distXZ(e.x, e.z, c.x, c.z) < 1.55);
      }
      if (blocker) {
        e.attackCd -= dt * freezeMult;
        if (e.attackCd <= 0) {
          e.attackCd = 0.85;
          blocker.hp -= e.kind === "knight" ? 18 : 11;
          const th = Critters.CATALOG.turtle.thorns[blocker.level - 1];
          if (th > 0) { e.hp -= th; e.hitFlash = 0.1; }
          if (blocker.hp <= 0) { blocker.hp = 0; blocker.grumpy = true; Sound.alert(); addFloater(blocker.x, blocker.z, "🐢 胖石龟罢工! 按E/J敲铃!", "#ff8fab", 16); }
        }
        aliveEnemies.push(e); continue;
      }

      const wp = e.path[e.wp];
      const dx = wp.x - e.x, dz = wp.z - e.z, d = Math.hypot(dx, dz);
      if (d < 0.35) {
        e.wp += 1;
        if (e.wp >= e.path.length) {
          state.baseHp = Math.max(0, state.baseHp - e.dmgBase);
          state.dragonHurtTimer = 0.8; state.shake = 0.35; Sound.alert();
          addFloater(state.stage.babyDragonPos.x - 1, 0, `吵醒幼龙! -${e.dmgBase}`, "#ff4d6d", 19);
          entitiesGroup.remove(e.mesh); continue;
        }
      } else {
        e.dx = dx / d; e.dz = dz / d;
        e.x += e.dx * e.speed * spdMult * dt;
        e.z += e.dz * e.speed * spdMult * dt;
      }
      aliveEnemies.push(e);
    }
    state.enemies = aliveEnemies;

    // Projectiles
    const keepProj = [];
    for (const pr of state.projectiles) {
      if (pr.target && pr.target.hp > 0) { pr.tx = pr.target.x; pr.tz = pr.target.z; }
      const dx = pr.tx - pr.x, dz = pr.tz - pr.z, d = Math.hypot(dx, dz);
      if (d <= pr.speed * dt + 0.45) {
        if (pr.aoe > 0) {
          Sound.boom(pr.kind === "super_fire" || pr.kind === "combo_fire" || pr.kind === "gold_cannon");
          addParticles(pr.tx, pr.tz, pr.kind === "frost_blob" ? 0x48cae4 : (pr.kind === "acid_blob" ? 0xaacc00 : 0xff9f1c), 12, 4.5);
          addShockRingVfx(pr.tx, pr.tz, pr.aoe, pr.isComboAmmo ? 0xffd166 : 0xff7b54, 0.3);
          for (const e of state.enemies) {
            if (distXZ(pr.tx, pr.tz, e.x, e.z) <= pr.aoe) {
              applyDamage(e, pr.dmg, pr);
              if (pr.knockback && !e.fleeing) e.x = Math.max(-16, e.x - pr.knockback);
              if (pr.slow > 0) { e.slowTimer = Math.max(e.slowTimer, pr.statusDur); e.slowAmt = Math.max(e.slowAmt, pr.slow); }
              if (pr.applyAcid) e.acidTimer = Math.max(e.acidTimer, pr.statusDur);
            }
          }
        } else if (pr.target && pr.target.hp > 0) {
          applyDamage(pr.target, pr.dmg, pr);
          if (pr.bountyMark) pr.target.bountyMark = true;
          if (pr.applyAcid) pr.target.acidTimer = Math.max(pr.target.acidTimer, pr.statusDur);
          if (pr.spyBonus > 0) pr.target.spyMark = Math.max(pr.target.spyMark || 0, pr.spyBonus);
          addParticles(pr.tx, pr.tz, 0x80ed99, 5, 3);
        }
        vfxGroup.remove(pr.mesh);
      } else {
        pr.x += (dx / d) * pr.speed * dt;
        pr.z += (dz / d) * pr.speed * dt;
        pr.mesh.position.set(pr.x, 0.95, pr.z);
        keepProj.push(pr);
      }
    }
    state.projectiles = keepProj;

    // Check End / Next Wave
    if (state.baseHp <= 0) { endGame(false); return; }
    const allSpawned = state.spawnedFlags.filter(Boolean).length === wave.spawns.length;
    if (allSpawned && state.enemies.length === 0) {
      state.gold += wave.bonusGold;
      state.players.forEach(pl => awardHeroXp(pl, 35));
      if (state.waveIndex >= state.stage.waves.length - 1) endGame(true);
      else openUpgradeModal(wave.bonusGold);
    }

    updateHudDom();
    updateHeroHudDom();
  }

  function updatePlayer(p, vx, vz, holdingInteract, dt) {
    if (p.swingAnim > 0) p.swingAnim = Math.max(0, p.swingAnim - dt);
    if (p.sk1Cd > 0) p.sk1Cd = Math.max(0, p.sk1Cd - dt);
    if (p.ultCd > 0) p.ultCd = Math.max(0, p.ultCd - dt);
    if (p.rageTimer > 0) p.rageTimer = Math.max(0, p.rageTimer - dt);
    if (p.boostTimer > 0) p.boostTimer = Math.max(0, p.boostTimer - dt);

    // Launched by Kangaroo across chasm!
    if (p.launchFly) {
      p.launchFly.t += dt;
      const frac = Math.min(1, p.launchFly.t / p.launchFly.dur);
      p.x = p.launchFly.sx + (p.launchFly.tx - p.launchFly.sx) * frac;
      p.z = p.launchFly.sz + (p.launchFly.tz - p.launchFly.sz) * frac;
      p.hopArc = Math.sin(frac * Math.PI) * 3.2;
      if (frac >= 1) { p.launchFly = null; p.hopArc = 0; Sound.drop(); addParticles(p.x, p.z, 0xffd166, 10, 4); }
      return;
    }

    // Carried by Kangaroo teammate
    if (p.carriedByTeammate) {
      const carrier = state.players.find(o => o.id === p.carriedByTeammate);
      if (carrier) { p.x = carrier.x; p.z = carrier.z; p.hopArc = 1.45; }
      return;
    }

    // Koala Sleep Mechanic
    if (p.heroId === "koala") {
      if (p.sleepTimer > 0) {
        const capyNear = state.players.some(m => m.heroId === "capybara" && distXZ(m.x, m.z, p.x, p.z) < 4.5);
        p.sleepTimer -= dt * (capyNear ? 2.0 : 1.0);
        p.moving = false;
        const snoreLv = Heroes.getSkillLv("koala", "snoreheal");
        if (snoreLv >= 1) {
          p.snoreTick += dt;
          if (p.snoreTick >= 0.9) {
            p.snoreTick = 0;
            const r = [4.5, 5.8, 7.2][snoreLv - 1];
            addShockRingVfx(p.x, p.z, r, 0xfac8dc, 0.45);
            for (const c of state.critters) {
              if (distXZ(p.x, p.z, c.x, c.z) <= r) {
                c.onFire = false;
                if (c.kind === "dragon") { c.overheated = false; c.heat = Math.max(0, c.heat - 30); }
              }
            }
          }
        }
        if (p.sleepTimer <= 0) wakeUpKoalaCoop(p, null);
        return;
      } else {
        const maxAwake = 16 + Heroes.getSkillLv("koala", "caffeine") * 4;
        p.awakeTimer += dt;
        if (p.awakeTimer >= maxAwake) {
          p.sleepTimer = 5.0; p.snoreTick = 0; Sound.snore();
          addFloater(p.x, p.z, "🐨 考拉困倒大睡! 队友按E/J拍醒放双人天雷!", "#ffb3c1", 16);
          return;
        }
      }
    }

    // Kangaroo Warm Pouch
    if (p.heroId === "kangaroo" && p.pouch === "raw_chili") {
      const wpLv = Heroes.getSkillLv("kangaroo", "warmpouch");
      if (wpLv >= 1) {
        p.pouchCook += dt / [6.0, 4.2, 2.6][wpLv - 1];
        if (p.pouchCook >= 1) { p.pouch = "fried_chili"; p.pouchCook = 0; Sound.bell(); syncPlayerHoldMesh(p); addFloater(p.x, p.z, "🦘 育儿袋捂熟爆炒辣!", "#ffd166", 15); }
      }
    }

    // Capybara Zen Aura
    if (p.heroId === "capybara") {
      const oaLv = Heroes.getSkillLv("capybara", "orange_aura");
      const zr = [4.4, 5.2, 6.4, 7.6][oaLv];
      for (const c of state.critters) {
        if (distXZ(p.x, p.z, c.x, c.z) <= zr) {
          if (c.kind === "dragon" && c.heat > 0) c.heat = Math.max(0, c.heat - dt * (9 + oaLv * 5));
          if (oaLv >= 3 && c.onFire) { c.onFire = false; if (c.kind === "dragon") { c.overheated = false; c.heat = 0; } }
        }
      }
    }

    // Co-op Aim-Charge Heavy Turret when holding E / J near a Heavy Turret!
    if (holdingInteract && !p.holding) {
      const nearHeavy = state.critters.find(c => c.isHeavy && c.padId && !c.carriedBy && distXZ(p.x, p.z, c.x, c.z) < 2.6);
      if (nearHeavy) Coop.tryAimChargeTurret(state, p, nearHeavy, dt, coopFx);
      else delete state.coop.aimingTurret[p.id];
    } else {
      delete state.coop.aimingTurret[p.id];
    }

    p.moving = (vx !== 0 || vz !== 0);
    const meta = Heroes.HERO_CATALOG[p.heroId];
    let spd = meta.baseSpeed * state.mods.speedMult;
    if (p.rageTimer > 0) spd *= 1.38;
    if (p.boostTimer > 0) spd *= p.boostMult;
    if (state.timeFreezeTimer > 0) spd *= 1.65;
    if (p.holding && p.holding.type === "critter") spd *= meta.carryMult;
    if (p.holding && p.holding.type === "heavy_coop") spd *= 0.78;

    const iz = state.stage.iceZone;
    const onIce = Boolean(p.heroId !== "capybara" && iz && p.x >= iz.x1 && p.x <= iz.x2 && p.z >= iz.z1 && p.z <= iz.z2);

    let mvx = 0, mvz = 0;
    if (p.moving) {
      const len = Math.hypot(vx, vz);
      vx /= len; vz /= len; p.fx = vx; p.fz = vz;
      mvx = vx * spd * (onIce ? 1.15 : 1.0);
      mvz = vz * spd * (onIce ? 1.15 : 1.0);
    }
    if (onIce) {
      const b = Math.min(1, dt * 5.0);
      p.glideVx += (mvx - p.glideVx) * b;
      p.glideVz += (mvz - p.glideVz) * b;
    } else {
      p.glideVx = mvx; p.glideVz = mvz;
    }

    const windPush = (state.windActive > 0 && p.heroId !== "capybara") ? state.windDir * 1.9 : 0;
    const tvx = p.glideVx + windPush, tvz = p.glideVz;
    if (Math.abs(tvx) > 0.05 || Math.abs(tvz) > 0.05) {
      const nx = p.x + tvx * dt, nz = p.z + tvz * dt;
      if (isWalkable(nx, p.z, p)) p.x = nx;
      if (isWalkable(p.x, nz, p)) p.z = nz;
    }

    const inChasmNow = isInChasm(p.x, p.z);
    p.swimming = (p.heroId === "platypus" && inChasmNow);
    p.hopArc = (p.heroId === "kangaroo" && inChasmNow) ? (0.9 + Math.abs(Math.sin(state.time * 12)) * 0.55) : 0;

    if (p.heroId === "platypus" && p.wasInChasm && !inChasmNow) {
      if (!p.holding) {
        p.holding = { type: "item", kind: "ice_water" };
        syncPlayerHoldMesh(p); Sound.splash();
        addFloater(p.x, p.z, "🦆 上岸自带冰水!", "#90e0ef", 14);
      }
      if (Heroes.getSkillLv("platypus", "aqua_dash") >= 2) splashWaterAt(p.x, p.z);
    }
    p.wasInChasm = inChasmNow;

    if (p.holding && p.holding.type === "critter") {
      p.holding.ref.x = p.x + p.fx * 0.9;
      p.holding.ref.z = p.z + p.fz * 0.9;
    }
  }

  function findEnemyInRange(x, z, range) {
    let best = null, bestSc = -1e9;
    for (const e of state.enemies) {
      if (distXZ(x, z, e.x, e.z) <= range) {
        const sc = e.carryingCritter ? 99999 : e.x;
        if (sc > bestSc) { bestSc = sc; best = e; }
      }
    }
    return best;
  }

  // ==========================================================================
  // Sync 3D Scene Meshes & Render Frame
  // ==========================================================================
  function sync3DAndRender(dt, uiClock) {
    // 1. Diorama Ambient & Interactive State Sync
    if (currentDiorama) {
      const dioramaState = state ? {
        gold: state.gold,
        bridges: state.bridges,
        woks: state.woks,
        levers: [
          { side: "left", pulled: state.leverLeftTimer > 0 },
          { side: "right", pulled: state.leverRightTimer > 0 }
        ],
        bells: [
          { side: "left", ringTimer: state.coop.bellLeftTimer },
          { side: "right", ringTimer: state.coop.bellRightTimer }
        ],
        ultReady: state.ultEnergy >= 100,
        bossShieldActive: state.enemies.some(e => e.isBoss && e.coopShieldHp > 0),
        altarSlots: state.stage.altarSlots.map(sl => {
          const k = state.deck[sl.idx];
          const cost = k ? getSummonCost(k) : 999;
          return { affordable: cost > 0 && state.gold >= cost, cost };
        }),
        dragonSneezeTimer: state.dragonSneezeTimer,
        dragonHurtTimer: state.dragonHurtTimer,
        windActive: state.windActive > 0,
        windDir: state.windDir
      } : { gold: 0, bridges: [], woks: [], levers: [], bells: [], altarSlots: [] };

      Maps.updateStageDiorama(currentDiorama, dioramaState, dt, uiClock);
    }

    // 2. Title Showcase 3D Heroes Animation + Gentle Camera Orbit
    if (currentScreen === "title") {
      camera.position.set(Math.sin(uiClock * 0.25) * 4.5, 22.0, 21.5 + Math.cos(uiClock * 0.25) * 2.0);
      camera.lookAt(0, 0.2, 0.2);
      for (const sh of showcaseHeroes) {
        Heroes.animateHeroMesh(sh.mesh, {
          id: 1, heroId: sh.heroId, name: Heroes.HERO_CATALOG[sh.heroId].shortName,
          fx: Math.sin(uiClock * 0.8 + sh.phase) * 0.4, fz: 1,
          moving: true, sleepTimer: 0, awakeTimer: 0, swingAnim: 0, hopArc: 0
        }, dt, uiClock);
      }
    } else if (currentScreen === "select") {
      camera.position.set(2.8 + Math.sin(uiClock * 0.3) * 1.4, 24.5, 22.0);
      camera.lookAt(2.2, -0.3, 0.5);
    } else if (currentScreen === "play" && state) {
      // Gameplay Camera with Shake!
      const sx = state.shake > 0 ? (Math.random() - 0.5) * state.shake * 0.9 : 0;
      const sz = state.shake > 0 ? (Math.random() - 0.5) * state.shake * 0.9 : 0;
      camera.position.set(CAM_BASE_POS.x + sx, CAM_BASE_POS.y, CAM_BASE_POS.z + sz);
      camera.lookAt(CAM_LOOK);

      // Animate Altar Previews
      for (const ap of state.altarTags || []) {
        ap.preview.rotation.y = uiClock * 1.6 + ap.idx;
        const owned = countCritter(ap.kind);
        const cost = getSummonCost(ap.kind);
        const meta = Critters.CATALOG[ap.kind];
        ap.tag.userData.redraw(
          cost < 0 ? `${meta.shortName} 已满` : `${meta.shortName} ${cost}G (${owned}/${meta.cap})`,
          cost < 0 ? "#495057" : (state.gold >= cost ? "#3b1566" : "#241634"),
          cost < 0 ? "#ff8fab" : (state.gold >= cost ? "#ffd166" : "#ced4da")
        );
      }

      // Sync Players
      for (const p of state.players) {
        p.mesh.position.set(p.x, 0, p.z);
        Heroes.animateHeroMesh(p.mesh, {
          ...p,
          isWaitingHeavy: Boolean(state.coop.heavyWaiting && state.coop.heavyWaiting.playerId === p.id),
          zenAuraRadius: p.heroId === "capybara" ? 5.0 : 0
        }, dt, state.time);
      }

      // Sync Critters
      for (const c of state.critters) {
        const yOff = c.carriedBy ? 0.95 : (c.stolenBy ? 1.35 : 0);
        c.mesh.position.set(c.x, yOff, c.z);
        let upgHint = 0;
        const uc = getUpgradeCost(c);
        if (uc > 0 && state.gold >= uc) {
          const reach = c.kind === "turtle" ? 3.4 : 2.3;
          if (state.players.some(pl => pl.sleepTimer <= 0 && distXZ(pl.x, pl.z, c.x, c.z) < reach)) upgHint = uc;
        }
        Critters.animateCritterMesh(c.mesh, c, dt, state.time, upgHint);
      }

      // Sync Enemies
      for (const e of state.enemies) {
        e.mesh.position.set(e.x, 0, e.z);
        Enemies.animateEnemyMesh(e.mesh, e, dt, state.time);
      }

      // Sync Co-op 3D Tether & Relay Landing Rings
      Coop.updateCoopVisuals(coopVisuals, state, state.time);

      // Update Particles & VFX
      const keepP = [];
      for (const pt of state.particles) {
        pt.life -= dt;
        if (pt.life <= 0) { vfxGroup.remove(pt.mesh); continue; }
        pt.vy -= 9.8 * dt;
        pt.mesh.position.x += pt.vx * dt;
        pt.mesh.position.y = Math.max(0.08, pt.mesh.position.y + pt.vy * dt);
        pt.mesh.position.z += pt.vz * dt;
        pt.mesh.scale.setScalar(Math.max(0.01, pt.life / pt.maxLife));
        keepP.push(pt);
      }
      state.particles = keepP;

      const keepR = [];
      for (const r of state.fxRings) {
        r.life -= dt;
        if (r.life <= 0) { vfxGroup.remove(r.mesh); continue; }
        const p = 1 - r.life / r.maxLife;
        r.mesh.scale.setScalar(0.5 + p * r.maxR);
        r.mesh.material.opacity = (1 - p) * 0.85;
        keepR.push(r);
      }
      state.fxRings = keepR;

      const keepB = [];
      for (const b of state.fxBolts) {
        b.life -= dt;
        if (b.life <= 0) { vfxGroup.remove(b.mesh); continue; }
        b.mat.opacity = b.life / b.maxLife;
        keepB.push(b);
      }
      state.fxBolts = keepB;

      const keepCh = [];
      for (const ch of state.fxChains) {
        ch.life -= dt;
        if (ch.life <= 0) { vfxGroup.remove(ch.mesh); continue; }
        keepCh.push(ch);
      }
      state.fxChains = keepCh;

      // Project 3D Floating Text into Crisp 2D DOM
      const keepF = [];
      for (const fl of state.floaters) {
        fl.life -= dt;
        fl.y += 1.45 * dt;
        if (fl.life <= 0) { fl.el.remove(); continue; }
        const sc = worldToScreen(fl.x, fl.y, fl.z);
        fl.el.style.left = `${sc.x}px`;
        fl.el.style.top = `${sc.y}px`;
        fl.el.style.opacity = String(Math.min(1, (fl.life / fl.maxLife) * 1.5));
        keepF.push(fl);
      }
      state.floaters = keepF;
    }

    renderer.render(scene, camera);
  }

  // ==========================================================================
  // HUD, Modals & Event Wiring
  // ==========================================================================
  function updateHudDom() {
    if (!state) return;
    hudGold.textContent = `${state.gold}G`;
    hudWave.textContent = `${state.waveIndex + 1} / ${state.stage.waves.length}`;
    hudHp.textContent = `${state.baseHp} / ${state.maxBaseHp}`;
    hudCoop.textContent = String(state.coop.synergyScore || 0);
    const pct = Math.floor(state.ultEnergy);
    hudUlt.textContent = pct >= 100 ? "100% 拉双杆!" : `${pct}%`;
    hudUltChip.classList.toggle("ult-ready", pct >= 100);
    hudKills.textContent = String(state.kills);

    // Live Co-op Sync Callout Banner
    let alertTxt = "";
    const bossShield = state.enemies.some(e => e.isBoss && e.coopShieldHp > 0);
    if (state.coop.bellLeftTimer > 0 && state.coop.bellRightTimer <= 0) {
      alertTxt = `🔔 左侧共鸣钟已响 (${state.coop.bellLeftTimer.toFixed(1)}s)！队友快敲右侧钟楼触发破盾！`;
    } else if (state.coop.bellRightTimer > 0 && state.coop.bellLeftTimer <= 0) {
      alertTxt = `🔔 右侧共鸣钟已响 (${state.coop.bellRightTimer.toFixed(1)}s)！队友快敲左侧钟楼触发破盾！`;
    } else if (state.coop.heavyWaiting) {
      alertTxt = "🤝 队友正在等合抬重炮！快跑过去按 F / K 一起抬！";
    } else if (bossShield) {
      alertTxt = "🛡️ Boss 展开双人共鸣护盾！同步敲两侧钟楼，或隔空抛接制作🌟合体弹破盾！";
    }
    coopAlertEl.textContent = alertTxt;
    coopAlertEl.classList.toggle("hidden", !alertTxt);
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

      document.getElementById(`hh-emoji-${idx + 1}`).textContent = (p.heroId === "koala" && p.sleepTimer > 0) ? "💤" : meta.emoji;
      document.getElementById(`hh-name-${idx + 1}`).textContent = `${p.name} · Lv.${pr.level}${pr.points > 0 ? ` (+${pr.points}点)` : ""}`;

      const sk1El = document.getElementById(`hh-sk1-${idx + 1}`);
      sk1El.textContent = p.sk1Cd <= 0 ? `${sk1Key} ${meta.skills[0].name}` : `${sk1Key} ${Math.ceil(p.sk1Cd)}s`;
      sk1El.className = "hh-pill" + (p.sk1Cd <= 0 ? " ready" : "");

      const ultEl = document.getElementById(`hh-ult-${idx + 1}`);
      if (ultLv <= 0) { ultEl.textContent = `${ultKey} 必杀(未点)`; ultEl.className = "hh-pill locked"; }
      else if (p.ultCd <= 0) { ultEl.textContent = `${ultKey} ${ultSkill.name}`; ultEl.className = "hh-pill ready"; }
      else { ultEl.textContent = `${ultKey} ${Math.ceil(p.ultCd)}s`; ultEl.className = "hh-pill"; }

      const trEl = document.getElementById(`hh-trait-${idx + 1}`);
      if (p.holding && p.holding.type === "item" && p.holding.kind === "combo_core") {
        trEl.textContent = "🌟 手持合体弹!"; trEl.className = "hh-pill ready";
      } else if (p.heroId === "koala") {
        if (p.sleepTimer > 0) { trEl.textContent = `💤 睡着 ${p.sleepTimer.toFixed(1)}s`; trEl.className = "hh-pill sleep"; }
        else { trEl.textContent = `清醒 ${Math.ceil(Math.max(0, 16 + Heroes.getSkillLv("koala", "caffeine") * 4 - p.awakeTimer))}s`; trEl.className = "hh-pill"; }
      } else if (p.heroId === "kangaroo") {
        trEl.textContent = p.pouch ? "🦘 袋中有料" : "🦘 双格袋/可抱队友"; trEl.className = "hh-pill";
      } else if (p.heroId === "capybara") {
        trEl.textContent = "🍊 温泉稳态场"; trEl.className = "hh-pill";
      } else if (p.heroId === "platypus") {
        trEl.textContent = p.swimming ? "🌊 潜水中" : "🦆 自由游河"; trEl.className = "hh-pill";
      } else {
        trEl.textContent = "🎩 魔术复制"; trEl.className = "hh-pill";
      }
    });
  }

  function openUpgradeModal(bonusGold) {
    state.phase = "upgrade"; Sound.win();
    const nextWave = state.stage.waves[state.waveIndex + 1];
    document.getElementById("upgrade-title").textContent = `✨ ${state.stage.waves[state.waveIndex].name} 守住！（+${bonusGold}G）`;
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
    showWaveBanner(state.stage.waves[state.waveIndex].name, state.stage.waves[state.waveIndex].hint);
    Sound.bell(); updateHudDom();
  }

  function endGame(won) {
    state.phase = won ? "won" : "lost";
    modalEnd.classList.remove("hidden");
    const starsEl = document.getElementById("end-stars");
    const titleEl = document.getElementById("end-title");
    const descEl = document.getElementById("end-desc");
    const coopEl = document.getElementById("end-coop-summary");
    const nextBtn = document.getElementById("btn-end-next");

    coopEl.textContent = `🤝 双人默契总分 ${state.coop.synergyScore} · 接力合体弹 ${state.coop.relayCount} 次 · 双钟破盾 ${state.coop.syncBreaks} 次 · 双雄合击 ${state.coop.dualUlts} 次`;

    if (won) {
      Sound.win();
      const ratio = state.baseHp / state.maxBaseHp;
      const stars = ratio >= 0.8 ? 3 : (ratio >= 0.45 ? 2 : 1);
      saveBestStars(config.stage, stars);
      titleEl.textContent = config.stage === 3 ? "🏆 v1.0 全三关双人通关！最佳搭档！" : `🎉 ${state.stage.shortName} 守卫成功！`;
      starsEl.textContent = renderStars(stars); starsEl.style.color = "#ffd166";
      descEl.textContent = `顶住全部 ${state.stage.waves.length} 波攻势与 Boss，共击退 ${state.kills} 名敌人！`;
      nextBtn.style.display = config.stage < 3 ? "inline-flex" : "none";
    } else {
      Sound.alert();
      titleEl.textContent = "😵 工坊沦陷！古龙幼崽被吵醒了";
      starsEl.textContent = "☆☆☆"; starsEl.style.color = "#9aa3b5";
      descEl.textContent = `坚持到第 ${state.waveIndex + 1} / ${state.stage.waves.length} 波。提示：多用隔空抛接合成🌟合体弹，Boss 举盾时两人同步敲响左右钟楼！`;
      nextBtn.style.display = "none";
    }
  }

  function startMatch() {
    state = createMatchState();
    [modalUpgrade, modalPause, modalEnd, modalHeroes, modalCoop, modalControls].forEach(m => m.classList.add("hidden"));
    showScreen("play");
    updateHudDom();
    updateHeroHudDom();
    Sound.bell();
  }

  function syncMuteButtons() {
    const m = Sound.isMuted;
    document.getElementById("btn-title-mute").textContent = m ? "🔇 已静音" : "🔊 音效开";
    document.getElementById("btn-play-mute").textContent = m ? "🔇 静音" : "🔊 音效";
  }

  // Button wiring
  document.getElementById("btn-go-select").onclick = () => { Sound.click(); showScreen("select"); };
  document.getElementById("btn-back-title").onclick = () => { Sound.click(); showScreen("title"); };
  document.getElementById("btn-title-heroes").onclick = () => { Sound.click(); openHeroHall(Heroes.HERO_IDS[config.p1HeroIdx]); };
  document.getElementById("btn-select-heroes").onclick = () => { Sound.click(); openHeroHall(Heroes.HERO_IDS[config.p1HeroIdx]); };
  document.getElementById("btn-play-heroes").onclick = () => { Sound.click(); openHeroHall(state ? state.players[0].heroId : "koala"); };
  document.getElementById("btn-pause-heroes").onclick = () => { Sound.click(); modalPause.classList.add("hidden"); openHeroHall(state ? state.players[0].heroId : "koala"); };
  document.getElementById("btn-end-heroes").onclick = () => { Sound.click(); openHeroHall(Heroes.HERO_IDS[config.p1HeroIdx]); };
  document.getElementById("btn-close-heroes").onclick = () => { Sound.click(); closeHeroHall(); };
  document.getElementById("btn-reset-skills").onclick = () => { Sound.bell(); Heroes.resetSkills(activeHallHeroId); renderHeroHall(); };

  document.getElementById("btn-open-coop").onclick = () => { Sound.click(); modalCoop.classList.remove("hidden"); };
  document.getElementById("btn-open-controls").onclick = () => { Sound.click(); modalControls.classList.remove("hidden"); };
  document.querySelectorAll("[data-close]").forEach(btn => {
    btn.onclick = () => { Sound.click(); document.getElementById(btn.dataset.close).classList.add("hidden"); };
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
  document.getElementById("btn-launch-game").onclick = () => startMatch();
  document.getElementById("btn-title-mute").onclick = () => { Sound.toggleMute(); syncMuteButtons(); };
  document.getElementById("btn-play-mute").onclick = () => { Sound.toggleMute(); syncMuteButtons(); };
  document.getElementById("btn-play-pause").onclick = () => { if (state && state.phase === "playing") { state.paused = true; modalPause.classList.remove("hidden"); } };
  document.getElementById("btn-play-map").onclick = () => { Sound.click(); [modalPause, modalEnd, modalUpgrade].forEach(m => m.classList.add("hidden")); showScreen("select"); };
  document.getElementById("btn-resume").onclick = () => { Sound.click(); if (state) state.paused = false; modalPause.classList.add("hidden"); };
  document.getElementById("btn-pause-restart").onclick = () => startMatch();
  document.getElementById("btn-pause-map").onclick = () => { Sound.click(); modalPause.classList.add("hidden"); showScreen("select"); };
  document.getElementById("btn-end-replay").onclick = () => startMatch();
  document.getElementById("btn-end-next").onclick = () => { if (config.stage < 3) { config.stage += 1; startMatch(); } };
  document.getElementById("btn-end-map").onclick = () => { Sound.click(); modalEnd.classList.add("hidden"); showScreen("select"); };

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
        if (state.phase === "playing") { state.paused = !state.paused; modalPause.classList.toggle("hidden", !state.paused); }
      }
    }
  });
  window.addEventListener("keyup", (ev) => keysDown.delete(ev.code));

  // Boot Title Screen with Live Nintendo 2.5D Diorama!
  showScreen("title");
  syncMuteButtons();

  let lastTs = performance.now();
  let uiClock = 0;
  function animate(ts) {
    const dt = Math.min(0.05, (ts - lastTs) / 1000);
    lastTs = ts;
    uiClock += dt;
    updateMatch(dt);
    sync3DAndRender(dt, uiClock);
    keysJustPressed.clear();
    requestAnimationFrame(animate);
  }
  requestAnimationFrame(animate);
})();
