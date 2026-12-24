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
    // 4-step warm Nintendo clay/storybook shading ramp
    const data = new Uint8Array([
      115, 115, 130, 255,
      178, 178, 190, 255,
      230, 230, 236, 255,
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

  function makeToonMat(color, opts = {}) {
    const {
      emissive = 0x000000,
      emissiveIntensity = 0,
      transparent = false,
      opacity = 1,
      side = THREE.FrontSide,
      flatShading = false,
      unique = false
    } = opts;
    const key = `${color}_${emissive}_${emissiveIntensity}_${transparent}_${opacity}_${side}_${flatShading}`;
    if (!unique && matCache.has(key)) return matCache.get(key);
    const mat = new THREE.MeshToonMaterial({
      color,
      gradientMap: getToonGradient(),
      emissive,
      emissiveIntensity,
      transparent,
      opacity,
      side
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
