/* ============================================================================
 * OverRushed (活体魔兽工坊) v0.3 — High-DPI Hand-Painted PNG Sprite & VFX Art Engine
 * Loads 256px/384px supersampled transparent PNG sprites + hand-painted map
 * Renders lively squash-and-stretch, hit flash, overheat glow, upgrade crowns,
 * and crisp hand-drawn items & particles.
 * ============================================================================ */

window.OverRushedArt = (() => {
  "use strict";

  const INK = "#1e1326";

  // Preload all hand-painted assets (high-DPI transparent PNGs + battlefield map)
  const ASSET_PATHS = {
    battle_map_1: "assets/battle_map_1.jpg",
    battle_map_2: "assets/battle_map_2.jpg",
    battle_map_3: "assets/battle_map_3.jpg",
    battle_map_4: "assets/battle_map_4.jpg",
    battle_map_5: "assets/battle_map_5.jpg",
    critter_frog: "assets/sprites/critter_frog.png",
    critter_dragon: "assets/sprites/critter_dragon.png",
    critter_slime: "assets/sprites/critter_slime.png",
    critter_turtle: "assets/sprites/critter_turtle.png",
    critter_hedgehog: "assets/sprites/critter_hedgehog.png",
    critter_greedfrog: "assets/sprites/critter_greedfrog.png",
    prop_fairy: "assets/sprites/prop_fairy.png",
    prop_horn: "assets/sprites/prop_horn.png",
    enemy_grunt: "assets/sprites/enemy_grunt.png",
    enemy_knight: "assets/sprites/enemy_knight.png",
    enemy_arson: "assets/sprites/enemy_arson.png",
    enemy_poacher: "assets/sprites/enemy_poacher.png",
    enemy_balloon: "assets/sprites/enemy_balloon.png",
    enemy_boar: "assets/sprites/enemy_boar.png",
    enemy_boss: "assets/sprites/enemy_boss.png",
    enemy_boss_frost: "assets/sprites/enemy_boss_frost.png",
    enemy_boss_paladin: "assets/sprites/enemy_boss_paladin.png",
    enemy_boss_spore: "assets/sprites/enemy_boss_spore.png",
    enemy_boss_obsidian: "assets/sprites/enemy_boss_obsidian.png",
    hero_p1: "assets/sprites/hero_p1.png",
    hero_p2: "assets/sprites/hero_p2.png",
    hero_koala: "assets/sprites/hero_koala.png",
    hero_koala_sleep: "assets/sprites/hero_koala_sleep.png",
    hero_kangaroo: "assets/sprites/hero_kangaroo.png",
    hero_rabbit: "assets/sprites/hero_rabbit.png",
    hero_capybara: "assets/sprites/hero_capybara.png",
    hero_platypus: "assets/sprites/hero_platypus.png",
    baby_dragon: "assets/sprites/baby_dragon.png"
  };

  const images = {};
  const loaded = {};
  let onLoadCallbacks = [];

  for (const [key, src] of Object.entries(ASSET_PATHS)) {
    const img = new Image();
    img.onload = () => {
      loaded[key] = true;
      onLoadCallbacks.forEach(fn => fn(key));
    };
    img.src = src;
    images[key] = img;
  }

  function onAssetLoad(fn) {
    onLoadCallbacks.push(fn);
  }

  function isReady(key) {
    return Boolean(loaded[key] && images[key] && images[key].naturalWidth > 0);
  }

  function roundRect(ctx, x, y, w, h, r) {
    ctx.beginPath();
    ctx.roundRect(x, y, w, h, r);
  }

  function drawBar(ctx, cx, cy, w, h, ratio, color, bgColor = "#1e1326") {
    const r = Math.max(0, Math.min(1, ratio));
    ctx.fillStyle = bgColor;
    roundRect(ctx, cx - w / 2 - 2, cy - h / 2 - 2, w + 4, h + 4, 4);
    ctx.fill();
    ctx.fillStyle = "#3a284d";
    roundRect(ctx, cx - w / 2, cy - h / 2, w, h, 3);
    ctx.fill();
    if (r > 0) {
      ctx.fillStyle = color;
      roundRect(ctx, cx - w / 2, cy - h / 2, Math.max(4, w * r), h, 3);
      ctx.fill();
      ctx.fillStyle = "rgba(255,255,255,0.28)";
      ctx.fillRect(cx - w / 2 + 2, cy - h / 2 + 1, Math.max(0, w * r - 4), Math.max(1, h * 0.35));
    }
  }

  function drawBubble(ctx, x, y, text, accentColor, bg = "#fff8eb") {
    ctx.save();
    ctx.font = "900 11.5px 'Microsoft YaHei', sans-serif";
    const tw = Math.max(54, ctx.measureText(text).width + 16);
    const bh = 23;
    ctx.fillStyle = bg;
    ctx.strokeStyle = INK;
    ctx.lineWidth = 2.8;
    roundRect(ctx, x - tw / 2, y - bh / 2, tw, bh, 9);
    ctx.fill();
    ctx.stroke();

    ctx.beginPath();
    ctx.moveTo(x - 5, y + bh / 2 - 1);
    ctx.lineTo(x + 5, y + bh / 2 - 1);
    ctx.lineTo(x, y + bh / 2 + 5);
    ctx.closePath();
    ctx.fill();
    ctx.stroke();

    ctx.fillStyle = accentColor;
    ctx.textAlign = "center";
    ctx.textBaseline = "middle";
    ctx.fillText(text, x, y + 0.5);
    ctx.restore();
  }

  function drawSprite(ctx, key, x, y, drawW, drawH, opts = {}) {
    if (!isReady(key)) return false;
    const {
      flipX = false,
      scaleX = 1,
      scaleY = 1,
      rot = 0,
      filter = null,
      alpha = 1
    } = opts;
    ctx.save();
    ctx.translate(x, y);
    if (rot) ctx.rotate(rot);
    ctx.scale(flipX ? -scaleX : scaleX, scaleY);
    if (alpha < 1) ctx.globalAlpha = alpha;
    if (filter) ctx.filter = filter;
    ctx.imageSmoothingEnabled = true;
    ctx.imageSmoothingQuality = "high";
    ctx.drawImage(images[key], -drawW / 2, -drawH / 2, drawW, drawH);
    ctx.restore();
    return true;
  }

  function drawCrown(ctx, x, y, level) {
    if (level <= 1) return;
    ctx.save();
    ctx.translate(x, y);
    ctx.strokeStyle = INK;
    ctx.lineWidth = 2.4;
    if (level === 2) {
      // Silver-blue star badge
      ctx.fillStyle = "#90e0ef";
      ctx.beginPath();
      ctx.moveTo(0, -10); ctx.lineTo(3.2, -3); ctx.lineTo(10, -2);
      ctx.lineTo(4.8, 2.5); ctx.lineTo(6.5, 9.5); ctx.lineTo(0, 5.5);
      ctx.lineTo(-6.5, 9.5); ctx.lineTo(-4.8, 2.5); ctx.lineTo(-10, -2);
      ctx.lineTo(-3.2, -3);
      ctx.closePath();
      ctx.fill(); ctx.stroke();
    } else if (level === 3) {
      // Royal Gold Crown for Lv.3!
      ctx.fillStyle = "#ffd166";
      ctx.beginPath();
      ctx.moveTo(-11, 5); ctx.lineTo(-13, -7); ctx.lineTo(-5, -1);
      ctx.lineTo(0, -10); ctx.lineTo(5, -1); ctx.lineTo(13, -7); ctx.lineTo(11, 5);
      ctx.closePath();
      ctx.fill(); ctx.stroke();
      ctx.fillStyle = "#ff4d6d";
      ctx.beginPath(); ctx.arc(0, 0, 2.4, 0, Math.PI * 2); ctx.fill();
    } else {
      // Mythic Lv.4 Gemmed Imperial Crown!
      ctx.fillStyle = "#ffd166";
      ctx.beginPath();
      ctx.moveTo(-13, 6); ctx.lineTo(-15, -9); ctx.lineTo(-6, -2);
      ctx.lineTo(0, -14); ctx.lineTo(6, -2); ctx.lineTo(15, -9); ctx.lineTo(13, 6);
      ctx.closePath();
      ctx.fill(); ctx.stroke();
      ctx.fillStyle = "#c084fc";
      ctx.beginPath(); ctx.arc(0, -1, 3.4, 0, Math.PI * 2); ctx.fill();
      ctx.fillStyle = "#48cae4";
      ctx.beginPath(); ctx.arc(-7, 2, 2.2, 0, Math.PI * 2); ctx.fill();
      ctx.beginPath(); ctx.arc(7, 2, 2.2, 0, Math.PI * 2); ctx.fill();
    }
    ctx.restore();
  }

  // ==========================================================================
  // Hand-Crafted Vector Items (Berry, Raw Chili, Blazing Fried Chili, Ice Bucket)
  // ==========================================================================
  function drawItem(ctx, x, y, kind, scale = 1, time = 0) {
    ctx.save();
    ctx.translate(x, y);
    ctx.scale(scale, scale);

    if (kind === "raw_berry") {
      const berries = [[-5, 3, 7], [5, 3, 7], [0, -4, 8]];
      ctx.lineWidth = 2.8;
      ctx.strokeStyle = INK;
      berries.forEach(([bx, by, br]) => {
        ctx.fillStyle = "#6c48c5";
        ctx.beginPath(); ctx.arc(bx, by, br, 0, Math.PI * 2); ctx.fill(); ctx.stroke();
        ctx.fillStyle = "#c4afff";
        ctx.beginPath(); ctx.arc(bx - 2.3, by - 2.3, br * 0.34, 0, Math.PI * 2); ctx.fill();
      });
      ctx.fillStyle = "#52b788";
      ctx.beginPath(); ctx.ellipse(4, -12, 6, 3.2, -0.5, 0, Math.PI * 2); ctx.fill(); ctx.stroke();
    } else if (kind === "raw_chili") {
      ctx.lineWidth = 2.8;
      ctx.strokeStyle = INK;
      ctx.fillStyle = "#e63946";
      ctx.beginPath();
      ctx.moveTo(-9, -6);
      ctx.quadraticCurveTo(8, -10, 12, 8);
      ctx.quadraticCurveTo(-2, 12, -10, 2);
      ctx.quadraticCurveTo(-13, -3, -9, -6);
      ctx.closePath();
      ctx.fill(); ctx.stroke();
      ctx.strokeStyle = "#ff9ea8";
      ctx.lineWidth = 2.2;
      ctx.lineCap = "round";
      ctx.beginPath(); ctx.moveTo(-4, -3); ctx.quadraticCurveTo(3, -3, 6, 3); ctx.stroke();
      ctx.strokeStyle = INK; ctx.lineWidth = 2.4; ctx.fillStyle = "#52b788";
      ctx.beginPath(); ctx.arc(-10, -5, 4, 0, Math.PI * 2); ctx.fill(); ctx.stroke();
    } else if (kind === "fried_chili") {
      const pulse = 1 + Math.sin(time * 14) * 0.1;
      ctx.fillStyle = "rgba(255, 190, 60, 0.42)";
      ctx.beginPath(); ctx.arc(0, 0, 18 * pulse, 0, Math.PI * 2); ctx.fill();
      ctx.fillStyle = "#ffbe0b";
      ctx.strokeStyle = INK; ctx.lineWidth = 2.5;
      ctx.beginPath();
      ctx.moveTo(-12, 5); ctx.lineTo(-14, -9); ctx.lineTo(-5, -4);
      ctx.lineTo(0, -16 * pulse); ctx.lineTo(6, -5); ctx.lineTo(14, -10); ctx.lineTo(11, 6);
      ctx.closePath();
      ctx.fill(); ctx.stroke();
      ctx.fillStyle = "#ff4d2e";
      ctx.beginPath(); ctx.ellipse(0, 3, 10, 6.5, 0.2, 0, Math.PI * 2); ctx.fill(); ctx.stroke();
      ctx.fillStyle = "#fff3b0";
      ctx.beginPath(); ctx.arc(-3, 1, 2.5, 0, Math.PI * 2); ctx.fill();
    } else if (kind === "ice_water") {
      ctx.strokeStyle = INK; ctx.lineWidth = 2.8;
      ctx.beginPath(); ctx.arc(0, -6, 10, Math.PI, 0); ctx.stroke();
      ctx.fillStyle = "#b5763c";
      ctx.beginPath();
      ctx.moveTo(-12, -6); ctx.lineTo(12, -6); ctx.lineTo(9, 12); ctx.lineTo(-9, 12);
      ctx.closePath();
      ctx.fill(); ctx.stroke();
      ctx.strokeStyle = "#8d99ae"; ctx.lineWidth = 2.5;
      ctx.beginPath(); ctx.moveTo(-10.5, 4); ctx.lineTo(10.5, 4); ctx.stroke();
      ctx.strokeStyle = INK; ctx.lineWidth = 2.5; ctx.fillStyle = "#48cae4";
      ctx.beginPath(); ctx.ellipse(0, -6, 12, 5, 0, 0, Math.PI * 2); ctx.fill(); ctx.stroke();
      ctx.fillStyle = "#caf0f8";
      ctx.fillRect(-4, -9, 6, 5);
    }

    ctx.restore();
  }

  function drawFire(ctx, x, y, time, scale = 1) {
    ctx.save();
    ctx.translate(x, y);
    const wobble = Math.sin(time * 16 + x) * 0.12;
    ctx.scale(scale * (1 + wobble), scale * (1 - wobble * 0.6));
    ctx.strokeStyle = INK; ctx.lineWidth = 2.6;
    ctx.fillStyle = "#ff4d2e";
    ctx.beginPath();
    ctx.moveTo(0, -22);
    ctx.bezierCurveTo(14, -10, 15, 8, 0, 12);
    ctx.bezierCurveTo(-15, 8, -14, -10, 0, -22);
    ctx.fill(); ctx.stroke();
    ctx.fillStyle = "#ffd166";
    ctx.beginPath();
    ctx.moveTo(0, -11);
    ctx.bezierCurveTo(7, -4, 7, 6, 0, 9);
    ctx.bezierCurveTo(-7, 6, -7, -4, 0, -11);
    ctx.fill();
    ctx.restore();
  }

  // ==========================================================================
  // High-DPI Hand-Painted Critter Renderer (Frog, Dragon, Slime, Turtle)
  // ==========================================================================
  function drawCritter(ctx, c, time, showHud = true, canUpgradeCost = 0) {
    const level = c.level || 1;
    const lvScale = level === 1 ? 1.0 : (level === 2 ? 1.08 : (level === 3 ? 1.16 : 1.25));
    const baseSize = (c.kind === "turtle" || c.kind === "greedfrog" ? 68 : 66) * lvScale;
    const bob = Math.sin((c.bounce || 0) + time * 4.2) * 2.2;
    const recoil = c.recoil || 0;
    const sx = (1 + Math.sin((c.bounce || 0) + time * 4.2) * 0.035) * (1 + recoil * 0.2);
    const sy = (2 - (1 + Math.sin((c.bounce || 0) + time * 4.2) * 0.035)) * (1 - recoil * 0.14);

    ctx.save();
    ctx.translate(c.x, c.y + bob);

    // Upgrade aura ring for Lv.2 / Lv.3 / Lv.4 Mythic!
    if (level >= 2 && showHud) {
      ctx.save();
      ctx.strokeStyle = level >= 4 ? "rgba(192, 132, 252, 0.95)" : (level === 3 ? "rgba(255, 209, 102, 0.85)" : "rgba(144, 224, 239, 0.75)");
      ctx.lineWidth = level >= 4 ? 4.5 : (level === 3 ? 3.5 : 2.5);
      ctx.beginPath();
      ctx.ellipse(0, 18 - bob, 27 * lvScale, 11.5 * lvScale, 0, 0, Math.PI * 2);
      ctx.stroke();
      if (level >= 4) {
        ctx.strokeStyle = "rgba(255, 209, 102, 0.75)";
        ctx.lineWidth = 2;
        ctx.beginPath();
        ctx.ellipse(0, 18 - bob, (32 + Math.sin(time * 8) * 2.5) * lvScale, 14 * lvScale, 0, 0, Math.PI * 2);
        ctx.stroke();
      }
      ctx.restore();
    }

    // Soft ground shadow
    ctx.fillStyle = "rgba(18, 10, 30, 0.36)";
    ctx.beginPath(); ctx.ellipse(0, 19 - bob, 24 * lvScale, 9 * lvScale, 0, 0, Math.PI * 2); ctx.fill();

    // Dynamic sprite filter (overheat red / slime mode hue / grumpy dim)
    let filter = null;
    if (c.kind === "dragon" && c.overheated) {
      filter = "saturate(2.2) hue-rotate(-18deg) brightness(1.08)";
    } else if (c.kind === "slime") {
      if (c.element === "acid") filter = "hue-rotate(-78deg) saturate(1.65) brightness(1.06)";
      else filter = "saturate(1.15) brightness(1.05)";
    } else if (c.kind === "turtle" && c.grumpy) {
      filter = "grayscale(0.55) brightness(0.88)";
    } else if (c.kind === "frog" && c.spicyTimer > 0) {
      filter = "hue-rotate(-45deg) saturate(1.7) brightness(1.08)";
    }

    const shakeRot = (c.kind === "dragon" && c.overheated) ? Math.sin(time * 36) * 0.14 : 0;
    const key = "critter_" + c.kind;
    const drew = drawSprite(ctx, key, 0, -4, baseSize, baseSize, {
      scaleX: sx, scaleY: sy, rot: shakeRot, filter
    });
    if (!drew) {
      ctx.fillStyle = "#52b788";
      ctx.beginPath(); ctx.arc(0, 0, 20, 0, Math.PI * 2); ctx.fill();
    }

    // Level crown/star badge
    if (showHud && level >= 2) {
      drawCrown(ctx, 18 * lvScale, -22 * lvScale, level);
    }

    // Fire overlay or Frost Keg Ice Cube overlay!
    if (c.onFire) drawFire(ctx, 16, -16, time, 0.95);
    if (c.frozenTimer > 0) drawIceCube(ctx, 0, -2, baseSize * 0.46, time);

    if (showHud) {
      if (c.frozenTimer > 0) {
        drawBubble(ctx, 0, -48, "❄️ 被冰封! 按E/J砸冰!", "#0077b6", "#caf0f8");
      } else if (c.kind === "frog") {
        if (c.ammo <= 0) drawBubble(ctx, 0, -42, "待装弹! 喂浆果", "#d90429");
        else drawBar(ctx, 0, 29, 42, 6, c.ammo / c.maxAmmo, c.spicyTimer > 0 ? "#ff9f1c" : "#80ed99");
      } else if (c.kind === "dragon") {
        drawBar(ctx, 0, 30, 44, 6, c.heat / 100, c.heat > 70 ? "#ff2a55" : "#ff9f1c");
        if (c.overheated) drawBubble(ctx, 0, -44, "辣炸了! 浇冰水", "#0077b6");
        else if (c.charges <= 0) drawBubble(ctx, 0, -44, "待装弹! 喂辣椒", "#d9480f");
        else {
          ctx.font = "900 11px 'Microsoft YaHei', sans-serif";
          ctx.textAlign = "center";
          ctx.strokeStyle = INK; ctx.lineWidth = 3.2;
          const lbl = c.chargeType === "fried_chili" ? `🔥已装弹(${c.charges})` : `🌶已装弹(${c.charges})`;
          ctx.strokeText(lbl, 0, -34);
          ctx.fillStyle = c.chargeType === "fried_chili" ? "#ffd166" : "#fff";
          ctx.fillText(lbl, 0, -34);
        }
      } else if (c.kind === "slime") {
        const barCol = level >= 4 ? "#c084fc" : (c.element === "acid" ? "#aacc00" : "#48cae4");
        if (c.ammo <= 0) drawBubble(ctx, 0, -42, "待装弹! 喂水/辣", "#7b2cbf");
        else {
          drawBar(ctx, 0, 29, 42, 6, c.ammo / c.maxAmmo, barCol);
          ctx.font = "900 11px 'Microsoft YaHei', sans-serif";
          ctx.textAlign = "center";
          ctx.strokeStyle = INK; ctx.lineWidth = 3;
          const elTxt = level >= 4 ? "冰酸双绝!" : (c.element === "acid" ? "酸蚀已装" : "寒霜已装");
          ctx.strokeText(elTxt, 0, -34);
          ctx.fillStyle = barCol;
          ctx.fillText(elTxt, 0, -34);
        }
      } else if (c.kind === "hedgehog") {
        if (c.ammo <= 0) drawBubble(ctx, 0, -42, "待充能! 喂水/果", "#e85d04");
        else {
          drawBar(ctx, 0, 29, 42, 6, c.ammo / c.maxAmmo, "#ffd166");
          ctx.font = "900 10.5px 'Microsoft YaHei', sans-serif";
          ctx.textAlign = "center";
          ctx.strokeStyle = INK; ctx.lineWidth = 3;
          ctx.strokeText(`⚡已充能(${c.ammo})`, 0, -34);
          ctx.fillStyle = "#ffe599";
          ctx.fillText(`⚡已充能(${c.ammo})`, 0, -34);
        }
      } else if (c.kind === "greedfrog") {
        drawBar(ctx, 0, 29, 42, 6, c.ammo / c.maxAmmo, "#ffd166");
        ctx.font = "900 10.5px 'Microsoft YaHei', sans-serif";
        ctx.textAlign = "center";
        ctx.strokeStyle = INK; ctx.lineWidth = 3;
        const gTxt = c.ammo > 0 ? `已装弹(${c.ammo})` : "🪙 吞金炮模式!";
        ctx.strokeText(gTxt, 0, -34);
        ctx.fillStyle = "#ffd166";
        ctx.fillText(gTxt, 0, -34);
      } else if (c.kind === "turtle") {
        drawBar(ctx, 0, 28, 44, 6, c.hp / c.maxHp, "#80ed99");
        if (c.grumpy) drawBubble(ctx, 0, -38, "罢工! 按E/J敲铃", "#d90429");
        else if (c.padId) {
          ctx.font = "900 12px sans-serif";
          ctx.textAlign = "center";
          ctx.strokeStyle = INK; ctx.lineWidth = 3;
          const zOff = Math.sin(time * 3) * 3;
          ctx.strokeText("Zzz", 6, -28 + zOff);
          ctx.fillStyle = "#caf0f8";
          ctx.fillText("Zzz", 6, -28 + zOff);
        }
      }

      // Crisp floating in-place Upgrade Prompt (Scheme B!) when player stands nearby with enough Gold!
      if (canUpgradeCost > 0) {
        drawBubble(ctx, 0, -56, `⬆ 升级 ${canUpgradeCost}G (E/J)`, "#9d221c", "#ffd166");
      }
    }

    ctx.restore();
  }

  // ==========================================================================
  // Hand-Painted Animal Hero Renderer (Koala + Sleep Pose, Kangaroo, Rabbit)
  // ==========================================================================
  function drawHero(ctx, x, y, opts) {
    const {
      playerId = 1,
      heroId = "koala",
      sleeping = false,
      sleepRatio = 0, // 0..1 drowsy bar for koala
      rageTimer = 0,
      hopArc = 0,
      swimming = false,
      zenAuraRadius = 0,
      pouchItem = null,
      fx = 1, fy = 0,
      name = "P1",
      swingAnim = 0,
      moving = false,
      time = 0,
      scale = 1,
      showLabel = true
    } = opts;

    const bob = sleeping ? Math.sin(time * 2.4) * 1.2 : Math.sin(time * (moving ? 14 : 4.5)) * (moving ? 3.2 : 1.5);
    const tilt = sleeping ? 0 : (moving ? Math.sin(time * 14) * 0.08 : 0);
    const size = (sleeping ? 72 : 70) * scale;

    ctx.save();
    ctx.translate(x, y + bob - hopArc);

    // Ground shadow stays on floor during Kangaroo hop!
    ctx.fillStyle = "rgba(18, 10, 30, 0.36)";
    ctx.beginPath(); ctx.ellipse(0, 22 * scale - bob + hopArc, (21 - hopArc * 0.08) * scale, 8.5 * scale, 0, 0, Math.PI * 2); ctx.fill();

    // Capybara Zen Aura ring!
    if (heroId === "capybara" && zenAuraRadius > 0) {
      ctx.save();
      ctx.strokeStyle = "rgba(255, 209, 102, 0.32)";
      ctx.lineWidth = 2.4;
      ctx.setLineDash([8, 8]);
      ctx.beginPath(); ctx.arc(0, 4, zenAuraRadius * 0.45, 0, Math.PI * 2); ctx.stroke();
      ctx.setLineDash([]);
      ctx.restore();
    }

    // Platypus swimming water ripples!
    if (heroId === "platypus" && swimming) {
      ctx.save();
      ctx.strokeStyle = "rgba(144, 224, 239, 0.85)";
      ctx.lineWidth = 3;
      ctx.beginPath(); ctx.ellipse(0, 14, 28 + Math.sin(time * 14) * 4, 11, 0, 0, Math.PI * 2); ctx.stroke();
      ctx.restore();
    }

    // Wake-up Rage Aura for Koala!
    if (rageTimer > 0) {
      ctx.strokeStyle = "#ff5a36";
      ctx.lineWidth = 3.5;
      ctx.beginPath(); ctx.arc(0, 0, 34 + Math.sin(time * 18) * 3, 0, Math.PI * 2); ctx.stroke();
    }

    // Sleeping Koala pink healing wave ring!
    if (sleeping) {
      ctx.strokeStyle = "rgba(255, 143, 171, 0.65)";
      ctx.lineWidth = 2.5;
      ctx.beginPath(); ctx.arc(0, 4, 24 + ((time * 42) % 34), 0, Math.PI * 2); ctx.stroke();
    }

    // Spoon swing / wake-up pat visual
    if (swingAnim > 0) {
      const ang = Math.atan2(fy, fx);
      ctx.save();
      ctx.strokeStyle = "#ffd166";
      ctx.lineWidth = 7;
      ctx.lineCap = "round";
      ctx.beginPath(); ctx.arc(0, 0, 44, ang - 0.9, ang + 0.9); ctx.stroke();
      ctx.restore();
    }

    // P1/P2 crisp ring under feet so two players never lose track of themselves!
    ctx.strokeStyle = playerId === 1 ? "#4cc9f0" : "#ff6b8b";
    ctx.lineWidth = 3;
    ctx.beginPath(); ctx.ellipse(0, 20 * scale - bob + hopArc, 22 * scale, 9 * scale, 0, 0, Math.PI * 2); ctx.stroke();

    // Directional pip
    if (!sleeping) {
      ctx.fillStyle = playerId === 1 ? "#4cc9f0" : "#ff6b8b";
      ctx.strokeStyle = INK; ctx.lineWidth = 2;
      ctx.beginPath(); ctx.arc(fx * 27 * scale, fy * 23 * scale + 6, 4.5 * scale, 0, Math.PI * 2); ctx.fill(); ctx.stroke();
    }

    const spriteKey = (heroId === "koala" && sleeping) ? "hero_koala_sleep" : ("hero_" + heroId);
    const filter = rageTimer > 0 ? "saturate(1.6) brightness(1.1)" : null;
    drawSprite(ctx, spriteKey, 0, (sleeping ? 4 : -6) * scale, size, size, {
      flipX: !sleeping && fx < -0.15,
      rot: tilt,
      filter
    });

    // Kangaroo Pouch badge right beside waist!
    if (heroId === "kangaroo" && pouchItem) {
      ctx.fillStyle = "#5c3721";
      ctx.strokeStyle = INK; ctx.lineWidth = 2.2;
      ctx.beginPath(); ctx.arc(-20, 12, 13, 0, Math.PI * 2); ctx.fill(); ctx.stroke();
      drawItem(ctx, -20, 12, pouchItem, 0.65, time);
    }

    // Koala drowsiness bar or sleeping Zzz prompt!
    if (heroId === "koala" && showLabel) {
      if (sleeping) {
        drawBubble(ctx, 0, -34, "Zzz 睡着了! 队友按E/J拍醒", "#7b2cbf", "#ffe5ec");
      } else {
        drawBar(ctx, 0, 31, 38, 5, sleepRatio, sleepRatio > 0.78 ? "#ff4d6d" : "#90e0ef");
      }
    }

    if (showLabel && !sleeping) {
      ctx.font = "900 11.5px 'Microsoft YaHei', sans-serif";
      ctx.textAlign = "center";
      ctx.strokeStyle = INK; ctx.lineWidth = 3.5;
      ctx.strokeText(name, 0, -42 * scale);
      ctx.fillStyle = playerId === 1 ? "#90e0ef" : "#ffb3c1";
      ctx.fillText(name, 0, -42 * scale);
    }

    ctx.restore();
  }

  function drawIceCube(ctx, x, y, r, time) {
    ctx.save();
    ctx.translate(x, y);
    ctx.fillStyle = "rgba(144, 224, 239, 0.56)";
    ctx.strokeStyle = "#0077b6";
    ctx.lineWidth = 3.2;
    roundRect(ctx, -r, -r, r * 2, r * 2, 10);
    ctx.fill(); ctx.stroke();
    // Sparkling ice highlight diagonal
    ctx.strokeStyle = "rgba(255, 255, 255, 0.85)";
    ctx.lineWidth = 3;
    ctx.beginPath();
    ctx.moveTo(-r * 0.6, -r * 0.2); ctx.lineTo(-r * 0.1, -r * 0.7);
    ctx.moveTo(r * 0.1, r * 0.65); ctx.lineTo(r * 0.65, r * 0.1);
    ctx.stroke();
    ctx.restore();
  }

  // ==========================================================================
  // Hand-Painted Invader & Boss Renderer (incl. Balloon, Boar, Frost Lord, Golden Paladin)
  // ==========================================================================
  function drawEnemy(ctx, e, time, showBar = true) {
    const waddleSpeed = e.speed ? e.speed * 0.18 : 8;
    const step = Math.sin(time * waddleSpeed + (e.x || 0) * 0.05) * 2.6;
    const tilt = Math.sin(time * waddleSpeed + (e.x || 0) * 0.05) * 0.07;
    const r = e.r || 18;
    const isBoss = e.kind === "boss" || e.kind === "boss_frost" || e.kind === "boss_paladin" || e.kind === "boss_spore" || e.kind === "boss_obsidian";

    ctx.save();
    ctx.translate(e.x, e.y + (e.kind === "balloon" ? Math.sin(time * 4 + (e.x || 0) * 0.04) * 5 : step));

    // Shadow
    ctx.fillStyle = "rgba(18, 10, 30, 0.36)";
    const shadowY = e.kind === "balloon" ? 28 : (r + 2 - step);
    ctx.beginPath(); ctx.ellipse(0, shadowY, r * 1.0, r * 0.4, 0, 0, Math.PI * 2); ctx.fill();

    // Status tint filters
    let filter = null;
    if (e.hitFlash > 0) filter = "brightness(2.3) contrast(0.7)";
    else if (e.slowTimer > 0) filter = "hue-rotate(155deg) saturate(1.4) brightness(1.1)";
    else if (e.acidTimer > 0) filter = "hue-rotate(65deg) saturate(1.6)";

    if (e.kind === "balloon") {
      drawSprite(ctx, "enemy_balloon", 0, -24, 78, 78, { rot: tilt * 0.6, filter });
    } else if (e.kind === "boar") {
      drawSprite(ctx, "enemy_boar", 0, -6, 74, 74, { rot: tilt * 1.1, filter });
    } else if (e.kind === "boss_frost") {
      ctx.strokeStyle = "rgba(144, 224, 239, 0.72)"; ctx.lineWidth = 3.5;
      ctx.beginPath(); ctx.ellipse(0, 14, 48, 20, 0, 0, Math.PI * 2); ctx.stroke();
      drawSprite(ctx, "enemy_boss_frost", 0, -10, 122, 122, { rot: tilt * 0.7, filter });
    } else if (e.kind === "boss_spore") {
      ctx.strokeStyle = "rgba(192, 132, 252, 0.85)"; ctx.lineWidth = 4;
      ctx.beginPath(); ctx.ellipse(0, 16, 52, 22, 0, 0, Math.PI * 2); ctx.stroke();
      drawSprite(ctx, "enemy_boss_spore", 0, -10, 128, 128, { rot: tilt * 0.7, filter });
    } else if (e.kind === "boss_obsidian") {
      ctx.strokeStyle = "rgba(255, 90, 54, 0.9)"; ctx.lineWidth = 4.5;
      ctx.beginPath(); ctx.ellipse(0, 18, 56, 24, 0, 0, Math.PI * 2); ctx.stroke();
      drawSprite(ctx, "enemy_boss_obsidian", 0, -12, 136, 136, { rot: tilt * 0.6, filter });
      if (e.shieldHp > 0) {
        ctx.save();
        const pulse = 1 + Math.sin(time * 10) * 0.04;
        ctx.fillStyle = "rgba(192, 132, 252, 0.28)";
        ctx.strokeStyle = "#ffd166"; ctx.lineWidth = 4.5;
        ctx.beginPath(); ctx.arc(0, -10, 66 * pulse, 0, Math.PI * 2); ctx.fill(); ctx.stroke();
        drawBar(ctx, 0, -88, 98, 8, e.shieldHp / e.maxShieldHp, "#c084fc");
        ctx.font = "900 11.5px 'Microsoft YaHei'"; ctx.textAlign = "center";
        ctx.strokeStyle = INK; ctx.lineWidth = 3;
        ctx.strokeText("🛡️ 黑曜龙盾! 用爆炒/酸/技能破盾!", 0, -100);
        ctx.fillStyle = "#ffd166";
        ctx.fillText("🛡️ 黑曜龙盾! 用爆炒/酸/技能破盾!", 0, -100);
        ctx.restore();
      }
    } else if (e.kind === "boss_paladin") {
      ctx.strokeStyle = "rgba(255, 209, 102, 0.85)"; ctx.lineWidth = 4;
      ctx.beginPath(); ctx.ellipse(0, 16, 52, 22, 0, 0, Math.PI * 2); ctx.stroke();
      drawSprite(ctx, "enemy_boss_paladin", 0, -10, 126, 126, { rot: tilt * 0.7, filter });
      if (e.shieldHp > 0) {
        ctx.save();
        const pulse = 1 + Math.sin(time * 10) * 0.04;
        ctx.fillStyle = "rgba(255, 215, 70, 0.28)";
        ctx.strokeStyle = "#ffd166"; ctx.lineWidth = 4.5;
        ctx.beginPath(); ctx.arc(0, -8, 60 * pulse, 0, Math.PI * 2); ctx.fill(); ctx.stroke();
        drawBar(ctx, 0, -82, 92, 8, e.shieldHp / e.maxShieldHp, "#ffd166");
        ctx.font = "900 11.5px 'Microsoft YaHei'"; ctx.textAlign = "center";
        ctx.strokeStyle = INK; ctx.lineWidth = 3;
        ctx.strokeText("🛡️ 黄金圣盾! 用爆炒/酸/技能破盾!", 0, -94);
        ctx.fillStyle = "#ffd166";
        ctx.fillText("🛡️ 黄金圣盾! 用爆炒/酸/技能破盾!", 0, -94);
        ctx.restore();
      }
    } else {
      const drawSize = e.kind === "boss" ? 112 : (e.kind === "knight" ? 66 : 60);
      const key = "enemy_" + e.kind;
      drawSprite(ctx, key, 0, -6, drawSize, drawSize, {
        flipX: Boolean(e.fleeing),
        rot: tilt,
        filter
      });
    }

    // Status badges
    if (e.acidTimer > 0) {
      ctx.fillStyle = "#aacc00";
      ctx.strokeStyle = INK; ctx.lineWidth = 2;
      ctx.beginPath(); ctx.arc(r * 0.7, -r * 0.7, 5.5, 0, Math.PI * 2); ctx.fill(); ctx.stroke();
    }
    if (e.stunTimer > 0) {
      for (let i = 0; i < 3; i++) {
        const a = time * 8 + i * 2.1;
        ctx.fillStyle = "#ffd166"; ctx.strokeStyle = INK; ctx.lineWidth = 2;
        ctx.beginPath(); ctx.arc(Math.cos(a) * 16, -r - 12 + Math.sin(a) * 4, 4, 0, Math.PI * 2);
        ctx.fill(); ctx.stroke();
      }
    }

    if (showBar) {
      const barY = isBoss ? -62 : (e.kind === "balloon" ? -64 : -34);
      drawBar(ctx, 0, barY, isBoss ? 92 : 44, isBoss ? 9 : 6, Math.max(0, e.hp / e.maxHp), isBoss ? "#ffd166" : "#ff4d6d");
    }

    ctx.restore();
  }

  // ==========================================================================
  // Hand-Painted Sleeping Baby Elder Dragon (Base Core!)
  // ==========================================================================
  function drawBabyDragon(ctx, x, y, hp, maxHp, time, sneezeAnim = 0) {
    const breath = 1 + Math.sin(time * 2.3) * 0.035;
    const scale = sneezeAnim > 0 ? 1.18 : breath;
    ctx.save();
    ctx.translate(x, y);

    // Shadow
    ctx.fillStyle = "rgba(18, 10, 30, 0.35)";
    ctx.beginPath(); ctx.ellipse(0, 34, 68, 26, 0, 0, Math.PI * 2); ctx.fill();

    drawSprite(ctx, "baby_dragon", 0, 2, 168, 168, {
      scaleX: scale,
      scaleY: 2 - scale,
      filter: sneezeAnim > 0 ? "brightness(1.25) saturate(1.4)" : null
    });

    ctx.font = "900 14px 'Microsoft YaHei', sans-serif";
    ctx.textAlign = "center";
    ctx.strokeStyle = INK; ctx.lineWidth = 4;
    const zText = sneezeAnim > 0 ? "阿——嚏!!" : "Zzz 古龙幼崽";
    ctx.strokeText(zText, -6, -64 + Math.sin(time * 3) * 3);
    ctx.fillStyle = sneezeAnim > 0 ? "#ffd166" : "#fff8eb";
    ctx.fillText(zText, -6, -64 + Math.sin(time * 3) * 3);

    drawBar(ctx, 0, 62, 96, 10, hp / maxHp, "#ff5d73");
    ctx.restore();
  }

  return {
    INK,
    images,
    isReady,
    onAssetLoad,
    roundRect,
    drawBar,
    drawBubble,
    drawSprite,
    drawCrown,
    drawItem,
    drawFire,
    drawIceCube,
    drawCritter,
    drawHero,
    drawEnemy,
    drawBabyDragon
  };
})();
