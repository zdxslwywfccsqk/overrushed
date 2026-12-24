/* ============================================================================
 * OverRushed v1.0 — 3D Animal Hero Roster, KR 5-Skill Tree & Nintendo 3D Models
 * Classic <script> module (NO ES modules). Depends on THREE and window.OverRushed3D.
 * ============================================================================ */

window.OverRushedHeroes3D = (() => {
  "use strict";

  const STORAGE_KEY = "overrushed_v1_heroes";
  const MAX_HERO_LEVEL = 5;
  const STARTER_SKILL_POINTS = 3;
  const POINTS_PER_LEVEL = 2;
  const XP_TABLE = [0, 120, 240, 400, 600, 0];

  const HERO_IDS = ["koala", "kangaroo", "rabbit", "capybara", "platypus"];

  const HERO_CATALOG = {
    koala: {
      id: "koala",
      name: "巴顿 · 瞌睡考拉",
      shortName: "考拉",
      role: "星光光环 / 天雷爆发",
      emoji: "🐨",
      accent: "#f7a8c4",
      stats: { speed: 62, carry: 72, craft: 95, power: 94 },
      baseSpeed: 6.1,
      carryMult: 0.86,
      throwMult: 1.05,
      passiveName: "瞌睡大贤者光环",
      passiveDesc:
        "清醒时散发星辰魔法光环，周围炮台射速 +22% 且大锅烹炒显著加速；每清醒 16 秒就会打盹 5 秒，呼噜波会安抚减速附近敌人。",
      coopHint:
        "🤝 2P合体：队友拍醒或抱起熟睡的考拉，立刻触发「起床气双人天雷」并赋予双方狂暴加速！",
      skills: [
        {
          id: "lightning",
          slot: "主动",
          name: "桉树天雷",
          maxLv: 3,
          defaultLv: 1,
          desc: "挥动黄金桉树魔杖召唤落雷，范围重创并麻痹敌群；双人拍醒触发时威力翻倍。",
          tiers: [
            "落雷伤害 58 / 半径 2.6m / 麻痹 0.7s",
            "落雷伤害 86 / 半径 3.2m / 附带感电易伤",
            "落雷伤害 120 / 半径 3.8m / 连锁 2 道副雷"
          ]
        },
        {
          id: "slowcook",
          slot: "被动",
          name: "慢火出神菜",
          maxLv: 3,
          defaultLv: 0,
          desc: "清醒光环同步加速大锅烹炒与周边炮台射速，并大幅延长锅具防烧糊宽限时间。",
          tiers: [
            "光环烹炒 +25% / 炮台射速 +22%",
            "光环烹炒 +45% / 炮台射速 +30% / 缓糊 +3s",
            "光环烹炒 +70% / 炮台射速 +40% / 光环内不烧糊"
          ]
        },
        {
          id: "snoreheal",
          slot: "被动",
          name: "呼噜美梦波",
          maxLv: 3,
          defaultLv: 0,
          desc: "打盹熟睡时持续散发催眠呼噜波，减速周边敌怪并缓慢修复附近防线与炮台。",
          tiers: [
            "呼噜减速 24% / 半径 3.2m",
            "呼噜减速 36% / 修复周边耐久 +6%",
            "呼噜减速 50% / 修复 +12% / 熟睡期减伤护盾"
          ]
        },
        {
          id: "caffeine",
          slot: "被动",
          name: "起床气咖啡因",
          maxLv: 3,
          defaultLv: 0,
          desc: "被队友拍醒或抱起时轰出「起床气双人天雷」，双方同时获得移速与射速狂暴。",
          tiers: [
            "拍醒天雷 95 伤 / 双人加速 4s",
            "拍醒天雷 145 伤 / 双人加速 6s + 射速 +30%",
            "拍醒天雷 210 伤 / 双人加速 8s + 掉落 1 颗🌟合体核"
          ]
        },
        {
          id: "giant_tree",
          slot: "终极",
          name: "巨型桉树降临",
          maxLv: 3,
          defaultLv: 0,
          desc: "召唤神圣巨型桉树图腾，连续降下星光天雷清场并为双人刷新超频光环。",
          tiers: [
            "持续 6s / 召唤 4 道星光天雷",
            "持续 8s / 召唤 6 道天雷 / 全体炮台超频",
            "持续 10s / 召唤 9 道天雷 / 期间清醒不打盹"
          ]
        }
      ]
    },

    kangaroo: {
      id: "kangaroo",
      name: "杰克 · 拳击袋鼠",
      shortName: "袋鼠",
      role: "重装搬运 / 队友弹射",
      emoji: "🦘",
      accent: "#f97316",
      stats: { speed: 80, carry: 100, craft: 74, power: 95 },
      baseSpeed: 6.9,
      carryMult: 1.0,
      throwMult: 1.35,
      passiveName: "育儿袋恒温快递",
      passiveDesc:
        "搬运任何重物零减速！3D 育儿袋提供额外 1 格随身仓位，并能自动把生辣椒捂热焖熟为爆炒辣椒。",
      coopHint:
        "🤝 2P合体：可直接抱起队友英雄并猛力「袋鼠弹射队友」跨越河道裂谷，落地爆出震荡波！",
      skills: [
        {
          id: "uppercut",
          slot: "主动",
          name: "隔栏重拳",
          maxLv: 3,
          defaultLv: 1,
          desc: "挥动红拳击手套轰出隔栏上勾重拳，穿透矮墙与柜台击飞敌军并打断冲锋。",
          tiers: [
            "重拳伤害 62 / 击退 2.4m",
            "重拳伤害 92 / 击退 3.2m / 眩晕 1.0s",
            "重拳伤害 130 / 击退 4.0m / 路径震晕敌群"
          ]
        },
        {
          id: "riverhop",
          slot: "被动",
          name: "跨河大跳",
          maxLv: 3,
          defaultLv: 0,
          desc: "强力后腿弹跳，可轻松越过溪流裂谷与路障，落地激起环形震荡伤害。",
          tiers: [
            "跳跃距离 +25% / 落地震伤 35",
            "跳跃距离 +45% / 落地震伤 60 / 冷却 -20%",
            "跳跃距离 +65% / 落地震伤 90 / 抱队友同跳"
          ]
        },
        {
          id: "homerun",
          slot: "被动",
          name: "全垒打猛投",
          maxLv: 3,
          defaultLv: 0,
          desc: "投掷食材、弹药与「袋鼠弹射队友」的抛物线射程和落地冲击全面升级。",
          tiers: [
            "投掷射程 +25% / 队友落地冲击 50 伤",
            "投掷射程 +45% / 队友落地冲击 85 伤",
            "投掷射程 +70% / 队友落地附带 1 颗🌟共鸣核"
          ]
        },
        {
          id: "warmpouch",
          slot: "被动",
          name: "育儿袋恒温箱",
          maxLv: 3,
          defaultLv: 0,
          desc: "育儿袋自动将生辣椒焖炒成熟的速度大幅提升，出袋自带高温爆辣强化。",
          tiers: [
            "袋内焖熟 1.0× / 搬运零减速",
            "袋内焖熟 1.5× / 出袋附带烈焰增伤",
            "袋内焖熟 2.2× / 概率双份爆炒辣椒出袋"
          ]
        },
        {
          id: "punch_storm",
          slot: "终极",
          name: "拳王风暴",
          maxLv: 3,
          defaultLv: 0,
          desc: "化作赤红拳影旋风席卷战线，连环重拳击退大批敌怪并震落战利品。",
          tiers: [
            "持续 3.5s / 连环重拳 8 击",
            "持续 4.5s / 连环重拳 12 击 / 牵引敌群",
            "持续 5.5s / 连环重拳 16 击 / 终结升龙爆裂"
          ]
        }
      ]
    },

    rabbit: {
      id: "rabbit",
      name: "露比 · 闪电魔术兔",
      shortName: "魔术兔",
      role: "极速接力 / 戏法复制",
      emoji: "🐰",
      accent: "#c084fc",
      stats: { speed: 100, carry: 76, craft: 88, power: 82 },
      baseSpeed: 7.8,
      carryMult: 0.94,
      throwMult: 1.2,
      passiveName: "礼帽双倍戏法",
      passiveDesc:
        "全员最快闪电移速！戴着紫金魔术高帽，采集与接力传递物资时有概率变出双份戏法道具。",
      coopHint:
        "🤝 2P合体：「爱丽丝怀表」生效期间，队友任意接力接住物资必定爆出双份 🌟 合体共鸣核心！",
      skills: [
        {
          id: "carrots",
          slot: "主动",
          name: "追踪胡萝卜阵",
          maxLv: 3,
          defaultLv: 1,
          desc: "从紫金魔术礼帽甩出一排自动追踪的星光胡萝卜飞弹，精准点杀漏网敌怪。",
          tiers: [
            "3 枚追踪胡萝卜 / 每枚 32 伤",
            "5 枚追踪胡萝卜 / 每枚 44 伤",
            "7 枚追踪胡萝卜 / 每枚 56 伤 + 破甲"
          ]
        },
        {
          id: "hurry",
          slot: "被动",
          name: "兔子急忙",
          maxLv: 3,
          defaultLv: 0,
          desc: "极速步法再升级，冲刺冷却大幅缩短，完成队友抛接后立刻刷新冲刺。",
          tiers: [
            "移速 +8% / 冲刺冷却 -15%",
            "移速 +15% / 冲刺冷却 -28%",
            "移速 +22% / 接力传球立刻重置冲刺"
          ]
        },
        {
          id: "hattrick",
          slot: "被动",
          name: "双倍戏法",
          maxLv: 3,
          defaultLv: 0,
          desc: "出锅、采集或从魔术帽接物时施展帽子戏法，凭空变出第二份同类物资。",
          tiers: [
            "物资复制概率 22%",
            "物资复制概率 38%（含熟辣椒/冰水）",
            "物资复制概率 55%（接力必掉星尘加分）"
          ]
        },
        {
          id: "startrail",
          slot: "被动",
          name: "疾风星轨",
          maxLv: 3,
          defaultLv: 0,
          desc: "奔跑时在身后留下紫色星尘加速轨道，队友踏入立刻同步获得闪电移速。",
          tiers: [
            "星轨持续 3.0s / 队友加速 +20%",
            "星轨持续 4.5s / 队友加速 +32% / 灼伤敌怪",
            "星轨持续 6.0s / 队友加速 +45% / 敌人减速"
          ]
        },
        {
          id: "pocketwatch",
          slot: "终极",
          name: "爱丽丝怀表",
          maxLv: 3,
          defaultLv: 0,
          desc: "高举金色怀表让全场敌人陷入时停缓速，期间队友接力接物 100% 产出双份🌟合体核心！",
          tiers: [
            "敌军缓速 65% 持续 5.0s / 接力双倍🌟核",
            "敌军缓速 80% 持续 6.5s / 双人攻速 +35%",
            "敌军近乎时停 8.0s / 双倍🌟核 + 技能加速回转"
          ]
        }
      ]
    },

    capybara: {
      id: "capybara",
      name: "阿豚 · 情绪稳定大师",
      shortName: "水豚",
      role: "禅意稳态 / 团队双倍",
      emoji: "🦫",
      accent: "#f59e0b",
      stats: { speed: 64, carry: 92, craft: 94, power: 78 },
      baseSpeed: 6.2,
      carryMult: 0.96,
      throwMult: 1.0,
      passiveName: "头顶橘子禅意场",
      passiveDesc:
        "免疫冰面打滑与峡谷狂风！头顶稳稳顶着小橘子，温暖禅意光环可持续为过热龙炮降温、稳住炒锅不烧糊。",
      coopHint:
        "🤝 2P合体：队友站在阿豚禅意光环内，炒菜与合抬重炮瞄准速度 2× 翻倍，拍醒考拉也 2× 更快！",
      skills: [
        {
          id: "zen_tea",
          slot: "主动",
          name: "头顶橘子禅波",
          maxLv: 3,
          defaultLv: 1,
          desc: "轻啜抹茶并顶稳小橘子释放金色禅波，温和击退缓速敌群并瞬间给龙炮降温。",
          tiers: [
            "禅波半径 3.4m / 缓速 40% / 降温 35%",
            "禅波半径 4.2m / 缓速 55% / 降温 60%",
            "禅波半径 5.0m / 缓速 70% / 立刻清零过热"
          ]
        },
        {
          id: "orange_aura",
          slot: "被动",
          name: "头顶小橘子",
          maxLv: 3,
          defaultLv: 0,
          desc: "扩大禅意光环范围，光环内队友烹炒、合抬重炮瞄准与唤醒考拉全面翻倍。",
          tiers: [
            "光环半径 3.2m / 队友效率 ×1.6",
            "光环半径 4.0m / 队友效率 ×2.0 / 稳锅防糊",
            "光环半径 4.8m / 队友效率 ×2.4 / 唤醒考拉 ×2"
          ]
        },
        {
          id: "chill_carry",
          slot: "被动",
          name: "泰山崩于前",
          maxLv: 3,
          defaultLv: 0,
          desc: "免疫冰面打滑、峡谷狂风与敌怪击退，搬运重炮与核心时稳如磐石。",
          tiers: [
            "免疫滑冰狂风 / 搬运移速 96%",
            "免疫击退与眩晕 / 搬运移速 104%",
            "全程霸体稳态 / 光环内队友同步防滑抗风"
          ]
        },
        {
          id: "hot_spring",
          slot: "被动",
          name: "温泉养生汤",
          maxLv: 3,
          defaultLv: 0,
          desc: "周期性在脚下散出暖橘温泉雾气，恢复附近防线耐久并净化冻结与灼烧。",
          tiers: [
            "每 4.0s 恢复周边防线 +5%",
            "每 3.5s 恢复耐久 +9% / 净化异常",
            "每 3.0s 恢复耐久 +14% / 队友持续回能"
          ]
        },
        {
          id: "nirvana",
          slot: "终极",
          name: "绝对情绪稳定领域",
          maxLv: 3,
          defaultLv: 0,
          desc: "展开超大佛系金色结界，敌怪原地佛系慢步，全图大锅瞬熟且龙炮永不过热。",
          tiers: [
            "结界持续 6s / 敌军缓速 60% / 永不过热",
            "结界持续 8s / 敌军缓速 75% / 锅具瞬熟",
            "结界持续 10s / 敌军禅定停步 / 双人全能 ×2"
          ]
        }
      ]
    },

    platypus: {
      id: "platypus",
      name: "佩里 · 两栖特工鸭嘴兽",
      shortName: "鸭嘴兽",
      role: "两栖潜泳 / 剧毒冰爆",
      emoji: "🦆",
      accent: "#14b8a6",
      stats: { speed: 84, carry: 82, craft: 84, power: 90 },
      baseSpeed: 7.1,
      carryMult: 0.92,
      throwMult: 1.18,
      passiveName: "两栖特工涉水",
      passiveDesc:
        "天生可潜泳穿越水域裂谷无视断桥，每次上岸会自动免费捧起一桶「冰水」并随时准备特工毒剂！",
      coopHint:
        "🤝 2P合体：把冰水直接抛给队友，瞬间融合升级为高爆「🌟 剧毒冰爆合体弹」，冻结+剧毒双重清场！",
      skills: [
        {
          id: "venom_dart",
          slot: "主动",
          name: "剧毒飞镖连射",
          maxLv: 3,
          defaultLv: 1,
          desc: "腰带青色药瓶充能，向正前方连射特工剧毒飞镖，附带持续毒伤与破防。",
          tiers: [
            "3 枚毒镖 / 每枚 28 伤 + 3s 中毒",
            "5 枚毒镖 / 每枚 38 伤 + 4s 强毒",
            "7 枚扇形毒镖 / 每枚 48 伤 + 毒爆扩散"
          ]
        },
        {
          id: "aqua_dash",
          slot: "被动",
          name: "特工潜水冲刺",
          maxLv: 3,
          defaultLv: 0,
          desc: "水中游速暴涨且跃出水面自带免费冰水与冰浪击退，传给队友直接融合成毒冰弹。",
          tiers: [
            "水速 +30% / 上岸免费捧冰水",
            "水速 +55% / 跃水击退近身敌怪",
            "水速 +80% / 抛冰水给队友必变🌟剧毒冰爆弹"
          ]
        },
        {
          id: "tail_slap",
          slot: "被动",
          name: "河狸尾神拍",
          maxLv: 3,
          defaultLv: 0,
          desc: "宽大扁平河狸尾横扫拍击，能把近身敌怪拍飞、扑灭火苗并弹反飞来物。",
          tiers: [
            "尾拍伤害 44 / 击退 2.6m",
            "尾拍伤害 70 / 击退 3.4m / 顺手扑灭火苗",
            "尾拍伤害 100 / 击退 4.2m / 拍飞敌弹反伤"
          ]
        },
        {
          id: "bounty_spy",
          slot: "被动",
          name: "特工情报赏金",
          maxLv: 3,
          defaultLv: 0,
          desc: "被毒镖或剧毒冰爆弹标记的敌人倒下后掉落额外赏金与经验，加速炮台升级。",
          tiers: [
            "标记目标赏金 +25%",
            "标记目标赏金 +45% / 英雄经验 +20%",
            "标记目标赏金 +70% / 概率直掉冰水与🌟核"
          ]
        },
        {
          id: "secret_barrage",
          slot: "终极",
          name: "特工毒水空投",
          maxLv: 3,
          defaultLv: 0,
          desc: "呼叫特工总部向战线空投成排青色剧毒冰爆桶，大面积冰冻腐蚀敌军。",
          tiers: [
            "空投 4 枚毒冰爆桶 / 冻结 2.5s",
            "空投 6 枚毒冰爆桶 / 冻结 3.5s + 强酸",
            "空投 9 枚毒冰爆桶 / 全场冰毒风暴 + 掉补给"
          ]
        }
      ]
    }
  };

  /* ==========================================================================
   * 1. KR 5-Skill Tree Progression & Persistence (localStorage)
   * ========================================================================== */

  let _storeCache = null;

  function xpRequired(level) {
    const lv = Math.max(1, Math.floor(Number(level) || 1));
    if (lv >= MAX_HERO_LEVEL) return 0;
    return XP_TABLE[lv] || 600;
  }

  function makeDefaultHeroProgress(heroId) {
    const hero = HERO_CATALOG[heroId];
    const skills = {};
    if (hero) {
      for (let i = 0; i < hero.skills.length; i++) {
        const s = hero.skills[i];
        skills[s.id] = s.defaultLv || 0;
      }
    }
    return {
      level: 1,
      xp: 0,
      points: STARTER_SKILL_POINTS,
      skills
    };
  }

  function sanitizeHeroProgress(heroId, raw) {
    const hero = HERO_CATALOG[heroId];
    const base = makeDefaultHeroProgress(heroId);
    if (!hero || !raw || typeof raw !== "object") return base;

    const level = Math.max(1, Math.min(MAX_HERO_LEVEL, Math.floor(Number(raw.level) || 1)));
    const nextXp = xpRequired(level);
    const xp = level >= MAX_HERO_LEVEL ? 0 : Math.max(0, Math.min(nextXp - 1, Math.floor(Number(raw.xp) || 0)));

    const totalEarned = STARTER_SKILL_POINTS + (level - 1) * POINTS_PER_LEVEL;
    const skills = {};
    let spent = 0;
    for (let i = 0; i < hero.skills.length; i++) {
      const s = hero.skills[i];
      const def = s.defaultLv || 0;
      const savedLv = raw.skills && typeof raw.skills[s.id] === "number" ? Math.floor(raw.skills[s.id]) : def;
      const clamped = Math.max(def, Math.min(s.maxLv || 3, savedLv));
      skills[s.id] = clamped;
      spent += Math.max(0, clamped - def);
    }

    // If corrupted save overspent points, gracefully reset skills to defaults
    if (spent > totalEarned) {
      for (let i = 0; i < hero.skills.length; i++) {
        const s = hero.skills[i];
        skills[s.id] = s.defaultLv || 0;
      }
      spent = 0;
    }

    return {
      level,
      xp,
      points: totalEarned - spent,
      skills
    };
  }

  function loadStore() {
    if (_storeCache) return _storeCache;
    let parsed = {};
    try {
      if (typeof window !== "undefined" && window.localStorage) {
        const raw = window.localStorage.getItem(STORAGE_KEY);
        if (raw) parsed = JSON.parse(raw) || {};
      }
    } catch (_e) {
      parsed = {};
    }
    const clean = {};
    for (let i = 0; i < HERO_IDS.length; i++) {
      const id = HERO_IDS[i];
      clean[id] = sanitizeHeroProgress(id, parsed[id]);
    }
    _storeCache = clean;
    return _storeCache;
  }

  function saveStore() {
    if (!_storeCache) return;
    try {
      if (typeof window !== "undefined" && window.localStorage) {
        window.localStorage.setItem(STORAGE_KEY, JSON.stringify(_storeCache));
      }
    } catch (_e) {
      // Ignore storage quota or sandbox restrictions
    }
  }

  function getProgress(heroId) {
    const id = HERO_CATALOG[heroId] ? heroId : HERO_IDS[0];
    const store = loadStore();
    const p = store[id];
    const totalPoints = STARTER_SKILL_POINTS + (p.level - 1) * POINTS_PER_LEVEL;
    return {
      heroId: id,
      level: p.level,
      xp: p.xp,
      nextXp: xpRequired(p.level),
      maxLevel: MAX_HERO_LEVEL,
      points: p.points,
      totalPoints,
      skills: Object.assign({}, p.skills)
    };
  }

  function getSkillLv(heroId, skillId) {
    const hero = HERO_CATALOG[heroId];
    if (!hero) return 0;
    const store = loadStore();
    const p = store[heroId];
    if (p && typeof p.skills[skillId] === "number") {
      return p.skills[skillId];
    }
    const def = hero.skills.find(s => s.id === skillId);
    return def ? (def.defaultLv || 0) : 0;
  }

  function upgradeSkill(heroId, skillId) {
    const hero = HERO_CATALOG[heroId];
    if (!hero) return false;
    const skill = hero.skills.find(s => s.id === skillId);
    if (!skill) return false;
    const store = loadStore();
    const p = store[heroId];
    const cur = p.skills[skillId] || 0;
    if (p.points <= 0 || cur >= (skill.maxLv || 3)) return false;
    p.skills[skillId] = cur + 1;
    p.points -= 1;
    saveStore();
    return true;
  }

  function resetSkills(heroId) {
    const hero = HERO_CATALOG[heroId];
    if (!hero) return null;
    const store = loadStore();
    const p = store[heroId];
    for (let i = 0; i < hero.skills.length; i++) {
      const s = hero.skills[i];
      p.skills[s.id] = s.defaultLv || 0;
    }
    p.points = STARTER_SKILL_POINTS + (p.level - 1) * POINTS_PER_LEVEL;
    saveStore();
    return getProgress(heroId);
  }

  function grantXp(heroId, amount) {
    const id = HERO_CATALOG[heroId] ? heroId : HERO_IDS[0];
    const store = loadStore();
    const p = store[id];
    const oldLevel = p.level;
    const gain = Math.max(0, Math.floor(Number(amount) || 0));
    let pointsGained = 0;

    if (gain > 0 && p.level < MAX_HERO_LEVEL) {
      p.xp += gain;
      while (p.level < MAX_HERO_LEVEL) {
        const req = xpRequired(p.level);
        if (req > 0 && p.xp >= req) {
          p.xp -= req;
          p.level += 1;
          p.points += POINTS_PER_LEVEL;
          pointsGained += POINTS_PER_LEVEL;
        } else {
          break;
        }
      }
      if (p.level >= MAX_HERO_LEVEL) {
        p.xp = 0;
      }
      saveStore();
    }

    return {
      heroId: id,
      leveledUp: p.level > oldLevel,
      oldLevel,
      newLevel: p.level,
      xp: p.xp,
      nextXp: xpRequired(p.level),
      pointsGained,
      progress: getProgress(id)
    };
  }

  /* ==========================================================================
   * 2. Nintendo-Style Chibi 3D Animal Hero Builder (~1.35m tall, facing +Z)
   * ========================================================================== */

  function getHelpers() {
    const h = window.OverRushed3D;
    if (!h) {
      throw new Error("OverRushedHeroes3D requires window.OverRushed3D (load js/toon_utils.js first).");
    }
    return h;
  }

  function buildPlayerRing(H, playerId) {
    const isP2 = playerId === 2 || playerId === "2" || playerId === "p2" || playerId === "P2";
    const ringColor = isP2 ? 0xff6b8b : 0x4cc9f0;
    const group = new THREE.Group();

    const outer = H.makeRing(0.55, 0.70, ringColor, 0.92);
    outer.position.y = 0.05;
    group.add(outer);

    const inner = H.makeRing(0.45, 0.55, ringColor, 0.25);
    inner.position.y = 0.045;
    group.add(inner);

    // Small directional front arrow pip pointing along +Z
    const pipGeo = new THREE.ConeGeometry(0.14, 0.24, 3);
    pipGeo.rotateX(Math.PI / 2);
    const pipMat = new THREE.MeshBasicMaterial({ color: ringColor, side: THREE.DoubleSide });
    const pip = new THREE.Mesh(pipGeo, pipMat);
    pip.position.set(0, 0.06, 0.80);
    pip.scale.set(1.0, 0.35, 1.0);
    group.add(pip);

    const pipCoreGeo = new THREE.ConeGeometry(0.075, 0.13, 3);
    pipCoreGeo.rotateX(Math.PI / 2);
    const pipCore = new THREE.Mesh(pipCoreGeo, new THREE.MeshBasicMaterial({ color: 0xffffff }));
    pipCore.position.set(0, 0.07, 0.79);
    pipCore.scale.set(1.0, 0.35, 1.0);
    group.add(pipCore);

    return group;
  }

  function buildSwingArc(H) {
    const group = new THREE.Group();
    const arcGeo = new THREE.TorusGeometry(0.84, 0.095, 6, 20, Math.PI * 0.88);
    arcGeo.rotateX(Math.PI / 2);
    const goldMat = H.makeToonMat(0xffd166, {
      emissive: 0xffb703,
      emissiveIntensity: 0.85,
      transparent: true,
      opacity: 0.92,
      unique: true
    });
    const arc = new THREE.Mesh(arcGeo, goldMat);
    arc.scale.set(1.05, 0.32, 1.05);
    arc.rotation.y = -Math.PI * 0.44;
    group.add(arc);

    const innerGeo = new THREE.TorusGeometry(0.76, 0.045, 6, 18, Math.PI * 0.82);
    innerGeo.rotateX(Math.PI / 2);
    const whiteMat = new THREE.MeshBasicMaterial({
      color: 0xfff8dc,
      transparent: true,
      opacity: 0.95
    });
    const innerArc = new THREE.Mesh(innerGeo, whiteMat);
    innerArc.scale.set(1.05, 0.35, 1.05);
    innerArc.rotation.y = -Math.PI * 0.41;
    group.add(innerArc);

    group.position.set(0, 0.72, 0.18);
    group.visible = false;
    return group;
  }

  function buildFeedbackRings(H, heroId) {
    // Rage / Awake / Ult Ring
    const rageRing = new THREE.Group();
    const rOuter = H.makeRing(0.76, 0.94, heroId === "koala" ? 0xf7a8c4 : 0xffd166, 0.78);
    rOuter.position.y = 0.055;
    rageRing.add(rOuter);
    const rSpark = H.makeRing(0.98, 1.08, 0xffd166, 0.55);
    rSpark.position.y = 0.058;
    rageRing.add(rSpark);
    rageRing.visible = false;

    // Zen Aura Ring (always subtle on Capybara, available for all)
    const zenRing = new THREE.Group();
    const zFill = H.makeRing(0.50, 2.75, 0xf59e0b, 0.13);
    zFill.position.y = 0.04;
    zenRing.add(zFill);
    const zRim = H.makeRing(2.65, 2.82, 0xffd166, 0.62);
    zRim.position.y = 0.046;
    zenRing.add(zRim);
    const zMid = H.makeRing(1.55, 1.65, 0xfef08a, 0.35);
    zMid.position.y = 0.044;
    zenRing.add(zMid);
    zenRing.visible = heroId === "capybara";

    // Swim Ripple Ring (for Platypus & swimming states)
    const swimRing = new THREE.Group();
    const s1 = H.makeRing(0.56, 0.80, 0x38d0f2, 0.82);
    s1.position.y = 0.06;
    swimRing.add(s1);
    const s2 = H.makeRing(0.86, 0.99, 0xd8f8ff, 0.62);
    s2.position.y = 0.065;
    swimRing.add(s2);
    swimRing.visible = false;

    return { rageRing, zenRing, swimRing };
  }

  /* ---- KOALA: 巴顿 · 瞌睡考拉 ---- */
  function buildKoalaModel(H, rig) {
    const awake = rig.awakeGroup;

    // STRICT LIGHT COOL PASTEL SAKURA-PINK CABLE-KNIT SWEATER (ZERO ORANGE TINT!)
    const sweaterMain = H.makeToonMat(0xfac8dc);      // Cool pastel sakura pink
    const sweaterCable = H.makeToonMat(0xf2adc7);     // Cable-knit raised braid pink
    const sweaterRib = H.makeToonMat(0xf2b5cc);       // Ribbed collar & cuff pink
    const sweaterLight = H.makeToonMat(0xfde6ef);     // Soft highlight stitch pink
    const furGrey = H.makeToonMat(0x9aa2b2);          // Soft koala grey
    const furDark = H.makeToonMat(0x7c8496);          // Paw & outer ear grey
    const furCream = H.makeToonMat(0xf5f2fa);         // Fluffy ear & chin tuft
    const noseMat = H.makeToonMat(0x282036);          // Iconic dark koala oval nose
    const hatPurple = H.makeToonMat(0x6d3bb8);        // Starry wizard hat deep purple
    const hatConeMat = H.makeToonMat(0x7d4ae0);       // Hat spire lighter purple
    const goldMat = H.makeToonMat(0xffd166, { emissive: 0xffb703, emissiveIntensity: 0.35 });
    const leafMat = H.makeToonMat(0x52b788);
    const leafLightMat = H.makeToonMat(0x74c69d);

    // Body (plump cable-knit sakura-pink sweater)
    const body = new THREE.Group();
    H.addPart(body, new THREE.SphereGeometry(0.37, 16, 14), sweaterMain, [0, 0.54, 0], [0, 0, 0], [1.06, 1.06, 0.96]);
    // Ribbed turtleneck collar & waist hem
    H.addPart(body, new THREE.TorusGeometry(0.24, 0.062, 8, 18), sweaterRib, [0, 0.80, 0.01], [Math.PI / 2, 0, 0]);
    H.addPart(body, new THREE.TorusGeometry(0.34, 0.056, 8, 18), sweaterRib, [0, 0.28, 0], [Math.PI / 2, 0, 0]);

    // Sculpted cable-knit ridges around front, sides & back
    const braidAngles = [-2.4, -1.55, -0.75, 0.0, 0.75, 1.55, 2.4];
    for (let i = 0; i < braidAngles.length; i++) {
      const a = braidAngles[i];
      const bx = Math.sin(a) * 0.36;
      const bz = Math.cos(a) * 0.33;
      H.addPart(
        body,
        new THREE.CapsuleGeometry(0.036, 0.34, 5, 8),
        i % 2 === 0 ? sweaterCable : sweaterLight,
        [bx, 0.54, bz],
        [0, a, 0.06 * (i % 2 === 0 ? 1 : -1)],
        [1.0, 1.0, 0.7]
      );
    }
    // Cute tiny horizontal knit twists on front sweater chest
    [-0.14, 0.14].forEach(cx => {
      H.addPart(body, new THREE.TorusGeometry(0.055, 0.022, 6, 12), sweaterCable, [cx, 0.60, 0.34], [0.15, 0, 0]);
      H.addPart(body, new THREE.TorusGeometry(0.055, 0.022, 6, 12), sweaterLight, [cx, 0.45, 0.35], [0.15, 0, 0]);
    });
    // Pearlescent pastel buttons
    [0.64, 0.52, 0.40].forEach(by => {
      H.addPart(body, new THREE.SphereGeometry(0.03, 8, 8), sweaterLight, [0, by, 0.37], [0, 0, 0], [1, 1, 0.5], false);
    });
    awake.add(body);
    rig.body = body;

    // Legs (stubby koala feet)
    const legL = new THREE.Group();
    legL.position.set(-0.17, 0.24, 0.02);
    H.addPart(legL, new THREE.CapsuleGeometry(0.095, 0.12, 6, 10), furGrey, [0, -0.10, 0]);
    H.addPart(legL, new THREE.SphereGeometry(0.105, 10, 8), furDark, [0, -0.18, 0.05], [0, 0, 0], [1.0, 0.68, 1.25]);
    awake.add(legL);
    rig.legL = legL;

    const legR = new THREE.Group();
    legR.position.set(0.17, 0.24, 0.02);
    H.addPart(legR, new THREE.CapsuleGeometry(0.095, 0.12, 6, 10), furGrey, [0, -0.10, 0]);
    H.addPart(legR, new THREE.SphereGeometry(0.105, 10, 8), furDark, [0, -0.18, 0.05], [0, 0, 0], [1.0, 0.68, 1.25]);
    awake.add(legR);
    rig.legR = legR;

    // Arms (sakura-pink knit sleeves + grey koala paws)
    const armL = new THREE.Group();
    armL.position.set(-0.37, 0.69, 0.04);
    H.addPart(armL, new THREE.CapsuleGeometry(0.095, 0.17, 6, 10), sweaterMain, [-0.04, -0.10, 0.03], [0.22, 0, 0.26]);
    H.addPart(armL, new THREE.TorusGeometry(0.088, 0.03, 6, 12), sweaterRib, [-0.07, -0.19, 0.06], [Math.PI / 2 + 0.2, 0, 0.26]);
    H.addPart(armL, new THREE.SphereGeometry(0.085, 10, 8), furGrey, [-0.08, -0.24, 0.08]);
    awake.add(armL);
    rig.armL = armL;

    const armR = new THREE.Group();
    armR.position.set(0.37, 0.69, 0.04);
    H.addPart(armR, new THREE.CapsuleGeometry(0.095, 0.17, 6, 10), sweaterMain, [0.04, -0.10, 0.03], [0.22, 0, -0.26]);
    H.addPart(armR, new THREE.TorusGeometry(0.088, 0.03, 6, 12), sweaterRib, [0.07, -0.19, 0.06], [Math.PI / 2 + 0.2, 0, -0.26]);
    H.addPart(armR, new THREE.SphereGeometry(0.085, 10, 8), furGrey, [0.08, -0.24, 0.08]);

    // Golden Eucalyptus Wand in right paw!
    const wand = new THREE.Group();
    wand.position.set(0.10, -0.22, 0.14);
    wand.rotation.set(0.75, 0.1, -0.28);
    H.addPart(wand, new THREE.CylinderGeometry(0.028, 0.022, 0.56, 8), H.makeToonMat(0xd9a05b), [0, 0.20, 0]);
    H.addPart(wand, new THREE.OctahedronGeometry(0.115, 0), goldMat, [0, 0.50, 0]);
    H.addPart(wand, new THREE.TorusGeometry(0.125, 0.02, 6, 14), goldMat, [0, 0.50, 0], [0.4, 0.3, 0]);
    // Eucalyptus leaves on wand
    H.addPart(wand, new THREE.SphereGeometry(0.075, 8, 8), leafMat, [-0.09, 0.36, 0.02], [0, 0, 0.7], [0.65, 1.35, 0.35]);
    H.addPart(wand, new THREE.SphereGeometry(0.07, 8, 8), leafLightMat, [0.09, 0.32, -0.02], [0, 0, -0.75], [0.65, 1.3, 0.35]);
    armR.add(wand);
    awake.add(armR);
    rig.armR = armR;

    // Head
    const head = new THREE.Group();
    head.position.set(0, 1.06, 0.02);
    H.addPart(head, new THREE.SphereGeometry(0.34, 16, 14), furGrey, [0, 0, 0], [0, 0, 0], [1.08, 0.96, 0.98]);
    // Fluffy pale chin tuft
    H.addPart(head, new THREE.SphereGeometry(0.16, 10, 8), furCream, [0, -0.14, 0.22], [0, 0, 0], [1.1, 0.75, 0.7], false);
    // Iconic big oval dark koala nose
    H.addPart(head, new THREE.SphereGeometry(0.105, 12, 10), noseMat, [0, -0.02, 0.33], [0, 0, 0], [0.82, 1.25, 0.82]);
    // Eyes + rosy cheeks
    H.addEyes(head, { x: 0.16, y: 0.05, z: 0.29, r: 0.058, cheekColor: 0xf7a8c4, cheekX: 0.25, cheekY: -0.06 });

    // Big round fluffy koala ears
    const earL = new THREE.Group();
    earL.position.set(-0.34, 0.08, -0.02);
    H.addPart(earL, new THREE.SphereGeometry(0.18, 12, 10), furDark, [-0.04, 0, 0], [0, 0, 0], [0.95, 1.05, 0.48]);
    H.addPart(earL, new THREE.SphereGeometry(0.125, 10, 8), furCream, [-0.02, -0.01, 0.06], [0, 0, 0], [0.9, 1.0, 0.38], false);
    head.add(earL);
    rig.earL = earL;

    const earR = new THREE.Group();
    earR.position.set(0.34, 0.08, -0.02);
    H.addPart(earR, new THREE.SphereGeometry(0.18, 12, 10), furDark, [0.04, 0, 0], [0, 0, 0], [0.95, 1.05, 0.48]);
    H.addPart(earR, new THREE.SphereGeometry(0.125, 10, 8), furCream, [0.02, -0.01, 0.06], [0, 0, 0], [0.9, 1.0, 0.38], false);
    head.add(earR);
    rig.earR = earR;

    // Purple Starry Wizard Hat (jaunty angle, bright golden stars)
    const hat = new THREE.Group();
    hat.position.set(0, 0.28, -0.02);
    hat.rotation.set(-0.10, 0, 0.12);
    H.addPart(hat, new THREE.CylinderGeometry(0.47, 0.50, 0.055, 18), hatPurple, [0, 0, 0]);
    H.addPart(hat, new THREE.TorusGeometry(0.28, 0.038, 8, 16), goldMat, [0, 0.05, 0], [Math.PI / 2, 0, 0]);
    H.addPart(hat, new THREE.ConeGeometry(0.29, 0.52, 14), hatConeMat, [0, 0.29, 0]);
    // Cute bent wizard hat tip
    H.addPart(hat, new THREE.ConeGeometry(0.11, 0.26, 10), hatPurple, [0.08, 0.55, -0.06], [-0.45, 0, -0.58]);
    H.addPart(hat, new THREE.OctahedronGeometry(0.065, 0), goldMat, [0.18, 0.61, -0.14]);
    // Golden stars around hat
    const starSpots = [
      [0.14, 0.20, 0.19],
      [-0.17, 0.28, 0.13],
      [0.02, 0.37, -0.16],
      [-0.14, 0.15, -0.18]
    ];
    for (let i = 0; i < starSpots.length; i++) {
      H.addPart(hat, new THREE.OctahedronGeometry(0.048, 0), goldMat, starSpots[i], [0.3, i, 0], [1, 1, 0.45], false);
    }
    head.add(hat);
    awake.add(head);
    rig.head = head;

    // ---- SEPARATE ADORABLE SLEEP GROUP (Curled-up sleeping Koala!) ----
    const sleepGroup = new THREE.Group();
    sleepGroup.visible = false;

    // Soft pastel cloud nap mat underneath
    H.addPart(
      sleepGroup,
      new THREE.CylinderGeometry(0.56, 0.62, 0.08, 16),
      H.makeToonMat(0xf5eeff),
      [0, 0.05, 0],
      [0, 0, 0],
      [1.08, 1, 0.92],
      false
    );

    // Curled-up sleeping body in the EXACT same cool pastel sakura-pink cable-knit sweater
    const sleepBody = new THREE.Group();
    sleepBody.position.set(-0.08, 0.30, -0.05);
    H.addPart(sleepBody, new THREE.SphereGeometry(0.36, 16, 14), sweaterMain, [0, 0, 0], [0, 0, 0], [1.18, 0.80, 0.96]);
    // Same cable-knit ridges wrapped across the sleeping back/side
    [-0.22, -0.07, 0.08, 0.22].forEach((offset, idx) => {
      H.addPart(
        sleepBody,
        new THREE.TorusGeometry(0.32, 0.032, 6, 16),
        idx % 2 === 0 ? sweaterCable : sweaterLight,
        [offset, 0.02, 0],
        [0, Math.PI / 2, 0],
        [0.92, 0.78, 1.0]
      );
    });
    // Ribbed pink collar & cuffs
    H.addPart(sleepBody, new THREE.TorusGeometry(0.22, 0.05, 8, 14), sweaterRib, [0.24, 0.02, 0.14], [0, 0.95, 0]);
    // Curled-up stubby grey hind paws tucked beneath
    H.addPart(sleepBody, new THREE.SphereGeometry(0.11, 10, 8), furGrey, [-0.26, -0.14, 0.22], [0, 0, 0], [1.1, 0.7, 1.2]);
    H.addPart(sleepBody, new THREE.SphereGeometry(0.10, 10, 8), furDark, [-0.32, -0.15, -0.06], [0, 0, 0], [1.0, 0.7, 1.1]);
    // Front sleepy pink sleeve & grey paw acting as pillow
    H.addPart(sleepBody, new THREE.CapsuleGeometry(0.09, 0.18, 6, 8), sweaterMain, [0.18, -0.10, 0.28], [0, 0.4, Math.PI / 2]);
    H.addPart(sleepBody, new THREE.SphereGeometry(0.085, 10, 8), furGrey, [0.30, -0.12, 0.32]);
    sleepGroup.add(sleepBody);
    rig.sleepBody = sleepBody;

    // Resting curled head with closed-eye curved lashes
    const sleepHead = new THREE.Group();
    sleepHead.position.set(0.22, 0.36, 0.20);
    sleepHead.rotation.set(0.20, -0.35, -0.32);
    H.addPart(sleepHead, new THREE.SphereGeometry(0.31, 16, 14), furGrey, [0, 0, 0], [0, 0, 0], [1.06, 0.94, 0.98]);
    // Big oval koala nose
    H.addPart(sleepHead, new THREE.SphereGeometry(0.095, 12, 10), noseMat, [0, -0.02, 0.30], [0, 0, 0], [0.82, 1.22, 0.82]);
    // Closed-eye curved lashes (downward U arcs in dark ink)
    const lashMat = H.makeToonMat(0x241634);
    const lashGeo = new THREE.TorusGeometry(0.068, 0.018, 6, 12, Math.PI);
    H.addPart(sleepHead, lashGeo, lashMat, [-0.14, 0.04, 0.28], [0, 0, Math.PI], [1, 0.85, 0.8], false);
    H.addPart(sleepHead, lashGeo, lashMat, [0.14, 0.04, 0.28], [0, 0, Math.PI], [1, 0.85, 0.8], false);
    // Rosy sleepy cheeks
    H.addPart(sleepHead, new THREE.SphereGeometry(0.065, 8, 8), H.makeToonMat(0xf7a8c4), [-0.22, -0.05, 0.25], [0, 0, 0], [1.2, 0.7, 0.5], false);
    H.addPart(sleepHead, new THREE.SphereGeometry(0.065, 8, 8), H.makeToonMat(0xf7a8c4), [0.22, -0.05, 0.25], [0, 0, 0], [1.2, 0.7, 0.5], false);
    // Fluffy koala ears
    [-1, 1].forEach(side => {
      H.addPart(sleepHead, new THREE.SphereGeometry(0.16, 10, 8), furDark, [side * 0.32, 0.08, -0.02], [0, 0, 0], [0.95, 1.0, 0.45]);
      H.addPart(sleepHead, new THREE.SphereGeometry(0.11, 8, 8), furCream, [side * 0.30, 0.07, 0.04], [0, 0, 0], [0.9, 0.95, 0.35], false);
    });
    // Tilted purple starry wizard hat slumped over sleeping head
    const sleepHat = new THREE.Group();
    sleepHat.position.set(-0.08, 0.24, -0.08);
    sleepHat.rotation.set(-0.28, 0.2, 0.48);
    H.addPart(sleepHat, new THREE.CylinderGeometry(0.42, 0.45, 0.05, 16), hatPurple, [0, 0, 0]);
    H.addPart(sleepHat, new THREE.TorusGeometry(0.25, 0.034, 8, 14), goldMat, [0, 0.04, 0], [Math.PI / 2, 0, 0]);
    H.addPart(sleepHat, new THREE.ConeGeometry(0.26, 0.46, 12), hatConeMat, [0, 0.25, 0]);
    H.addPart(sleepHat, new THREE.OctahedronGeometry(0.055, 0), goldMat, [0.06, 0.48, -0.04]);
    H.addPart(sleepHat, new THREE.OctahedronGeometry(0.045, 0), goldMat, [0.12, 0.20, 0.16], [0, 0, 0], [1, 1, 0.5], false);
    sleepHead.add(sleepHat);
    sleepGroup.add(sleepHead);

    // Golden wand lying beside sleeping koala
    const groundWand = new THREE.Group();
    groundWand.position.set(-0.42, 0.10, 0.36);
    groundWand.rotation.set(Math.PI / 2, 0.4, 0.8);
    H.addPart(groundWand, new THREE.CylinderGeometry(0.024, 0.02, 0.48, 8), H.makeToonMat(0xd9a05b), [0, 0, 0]);
    H.addPart(groundWand, new THREE.OctahedronGeometry(0.095, 0), goldMat, [0, 0.26, 0]);
    sleepGroup.add(groundWand);

    // Animated pulsing translucent cyan sleep bubble!
    const sleepBubble = new THREE.Group();
    sleepBubble.position.set(0.36, 0.42, 0.48);
    const bubbleMat = H.makeToonMat(0x72efdd, {
      emissive: 0x4cc9f0,
      emissiveIntensity: 0.45,
      transparent: true,
      opacity: 0.58,
      unique: true
    });
    H.addPart(sleepBubble, new THREE.SphereGeometry(0.18, 14, 12), bubbleMat, [0, 0, 0], [0, 0, 0], [1, 1, 1], false);
    H.addPart(
      sleepBubble,
      new THREE.SphereGeometry(0.048, 8, 8),
      new THREE.MeshBasicMaterial({ color: 0xffffff, transparent: true, opacity: 0.88 }),
      [-0.06, 0.07, 0.12],
      [0, 0, 0],
      [1, 0.7, 0.6],
      false
    );
    sleepGroup.add(sleepBubble);
    rig.sleepBubble = sleepBubble;

    // Tiny dreamy sparkle motes rising above sleeping koala
    const sleepZGroup = new THREE.Group();
    sleepZGroup.position.set(0.28, 0.68, 0.25);
    const zStarMat = new THREE.MeshBasicMaterial({ color: 0x90e0ef, transparent: true, opacity: 0.85 });
    for (let i = 0; i < 3; i++) {
      const mote = new THREE.Mesh(new THREE.OctahedronGeometry(0.055 + i * 0.018, 0), zStarMat);
      mote.position.set(i * 0.12, i * 0.22, 0);
      sleepZGroup.add(mote);
    }
    sleepGroup.add(sleepZGroup);
    rig.sleepZGroup = sleepZGroup;

    rig.sleepGroup = sleepGroup;
    rig.root.add(sleepGroup);
  }

  /* ---- KANGAROO: 杰克 · 拳击袋鼠 ---- */
  function buildKangarooModel(H, rig) {
    const awake = rig.awakeGroup;
    const furMain = H.makeToonMat(0xd98a42);
    const furDark = H.makeToonMat(0xb56727);
    const furCream = H.makeToonMat(0xfae5c3);
    const pouchInterior = H.makeToonMat(0x5c3317);
    const gloveRed = H.makeToonMat(0xe63946, { emissive: 0xb5172a, emissiveIntensity: 0.12 });
    const gloveShine = H.makeToonMat(0xff6b7a);
    const whiteMat = H.makeToonMat(0xffffff);
    const goldMat = H.makeToonMat(0xffd166);
    const innerEar = H.makeToonMat(0xf4a896);

    // Body
    const body = new THREE.Group();
    H.addPart(body, new THREE.SphereGeometry(0.35, 16, 14), furMain, [0, 0.56, 0], [0, 0, 0], [0.96, 1.15, 0.94]);
    H.addPart(body, new THREE.SphereGeometry(0.27, 14, 12), furCream, [0, 0.55, 0.15], [0, 0, 0], [0.92, 1.05, 0.72], false);

    // 3D Belly Pouch (distinct pocket lip + dark recess + warm stitched cream rim!)
    const pouch = new THREE.Group();
    pouch.position.set(0, 0.44, 0.30);
    H.addPart(pouch, new THREE.CylinderGeometry(0.22, 0.17, 0.24, 14, 1, false, -Math.PI * 0.52, Math.PI * 1.04), furDark, [0, -0.02, 0.02]);
    H.addPart(pouch, new THREE.TorusGeometry(0.20, 0.036, 8, 16, Math.PI * 1.05), furCream, [0, 0.09, 0.02], [Math.PI / 2, 0, -Math.PI * 0.025]);
    H.addPart(pouch, new THREE.CylinderGeometry(0.16, 0.12, 0.06, 12), pouchInterior, [0, 0.07, 0.03], [0, 0, 0], [1, 1, 0.65], false);
    // Championship waist trim
    H.addPart(body, new THREE.TorusGeometry(0.32, 0.032, 6, 18), H.makeToonMat(0x2b2d42), [0, 0.36, 0], [Math.PI / 2, 0, 0]);
    H.addPart(body, new THREE.BoxGeometry(0.13, 0.09, 0.05), goldMat, [0, 0.36, 0.33]);
    body.add(pouch);
    awake.add(body);
    rig.body = body;

    // Springy Kangaroo Legs & big jumping feet
    const legL = new THREE.Group();
    legL.position.set(-0.19, 0.28, -0.02);
    H.addPart(legL, new THREE.SphereGeometry(0.14, 10, 8), furMain, [0, -0.06, -0.02], [0, 0, 0], [0.85, 1.15, 1.05]);
    H.addPart(legL, new THREE.CapsuleGeometry(0.085, 0.20, 6, 8), furDark, [0, -0.21, 0.10], [Math.PI / 2, 0, 0]);
    awake.add(legL);
    rig.legL = legL;

    const legR = new THREE.Group();
    legR.position.set(0.19, 0.28, -0.02);
    H.addPart(legR, new THREE.SphereGeometry(0.14, 10, 8), furMain, [0, -0.06, -0.02], [0, 0, 0], [0.85, 1.15, 1.05]);
    H.addPart(legR, new THREE.CapsuleGeometry(0.085, 0.20, 6, 8), furDark, [0, -0.21, 0.10], [Math.PI / 2, 0, 0]);
    awake.add(legR);
    rig.legR = legR;

    // Thick Kangaroo Balancing Tail (-Z)
    const tail = new THREE.Group();
    tail.position.set(0, 0.32, -0.28);
    H.addPart(tail, new THREE.ConeGeometry(0.14, 0.62, 10), furMain, [0, -0.05, -0.25], [-1.32, 0, 0]);
    H.addPart(tail, new THREE.SphereGeometry(0.07, 8, 8), furDark, [0, -0.10, -0.54]);
    awake.add(tail);
    rig.tail = tail;

    // Arms + ICONIC BIG RED BOXING GLOVES
    function buildBoxingArm(side) {
      const arm = new THREE.Group();
      arm.position.set(side * 0.35, 0.72, 0.06);
      H.addPart(arm, new THREE.CapsuleGeometry(0.075, 0.16, 6, 8), furMain, [side * 0.04, -0.08, 0.08], [0.75, 0, -side * 0.22]);
      // White wrist wrap
      H.addPart(arm, new THREE.CylinderGeometry(0.095, 0.085, 0.10, 10), whiteMat, [side * 0.08, -0.12, 0.22], [1.25, 0, -side * 0.15]);
      // Oversized puffy red boxing glove
      H.addPart(arm, new THREE.SphereGeometry(0.18, 14, 12), gloveRed, [side * 0.09, -0.09, 0.36], [0, 0, 0], [1.02, 0.96, 1.16]);
      // Glove thumb lobe
      H.addPart(arm, new THREE.SphereGeometry(0.08, 10, 8), gloveRed, [side * 0.01, -0.02, 0.31]);
      // Glove highlight
      H.addPart(arm, new THREE.SphereGeometry(0.055, 8, 8), gloveShine, [side * 0.12, 0.02, 0.44], [0, 0, 0], [1.1, 0.65, 0.65], false);
      return arm;
    }
    rig.armL = buildBoxingArm(-1);
    rig.armR = buildBoxingArm(1);
    awake.add(rig.armL);
    awake.add(rig.armR);

    // Head
    const head = new THREE.Group();
    head.position.set(0, 1.09, 0.05);
    H.addPart(head, new THREE.SphereGeometry(0.29, 16, 14), furMain, [0, 0, 0], [0, 0, 0], [0.98, 1.0, 1.05]);
    // Snout
    H.addPart(head, new THREE.SphereGeometry(0.16, 12, 10), furCream, [0, -0.06, 0.24], [0, 0, 0], [1.05, 0.85, 1.15]);
    H.addPart(head, new THREE.SphereGeometry(0.06, 10, 8), H.makeToonMat(0x2b1810), [0, -0.01, 0.40], [0, 0, 0], [1.15, 0.8, 0.85]);
    // Athletic headband (white + red stripe)
    H.addPart(head, new THREE.TorusGeometry(0.285, 0.042, 8, 18), whiteMat, [0, 0.14, 0.01], [Math.PI / 2 - 0.12, 0, 0]);
    H.addPart(head, new THREE.TorusGeometry(0.292, 0.018, 6, 18), gloveRed, [0, 0.14, 0.01], [Math.PI / 2 - 0.12, 0, 0]);
    // Determined eyes + cheeks
    H.addEyes(head, { x: 0.135, y: 0.05, z: 0.25, r: 0.056, cheekColor: 0xf4a261, cheekX: 0.21, cheekY: -0.04 });

    // Tall Kangaroo Ears
    const earL = new THREE.Group();
    earL.position.set(-0.16, 0.25, -0.04);
    H.addPart(earL, new THREE.CapsuleGeometry(0.072, 0.24, 6, 10), furMain, [-0.04, 0.14, -0.02], [-0.15, 0, 0.24]);
    H.addPart(earL, new THREE.CapsuleGeometry(0.042, 0.17, 5, 8), innerEar, [-0.035, 0.13, 0.03], [-0.15, 0, 0.24], [1, 1, 0.5], false);
    head.add(earL);
    rig.earL = earL;

    const earR = new THREE.Group();
    earR.position.set(0.16, 0.25, -0.04);
    H.addPart(earR, new THREE.CapsuleGeometry(0.072, 0.24, 6, 10), furMain, [0.04, 0.14, -0.02], [-0.15, 0, -0.24]);
    H.addPart(earR, new THREE.CapsuleGeometry(0.042, 0.17, 5, 8), innerEar, [0.035, 0.13, 0.03], [-0.15, 0, -0.24], [1, 1, 0.5], false);
    head.add(earR);
    rig.earR = earR;

    awake.add(head);
    rig.head = head;
  }

  /* ---- RABBIT: 露比 · 闪电魔术兔 ---- */
  function buildRabbitModel(H, rig) {
    const awake = rig.awakeGroup;
    const furWhite = H.makeToonMat(0xfff9f5);
    const earPink = H.makeToonMat(0xffb3c6);
    const nosePink = H.makeToonMat(0xff7aa2);
    const vestPurple = H.makeToonMat(0x7b2cbf);
    const hatDeep = H.makeToonMat(0x4c1d95);
    const hatMid = H.makeToonMat(0x6d28d9);
    const goldMat = H.makeToonMat(0xffd166, { emissive: 0xffb703, emissiveIntensity: 0.35 });
    const bowRed = H.makeToonMat(0xff4d6d);
    const inkMat = H.makeToonMat(0x241634);

    // Body (dapper magician waistcoat + coattails)
    const body = new THREE.Group();
    H.addPart(body, new THREE.SphereGeometry(0.32, 16, 14), vestPurple, [0, 0.53, 0], [0, 0, 0], [0.95, 1.08, 0.90]);
    // Crisp white shirt front
    H.addPart(body, new THREE.SphereGeometry(0.22, 12, 10), furWhite, [0, 0.58, 0.16], [0, 0, 0], [0.75, 0.95, 0.58], false);
    // Gold waistcoat buttons
    H.addPart(body, new THREE.SphereGeometry(0.03, 8, 8), goldMat, [-0.08, 0.50, 0.28], [0, 0, 0], [1, 1, 0.6], false);
    H.addPart(body, new THREE.SphereGeometry(0.03, 8, 8), goldMat, [0.08, 0.50, 0.28], [0, 0, 0], [1, 1, 0.6], false);
    // Crimson bow tie
    H.addPart(body, new THREE.ConeGeometry(0.065, 0.11, 6), bowRed, [-0.065, 0.76, 0.26], [0, 0, -Math.PI / 2]);
    H.addPart(body, new THREE.ConeGeometry(0.065, 0.11, 6), bowRed, [0.065, 0.76, 0.26], [0, 0, Math.PI / 2]);
    H.addPart(body, new THREE.SphereGeometry(0.04, 8, 8), bowRed, [0, 0.76, 0.28]);
    // Magician swallowtail coattails at back
    H.addPart(body, new THREE.BoxGeometry(0.16, 0.26, 0.06), hatDeep, [-0.11, 0.34, -0.26], [0.28, 0, -0.14]);
    H.addPart(body, new THREE.BoxGeometry(0.16, 0.26, 0.06), hatDeep, [0.11, 0.34, -0.26], [0.28, 0, 0.14]);
    awake.add(body);
    rig.body = body;

    // Fluffy Cotton-Ball Tail
    const tail = new THREE.Group();
    tail.position.set(0, 0.36, -0.28);
    H.addPart(tail, new THREE.SphereGeometry(0.14, 12, 10), furWhite, [0, 0, -0.05]);
    awake.add(tail);
    rig.tail = tail;

    // Nimble Legs
    const legL = new THREE.Group();
    legL.position.set(-0.15, 0.24, 0.02);
    H.addPart(legL, new THREE.CapsuleGeometry(0.075, 0.12, 6, 8), furWhite, [0, -0.10, 0]);
    H.addPart(legL, new THREE.SphereGeometry(0.095, 10, 8), hatDeep, [0, -0.19, 0.06], [0, 0, 0], [0.95, 0.62, 1.35]);
    awake.add(legL);
    rig.legL = legL;

    const legR = new THREE.Group();
    legR.position.set(0.15, 0.24, 0.02);
    H.addPart(legR, new THREE.CapsuleGeometry(0.075, 0.12, 6, 8), furWhite, [0, -0.10, 0]);
    H.addPart(legR, new THREE.SphereGeometry(0.095, 10, 8), hatDeep, [0, -0.19, 0.06], [0, 0, 0], [0.95, 0.62, 1.35]);
    awake.add(legR);
    rig.legR = legR;

    // Arms + Magician Wand
    const armL = new THREE.Group();
    armL.position.set(-0.32, 0.68, 0.03);
    H.addPart(armL, new THREE.CapsuleGeometry(0.072, 0.16, 6, 8), vestPurple, [-0.03, -0.09, 0.04], [0.3, 0, 0.25]);
    H.addPart(armL, new THREE.SphereGeometry(0.08, 10, 8), furWhite, [-0.06, -0.20, 0.10]);
    awake.add(armL);
    rig.armL = armL;

    const armR = new THREE.Group();
    armR.position.set(0.32, 0.68, 0.03);
    H.addPart(armR, new THREE.CapsuleGeometry(0.072, 0.16, 6, 8), vestPurple, [0.03, -0.09, 0.04], [0.3, 0, -0.25]);
    H.addPart(armR, new THREE.SphereGeometry(0.08, 10, 8), furWhite, [0.06, -0.20, 0.10]);
    // Magician baton with white tip + floating gold sparkle
    const baton = new THREE.Group();
    baton.position.set(0.08, -0.18, 0.16);
    baton.rotation.set(0.85, 0, -0.25);
    H.addPart(baton, new THREE.CylinderGeometry(0.022, 0.022, 0.36, 8), inkMat, [0, 0.14, 0]);
    H.addPart(baton, new THREE.CylinderGeometry(0.025, 0.025, 0.10, 8), furWhite, [0, 0.36, 0]);
    H.addPart(baton, new THREE.OctahedronGeometry(0.065, 0), goldMat, [0, 0.45, 0]);
    armR.add(baton);
    awake.add(armR);
    rig.armR = armR;

    // Head
    const head = new THREE.Group();
    head.position.set(0, 1.03, 0.02);
    H.addPart(head, new THREE.SphereGeometry(0.30, 16, 14), furWhite, [0, 0, 0], [0, 0, 0], [1.05, 0.96, 0.98]);
    // Cute pink bunny nose
    H.addPart(head, new THREE.SphereGeometry(0.05, 10, 8), nosePink, [0, -0.03, 0.30], [0, 0, 0], [1.15, 0.85, 0.8]);
    H.addEyes(head, { x: 0.135, y: 0.05, z: 0.27, r: 0.062, cheekColor: 0xffb3c6, cheekX: 0.22, cheekY: -0.05 });

    // Tall Purple-Gold Magician Top Hat!
    const topHat = new THREE.Group();
    topHat.position.set(0, 0.26, -0.01);
    topHat.rotation.set(-0.06, 0, -0.08);
    H.addPart(topHat, new THREE.CylinderGeometry(0.41, 0.43, 0.05, 18), hatDeep, [0, 0, 0]);
    H.addPart(topHat, new THREE.CylinderGeometry(0.28, 0.23, 0.44, 16), hatMid, [0, 0.24, 0]);
    H.addPart(topHat, new THREE.CylinderGeometry(0.252, 0.242, 0.09, 16), goldMat, [0, 0.075, 0]);
    // Little gold star emblem on top hat band
    H.addPart(topHat, new THREE.OctahedronGeometry(0.065, 0), goldMat, [0, 0.10, 0.26], [0, 0, 0], [1, 1, 0.4], false);
    head.add(topHat);

    // Long Lively Bunny Ears poking out cleanly past the top hat brim!
    const earL = new THREE.Group();
    earL.position.set(-0.22, 0.24, -0.02);
    H.addPart(earL, new THREE.CapsuleGeometry(0.07, 0.36, 6, 10), furWhite, [-0.07, 0.24, 0], [0, 0, 0.28]);
    H.addPart(earL, new THREE.CapsuleGeometry(0.04, 0.28, 5, 8), earPink, [-0.065, 0.23, 0.04], [0, 0, 0.28], [1, 1, 0.45], false);
    head.add(earL);
    rig.earL = earL;

    const earR = new THREE.Group();
    earR.position.set(0.22, 0.24, -0.02);
    H.addPart(earR, new THREE.CapsuleGeometry(0.07, 0.36, 6, 10), furWhite, [0.08, 0.23, 0.02], [0.12, 0, -0.34]);
    H.addPart(earR, new THREE.CapsuleGeometry(0.04, 0.28, 5, 8), earPink, [0.075, 0.22, 0.06], [0.12, 0, -0.34], [1, 1, 0.45], false);
    head.add(earR);
    rig.earR = earR;

    awake.add(head);
    rig.head = head;
  }

  /* ---- CAPYBARA: 阿豚 · 情绪稳定大师 ---- */
  function buildCapybaraModel(H, rig) {
    const awake = rig.awakeGroup;
    const furBrown = H.makeToonMat(0x9c6644);
    const furDark = H.makeToonMat(0x6f4527);
    const furBelly = H.makeToonMat(0xb6845c);
    const scarfCream = H.makeToonMat(0xfefae0);
    const beadWood = H.makeToonMat(0x6c3d1e);
    const beadLight = H.makeToonMat(0x8d5524);
    const orangeMat = H.makeToonMat(0xff7b00, { emissive: 0xff6d00, emissiveIntensity: 0.22 });
    const leafGreen = H.makeToonMat(0x52b788);
    const cupCream = H.makeToonMat(0xf6f0dc);
    const matchaGreen = H.makeToonMat(0x55a630, { emissive: 0x38b000, emissiveIntensity: 0.2 });

    // Plump Cozy Pear-Shaped Body
    const body = new THREE.Group();
    H.addPart(body, new THREE.SphereGeometry(0.41, 16, 14), furBrown, [0, 0.50, 0], [0, 0, 0], [1.08, 1.02, 1.06]);
    H.addPart(body, new THREE.SphereGeometry(0.32, 14, 12), furBelly, [0, 0.46, 0.14], [0, 0, 0], [0.95, 0.90, 0.78], false);

    // Cream Zen Scarf + Trailing End
    H.addPart(body, new THREE.TorusGeometry(0.28, 0.068, 8, 18), scarfCream, [0, 0.78, 0.03], [Math.PI / 2, 0, 0]);
    H.addPart(body, new THREE.BoxGeometry(0.14, 0.28, 0.06), scarfCream, [-0.15, 0.62, 0.35], [-0.22, 0.18, 0.12]);

    // Wooden Prayer Beads Necklace
    const beadCount = 11;
    for (let i = 0; i < beadCount; i++) {
      const a = (i / beadCount) * Math.PI * 2;
      const bx = Math.sin(a) * 0.31;
      const bz = Math.cos(a) * 0.30 + 0.03;
      const by = 0.71 - Math.max(0, Math.cos(a)) * 0.08;
      H.addPart(body, new THREE.SphereGeometry(0.044, 8, 8), i % 2 === 0 ? beadWood : beadLight, [bx, by, bz], [0, 0, 0], [1, 1, 1], false);
    }
    awake.add(body);
    rig.body = body;

    // Tiny cozy stub tail
    const tail = new THREE.Group();
    tail.position.set(0, 0.34, -0.40);
    H.addPart(tail, new THREE.SphereGeometry(0.08, 8, 8), furDark, [0, 0, 0]);
    awake.add(tail);
    rig.tail = tail;

    // Short Stubby Capybara Paws
    const legL = new THREE.Group();
    legL.position.set(-0.20, 0.22, 0.03);
    H.addPart(legL, new THREE.CapsuleGeometry(0.10, 0.10, 6, 10), furDark, [0, -0.09, 0.02]);
    awake.add(legL);
    rig.legL = legL;

    const legR = new THREE.Group();
    legR.position.set(0.20, 0.22, 0.03);
    H.addPart(legR, new THREE.CapsuleGeometry(0.10, 0.10, 6, 10), furDark, [0, -0.09, 0.02]);
    awake.add(legR);
    rig.legR = legR;

    // Cozy Arms + Tiny Green Matcha Teacup in Right Paw
    const armL = new THREE.Group();
    armL.position.set(-0.40, 0.63, 0.05);
    H.addPart(armL, new THREE.CapsuleGeometry(0.09, 0.15, 6, 8), furBrown, [-0.02, -0.08, 0.06], [0.4, 0, 0.24]);
    H.addPart(armL, new THREE.SphereGeometry(0.08, 8, 8), furDark, [-0.04, -0.17, 0.12]);
    awake.add(armL);
    rig.armL = armL;

    const armR = new THREE.Group();
    armR.position.set(0.40, 0.63, 0.05);
    H.addPart(armR, new THREE.CapsuleGeometry(0.09, 0.15, 6, 8), furBrown, [0.02, -0.08, 0.08], [0.75, 0, -0.22]);
    H.addPart(armR, new THREE.SphereGeometry(0.08, 8, 8), furDark, [0.04, -0.14, 0.18]);

    // Tiny Green Matcha Teacup!
    const teacup = new THREE.Group();
    teacup.position.set(0.06, -0.10, 0.28);
    H.addPart(teacup, new THREE.CylinderGeometry(0.105, 0.082, 0.14, 12), cupCream, [0, 0, 0]);
    H.addPart(teacup, new THREE.CylinderGeometry(0.092, 0.092, 0.02, 12), matchaGreen, [0, 0.062, 0], [0, 0, 0], [1, 1, 1], false);
    // Tiny steam wisp
    H.addPart(
      teacup,
      new THREE.SphereGeometry(0.036, 8, 8),
      new THREE.MeshBasicMaterial({ color: 0xffffff, transparent: true, opacity: 0.62 }),
      [0, 0.14, 0],
      [0, 0, 0],
      [0.8, 1.3, 0.8],
      false
    );
    armR.add(teacup);
    awake.add(armR);
    rig.armR = armR;

    // Iconic Blocky-Rounded Serene Capybara Head
    const head = new THREE.Group();
    head.position.set(0, 1.02, 0.08);
    H.addPart(head, new THREE.SphereGeometry(0.32, 16, 14), furBrown, [0, 0, -0.02], [0, 0, 0], [1.02, 0.92, 1.24]);
    // Broad flat-topped snout
    H.addPart(head, new THREE.BoxGeometry(0.36, 0.25, 0.26), furDark, [0, -0.04, 0.28], [0, 0, 0], [1.0, 0.95, 1.0]);
    // Cute nostrils & serene calm smile
    const inkMat = H.makeToonMat(0x241634);
    H.addPart(head, new THREE.SphereGeometry(0.025, 6, 6), inkMat, [-0.07, 0.02, 0.41], [0, 0, 0], [1, 0.7, 0.6], false);
    H.addPart(head, new THREE.SphereGeometry(0.025, 6, 6), inkMat, [0.07, 0.02, 0.41], [0, 0, 0], [1, 0.7, 0.6], false);
    // Serene half-closed zen eyes (tranquil horizontal slits)
    H.addPart(head, new THREE.CapsuleGeometry(0.018, 0.095, 4, 6), inkMat, [-0.20, 0.08, 0.25], [0, 0.42, Math.PI / 2], [1, 1, 1], false);
    H.addPart(head, new THREE.CapsuleGeometry(0.018, 0.095, 4, 6), inkMat, [0.20, 0.08, 0.25], [0, -0.42, Math.PI / 2], [1, 1, 1], false);
    // Warm rosy cheeks
    H.addPart(head, new THREE.SphereGeometry(0.06, 8, 8), H.makeToonMat(0xf4a261), [-0.26, -0.02, 0.22], [0, 0, 0], [1.1, 0.65, 0.6], false);
    H.addPart(head, new THREE.SphereGeometry(0.06, 8, 8), H.makeToonMat(0xf4a261), [0.26, -0.02, 0.22], [0, 0, 0], [1.1, 0.65, 0.6], false);

    // Small Neat Rounded Capybara Ears
    const earL = new THREE.Group();
    earL.position.set(-0.24, 0.22, -0.14);
    H.addPart(earL, new THREE.SphereGeometry(0.085, 10, 8), furDark, [0, 0, 0], [0, 0, 0.3], [0.85, 1.0, 0.55]);
    head.add(earL);
    rig.earL = earL;

    const earR = new THREE.Group();
    earR.position.set(0.24, 0.22, -0.14);
    H.addPart(earR, new THREE.SphereGeometry(0.085, 10, 8), furDark, [0, 0, 0], [0, 0, -0.3], [0.85, 1.0, 0.55]);
    head.add(earR);
    rig.earR = earR;

    // GLOSSY 3D ORANGE MANDARIN WITH GREEN LEAF BALANCED ON HEAD!
    const mandarin = new THREE.Group();
    mandarin.position.set(0, 0.37, 0.04);
    H.addPart(mandarin, new THREE.SphereGeometry(0.185, 16, 14), orangeMat, [0, 0, 0], [0, 0, 0], [1.12, 0.86, 1.12]);
    // Glossy shine dot
    H.addPart(
      mandarin,
      new THREE.SphereGeometry(0.042, 8, 8),
      new THREE.MeshBasicMaterial({ color: 0xfff3d6 }),
      [-0.07, 0.08, 0.13],
      [0, 0, 0],
      [1.2, 0.7, 0.6],
      false
    );
    // Stem + bright green leaf
    H.addPart(mandarin, new THREE.CylinderGeometry(0.018, 0.022, 0.08, 6), furDark, [0, 0.16, 0]);
    H.addPart(mandarin, new THREE.SphereGeometry(0.085, 8, 8), leafGreen, [0.08, 0.19, 0.02], [0.15, 0.2, -0.62], [1.35, 0.52, 0.75]);
    head.add(mandarin);
    rig.mandarin = mandarin;

    awake.add(head);
    rig.head = head;
  }

  /* ---- PLATYPUS: 佩里 · 两栖特工鸭嘴兽 ---- */
  function buildPlatypusModel(H, rig) {
    const awake = rig.awakeGroup;
    const tealBody = H.makeToonMat(0x14998e);
    const tealDark = H.makeToonMat(0x126e68);
    const tealBelly = H.makeToonMat(0x52c4b8);
    const billOrange = H.makeToonMat(0xff8c1a, { emissive: 0xe85d04, emissiveIntensity: 0.12 });
    const fedoraBrown = H.makeToonMat(0x6f4518);
    const fedoraRibbon = H.makeToonMat(0x3a2010);
    const bandanaRed = H.makeToonMat(0xe63946);
    const beltLeather = H.makeToonMat(0x4a2c16);
    const brassMat = H.makeToonMat(0xe9c46a, { emissive: 0xd4a373, emissiveIntensity: 0.2 });
    const vialCyan = H.makeToonMat(0x00f5d4, {
      emissive: 0x00bbf9,
      emissiveIntensity: 0.85,
      transparent: true,
      opacity: 0.88,
      unique: true
    });
    const tailBrown = H.makeToonMat(0xc97b36);
    const tailRidge = H.makeToonMat(0x8c4e1f);

    // Body (plump teal-brown agent platypus)
    const body = new THREE.Group();
    H.addPart(body, new THREE.SphereGeometry(0.36, 16, 14), tealBody, [0, 0.52, 0], [0, 0, 0], [1.05, 1.06, 0.98]);
    H.addPart(body, new THREE.SphereGeometry(0.27, 12, 10), tealBelly, [0, 0.49, 0.15], [0, 0, 0], [0.92, 0.92, 0.68], false);
    // Subtle dark teal-brown back cape shading
    H.addPart(body, new THREE.SphereGeometry(0.30, 12, 10), tealDark, [0, 0.55, -0.14], [0, 0, 0], [0.96, 0.95, 0.72], false);

    // Red Neck Bandana + Front Triangle Bib + Back Knots
    H.addPart(body, new THREE.TorusGeometry(0.25, 0.052, 8, 16), bandanaRed, [0, 0.78, 0.02], [Math.PI / 2, 0, 0]);
    H.addPart(body, new THREE.ConeGeometry(0.16, 0.22, 4), bandanaRed, [0, 0.65, 0.30], [Math.PI + 0.25, Math.PI / 4, 0], [1.1, 1.0, 0.4]);
    H.addPart(body, new THREE.CapsuleGeometry(0.036, 0.14, 4, 6), bandanaRed, [-0.07, 0.72, -0.27], [-0.7, 0, 0.3]);
    H.addPart(body, new THREE.CapsuleGeometry(0.036, 0.14, 4, 6), bandanaRed, [0.07, 0.72, -0.27], [-0.7, 0, -0.3]);

    // Brass Utility Belt + Glowing Cyan Potion Vial!
    H.addPart(body, new THREE.TorusGeometry(0.355, 0.042, 8, 18), beltLeather, [0, 0.40, 0], [Math.PI / 2, 0, 0]);
    H.addPart(body, new THREE.BoxGeometry(0.14, 0.11, 0.06), brassMat, [0, 0.40, 0.36]);
    // Left brass spy pouch
    H.addPart(body, new THREE.BoxGeometry(0.11, 0.13, 0.09), brassMat, [-0.36, 0.39, 0.08], [0, 0.2, 0]);
    // Right hip glowing cyan potion vial!
    const vial = new THREE.Group();
    vial.position.set(0.37, 0.39, 0.12);
    vial.rotation.set(0.15, 0, -0.18);
    H.addPart(vial, new THREE.CylinderGeometry(0.058, 0.064, 0.17, 10), vialCyan, [0, 0, 0]);
    H.addPart(vial, new THREE.CylinderGeometry(0.042, 0.046, 0.05, 8), brassMat, [0, 0.10, 0]);
    H.addPart(vial, new THREE.CylinderGeometry(0.034, 0.034, 0.045, 8), beltLeather, [0, 0.135, 0]);
    body.add(vial);
    rig.potionVial = vial;

    awake.add(body);
    rig.body = body;

    // Iconic WIDE FLAT BEAVER TAIL (-Z)
    const tail = new THREE.Group();
    tail.position.set(0, 0.32, -0.32);
    H.addPart(tail, new THREE.BoxGeometry(0.34, 0.075, 0.54), tailBrown, [0, -0.02, -0.24], [-0.12, 0, 0]);
    // Rounded tail tip
    H.addPart(tail, new THREE.CylinderGeometry(0.17, 0.17, 0.074, 12), tailBrown, [0, -0.05, -0.50], [-0.12, 0, 0]);
    // Crosshatch ridge strips for instant beaver-tail read
    [-0.14, -0.28, -0.42].forEach(tz => {
      H.addPart(tail, new THREE.BoxGeometry(0.35, 0.085, 0.032), tailRidge, [0, -0.02 + tz * 0.08, tz], [-0.12, 0, 0], [1, 1, 1], false);
    });
    awake.add(tail);
    rig.tail = tail;

    // Webbed Orange Feet
    const legL = new THREE.Group();
    legL.position.set(-0.18, 0.22, 0.02);
    H.addPart(legL, new THREE.CapsuleGeometry(0.08, 0.10, 6, 8), tealDark, [0, -0.08, 0]);
    H.addPart(legL, new THREE.BoxGeometry(0.18, 0.06, 0.24), billOrange, [0, -0.17, 0.08]);
    awake.add(legL);
    rig.legL = legL;

    const legR = new THREE.Group();
    legR.position.set(0.18, 0.22, 0.02);
    H.addPart(legR, new THREE.CapsuleGeometry(0.08, 0.10, 6, 8), tealDark, [0, -0.08, 0]);
    H.addPart(legR, new THREE.BoxGeometry(0.18, 0.06, 0.24), billOrange, [0, -0.17, 0.08]);
    awake.add(legR);
    rig.legR = legR;

    // Agile Teal Arms with Webbed Paws
    const armL = new THREE.Group();
    armL.position.set(-0.36, 0.66, 0.04);
    H.addPart(armL, new THREE.CapsuleGeometry(0.08, 0.16, 6, 8), tealBody, [-0.04, -0.09, 0.04], [0.32, 0, 0.26]);
    H.addPart(armL, new THREE.SphereGeometry(0.075, 8, 8), billOrange, [-0.08, -0.20, 0.10], [0, 0, 0], [1.1, 0.65, 1.25]);
    awake.add(armL);
    rig.armL = armL;

    const armR = new THREE.Group();
    armR.position.set(0.36, 0.66, 0.04);
    H.addPart(armR, new THREE.CapsuleGeometry(0.08, 0.16, 6, 8), tealBody, [0.04, -0.09, 0.04], [0.32, 0, -0.26]);
    H.addPart(armR, new THREE.SphereGeometry(0.075, 8, 8), billOrange, [0.08, -0.20, 0.10], [0, 0, 0], [1.1, 0.65, 1.25]);
    awake.add(armR);
    rig.armR = armR;

    // Head + BRIGHT ORANGE DUCK BILL + BROWN DETECTIVE FEDORA
    const head = new THREE.Group();
    head.position.set(0, 1.03, 0.03);
    H.addPart(head, new THREE.SphereGeometry(0.31, 16, 14), tealBody, [0, 0, 0], [0, 0, 0], [1.06, 0.94, 1.0]);

    // Huge readable flat bright orange duck bill!
    const bill = new THREE.Group();
    bill.position.set(0, -0.05, 0.34);
    H.addPart(bill, new THREE.BoxGeometry(0.32, 0.11, 0.28), billOrange, [0, 0, 0.02]);
    H.addPart(bill, new THREE.CylinderGeometry(0.16, 0.16, 0.108, 14), billOrange, [0, 0, 0.14], [0, 0, 0], [1.0, 1.0, 0.85]);
    // Tiny nostril dots on bill
    const dotMat = H.makeToonMat(0x6b2d0c);
    H.addPart(bill, new THREE.SphereGeometry(0.022, 6, 6), dotMat, [-0.06, 0.056, 0.12], [0, 0, 0], [1, 0.5, 1], false);
    H.addPart(bill, new THREE.SphereGeometry(0.022, 6, 6), dotMat, [0.06, 0.056, 0.12], [0, 0, 0], [1, 0.5, 1], false);
    head.add(bill);

    // Sharp secret-agent eyes peeking below the fedora brim
    H.addEyes(head, { x: 0.145, y: 0.06, z: 0.27, r: 0.062, cheekColor: 0x48bfe3, cheekX: 0.23, cheekY: -0.04 });

    // Classic Brown Detective Fedora!
    const fedora = new THREE.Group();
    fedora.position.set(0, 0.24, 0.02);
    fedora.rotation.set(0.08, 0, -0.05);
    // Wide oval detective brim
    H.addPart(fedora, new THREE.CylinderGeometry(0.45, 0.47, 0.05, 18), fedoraBrown, [0, 0, 0], [0, 0, 0], [1.02, 1.0, 1.15]);
    // Pinched detective crown
    H.addPart(fedora, new THREE.CylinderGeometry(0.24, 0.28, 0.24, 14), fedoraBrown, [0, 0.13, -0.02], [0, 0, 0], [0.95, 1.0, 1.12]);
    // Dark chocolate ribbon band
    H.addPart(fedora, new THREE.CylinderGeometry(0.272, 0.282, 0.075, 14), fedoraRibbon, [0, 0.06, -0.02], [0, 0, 0], [0.96, 1.0, 1.13]);
    // Subtle top dent ridge
    H.addPart(fedora, new THREE.BoxGeometry(0.10, 0.045, 0.34), fedoraRibbon, [0, 0.245, -0.02], [0, 0, 0], [1, 1, 1], false);
    head.add(fedora);

    // Stubby ear pivots so rig.earL/earR stay non-null
    rig.earL = new THREE.Group();
    rig.earR = new THREE.Group();
    head.add(rig.earL);
    head.add(rig.earR);

    awake.add(head);
    rig.head = head;
  }

  function createHeroMesh(heroId, playerId = 1) {
    const H = getHelpers();
    const id = HERO_CATALOG[heroId] ? heroId : "koala";
    const hero = HERO_CATALOG[id];
    const pid = playerId === 2 || playerId === "2" || playerId === "p2" || playerId === "P2" ? 2 : 1;

    const root = new THREE.Group();
    root.name = `hero_${id}_p${pid}`;

    const shadowBlob = H.makeShadowBlob(0.62, 0.30);
    shadowBlob.position.y = 0.03;
    root.add(shadowBlob);

    const playerRing = buildPlayerRing(H, pid);
    root.add(playerRing);

    const { rageRing, zenRing, swimRing } = buildFeedbackRings(H, id);
    root.add(rageRing);
    root.add(zenRing);
    root.add(swimRing);

    const swingArcMesh = buildSwingArc(H);
    root.add(swingArcMesh);

    const awakeGroup = new THREE.Group();
    root.add(awakeGroup);

    // Hold anchor in front of hands where carried items/critters attach!
    const holdAnchor = new THREE.Group();
    holdAnchor.position.set(0, 0.72, 0.58);
    awakeGroup.add(holdAnchor);

    // Belly pouch anchor (featured on Kangaroo, safe anchor on all)
    const pouchAnchor = new THREE.Group();
    pouchAnchor.position.set(0, 0.45, 0.36);
    awakeGroup.add(pouchAnchor);

    const defaultBg = pid === 2 ? "#ffe5ee" : "#e0f7ff";
    const defaultFg = pid === 2 ? "#9d174d" : "#075985";
    const defaultLabel = `P${pid} ${hero.shortName}`;
    const statusTag = H.makeBillboardTag(defaultLabel, defaultBg, defaultFg);
    statusTag.position.set(0, id === "rabbit" ? 2.28 : 2.08, 0);
    root.add(statusTag);

    // 3D floating drowsy / sleep gauge bar (used by Koala)
    const drowsyBar = H.make3DBar(1.05, 0.13, 0x80ed99);
    drowsyBar.position.set(0, 1.78, 0);
    drowsyBar.rotation.x = -0.55;
    drowsyBar.visible = id === "koala";
    root.add(drowsyBar);

    const rig = {
      root,
      heroId: id,
      playerId: pid,
      defaultLabel,
      defaultBg,
      defaultFg,
      shadowBlob,
      playerRing,
      awakeGroup,
      sleepGroup: null,
      sleepBubble: null,
      sleepZGroup: null,
      sleepBody: null,
      body: null,
      head: null,
      armL: null,
      armR: null,
      legL: null,
      legR: null,
      tail: null,
      earL: null,
      earR: null,
      mandarin: null,
      potionVial: null,
      holdAnchor,
      pouchAnchor,
      swingArcMesh,
      rageRing,
      zenRing,
      swimRing,
      statusTag,
      drowsyBar,
      walkPhase: 0,
      baseTagY: id === "rabbit" ? 2.28 : 2.08
    };

    if (id === "koala") {
      buildKoalaModel(H, rig);
    } else if (id === "kangaroo") {
      buildKangarooModel(H, rig);
    } else if (id === "rabbit") {
      buildRabbitModel(H, rig);
    } else if (id === "capybara") {
      buildCapybaraModel(H, rig);
    } else if (id === "platypus") {
      buildPlatypusModel(H, rig);
    }

    root.userData.rig = rig;
    root.userData.heroId = id;
    root.userData.playerId = pid;
    return root;
  }

  /* ==========================================================================
   * 3. Expressive Nintendo 2.5D Animation Loop
   * ========================================================================== */

  function lerpAngle(current, target, alpha) {
    let diff = target - current;
    while (diff > Math.PI) diff -= Math.PI * 2;
    while (diff < -Math.PI) diff += Math.PI * 2;
    return current + diff * Math.min(1, Math.max(0, alpha));
  }

  function animateHeroMesh(mesh, player, dt = 0.016, time = 0) {
    if (!mesh || !mesh.userData || !mesh.userData.rig) return;
    const rig = mesh.userData.rig;
    const p = player || {};
    const safeDt = Math.min(0.1, Math.max(0.001, Number(dt) || 0.016));
    const t = Number(time) || 0;
    const heroId = p.heroId || rig.heroId;

    // 1) Smooth facing rotation (model faces +Z locally -> atan2(fx, fz))
    const fx = typeof p.fx === "number" ? p.fx : (typeof p.facingX === "number" ? p.facingX : (typeof p.dirX === "number" ? p.dirX : 0));
    const fz = typeof p.fz === "number" ? p.fz : (typeof p.facingZ === "number" ? p.facingZ : (typeof p.dirZ === "number" ? p.dirZ : 0));
    if (fx * fx + fz * fz > 0.0004) {
      const targetYaw = Math.atan2(fx, fz);
      mesh.rotation.y = lerpAngle(mesh.rotation.y, targetYaw, safeDt * 16);
    }

    // Keep 3D drowsy bar cleanly facing the 2.5D camera despite hero rotation
    if (rig.drowsyBar) {
      rig.drowsyBar.rotation.y = -mesh.rotation.y;
    }

    // 2) Compute horizontal movement intensity
    let moveSpeed = 0;
    if (typeof p.vx === "number" || typeof p.vz === "number") {
      moveSpeed = Math.hypot(p.vx || 0, p.vz || 0);
    } else if (typeof p.speed === "number") {
      moveSpeed = p.speed;
    } else if (p.moving) {
      moveSpeed = 6.0;
    }
    const moveFactor = Math.min(1.35, moveSpeed / 5.5);

    // 3) Koala Sleep vs Awake Mode
    const isSleeping = heroId === "koala" && ((typeof p.sleepTimer === "number" && p.sleepTimer > 0) || p.sleeping === true);
    if (rig.sleepGroup) {
      rig.awakeGroup.visible = !isSleeping;
      rig.sleepGroup.visible = isSleeping;
    } else {
      rig.awakeGroup.visible = true;
    }

    // 4) Jump / Launch Vertical Arc (`hopArc`)
    const hopY = Math.max(
      0,
      typeof p.hopArc === "number" ? p.hopArc : (typeof p.hopY === "number" ? p.hopY : (typeof p.jumpY === "number" ? p.jumpY : 0))
    );
    const isSwimming = Boolean(p.isSwimming || p.inWater || p.swimming);
    const isHolding = Boolean(p.holding || p.carried || p.carrying || p.carryItem || (rig.holdAnchor && rig.holdAnchor.children.length > 0));

    // Shadow shrinks naturally as hero leaps into the air
    if (rig.shadowBlob) {
      const sScale = 1 / (1 + hopY * 0.38);
      rig.shadowBlob.scale.set(sScale, sScale, 1);
      rig.shadowBlob.visible = !isSwimming;
    }

    if (isSleeping && rig.sleepGroup) {
      // Curled-up breathing + pulsing translucent cyan sleep bubble!
      const breath = Math.sin(t * 2.6);
      rig.sleepGroup.position.y = hopY;
      if (rig.sleepBody) {
        rig.sleepBody.scale.set(1 + breath * 0.04, 1 - breath * 0.04, 1 + breath * 0.03);
      }
      if (rig.sleepBubble) {
        const bubbleScale = 0.72 + (Math.sin(t * 2.6 - 0.6) * 0.5 + 0.5) * 0.58;
        rig.sleepBubble.scale.setScalar(bubbleScale);
        rig.sleepBubble.position.y = 0.40 + Math.sin(t * 2.6) * 0.04;
      }
      if (rig.sleepZGroup) {
        for (let i = 0; i < rig.sleepZGroup.children.length; i++) {
          const mote = rig.sleepZGroup.children[i];
          const phase = (t * 0.75 + i * 0.33) % 1;
          mote.position.y = phase * 0.72;
          mote.position.x = Math.sin(t * 2.2 + i * 1.5) * 0.14 + i * 0.06;
          mote.rotation.y = t * 2.0 + i;
          const sc = Math.sin(phase * Math.PI);
          mote.scale.setScalar(Math.max(0.01, sc));
        }
      }
    } else {
      // 5) Nintendo Walk Waddle + Squash & Stretch Bounce
      const freq = heroId === "rabbit" ? 13.5 : (heroId === "capybara" ? 8.5 : 11.0);
      if (moveFactor > 0.06) {
        rig.walkPhase += safeDt * freq * (0.65 + moveFactor * 0.55);
      } else {
        // Gentle idle breathing cycle
        rig.walkPhase += safeDt * 2.4;
      }

      const wSin = Math.sin(rig.walkPhase);
      const wCos = Math.cos(rig.walkPhase);
      const bounce = moveFactor > 0.06 ? Math.abs(wSin) * (heroId === "kangaroo" ? 0.16 : 0.10) * moveFactor : Math.sin(t * 3.0) * 0.02;

      const swimSink = isSwimming ? -0.28 + Math.sin(t * 5.2) * 0.05 : 0;
      rig.awakeGroup.position.y = hopY + bounce + swimSink;

      // Playful left-right waddle roll & forward sprint lean
      const waddleAmp = heroId === "capybara" ? 0.055 : 0.11;
      rig.awakeGroup.rotation.z = moveFactor > 0.06 ? wSin * waddleAmp * Math.min(1, moveFactor) : 0;
      rig.awakeGroup.rotation.x = isSwimming
        ? 0.28 + Math.sin(t * 4.5) * 0.06
        : (hopY > 0.05 ? 0.18 : moveFactor * 0.08);

      // Squash & stretch
      if (hopY > 0.05) {
        const stretch = Math.min(0.18, hopY * 0.11);
        rig.awakeGroup.scale.set(1 - stretch * 0.45, 1 + stretch, 1 - stretch * 0.45);
      } else if (moveFactor > 0.06) {
        const sq = Math.abs(wSin) * 0.06 * Math.min(1, moveFactor);
        rig.awakeGroup.scale.set(1 - sq * 0.5, 1 + sq, 1 - sq * 0.5);
      } else {
        const idleSq = Math.sin(t * 3.0) * 0.022;
        rig.awakeGroup.scale.set(1 + idleSq * 0.5, 1 - idleSq, 1 + idleSq * 0.5);
      }

      // Legs swing
      const legSwing = moveFactor > 0.06 ? wSin * 0.68 * Math.min(1.15, moveFactor) : 0;
      if (rig.legL) rig.legL.rotation.x = isSwimming ? Math.sin(t * 12) * 0.65 : legSwing;
      if (rig.legR) rig.legR.rotation.x = isSwimming ? -Math.sin(t * 12) * 0.65 : -legSwing;

      // Arms swing (or raise forward when carrying / punching / swinging!)
      const swingAnim = typeof p.swingAnim === "number" ? p.swingAnim : 0;
      if (isHolding) {
        if (rig.armL) rig.armL.rotation.x = -1.10 + wCos * 0.08 * moveFactor;
        if (rig.armR) rig.armR.rotation.x = -1.10 - wCos * 0.08 * moveFactor;
      } else if (swingAnim > 0) {
        const slashWave = Math.sin(swingAnim * Math.PI * 3.5);
        if (rig.armR) rig.armR.rotation.x = -1.45 - slashWave * 0.45;
        if (rig.armL) rig.armL.rotation.x = heroId === "kangaroo" ? -1.15 + slashWave * 0.35 : 0.35;
      } else if (isSwimming) {
        if (rig.armL) rig.armL.rotation.x = -0.85 + Math.sin(t * 10) * 0.45;
        if (rig.armR) rig.armR.rotation.x = -0.85 - Math.sin(t * 10) * 0.45;
      } else {
        const guardOffset = heroId === "kangaroo" ? -0.42 : 0;
        if (rig.armL) rig.armL.rotation.x = guardOffset - legSwing * 0.82;
        if (rig.armR) rig.armR.rotation.x = guardOffset + legSwing * 0.82;
      }

      // Head bob + expressive ear twitch + balanced mandarin!
      if (rig.head) {
        rig.head.rotation.z = -rig.awakeGroup.rotation.z * 0.45;
        rig.head.rotation.x = Math.sin(t * 2.8) * 0.035;
      }
      if (rig.mandarin) {
        // Capybara's mandarin orange stays comically zen & rock-steady on top of head!
        rig.mandarin.rotation.z = -rig.awakeGroup.rotation.z * 0.9;
        rig.mandarin.position.y = 0.37 + Math.sin(t * 3.0) * 0.008;
      }
      if (rig.earL && rig.earR) {
        if (heroId === "rabbit") {
          // Lively rapid bunny ear twitch
          const twitch = Math.sin(t * 8.5) * 0.10 + (Math.sin(t * 2.3) > 0.86 ? Math.sin(t * 28) * 0.16 : 0);
          rig.earL.rotation.z = twitch + moveFactor * 0.14;
          rig.earR.rotation.z = -twitch * 0.85 - moveFactor * 0.14;
        } else {
          const eBob = Math.sin(t * 4.2) * 0.05 + moveFactor * wSin * 0.07;
          rig.earL.rotation.z = eBob;
          rig.earR.rotation.z = -eBob;
        }
      }
      if (rig.tail) {
        if (heroId === "platypus") {
          const wagFreq = isSwimming ? 16 : (moveFactor > 0.06 ? 11 : 4.2);
          rig.tail.rotation.y = Math.sin(t * wagFreq) * (isSwimming ? 0.45 : 0.24);
          rig.tail.rotation.x = isSwimming ? Math.sin(t * 14) * 0.22 : 0;
        } else if (heroId === "kangaroo") {
          rig.tail.rotation.x = Math.sin(rig.walkPhase) * 0.12 * Math.max(0.25, moveFactor);
        } else {
          rig.tail.rotation.y = Math.sin(t * 6.0) * 0.14;
        }
      }
    }

    // 6) Golden Crescent Swing Arc Animation
    const swingAnim = typeof p.swingAnim === "number" ? p.swingAnim : 0;
    if (rig.swingArcMesh) {
      if (swingAnim > 0) {
        rig.swingArcMesh.visible = true;
        const progress = Math.max(0, Math.min(1, 1 - swingAnim / 0.28));
        rig.swingArcMesh.rotation.y = -0.85 + progress * 1.7;
        const s = 0.82 + Math.sin(progress * Math.PI) * 0.42;
        rig.swingArcMesh.scale.set(s, 1, s);
      } else {
        rig.swingArcMesh.visible = false;
      }
    }

    // 7) Aura / Rage / Zen / Swim Visual Feedback Rings
    if (rig.rageRing) {
      const rageActive = Boolean(
        (typeof p.rageTimer === "number" && p.rageTimer > 0) ||
        (typeof p.caffeineTimer === "number" && p.caffeineTimer > 0) ||
        (typeof p.ultTimer === "number" && p.ultTimer > 0) ||
        p.auraActive
      );
      const koalaAwakeAura = heroId === "koala" && !isSleeping;
      rig.rageRing.visible = rageActive || koalaAwakeAura;
      if (rig.rageRing.visible) {
        const pulse = rageActive ? (1.05 + Math.sin(t * 10) * 0.12) : (0.94 + Math.sin(t * 3.2) * 0.05);
        rig.rageRing.scale.set(pulse, 1, pulse);
        rig.rageRing.rotation.y = t * (rageActive ? 3.2 : 0.9);
      }
    }

    if (rig.zenRing) {
      const zenOn = heroId === "capybara" || Boolean(p.zenAuraActive || p.inZenAura);
      rig.zenRing.visible = zenOn;
      if (zenOn) {
        const ultBoost = typeof p.ultTimer === "number" && p.ultTimer > 0 ? 1.32 : 1.0;
        const pulse = ultBoost * (0.96 + Math.sin(t * 2.6) * 0.05);
        rig.zenRing.scale.set(pulse, 1, pulse);
        rig.zenRing.rotation.y = t * 0.45;
      }
    }

    if (rig.swimRing) {
      rig.swimRing.visible = isSwimming;
      if (isSwimming) {
        const ripple = 0.92 + Math.sin(t * 6.5) * 0.14;
        rig.swimRing.scale.set(ripple, 1, ripple);
        rig.swimRing.rotation.y = -t * 1.4;
      }
    }

    // 8) Koala Drowsy / Sleep Gauge 3D Bar
    if (rig.drowsyBar) {
      if (heroId === "koala") {
        if (isSleeping) {
          rig.drowsyBar.visible = true;
          rig.drowsyBar.position.y = 1.24 + hopY;
          const sleepMax = typeof p.sleepMax === "number" && p.sleepMax > 0 ? p.sleepMax : 5.0;
          const ratio = typeof p.sleepTimer === "number" ? Math.max(0.01, Math.min(1, p.sleepTimer / sleepMax)) : 0.5;
          rig.drowsyBar.userData.setRatio(ratio, 0x4cc9f0);
        } else {
          let awakeRatio = null;
          if (typeof p.drowsyRatio === "number") {
            awakeRatio = p.drowsyRatio;
          } else if (typeof p.awakeTimer === "number") {
            const awakeMax = typeof p.awakeMax === "number" && p.awakeMax > 0 ? p.awakeMax : 16.0;
            awakeRatio = p.awakeTimer / awakeMax;
          } else if (typeof p.drowsyTimer === "number") {
            const drowsyMax = typeof p.drowsyMax === "number" && p.drowsyMax > 0 ? p.drowsyMax : 16.0;
            awakeRatio = p.drowsyTimer / drowsyMax;
          }
          if (awakeRatio !== null) {
            rig.drowsyBar.visible = true;
            rig.drowsyBar.position.y = 1.78 + hopY;
            const c = Math.max(0.01, Math.min(1, awakeRatio));
            const barColor = c > 0.45 ? 0x80ed99 : (c > 0.22 ? 0xffd166 : 0xff6b8b);
            rig.drowsyBar.userData.setRatio(c, barColor);
          } else {
            rig.drowsyBar.visible = false;
          }
        }
      } else {
        rig.drowsyBar.visible = false;
      }
    }

    // 9) Floating Billboard Status Tag
    if (rig.statusTag && rig.statusTag.userData && typeof rig.statusTag.userData.redraw === "function") {
      rig.statusTag.position.y = (isSleeping ? 1.56 : rig.baseTagY) + hopY;
      if (typeof p.statusText === "string" && p.statusText.length > 0) {
        rig.statusTag.userData.redraw(p.statusText, p.statusBg || "#fff8eb", p.statusFg || "#9d221c");
      } else if (isSleeping) {
        rig.statusTag.userData.redraw("💤 拍醒触发双人天雷!", "#e0f7ff", "#5b21b6");
      } else if (p.linking || p.coopLink || p.liftingCannon) {
        rig.statusTag.userData.redraw("🤝 按F合抬重炮!", "#fff3c4", "#9d221c");
      } else if ((typeof p.caffeineTimer === "number" && p.caffeineTimer > 0) || (typeof p.rageTimer === "number" && p.rageTimer > 0)) {
        rig.statusTag.userData.redraw("⚡ 起床气双人暴走!", "#fef08a", "#9d174d");
      } else if (isSwimming) {
        rig.statusTag.userData.redraw("💧 潜泳取冰水", "#cffafe", "#0e7490");
      } else if (typeof p.ultTimer === "number" && p.ultTimer > 0) {
        rig.statusTag.userData.redraw("🌟 终极技爆发!", "#fef3c7", "#b45309");
      } else {
        const label = p.label || rig.defaultLabel;
        rig.statusTag.userData.redraw(label, rig.defaultBg, rig.defaultFg);
      }
    }
  }

  return {
    MAX_HERO_LEVEL,
    HERO_IDS,
    HERO_CATALOG,
    xpRequired,
    getProgress,
    getSkillLv,
    upgradeSkill,
    resetSkills,
    grantXp,
    createHeroMesh,
    animateHeroMesh
  };
})();
