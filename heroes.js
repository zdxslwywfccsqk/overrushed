/* ============================================================================
 * OverRushed (活体魔兽工坊) — Kingdom Rush Style Animal Hero System
 * Heroes: Koala (Sleepy Archmage), Kangaroo (Boxing Courier), Rabbit (Flash Magician)
 * Includes Lv.1-Lv.10 XP Progression, 5-Slot KR Skill Tree (0-3), Free Respec & Persistence
 * ============================================================================ */

window.OverRushedHeroes = (() => {
  "use strict";

  const HERO_IDS = ["koala", "kangaroo", "rabbit", "capybara", "platypus"];

  const HERO_CATALOG = {
    koala: {
      id: "koala",
      name: "巴顿 · 瞌睡考拉",
      role: "粉毛衣法爷 × 定时秒睡",
      sprite: "assets/sprites/hero_koala.png",
      sleepSprite: "assets/sprites/hero_koala_sleep.png",
      accent: "#f48fb1",
      stats: { speed: 2, carry: 3, craft: 5, power: 5 },
      baseSpeed: 218,
      carryMult: 0.88,
      throwMult: 1.0,
      passiveName: "嗜睡魔咒",
      passiveDesc: "清醒时自带超模光环（附近魔兽攻速+20%，炒菜提速35%）；但每清醒 16 秒就会原地倒头大睡 5 秒无法行动！队友按互动键可一巴掌拍醒。",
      skills: [
        {
          id: "lightning",
          slot: "主动技 [Q / U]",
          name: "桉树天雷",
          maxLv: 3,
          defaultLv: 1,
          desc: "召唤金色天雷劈向最危险的敌群，造成超高无视护甲爆发与 2 秒麻痹（CD 8s）。",
          tiers: ["伤害 140 · 麻痹 2.0s", "伤害 220 · 麻痹 2.4s", "伤害 320 · 麻痹 2.8s"]
        },
        {
          id: "slowcook",
          slot: "工坊技 [被动]",
          name: "慢火出神菜",
          maxLv: 3,
          defaultLv: 0,
          desc: "考拉下锅爆炒更快，且亲手喂给胖小龙的爆炒辣自带大份量额外蓄弹。",
          tiers: ["炒速+45% · 喂龙+1发", "炒速+80% · 喂龙+2发", "炒速+120% · 喂龙+3发"]
        },
        {
          id: "snoreheal",
          slot: "睡觉转化 [被动]",
          name: "呼噜美梦波",
          maxLv: 3,
          defaultLv: 0,
          desc: "考拉睡着时散发粉色美梦波纹，自动给周围魔兽降温灭火，并恢复弹药与龟壳！",
          tiers: ["半径 170 · 灭火降温", "半径 220 · 额外回弹/修龟", "半径 280 · 大幅回复+清热"]
        },
        {
          id: "caffeine",
          slot: "特性调校 [被动]",
          name: "起床气咖啡因",
          maxLv: 3,
          defaultLv: 0,
          desc: "延长清醒时间，且每次睡醒（含被队友拍醒）触发 4 秒“起床气狂暴”！",
          tiers: ["清醒 20s · 醒后移速+35%", "清醒 24s · 下次天雷+40%伤", "清醒 28s · 下次天雷+70%伤"]
        },
        {
          id: "giant_tree",
          slot: "英雄必杀 [R / O]",
          name: "巨型桉树降临",
          maxLv: 3,
          defaultLv: 0,
          desc: "在最前排敌群砸下巨型桉树造成毁灭 AOE，并化作临时路障阻挡整路敌人（CD 22s）。",
          tiers: ["伤害 180 · 卡位 4.0s", "伤害 260 · 卡位 5.5s", "伤害 360 · 卡位 7.0s"]
        }
      ]
    },

    kangaroo: {
      id: "kangaroo",
      name: "杰克 · 拳击袋鼠",
      role: "双格育儿袋 × 跨河大跳",
      sprite: "assets/sprites/hero_kangaroo.png",
      accent: "#f97316",
      stats: { speed: 4, carry: 5, craft: 4, power: 4 },
      baseSpeed: 256,
      carryMult: 1.0,
      throwMult: 1.3,
      passiveName: "万能育儿袋",
      passiveDesc: "天生神力，抱胖小龙完全不减速！肚子上的育儿袋可额外多揣 1 件食材/冰水（双格背包，手里空出自动弹出）。",
      skills: [
        {
          id: "uppercut",
          slot: "主动技 [Q / U]",
          name: "隔栏重拳",
          maxLv: 3,
          defaultLv: 1,
          desc: "隔着围栏轰出强力拳套冲击波，击退路上敌人并眩晕，直接把偷猎贼拍吐魔兽（CD 7s）。",
          tiers: ["伤害 75 · 击退+晕 1.6s", "伤害 120 · 大击退+晕 2.3s", "伤害 175 · 超远击退+晕 3.0s"]
        },
        {
          id: "riverhop",
          slot: "工坊技 [被动]",
          name: "袋鼠跨河大跳",
          maxLv: 3,
          defaultLv: 0,
          desc: "无视中央沟渠与断桥！直接弹跳飞越溪流，落地还能顺手把附近食材吸进育儿袋！",
          tiers: ["可无视断桥跳河", "跳河加速 · 落地吸料", "超快跳河 · 落地冷却附近魔兽"]
        },
        {
          id: "homerun",
          slot: "投掷强化 [被动]",
          name: "全垒打猛投",
          maxLv: 3,
          defaultLv: 0,
          desc: "投掷更快更远；袋鼠扔出的爆炒辣椒砸中敌人时会当场炸裂造成破甲 AOE！",
          tiers: ["投速+25% · 砸怪炸 70 伤", "投速+45% · 砸怪炸 115 伤", "投速+65% · 砸怪炸 170 伤"]
        },
        {
          id: "warmpouch",
          slot: "特性强化 [被动]",
          name: "育儿袋恒温箱",
          maxLv: 3,
          defaultLv: 0,
          desc: "揣在育儿袋里的生辣椒会自动捂热，跑着跑着直接捂成【爆炒超级辣】，连锅都省了！",
          tiers: ["6.0 秒自动捂熟", "4.2 秒自动捂熟", "2.6 秒极速捂熟 + 移速+15%"]
        },
        {
          id: "punch_storm",
          slot: "英雄必杀 [R / O]",
          name: "拳王风暴",
          maxLv: 3,
          defaultLv: 0,
          desc: "朝最前排敌群狂轰多道破甲拳气，把重甲骑士轰退半条街（CD 20s）。",
          tiers: ["6 道拳气 · 每道 45 破甲", "9 道拳气 · 每道 58 破甲", "12 道拳气 · 每道 72 破甲"]
        }
      ]
    },

    rabbit: {
      id: "rabbit",
      name: "露比 · 闪电魔术兔",
      role: "极致跑图 × 礼帽复制",
      sprite: "assets/sprites/hero_rabbit.png",
      accent: "#c084fc",
      stats: { speed: 5, carry: 3, craft: 5, power: 3 },
      baseSpeed: 292,
      carryMult: 0.9,
      throwMult: 1.05,
      passiveName: "魔术礼帽",
      passiveDesc: "全场最快移速！从原料筐取料或从爆炒锅端出超级辣时，天生有 25% 概率触发“买一送一”额外变出一份！",
      skills: [
        {
          id: "carrots",
          slot: "主动技 [Q / U]",
          name: "追踪胡萝卜阵",
          maxLv: 3,
          defaultLv: 1,
          desc: "甩出追踪魔术胡萝卜精准打击残血与偷猎贼，并贴上【赏金标记】（击杀多掉 +50% 金币，CD 7s）。",
          tiers: ["4 根胡萝卜 · 伤害 38", "6 根胡萝卜 · 伤害 52", "9 根胡萝卜 · 伤害 68"]
        },
        {
          id: "hurry",
          slot: "工坊技 [被动]",
          name: "兔子急忙",
          maxLv: 3,
          defaultLv: 0,
          desc: "敲铃修石龟、敲修断桥与扇风爆炒的效率大幅提升，一人顶俩后勤！",
          tiers: ["工坊动作效率 +50%", "工坊动作效率 +100%", "工坊动作效率 +150%"]
        },
        {
          id: "hattrick",
          slot: "特性强化 [被动]",
          name: "双倍戏法",
          maxLv: 3,
          defaultLv: 0,
          desc: "大幅提高魔术礼帽取料与出锅时“买一送一”复制食材/超级辣的概率！",
          tiers: ["复制概率 → 45%", "复制概率 → 65%", "复制概率 → 85%"]
        },
        {
          id: "startrail",
          slot: "团队光环 [被动]",
          name: "疾风星轨",
          maxLv: 3,
          defaultLv: 0,
          desc: "跑过魔兽或队友身边留下星光加速光环，提升魔兽攻速与队友移速。",
          tiers: ["攻速/移速 +15%", "攻速/移速 +25%", "攻速/移速 +38%"]
        },
        {
          id: "pocketwatch",
          slot: "英雄必杀 [R / O]",
          name: "爱丽丝怀表",
          maxLv: 3,
          defaultLv: 0,
          desc: "冻结全图敌人时间（极度减速 78%），同时全员移速与炼金锅炒菜速度翻倍！（CD 24s）",
          tiers: ["持续 4.0 秒", "持续 5.5 秒", "持续 7.0 秒"]
        }
      ]
    },

    capybara: {
      id: "capybara",
      name: "阿豚 · 情绪稳定大师",
      role: "佛系防炸 × 稳态灭火",
      sprite: "assets/sprites/hero_capybara.png",
      accent: "#f59e0b",
      stats: { speed: 3, carry: 4, craft: 4, power: 4 },
      baseSpeed: 234,
      carryMult: 0.94,
      throwMult: 1.0,
      passiveName: "佛系稳态场",
      passiveDesc: "天生免疫冰面打滑与峡谷狂风吹偏！靠近胖小龙大幅压低产热并加速冷却，让整个工坊情绪稳定不炸锅。",
      skills: [
        {
          id: "zen_tea",
          slot: "主动技 [Q / U]",
          name: "头顶橘子禅波",
          maxLv: 3,
          defaultLv: 1,
          desc: "释放淡定禅意波纹：瞬间扑灭周围火焰、震碎冰封、给火龙清热，并减速震伤范围内敌人（CD 8s）。",
          tiers: ["半径 210 · 伤害 65 · 灭火破冰", "半径 260 · 伤害 105 · 强减速55%", "半径 320 · 伤害 155 · 顺带补弹"]
        },
        {
          id: "orange_aura",
          slot: "工坊技 [被动]",
          name: "头顶小橘子",
          maxLv: 3,
          defaultLv: 0,
          desc: "扩大佛系稳态场：附近胖小龙极难过热、石龟自动慢回血，满级还会自动熄灭身旁火焰！",
          tiers: ["半径 185 · 火龙产热 -35%", "半径 235 · 火龙产热 -55% + 龟回血", "半径 285 · 身旁自动灭小火与清热"]
        },
        {
          id: "chill_carry",
          slot: "特性强化 [被动]",
          name: "泰山崩于前",
          maxLv: 3,
          defaultLv: 0,
          desc: "抱起魔兽依然稳如泰山不减速，并鼓舞周围魔兽攻速；站在瞌睡考拉身边可让考拉睡醒速度快一倍！",
          tiers: ["抱塔不减速 · 助考拉速醒", "移速 +12% · 附近魔兽攻速 +12%", "移速 +22% · 附近魔兽攻速 +24%"]
        },
        {
          id: "hot_spring",
          slot: "团队光环 [被动]",
          name: "温泉养生汤",
          maxLv: 3,
          defaultLv: 0,
          desc: "每隔几秒向四周散发温暖温泉水汽，自动给附近缺弹魔兽补弹并给胖小龙降温！",
          tiers: ["每 4.5 秒附近回弹 +1", "每 3.4 秒附近回弹 +2", "每 2.4 秒清热 + 回弹 +3"]
        },
        {
          id: "nirvana",
          slot: "英雄必杀 [R / O]",
          name: "绝对情绪稳定领域",
          maxLv: 3,
          defaultLv: 0,
          desc: "展开全图温泉结界：全场魔兽与锅免疫起火/冰封/过热、全员攻速 +45%，并对全图敌人持续劝退减速与真伤（CD 24s）。",
          tiers: ["持续 5.0 秒 · 全图免疫+攻速+45%", "持续 6.5 秒 · 每秒 28 全图真伤", "持续 8.0 秒 · 每秒 48 全图真伤"]
        }
      ]
    },

    platypus: {
      id: "platypus",
      name: "佩里 · 两栖特工鸭嘴兽",
      role: "自由泳过河 × 剧毒破甲",
      sprite: "assets/sprites/hero_platypus.png",
      accent: "#14b8a6",
      stats: { speed: 4, carry: 4, craft: 4, power: 5 },
      baseSpeed: 264,
      carryMult: 0.92,
      throwMult: 1.15,
      passiveName: "两栖潜水特工",
      passiveDesc: "天生会游泳！无视断桥自由游过中央水沟/岩浆/峡谷，且每次空手上岸都会顺手带上一桶冰水！",
      skills: [
        {
          id: "venom_dart",
          slot: "主动技 [Q / U]",
          name: "剧毒飞镖连射",
          maxLv: 3,
          defaultLv: 1,
          desc: "朝最前排敌人甩出破甲毒刺飞镖，造成高额穿甲伤害并施加【融甲剧毒】（护甲归零+持续掉血，CD 6.5s）。",
          tiers: ["3 支毒镖 · 每支 52 破甲+融甲", "4 支毒镖 · 每支 74 破甲+融甲", "6 支毒镖 · 每支 96 破甲+强毒"]
        },
        {
          id: "aqua_dash",
          slot: "工坊技 [被动]",
          name: "特工潜水冲刺",
          maxLv: 3,
          defaultLv: 0,
          desc: "横渡中央海峡时进入高速潜水冲刺，游上岸时激起特工水花自动灭火降温！",
          tiers: ["跨河泳速 +25% · 上岸带冰水", "跨河泳速 +45% · 上岸自动泼水灭火", "跨河泳速 +65% · 上岸大范围灭火回弹"]
        },
        {
          id: "tail_slap",
          slot: "近战强化 [被动]",
          name: "河狸尾神拍",
          maxLv: 3,
          defaultLv: 0,
          desc: "大幅增强按 E/J 的互动范围与威力：拍偷猎贼范围更大伤害更高，扇锅与修桥/修龟效率翻倍！",
          tiers: ["拍贼范围 +45% · 伤害 90", "敲修与扇锅翻倍 · 强晕偷猎贼", "按 E 互动附带清凉水花降温灭火"]
        },
        {
          id: "bounty_spy",
          slot: "特性强化 [被动]",
          name: "特工情报赏金",
          maxLv: 3,
          defaultLv: 0,
          desc: "被鸭嘴兽毒镖命中的敌人附带特工赏金标记，击杀额外掉金币，高等级还能缩减技能冷却！",
          tiers: ["毒镖标记击杀 +30% 金币", "标记击杀 +55% 金币 · 移速 +10%", "标记击杀 +85% 金币 · 技能冷却 -20%"]
        },
        {
          id: "secret_barrage",
          slot: "英雄必杀 [R / O]",
          name: "特工毒水空投",
          maxLv: 3,
          defaultLv: 0,
          desc: "呼叫多发【剧毒冰水空投弹】轰炸敌群（超高破甲 AOE + 融甲），同时瞬间扑灭全场火焰并冷却所有火龙！（CD 21s）",
          tiers: ["5 发空投弹 · 每发 95 破甲", "7 发空投弹 · 每发 130 破甲", "9 发空投弹 · 每发 175 破甲"]
        }
      ]
    }
  };

  // ==========================================================================
  // Persistence: Lv.1 -> Lv.10 XP & KR Skill Points
  // ==========================================================================
  const STORAGE_KEY = "overrushed_heroes_v1";

  const MAX_HERO_LEVEL = 5;

  function makeDefaultHeroProgress(heroId) {
    const meta = HERO_CATALOG[heroId];
    const skills = {};
    meta.skills.forEach(s => { skills[s.id] = s.defaultLv; });
    return {
      level: 1,
      xp: 0,
      points: 3, // 3 free KR starter skill points; +2 points per level up to Lv.5!
      skills
    };
  }

  function loadAllProgress() {
    let saved = null;
    try { saved = JSON.parse(localStorage.getItem(STORAGE_KEY) || "null"); } catch { saved = null; }
    const out = {};
    HERO_IDS.forEach(id => {
      const def = makeDefaultHeroProgress(id);
      if (saved && saved[id]) {
        const lv = Math.max(1, Math.min(MAX_HERO_LEVEL, Number(saved[id].level) || 1));
        out[id] = {
          level: lv,
          xp: lv >= MAX_HERO_LEVEL ? 0 : Math.max(0, Number(saved[id].xp) || 0),
          points: Math.max(0, Number(saved[id].points) || 0),
          skills: { ...def.skills, ...(saved[id].skills || {}) }
        };
      } else {
        out[id] = def;
      }
    });
    return out;
  }

  let progress = loadAllProgress();

  function saveAll() {
    try { localStorage.setItem(STORAGE_KEY, JSON.stringify(progress)); } catch { /* ignore */ }
  }

  function xpRequired(level) {
    return 90 + (level - 1) * 75; // Clean 4-step curve for Lv.1 -> Lv.5
  }

  function getProgress(heroId) {
    return progress[heroId] || makeDefaultHeroProgress(heroId);
  }

  function getSkillLv(heroId, skillId) {
    return (progress[heroId] && progress[heroId].skills[skillId]) || 0;
  }

  function upgradeSkill(heroId, skillId) {
    const pr = progress[heroId];
    const meta = HERO_CATALOG[heroId];
    if (!pr || !meta) return false;
    const sk = meta.skills.find(s => s.id === skillId);
    if (!sk) return false;
    const cur = pr.skills[skillId] || 0;
    if (cur >= sk.maxLv || pr.points <= 0) return false;
    pr.skills[skillId] = cur + 1;
    pr.points -= 1;
    saveAll();
    return true;
  }

  function resetSkills(heroId) {
    const pr = progress[heroId];
    const meta = HERO_CATALOG[heroId];
    if (!pr || !meta) return;
    let refunded = 0;
    meta.skills.forEach(s => {
      const cur = pr.skills[s.id] || 0;
      if (cur > s.defaultLv) {
        refunded += (cur - s.defaultLv);
        pr.skills[s.id] = s.defaultLv;
      }
    });
    pr.points += refunded;
    saveAll();
  }

  function grantXp(heroId, amount) {
    const pr = progress[heroId];
    if (!pr || pr.level >= MAX_HERO_LEVEL) return { leveledUp: false, level: pr ? pr.level : 1 };
    pr.xp += amount;
    let leveledUp = false;
    while (pr.level < MAX_HERO_LEVEL && pr.xp >= xpRequired(pr.level)) {
      pr.xp -= xpRequired(pr.level);
      pr.level += 1;
      pr.points += 2; // +2 KR Skill Points per level-up (capped at Lv.5)!
      leveledUp = true;
    }
    if (pr.level >= MAX_HERO_LEVEL) pr.xp = 0;
    saveAll();
    return { leveledUp, level: pr.level };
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
    grantXp
  };
})();
