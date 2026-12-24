/* ============================================================================
 * OverRushed v1.0 — Nintendo 2.5D Toybox Toon Shading & Procedural 3D Utilities
 * Shared by Maps, Heroes, Critters, Enemies & Core Engine (Zero external textures!)
 * ============================================================================ */

window.OverRushed3D = (() => {
  "use strict";

  const PALETTE = {
    ink: 0x241634,
    grassLight: 0x73d45a,
    grassMid: 0x56b847,
    grassDark: 0x3b8c3b,
    dirtRoad: 0xe6b87d,
    dirtEdge: 0xc28a52,
    woodLight: 0xd99b56,
    woodDark: 0x8f562b,
    stoneLight: 0xd5d9e2,
    stoneMid: 0x9aa3b5,
    stoneDark: 0x5c6478,
    waterTop: 0x38d0f2,
    waterDeep: 0x168aad,
    lavaBright: 0xffb703,
    lavaCore: 0xff4d2e,
    iceLight: 0xd8f8ff,
    iceMid: 0x7de0f5,
    canyonLight: 0xe88b55,
    canyonMid: 0xc76238,
    canyonDark: 0x7c3622,
    gold: 0xffd166,
    pinkSakura: 0xfac8dc,
    pinkSakuraShade: 0xe89eb9,
    purpleMagic: 0x9d4edd,
    cyanGlow: 0x4cc9f0,
    crimson: 0xe63946
  };

  let toonGradientMap = null;
  const matCache = new Map();

  function getToonGradient() {
    if (toonGradientMap) return toonGradientMap;
    // Punchy 4-step Nintendo clay/storybook shading ramp (rich shadows, zero chalk washout!)
    const data = new Uint8Array([
      88,  88,  112, 255,
      148, 148, 168, 255,
      210, 210, 222, 255,
      255, 255, 255, 255
    ]);
    const tex = new THREE.DataTexture(data, 4, 1, THREE.RGBAFormat);
    tex.minFilter = THREE.NearestFilter;
    tex.magFilter = THREE.NearestFilter;
    tex.generateMipmaps = false;
    tex.needsUpdate = true;
    toonGradientMap = tex;
    return tex;
  }

  // Procedural Nintendo Storybook Painted Surface Textures (zero external PNGs, zero Z-fighting!)
  const texCache = new Map();
  function makeSurfaceTexture(kind, repX = 4, repY = 4) {
    const key = `${kind}_${repX}_${repY}`;
    if (texCache.has(key)) return texCache.get(key);
    const c = document.createElement("canvas");
    c.width = 256;
    c.height = 256;
    const ctx = c.getContext("2d");

    if (kind === "grass") {
      ctx.fillStyle = "#5cc950";
      ctx.fillRect(0, 0, 256, 256);
      // Soft Nintendo checkered meadow tiles
      ctx.fillStyle = "#4db844";
      ctx.fillRect(0, 0, 128, 128);
      ctx.fillRect(128, 128, 128, 128);
      // Tiny grass blades & clover specks
      ctx.fillStyle = "#7be06b";
      for (let i = 0; i < 36; i++) {
        const x = (i * 73) % 244 + 6, y = (i * 47) % 244 + 6;
        ctx.fillRect(x, y, 5, 10);
        ctx.fillRect(x + 6, y + 3, 4, 7);
      }
      ctx.strokeStyle = "rgba(36, 94, 42, 0.22)";
      ctx.lineWidth = 3;
      ctx.strokeRect(1.5, 1.5, 253, 253);
    } else if (kind === "ice") {
      ctx.fillStyle = "#79d0eb";
      ctx.fillRect(0, 0, 256, 256);
      ctx.fillStyle = "#62bde0";
      ctx.fillRect(0, 0, 128, 128);
      ctx.fillRect(128, 128, 128, 128);
      // Crisp frosty flagstone seams & diamond glints
      ctx.strokeStyle = "#3c8db3";
      ctx.lineWidth = 4;
      ctx.strokeRect(2, 2, 124, 124);
      ctx.strokeRect(130, 2, 124, 124);
      ctx.strokeRect(2, 130, 124, 124);
      ctx.strokeRect(130, 130, 124, 124);
      ctx.strokeStyle = "rgba(255, 255, 255, 0.55)";
      ctx.lineWidth = 4;
      ctx.beginPath();
      ctx.moveTo(22, 46); ctx.lineTo(54, 18);
      ctx.moveTo(156, 184); ctx.lineTo(192, 152);
      ctx.stroke();
    } else if (kind === "wood") {
      ctx.fillStyle = "#b87640";
      ctx.fillRect(0, 0, 256, 256);
      for (let row = 0; row < 4; row++) {
        const y = row * 64;
        ctx.fillStyle = row % 2 === 0 ? "#c68349" : "#aa6a36";
        ctx.fillRect(0, y + 2, 256, 60);
        ctx.fillStyle = "rgba(74, 38, 16, 0.45)";
        ctx.fillRect(0, y, 256, 4);
        const splitX = row % 2 === 0 ? 128 : 64;
        ctx.fillRect(splitX, y, 4, 64);
        ctx.fillStyle = "rgba(255, 224, 178, 0.18)";
        ctx.fillRect(8, y + 12, 100, 6);
        ctx.fillRect(142, y + 36, 95, 5);
      }
    } else if (kind === "canyon") {
      ctx.fillStyle = "#d97b43";
      ctx.fillRect(0, 0, 256, 256);
      ctx.fillStyle = "#c46633";
      ctx.fillRect(0, 0, 128, 128);
      ctx.fillRect(128, 128, 128, 128);
      ctx.strokeStyle = "rgba(105, 42, 20, 0.35)";
      ctx.lineWidth = 4;
      ctx.strokeRect(2, 2, 124, 124);
      ctx.strokeRect(130, 130, 124, 124);
      ctx.fillStyle = "#ebb07a";
      for (let i = 0; i < 20; i++) {
        ctx.beginPath();
        ctx.arc((i * 83) % 240 + 8, (i * 59) % 240 + 8, 4 + (i % 3), 0, Math.PI * 2);
        ctx.fill();
      }
    } else if (kind === "road_dirt") {
      ctx.fillStyle = "#c9955d";
      ctx.fillRect(0, 0, 256, 256);
      // Chunky Nintendo cobblestone road stones
      for (let r = 0; r < 4; r++) {
        for (let col = 0; col < 4; col++) {
          const ox = col * 64 + (r % 2 === 0 ? 6 : 22);
          const oy = r * 64 + 8;
          ctx.fillStyle = (r + col) % 2 === 0 ? "#dfb17a" : "#d4a167";
          ctx.strokeStyle = "#8c5b32";
          ctx.lineWidth = 3.5;
          ctx.beginPath();
          ctx.roundRect(ox % 220, oy, 48, 44, 12);
          ctx.fill();
          ctx.stroke();
        }
      }
    } else if (kind === "road_stone") {
      ctx.fillStyle = "#5c6078";
      ctx.fillRect(0, 0, 256, 256);
      for (let r = 0; r < 4; r++) {
        for (let col = 0; col < 4; col++) {
          const ox = col * 64 + (r % 2 === 0 ? 6 : 22);
          const oy = r * 64 + 8;
          ctx.fillStyle = (r + col) % 2 === 0 ? "#7a809c" : "#6c728c";
          ctx.strokeStyle = "#34374a";
          ctx.lineWidth = 3.5;
          ctx.beginPath();
          ctx.roundRect(ox % 220, oy, 48, 44, 10);
          ctx.fill();
          ctx.stroke();
        }
      }
    } else if (kind === "water") {
      ctx.fillStyle = "#1996c2";
      ctx.fillRect(0, 0, 256, 256);
      ctx.strokeStyle = "rgba(144, 232, 255, 0.45)";
      ctx.lineWidth = 8;
      ctx.lineCap = "round";
      for (let y = 24; y < 256; y += 52) {
        ctx.beginPath();
        ctx.moveTo(16, y);
        ctx.quadraticCurveTo(64, y - 14, 128, y);
        ctx.quadraticCurveTo(192, y + 14, 240, y);
        ctx.stroke();
      }
    } else if (kind === "lava") {
      ctx.fillStyle = "#6e1414";
      ctx.fillRect(0, 0, 256, 256);
      // Dark volcanic crust islands + fiery orange-gold magma rivers
      ctx.strokeStyle = "#ff5a1f";
      ctx.lineWidth = 18;
      ctx.beginPath();
      ctx.moveTo(0, 64); ctx.bezierCurveTo(80, 20, 170, 110, 256, 64);
      ctx.moveTo(0, 192); ctx.bezierCurveTo(90, 235, 165, 145, 256, 192);
      ctx.moveTo(128, 0); ctx.bezierCurveTo(160, 90, 96, 166, 128, 256);
      ctx.stroke();
      ctx.strokeStyle = "#ffb703";
      ctx.lineWidth = 7;
      ctx.stroke();
    }

    const tex = new THREE.CanvasTexture(c);
    tex.wrapS = THREE.RepeatWrapping;
    tex.wrapT = THREE.RepeatWrapping;
    tex.repeat.set(repX, repY);
    tex.anisotropy = 8;
    tex.needsUpdate = true;
    texCache.set(key, tex);
    return tex;
  }

  function makeToonMat(color, opts = {}) {
    const {
      emissive = 0x000000,
      emissiveIntensity = 0,
      transparent = false,
      opacity = 1,
      side = THREE.FrontSide,
      map = null,
      polygonOffset = false,
      depthWrite = true,
      unique = false
    } = opts;
    const key = `${color}_${emissive}_${emissiveIntensity}_${transparent}_${opacity}_${side}_${map ? map.uuid : 0}_${polygonOffset}_${depthWrite}`;
    if (!unique && matCache.has(key)) return matCache.get(key);
    const mat = new THREE.MeshToonMaterial({
      color,
      gradientMap: getToonGradient(),
      emissive,
      emissiveIntensity,
      transparent,
      opacity,
      side,
      map,
      depthWrite,
      polygonOffset,
      polygonOffsetFactor: polygonOffset ? -1 : 0,
      polygonOffsetUnits: polygonOffset ? -1 : 0
    });
    if (!unique) matCache.set(key, mat);
    return mat;
  }

  function makeBasicMat(color, opts = {}) {
    return new THREE.MeshBasicMaterial({ color, ...opts });
  }

  function addPart(parent, geo, mat, pos = [0, 0, 0], rot = [0, 0, 0], scale = [1, 1, 1], castShadow = true) {
    const mesh = new THREE.Mesh(geo, mat);
    mesh.position.set(pos[0], pos[1], pos[2]);
    mesh.rotation.set(rot[0], rot[1], rot[2]);
    mesh.scale.set(scale[0], scale[1], scale[2]);
    mesh.castShadow = castShadow;
    mesh.receiveShadow = true;
    parent.add(mesh);
    return mesh;
  }

  function addEyes(headGroup, opts = {}) {
    const {
      x = 0.16, y = 0.05, z = 0.38,
      r = 0.068,
      eyeColor = 0x1e1326,
      highlight = true,
      cheekColor = null,
      cheekY = -0.05,
      cheekX = 0.25
    } = opts;
    const eyeGeo = new THREE.SphereGeometry(r, 12, 10);
    const eyeMat = makeToonMat(eyeColor);
    const hiGeo = new THREE.SphereGeometry(r * 0.38, 8, 8);
    const hiMat = makeBasicMat(0xffffff);

    [-1, 1].forEach(side => {
      addPart(headGroup, eyeGeo, eyeMat, [side * x, y, z], [0, 0, 0], [1, 1.15, 0.75], false);
      if (highlight) {
        addPart(headGroup, hiGeo, hiMat, [side * x + r * 0.25, y + r * 0.35, z + r * 0.65], [0, 0, 0], [1, 1, 1], false);
      }
      if (cheekColor !== null) {
        const chGeo = new THREE.SphereGeometry(r * 1.05, 10, 8);
        addPart(headGroup, chGeo, makeToonMat(cheekColor), [side * cheekX, cheekY, z - 0.03], [0, 0, 0], [1.2, 0.72, 0.45], false);
      }
    });
  }

  function makeShadowBlob(radius = 0.65, opacity = 0.28) {
    const geo = new THREE.CircleGeometry(radius, 20);
    geo.rotateX(-Math.PI / 2);
    const mat = new THREE.MeshBasicMaterial({
      color: 0x180e26,
      transparent: true,
      opacity,
      depthWrite: false
    });
    const m = new THREE.Mesh(geo, mat);
    m.position.y = 0.03;
    return m;
  }

  function makeRing(innerR, outerR, color, opacity = 0.85) {
    const geo = new THREE.RingGeometry(innerR, outerR, 28);
    geo.rotateX(-Math.PI / 2);
    const mat = new THREE.MeshBasicMaterial({
      color,
      transparent: opacity < 1,
      opacity,
      side: THREE.DoubleSide,
      depthWrite: false
    });
    const m = new THREE.Mesh(geo, mat);
    m.position.y = 0.05;
    return m;
  }

  // Soft Nintendo floating billboard status tag (rendered cleanly via CanvasTexture!)
  function makeBillboardTag(text, bgHex = "#fff8eb", textHex = "#9d221c", borderHex = "#241634") {
    const canvas = document.createElement("canvas");
    canvas.width = 256;
    canvas.height = 64;
    const ctx = canvas.getContext("2d");
    const tex = new THREE.CanvasTexture(canvas);
    tex.minFilter = THREE.LinearFilter;
    const mat = new THREE.SpriteMaterial({ map: tex, transparent: true, depthTest: false });
    const sprite = new THREE.Sprite(mat);
    sprite.scale.set(2.5, 0.62, 1);

    function redraw(newText, newBg = bgHex, newFg = textHex) {
      if (sprite.userData._last === `${newText}|${newBg}|${newFg}`) return;
      sprite.userData._last = `${newText}|${newBg}|${newFg}`;
      ctx.clearRect(0, 0, 256, 64);
      if (!newText) {
        sprite.visible = false;
        tex.needsUpdate = true;
        return;
      }
      sprite.visible = true;
      ctx.font = "900 24px 'Microsoft YaHei', sans-serif";
      const w = Math.min(244, Math.max(96, ctx.measureText(newText).width + 32));
      const x = (256 - w) / 2;
      ctx.fillStyle = newBg;
      ctx.strokeStyle = borderHex;
      ctx.lineWidth = 6;
      ctx.beginPath();
      ctx.roundRect(x, 10, w, 44, 16);
      ctx.fill();
      ctx.stroke();
      ctx.fillStyle = newFg;
      ctx.textAlign = "center";
      ctx.textBaseline = "middle";
      ctx.fillText(newText, 128, 33);
      tex.needsUpdate = true;
    }

    sprite.userData.redraw = redraw;
    redraw(text, bgHex, textHex);
    return sprite;
  }

  // Cute 3D floating health/ammo bar group
  function make3DBar(width = 1.15, height = 0.14, fillHex = 0x80ed99) {
    const group = new THREE.Group();
    const bgGeo = new THREE.PlaneGeometry(width + 0.08, height + 0.08);
    const bg = new THREE.Mesh(bgGeo, makeBasicMat(0x241634, { side: THREE.DoubleSide }));
    group.add(bg);
    const fillGeo = new THREE.PlaneGeometry(width, height);
    const fillMat = makeBasicMat(fillHex, { side: THREE.DoubleSide });
    const fill = new THREE.Mesh(fillGeo, fillMat);
    fill.position.z = 0.01;
    group.add(fill);
    group.userData = {
      width,
      fill,
      fillMat,
      setRatio(r, hex) {
        const cr = Math.max(0.001, Math.min(1, r));
        fill.scale.x = cr;
        fill.position.x = -(width * (1 - cr)) / 2;
        if (hex !== undefined) fillMat.color.setHex(hex);
      }
    };
    return group;
  }

  // Cute 3D crown for Lv.2 / Lv.3 upgrades
  function makeCrown3D(level = 2) {
    const g = new THREE.Group();
    if (level === 2) {
      const starMat = makeToonMat(0x90e0ef, { emissive: 0x48cae4, emissiveIntensity: 0.25 });
      addPart(g, new THREE.OctahedronGeometry(0.18, 0), starMat, [0, 0, 0], [0, 0, 0], [1, 1.1, 0.5], false);
    } else {
      const goldMat = makeToonMat(0xffd166, { emissive: 0xffb703, emissiveIntensity: 0.25 });
      addPart(g, new THREE.CylinderGeometry(0.22, 0.17, 0.14, 8), goldMat, [0, 0, 0], [0, 0, 0], [1, 1, 1], false);
      for (let i = 0; i < 5; i++) {
        const a = (i / 5) * Math.PI * 2;
        addPart(g, new THREE.ConeGeometry(0.06, 0.14, 5), goldMat, [Math.cos(a) * 0.18, 0.11, Math.sin(a) * 0.18], [0, 0, 0], [1, 1, 1], false);
      }
      addPart(g, new THREE.SphereGeometry(0.055, 8, 8), makeToonMat(0xff4d6d), [0, 0.02, 0.2], [0, 0, 0], [1, 1, 1], false);
    }
    return g;
  }

  // 3D Collectible / Throwable Item Meshes (Berry, Raw Chili, Fried Chili, Ice Bucket, 🌟 Co-op Combo Core!)
  function createItemMesh(kind) {
    const g = new THREE.Group();
    if (kind === "raw_berry") {
      const bMat = makeToonMat(0x7b4ce2);
      const lMat = makeToonMat(0x52b788);
      addPart(g, new THREE.SphereGeometry(0.18, 12, 10), bMat, [-0.11, 0.18, 0.05]);
      addPart(g, new THREE.SphereGeometry(0.18, 12, 10), bMat, [0.11, 0.18, 0.05]);
      addPart(g, new THREE.SphereGeometry(0.20, 12, 10), bMat, [0, 0.30, -0.05]);
      addPart(g, new THREE.ConeGeometry(0.10, 0.22, 6), lMat, [0.06, 0.48, 0], [0, 0, -0.5]);
    } else if (kind === "raw_chili") {
      const cMat = makeToonMat(0xe63946);
      const sMat = makeToonMat(0x52b788);
      addPart(g, new THREE.CapsuleGeometry(0.11, 0.32, 6, 10), cMat, [0, 0.24, 0], [0, 0, 0.65]);
      addPart(g, new THREE.CylinderGeometry(0.03, 0.05, 0.14, 6), sMat, [-0.18, 0.38, 0], [0, 0, 0.65]);
    } else if (kind === "fried_chili") {
      const cMat = makeToonMat(0xff4d2e, { emissive: 0xff4d2e, emissiveIntensity: 0.35 });
      const fMat = makeToonMat(0xffd166, { emissive: 0xffbe0b, emissiveIntensity: 0.6 });
      addPart(g, new THREE.CapsuleGeometry(0.13, 0.32, 6, 10), cMat, [0, 0.26, 0], [0, 0, 0.55]);
      addPart(g, new THREE.ConeGeometry(0.18, 0.38, 7), fMat, [0, 0.48, 0]);
      addPart(g, new THREE.OctahedronGeometry(0.16, 0), fMat, [0.14, 0.36, 0.06]);
    } else if (kind === "ice_water") {
      const wMat = makeToonMat(0xb5763c);
      const iMat = makeToonMat(0x48cae4, { emissive: 0x48cae4, emissiveIntensity: 0.25 });
      const rMat = makeToonMat(0x8d99ae);
      addPart(g, new THREE.CylinderGeometry(0.24, 0.18, 0.36, 12), wMat, [0, 0.22, 0]);
      addPart(g, new THREE.TorusGeometry(0.22, 0.025, 6, 16), rMat, [0, 0.16, 0], [Math.PI / 2, 0, 0]);
      addPart(g, new THREE.CylinderGeometry(0.21, 0.21, 0.05, 12), iMat, [0, 0.39, 0]);
      addPart(g, new THREE.BoxGeometry(0.14, 0.14, 0.14), makeToonMat(0xd8f8ff), [0.05, 0.45, 0], [0.4, 0.5, 0.2]);
    } else if (kind === "combo_core") {
      // 🌟 Co-op Relay Resonance Core (created when P1 throws & P2 catches!)
      const coreMat = makeToonMat(0xffd166, { emissive: 0xffbe0b, emissiveIntensity: 0.75 });
      const ringMat = makeToonMat(0x4cc9f0, { emissive: 0x4cc9f0, emissiveIntensity: 0.65 });
      const pinkMat = makeToonMat(0xff6b8b, { emissive: 0xff4d6d, emissiveIntensity: 0.65 });
      addPart(g, new THREE.OctahedronGeometry(0.24, 1), coreMat, [0, 0.32, 0]);
      addPart(g, new THREE.TorusGeometry(0.32, 0.045, 8, 18), ringMat, [0, 0.32, 0], [0.8, 0.4, 0]);
      addPart(g, new THREE.TorusGeometry(0.32, 0.045, 8, 18), pinkMat, [0, 0.32, 0], [-0.8, -0.4, 0]);
    }
    return g;
  }

  return {
    PALETTE,
    getToonGradient,
    makeSurfaceTexture,
    makeToonMat,
    makeBasicMat,
    addPart,
    addEyes,
    makeShadowBlob,
    makeRing,
    makeBillboardTag,
    make3DBar,
    makeCrown3D,
    createItemMesh
  };
})();
