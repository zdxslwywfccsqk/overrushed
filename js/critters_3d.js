/* ============================================================================
 * OverRushed v1.0 — 3D Living Critter Turrets (Nintendo 2.5D Toybox Style)
 * 6-select-4 Deck · Per-Critter Cap 2 · Lv.1->Lv.3 · Strict Binary Reload
 * Heavy 2P Co-op Turrets (双人抬杠 / 瞄准合体3x超载) & Combo Core Resonance!
 * Classic <script> global export: window.OverRushedCritters3D
 * ============================================================================ */

window.OverRushedCritters3D = (() => {
  "use strict";

  const R3D = window.OverRushed3D;
  const {
    PALETTE,
    makeToonMat,
    makeBasicMat,
    addPart,
    addEyes,
    makeShadowBlob,
    makeRing,
    makeBillboardTag,
    make3DBar,
    makeCrown3D
  } = R3D;

  const MAX_DECK = 4;
  const ALL_KINDS = ["frog", "dragon", "slime", "hedgehog", "greedfrog", "turtle"];

  const CATALOG = {
    frog: {
      kind: "frog",
      name: "机枪噗噗蛙",
      shortName: "噗噗蛙",
      icon: "🐸",
      role: "连发机枪",
      color: "#4cc95b",
      accentHex: 0x4cc95b,
      heavy: false,
      isRoadblock: false,
      cap: 2,
      maxLevel: 3,
      cost: 45,
      upgradeCosts: [65, 110],
      range: 8.4,
      cd: [0.42, 0.34, 0.27],
      dmg: [22, 32, 46],
      pierce: [0, 0, 0.48],
      ammoPerFeed: [18, 26, 38],
      maxAmmo: [18, 26, 38],
      comboAmmo: [12, 16, 22],
      comboAoe: 2.3,
      comboPierce: 1.0,
      comboDmgMult: 1.5,
      accepts: ["raw_berry", "combo_core"],
      feedLabel: "浆果",
      desc: "高速单点浆果机枪！1颗浆果装满18/26/38发，Lv.3自带48%破甲。",
      comboDesc: "喂入连携核心：发射爆炸破甲彩虹籽！"
    },

    dragon: {
      kind: "dragon",
      name: "🔥 双人炎龙巨炮",
      shortName: "炎龙炮",
      icon: "🐉",
      role: "双人重炮",
      color: "#e63946",
      accentHex: 0xf77f00,
      heavy: true,
      isRoadblock: false,
      cap: 2,
      maxLevel: 3,
      cost: 90,
      upgradeCosts: [95, 150],
      range: 9.2,
      cd: [1.12, 1.0, 0.9],
      rawCd: 1.12,
      friedCd: 1.0,
      rawCharges: [6, 8, 11],
      friedCharges: [7, 10, 13],
      maxAmmo: [7, 10, 13],
      rawDmg: [36, 48, 66],
      friedDmg: [90, 120, 160],
      aoe: [2.6, 3.1, 3.6],
      coopOverdriveMult: 3,
      comboCharges: [8, 10, 13],
      comboShieldMult: 2.8,
      accepts: ["raw_chili", "fried_chili", "ice_water", "combo_core"],
      feedLabel: "辣椒/炒椒",
      desc: "重型双人抬杠巨炮！1人瞄准+队友喂料触发3×合体超载！炒椒爆发翻倍，过热需浇冰水。",
      comboDesc: "喂入连携核心：冰火破盾巨炮（超高Boss护盾伤害+零过热）！"
    },

    slime: {
      kind: "slime",
      name: "炼金史莱姆",
      shortName: "史莱姆",
      icon: "🧪",
      role: "冰酸炼金",
      color: "#4cc9f0",
      accentHex: 0x4cc9f0,
      heavy: false,
      isRoadblock: false,
      cap: 2,
      maxLevel: 3,
      cost: 65,
      upgradeCosts: [75, 125],
      range: 8.6,
      cd: [1.22, 1.0, 0.84],
      dmg: [26, 38, 54],
      aoe: [2.4, 2.9, 3.4],
      ammoPerFeed: [12, 18, 26],
      maxAmmo: [12, 18, 26],
      slowFactor: 0.45,
      slowDuration: 3.4,
      meltDuration: 4.5,
      comboAmmo: [12, 18, 26],
      comboShieldMult: 2.0,
      accepts: ["ice_water", "raw_chili", "fried_chili", "combo_core"],
      feedLabel: "冰水/辣椒",
      desc: "空腹喂冰水变冰霜减速，喂辣椒变强酸融甲！装弹12/18/26发，范围炼金控场。",
      comboDesc: "喂入连携核心：冰酸双绝（同时减速+融甲+Boss破盾）！"
    },

    hedgehog: {
      kind: "hedgehog",
      name: "⚡ 闪电刺猬",
      shortName: "闪电刺猬",
      icon: "🦔",
      role: "连锁雷电",
      color: "#ffbe0b",
      accentHex: 0x3a86ff,
      heavy: false,
      isRoadblock: false,
      cap: 2,
      maxLevel: 3,
      cost: 75,
      upgradeCosts: [85, 135],
      range: 8.8,
      cd: [1.02, 0.86, 0.72],
      dmg: [34, 48, 66],
      jumps: [3, 4, 5],
      shockCritVsSlow: 1.6,
      ammoPerFeed: [14, 20, 28],
      maxAmmo: [14, 20, 28],
      comboJumps: 6,
      comboPierce: 1.0,
      comboAmmo: [14, 20, 28],
      accepts: ["raw_berry", "combo_core"],
      feedLabel: "浆果",
      desc: "3/4/5段连锁闪电，对减速敌人触发1.6×感电暴击！每次充能14/20/28发。",
      comboDesc: "喂入连携核心：超导雷暴（6段全破甲闪电链）！"
    },

    greedfrog: {
      kind: "greedfrog",
      name: "💰 吞金巨炮蛙",
      shortName: "吞金蛙",
      icon: "👑",
      role: "重型金炮",
      color: "#ffd166",
      accentHex: 0xffb703,
      heavy: true,
      isRoadblock: false,
      cap: 2,
      maxLevel: 3,
      cost: 100,
      upgradeCosts: [105, 165],
      range: 9.6,
      cd: [1.18, 1.02, 0.88],
      dmg: [34, 48, 66],
      ammoPerFeed: [12, 16, 22],
      maxAmmo: [12, 16, 22],
      goldCostPerShot: 20,
      goldDmg: [120, 168, 230],
      goldPierce: 1.0,
      aoe: [3.0, 3.5, 4.0],
      comboShots: 6,
      comboFreeGold: true,
      accepts: ["raw_berry", "combo_core"],
      feedLabel: "浆果/金币",
      desc: "重型双人抬杠金炮！喂浆果发12/16/22发溅射；空弹且金币≥20G时自动吞金发射100%破甲黄金巨炮！",
      comboDesc: "喂入连携核心：免费黄金核弹 ×6！"
    },

    turtle: {
      kind: "turtle",
      name: "瞌睡胖石龟",
      shortName: "胖石龟",
      icon: "🐢",
      role: "路障坦克",
      color: "#8d99ae",
      accentHex: 0x74c69d,
      heavy: false,
      isRoadblock: true,
      cap: 2,
      maxLevel: 3,
      cost: 55,
      upgradeCosts: [70, 115],
      range: 2.4,
      maxHp: [130, 225, 350],
      thorns: [0, 18, 32],
      regen: [0, 4, 15],
      accepts: ["raw_berry", "ice_water", "combo_core"],
      feedLabel: "浆果/冰水",
      desc: "部署于道路垫阻挡地面敌人！Lv.2/3解锁荆棘反伤与自动回血，壳顶自带警报小金铃。",
      comboDesc: "喂入连携核心：瞬满龟壳护盾并震晕周围敌人！"
    }
  };

  function isCritterLoaded(c) {
    if (!c) return false;
    if (c.kind === "dragon") return (c.charges || 0) > 0;
    if (c.kind === "turtle") return false;
    return (c.ammo || 0) > 0;
  }

  /* ==========================================================================
   * Shared Visual FX Builders (Handles, Fire, Ice, Combo Aura, Aim Ring)
   * ========================================================================== */

  function addHeavyLiftingHandles(parent, spanX = 0.78, y = 0.48, gripColor = 0xe63946) {
    const brassMat = makeToonMat(0xffc947, { emissive: 0xd98200, emissiveIntensity: 0.18 });
    const darkBrassMat = makeToonMat(0xb07318);
    const gripMat = makeToonMat(gripColor);
    const ringMat = makeToonMat(0xffe699);

    [-1, 1].forEach(side => {
      const hg = new THREE.Group();
      hg.position.set(side * spanX, y, 0.02);

      // Sturdy side mount bracket attached to critter flank
      addPart(hg, new THREE.CylinderGeometry(0.11, 0.13, 0.16, 10), darkBrassMat, [-side * 0.11, 0, 0], [0, 0, Math.PI / 2]);
      // Twin curved strut arms reaching out to carry bar
      addPart(hg, new THREE.CylinderGeometry(0.036, 0.04, 0.24, 8), brassMat, [-side * 0.03, 0, 0.20], [Math.PI / 2, 0, side * 0.35]);
      addPart(hg, new THREE.CylinderGeometry(0.036, 0.04, 0.24, 8), brassMat, [-side * 0.03, 0, -0.20], [Math.PI / 2, 0, -side * 0.35]);
      // Main shiny brass lifting bar (horizontal along Z so two players grab left/right sides!)
      addPart(hg, new THREE.CylinderGeometry(0.052, 0.052, 0.68, 10), brassMat, [side * 0.05, 0, 0], [Math.PI / 2, 0, 0]);
      // Central non-slip co-op grip wrap
      addPart(hg, new THREE.CylinderGeometry(0.064, 0.064, 0.30, 10), gripMat, [side * 0.05, 0, 0], [Math.PI / 2, 0, 0]);
      // Shiny brass end-caps / pommels
      addPart(hg, new THREE.SphereGeometry(0.072, 10, 8), ringMat, [side * 0.05, 0, 0.35]);
      addPart(hg, new THREE.SphereGeometry(0.072, 10, 8), ringMat, [side * 0.05, 0, -0.35]);

      parent.add(hg);
    });
  }

  function makeFireGroup(scale = 1.0) {
    const g = new THREE.Group();
    const outerMat = makeToonMat(0xff3b1f, { emissive: 0xff2a00, emissiveIntensity: 0.7, transparent: true, opacity: 0.92 });
    const midMat = makeToonMat(0xff8c00, { emissive: 0xff6d00, emissiveIntensity: 0.8 });
    const innerMat = makeToonMat(0xffe64d, { emissive: 0xffd166, emissiveIntensity: 0.95 });

    const flames = [];
    const specs = [
      { pos: [0, 0.52, 0], r: 0.34, h: 0.88, mat: outerMat, speed: 13, ph: 0 },
      { pos: [-0.26, 0.42, 0.16], r: 0.22, h: 0.62, mat: midMat, speed: 16, ph: 1.2 },
      { pos: [0.26, 0.40, -0.14], r: 0.23, h: 0.65, mat: midMat, speed: 14, ph: 2.5 },
      { pos: [0.06, 0.48, 0.18], r: 0.18, h: 0.56, mat: innerMat, speed: 18, ph: 3.7 },
      { pos: [-0.14, 0.46, -0.20], r: 0.17, h: 0.52, mat: innerMat, speed: 17, ph: 5.0 }
    ];

    specs.forEach(s => {
      const cone = addPart(g, new THREE.ConeGeometry(s.r * scale, s.h * scale, 7), s.mat, [s.pos[0] * scale, s.pos[1] * scale, s.pos[2] * scale], [0, 0, 0], [1, 1, 1], false);
      cone.userData = { baseY: s.pos[1] * scale, speed: s.speed, ph: s.ph };
      flames.push(cone);
    });

    g.userData.flames = flames;
    g.visible = false;
    return g;
  }

  function makeIceCube(size = 1.32) {
    const g = new THREE.Group();
    const outerMat = makeToonMat(0x88e8ff, {
      emissive: 0x48cae4,
      emissiveIntensity: 0.35,
      transparent: true,
      opacity: 0.54
    });
    const edgeMat = makeBasicMat(0xe0fbff, {
      transparent: true,
      opacity: 0.65,
      wireframe: true
    });
    const glintMat = makeToonMat(0xffffff, {
      emissive: 0xd8f8ff,
      emissiveIntensity: 0.6,
      transparent: true,
      opacity: 0.85
    });

    addPart(g, new THREE.BoxGeometry(size, size * 0.96, size), outerMat, [0, size * 0.48, 0], [0, 0.14, 0], [1, 1, 1], false);
    addPart(g, new THREE.BoxGeometry(size * 1.01, size * 0.97, size * 1.01), edgeMat, [0, size * 0.48, 0], [0, 0.14, 0], [1, 1, 1], false);
    // Cute frost crystals jutting off corners
    addPart(g, new THREE.OctahedronGeometry(0.18, 0), glintMat, [-size * 0.42, size * 0.88, size * 0.35], [0.3, 0.4, 0.2], [0.8, 1.3, 0.8], false);
    addPart(g, new THREE.OctahedronGeometry(0.14, 0), glintMat, [size * 0.44, size * 0.72, -size * 0.32], [-0.2, 0.6, 0.4], [0.7, 1.2, 0.7], false);

    g.visible = false;
    return g;
  }

  function makeComboAura(radius = 0.82) {
    const g = new THREE.Group();
    const goldMat = makeBasicMat(0xffd166, { transparent: true, opacity: 0.9, side: THREE.DoubleSide });
    const cyanMat = makeBasicMat(0x4cc9f0, { transparent: true, opacity: 0.85, side: THREE.DoubleSide });
    const pinkMat = makeBasicMat(0xff5d8f, { transparent: true, opacity: 0.85, side: THREE.DoubleSide });

    const floorRing = makeRing(radius * 0.86, radius * 1.06, 0xffd166, 0.85);
    floorRing.position.y = 0.08;
    g.add(floorRing);

    const tiltRing1 = addPart(g, new THREE.TorusGeometry(radius * 0.95, 0.045, 8, 28), cyanMat, [0, 0.56, 0], [Math.PI / 2 - 0.35, 0, 0], [1, 1, 1], false);
    const tiltRing2 = addPart(g, new THREE.TorusGeometry(radius * 0.88, 0.04, 8, 28), pinkMat, [0, 0.62, 0], [Math.PI / 2 + 0.38, 0.5, 0], [1, 1, 1], false);

    const stars = [];
    const starGeo = new THREE.OctahedronGeometry(0.11, 0);
    for (let i = 0; i < 4; i++) {
      const ang = (i / 4) * Math.PI * 2;
      const mat = i % 2 === 0 ? goldMat : cyanMat;
      const st = addPart(g, starGeo, mat, [Math.cos(ang) * radius, 0.65, Math.sin(ang) * radius], [0, 0, 0], [1, 1.2, 1], false);
      st.userData = { angle: ang, radius };
      stars.push(st);
    }

    g.userData = { floorRing, tiltRing1, tiltRing2, stars };
    g.visible = false;
    return g;
  }

  function makeAimRing(radius = 0.96) {
    const g = new THREE.Group();
    const outer = makeRing(radius * 0.92, radius * 1.08, 0x4cc9f0, 0.92);
    outer.position.y = 0.09;
    g.add(outer);

    const inner = makeRing(radius * 0.72, radius * 0.82, 0xffd166, 0.88);
    inner.position.y = 0.095;
    g.add(inner);

    const pipGroup = new THREE.Group();
    const pipMat = makeBasicMat(0xffd166);
    const pipGeo = new THREE.ConeGeometry(0.11, 0.22, 4);
    for (let i = 0; i < 4; i++) {
      const a = (i / 4) * Math.PI * 2;
      const pip = addPart(pipGroup, pipGeo, pipMat, [Math.cos(a) * (radius * 1.15), 0.14, Math.sin(a) * (radius * 1.15)], [0, -a, Math.PI / 2], [1, 1, 1], false);
    }
    g.add(pipGroup);

    g.userData = { outer, inner, pipGroup };
    g.visible = false;
    return g;
  }

  /* ==========================================================================
   * 6 Nintendo-Style 3D Living Critter Turret Models
   * ========================================================================== */

  function buildFrog(bodyGroup, rig) {
    const greenMain = makeToonMat(0x4cc95b);
    const greenLight = makeToonMat(0x7ae582);
    const greenDark = makeToonMat(0x2d9348);
    const bellyMat = makeToonMat(0xe2f9d6);
    const cheekMat = makeToonMat(0xff9bb3);
    const mouthRimMat = makeToonMat(0x80ed99);
    const throatMat = makeToonMat(0x241634);
    const tongueMat = makeToonMat(0xff5d8f);
    const whiteMat = makeToonMat(0xffffff);
    const pupilMat = makeToonMat(0x1b1026);
    const ammoMat = makeToonMat(0x7b4ce2, { emissive: 0x5a189a, emissiveIntensity: 0.35, unique: true });

    // Plump wide emerald frog body
    addPart(bodyGroup, new THREE.SphereGeometry(0.52, 18, 14), greenMain, [0, 0.44, -0.02], [0, 0, 0], [1.14, 0.88, 1.06]);
    // Soft cream-mint belly
    addPart(bodyGroup, new THREE.SphereGeometry(0.40, 14, 12), bellyMat, [0, 0.34, 0.24], [0, 0, 0], [1.05, 0.80, 0.65]);

    // Chunky folded frog haunches & webbed feet
    [-1, 1].forEach(side => {
      addPart(bodyGroup, new THREE.SphereGeometry(0.26, 12, 10), greenDark, [side * 0.47, 0.24, -0.10], [0, side * 0.3, 0], [0.85, 0.92, 1.18]);
      addPart(bodyGroup, new THREE.CylinderGeometry(0.16, 0.20, 0.08, 8), greenLight, [side * 0.45, 0.05, 0.14], [0, side * 0.35, 0], [1.0, 1.0, 1.35]);
      // Front stubby hands
      addPart(bodyGroup, new THREE.SphereGeometry(0.13, 10, 8), greenLight, [side * 0.35, 0.14, 0.36], [0, 0, 0], [1.0, 0.72, 1.2]);
    });

    // Wide open cannon mouth pointing +Z!
    const mouthGroup = new THREE.Group();
    mouthGroup.position.set(0, 0.46, 0.46);
    addPart(mouthGroup, new THREE.CylinderGeometry(0.28, 0.31, 0.24, 16), mouthRimMat, [0, 0, 0.04], [Math.PI / 2, 0, 0]);
    addPart(mouthGroup, new THREE.TorusGeometry(0.27, 0.055, 8, 18), greenLight, [0, 0, 0.15]);
    addPart(mouthGroup, new THREE.CylinderGeometry(0.21, 0.19, 0.18, 14), throatMat, [0, 0, 0.08], [Math.PI / 2, 0, 0], [1, 1, 1], false);
    addPart(mouthGroup, new THREE.SphereGeometry(0.11, 10, 8), tongueMat, [0, -0.10, 0.13], [0, 0, 0], [1.1, 0.55, 1.1], false);
    const loadedAmmoMesh = addPart(mouthGroup, new THREE.SphereGeometry(0.16, 12, 10), ammoMat, [0, 0.01, 0.16], [0, 0, 0], [1, 1, 1], false);
    bodyGroup.add(mouthGroup);

    // Puffy inflatable rosy-lime cheeks
    const cheekLeft = addPart(bodyGroup, new THREE.SphereGeometry(0.22, 12, 10), greenLight, [-0.46, 0.44, 0.24], [0, 0, 0], [1.0, 0.92, 0.92]);
    addPart(cheekLeft, new THREE.SphereGeometry(0.11, 10, 8), cheekMat, [-0.07, 0.01, 0.15], [0, 0, 0], [1.1, 0.75, 0.5], false);
    const cheekRight = addPart(bodyGroup, new THREE.SphereGeometry(0.22, 12, 10), greenLight, [0.46, 0.44, 0.24], [0, 0, 0], [1.0, 0.92, 0.92]);
    addPart(cheekRight, new THREE.SphereGeometry(0.11, 10, 8), cheekMat, [0.07, 0.01, 0.15], [0, 0, 0], [1.1, 0.75, 0.5], false);

    // Big round cartoon eyes perched high on top of head
    [-1, 1].forEach(side => {
      const eyePod = new THREE.Group();
      eyePod.position.set(side * 0.28, 0.86, 0.16);
      addPart(eyePod, new THREE.SphereGeometry(0.21, 14, 12), greenMain, [0, 0, 0]);
      addPart(eyePod, new THREE.SphereGeometry(0.16, 12, 10), whiteMat, [0, 0.02, 0.09], [0, 0, 0], [1.0, 1.05, 0.72], false);
      addPart(eyePod, new THREE.SphereGeometry(0.095, 10, 8), pupilMat, [0, 0.03, 0.18], [0, 0, 0], [0.95, 1.1, 0.65], false);
      addPart(eyePod, new THREE.SphereGeometry(0.038, 8, 8), makeBasicMat(0xffffff), [0.04, 0.08, 0.23], [0, 0, 0], [1, 1, 1], false);
      bodyGroup.add(eyePod);
    });

    // Cute leafy sprout crown on top of head
    const sprout = new THREE.Group();
    sprout.position.set(0, 0.90, -0.02);
    addPart(sprout, new THREE.CylinderGeometry(0.028, 0.036, 0.22, 6), greenDark, [0, 0.10, 0]);
    addPart(sprout, new THREE.SphereGeometry(0.13, 10, 8), greenLight, [-0.12, 0.22, 0.02], [0.2, 0, 0.65], [1.25, 0.45, 0.8]);
    addPart(sprout, new THREE.SphereGeometry(0.12, 10, 8), greenMain, [0.12, 0.21, -0.02], [-0.2, 0, -0.65], [1.15, 0.42, 0.78]);
    bodyGroup.add(sprout);

    rig.cheekLeft = cheekLeft;
    rig.cheekRight = cheekRight;
    rig.loadedAmmoMesh = loadedAmmoMesh;
    rig.loadedAmmoMat = ammoMat;
    rig.sprout = sprout;
    rig.crownY = 1.24;
    rig.barY = 1.72;
  }

  function buildDragon(bodyGroup, rig) {
    const crimsonMat = makeToonMat(0xe63946);
    const orangeMat = makeToonMat(0xf77f00);
    const darkRedMat = makeToonMat(0xa4161a);
    const goldMat = makeToonMat(0xffd166);
    const brassMat = makeToonMat(0xe09f3e);
    const furnaceMat = makeToonMat(0xffb703, { emissive: 0xff5400, emissiveIntensity: 0.55, unique: true });
    const smokeMat = makeToonMat(0xf1faee, { transparent: true, opacity: 0.72, unique: true });
    const throatMat = makeToonMat(0x3a0c12);

    // Chunky crimson dragon torso
    addPart(bodyGroup, new THREE.SphereGeometry(0.58, 18, 14), crimsonMat, [0, 0.54, -0.04], [0, 0, 0], [1.12, 0.96, 1.15]);

    // Round golden belly furnace with glowing molten core & grate bars
    addPart(bodyGroup, new THREE.SphereGeometry(0.42, 14, 12), furnaceMat, [0, 0.42, 0.34], [0, 0, 0], [0.98, 0.84, 0.52]);
    addPart(bodyGroup, new THREE.TorusGeometry(0.32, 0.055, 8, 18), goldMat, [0, 0.42, 0.50], [0.12, 0, 0]);
    for (let i = -1; i <= 1; i++) {
      addPart(bodyGroup, new THREE.CylinderGeometry(0.024, 0.024, 0.52, 6), brassMat, [i * 0.12, 0.42, 0.54], [0.12, 0, 0]);
    }

    // Sturdy clawed feet
    [-1, 1].forEach(side => {
      addPart(bodyGroup, new THREE.CylinderGeometry(0.18, 0.22, 0.24, 10), darkRedMat, [side * 0.42, 0.12, 0.10]);
      addPart(bodyGroup, new THREE.ConeGeometry(0.06, 0.14, 5), goldMat, [side * 0.42, 0.07, 0.30], [Math.PI / 2, 0, 0]);
      addPart(bodyGroup, new THREE.ConeGeometry(0.055, 0.12, 5), goldMat, [side * 0.52, 0.07, 0.26], [Math.PI / 2, 0, -side * 0.3]);
    });

    // Chunky spiked dragon tail behind
    addPart(bodyGroup, new THREE.ConeGeometry(0.24, 0.72, 10), crimsonMat, [0, 0.32, -0.78], [-Math.PI / 2 + 0.28, 0, 0]);
    addPart(bodyGroup, new THREE.ConeGeometry(0.11, 0.22, 6), orangeMat, [0, 0.52, -0.62], [-0.4, 0, 0]);
    addPart(bodyGroup, new THREE.ConeGeometry(0.09, 0.18, 6), goldMat, [0, 0.44, -0.84], [-0.5, 0, 0]);

    // Dragon head & big cannon snout
    const head = new THREE.Group();
    head.position.set(0, 0.92, 0.24);
    addPart(head, new THREE.SphereGeometry(0.36, 14, 12), crimsonMat, [0, 0.04, -0.04], [0, 0, 0], [1.06, 0.92, 1.05]);
    // Cannon snout barrel
    addPart(head, new THREE.CylinderGeometry(0.24, 0.28, 0.42, 14), orangeMat, [0, -0.02, 0.30], [Math.PI / 2, 0, 0]);
    addPart(head, new THREE.TorusGeometry(0.24, 0.055, 8, 16), goldMat, [0, -0.02, 0.49]);
    addPart(head, new THREE.CylinderGeometry(0.18, 0.16, 0.20, 12), throatMat, [0, -0.02, 0.42], [Math.PI / 2, 0, 0], [1, 1, 1], false);
    addPart(head, new THREE.SphereGeometry(0.13, 10, 8), furnaceMat, [0, -0.02, 0.44], [0, 0, 0], [1, 1, 0.7], false);

    // Expressive eyes + fierce-cute brows
    addEyes(head, { x: 0.20, y: 0.12, z: 0.24, r: 0.075, cheekColor: 0xffb703, cheekY: 0.02, cheekX: 0.28 });
    [-1, 1].forEach(side => {
      addPart(head, new THREE.BoxGeometry(0.17, 0.055, 0.08), darkRedMat, [side * 0.20, 0.22, 0.25], [0, 0, -side * 0.28]);
      // Golden horns swept back
      addPart(head, new THREE.ConeGeometry(0.085, 0.36, 8), goldMat, [side * 0.22, 0.34, -0.14], [-0.55, 0, -side * 0.28]);
      // Flared nostrils
      addPart(head, new THREE.SphereGeometry(0.055, 8, 8), darkRedMat, [side * 0.13, 0.13, 0.44]);
    });

    // Smoking nostril puffs (animated in animateCritterMesh)
    const smokePuffs = [];
    [-1, 1].forEach((side, idx) => {
      const puff = addPart(head, new THREE.SphereGeometry(0.085, 8, 8), smokeMat, [side * 0.15, 0.22, 0.48], [0, 0, 0], [1, 1, 1], false);
      puff.userData = { side, idx };
      smokePuffs.push(puff);
    });
    bodyGroup.add(head);

    // Small cute bat-like dragon wings
    const wingLeft = new THREE.Group();
    wingLeft.position.set(-0.46, 0.74, -0.22);
    addPart(wingLeft, new THREE.BoxGeometry(0.42, 0.06, 0.28), orangeMat, [-0.20, 0.06, -0.06], [0.2, 0.35, 0.35]);
    addPart(wingLeft, new THREE.ConeGeometry(0.16, 0.34, 5), darkRedMat, [-0.36, 0.16, -0.12], [0.2, 0.2, 1.1]);
    bodyGroup.add(wingLeft);

    const wingRight = new THREE.Group();
    wingRight.position.set(0.46, 0.74, -0.22);
    addPart(wingRight, new THREE.BoxGeometry(0.42, 0.06, 0.28), orangeMat, [0.20, 0.06, -0.06], [0.2, -0.35, -0.35]);
    addPart(wingRight, new THREE.ConeGeometry(0.16, 0.34, 5), darkRedMat, [0.36, 0.16, -0.12], [0.2, -0.2, -1.1]);
    bodyGroup.add(wingRight);

    // Twin shiny brass side lifting handles (双人抬杠 — unmistakably Heavy 2P Co-op!)
    addHeavyLiftingHandles(bodyGroup, 0.76, 0.48, 0xd62828);

    rig.furnaceMat = furnaceMat;
    rig.smokePuffs = smokePuffs;
    rig.smokeMat = smokeMat;
    rig.wingLeft = wingLeft;
    rig.wingRight = wingRight;
    rig.crownY = 1.44;
    rig.barY = 1.94;
  }

  function buildSlime(bodyGroup, rig) {
    // Unique materials so slime dynamically shifts between Frost cyan, Acid lime, and Combo purple-gold!
    const slimeMat = makeToonMat(0x4cc9f0, {
      emissive: 0x0096c7,
      emissiveIntensity: 0.25,
      transparent: true,
      opacity: 0.82,
      unique: true
    });
    const puddleMat = makeToonMat(0x00b4d8, {
      emissive: 0x0077b6,
      emissiveIntensity: 0.18,
      transparent: true,
      opacity: 0.88,
      unique: true
    });
    const coreMat = makeToonMat(0x90e0ef, {
      emissive: 0x4cc9f0,
      emissiveIntensity: 0.55,
      unique: true
    });
    const bubbleMat = makeBasicMat(0xffffff, { transparent: true, opacity: 0.72 });
    const corkMat = makeToonMat(0xc68b59);
    const corkDarkMat = makeToonMat(0x8d5524);
    const ropeMat = makeToonMat(0xf4d58d);
    const glassMat = makeToonMat(0xd8f8ff, { transparent: true, opacity: 0.65 });

    // Soft melted jelly base skirt
    addPart(bodyGroup, new THREE.CylinderGeometry(0.56, 0.64, 0.16, 20), puddleMat, [0, 0.08, 0]);
    // Glossy rounded translucent jelly dome
    addPart(bodyGroup, new THREE.SphereGeometry(0.55, 22, 16), slimeMat, [0, 0.46, 0], [0, 0, 0], [1.06, 0.94, 1.06]);
    // Glowing inner alchemy nucleus
    const innerCore = addPart(bodyGroup, new THREE.OctahedronGeometry(0.21, 1), coreMat, [0, 0.44, -0.02], [0, 0, 0], [1, 1, 1], false);

    // Floating inner bubbles inside the dome
    const bubbles = [];
    const bubbleSpecs = [
      { x: -0.22, y: 0.46, z: 0.12, r: 0.075, sp: 2.2, ph: 0.0 },
      { x: 0.24, y: 0.56, z: -0.08, r: 0.065, sp: 2.7, ph: 1.4 },
      { x: -0.08, y: 0.66, z: -0.18, r: 0.055, sp: 3.1, ph: 2.8 },
      { x: 0.15, y: 0.34, z: 0.20, r: 0.06, sp: 2.5, ph: 4.1 },
      { x: -0.26, y: 0.30, z: -0.14, r: 0.05, sp: 3.4, ph: 5.2 }
    ];
    bubbleSpecs.forEach(b => {
      const m = addPart(bodyGroup, new THREE.SphereGeometry(b.r, 10, 8), bubbleMat, [b.x, b.y, b.z], [0, 0, 0], [1, 1, 1], false);
      m.userData = b;
      bubbles.push(m);
    });

    // Cute expressive face on front of jelly dome
    addEyes(bodyGroup, { x: 0.19, y: 0.50, z: 0.52, r: 0.072, cheekColor: 0xff9bb3, cheekY: 0.40, cheekX: 0.30 });
    // Tiny cute 'o' mouth
    addPart(bodyGroup, new THREE.TorusGeometry(0.055, 0.022, 6, 12), makeToonMat(0x241634), [0, 0.38, 0.55], [0, 0, 0], [1, 1, 1], false);

    // Cute wooden alchemy cork hat + glass flask neck collar!
    const hatGroup = new THREE.Group();
    hatGroup.position.set(0, 0.90, -0.02);
    hatGroup.rotation.set(-0.08, 0, 0.14);
    addPart(hatGroup, new THREE.CylinderGeometry(0.24, 0.22, 0.10, 14), glassMat, [0, 0.02, 0]);
    addPart(hatGroup, new THREE.TorusGeometry(0.23, 0.032, 6, 16), ropeMat, [0, 0.04, 0], [Math.PI / 2, 0, 0]);
    addPart(hatGroup, new THREE.CylinderGeometry(0.23, 0.17, 0.28, 12), corkMat, [0, 0.18, 0]);
    addPart(hatGroup, new THREE.TorusGeometry(0.20, 0.018, 6, 14), corkDarkMat, [0, 0.24, 0], [Math.PI / 2, 0, 0]);
    // Tiny brass potion tag ring on side of cork
    addPart(hatGroup, new THREE.TorusGeometry(0.06, 0.016, 6, 10), makeToonMat(0xffd166), [0.22, 0.16, 0], [0, Math.PI / 2, 0]);
    bodyGroup.add(hatGroup);

    rig.slimeMat = slimeMat;
    rig.puddleMat = puddleMat;
    rig.coreMat = coreMat;
    rig.innerCore = innerCore;
    rig.bubbles = bubbles;
    rig.hatGroup = hatGroup;
    rig.crownY = 1.32;
    rig.barY = 1.78;
  }

  function buildHedgehog(bodyGroup, rig) {
    const creamMat = makeToonMat(0xffe5b4);
    const tanMat = makeToonMat(0xe9c46a);
    const noseMat = makeToonMat(0x241634);
    const blueQuillMat = makeToonMat(0x3a86ff, { emissive: 0x0077b6, emissiveIntensity: 0.28 });
    const yellowQuillMat = makeToonMat(0xffe600, { emissive: 0xffbe0b, emissiveIntensity: 0.35 });
    const copperMat = makeToonMat(0xd47a42);
    const copperDarkMat = makeToonMat(0x9c4a1a);
    const plasmaMat = makeToonMat(0x80ffdb, { emissive: 0x4cc9f0, emissiveIntensity: 0.8, unique: true });

    // Round golden-cream plump body
    addPart(bodyGroup, new THREE.SphereGeometry(0.48, 18, 14), creamMat, [0, 0.44, 0.04], [0, 0, 0], [1.06, 0.92, 1.12]);
    // Cute pointed snout facing +Z
    addPart(bodyGroup, new THREE.ConeGeometry(0.24, 0.36, 12), creamMat, [0, 0.40, 0.56], [Math.PI / 2 + 0.12, 0, 0]);
    addPart(bodyGroup, new THREE.SphereGeometry(0.075, 10, 8), noseMat, [0, 0.40, 0.74]);

    // Expressive cartoon eyes + rosy cheeks + tiny rounded ears
    addEyes(bodyGroup, { x: 0.19, y: 0.52, z: 0.44, r: 0.068, cheekColor: 0xff8fab, cheekY: 0.42, cheekX: 0.28 });
    [-1, 1].forEach(side => {
      addPart(bodyGroup, new THREE.SphereGeometry(0.11, 10, 8), tanMat, [side * 0.30, 0.68, 0.24], [0, 0, 0], [0.9, 1.05, 0.55]);
      // Cute stubby paws
      addPart(bodyGroup, new THREE.SphereGeometry(0.12, 10, 8), tanMat, [side * 0.30, 0.11, 0.26], [0, 0, 0], [1.0, 0.72, 1.25]);
      addPart(bodyGroup, new THREE.SphereGeometry(0.13, 10, 8), tanMat, [side * 0.32, 0.11, -0.22], [0, 0, 0], [1.0, 0.72, 1.25]);
    });

    // Rows of radiating electric-blue & yellow lightning quills!
    const quillGeo = new THREE.ConeGeometry(0.105, 0.46, 6);
    const rows = [
      { y: 0.72, r: 0.44, count: 7, tiltX: -0.55, startAng: -1.15, endAng: 1.15 },
      { y: 0.52, r: 0.48, count: 9, tiltX: -0.95, startAng: -1.45, endAng: 1.45 },
      { y: 0.32, r: 0.46, count: 7, tiltX: -1.25, startAng: -1.25, endAng: 1.25 }
    ];
    let qIdx = 0;
    rows.forEach(row => {
      for (let i = 0; i < row.count; i++) {
        const t = row.count === 1 ? 0.5 : i / (row.count - 1);
        const ang = row.startAng + t * (row.endAng - row.startAng);
        const qx = Math.sin(ang) * row.r;
        const qz = -Math.cos(ang) * row.r - 0.05;
        const mat = qIdx % 2 === 0 ? blueQuillMat : yellowQuillMat;
        const quill = addPart(bodyGroup, quillGeo, mat, [qx, row.y, qz]);
        quill.lookAt(qx * 2.4, row.y + 0.55, qz * 2.4);
        quill.rotateX(Math.PI / 2);
        qIdx++;
      }
    });

    // Cute copper Tesla coil ring mounted on its back!
    const teslaGroup = new THREE.Group();
    teslaGroup.position.set(0, 0.84, -0.14);
    addPart(teslaGroup, new THREE.CylinderGeometry(0.08, 0.12, 0.28, 10), copperDarkMat, [0, 0.12, 0]);
    addPart(teslaGroup, new THREE.TorusGeometry(0.14, 0.032, 8, 16), copperMat, [0, 0.12, 0], [Math.PI / 2, 0, 0]);
    addPart(teslaGroup, new THREE.TorusGeometry(0.17, 0.035, 8, 16), copperMat, [0, 0.22, 0], [Math.PI / 2, 0, 0]);
    const teslaRing = addPart(teslaGroup, new THREE.TorusGeometry(0.24, 0.028, 8, 20), plasmaMat, [0, 0.32, 0], [Math.PI / 2, 0, 0], [1, 1, 1], false);
    const teslaOrb = addPart(teslaGroup, new THREE.OctahedronGeometry(0.12, 1), plasmaMat, [0, 0.34, 0], [0, 0, 0], [1, 1, 1], false);
    bodyGroup.add(teslaGroup);

    rig.teslaRing = teslaRing;
    rig.teslaOrb = teslaOrb;
    rig.plasmaMat = plasmaMat;
    rig.crownY = 1.38;
    rig.barY = 1.84;
  }

  function buildGreedFrog(bodyGroup, rig) {
    const jadeMat = makeToonMat(0x1b998b);
    const jadeLightMat = makeToonMat(0x2ec4b6);
    const jadeDarkMat = makeToonMat(0x11645b);
    const goldMat = makeToonMat(0xffd166, { emissive: 0xd98200, emissiveIntensity: 0.22 });
    const brightGoldMat = makeToonMat(0xffe066, { emissive: 0xffb703, emissiveIntensity: 0.32 });
    const redSilkMat = makeToonMat(0xe63946);
    const bellyMat = makeToonMat(0xfff3b0);
    const throatMat = makeToonMat(0x241634);
    const whiteMat = makeToonMat(0xffffff);
    const pupilMat = makeToonMat(0x1b1026);
    const ammoMat = makeToonMat(0xffd166, { emissive: 0xffb703, emissiveIntensity: 0.45, unique: true });

    // Huge regal jade-and-gold chubby monarch frog body
    addPart(bodyGroup, new THREE.SphereGeometry(0.60, 20, 16), jadeMat, [0, 0.50, -0.02], [0, 0, 0], [1.18, 0.90, 1.08]);
    // Golden silk belly
    addPart(bodyGroup, new THREE.SphereGeometry(0.45, 16, 12), bellyMat, [0, 0.40, 0.26], [0, 0, 0], [1.06, 0.80, 0.64]);

    // Sturdy royal jade haunches & webbed feet
    [-1, 1].forEach(side => {
      addPart(bodyGroup, new THREE.SphereGeometry(0.30, 12, 10), jadeDarkMat, [side * 0.54, 0.28, -0.12], [0, side * 0.3, 0], [0.88, 0.92, 1.18]);
      addPart(bodyGroup, new THREE.CylinderGeometry(0.18, 0.23, 0.10, 8), jadeLightMat, [side * 0.50, 0.05, 0.18], [0, side * 0.35, 0], [1.0, 1.0, 1.35]);
    });

    // Big shiny lucky gold coin medallion on chest!
    const medallion = new THREE.Group();
    medallion.position.set(0, 0.32, 0.58);
    addPart(medallion, new THREE.TorusGeometry(0.20, 0.055, 8, 20), brightGoldMat, [0, 0, 0]);
    addPart(medallion, new THREE.BoxGeometry(0.14, 0.14, 0.06), redSilkMat, [0, 0, -0.01]);
    addPart(medallion, new THREE.CylinderGeometry(0.035, 0.055, 0.18, 6), redSilkMat, [0, -0.24, 0]);
    bodyGroup.add(medallion);

    // Wide royal gold-rimmed cannon mouth
    const mouthGroup = new THREE.Group();
    mouthGroup.position.set(0, 0.60, 0.48);
    addPart(mouthGroup, new THREE.CylinderGeometry(0.30, 0.34, 0.26, 16), jadeLightMat, [0, 0, 0.04], [Math.PI / 2, 0, 0]);
    addPart(mouthGroup, new THREE.TorusGeometry(0.30, 0.065, 8, 20), goldMat, [0, 0, 0.16]);
    addPart(mouthGroup, new THREE.CylinderGeometry(0.22, 0.20, 0.18, 14), throatMat, [0, 0, 0.09], [Math.PI / 2, 0, 0], [1, 1, 1], false);
    const loadedAmmoMesh = addPart(mouthGroup, new THREE.SphereGeometry(0.18, 12, 10), ammoMat, [0, 0.0, 0.17], [0, 0, 0], [1, 1, 1], false);
    bodyGroup.add(mouthGroup);

    // Bulging golden coin pouch cheeks!
    const cheekLeft = new THREE.Group();
    cheekLeft.position.set(-0.56, 0.54, 0.24);
    addPart(cheekLeft, new THREE.SphereGeometry(0.26, 12, 10), goldMat, [0, 0, 0], [0, 0, 0], [1.05, 0.92, 0.96]);
    addPart(cheekLeft, new THREE.CylinderGeometry(0.11, 0.11, 0.04, 12), brightGoldMat, [-0.14, 0.14, 0.10], [0.4, 0.2, 0.6]);
    addPart(cheekLeft, new THREE.CylinderGeometry(0.09, 0.09, 0.04, 12), brightGoldMat, [-0.08, -0.10, 0.18], [0.9, 0.1, 0.3]);
    bodyGroup.add(cheekLeft);

    const cheekRight = new THREE.Group();
    cheekRight.position.set(0.56, 0.54, 0.24);
    addPart(cheekRight, new THREE.SphereGeometry(0.26, 12, 10), goldMat, [0, 0, 0], [0, 0, 0], [1.05, 0.92, 0.96]);
    addPart(cheekRight, new THREE.CylinderGeometry(0.11, 0.11, 0.04, 12), brightGoldMat, [0.14, 0.14, 0.10], [0.4, -0.2, -0.6]);
    addPart(cheekRight, new THREE.CylinderGeometry(0.09, 0.09, 0.04, 12), brightGoldMat, [0.08, -0.10, 0.18], [0.9, -0.1, -0.3]);
    bodyGroup.add(cheekRight);

    // Big greedy starry cartoon eyes on top
    [-1, 1].forEach(side => {
      const eyePod = new THREE.Group();
      eyePod.position.set(side * 0.32, 0.98, 0.18);
      addPart(eyePod, new THREE.SphereGeometry(0.22, 14, 12), jadeMat, [0, 0, 0]);
      addPart(eyePod, new THREE.SphereGeometry(0.165, 12, 10), whiteMat, [0, 0.02, 0.09], [0, 0, 0], [1, 1.05, 0.72], false);
      addPart(eyePod, new THREE.SphereGeometry(0.095, 10, 8), pupilMat, [0, 0.03, 0.18], [0, 0, 0], [0.95, 1.1, 0.65], false);
      // Golden glint in eyes!
      addPart(eyePod, new THREE.OctahedronGeometry(0.045, 0), brightGoldMat, [0.04, 0.08, 0.23], [0, 0, 0], [1, 1, 1], false);
      bodyGroup.add(eyePod);
    });

    // Tiny built-in merchant gold crown between eyes
    const merchantHat = new THREE.Group();
    merchantHat.position.set(0, 1.00, 0.02);
    addPart(merchantHat, new THREE.CylinderGeometry(0.18, 0.15, 0.12, 8), goldMat, [0, 0.06, 0]);
    addPart(merchantHat, new THREE.SphereGeometry(0.14, 10, 8), redSilkMat, [0, 0.12, 0], [0, 0, 0], [1.0, 0.65, 1.0]);
    addPart(merchantHat, new THREE.OctahedronGeometry(0.065, 0), jadeLightMat, [0, 0.07, 0.16]);
    bodyGroup.add(merchantHat);

    // Twin shiny brass lifting handles (双人抬杠 — Heavy 2P Co-op!)
    addHeavyLiftingHandles(bodyGroup, 0.82, 0.48, 0x1b998b);

    rig.cheekLeft = cheekLeft;
    rig.cheekRight = cheekRight;
    rig.loadedAmmoMesh = loadedAmmoMesh;
    rig.loadedAmmoMat = ammoMat;
    rig.crownY = 1.38;
    rig.barY = 1.92;
  }

  function buildTurtle(bodyGroup, rig) {
    const stoneMain = makeToonMat(0x8d99ae);
    const stoneDark = makeToonMat(0x5c6478);
    const stoneRim = makeToonMat(0xd5d9e2);
    const mossMat = makeToonMat(0x56b847);
    const mossLight = makeToonMat(0x80ed99);
    const skinMat = makeToonMat(0x74c69d);
    const skinDark = makeToonMat(0x52b788);
    const bellGoldMat = makeToonMat(0xffd166, { emissive: 0xd98200, emissiveIntensity: 0.25 });
    const redMat = makeToonMat(0xe63946);
    const sleepBubbleMat = makeToonMat(0xd8f8ff, { transparent: true, opacity: 0.68 });

    // Big chunky stone-hex dome shell!
    addPart(bodyGroup, new THREE.CylinderGeometry(0.64, 0.70, 0.18, 8), stoneRim, [0, 0.22, 0]);
    addPart(bodyGroup, new THREE.DodecahedronGeometry(0.62, 0), stoneMain, [0, 0.50, -0.02], [0.2, 0.35, 0], [1.06, 0.74, 1.12]);

    // Raised hexagonal stone armor plates on shell
    const plateGeo = new THREE.CylinderGeometry(0.20, 0.23, 0.10, 6);
    addPart(bodyGroup, plateGeo, stoneDark, [0, 0.88, -0.02]);
    for (let i = 0; i < 6; i++) {
      const a = (i / 6) * Math.PI * 2 + 0.3;
      addPart(bodyGroup, new THREE.CylinderGeometry(0.15, 0.18, 0.08, 6), stoneDark, [Math.cos(a) * 0.42, 0.60, Math.sin(a) * 0.42 - 0.02], [Math.sin(a) * 0.65, 0, -Math.cos(a) * 0.65]);
    }

    // Lush mossy patches & tiny cute flower on shell
    addPart(bodyGroup, new THREE.SphereGeometry(0.20, 10, 8), mossMat, [-0.34, 0.74, 0.14], [0, 0, 0], [1.2, 0.45, 0.9]);
    addPart(bodyGroup, new THREE.SphereGeometry(0.18, 10, 8), mossLight, [0.30, 0.72, -0.22], [0, 0, 0], [1.1, 0.42, 1.0]);
    addPart(bodyGroup, new THREE.SphereGeometry(0.065, 8, 8), makeToonMat(0xff9bb3), [-0.38, 0.84, 0.16]);

    // Four sturdy stubby stone-sage legs + little tail
    const legPos = [[-0.46, 0.12, 0.38], [0.46, 0.12, 0.38], [-0.46, 0.12, -0.38], [0.46, 0.12, -0.38]];
    legPos.forEach(p => {
      addPart(bodyGroup, new THREE.CylinderGeometry(0.14, 0.17, 0.24, 10), skinDark, p);
    });
    addPart(bodyGroup, new THREE.ConeGeometry(0.09, 0.24, 7), skinMat, [0, 0.22, -0.74], [-Math.PI / 2 + 0.2, 0, 0]);

    // Round cute sleepy head peeking out (+Z)
    const head = new THREE.Group();
    head.position.set(0, 0.34, 0.66);
    addPart(head, new THREE.SphereGeometry(0.26, 14, 12), skinMat, [0, 0, 0], [0, 0, 0], [1.04, 0.90, 1.08]);
    addEyes(head, { x: 0.14, y: 0.05, z: 0.20, r: 0.052, cheekColor: 0xffa6c1, cheekY: -0.04, cheekX: 0.20 });
    // Half-closed sleepy eyelids!
    [-1, 1].forEach(side => {
      addPart(head, new THREE.BoxGeometry(0.13, 0.055, 0.08), skinDark, [side * 0.14, 0.085, 0.22], [0, 0, side * 0.12]);
    });
    // Cute bobbing translucent sleep bubble near nose
    const sleepBubble = addPart(head, new THREE.SphereGeometry(0.11, 10, 8), sleepBubbleMat, [0.16, 0.02, 0.30], [0, 0, 0], [1, 1, 1], false);
    bodyGroup.add(head);

    // Tiny golden alarm bell mounted on top of shell!
    const alarmBell = new THREE.Group();
    alarmBell.position.set(0, 0.96, -0.02);
    addPart(alarmBell, new THREE.CylinderGeometry(0.05, 0.07, 0.10, 8), stoneDark, [0, 0.04, 0]);
    // Main bell body
    addPart(alarmBell, new THREE.SphereGeometry(0.17, 14, 10, 0, Math.PI * 2, 0, Math.PI * 0.65), bellGoldMat, [0, 0.14, 0]);
    addPart(alarmBell, new THREE.TorusGeometry(0.17, 0.028, 6, 16), bellGoldMat, [0, 0.13, 0], [Math.PI / 2, 0, 0]);
    // Twin wind-up mini ear bells & red top button
    addPart(alarmBell, new THREE.SphereGeometry(0.075, 10, 8), bellGoldMat, [-0.16, 0.28, 0]);
    addPart(alarmBell, new THREE.SphereGeometry(0.075, 10, 8), bellGoldMat, [0.16, 0.28, 0]);
    addPart(alarmBell, new THREE.CylinderGeometry(0.045, 0.045, 0.08, 8), redMat, [0, 0.33, 0]);
    bodyGroup.add(alarmBell);

    rig.head = head;
    rig.sleepBubble = sleepBubble;
    rig.alarmBell = alarmBell;
    rig.crownY = 1.40;
    rig.barY = 1.84;
  }

  /* ==========================================================================
   * Main Factory: createCritterMesh(kind)
   * ========================================================================== */

  function createCritterMesh(kind) {
    const def = CATALOG[kind] || CATALOG.frog;
    const root = new THREE.Group();

    // Soft grounded shadow + subtle heavy brass footprint marker
    const shadow = makeShadowBlob(def.heavy ? 0.88 : 0.68, 0.30);
    root.add(shadow);

    if (def.heavy) {
      const heavyRing = makeRing(0.76, 0.86, 0xffd166, 0.42);
      heavyRing.position.y = 0.045;
      root.add(heavyRing);
    }

    const bodyGroup = new THREE.Group();
    root.add(bodyGroup);

    const rig = {
      kind: def.kind,
      heavy: def.heavy,
      bodyGroup,
      crownAnchor: new THREE.Group(),
      crownLv2: makeCrown3D(2),
      crownLv3: makeCrown3D(3),
      fireGroup: makeFireGroup(def.heavy ? 1.18 : 1.0),
      iceCube: makeIceCube(def.heavy ? 1.54 : 1.28),
      comboAura: makeComboAura(def.heavy ? 0.98 : 0.80),
      aimRing: makeAimRing(def.heavy ? 1.12 : 0.94),
      bar: make3DBar(def.heavy ? 1.32 : 1.15, 0.14, 0x80ed99),
      tag: makeBillboardTag("", "#fff8eb", "#9d221c"),
      crownY: 1.30,
      barY: 1.80
    };

    // Sculpt the requested critter inside bodyGroup
    if (kind === "dragon") buildDragon(bodyGroup, rig);
    else if (kind === "slime") buildSlime(bodyGroup, rig);
    else if (kind === "hedgehog") buildHedgehog(bodyGroup, rig);
    else if (kind === "greedfrog") buildGreedFrog(bodyGroup, rig);
    else if (kind === "turtle") buildTurtle(bodyGroup, rig);
    else buildFrog(bodyGroup, rig);

    // Mount dynamic Lv.2 / Lv.3 3D crowns inside crownAnchor on bodyGroup
    rig.crownAnchor.position.set(0, rig.crownY, 0);
    rig.crownLv2.visible = false;
    rig.crownLv3.visible = false;
    rig.crownAnchor.add(rig.crownLv2);
    rig.crownAnchor.add(rig.crownLv3);
    bodyGroup.add(rig.crownAnchor);

    // Mount status FX & overlays on root (independent of aim yaw)
    root.add(rig.aimRing);
    root.add(rig.comboAura);
    root.add(rig.fireGroup);
    root.add(rig.iceCube);

    // Floating 3D ammo/HP bar angled cleanly toward the 2.5D camera
    rig.bar.position.set(0, rig.barY, 0);
    rig.bar.rotation.x = -0.52;
    root.add(rig.bar);

    // Floating crisp status billboard tag directly above the bar
    rig.tag.position.set(0, rig.barY + 0.54, 0);
    rig.tag.visible = false;
    root.add(rig.tag);

    root.userData.rig = rig;
    return root;
  }

  /* ==========================================================================
   * Per-Frame Animation & Visual State Sync
   * ========================================================================== */

  function animateCritterMesh(mesh, critter, dt, time, upgradeHintCost = 0) {
    if (!mesh || !mesh.userData || !mesh.userData.rig || !critter) return;
    const rig = mesh.userData.rig;
    const def = CATALOG[critter.kind] || CATALOG[rig.kind] || CATALOG.frog;
    const body = rig.bodyGroup;

    const level = Math.max(1, Math.min(3, critter.level || 1));
    const lvlIdx = level - 1;
    const baseScale = level === 3 ? 1.2 : level === 2 ? 1.1 : 1.0;

    const frozen = (critter.frozenTimer || 0) > 0;
    const onFire = !!critter.onFire;
    const comboPowered = !!critter.comboPowered;
    const overheated = !!critter.overheated;
    const aimActive = !!(
      critter.aimCharged ||
      critter.aiming ||
      critter.coopAiming ||
      critter.aimBy ||
      critter.aimPlayerId ||
      (critter.overdriveTimer || 0) > 0
    );
    const loaded = isCritterLoaded(critter);
    const recoil = Math.max(0, Math.min(1.2, critter.recoil || 0));
    const phase = critter.animPhase !== undefined ? critter.animPhase : ((critter.id || 0) * 1.73);

    // 1. Level 3D Crown visibility & playful hover
    rig.crownLv2.visible = level === 2;
    rig.crownLv3.visible = level === 3;
    if (level >= 2) {
      rig.crownAnchor.rotation.y = time * 1.8 + phase;
      rig.crownAnchor.position.y = rig.crownY + Math.sin(time * 3.5 + phase) * 0.04;
    }

    // 2. Aim Yaw + Squash-and-Stretch Breathing + Firing Recoil + Overheat Wobble
    const yaw = typeof critter.aimYaw === "number" ? critter.aimYaw : body.rotation.y;
    if (!frozen) {
      body.rotation.y = yaw;
    }

    let sx = baseScale;
    let sy = baseScale;
    let sz = baseScale;
    let posX = 0;
    let posY = 0;
    let posZ = 0;
    let rotX = 0;
    let rotZ = 0;

    if (!frozen) {
      const isSlime = critter.kind === "slime";
      const breathSpeed = aimActive ? 7.5 : (isSlime ? 4.4 : 3.2);
      const breathAmp = isSlime ? 0.075 : (critter.kind === "turtle" ? 0.025 : 0.045);
      const breath = Math.sin(time * breathSpeed + phase) * breathAmp;

      // Volume-preserving squash & stretch + firing recoil punch!
      sx = baseScale * (1 + breath * 0.7 + recoil * 0.22);
      sy = baseScale * (1 - breath + recoil * -0.24);
      sz = baseScale * (1 + breath * 0.7 - recoil * 0.16);

      // Recoil kickback opposite to aim direction (+Z local)
      const kick = recoil * 0.22;
      posX = -Math.sin(yaw) * kick;
      posZ = -Math.cos(yaw) * kick;
      posY = Math.max(0, -breath * 0.18) + (aimActive ? Math.abs(Math.sin(time * 8)) * 0.05 : 0);

      // Dragon overheat / fire wobble
      if (critter.kind === "dragon" && (overheated || onFire || (critter.heat || 0) > 0.7)) {
        const intensity = overheated || onFire ? 1.0 : Math.min(1, ((critter.heat || 0) - 0.7) / 0.3);
        rotZ = Math.sin(time * 36) * 0.09 * intensity;
        rotX = Math.cos(time * 29) * 0.06 * intensity;
      } else if (critter.carried) {
        rotZ = Math.sin(time * 8 + phase) * 0.08;
      }
    }

    body.scale.set(sx, sy, sz);
    body.position.set(posX, posY, posZ);
    body.rotation.x = rotX;
    body.rotation.z = rotZ;

    // 3. Critter-Specific Secondary Animations
    if (critter.kind === "frog" || critter.kind === "greedfrog") {
      const cheekPuff = 1 + (loaded ? 0.10 : -0.06) + recoil * 0.35 + Math.sin(time * 4.5 + phase) * 0.05;
      if (rig.cheekLeft) rig.cheekLeft.scale.setScalar(cheekPuff);
      if (rig.cheekRight) rig.cheekRight.scale.setScalar(cheekPuff);
      if (rig.sprout) rig.sprout.rotation.z = Math.sin(time * 3.8 + phase) * 0.14;
      if (rig.loadedAmmoMesh && rig.loadedAmmoMat) {
        const showGold = critter.kind === "greedfrog" && !loaded && !!critter.goldReady;
        rig.loadedAmmoMesh.visible = loaded || showGold;
        if (comboPowered) {
          const hue = (time * 0.6) % 1;
          rig.loadedAmmoMat.color.setHSL(hue, 0.9, 0.62);
          rig.loadedAmmoMat.emissive.setHSL(hue, 0.9, 0.45);
          rig.loadedAmmoMat.emissiveIntensity = 0.85;
        } else if (critter.kind === "greedfrog") {
          rig.loadedAmmoMat.color.setHex(showGold ? 0xffd166 : 0x7b4ce2);
          rig.loadedAmmoMat.emissive.setHex(showGold ? 0xffb703 : 0x5a189a);
          rig.loadedAmmoMat.emissiveIntensity = showGold ? 0.65 : 0.35;
        } else {
          rig.loadedAmmoMat.color.setHex(0x7b4ce2);
          rig.loadedAmmoMat.emissive.setHex(0x5a189a);
          rig.loadedAmmoMat.emissiveIntensity = 0.35;
        }
      }
    } else if (critter.kind === "dragon") {
      const heat = Math.max(0, Math.min(1, critter.heat || 0));
      const flapSpeed = (overheated || aimActive || recoil > 0.1) ? 16 : 5.5;
      const flap = frozen ? 0 : Math.sin(time * flapSpeed + phase) * 0.32;
      if (rig.wingLeft) rig.wingLeft.rotation.z = 0.25 + flap;
      if (rig.wingRight) rig.wingRight.rotation.z = -0.25 - flap;

      if (rig.furnaceMat) {
        if (comboPowered) {
          const blend = 0.5 + 0.5 * Math.sin(time * 6);
          rig.furnaceMat.color.setHex(blend > 0.5 ? 0x4cc9f0 : 0xffd166);
          rig.furnaceMat.emissive.setHex(blend > 0.5 ? 0x00b4d8 : 0xff9f1c);
          rig.furnaceMat.emissiveIntensity = 0.95;
        } else if (overheated || onFire) {
          rig.furnaceMat.color.setHex(0xff3b1f);
          rig.furnaceMat.emissive.setHex(0xff0000);
          rig.furnaceMat.emissiveIntensity = 0.9 + Math.sin(time * 22) * 0.25;
        } else if (critter.ammoType === "fried" || critter.fried) {
          rig.furnaceMat.color.setHex(0xffbe0b);
          rig.furnaceMat.emissive.setHex(0xff5400);
          rig.furnaceMat.emissiveIntensity = 0.72 + heat * 0.35;
        } else {
          rig.furnaceMat.color.setHex(loaded ? 0xffb703 : 0xb08968);
          rig.furnaceMat.emissive.setHex(loaded ? 0xff5400 : 0x442211);
          rig.furnaceMat.emissiveIntensity = loaded ? (0.4 + heat * 0.45) : 0.12;
        }
      }

      if (rig.smokePuffs && !frozen) {
        rig.smokePuffs.forEach(p => {
          const cyc = (time * (loaded ? 1.8 : 0.9) + p.userData.idx * 0.5) % 1;
          p.position.y = 0.20 + cyc * 0.32;
          p.position.z = 0.46 + cyc * 0.14;
          const sc = (0.45 + cyc * 0.9) * (1 - cyc * 0.65);
          p.scale.setScalar(Math.max(0.05, sc));
        });
      }
    } else if (critter.kind === "slime") {
      // Dynamic elemental tint: Frost cyan, Acid lime, Combo purple-gold, or empty dim aqua
      const elem = critter.element || critter.mode || critter.ammoType || "";
      if (rig.slimeMat && rig.puddleMat && rig.coreMat) {
        if (comboPowered || elem === "combo") {
          const pulse = 0.5 + 0.5 * Math.sin(time * 5.0);
          rig.slimeMat.color.setHex(pulse > 0.5 ? 0xb5179e : 0x9d4edd);
          rig.slimeMat.emissive.setHex(pulse > 0.5 ? 0xffbe0b : 0x7209b7);
          rig.slimeMat.emissiveIntensity = 0.55;
          rig.puddleMat.color.setHex(0xffd166);
          rig.coreMat.color.setHex(0xffd166);
          rig.coreMat.emissive.setHex(0xff9f1c);
        } else if (loaded && (elem === "acid" || elem === "chili" || elem === "fire")) {
          rig.slimeMat.color.setHex(0x9ef01a);
          rig.slimeMat.emissive.setHex(0x70e000);
          rig.slimeMat.emissiveIntensity = 0.36;
          rig.puddleMat.color.setHex(0x38b000);
          rig.coreMat.color.setHex(0xd9ed92);
          rig.coreMat.emissive.setHex(0x70e000);
        } else if (loaded && (elem === "frost" || elem === "ice")) {
          rig.slimeMat.color.setHex(0x4cc9f0);
          rig.slimeMat.emissive.setHex(0x00b4d8);
          rig.slimeMat.emissiveIntensity = 0.36;
          rig.puddleMat.color.setHex(0x0096c7);
          rig.coreMat.color.setHex(0xcaf0f8);
          rig.coreMat.emissive.setHex(0x4cc9f0);
        } else {
          rig.slimeMat.color.setHex(0x8ecae6);
          rig.slimeMat.emissive.setHex(0x219ebc);
          rig.slimeMat.emissiveIntensity = 0.12;
          rig.puddleMat.color.setHex(0x5fa8d3);
          rig.coreMat.color.setHex(0xd8f3dc);
          rig.coreMat.emissive.setHex(0x48cae4);
        }
      }
      if (rig.innerCore && !frozen) {
        rig.innerCore.rotation.y = time * 2.2;
        rig.innerCore.rotation.x = time * 1.4;
      }
      if (rig.bubbles && !frozen) {
        rig.bubbles.forEach(b => {
          const d = b.userData;
          b.position.y = d.y + Math.sin(time * d.sp + d.ph) * 0.08;
        });
      }
      if (rig.hatGroup && !frozen) {
        rig.hatGroup.rotation.z = 0.14 + Math.sin(time * 4.4 + phase) * 0.08;
      }
    } else if (critter.kind === "hedgehog") {
      const spinSpeed = comboPowered ? 11 : (loaded ? 5.5 : 1.0);
      if (rig.teslaRing && !frozen) {
        rig.teslaRing.rotation.z = time * spinSpeed;
        rig.teslaRing.rotation.x = Math.PI / 2 + Math.sin(time * 4 + phase) * 0.22;
      }
      if (rig.teslaOrb && rig.plasmaMat) {
        const pulse = loaded ? (1.0 + Math.sin(time * 12) * 0.22 + recoil * 0.45) : 0.72;
        rig.teslaOrb.scale.setScalar(pulse);
        rig.plasmaMat.color.setHex(comboPowered ? 0xffd166 : (loaded ? 0x80ffdb : 0x5c6478));
        rig.plasmaMat.emissive.setHex(comboPowered ? 0xffbe0b : (loaded ? 0x4cc9f0 : 0x22223b));
        rig.plasmaMat.emissiveIntensity = comboPowered ? 1.0 : (loaded ? 0.8 : 0.15);
      }
    } else if (critter.kind === "turtle") {
      const maxHp = critter.maxHp || def.maxHp[lvlIdx] || 130;
      const hpRatio = Math.max(0, Math.min(1, (critter.hp !== undefined ? critter.hp : maxHp) / maxHp));
      const alerted = recoil > 0.04 || hpRatio < 0.65;
      if (rig.sleepBubble) {
        rig.sleepBubble.visible = !alerted && !frozen;
        if (rig.sleepBubble.visible) {
          const bScale = 0.75 + Math.sin(time * 2.2 + phase) * 0.35;
          rig.sleepBubble.scale.setScalar(bScale);
        }
      }
      if (rig.alarmBell && !frozen) {
        rig.alarmBell.rotation.z = alerted ? Math.sin(time * 34) * 0.32 : 0;
      }
    }

    // 4. Status Overlays (Fire, Ice, Combo Aura, Aim Ring)
    rig.fireGroup.visible = onFire;
    if (onFire && rig.fireGroup.userData.flames) {
      rig.fireGroup.userData.flames.forEach(f => {
        const u = f.userData;
        const flick = 0.8 + Math.sin(time * u.speed + u.ph) * 0.32;
        f.scale.set(0.88 + flick * 0.18, flick * 1.15, 0.88 + flick * 0.18);
        f.position.y = u.baseY + (flick - 0.8) * 0.12;
        f.rotation.y = time * 3.5 + u.ph;
      });
    }

    rig.iceCube.visible = frozen;
    if (frozen) {
      const pulse = 1 + Math.sin(time * 5) * 0.02;
      rig.iceCube.scale.setScalar(baseScale * pulse);
    }

    rig.comboAura.visible = comboPowered;
    if (comboPowered) {
      const u = rig.comboAura.userData;
      u.tiltRing1.rotation.z = time * 2.4;
      u.tiltRing2.rotation.z = -time * 2.9;
      u.floorRing.rotation.z = time * 1.6;
      u.stars.forEach((st, i) => {
        const a = st.userData.angle + time * 2.5;
        const r = st.userData.radius * baseScale;
        st.position.set(Math.cos(a) * r, 0.64 + Math.sin(time * 5 + i * 1.5) * 0.18, Math.sin(a) * r);
        st.rotation.y = time * 4;
      });
    }

    rig.aimRing.visible = aimActive;
    if (aimActive) {
      const u = rig.aimRing.userData;
      const pulse = 1.0 + Math.sin(time * 8.5) * 0.08;
      rig.aimRing.scale.set(pulse, 1, pulse);
      u.pipGroup.rotation.y = time * 3.6;
    }

    // 5. Crisp 3D Ammo / HP Bar
    rig.bar.position.y = rig.barY * (0.94 + (baseScale - 1) * 0.7);
    rig.tag.position.y = rig.bar.position.y + 0.54;

    if (critter.kind === "turtle") {
      const maxHp = critter.maxHp || def.maxHp[lvlIdx] || 130;
      const hp = critter.hp !== undefined ? critter.hp : maxHp;
      const ratio = hp / Math.max(1, maxHp);
      const col = ratio > 0.5 ? 0x80ed99 : (ratio > 0.25 ? 0xffd166 : 0xff4d6d);
      rig.bar.visible = true;
      rig.bar.userData.setRatio(ratio, col);
    } else if (critter.kind === "dragon") {
      const maxC = critter.maxCharges || def.friedCharges[lvlIdx] || 10;
      const curC = critter.charges || 0;
      if (overheated) {
        rig.bar.userData.setRatio(Math.max(0.08, critter.heat || 1), 0xff3b1f);
      } else if (curC > 0) {
        const col = comboPowered ? 0xffd166 : ((critter.ammoType === "fried" || critter.fried) ? 0xff6b35 : 0xff9f1c);
        rig.bar.userData.setRatio(curC / Math.max(1, maxC), col);
      } else {
        rig.bar.userData.setRatio(0.001, 0x554466);
      }
      rig.bar.visible = true;
    } else {
      const maxA = critter.maxAmmo || (def.maxAmmo ? def.maxAmmo[lvlIdx] : 16) || 16;
      const curA = critter.ammo || 0;
      let col = 0x80ed99;
      if (comboPowered) col = 0xffd166;
      else if (critter.kind === "slime") {
        const elem = critter.element || critter.mode || critter.ammoType || "";
        col = (elem === "acid" || elem === "chili" || elem === "fire") ? 0x9ef01a : 0x4cc9f0;
      } else if (critter.kind === "hedgehog") col = 0xffe600;
      else if (critter.kind === "greedfrog") col = curA > 0 ? 0x9d4edd : 0xffd166;
      else if (critter.kind === "frog") col = 0x80ed99;

      if (curA > 0) {
        rig.bar.userData.setRatio(curA / Math.max(1, maxA), col);
      } else if (critter.kind === "greedfrog" && critter.goldReady) {
        rig.bar.userData.setRatio(1.0, 0xffd166);
      } else {
        rig.bar.userData.setRatio(0.001, 0x554466);
      }
      rig.bar.visible = true;
    }

    // 6. Binary & Co-op Status Billboard Tag
    let tagText = "";
    let tagBg = "#fff8eb";
    let tagFg = "#9d221c";

    if (onFire) {
      tagText = "🔥 浇冰水!";
      tagBg = "#ffe3e3";
      tagFg = "#c1121f";
    } else if (frozen) {
      tagText = "❄️ 砸冰(E/J)";
      tagBg = "#dff7ff";
      tagFg = "#0077b6";
    } else if (critter.kind === "dragon" && overheated) {
      tagText = "🔥 浇冰水!";
      tagBg = "#ffe8d6";
      tagFg = "#d00000";
    } else if (aimActive) {
      tagText = "🔥超载合体!";
      tagBg = "#fff3b0";
      tagFg = "#d90429";
    } else if (critter.liftWait || critter.waitingPartner || critter.liftingCount === 1 || critter.heavyHint) {
      tagText = "🤝 双人合抬";
      tagBg = "#fff3d6";
      tagFg = "#8f4f00";
    } else if (upgradeHintCost > 0) {
      tagText = `⬆ 升级 ${upgradeHintCost}G (E/J)`;
      tagBg = "#e6ffed";
      tagFg = "#1b7a3d";
    } else if (comboPowered && (loaded || critter.kind === "turtle")) {
      const comboLabels = {
        frog: "🌈 彩虹破甲!",
        dragon: "🌟 冰火破盾!",
        slime: "✨ 冰酸双绝!",
        hedgehog: "⚡ 超导雷暴!",
        greedfrog: "💥 黄金核弹!",
        turtle: "🛡️ 龟盾共振!"
      };
      tagText = comboLabels[critter.kind] || "🌟 连携共振!";
      tagBg = "#fff5cc";
      tagFg = "#7209b7";
    } else if (critter.kind === "turtle") {
      const maxHp = critter.maxHp || def.maxHp[lvlIdx] || 130;
      const hp = critter.hp !== undefined ? critter.hp : maxHp;
      if (hp < maxHp * 0.4) {
        tagText = "🔔 龟壳告急!";
        tagBg = "#ffe3e3";
        tagFg = "#c1121f";
      }
    } else if (!loaded) {
      if (critter.kind === "greedfrog" && critter.goldReady) {
        tagText = "💰 20G黄金炮!";
        tagBg = "#fff8d6";
        tagFg = "#9e6200";
      } else {
        tagText = "待装弹!";
        tagBg = "#fff8eb";
        tagFg = "#9d221c";
      }
    }

    rig.tag.userData.redraw(tagText, tagBg, tagFg);
  }

  return {
    MAX_DECK,
    ALL_KINDS,
    CATALOG,
    isCritterLoaded,
    createCritterMesh,
    animateCritterMesh
  };
})();
