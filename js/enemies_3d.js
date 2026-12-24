/* ============================================================================
 * OverRushed v1.0 — 3D Invader & Co-op Boss Models & Animations
 * Classic <script> module exporting window.OverRushedEnemies3D
 * Depends on THREE and window.OverRushed3D (toon_utils.js)
 * ============================================================================ */

window.OverRushedEnemies3D = (() => {
  "use strict";

  const ENEMY_SPECS = {
    grunt: {
      id: "grunt",
      name: "哥布林步兵",
      hp: 64,
      speed: 1.8,
      armor: 0,
      r: 0.55,
      dmgBase: 1,
      ultGain: 9,
      gold: 12
    },
    knight: {
      id: "knight",
      name: "铁罐重甲骑士",
      hp: 185,
      speed: 1.15,
      armor: 0.74,
      r: 0.68,
      dmgBase: 2,
      ultGain: 16,
      gold: 24
    },
    arson: {
      id: "arson",
      name: "火把纵火兵",
      hp: 80,
      speed: 1.65,
      armor: 0,
      r: 0.56,
      dmgBase: 1,
      ultGain: 12,
      gold: 16
    },
    poacher: {
      id: "poacher",
      name: "麻袋偷猎贼",
      hp: 78,
      speed: 2.2,
      armor: 0,
      r: 0.56,
      dmgBase: 1,
      ultGain: 14,
      gold: 20
    },
    balloon: {
      id: "balloon",
      name: "气球空降猎人",
      hp: 88,
      speed: 1.5,
      armor: 0,
      r: 0.62,
      dmgBase: 1,
      ultGain: 13,
      gold: 18,
      flying: true
    },
    boar: {
      id: "boar",
      name: "野猪冲锋手",
      hp: 105,
      speed: 2.75,
      armor: 0.22,
      r: 0.62,
      dmgBase: 1,
      ultGain: 14,
      gold: 20
    },
    boss: {
      id: "boss",
      name: "🦀 皇家断桥巨蟹",
      hp: 920,
      speed: 0.75,
      armor: 0.42,
      r: 1.15,
      dmgBase: 5,
      ultGain: 30,
      gold: 130,
      isBoss: true,
      coopShieldMax: 260
    },
    boss_frost: {
      id: "boss_frost",
      name: "❄️ 寒霜酒桶领主",
      hp: 1320,
      speed: 0.70,
      armor: 0.32,
      r: 1.22,
      dmgBase: 5,
      ultGain: 35,
      gold: 170,
      isBoss: true,
      coopShieldMax: 320
    },
    boss_paladin: {
      id: "boss_paladin",
      name: "⚔️ 黄金屠龙圣骑士",
      hp: 1850,
      speed: 0.66,
      armor: 0.42,
      r: 1.30,
      dmgBase: 6,
      ultGain: 40,
      gold: 240,
      isBoss: true,
      coopShieldMax: 380
    }
  };

  function getHelpers() {
    const H = window.OverRushed3D;
    if (!H) {
      throw new Error("OverRushedEnemies3D requires window.OverRushed3D (toon_utils.js) to be loaded first.");
    }
    return H;
  }

  // Crisp wide billboard tag for long Boss Co-op Shield callouts (same API as makeBillboardTag)
  function makeBossShieldTag(text, bgHex = "#1e1b4b", textHex = "#ffe66d", borderHex = "#4cc9f0") {
    const canvas = document.createElement("canvas");
    canvas.width = 448;
    canvas.height = 72;
    const ctx = canvas.getContext("2d");
    const tex = new THREE.CanvasTexture(canvas);
    tex.minFilter = THREE.LinearFilter;
    const mat = new THREE.SpriteMaterial({ map: tex, transparent: true, depthTest: false });
    const sprite = new THREE.Sprite(mat);
    sprite.scale.set(3.8, 0.62, 1);

    function redraw(newText, newBg = bgHex, newFg = textHex) {
      if (sprite.userData._last === `${newText}|${newBg}|${newFg}`) return;
      sprite.userData._last = `${newText}|${newBg}|${newFg}`;
      ctx.clearRect(0, 0, canvas.width, canvas.height);
      if (!newText) {
        sprite.visible = false;
        tex.needsUpdate = true;
        return;
      }
      sprite.visible = true;
      ctx.font = "900 24px 'Microsoft YaHei', sans-serif";
      const w = Math.min(432, Math.max(180, ctx.measureText(newText).width + 38));
      const x = (canvas.width - w) / 2;
      ctx.fillStyle = newBg;
      ctx.strokeStyle = borderHex;
      ctx.lineWidth = 6;
      ctx.beginPath();
      if (typeof ctx.roundRect === "function") {
        ctx.roundRect(x, 10, w, 52, 20);
      } else {
        ctx.rect(x, 10, w, 52);
      }
      ctx.fill();
      ctx.stroke();
      ctx.fillStyle = newFg;
      ctx.textAlign = "center";
      ctx.textBaseline = "middle";
      ctx.fillText(newText, canvas.width / 2, 37);
      tex.needsUpdate = true;
    }

    sprite.userData.redraw = redraw;
    redraw(text, bgHex, textHex);
    return sprite;
  }

  // 3 orbiting golden stars shown when enemy.stunTimer > 0
  function makeStunGroup(H, radius = 0.42) {
    const g = new THREE.Group();
    const starMat = H.makeToonMat(0xffd166, { emissive: 0xffb703, emissiveIntensity: 0.65 });
    const starGeo = new THREE.OctahedronGeometry(0.11, 0);
    const stars = [];
    for (let i = 0; i < 3; i++) {
      const a = (i / 3) * Math.PI * 2;
      const star = H.addPart(
        g,
        starGeo,
        starMat,
        [Math.cos(a) * radius, 0, Math.sin(a) * radius],
        [0.4, a, 0.3],
        [1.1, 1.1, 0.55],
        false
      );
      stars.push(star);
    }
    g.userData.stars = stars;
    g.visible = false;
    return g;
  }

  // Pulsing crimson-gold crit ring shown when enemy.vulnTimer > 0
  function makeVulnerableRing(H, radius) {
    const g = new THREE.Group();
    const outer = H.makeRing(radius * 0.92, radius * 1.18, 0xff2a55, 0.92);
    const inner = H.makeRing(radius * 0.72, radius * 0.88, 0xffd166, 0.9);
    outer.position.y = 0.08;
    inner.position.y = 0.09;
    g.add(outer);
    g.add(inner);

    // 4 cute cardinal crit spikes
    const spikeMat = H.makeBasicMat(0xffd166, { transparent: true, opacity: 0.92 });
    const spikeGeo = new THREE.ConeGeometry(0.11, 0.28, 4);
    for (let i = 0; i < 4; i++) {
      const a = (i / 4) * Math.PI * 2;
      H.addPart(
        g,
        spikeGeo,
        spikeMat,
        [Math.cos(a) * radius * 1.24, 0.14, Math.sin(a) * radius * 1.24],
        [Math.PI / 2, 0, -a + Math.PI / 2],
        [1, 1, 1],
        false
      );
    }
    g.visible = false;
    return g;
  }

  // Dramatic Boss Co-op Energy Shield Dome (geodesic shell + wireframe + twin spinning rings)
  function makeCoopShieldDome(H, domeRadius, centerY) {
    const domeGroup = new THREE.Group();
    domeGroup.position.y = centerY;

    const shellMat = H.makeToonMat(0x4cc9f0, {
      emissive: 0x38b6ff,
      emissiveIntensity: 0.55,
      transparent: true,
      opacity: 0.24,
      side: THREE.DoubleSide,
      unique: true
    });
    shellMat.depthWrite = false;

    const shellGeo = new THREE.IcosahedronGeometry(domeRadius, 1);
    const shell = new THREE.Mesh(shellGeo, shellMat);
    domeGroup.add(shell);

    const wireMat = H.makeBasicMat(0xb8f2ff, {
      wireframe: true,
      transparent: true,
      opacity: 0.48,
      depthWrite: false
    });
    const wire = new THREE.Mesh(new THREE.IcosahedronGeometry(domeRadius * 1.015, 1), wireMat);
    domeGroup.add(wire);

    const ringAMat = H.makeToonMat(0x4cc9f0, {
      emissive: 0x4cc9f0,
      emissiveIntensity: 0.85,
      transparent: true,
      opacity: 0.88,
      unique: true
    });
    const ringBMat = H.makeToonMat(0xffd166, {
      emissive: 0xffb703,
      emissiveIntensity: 0.85,
      transparent: true,
      opacity: 0.88,
      unique: true
    });
    const ringGeo = new THREE.TorusGeometry(domeRadius * 1.07, 0.055, 8, 32);
    const ringA = new THREE.Mesh(ringGeo, ringAMat);
    ringA.rotation.set(0.55, 0, 0.35);
    domeGroup.add(ringA);

    const ringB = new THREE.Mesh(ringGeo, ringBMat);
    ringB.rotation.set(-0.55, 0.4, -0.35);
    domeGroup.add(ringB);

    const baseRing = H.makeRing(domeRadius * 0.82, domeRadius * 1.04, 0x4cc9f0, 0.7);
    baseRing.position.y = -centerY + 0.06;
    domeGroup.add(baseRing);

    domeGroup.userData = { shell, wire, ringA, ringB, baseRing, shellMat };
    domeGroup.visible = false;
    return domeGroup;
  }

  // Safe non-mutating hit-flash aura shell (never mutates shared cached materials!)
  function makeHitFlashShell(H, rx, ry, rz, centerY) {
    const mat = new THREE.MeshBasicMaterial({
      color: 0xfff8dc,
      transparent: true,
      opacity: 0.55,
      depthWrite: false
    });
    const mesh = new THREE.Mesh(new THREE.SphereGeometry(1, 12, 10), mat);
    mesh.scale.set(rx, ry, rz);
    mesh.position.y = centerY;
    mesh.visible = false;
    return mesh;
  }

  // --------------------------------------------------------------------------
  // 1. GRUNT — 哥布林步兵 (chunky green goblin, pointy ears, pot helmet, club)
  // --------------------------------------------------------------------------
  function buildGrunt(H, bodyGroup) {
    const skinMat = H.makeToonMat(0x63c74d);
    const skinDarkMat = H.makeToonMat(0x429c36);
    const tunicMat = H.makeToonMat(0x8f562b);
    const beltMat = H.makeToonMat(0x3a241a);
    const goldMat = H.makeToonMat(H.PALETTE.gold);
    const ironMat = H.makeToonMat(0x7c879c);
    const ironDarkMat = H.makeToonMat(0x4b5366);
    const woodMat = H.makeToonMat(0xb0723b);

    // Waddling legs
    const legL = new THREE.Group();
    legL.position.set(-0.16, 0.22, 0);
    H.addPart(legL, new THREE.CapsuleGeometry(0.085, 0.14, 6, 8), skinDarkMat, [0, -0.04, 0]);
    H.addPart(legL, new THREE.SphereGeometry(0.11, 10, 8), beltMat, [0, -0.15, 0.04], [0, 0, 0], [1, 0.65, 1.3]);
    bodyGroup.add(legL);

    const legR = new THREE.Group();
    legR.position.set(0.16, 0.22, 0);
    H.addPart(legR, new THREE.CapsuleGeometry(0.085, 0.14, 6, 8), skinDarkMat, [0, -0.04, 0]);
    H.addPart(legR, new THREE.SphereGeometry(0.11, 10, 8), beltMat, [0, -0.15, 0.04], [0, 0, 0], [1, 0.65, 1.3]);
    bodyGroup.add(legR);

    // Chunky tunic torso
    H.addPart(bodyGroup, new THREE.CylinderGeometry(0.24, 0.30, 0.42, 12), tunicMat, [0, 0.42, 0]);
    H.addPart(bodyGroup, new THREE.CylinderGeometry(0.285, 0.285, 0.08, 12), beltMat, [0, 0.35, 0]);
    H.addPart(bodyGroup, new THREE.BoxGeometry(0.12, 0.10, 0.06), goldMat, [0, 0.35, 0.27]);

    // Head with pointy ears & pot helmet
    const head = new THREE.Group();
    head.position.set(0, 0.80, 0.03);
    H.addPart(head, new THREE.SphereGeometry(0.29, 14, 12), skinMat, [0, 0, 0], [0, 0, 0], [1.08, 0.96, 1.0]);
    // Pointy ears
    H.addPart(head, new THREE.ConeGeometry(0.09, 0.30, 7), skinMat, [-0.36, 0.02, -0.02], [0, 0, 1.32]);
    H.addPart(head, new THREE.ConeGeometry(0.09, 0.30, 7), skinMat, [0.36, 0.02, -0.02], [0, 0, -1.32]);
    // Cute goblin nose & fang
    H.addPart(head, new THREE.SphereGeometry(0.075, 10, 8), skinDarkMat, [0, -0.02, 0.29], [0, 0, 0], [1.1, 0.8, 1.1]);
    H.addPart(head, new THREE.ConeGeometry(0.032, 0.075, 5), H.makeToonMat(0xffffff), [0.08, -0.11, 0.26], [0, 0, 0.1]);
    H.addEyes(head, { x: 0.11, y: 0.05, z: 0.25, r: 0.058, cheekColor: 0x4ca63d, cheekX: 0.18, cheekY: -0.05 });

    // Iron pot helmet tilted jauntily
    const pot = new THREE.Group();
    pot.position.set(0, 0.18, -0.02);
    pot.rotation.set(-0.18, 0, 0.08);
    H.addPart(pot, new THREE.CylinderGeometry(0.28, 0.30, 0.24, 14), ironMat, [0, 0.06, 0]);
    H.addPart(pot, new THREE.SphereGeometry(0.28, 12, 8, 0, Math.PI * 2, 0, Math.PI / 2), ironMat, [0, 0.17, 0], [0, 0, 0], [1, 0.42, 1]);
    H.addPart(pot, new THREE.TorusGeometry(0.30, 0.035, 6, 16), ironDarkMat, [0, -0.05, 0], [Math.PI / 2, 0, 0]);
    // Pot handle sticking out the side
    H.addPart(pot, new THREE.CylinderGeometry(0.028, 0.028, 0.18, 6), ironDarkMat, [-0.34, 0.06, 0], [0, 0, Math.PI / 2]);
    head.add(pot);
    bodyGroup.add(head);

    // Left arm
    const armL = new THREE.Group();
    armL.position.set(-0.30, 0.56, 0.02);
    H.addPart(armL, new THREE.CapsuleGeometry(0.075, 0.18, 6, 8), skinMat, [-0.04, -0.11, 0.02], [0, 0, 0.22]);
    bodyGroup.add(armL);

    // Right arm with chunky wooden club
    const armR = new THREE.Group();
    armR.position.set(0.30, 0.56, 0.02);
    H.addPart(armR, new THREE.CapsuleGeometry(0.075, 0.18, 6, 8), skinMat, [0.04, -0.10, 0.04], [-0.45, 0, -0.2]);
    const club = new THREE.Group();
    club.position.set(0.08, -0.15, 0.16);
    club.rotation.set(0.75, 0, -0.12);
    H.addPart(club, new THREE.CylinderGeometry(0.11, 0.045, 0.52, 9), woodMat, [0, 0.18, 0]);
    H.addPart(club, new THREE.TorusGeometry(0.095, 0.02, 6, 12), ironDarkMat, [0, 0.30, 0], [Math.PI / 2, 0, 0]);
    H.addPart(club, new THREE.SphereGeometry(0.035, 6, 6), ironMat, [0.09, 0.36, 0]);
    H.addPart(club, new THREE.SphereGeometry(0.035, 6, 6), ironMat, [-0.08, 0.24, 0.05]);
    armR.add(club);
    bodyGroup.add(armR);

    return {
      parts: { legL, legR, armL, armR, head, weapon: club },
      barY: 1.56,
      stunY: 1.32,
      flashDims: [0.46, 0.62, 0.44, 0.62]
    };
  }

  // --------------------------------------------------------------------------
  // 2. KNIGHT — 铁罐重甲骑士 (silver bucket helmet, golden cross visor, shield & lance)
  // --------------------------------------------------------------------------
  function buildKnight(H, bodyGroup) {
    const steelMat = H.makeToonMat(0xcfd6e6);
    const steelMidMat = H.makeToonMat(0x94a1b8);
    const steelDarkMat = H.makeToonMat(0x4b556b);
    const goldMat = H.makeToonMat(H.PALETTE.gold, { emissive: 0xffb703, emissiveIntensity: 0.15 });
    const blueMat = H.makeToonMat(0x3a6fd8);
    const plumeMat = H.makeToonMat(H.PALETTE.crimson);

    // Armored boots
    const legL = new THREE.Group();
    legL.position.set(-0.20, 0.26, 0);
    H.addPart(legL, new THREE.CylinderGeometry(0.12, 0.13, 0.28, 10), steelMidMat, [0, -0.05, 0]);
    H.addPart(legL, new THREE.BoxGeometry(0.20, 0.12, 0.28), steelDarkMat, [0, -0.19, 0.04]);
    bodyGroup.add(legL);

    const legR = new THREE.Group();
    legR.position.set(0.20, 0.26, 0);
    H.addPart(legR, new THREE.CylinderGeometry(0.12, 0.13, 0.28, 10), steelMidMat, [0, -0.05, 0]);
    H.addPart(legR, new THREE.BoxGeometry(0.20, 0.12, 0.28), steelDarkMat, [0, -0.19, 0.04]);
    bodyGroup.add(legR);

    // Broad tin-can torso
    H.addPart(bodyGroup, new THREE.CylinderGeometry(0.36, 0.34, 0.56, 14), steelMat, [0, 0.56, 0]);
    H.addPart(bodyGroup, new THREE.TorusGeometry(0.35, 0.04, 8, 16), steelMidMat, [0, 0.33, 0], [Math.PI / 2, 0, 0]);
    H.addPart(bodyGroup, new THREE.BoxGeometry(0.24, 0.30, 0.06), blueMat, [0, 0.56, 0.33]);
    H.addPart(bodyGroup, new THREE.BoxGeometry(0.06, 0.24, 0.07), goldMat, [0, 0.56, 0.34]);
    // Shoulder pauldrons
    H.addPart(bodyGroup, new THREE.SphereGeometry(0.18, 10, 8), steelMidMat, [-0.40, 0.76, 0], [0, 0, 0.2], [1.1, 0.9, 1.0]);
    H.addPart(bodyGroup, new THREE.SphereGeometry(0.18, 10, 8), steelMidMat, [0.40, 0.76, 0], [0, 0, -0.2], [1.1, 0.9, 1.0]);

    // Iconic cylindrical bucket helmet with golden cross visor!
    const head = new THREE.Group();
    head.position.set(0, 1.04, 0);
    H.addPart(head, new THREE.CylinderGeometry(0.31, 0.33, 0.44, 16), steelMat, [0, 0, 0]);
    H.addPart(head, new THREE.CylinderGeometry(0.33, 0.33, 0.06, 16), goldMat, [0, 0.22, 0]);
    // Dark eye slit
    H.addPart(head, new THREE.BoxGeometry(0.38, 0.075, 0.06), H.makeToonMat(0x161224), [0, 0.03, 0.30]);
    // Golden cross visor on +Z
    H.addPart(head, new THREE.BoxGeometry(0.07, 0.34, 0.06), goldMat, [0, 0.0, 0.32]);
    H.addPart(head, new THREE.BoxGeometry(0.36, 0.065, 0.05), goldMat, [0, 0.09, 0.315]);
    // Plume crest
    H.addPart(head, new THREE.CapsuleGeometry(0.07, 0.16, 6, 8), plumeMat, [0, 0.32, -0.05], [-0.45, 0, 0]);
    bodyGroup.add(head);

    // Left arm + chunky tower shield
    const armL = new THREE.Group();
    armL.position.set(-0.42, 0.64, 0.10);
    H.addPart(armL, new THREE.BoxGeometry(0.10, 0.62, 0.46), steelMidMat, [-0.08, -0.06, 0.16], [0, 0.35, 0]);
    H.addPart(armL, new THREE.BoxGeometry(0.11, 0.50, 0.34), blueMat, [-0.09, -0.06, 0.16], [0, 0.35, 0]);
    H.addPart(armL, new THREE.OctahedronGeometry(0.09, 0), goldMat, [-0.14, -0.06, 0.18], [0, 0.35, 0], [0.5, 1.3, 1.0]);
    bodyGroup.add(armL);

    // Right arm + lance/broadsword
    const armR = new THREE.Group();
    armR.position.set(0.42, 0.64, 0.08);
    H.addPart(armR, new THREE.CapsuleGeometry(0.085, 0.20, 6, 8), steelMidMat, [0.02, -0.10, 0.04], [-0.5, 0, 0]);
    const lance = new THREE.Group();
    lance.position.set(0.05, -0.14, 0.22);
    lance.rotation.set(Math.PI / 2 - 0.18, 0, 0);
    H.addPart(lance, new THREE.CylinderGeometry(0.035, 0.035, 0.22, 8), steelDarkMat, [0, -0.10, 0]);
    H.addPart(lance, new THREE.BoxGeometry(0.24, 0.06, 0.07), goldMat, [0, 0.02, 0]);
    H.addPart(lance, new THREE.ConeGeometry(0.09, 0.66, 6), steelMat, [0, 0.38, 0]);
    armR.add(lance);
    bodyGroup.add(armR);

    return {
      parts: { legL, legR, armL, armR, head, weapon: lance },
      barY: 1.88,
      stunY: 1.56,
      flashDims: [0.58, 0.78, 0.56, 0.72]
    };
  }

  // --------------------------------------------------------------------------
  // 3. ARSON — 火把纵火兵 (crimson-hooded imp with tall flickering torch)
  // --------------------------------------------------------------------------
  function buildArson(H, bodyGroup) {
    const hoodMat = H.makeToonMat(0xd62839);
    const trimMat = H.makeToonMat(0x8c1623);
    const faceMat = H.makeToonMat(0x23152e);
    const eyeGlowMat = H.makeBasicMat(0xffe066);
    const bootMat = H.makeToonMat(0x2f2038);
    const woodMat = H.makeToonMat(H.PALETTE.woodDark);
    const flameOuterMat = H.makeToonMat(0xff6b00, { emissive: 0xff4d00, emissiveIntensity: 0.85 });
    const flameInnerMat = H.makeToonMat(0xffe66d, { emissive: 0xffd166, emissiveIntensity: 1.0 });

    // Nimble dark boots
    const legL = new THREE.Group();
    legL.position.set(-0.14, 0.20, 0);
    H.addPart(legL, new THREE.SphereGeometry(0.10, 10, 8), bootMat, [0, -0.12, 0.04], [0, 0, 0], [1, 0.7, 1.35]);
    bodyGroup.add(legL);

    const legR = new THREE.Group();
    legR.position.set(0.14, 0.20, 0);
    H.addPart(legR, new THREE.SphereGeometry(0.10, 10, 8), bootMat, [0, -0.12, 0.04], [0, 0, 0], [1, 0.7, 1.35]);
    bodyGroup.add(legR);

    // Cloak body
    H.addPart(bodyGroup, new THREE.ConeGeometry(0.34, 0.62, 12), hoodMat, [0, 0.44, 0]);
    H.addPart(bodyGroup, new THREE.TorusGeometry(0.32, 0.035, 6, 14), trimMat, [0, 0.16, 0], [Math.PI / 2, 0, 0]);
    // Soot satchel on back
    H.addPart(bodyGroup, new THREE.SphereGeometry(0.15, 10, 8), H.makeToonMat(0x5c3c24), [0, 0.45, -0.24], [0, 0, 0], [1.1, 0.9, 0.75]);

    // Crimson hood + shadowed mischievous glowing eyes
    const head = new THREE.Group();
    head.position.set(0, 0.82, 0.02);
    H.addPart(head, new THREE.SphereGeometry(0.30, 14, 12), hoodMat, [0, 0, -0.02], [0, 0, 0], [1.05, 1.0, 1.1]);
    H.addPart(head, new THREE.ConeGeometry(0.19, 0.38, 10), hoodMat, [0, 0.22, -0.24], [-1.05, 0, 0]);
    // Dark recessed face
    H.addPart(head, new THREE.SphereGeometry(0.22, 12, 10), faceMat, [0, -0.02, 0.11]);
    // Glowing yellow imp eyes
    H.addPart(head, new THREE.SphereGeometry(0.052, 8, 8), eyeGlowMat, [-0.095, 0.03, 0.30], [0, 0, 0.25], [1.2, 0.85, 0.5], false);
    H.addPart(head, new THREE.SphereGeometry(0.052, 8, 8), eyeGlowMat, [0.095, 0.03, 0.30], [0, 0, -0.25], [1.2, 0.85, 0.5], false);
    bodyGroup.add(head);

    // Left arm
    const armL = new THREE.Group();
    armL.position.set(-0.28, 0.58, 0.04);
    H.addPart(armL, new THREE.CapsuleGeometry(0.07, 0.16, 6, 8), trimMat, [-0.04, -0.08, 0.05], [-0.3, 0, 0.25]);
    bodyGroup.add(armL);

    // Right arm holding TALL wooden torch with flickering flame tip!
    const armR = new THREE.Group();
    armR.position.set(0.28, 0.58, 0.06);
    H.addPart(armR, new THREE.CapsuleGeometry(0.07, 0.16, 6, 8), trimMat, [0.04, -0.05, 0.08], [-0.85, 0, -0.2]);

    const torch = new THREE.Group();
    torch.position.set(0.09, -0.04, 0.20);
    torch.rotation.set(0.28, 0, -0.10);
    H.addPart(torch, new THREE.CylinderGeometry(0.045, 0.032, 0.72, 8), woodMat, [0, 0.24, 0]);
    H.addPart(torch, new THREE.CylinderGeometry(0.10, 0.06, 0.12, 8), H.makeToonMat(0x4b5366), [0, 0.60, 0]);

    const flameGroup = new THREE.Group();
    flameGroup.position.set(0, 0.68, 0);
    const flameOuter = H.addPart(flameGroup, new THREE.ConeGeometry(0.15, 0.38, 8), flameOuterMat, [0, 0.16, 0], [0, 0, 0], [1, 1, 1], false);
    const flameInner = H.addPart(flameGroup, new THREE.ConeGeometry(0.09, 0.25, 7), flameInnerMat, [0, 0.11, 0.02], [0, 0, 0], [1, 1, 1], false);
    const flameSpark = H.addPart(flameGroup, new THREE.OctahedronGeometry(0.055, 0), flameInnerMat, [0.06, 0.38, 0], [0, 0, 0], [1, 1, 1], false);
    torch.add(flameGroup);
    armR.add(torch);
    bodyGroup.add(armR);

    return {
      parts: { legL, legR, armL, armR, head, flameGroup, flameOuter, flameInner, flameSpark },
      barY: 1.72,
      stunY: 1.40,
      flashDims: [0.46, 0.66, 0.48, 0.66]
    };
  }

  // --------------------------------------------------------------------------
  // 4. POACHER — 麻袋偷猎贼 (dark-purple bandit, raccoon mask, huge tan burlap sack)
  // --------------------------------------------------------------------------
  function buildPoacher(H, bodyGroup) {
    const suitMat = H.makeToonMat(0x5b328a);
    const suitDarkMat = H.makeToonMat(0x3a1c5e);
    const skinMat = H.makeToonMat(0xf4c29f);
    const maskMat = H.makeToonMat(0x1a1426);
    const sackMat = H.makeToonMat(0xd6ae72);
    const sackDarkMat = H.makeToonMat(0xab8046);
    const goldMat = H.makeToonMat(H.PALETTE.gold, { emissive: 0xffb703, emissiveIntensity: 0.25 });

    // Quick sneaking legs
    const legL = new THREE.Group();
    legL.position.set(-0.14, 0.22, 0);
    H.addPart(legL, new THREE.CapsuleGeometry(0.075, 0.16, 6, 8), suitDarkMat, [0, -0.05, 0]);
    H.addPart(legL, new THREE.SphereGeometry(0.095, 8, 8), maskMat, [0, -0.16, 0.05], [0, 0, 0], [1, 0.65, 1.35]);
    bodyGroup.add(legL);

    const legR = new THREE.Group();
    legR.position.set(0.14, 0.22, 0);
    H.addPart(legR, new THREE.CapsuleGeometry(0.075, 0.16, 6, 8), suitDarkMat, [0, -0.05, 0]);
    H.addPart(legR, new THREE.SphereGeometry(0.095, 8, 8), maskMat, [0, -0.16, 0.05], [0, 0, 0], [1, 0.65, 1.35]);
    bodyGroup.add(legR);

    // Hunched bandit torso
    H.addPart(bodyGroup, new THREE.CapsuleGeometry(0.22, 0.24, 6, 12), suitMat, [0, 0.44, 0.05], [0.22, 0, 0]);
    H.addPart(bodyGroup, new THREE.TorusGeometry(0.23, 0.035, 6, 14), maskMat, [0, 0.36, 0.04], [Math.PI / 2 + 0.15, 0, 0]);

    // Bandit head with raccoon eye-mask & cap
    const head = new THREE.Group();
    head.position.set(0, 0.78, 0.13);
    H.addPart(head, new THREE.SphereGeometry(0.25, 14, 12), skinMat, [0, 0, 0]);
    // Bandit beanie
    H.addPart(head, new THREE.SphereGeometry(0.265, 12, 10, 0, Math.PI * 2, 0, Math.PI * 0.56), suitDarkMat, [0, 0.04, -0.02], [-0.25, 0, 0]);
    H.addPart(head, new THREE.TorusGeometry(0.24, 0.04, 6, 16), suitMat, [0, 0.10, -0.01], [Math.PI / 2 - 0.22, 0, 0]);
    // Raccoon domino eye-mask
    H.addPart(head, new THREE.BoxGeometry(0.40, 0.13, 0.12), maskMat, [0, 0.03, 0.20]);
    H.addPart(head, new THREE.SphereGeometry(0.085, 8, 8), maskMat, [-0.11, 0.03, 0.22], [0, 0, 0], [1.15, 0.9, 0.5]);
    H.addPart(head, new THREE.SphereGeometry(0.085, 8, 8), maskMat, [0.11, 0.03, 0.22], [0, 0, 0], [1.15, 0.9, 0.5]);
    // Bright sly eyes on mask
    H.addEyes(head, { x: 0.105, y: 0.035, z: 0.26, r: 0.044, eyeColor: 0xffe66d, highlight: true });
    bodyGroup.add(head);

    // Arms gripping sack / pumping
    const armL = new THREE.Group();
    armL.position.set(-0.25, 0.56, 0.06);
    H.addPart(armL, new THREE.CapsuleGeometry(0.065, 0.18, 6, 8), suitDarkMat, [-0.04, -0.08, 0.06], [-0.4, 0, 0.2]);
    bodyGroup.add(armL);

    const armR = new THREE.Group();
    armR.position.set(0.25, 0.56, 0.06);
    H.addPart(armR, new THREE.CapsuleGeometry(0.065, 0.22, 6, 8), suitDarkMat, [0.04, 0.06, -0.05], [0.7, 0, -0.2]);
    bodyGroup.add(armR);

    // HUGE lumpy tan burlap sack slung over back!
    const sack = new THREE.Group();
    sack.position.set(0.04, 0.68, -0.30);
    sack.rotation.set(-0.35, 0, -0.12);
    H.addPart(sack, new THREE.SphereGeometry(0.34, 12, 10), sackMat, [0, 0, 0], [0, 0, 0], [1.05, 1.22, 0.96]);
    H.addPart(sack, new THREE.SphereGeometry(0.22, 10, 8), sackMat, [-0.15, -0.10, -0.08]);
    H.addPart(sack, new THREE.SphereGeometry(0.20, 10, 8), sackMat, [0.17, 0.06, -0.06]);
    // Tied sack neck + rope + gold coin peek
    H.addPart(sack, new THREE.TorusGeometry(0.11, 0.032, 6, 12), sackDarkMat, [0, 0.36, 0.05], [Math.PI / 2, 0, 0]);
    H.addPart(sack, new THREE.ConeGeometry(0.17, 0.18, 8), sackMat, [0, 0.45, 0.06], [Math.PI, 0, 0]);
    H.addPart(sack, new THREE.CylinderGeometry(0.08, 0.08, 0.03, 10), goldMat, [0.06, 0.46, 0.09], [0.4, 0, 0.3]);
    bodyGroup.add(sack);

    return {
      parts: { legL, legR, armL, armR, head, sack },
      barY: 1.66,
      stunY: 1.36,
      flashDims: [0.50, 0.65, 0.62, 0.64]
    };
  }

  // --------------------------------------------------------------------------
  // 5. BALLOON — 气球空降猎人 (crimson & gold striped hot air balloon at y=2.0 + wicker basket + goblin hunter)
  // --------------------------------------------------------------------------
  function buildBalloon(H, bodyGroup) {
    const crimsonMat = H.makeToonMat(0xe63946);
    const goldMat = H.makeToonMat(0xffd166);
    const wickerMat = H.makeToonMat(0xc48b47);
    const wickerDarkMat = H.makeToonMat(0x8c5824);
    const ropeMat = H.makeToonMat(0xe9d8a6);
    const skinMat = H.makeToonMat(0x63c74d);
    const goggleMat = H.makeToonMat(0x4cc9f0, { emissive: 0x4cc9f0, emissiveIntensity: 0.35 });
    const burnerMat = H.makeToonMat(0xff9f1c, { emissive: 0xffb703, emissiveIntensity: 0.9 });

    const floatAssembly = new THREE.Group();
    bodyGroup.add(floatAssembly);

    // Striped crimson-and-gold hot air balloon centered around y = 2.0
    const balloonGroup = new THREE.Group();
    balloonGroup.position.set(0, 2.0, 0);
    // Core balloon sphere + tapered throat
    H.addPart(balloonGroup, new THREE.SphereGeometry(0.62, 16, 12), crimsonMat, [0, 0.10, 0], [0, 0, 0], [1, 1.12, 1]);
    H.addPart(balloonGroup, new THREE.CylinderGeometry(0.36, 0.18, 0.34, 12), crimsonMat, [0, -0.44, 0]);
    // 8 alternating gold/crimson vertical stripes (raised ribs for bold Nintendo toy look)
    for (let i = 0; i < 8; i++) {
      const a = (i / 8) * Math.PI * 2;
      const stripeMat = i % 2 === 0 ? goldMat : crimsonMat;
      const rib = H.addPart(
        balloonGroup,
        new THREE.SphereGeometry(0.24, 10, 10),
        stripeMat,
        [Math.cos(a) * 0.44, 0.10, Math.sin(a) * 0.44],
        [0, -a, 0],
        [0.55, 2.75, 0.95]
      );
      rib.castShadow = true;
    }
    // Gold equatorial band + top finial + throat ring + glowing burner flame
    H.addPart(balloonGroup, new THREE.TorusGeometry(0.62, 0.045, 8, 22), goldMat, [0, 0.12, 0], [Math.PI / 2, 0, 0]);
    H.addPart(balloonGroup, new THREE.SphereGeometry(0.12, 10, 8), goldMat, [0, 0.80, 0]);
    H.addPart(balloonGroup, new THREE.TorusGeometry(0.20, 0.035, 6, 14), wickerDarkMat, [0, -0.59, 0], [Math.PI / 2, 0, 0]);
    const burnerFlame = H.addPart(balloonGroup, new THREE.ConeGeometry(0.10, 0.22, 7), burnerMat, [0, -0.68, 0], [Math.PI, 0, 0], [1, 1, 1], false);
    floatAssembly.add(balloonGroup);

    // Four taut ropes down to the wicker basket
    const ropeGeo = new THREE.CylinderGeometry(0.018, 0.018, 0.62, 6);
    const ropeOffsets = [
      [-0.22, -0.22],
      [0.22, -0.22],
      [-0.22, 0.22],
      [0.22, 0.22]
    ];
    ropeOffsets.forEach(([rx, rz]) => {
      H.addPart(
        floatAssembly,
        ropeGeo,
        ropeMat,
        [rx * 0.9, 1.18, rz * 0.9],
        [rz * 0.35, 0, -rx * 0.35],
        [1, 1, 1],
        false
      );
    });

    // Cute wicker basket
    const basket = new THREE.Group();
    basket.position.set(0, 0.78, 0);
    H.addPart(basket, new THREE.CylinderGeometry(0.32, 0.26, 0.36, 12), wickerMat, [0, 0, 0]);
    H.addPart(basket, new THREE.TorusGeometry(0.32, 0.04, 6, 16), wickerDarkMat, [0, 0.18, 0], [Math.PI / 2, 0, 0]);
    H.addPart(basket, new THREE.TorusGeometry(0.29, 0.025, 6, 16), wickerDarkMat, [0, 0.0, 0], [Math.PI / 2, 0, 0]);

    // Adorable goblin hunter peeking out the front (+Z)!
    const pilot = new THREE.Group();
    pilot.position.set(0, 0.30, 0.08);
    H.addPart(pilot, new THREE.SphereGeometry(0.19, 12, 10), skinMat, [0, 0, 0]);
    H.addPart(pilot, new THREE.ConeGeometry(0.06, 0.20, 6), skinMat, [-0.23, 0.01, -0.02], [0, 0, 1.3]);
    H.addPart(pilot, new THREE.ConeGeometry(0.06, 0.20, 6), skinMat, [0.23, 0.01, -0.02], [0, 0, -1.3]);
    // Aviator cap & cyan goggles
    H.addPart(pilot, new THREE.SphereGeometry(0.20, 10, 8, 0, Math.PI * 2, 0, Math.PI * 0.55), wickerDarkMat, [0, 0.02, -0.01]);
    H.addPart(pilot, new THREE.CylinderGeometry(0.06, 0.06, 0.05, 10), goggleMat, [-0.075, 0.03, 0.18], [Math.PI / 2, 0, 0], [1, 1, 1], false);
    H.addPart(pilot, new THREE.CylinderGeometry(0.06, 0.06, 0.05, 10), goggleMat, [0.075, 0.03, 0.18], [Math.PI / 2, 0, 0], [1, 1, 1], false);
    basket.add(pilot);
    floatAssembly.add(basket);

    return {
      parts: { floatAssembly, balloonGroup, basket, pilot, burnerFlame },
      barY: 3.16,
      stunY: 2.92,
      flashDims: [0.70, 0.85, 0.70, 1.85]
    };
  }

  // --------------------------------------------------------------------------
  // 6. BOAR — 野猪冲锋手 (dark-brown charging war-boar, ivory tusks, spiked iron snout plate)
  // --------------------------------------------------------------------------
  function buildBoar(H, bodyGroup) {
    const furMat = H.makeToonMat(0x5c3824);
    const furDarkMat = H.makeToonMat(0x3a2013);
    const snoutMat = H.makeToonMat(0xd98a7c);
    const tuskMat = H.makeToonMat(0xfff5dc);
    const ironMat = H.makeToonMat(0x8a95a8);
    const ironDarkMat = H.makeToonMat(0x495163);
    const hoofMat = H.makeToonMat(0x23171d);

    // Plump charging barrel body (facing +Z)
    H.addPart(bodyGroup, new THREE.SphereGeometry(0.38, 14, 12), furMat, [0, 0.46, -0.04], [0, 0, 0], [0.98, 0.92, 1.38]);
    // Bristly dark mane mohawk along spine
    for (let i = 0; i < 4; i++) {
      H.addPart(bodyGroup, new THREE.ConeGeometry(0.08, 0.22, 6), furDarkMat, [0, 0.82 - i * 0.03, 0.22 - i * 0.20], [-0.35, 0, 0]);
    }
    // Curly little tail at -Z
    H.addPart(bodyGroup, new THREE.TorusGeometry(0.08, 0.025, 6, 10, Math.PI * 1.4), furDarkMat, [0, 0.56, -0.56], [0, Math.PI / 2, 0.4]);

    // Head + snout + tusks + spiked iron plate
    const head = new THREE.Group();
    head.position.set(0, 0.46, 0.42);
    H.addPart(head, new THREE.SphereGeometry(0.28, 12, 10), furMat, [0, 0.02, 0], [0, 0, 0], [1.05, 0.96, 1.05]);
    // Snout
    H.addPart(head, new THREE.CylinderGeometry(0.14, 0.17, 0.18, 10), snoutMat, [0, -0.04, 0.24], [Math.PI / 2, 0, 0]);
    H.addPart(head, new THREE.SphereGeometry(0.032, 6, 6), furDarkMat, [-0.05, -0.03, 0.33], [0, 0, 0], [1, 1.2, 0.5], false);
    H.addPart(head, new THREE.SphereGeometry(0.032, 6, 6), furDarkMat, [0.05, -0.03, 0.33], [0, 0, 0], [1, 1.2, 0.5], false);
    // Big curved ivory tusks sweeping forward & upward!
    H.addPart(head, new THREE.ConeGeometry(0.055, 0.30, 7), tuskMat, [-0.18, -0.02, 0.28], [0.55, 0, 0.45]);
    H.addPart(head, new THREE.ConeGeometry(0.055, 0.30, 7), tuskMat, [0.18, -0.02, 0.28], [0.55, 0, -0.45]);
    // Spiked iron snout/brow armor plate!
    H.addPart(head, new THREE.BoxGeometry(0.42, 0.14, 0.24), ironMat, [0, 0.15, 0.15], [0.22, 0, 0]);
    H.addPart(head, new THREE.ConeGeometry(0.045, 0.16, 6), ironDarkMat, [0, 0.25, 0.22], [0.45, 0, 0]);
    H.addPart(head, new THREE.ConeGeometry(0.038, 0.13, 6), ironDarkMat, [-0.14, 0.23, 0.20], [0.45, 0, 0.25]);
    H.addPart(head, new THREE.ConeGeometry(0.038, 0.13, 6), ironDarkMat, [0.14, 0.23, 0.20], [0.45, 0, -0.25]);
    // Furious eyes + angry brows + ears
    H.addEyes(head, { x: 0.16, y: 0.05, z: 0.20, r: 0.052, eyeColor: 0xff3b30, highlight: true });
    H.addPart(head, new THREE.ConeGeometry(0.08, 0.18, 6), furDarkMat, [-0.22, 0.24, -0.06], [0, 0, 0.55]);
    H.addPart(head, new THREE.ConeGeometry(0.08, 0.18, 6), furDarkMat, [0.22, 0.24, -0.06], [0, 0, -0.55]);
    bodyGroup.add(head);

    // 4 stout kicking legs
    function makeHoofLeg(x, z) {
      const lg = new THREE.Group();
      lg.position.set(x, 0.28, z);
      H.addPart(lg, new THREE.CylinderGeometry(0.085, 0.07, 0.22, 8), furDarkMat, [0, -0.08, 0]);
      H.addPart(lg, new THREE.CylinderGeometry(0.075, 0.085, 0.09, 8), hoofMat, [0, -0.22, 0]);
      bodyGroup.add(lg);
      return lg;
    }
    const legFL = makeHoofLeg(-0.22, 0.28);
    const legFR = makeHoofLeg(0.22, 0.28);
    const legBL = makeHoofLeg(-0.22, -0.28);
    const legBR = makeHoofLeg(0.22, -0.28);

    return {
      parts: { head, legFL, legFR, legBL, legBR },
      barY: 1.40,
      stunY: 1.15,
      flashDims: [0.54, 0.48, 0.72, 0.48]
    };
  }

  // --------------------------------------------------------------------------
  // 7. BOSS (Stage 1) — 🦀 皇家断桥巨蟹 (~2.2m wide, massive scissor claws, stalk eyes, gold king crown)
  // --------------------------------------------------------------------------
  function buildBossCrab(H, bodyGroup) {
    const shellMat = H.makeToonMat(0xe63946);
    const shellDarkMat = H.makeToonMat(0xb51929);
    const bellyMat = H.makeToonMat(0xffd6a5);
    const goldMat = H.makeToonMat(0xffd166, { emissive: 0xffb703, emissiveIntensity: 0.35 });
    const rubyMat = H.makeToonMat(0xff2a55, { emissive: 0xff2a55, emissiveIntensity: 0.35 });
    const cyanMat = H.makeToonMat(0x4cc9f0, { emissive: 0x4cc9f0, emissiveIntensity: 0.35 });

    // Huge domed armored crab carapace (~1.65m wide)
    H.addPart(bodyGroup, new THREE.SphereGeometry(0.84, 18, 14), shellMat, [0, 0.72, 0], [0, 0, 0], [1.12, 0.62, 0.92]);
    // Underbelly
    H.addPart(bodyGroup, new THREE.SphereGeometry(0.76, 14, 10), bellyMat, [0, 0.46, 0.04], [0, 0, 0], [1.05, 0.38, 0.85]);
    // Armored shell ridges & spiky rim bosses
    H.addPart(bodyGroup, new THREE.SphereGeometry(0.62, 12, 10), shellDarkMat, [0, 0.96, -0.08], [0, 0, 0], [1.15, 0.40, 0.88]);
    for (let i = -2; i <= 2; i++) {
      const a = (i / 2.5) * 1.15;
      H.addPart(
        bodyGroup,
        new THREE.ConeGeometry(0.11, 0.24, 6),
        shellDarkMat,
        [Math.sin(a) * 0.92, 0.66, -Math.cos(a) * 0.72],
        [-0.5, -a, 0]
      );
    }

    // Cute tall stalk eyes at front (+Z)
    const eyeStalkL = new THREE.Group();
    eyeStalkL.position.set(-0.28, 1.02, 0.56);
    H.addPart(eyeStalkL, new THREE.CylinderGeometry(0.065, 0.08, 0.34, 8), shellMat, [0, 0.14, 0], [0.2, 0, 0.16]);
    H.addPart(eyeStalkL, new THREE.SphereGeometry(0.14, 12, 10), H.makeToonMat(0xffffff), [-0.04, 0.34, 0.06]);
    H.addPart(eyeStalkL, new THREE.SphereGeometry(0.085, 10, 8), H.makeToonMat(0x1b1226), [-0.04, 0.34, 0.16], [0, 0, 0], [1, 1.1, 0.7], false);
    H.addPart(eyeStalkL, new THREE.SphereGeometry(0.032, 8, 8), H.makeBasicMat(0xffffff), [-0.01, 0.38, 0.21], [0, 0, 0], [1, 1, 1], false);
    bodyGroup.add(eyeStalkL);

    const eyeStalkR = new THREE.Group();
    eyeStalkR.position.set(0.28, 1.02, 0.56);
    H.addPart(eyeStalkR, new THREE.CylinderGeometry(0.065, 0.08, 0.34, 8), shellMat, [0, 0.14, 0], [0.2, 0, -0.16]);
    H.addPart(eyeStalkR, new THREE.SphereGeometry(0.14, 12, 10), H.makeToonMat(0xffffff), [0.04, 0.34, 0.06]);
    H.addPart(eyeStalkR, new THREE.SphereGeometry(0.085, 10, 8), H.makeToonMat(0x1b1226), [0.04, 0.34, 0.16], [0, 0, 0], [1, 1.1, 0.7], false);
    H.addPart(eyeStalkR, new THREE.SphereGeometry(0.032, 8, 8), H.makeBasicMat(0xffffff), [0.07, 0.38, 0.21], [0, 0, 0], [1, 1, 1], false);
    bodyGroup.add(eyeStalkR);

    // Shiny golden king crown on top of carapace!
    const crown = new THREE.Group();
    crown.position.set(0, 1.24, 0.02);
    H.addPart(crown, new THREE.CylinderGeometry(0.42, 0.34, 0.24, 12), goldMat, [0, 0.08, 0]);
    H.addPart(crown, new THREE.SphereGeometry(0.32, 10, 8), rubyMat, [0, 0.12, 0], [0, 0, 0], [1, 0.55, 1]);
    for (let i = 0; i < 6; i++) {
      const a = (i / 6) * Math.PI * 2;
      H.addPart(crown, new THREE.ConeGeometry(0.10, 0.26, 5), goldMat, [Math.cos(a) * 0.34, 0.28, Math.sin(a) * 0.34]);
      H.addPart(crown, new THREE.SphereGeometry(0.045, 8, 8), goldMat, [Math.cos(a) * 0.34, 0.42, Math.sin(a) * 0.34]);
    }
    H.addPart(crown, new THREE.OctahedronGeometry(0.09, 0), cyanMat, [0, 0.10, 0.38], [0, 0, 0], [1, 1.2, 0.5]);
    bodyGroup.add(crown);

    // Two MASSIVE snapping scissor claws (total width ~2.3m!)
    function makeScissorClaw(side) {
      const claw = new THREE.Group();
      claw.position.set(side * 0.76, 0.68, 0.48);
      // Forearm segment
      H.addPart(claw, new THREE.CapsuleGeometry(0.18, 0.30, 6, 10), shellDarkMat, [side * 0.18, 0.02, 0.16], [0.4, side * -0.4, side * -0.5]);
      // Giant upper scissor claw
      const hand = new THREE.Group();
      hand.position.set(side * 0.38, 0.10, 0.42);
      H.addPart(hand, new THREE.SphereGeometry(0.34, 14, 12), shellMat, [0, 0.08, 0.12], [0, 0, 0], [0.85, 0.85, 1.35]);
      H.addPart(hand, new THREE.ConeGeometry(0.20, 0.48, 8), shellMat, [-side * 0.06, 0.14, 0.54], [Math.PI / 2 - 0.15, 0, side * 0.25]);
      // Animated lower pincer jaw!
      const pincer = new THREE.Group();
      pincer.position.set(0, -0.06, 0.24);
      H.addPart(pincer, new THREE.ConeGeometry(0.15, 0.42, 7), bellyMat, [-side * 0.05, -0.04, 0.22], [Math.PI / 2 + 0.25, 0, side * 0.2]);
      hand.add(pincer);
      claw.add(hand);
      bodyGroup.add(claw);
      return { claw, pincer };
    }
    const leftClaw = makeScissorClaw(-1);
    const rightClaw = makeScissorClaw(1);

    // 6 chunky scuttling crab legs (3 per side)
    const crabLegs = [];
    [-1, 1].forEach(side => {
      [-0.36, 0.0, 0.34].forEach((zOff, idx) => {
        const lg = new THREE.Group();
        lg.position.set(side * 0.80, 0.46, zOff);
        H.addPart(lg, new THREE.CapsuleGeometry(0.085, 0.32, 6, 8), shellDarkMat, [side * 0.18, 0.02, 0], [0, 0, side * -1.15]);
        H.addPart(lg, new THREE.ConeGeometry(0.09, 0.46, 7), shellMat, [side * 0.36, -0.24, 0], [0, 0, side * 0.12 + Math.PI]);
        bodyGroup.add(lg);
        crabLegs.push({ group: lg, side, idx });
      });
    });

    return {
      parts: {
        clawL: leftClaw.claw,
        clawR: rightClaw.claw,
        pincerL: leftClaw.pincer,
        pincerR: rightClaw.pincer,
        eyeStalkL,
        eyeStalkR,
        crown,
        crabLegs
      },
      barY: 2.38,
      shieldBarY: 2.68,
      shieldTagY: 3.24,
      stunY: 1.98,
      domeRadius: 1.62,
      domeCenterY: 0.96,
      flashDims: [1.22, 0.84, 1.05, 0.78]
    };
  }

  // --------------------------------------------------------------------------
  // 8. BOSS_FROST (Stage 2) — ❄️ 寒霜酒桶领主 (icy-blue yeti, viking horns, frosted oak-and-ice rune keg)
  // --------------------------------------------------------------------------
  function buildBossFrost(H, bodyGroup) {
    const furLightMat = H.makeToonMat(0xdaf6ff);
    const furMidMat = H.makeToonMat(0x7fd6f5);
    const furDeepMat = H.makeToonMat(0x3a86d6);
    const skinMat = H.makeToonMat(0x52a8e8);
    const helmMat = H.makeToonMat(0x6c758c);
    const goldMat = H.makeToonMat(H.PALETTE.gold);
    const hornMat = H.makeToonMat(0xfff6e0);
    const woodMat = H.makeToonMat(0x8f562b);
    const hoopMat = H.makeToonMat(0x4b556b);
    const iceGlowMat = H.makeToonMat(0x4cc9f0, { emissive: 0x4cc9f0, emissiveIntensity: 0.75 });

    // Massive stomping yeti legs
    const legL = new THREE.Group();
    legL.position.set(-0.40, 0.42, 0);
    H.addPart(legL, new THREE.CylinderGeometry(0.24, 0.28, 0.54, 10), furMidMat, [0, -0.10, 0]);
    H.addPart(legL, new THREE.SphereGeometry(0.24, 10, 8), furDeepMat, [0, -0.34, 0.08], [0, 0, 0], [1.05, 0.55, 1.3]);
    bodyGroup.add(legL);

    const legR = new THREE.Group();
    legR.position.set(0.40, 0.42, 0);
    H.addPart(legR, new THREE.CylinderGeometry(0.24, 0.28, 0.54, 10), furMidMat, [0, -0.10, 0]);
    H.addPart(legR, new THREE.SphereGeometry(0.24, 10, 8), furDeepMat, [0, -0.34, 0.08], [0, 0, 0], [1.05, 0.55, 1.3]);
    bodyGroup.add(legR);

    // Broad icy-blue yeti torso & shaggy frost mane
    H.addPart(bodyGroup, new THREE.SphereGeometry(0.76, 16, 14), furMidMat, [0, 1.02, 0], [0, 0, 0], [1.08, 1.02, 0.92]);
    H.addPart(bodyGroup, new THREE.SphereGeometry(0.56, 14, 12), furLightMat, [0, 0.94, 0.34], [0, 0, 0], [1.0, 0.96, 0.65]);
    // Fur shoulder pads + crystalline ice spikes
    H.addPart(bodyGroup, new THREE.SphereGeometry(0.36, 12, 10), furLightMat, [-0.68, 1.36, 0]);
    H.addPart(bodyGroup, new THREE.SphereGeometry(0.36, 12, 10), furLightMat, [0.68, 1.36, 0]);
    H.addPart(bodyGroup, new THREE.ConeGeometry(0.12, 0.38, 6), iceGlowMat, [-0.82, 1.62, 0], [0, 0, 0.35]);
    H.addPart(bodyGroup, new THREE.ConeGeometry(0.12, 0.38, 6), iceGlowMat, [0.82, 1.62, 0], [0, 0, -0.35]);

    // Yeti head with shaggy beard, glowing cyan eyes, and Viking horned helmet!
    const head = new THREE.Group();
    head.position.set(0, 1.72, 0.16);
    H.addPart(head, new THREE.SphereGeometry(0.42, 14, 12), skinMat, [0, 0, 0], [0, 0, 0], [1.06, 0.96, 1.0]);
    // Shaggy ice beard
    H.addPart(head, new THREE.ConeGeometry(0.32, 0.44, 8), furLightMat, [0, -0.32, 0.18], [Math.PI + 0.15, 0, 0]);
    // Glowing frost eyes & fangs
    H.addEyes(head, { x: 0.15, y: 0.04, z: 0.36, r: 0.068, eyeColor: 0x00f5ff, highlight: true });
    H.addPart(head, new THREE.ConeGeometry(0.045, 0.12, 5), hornMat, [-0.11, -0.14, 0.37], [0, 0, -0.15]);
    H.addPart(head, new THREE.ConeGeometry(0.045, 0.12, 5), hornMat, [0.11, -0.14, 0.37], [0, 0, 0.15]);

    // Viking helmet + sweeping curved ivory horns
    H.addPart(head, new THREE.SphereGeometry(0.44, 14, 10, 0, Math.PI * 2, 0, Math.PI * 0.56), helmMat, [0, 0.08, -0.02]);
    H.addPart(head, new THREE.TorusGeometry(0.43, 0.048, 8, 18), goldMat, [0, 0.12, -0.02], [Math.PI / 2, 0, 0]);
    // Left & right curved viking horns
    [-1, 1].forEach(side => {
      const horn = new THREE.Group();
      horn.position.set(side * 0.40, 0.24, -0.02);
      H.addPart(horn, new THREE.CylinderGeometry(0.085, 0.12, 0.26, 8), hornMat, [side * 0.12, 0.06, 0], [0, 0, side * -1.1]);
      H.addPart(horn, new THREE.ConeGeometry(0.085, 0.36, 8), hornMat, [side * 0.28, 0.26, 0.04], [0.15, 0, side * -0.35]);
      head.add(horn);
    });
    bodyGroup.add(head);

    // Muscular arms hoisted upward holding the HUGE frosted oak-and-ice rune keg!
    const armL = new THREE.Group();
    armL.position.set(-0.74, 1.32, 0.08);
    H.addPart(armL, new THREE.CapsuleGeometry(0.18, 0.44, 6, 10), furDeepMat, [-0.04, 0.30, 0.08], [0.25, 0, -0.18]);
    bodyGroup.add(armL);

    const armR = new THREE.Group();
    armR.position.set(0.74, 1.32, 0.08);
    H.addPart(armR, new THREE.CapsuleGeometry(0.18, 0.44, 6, 10), furDeepMat, [0.04, 0.30, 0.08], [0.25, 0, 0.18]);
    bodyGroup.add(armR);

    const kegGroup = new THREE.Group();
    kegGroup.position.set(0, 2.34, 0.22);
    // Giant horizontal oak barrel
    H.addPart(kegGroup, new THREE.CylinderGeometry(0.42, 0.42, 1.28, 14), woodMat, [0, 0, 0], [0, 0, Math.PI / 2]);
    // Steel hoops
    H.addPart(kegGroup, new THREE.TorusGeometry(0.43, 0.04, 8, 18), hoopMat, [-0.42, 0, 0], [0, Math.PI / 2, 0]);
    H.addPart(kegGroup, new THREE.TorusGeometry(0.43, 0.04, 8, 18), hoopMat, [0.42, 0, 0], [0, Math.PI / 2, 0]);
    // Glowing cyan ice rune center band + crystal shards + frost cap
    H.addPart(kegGroup, new THREE.TorusGeometry(0.44, 0.055, 8, 18), iceGlowMat, [0, 0, 0], [0, Math.PI / 2, 0]);
    H.addPart(kegGroup, new THREE.OctahedronGeometry(0.18, 0), iceGlowMat, [0, 0.42, 0.12], [0.3, 0.4, 0]);
    H.addPart(kegGroup, new THREE.ConeGeometry(0.12, 0.36, 6), iceGlowMat, [-0.26, 0.44, 0], [0, 0, 0.25]);
    H.addPart(kegGroup, new THREE.ConeGeometry(0.10, 0.30, 6), iceGlowMat, [0.28, 0.42, -0.05], [0, 0, -0.22]);
    H.addPart(kegGroup, new THREE.SphereGeometry(0.44, 12, 8, 0, Math.PI * 2, 0, Math.PI * 0.45), furLightMat, [0, 0.16, 0], [0, 0, 0], [1.45, 0.65, 0.95]);
    bodyGroup.add(kegGroup);

    return {
      parts: { legL, legR, armL, armR, head, kegGroup },
      barY: 3.16,
      shieldBarY: 3.46,
      shieldTagY: 4.02,
      stunY: 2.94,
      domeRadius: 1.78,
      domeCenterY: 1.32,
      flashDims: [1.05, 1.38, 0.96, 1.32]
    };
  }

  // --------------------------------------------------------------------------
  // 9. BOSS_PALADIN (Stage 3) — ⚔️ 黄金屠龙圣骑士 (radiant gold/white armor, crimson cape, winged helm, kite shield & glowing broadsword)
  // --------------------------------------------------------------------------
  function buildBossPaladin(H, bodyGroup) {
    const whiteArmorMat = H.makeToonMat(0xf8f9fc);
    const goldMat = H.makeToonMat(0xffd166, { emissive: 0xffb703, emissiveIntensity: 0.28 });
    const goldDeepMat = H.makeToonMat(0xd99b26);
    const crimsonMat = H.makeToonMat(0xd62839);
    const visorGlowMat = H.makeBasicMat(0x64e9ff);
    const bladeGlowMat = H.makeToonMat(0x90e0ef, { emissive: 0x4cc9f0, emissiveIntensity: 0.85 });
    const bladeCoreMat = H.makeToonMat(0xfff3b0, { emissive: 0xffd166, emissiveIntensity: 0.9 });

    // Heavy armored greaves
    const legL = new THREE.Group();
    legL.position.set(-0.30, 0.48, 0);
    H.addPart(legL, new THREE.CylinderGeometry(0.18, 0.20, 0.56, 12), whiteArmorMat, [0, -0.10, 0]);
    H.addPart(legL, new THREE.BoxGeometry(0.28, 0.18, 0.38), goldMat, [0, -0.36, 0.06]);
    H.addPart(legL, new THREE.SphereGeometry(0.15, 8, 8), goldMat, [0, 0.06, 0.16]);
    bodyGroup.add(legL);

    const legR = new THREE.Group();
    legR.position.set(0.30, 0.48, 0);
    H.addPart(legR, new THREE.CylinderGeometry(0.18, 0.20, 0.56, 12), whiteArmorMat, [0, -0.10, 0]);
    H.addPart(legR, new THREE.BoxGeometry(0.28, 0.18, 0.38), goldMat, [0, -0.36, 0.06]);
    H.addPart(legR, new THREE.SphereGeometry(0.15, 8, 8), goldMat, [0, 0.06, 0.16]);
    bodyGroup.add(legR);

    // Towering gold-and-white armored torso
    H.addPart(bodyGroup, new THREE.CylinderGeometry(0.56, 0.46, 0.96, 14), whiteArmorMat, [0, 1.06, 0]);
    // Golden breastplate trim & sun emblem
    H.addPart(bodyGroup, new THREE.TorusGeometry(0.52, 0.065, 8, 18), goldMat, [0, 0.64, 0], [Math.PI / 2, 0, 0]);
    H.addPart(bodyGroup, new THREE.TorusGeometry(0.54, 0.065, 8, 18), goldMat, [0, 1.46, 0], [Math.PI / 2, 0, 0]);
    H.addPart(bodyGroup, new THREE.OctahedronGeometry(0.22, 0), goldMat, [0, 1.12, 0.50], [0, 0, 0], [1.1, 1.35, 0.35]);
    H.addPart(bodyGroup, new THREE.SphereGeometry(0.09, 10, 8), crimsonMat, [0, 1.12, 0.56]);
    // Grand golden shoulder pauldrons
    H.addPart(bodyGroup, new THREE.SphereGeometry(0.34, 12, 10), goldMat, [-0.66, 1.42, 0], [0, 0, 0.25], [1.15, 0.92, 1.08]);
    H.addPart(bodyGroup, new THREE.SphereGeometry(0.34, 12, 10), goldMat, [0.66, 1.42, 0], [0, 0, -0.25], [1.15, 0.92, 1.08]);

    // Billowing crimson royal cape (-Z)
    const cape = new THREE.Group();
    cape.position.set(0, 1.48, -0.44);
    H.addPart(cape, new THREE.BoxGeometry(1.06, 1.24, 0.09), crimsonMat, [0, -0.60, -0.06], [0.22, 0, 0]);
    H.addPart(cape, new THREE.BoxGeometry(1.10, 0.14, 0.11), goldMat, [0, -1.16, -0.18], [0.22, 0, 0]);
    bodyGroup.add(cape);

    // Winged golden helm + crimson crest plume + glowing cyan visor
    const head = new THREE.Group();
    head.position.set(0, 1.82, 0.02);
    H.addPart(head, new THREE.CylinderGeometry(0.34, 0.36, 0.48, 14), goldMat, [0, 0, 0]);
    H.addPart(head, new THREE.SphereGeometry(0.34, 14, 10, 0, Math.PI * 2, 0, Math.PI * 0.52), goldMat, [0, 0.22, 0]);
    H.addPart(head, new THREE.BoxGeometry(0.42, 0.09, 0.08), H.makeToonMat(0x1b1528), [0, 0.04, 0.32]);
    H.addPart(head, new THREE.BoxGeometry(0.34, 0.055, 0.09), visorGlowMat, [0, 0.04, 0.33], [0, 0, 0], [1, 1, 1], false);
    // Tall crimson plume crest
    H.addPart(head, new THREE.CapsuleGeometry(0.11, 0.34, 6, 10), crimsonMat, [0, 0.44, -0.10], [-0.55, 0, 0]);
    // Swept helmet wings!
    const wingL = new THREE.Group();
    wingL.position.set(-0.36, 0.14, -0.04);
    H.addPart(wingL, new THREE.BoxGeometry(0.48, 0.14, 0.06), whiteArmorMat, [-0.18, 0.12, -0.08], [0, 0.35, 0.45]);
    H.addPart(wingL, new THREE.BoxGeometry(0.38, 0.12, 0.06), goldMat, [-0.16, 0.26, -0.12], [0, 0.35, 0.62]);
    head.add(wingL);

    const wingR = new THREE.Group();
    wingR.position.set(0.36, 0.14, -0.04);
    H.addPart(wingR, new THREE.BoxGeometry(0.48, 0.14, 0.06), whiteArmorMat, [0.18, 0.12, -0.08], [0, -0.35, -0.45]);
    H.addPart(wingR, new THREE.BoxGeometry(0.38, 0.12, 0.06), goldMat, [0.16, 0.26, -0.12], [0, -0.35, -0.62]);
    head.add(wingR);
    bodyGroup.add(head);

    // Left arm + broad radiant kite shield
    const armL = new THREE.Group();
    armL.position.set(-0.68, 1.24, 0.14);
    const shield = new THREE.Group();
    shield.position.set(-0.18, -0.18, 0.26);
    shield.rotation.set(0, 0.38, 0);
    H.addPart(shield, new THREE.BoxGeometry(0.14, 0.86, 0.66), goldMat, [0, 0.06, 0]);
    H.addPart(shield, new THREE.ConeGeometry(0.36, 0.46, 4), goldMat, [0, -0.56, 0], [Math.PI, Math.PI / 4, 0], [0.28, 1, 1.28]);
    H.addPart(shield, new THREE.BoxGeometry(0.16, 0.72, 0.52), whiteArmorMat, [-0.01, 0.06, 0]);
    H.addPart(shield, new THREE.BoxGeometry(0.18, 0.56, 0.10), goldDeepMat, [-0.02, 0.04, 0]);
    H.addPart(shield, new THREE.BoxGeometry(0.18, 0.10, 0.40), goldDeepMat, [-0.02, 0.14, 0]);
    armL.add(shield);
    bodyGroup.add(armL);

    // Right arm + towering glowing broadsword!
    const armR = new THREE.Group();
    armR.position.set(0.68, 1.24, 0.12);
    H.addPart(armR, new THREE.CapsuleGeometry(0.13, 0.34, 6, 8), whiteArmorMat, [0.06, -0.16, 0.08], [-0.55, 0, -0.1]);

    const sword = new THREE.Group();
    sword.position.set(0.12, -0.26, 0.30);
    sword.rotation.set(0.55, 0, -0.08);
    // Grip, pommel & winged golden crossguard
    H.addPart(sword, new THREE.CylinderGeometry(0.055, 0.055, 0.34, 8), crimsonMat, [0, -0.14, 0]);
    H.addPart(sword, new THREE.SphereGeometry(0.09, 8, 8), goldMat, [0, -0.32, 0]);
    H.addPart(sword, new THREE.BoxGeometry(0.52, 0.11, 0.12), goldMat, [0, 0.04, 0]);
    // Luminous broadsword blade
    H.addPart(sword, new THREE.BoxGeometry(0.20, 1.32, 0.06), bladeGlowMat, [0, 0.74, 0]);
    H.addPart(sword, new THREE.BoxGeometry(0.08, 1.24, 0.08), bladeCoreMat, [0, 0.72, 0]);
    H.addPart(sword, new THREE.ConeGeometry(0.14, 0.34, 4), bladeGlowMat, [0, 1.56, 0], [0, Math.PI / 4, 0], [1.0, 1.0, 0.38]);
    armR.add(sword);
    bodyGroup.add(armR);

    return {
      parts: { legL, legR, armL, armR, head, cape, wingL, wingR, shield, sword },
      barY: 3.12,
      shieldBarY: 3.44,
      shieldTagY: 4.00,
      stunY: 2.72,
      domeRadius: 1.84,
      domeCenterY: 1.34,
      flashDims: [1.08, 1.44, 0.96, 1.32]
    };
  }

  // --------------------------------------------------------------------------
  // Factory: createEnemyMesh(kind)
  // --------------------------------------------------------------------------
  function createEnemyMesh(kind) {
    const H = getHelpers();
    const spec = ENEMY_SPECS[kind] || ENEMY_SPECS.grunt;
    const isBoss = Boolean(spec.isBoss);

    const root = new THREE.Group();
    root.name = `enemy_${spec.id}`;

    // Soft ground shadow
    const shadowRadius = isBoss ? spec.r * 1.15 : spec.r * 1.08;
    const shadow = H.makeShadowBlob(shadowRadius, spec.flying ? 0.22 : 0.30);
    root.add(shadow);

    // Body group (animated for waddle/float/hit-flash bounce; faces +Z locally)
    const bodyGroup = new THREE.Group();
    root.add(bodyGroup);

    let built;
    switch (spec.id) {
      case "knight":
        built = buildKnight(H, bodyGroup);
        break;
      case "arson":
        built = buildArson(H, bodyGroup);
        break;
      case "poacher":
        built = buildPoacher(H, bodyGroup);
        break;
      case "balloon":
        built = buildBalloon(H, bodyGroup);
        break;
      case "boar":
        built = buildBoar(H, bodyGroup);
        break;
      case "boss":
        built = buildBossCrab(H, bodyGroup);
        break;
      case "boss_frost":
        built = buildBossFrost(H, bodyGroup);
        break;
      case "boss_paladin":
        built = buildBossPaladin(H, bodyGroup);
        break;
      case "grunt":
      default:
        built = buildGrunt(H, bodyGroup);
        break;
    }

    // Non-mutating hit-flash aura shell
    const [fx, fy, fz, fCenterY] = built.flashDims;
    const hitFlashShell = makeHitFlashShell(H, fx, fy, fz, fCenterY);
    bodyGroup.add(hitFlashShell);

    // Status rings on the ground
    const ringR = isBoss ? spec.r * 1.12 : spec.r * 1.15;
    const acidRing = H.makeRing(ringR * 0.84, ringR * 1.06, 0x7bf128, 0.88);
    acidRing.position.y = 0.055;
    acidRing.visible = false;
    root.add(acidRing);

    const slowRing = H.makeRing(ringR * 0.94, ringR * 1.16, 0x4cc9f0, 0.88);
    slowRing.position.y = 0.065;
    slowRing.visible = false;
    root.add(slowRing);

    const vulnerableRing = makeVulnerableRing(H, ringR);
    root.add(vulnerableRing);

    // 3 orbiting golden stun stars
    const stunGroup = makeStunGroup(H, isBoss ? 0.72 : 0.42);
    stunGroup.position.y = built.stunY;
    root.add(stunGroup);

    // Counter-rotated UI group so 3D HP & Shield bars never turn edge-on when enemy rotates!
    const uiGroup = new THREE.Group();
    root.add(uiGroup);

    const hpBar = H.make3DBar(isBoss ? 2.4 : 1.15, isBoss ? 0.22 : 0.14, 0x80ed99);
    hpBar.position.set(0, built.barY, 0);
    hpBar.rotation.x = -0.55;
    uiGroup.add(hpBar);

    // Boss Co-op Shield Dome + Shield Bar + Billboard Tag
    let coopShieldDome = null;
    let shieldBar = null;
    let shieldTag = null;
    let shieldTagBaseY = 0;

    if (isBoss) {
      coopShieldDome = makeCoopShieldDome(H, built.domeRadius, built.domeCenterY);
      root.add(coopShieldDome);

      shieldBar = H.make3DBar(2.4, 0.18, 0x4cc9f0);
      shieldBar.position.set(0, built.shieldBarY, 0);
      shieldBar.rotation.x = -0.55;
      shieldBar.visible = false;
      uiGroup.add(shieldBar);

      shieldTagBaseY = built.shieldTagY;
      shieldTag = makeBossShieldTag("🛡️ 双人破盾! 敲双钟/合体弹!", "#1e1b4b", "#ffe66d", "#4cc9f0");
      shieldTag.position.set(0, shieldTagBaseY, 0);
      shieldTag.visible = false;
      uiGroup.add(shieldTag);
    }

    root.userData.kind = spec.id;
    root.userData.spec = spec;
    root.userData.rig = {
      bodyGroup,
      uiGroup,
      shadow,
      hpBar,
      stunGroup,
      acidRing,
      slowRing,
      vulnerableRing,
      coopShieldDome,
      shieldBar,
      shieldTag,
      shieldTagBaseY,
      hitFlashShell,
      parts: built.parts
    };

    return root;
  }

  // Shortest-angle lerp helper for smooth facing rotation
  function lerpAngle(current, target, alpha) {
    let diff = ((target - current + Math.PI * 3) % (Math.PI * 2)) - Math.PI;
    return current + diff * Math.min(1, alpha);
  }

  // --------------------------------------------------------------------------
  // Animation updater: animateEnemyMesh(mesh, enemy, dt, time)
  // --------------------------------------------------------------------------
  function animateEnemyMesh(mesh, enemy, dt, time) {
    if (!mesh || !mesh.userData || !mesh.userData.rig) return;
    const rig = mesh.userData.rig;
    const spec = mesh.userData.spec || ENEMY_SPECS.grunt;
    const parts = rig.parts || {};
    const safeDt = Math.min(0.1, Math.max(0, typeof dt === "number" ? dt : 0.016));
    const t = typeof time === "number" ? time : performance.now() * 0.001;
    const e = enemy || {};
    const kind = e.kind || mesh.userData.kind || spec.id;

    // 1. Facing Yaw (+Z forward => Math.atan2(dx, dz)), including Poacher fleeing turn
    const isFleeing = Boolean(
      e.fleeing || e.isFleeing || e.state === "flee" || e.state === "fleeing" || e.escaped
    );

    let dirX = 0;
    let dirZ = 0;
    let hasDir = false;

    if (typeof e.vx === "number" && typeof e.vz === "number" && (e.vx * e.vx + e.vz * e.vz) > 1e-4) {
      dirX = e.vx;
      dirZ = e.vz;
      hasDir = true;
    } else if (typeof e.dx === "number" && typeof e.dz === "number" && (e.dx * e.dx + e.dz * e.dz) > 1e-4) {
      dirX = e.dx;
      dirZ = e.dz;
      hasDir = true;
    } else {
      const curX = typeof e.x === "number" ? e.x : mesh.position.x;
      const curZ = typeof e.z === "number" ? e.z : mesh.position.z;
      if (typeof mesh.userData._prevX === "number" && typeof mesh.userData._prevZ === "number") {
        const px = curX - mesh.userData._prevX;
        const pz = curZ - mesh.userData._prevZ;
        if (px * px + pz * pz > 1e-6) {
          dirX = px;
          dirZ = pz;
          hasDir = true;
        }
      }
      mesh.userData._prevX = curX;
      mesh.userData._prevZ = curZ;
    }

    if (hasDir) {
      const targetYaw = Math.atan2(dirX, dirZ);
      mesh.rotation.y = lerpAngle(mesh.rotation.y, targetYaw, safeDt * 14);
    } else if (typeof e.yaw === "number") {
      const targetYaw = kind === "poacher" && isFleeing ? e.yaw + Math.PI : e.yaw;
      mesh.rotation.y = lerpAngle(mesh.rotation.y, targetYaw, safeDt * 14);
    } else if (typeof e.angle === "number") {
      const targetYaw = kind === "poacher" && isFleeing ? e.angle + Math.PI : e.angle;
      mesh.rotation.y = lerpAngle(mesh.rotation.y, targetYaw, safeDt * 14);
    } else if (kind === "poacher" && isFleeing && !mesh.userData._fleeFlipped) {
      mesh.rotation.y += Math.PI;
      mesh.userData._fleeFlipped = true;
    }

    // Keep 3D UI bars always facing the 2.5D camera (+Z world)
    if (rig.uiGroup) {
      rig.uiGroup.rotation.y = -mesh.rotation.y;
    }

    // 2. Status timers & rings
    const stunned = (e.stunTimer || 0) > 0;
    const slowed = (e.slowTimer || 0) > 0;
    const acid = (e.acidTimer || 0) > 0;
    const vulnerable = (e.vulnTimer || e.vulnerableTimer || 0) > 0;

    if (rig.stunGroup) {
      rig.stunGroup.visible = stunned;
      if (stunned) {
        rig.stunGroup.rotation.y = t * 4.4;
        const stars = rig.stunGroup.userData.stars || [];
        for (let i = 0; i < stars.length; i++) {
          stars[i].position.y = Math.sin(t * 7 + i * 2.1) * 0.07;
          stars[i].rotation.y = t * 5;
        }
      }
    }

    if (rig.acidRing) {
      rig.acidRing.visible = acid;
      if (acid) {
        const s = 1 + Math.sin(t * 7.5) * 0.08;
        rig.acidRing.scale.set(s, 1, s);
        rig.acidRing.rotation.y = t * 1.8;
      }
    }

    if (rig.slowRing) {
      rig.slowRing.visible = slowed;
      if (slowed) {
        const s = 1 + Math.sin(t * 4.5) * 0.06;
        rig.slowRing.scale.set(s, 1, s);
        rig.slowRing.rotation.y = -t * 1.4;
      }
    }

    if (rig.vulnerableRing) {
      rig.vulnerableRing.visible = vulnerable;
      if (vulnerable) {
        const pulse = 1.06 + Math.sin(t * 12) * 0.14;
        rig.vulnerableRing.scale.set(pulse, 1, pulse);
        rig.vulnerableRing.rotation.y = t * 3.4;
      }
    }

    // 3. HP Bar
    const maxHp = e.maxHp || spec.hp || 100;
    const hp = typeof e.hp === "number" ? e.hp : maxHp;
    const hpRatio = Math.max(0, Math.min(1, hp / maxHp));
    if (rig.hpBar) {
      rig.hpBar.visible = hp > 0;
      const barHex = hpRatio > 0.55 ? 0x80ed99 : hpRatio > 0.28 ? 0xffd166 : 0xff4d6d;
      rig.hpBar.userData.setRatio(hpRatio, barHex);
    }

    // 4. Boss Co-op Shield Dome, Bar & Tag
    if (spec.isBoss && rig.coopShieldDome) {
      const shieldHp = typeof e.coopShieldHp === "number" ? e.coopShieldHp : 0;
      const shieldMax = e.coopShieldMax || spec.coopShieldMax || 260;
      const shieldActive = shieldHp > 0;

      rig.coopShieldDome.visible = shieldActive;
      if (rig.shieldBar) rig.shieldBar.visible = shieldActive;
      if (rig.shieldTag) rig.shieldTag.visible = shieldActive;

      if (shieldActive) {
        const d = rig.coopShieldDome.userData;
        const pulse = 1 + Math.sin(t * 4.5) * 0.032;
        rig.coopShieldDome.scale.set(pulse, pulse, pulse);
        if (d.shell) d.shell.rotation.y += safeDt * 0.55;
        if (d.wire) d.wire.rotation.y -= safeDt * 0.42;
        if (d.ringA) {
          d.ringA.rotation.z += safeDt * 2.1;
          d.ringA.rotation.y += safeDt * 1.2;
        }
        if (d.ringB) {
          d.ringB.rotation.z -= safeDt * 1.8;
          d.ringB.rotation.x += safeDt * 1.1;
        }
        const sRatio = Math.max(0, Math.min(1, shieldHp / shieldMax));
        if (rig.shieldBar) {
          const sHex = sRatio < 0.3 && Math.sin(t * 14) > 0 ? 0xffd166 : 0x4cc9f0;
          rig.shieldBar.userData.setRatio(sRatio, sHex);
        }
        if (rig.shieldTag) {
          rig.shieldTag.position.y = rig.shieldTagBaseY + Math.sin(t * 3.8) * 0.07;
        }
      }
    }

    // 5. Character-specific locomotion & idle animations
    const phaseOffset = typeof e.animSeed === "number" ? e.animSeed : (mesh.id % 17) * 0.7;
    let cadence = spec.isBoss ? 5.2 : 9.2;
    if (kind === "boar") cadence = 14.5;
    if (kind === "poacher") cadence = isFleeing ? 15.5 : 11.2;
    if (kind === "knight") cadence = 6.8;
    if (slowed) cadence *= 0.48;
    if (stunned) cadence *= 0.15;

    const cycle = t * cadence + phaseOffset;
    const swing = Math.sin(cycle);
    const bounce = Math.abs(Math.sin(cycle));

    // Reset default body transforms
    rig.bodyGroup.position.set(0, 0, 0);
    rig.bodyGroup.rotation.set(0, 0, 0);

    if (stunned) {
      // Dizzy wobble
      rig.bodyGroup.rotation.z = Math.sin(t * 9.5 + phaseOffset) * 0.15;
      rig.bodyGroup.rotation.x = Math.cos(t * 8.0 + phaseOffset) * 0.08;
    } else if (kind === "balloon") {
      // Airy floating & gentle sway
      const bob = Math.sin(t * 2.8 + phaseOffset) * 0.18;
      rig.bodyGroup.position.y = bob;
      rig.bodyGroup.rotation.z = Math.sin(t * 1.9 + phaseOffset) * 0.09;
      rig.bodyGroup.rotation.x = Math.cos(t * 1.6 + phaseOffset) * 0.06;
      if (rig.shadow) {
        const shScale = 1 - bob * 0.35;
        rig.shadow.scale.set(shScale, 1, shScale);
      }
      if (parts.burnerFlame) {
        const fl = 0.85 + Math.sin(t * 22) * 0.22;
        parts.burnerFlame.scale.set(1, fl, 1);
      }
      if (parts.pilot) {
        parts.pilot.rotation.y = Math.sin(t * 2.4 + phaseOffset) * 0.28;
      }
    } else if (kind === "boar") {
      // Fast charging gallop + fierce head-butt bob
      rig.bodyGroup.position.y = bounce * 0.12;
      rig.bodyGroup.rotation.x = 0.06 + Math.sin(cycle) * 0.07;
      if (parts.legFL) parts.legFL.rotation.x = swing * 0.72;
      if (parts.legFR) parts.legFR.rotation.x = swing * 0.72 - 0.18;
      if (parts.legBL) parts.legBL.rotation.x = -swing * 0.72;
      if (parts.legBR) parts.legBR.rotation.x = -swing * 0.72 + 0.18;
      if (parts.head) parts.head.rotation.x = Math.sin(cycle) * 0.10;
    } else if (kind === "boss") {
      // Giant crab scuttle + rhythmic claw-snapping!
      rig.bodyGroup.position.y = bounce * 0.09;
      rig.bodyGroup.rotation.z = swing * 0.075;
      const snap = Math.max(0, Math.sin(t * 5.2 + phaseOffset));
      if (parts.clawL) {
        parts.clawL.rotation.y = -0.15 + Math.sin(t * 3.1 + phaseOffset) * 0.22;
        parts.clawL.rotation.x = -0.08 + Math.cos(t * 3.1 + phaseOffset) * 0.12;
      }
      if (parts.clawR) {
        parts.clawR.rotation.y = 0.15 - Math.sin(t * 3.1 + phaseOffset + 0.8) * 0.22;
        parts.clawR.rotation.x = -0.08 + Math.cos(t * 3.1 + phaseOffset + 0.8) * 0.12;
      }
      if (parts.pincerL) parts.pincerL.rotation.x = snap * 0.48;
      if (parts.pincerR) parts.pincerR.rotation.x = Math.max(0, Math.sin(t * 5.2 + phaseOffset + 1.2)) * 0.48;
      if (parts.eyeStalkL) parts.eyeStalkL.rotation.z = Math.sin(t * 4.0) * 0.10;
      if (parts.eyeStalkR) parts.eyeStalkR.rotation.z = -Math.sin(t * 4.0) * 0.10;
      if (parts.crabLegs) {
        for (let i = 0; i < parts.crabLegs.length; i++) {
          const cl = parts.crabLegs[i];
          const phase = cycle * 1.4 + cl.idx * 1.5 + (cl.side > 0 ? Math.PI : 0);
          cl.group.rotation.z = Math.sin(phase) * 0.24;
          cl.group.rotation.y = Math.cos(phase) * 0.16;
        }
      }
    } else if (kind === "boss_frost") {
      // Heavy yeti stomp + hoisting keg sway
      rig.bodyGroup.position.y = bounce * 0.12;
      rig.bodyGroup.rotation.z = swing * 0.085;
      if (parts.legL) parts.legL.rotation.x = swing * 0.46;
      if (parts.legR) parts.legR.rotation.x = -swing * 0.46;
      if (parts.kegGroup) {
        parts.kegGroup.position.y = 2.34 + Math.sin(cycle * 2) * 0.06;
        parts.kegGroup.rotation.z = Math.sin(t * 2.6 + phaseOffset) * 0.11;
      }
      if (parts.head) parts.head.rotation.y = Math.sin(t * 2.2 + phaseOffset) * 0.14;
    } else if (kind === "boss_paladin") {
      // Majestic armored march + billowing cape + glowing sword poise
      rig.bodyGroup.position.y = bounce * 0.09;
      rig.bodyGroup.rotation.z = swing * 0.055;
      if (parts.legL) parts.legL.rotation.x = swing * 0.42;
      if (parts.legR) parts.legR.rotation.x = -swing * 0.42;
      if (parts.armL) parts.armL.rotation.x = -swing * 0.20;
      if (parts.armR) parts.armR.rotation.x = swing * 0.28 - 0.12;
      if (parts.cape) parts.cape.rotation.x = 0.14 + Math.sin(t * 4.5 + phaseOffset) * 0.12;
      if (parts.wingL) parts.wingL.rotation.z = Math.sin(t * 3.8) * 0.08;
      if (parts.wingR) parts.wingR.rotation.z = -Math.sin(t * 3.8) * 0.08;
    } else {
      // Chunky Nintendo bipedal waddle (grunt, knight, arson, poacher)
      const waddleAmp = kind === "knight" ? 0.075 : 0.12;
      rig.bodyGroup.position.y = bounce * (kind === "knight" ? 0.08 : 0.12);
      rig.bodyGroup.rotation.z = swing * waddleAmp;
      if (parts.legL) parts.legL.rotation.x = swing * 0.58;
      if (parts.legR) parts.legR.rotation.x = -swing * 0.58;
      if (parts.armL) parts.armL.rotation.x = -swing * 0.48;
      if (parts.armR) parts.armR.rotation.x = swing * 0.48;

      if (kind === "poacher") {
        // Extra frantic lean & bouncing sack when fleeing!
        if (isFleeing) {
          rig.bodyGroup.rotation.x = 0.24;
          if (parts.head) parts.head.rotation.y = Math.sin(t * 9.0) * 0.38;
          if (parts.sack) {
            parts.sack.scale.set(1.16, 1.16, 1.16);
            parts.sack.position.y = 0.70 + bounce * 0.12;
            parts.sack.rotation.z = -0.12 + swing * 0.22;
          }
        } else if (parts.sack) {
          parts.sack.scale.set(1, 1, 1);
          parts.sack.position.y = 0.68 + bounce * 0.06;
          parts.sack.rotation.z = -0.12 + swing * 0.10;
        }
      }
    }

    // Flickering torch flame for arson imp (even while stunned!)
    if (parts.flameGroup) {
      const f1 = 0.88 + Math.sin(t * 24 + phaseOffset) * 0.22;
      const f2 = 0.90 + Math.cos(t * 19 + phaseOffset) * 0.18;
      if (parts.flameOuter) parts.flameOuter.scale.set(f2, f1, f2);
      if (parts.flameInner) parts.flameInner.scale.set(f1, f2 * 1.08, f1);
      if (parts.flameSpark) {
        parts.flameSpark.position.y = 0.34 + ((t * 1.4 + phaseOffset) % 0.26);
        parts.flameSpark.position.x = Math.sin(t * 16) * 0.07;
      }
    }

    // 6. Crisp Hit-Flash (scale pop + translucent white-gold shell; never mutates shared mats!)
    const hitFlash = e.hitFlash || 0;
    if (hitFlash > 0) {
      const f = Math.min(1, hitFlash * 5.5);
      rig.bodyGroup.scale.set(1 + f * 0.16, 1 - f * 0.06, 1 + f * 0.16);
      if (rig.hitFlashShell) {
        rig.hitFlashShell.visible = true;
        rig.hitFlashShell.material.opacity = 0.22 + f * 0.44;
      }
    } else {
      rig.bodyGroup.scale.set(1, 1, 1);
      if (rig.hitFlashShell) {
        rig.hitFlashShell.visible = false;
      }
    }
  }

  return {
    ENEMY_SPECS,
    createEnemyMesh,
    animateEnemyMesh
  };
})();
