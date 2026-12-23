/* ============================================================================
 * OverRushed (活体魔兽工坊) — 5-Stage Campaign with Unique Maps & Layouts
 * Stage 1: 断桥辣椒工坊 (5 Waves · 左右双岛 + 单桥)
 * Stage 2: 冰晶熔岩酒馆 (8 Waves · 上下冰火双岛 + 双竖桥)
 * Stage 3: 皇家攻城大峡谷 (10 Waves · 三岛三角峡谷 + Z字悬索桥)
 * Stage 4: 幽光菌林秘境 (12 Waves · 中心菌林大岛 + 双侧翼 + S弯道)
 * Stage 5: 黑曜龙巢终极决战 (15 Waves · 四堡十字熔岩要塞 + 四座环桥)
 * ============================================================================ */

window.OverRushedStages = (() => {
  "use strict";

  function seq(startT, step, list) {
    return list.map(([lane, kind], i) => ({ t: +(startT + i * step).toFixed(2), lane, kind }));
  }

  const STAGES = {
    // ========================================================================
    // STAGE 1: 断桥辣椒工坊 (5 Waves · Classic Left/Right Twin Islands)
    // ========================================================================
    1: {
      id: 1,
      unlocked: true,
      mapKey: "battle_map_1",
      title: "第 1 关 · 断桥辣椒工坊",
      shortName: "断桥辣椒工坊",
      tag: "5 波 · 左右双岛",
      desc: "经典左右双岛工坊！左岛产料爆炒，右岛召唤魔兽与取冰水救火。第 5 波皇家断桥巨蟹会剪断中央木桥！",
      wavesLabel: "5 波攻势",
      bossLabel: "🦀 断桥巨蟹",
      startGold: 130,
      chasmType: "water",
      iceZone: null,
      lavaHeatRight: false,
      windFromWave: 99,
      sporeFromWave: 99,
      spawns: [{ x: 245, y: 360, fx: 1 }, { x: 740, y: 360, fx: -1 }],
      islands: [
        { x1: 126, y1: 214, x2: 476, y2: 506 },
        { x1: 658, y1: 214, x2: 998, y2: 506 }
      ],
      chasmZones: [{ x1: 476, y1: 205, x2: 658, y2: 515 }],
      bridges: [{ id: "mid", x1: 462, y1: 326, x2: 672, y2: 394, orientation: "h" }],
      pathTop: [{ x: -35, y: 126 }, { x: 985, y: 126 }, { x: 1064, y: 235 }, { x: 1088, y: 342 }],
      pathBot: [{ x: -35, y: 594 }, { x: 985, y: 594 }, { x: 1064, y: 485 }, { x: 1088, y: 378 }],
      turretPads: [
        { id: "T1", x: 196, y: 238 }, { id: "T2", x: 404, y: 238 },
        { id: "T3", x: 728, y: 238 }, { id: "T4", x: 926, y: 238 },
        { id: "B1", x: 196, y: 482 }, { id: "B2", x: 404, y: 482 },
        { id: "B3", x: 728, y: 482 }, { id: "B4", x: 926, y: 482 }
      ],
      roadPads: [
        { id: "RT1", x: 300, y: 140 }, { id: "RT2", x: 828, y: 140 },
        { id: "RB1", x: 300, y: 580 }, { id: "RB2", x: 828, y: 580 }
      ],
      stations: [
        { id: "berry_box", type: "dispenser", gives: "raw_berry", x: 166, y: 314, label: "浆果筐" },
        { id: "chili_box", type: "dispenser", gives: "raw_chili", x: 166, y: 406, label: "辣椒筐" },
        { id: "wok_1", type: "wok", x: 278, y: 314, label: "爆炒锅" },
        { id: "wok_2", type: "wok", x: 278, y: 406, label: "爆炒锅" },
        { id: "lever_l", type: "lever", side: "left", x: 392, y: 314, label: "左大招杆" },
        { id: "feast_horn", type: "gold_horn", x: 392, y: 406, label: "狂欢号角" },
        { id: "lever_r", type: "lever", side: "right", x: 706, y: 314, label: "右大招杆" },
        { id: "fairy_nest", type: "gold_fairy", x: 706, y: 406, label: "小精灵巢" },
        { id: "water_well", type: "dispenser", gives: "ice_water", x: 952, y: 360, label: "冰水井" }
      ],
      altarCenter: { x: 830, y: 360 },
      altarSlots: [
        { idx: 0, x: 792, y: 314 }, { idx: 1, x: 868, y: 314 },
        { idx: 2, x: 792, y: 406 }, { idx: 3, x: 868, y: 406 }
      ],
      waves: [
        {
          name: "Wave 1 / 5 · 动物英雄出阵",
          hint: "防御塔打空后喂 1 次即可满弹持续射击！右岛【召唤祭坛】按 E/J 召唤与原地升级！",
          bonusGold: 35,
          spawns: [
            { t: 1.0, lane: "top", kind: "grunt" }, { t: 3.5, lane: "bot", kind: "grunt" },
            { t: 6.2, lane: "top", kind: "grunt" }, { t: 8.2, lane: "top", kind: "grunt" },
            { t: 10.8, lane: "bot", kind: "grunt" }, { t: 12.8, lane: "bot", kind: "grunt" },
            { t: 15.8, lane: "top", kind: "grunt" }, { t: 16.8, lane: "bot", kind: "grunt" }
          ]
        },
        {
          name: "Wave 2 / 5 · 铁罐骑士来袭",
          hint: "铁罐骑士拥有 72% 铁甲！用【爆炒辣】、【强酸史莱姆】或【英雄破甲技】击穿！",
          bonusGold: 45,
          spawns: [
            { t: 1.0, lane: "bot", kind: "knight" }, { t: 3.0, lane: "top", kind: "grunt" },
            { t: 4.5, lane: "top", kind: "grunt" }, { t: 8.0, lane: "top", kind: "knight" },
            { t: 10.0, lane: "bot", kind: "grunt" }, { t: 11.5, lane: "bot", kind: "grunt" },
            { t: 14.8, lane: "bot", kind: "knight" }, { t: 16.5, lane: "top", kind: "knight" },
            { t: 19.0, lane: "top", kind: "grunt" }, { t: 19.8, lane: "bot", kind: "grunt" }
          ]
        },
        {
          name: "Wave 3 / 5 · 小心火把纵火兵",
          hint: "纵火兵会往锅和魔兽丢火把！及时拎冰水救火或用卡皮巴拉禅波一键灭火！",
          bonusGold: 55,
          spawns: [
            { t: 1.0, lane: "top", kind: "arson" }, { t: 2.6, lane: "bot", kind: "grunt" },
            { t: 4.6, lane: "bot", kind: "knight" }, { t: 7.4, lane: "bot", kind: "arson" },
            { t: 9.4, lane: "top", kind: "grunt" }, { t: 11.0, lane: "top", kind: "knight" },
            { t: 14.0, lane: "top", kind: "arson" }, { t: 15.5, lane: "bot", kind: "arson" },
            { t: 18.0, lane: "bot", kind: "knight" }, { t: 19.5, lane: "top", kind: "grunt" },
            { t: 20.5, lane: "top", kind: "grunt" }
          ]
        },
        {
          name: "Wave 4 / 5 · 麻袋偷猎贼出没",
          hint: "偷猎贼会打包扛走魔兽！按 E/J 拍晕，或用袋鼠重拳/兔子胡萝卜/鸭嘴兽毒镖拦截！",
          bonusGold: 65,
          spawns: [
            { t: 1.0, lane: "top", kind: "poacher" }, { t: 2.6, lane: "bot", kind: "knight" },
            { t: 4.6, lane: "top", kind: "grunt" }, { t: 6.6, lane: "bot", kind: "arson" },
            { t: 9.5, lane: "bot", kind: "poacher" }, { t: 11.5, lane: "top", kind: "knight" },
            { t: 13.5, lane: "top", kind: "arson" }, { t: 16.5, lane: "top", kind: "poacher" },
            { t: 18.0, lane: "bot", kind: "knight" }, { t: 19.5, lane: "bot", kind: "grunt" },
            { t: 20.5, lane: "top", kind: "grunt" }
          ]
        },
        {
          name: "Wave 5 / 5 · 关底 BOSS：皇家断桥巨蟹！",
          hint: "Boss 进场直接剪断中央木桥！隔河抛接爆炒辣与冰水（袋鼠/鸭嘴兽可直接越河）！",
          bonusGold: 100,
          spawns: [
            { t: 1.0, lane: "top", kind: "boss" }, { t: 4.0, lane: "bot", kind: "knight" },
            { t: 6.5, lane: "top", kind: "arson" }, { t: 9.5, lane: "bot", kind: "poacher" },
            { t: 12.5, lane: "top", kind: "grunt" }, { t: 13.5, lane: "bot", kind: "grunt" },
            { t: 16.0, lane: "bot", kind: "arson" }, { t: 19.0, lane: "top", kind: "knight" },
            { t: 22.0, lane: "bot", kind: "knight" }, { t: 24.5, lane: "top", kind: "poacher" }
          ]
        }
      ]
    },

    // ========================================================================
    // STAGE 2: 冰晶熔岩酒馆 (8 Waves · NEW North/South Horizontal Split!)
    // ========================================================================
    2: {
      id: 2,
      unlocked: true,
      mapKey: "battle_map_2",
      title: "第 2 关 · 冰晶熔岩酒馆",
      shortName: "冰晶熔岩酒馆",
      tag: "8 波 · 上下双岛",
      desc: "全新【上下分岛】构造！北岛寒霜露台产料炒菜且火龙散热极快，南岛熔岩酒馆召唤魔兽与取冰水，由东西两座竖桥相连！关底迎战【寒霜酒桶领主】！",
      wavesLabel: "8 波攻势",
      bossLabel: "❄️ 寒霜酒桶领主",
      startGold: 155,
      chasmType: "lava",
      iceZone: { x1: 110, y1: 170, x2: 590, y2: 288 },
      lavaHeatSouth: true,
      windFromWave: 99,
      sporeFromWave: 99,
      spawns: [{ x: 310, y: 240, fx: 1 }, { x: 600, y: 492, fx: -1 }],
      islands: [
        { x1: 78, y1: 158, x2: 976, y2: 296 },
        { x1: 78, y1: 422, x2: 976, y2: 564 }
      ],
      chasmZones: [{ x1: 78, y1: 296, x2: 976, y2: 422 }],
      bridges: [
        { id: "west_v", x1: 272, y1: 284, x2: 348, y2: 434, orientation: "v" },
        { id: "east_v", x1: 682, y1: 284, x2: 758, y2: 434, orientation: "v" }
      ],
      pathTop: [{ x: -35, y: 78 }, { x: 1015, y: 78 }, { x: 1098, y: 175 }, { x: 1098, y: 340 }],
      pathBot: [{ x: -35, y: 646 }, { x: 1015, y: 646 }, { x: 1098, y: 545 }, { x: 1098, y: 380 }],
      turretPads: [
        { id: "N1", x: 178, y: 184 }, { id: "N2", x: 432, y: 184 },
        { id: "N3", x: 642, y: 184 }, { id: "N4", x: 896, y: 184 },
        { id: "E1", x: 944, y: 248 },
        { id: "S1", x: 178, y: 538 }, { id: "S2", x: 396, y: 538 },
        { id: "S3", x: 582, y: 538 }, { id: "S4", x: 726, y: 538 }
      ],
      roadPads: [
        { id: "RN1", x: 265, y: 84 }, { id: "RN2", x: 765, y: 84 },
        { id: "RS1", x: 310, y: 640 }, { id: "RS2", x: 790, y: 640 }
      ],
      stations: [
        { id: "berry_box", type: "dispenser", gives: "raw_berry", x: 138, y: 256, label: "浆果筐" },
        { id: "chili_box", type: "dispenser", gives: "raw_chili", x: 222, y: 256, label: "辣椒筐" },
        { id: "wok_1", type: "wok", x: 416, y: 256, label: "爆炒锅" },
        { id: "wok_2", type: "wok", x: 510, y: 256, label: "爆炒锅" },
        { id: "lever_l", type: "lever", side: "left", x: 618, y: 256, label: "北大招杆" },
        { id: "water_well", type: "dispenser", gives: "ice_water", x: 146, y: 472, label: "冰水井" },
        { id: "feast_horn", type: "gold_horn", x: 360, y: 472, label: "狂欢号角" },
        { id: "lever_r", type: "lever", side: "right", x: 492, y: 472, label: "南大招杆" },
        { id: "fairy_nest", type: "gold_fairy", x: 618, y: 472, label: "小精灵巢" }
      ],
      altarCenter: { x: 874, y: 486 },
      altarSlots: [
        { idx: 0, x: 836, y: 454 }, { idx: 1, x: 912, y: 454 },
        { idx: 2, x: 836, y: 518 }, { idx: 3, x: 912, y: 518 }
      ],
      waves: [
        {
          name: "Wave 1 / 8 · 上下冰火酒馆开战",
          hint: "全新上下分岛布局！北岛寒霜露台爆炒散热快，南岛召唤魔兽取冰水，可南北隔河抛料！",
          bonusGold: 40,
          spawns: seq(1.0, 2.3, [
            ["top", "grunt"], ["bot", "boar"], ["top", "grunt"], ["top", "boar"],
            ["bot", "grunt"], ["bot", "grunt"], ["top", "boar"], ["bot", "boar"]
          ])
        },
        {
          name: "Wave 2 / 8 · 气球空降来袭",
          hint: "🎈 气球猎人直接飞越石龟！北岛/南岛前缘塔位各摆火力点防空！",
          bonusGold: 45,
          spawns: seq(1.0, 2.2, [
            ["top", "balloon"], ["bot", "grunt"], ["bot", "balloon"], ["top", "knight"],
            ["top", "balloon"], ["bot", "boar"], ["top", "grunt"], ["bot", "balloon"], ["top", "boar"]
          ])
        },
        {
          name: "Wave 3 / 8 · 冰火两重天",
          hint: "南岛紧贴岩浆沟火龙容易升温！把喷火龙优先摆北岛寒霜露台，散热更快！",
          bonusGold: 50,
          spawns: seq(1.0, 2.0, [
            ["top", "arson"], ["bot", "boar"], ["top", "balloon"], ["bot", "knight"],
            ["bot", "arson"], ["top", "boar"], ["top", "knight"], ["bot", "balloon"],
            ["top", "arson"], ["bot", "grunt"]
          ])
        },
        {
          name: "Wave 4 / 8 · 空中掩护偷猎战",
          hint: "气球掩护麻袋偷猎贼进场！盯紧高级魔兽，按 E/J 或用英雄技能拦截！",
          bonusGold: 55,
          spawns: seq(1.0, 2.0, [
            ["top", "poacher"], ["bot", "balloon"], ["top", "knight"], ["bot", "poacher"],
            ["top", "boar"], ["bot", "arson"], ["top", "balloon"], ["bot", "knight"],
            ["top", "poacher"], ["bot", "boar"], ["top", "grunt"]
          ])
        },
        {
          name: "Wave 5 / 8 · 铁甲猪群大冲锋",
          hint: "中盘高压波！趁现在把主力防御塔升到 Lv.2–Lv.3，单次装弹续航更久！",
          bonusGold: 65,
          spawns: seq(0.8, 1.85, [
            ["top", "knight"], ["bot", "knight"], ["top", "boar"], ["bot", "boar"],
            ["top", "arson"], ["bot", "balloon"], ["top", "poacher"], ["bot", "knight"],
            ["top", "boar"], ["bot", "arson"], ["top", "balloon"], ["bot", "boar"]
          ])
        },
        {
          name: "Wave 6 / 8 · 气球舰队空袭",
          hint: "大量气球空降猎人压境！靠噗噗蛙、闪电刺猬和英雄技能清天！",
          bonusGold: 70,
          spawns: seq(0.8, 1.7, [
            ["top", "balloon"], ["bot", "balloon"], ["top", "balloon"], ["bot", "boar"],
            ["top", "knight"], ["bot", "balloon"], ["top", "poacher"], ["bot", "balloon"],
            ["top", "arson"], ["bot", "knight"], ["top", "balloon"], ["bot", "balloon"]
          ])
        },
        {
          name: "Wave 7 / 8 · 领主前哨总攻",
          hint: "Boss 出场前最后一波！留好喷嚏大招与英雄必杀迎接寒霜酒桶领主！",
          bonusGold: 80,
          spawns: seq(0.8, 1.65, [
            ["top", "knight"], ["bot", "boar"], ["top", "arson"], ["bot", "poacher"],
            ["top", "balloon"], ["bot", "knight"], ["top", "boar"], ["bot", "arson"],
            ["top", "poacher"], ["bot", "balloon"], ["top", "knight"], ["bot", "boar"], ["top", "balloon"]
          ])
        },
        {
          name: "Wave 8 / 8 · 关底 BOSS：寒霜酒桶领主！",
          hint: "❄️ 寒霜领主会扔冰桶【冰封魔兽与炼金锅】！冲上去按 E/J 砸冰解冻（或卡皮巴拉一招破冰）！",
          bonusGold: 130,
          spawns: [
            { t: 1.0, lane: "bot", kind: "boss_frost" },
            { t: 3.5, lane: "top", kind: "balloon" }, { t: 5.5, lane: "bot", kind: "knight" },
            { t: 8.0, lane: "top", kind: "boar" }, { t: 10.5, lane: "bot", kind: "arson" },
            { t: 13.0, lane: "top", kind: "poacher" }, { t: 15.5, lane: "bot", kind: "balloon" },
            { t: 18.0, lane: "top", kind: "knight" }, { t: 20.5, lane: "bot", kind: "boar" },
            { t: 23.0, lane: "top", kind: "balloon" }, { t: 25.5, lane: "bot", kind: "poacher" },
            { t: 28.0, lane: "top", kind: "arson" }
          ]
        }
      ]
    },

    // ========================================================================
    // STAGE 3: 皇家攻城大峡谷 (10 Waves · NEW Tri-Mesa Z-Bridge Canyon!)
    // ========================================================================
    3: {
      id: 3,
      unlocked: true,
      mapKey: "battle_map_3",
      title: "第 3 关 · 皇家攻城大峡谷",
      shortName: "皇家攻城大峡谷",
      tag: "10 波 · 三岛峡谷",
      desc: "全新【三座红岩高台 + Z字悬索桥】构造！敌道向中段 V 字收束，中央指挥高台坐拥双路交叉火力！第 6 波起刮峡谷狂风，第 10 波迎战【黄金屠龙圣骑士】！",
      wavesLabel: "10 波攻势",
      bossLabel: "⚔️ 黄金屠龙骑士",
      startGold: 175,
      chasmType: "canyon",
      iceZone: null,
      lavaHeatRight: false,
      windFromWave: 5,
      sporeFromWave: 99,
      spawns: [{ x: 225, y: 365, fx: 1 }, { x: 598, y: 365, fx: -1 }],
      islands: [
        { x1: 52, y1: 218, x2: 376, y2: 518 },
        { x1: 472, y1: 236, x2: 724, y2: 492 },
        { x1: 816, y1: 246, x2: 988, y2: 482 }
      ],
      chasmZones: [
        { x1: 376, y1: 224, x2: 472, y2: 500 },
        { x1: 724, y1: 236, x2: 816, y2: 492 }
      ],
      bridges: [
        { id: "west_mid", x1: 362, y1: 292, x2: 486, y2: 354, orientation: "h" },
        { id: "mid_east", x1: 710, y1: 376, x2: 830, y2: 438, orientation: "h" }
      ],
      pathTop: [{ x: -35, y: 112 }, { x: 580, y: 112 }, { x: 775, y: 158 }, { x: 1020, y: 185 }, { x: 1088, y: 340 }],
      pathBot: [{ x: -35, y: 622 }, { x: 580, y: 622 }, { x: 805, y: 580 }, { x: 1020, y: 538 }, { x: 1088, y: 380 }],
      turretPads: [
        { id: "W1", x: 145, y: 242 }, { id: "W2", x: 318, y: 242 },
        { id: "W3", x: 145, y: 494 }, { id: "W4", x: 318, y: 494 },
        { id: "C1", x: 598, y: 262 }, { id: "C2", x: 598, y: 466 },
        { id: "E1", x: 902, y: 264 }, { id: "E2", x: 902, y: 462 }
      ],
      roadPads: [
        { id: "RC1", x: 235, y: 114 }, { id: "RC2", x: 598, y: 120 }, { id: "RC3", x: 895, y: 170 },
        { id: "RC4", x: 235, y: 618 }, { id: "RC5", x: 895, y: 560 }
      ],
      stations: [
        { id: "berry_box", type: "dispenser", gives: "raw_berry", x: 116, y: 326, label: "浆果筐" },
        { id: "chili_box", type: "dispenser", gives: "raw_chili", x: 116, y: 410, label: "辣椒筐" },
        { id: "wok_1", type: "wok", x: 274, y: 326, label: "爆炒锅" },
        { id: "wok_2", type: "wok", x: 274, y: 410, label: "爆炒锅" },
        { id: "lever_l", type: "lever", side: "left", x: 536, y: 364, label: "左大招杆" },
        { id: "lever_r", type: "lever", side: "right", x: 660, y: 364, label: "右大招杆" },
        { id: "feast_horn", type: "gold_horn", x: 598, y: 322, label: "狂欢号角" },
        { id: "fairy_nest", type: "gold_fairy", x: 598, y: 406, label: "小精灵巢" },
        { id: "water_well", type: "dispenser", gives: "ice_water", x: 700, y: 298, label: "冰水井" }
      ],
      altarCenter: { x: 902, y: 364 },
      altarSlots: [
        { idx: 0, x: 866, y: 328 }, { idx: 1, x: 938, y: 328 },
        { idx: 2, x: 866, y: 400 }, { idx: 3, x: 938, y: 400 }
      ],
      waves: [
        {
          name: "Wave 1 / 10 · 三岛峡谷先锋营",
          hint: "全新三岛 Z 字桥构造！西台炒菜、中台双杆指挥、东台召唤魔兽与取冰水！",
          bonusGold: 45,
          spawns: seq(0.8, 2.0, [
            ["top", "grunt"], ["bot", "boar"], ["top", "boar"], ["bot", "grunt"],
            ["top", "knight"], ["bot", "boar"], ["top", "grunt"], ["bot", "balloon"]
          ])
        },
        {
          name: "Wave 2 / 10 · 铁甲与飞艇",
          hint: "中台两个高地塔位能覆盖峡谷收束咽喉，优先放主力输出！",
          bonusGold: 50,
          spawns: seq(0.8, 1.9, [
            ["top", "knight"], ["bot", "balloon"], ["top", "balloon"], ["bot", "knight"],
            ["top", "boar"], ["bot", "boar"], ["top", "knight"], ["bot", "balloon"], ["top", "arson"]
          ])
        },
        {
          name: "Wave 3 / 10 · 纵火与偷猎夹击",
          hint: "纵火兵与偷猎贼齐上！善用隔峡谷接力投掷把爆炒辣和冰水送进中台！",
          bonusGold: 55,
          spawns: seq(0.8, 1.85, [
            ["top", "arson"], ["bot", "poacher"], ["top", "boar"], ["bot", "arson"],
            ["top", "poacher"], ["bot", "knight"], ["top", "balloon"], ["bot", "boar"],
            ["top", "poacher"], ["bot", "arson"]
          ])
        },
        {
          name: "Wave 4 / 10 · 钢铁防线试炼",
          hint: "大队重甲骑士压境，爆炒超级辣、强酸史莱姆与鸭嘴兽毒镖是破甲关键！",
          bonusGold: 60,
          spawns: seq(0.8, 1.75, [
            ["top", "knight"], ["bot", "knight"], ["top", "balloon"], ["bot", "boar"],
            ["top", "knight"], ["bot", "arson"], ["top", "poacher"], ["bot", "knight"],
            ["top", "balloon"], ["bot", "boar"], ["top", "knight"]
          ])
        },
        {
          name: "Wave 5 / 10 · 中盘强敌：断桥巨蟹再临！",
          hint: "🦀 皇家断桥巨蟹会剪断西-中悬索桥！提前攒好爆炒辣隔峡谷抛投！",
          bonusGold: 85,
          spawns: [
            { t: 1.0, lane: "top", kind: "boss" },
            { t: 3.5, lane: "bot", kind: "boar" }, { t: 5.5, lane: "top", kind: "balloon" },
            { t: 8.0, lane: "bot", kind: "knight" }, { t: 10.5, lane: "top", kind: "arson" },
            { t: 13.0, lane: "bot", kind: "poacher" }, { t: 15.5, lane: "top", kind: "boar" },
            { t: 18.0, lane: "bot", kind: "balloon" }, { t: 20.5, lane: "top", kind: "knight" }
          ]
        },
        {
          name: "Wave 6 / 10 · 峡谷狂风骤起！",
          hint: "🌪️ 第 6 波起每隔一阵会刮起【峡谷狂风】！卡皮巴拉天生免疫狂风！",
          bonusGold: 70,
          spawns: seq(0.8, 1.55, [
            ["top", "boar"], ["bot", "balloon"], ["top", "balloon"], ["bot", "boar"],
            ["top", "poacher"], ["bot", "knight"], ["top", "arson"], ["bot", "balloon"],
            ["top", "boar"], ["bot", "poacher"], ["top", "knight"], ["bot", "boar"]
          ])
        },
        {
          name: "Wave 7 / 10 · 全面围城混编",
          hint: "所有常规兵种齐上阵！把主力防御塔升满 Lv.3 金冠形态扛住高压！",
          bonusGold: 75,
          spawns: seq(0.8, 1.5, [
            ["top", "knight"], ["bot", "arson"], ["top", "balloon"], ["bot", "poacher"],
            ["top", "boar"], ["bot", "knight"], ["top", "arson"], ["bot", "balloon"],
            ["top", "poacher"], ["bot", "boar"], ["top", "knight"], ["bot", "arson"], ["top", "balloon"]
          ])
        },
        {
          name: "Wave 8 / 10 · 二号强敌：寒霜酒桶领主！",
          hint: "❄️ 寒霜领主空降峡谷！及时砸碎被冰封的魔兽和炼金锅！",
          bonusGold: 95,
          spawns: [
            { t: 1.0, lane: "bot", kind: "boss_frost" },
            { t: 3.5, lane: "top", kind: "knight" }, { t: 5.5, lane: "bot", kind: "balloon" },
            { t: 8.0, lane: "top", kind: "poacher" }, { t: 10.5, lane: "bot", kind: "boar" },
            { t: 13.0, lane: "top", kind: "arson" }, { t: 15.5, lane: "bot", kind: "knight" },
            { t: 18.0, lane: "top", kind: "balloon" }, { t: 20.5, lane: "bot", kind: "poacher" },
            { t: 23.0, lane: "top", kind: "boar" }
          ]
        },
        {
          name: "Wave 9 / 10 · 皇家禁卫军总攻",
          hint: "终局前夜！攒满古龙喷嚏与英雄必杀迎接最终 Boss！",
          bonusGold: 105,
          spawns: seq(0.7, 1.38, [
            ["top", "knight"], ["bot", "knight"], ["top", "boar"], ["bot", "balloon"],
            ["top", "poacher"], ["bot", "arson"], ["top", "knight"], ["bot", "boar"],
            ["top", "balloon"], ["bot", "poacher"], ["top", "arson"], ["bot", "knight"],
            ["top", "boar"], ["bot", "balloon"], ["top", "poacher"]
          ])
        },
        {
          name: "Wave 10 / 10 · 最终 BOSS：黄金屠龙圣骑士！！",
          hint: "⚔️ 圣骑士举起【黄金圣盾】时，用爆炒辣、强酸、毒镖、吞金炮或英雄技砸碎圣盾！",
          bonusGold: 200,
          spawns: [
            { t: 1.0, lane: "top", kind: "boss_paladin" },
            { t: 4.0, lane: "bot", kind: "knight" }, { t: 6.5, lane: "top", kind: "balloon" },
            { t: 9.0, lane: "bot", kind: "arson" }, { t: 11.5, lane: "top", kind: "poacher" },
            { t: 14.0, lane: "bot", kind: "boar" }, { t: 16.5, lane: "top", kind: "knight" },
            { t: 19.0, lane: "bot", kind: "balloon" }, { t: 21.5, lane: "top", kind: "arson" },
            { t: 24.0, lane: "bot", kind: "poacher" }, { t: 26.5, lane: "top", kind: "boar" },
            { t: 29.0, lane: "bot", kind: "knight" }, { t: 31.5, lane: "top", kind: "balloon" }
          ]
        }
      ]
    },

    // ========================================================================
    // STAGE 4: 幽光菌林秘境 (12 Waves · NEW Central Sanctuary + S-Curve Trails!)
    // ========================================================================
    4: {
      id: 4,
      unlocked: true,
      mapKey: "battle_map_4",
      title: "第 4 关 · 幽光菌林秘境",
      shortName: "幽光菌林秘境",
      tag: "12 波 · 中心圣殿",
      desc: "全新【中心大岛 + 双侧翼 + S 弯菌林小道】构造！中心圣殿坐拥炼金锅与祭坛，左右小岛分别产原料与冰水！第 4 波起飘来【幽光孢子雾】，第 12 波迎战会召唤小怪的【毒孢菇王】！",
      wavesLabel: "12 波攻势",
      bossLabel: "🍄 毒孢菇王",
      startGold: 195,
      chasmType: "water",
      iceZone: null,
      lavaHeatRight: false,
      windFromWave: 99,
      sporeFromWave: 3, // Wave 4+
      spawns: [{ x: 496, y: 362, fx: 1 }, { x: 702, y: 362, fx: -1 }],
      islands: [
        { x1: 162, y1: 286, x2: 366, y2: 438 },
        { x1: 422, y1: 234, x2: 764, y2: 492 },
        { x1: 804, y1: 286, x2: 984, y2: 438 }
      ],
      chasmZones: [
        { x1: 366, y1: 274, x2: 422, y2: 446 },
        { x1: 764, y1: 274, x2: 804, y2: 446 }
      ],
      bridges: [
        { id: "w_grove", x1: 350, y1: 332, x2: 436, y2: 392, orientation: "h" },
        { id: "e_shrine", x1: 748, y1: 332, x2: 820, y2: 392, orientation: "h" }
      ],
      pathTop: [
        { x: -35, y: 204 }, { x: 295, y: 192 }, { x: 425, y: 118 },
        { x: 745, y: 118 }, { x: 885, y: 192 }, { x: 1038, y: 230 }, { x: 1088, y: 342 }
      ],
      pathBot: [
        { x: -35, y: 516 }, { x: 295, y: 528 }, { x: 425, y: 604 },
        { x: 745, y: 604 }, { x: 885, y: 528 }, { x: 1038, y: 490 }, { x: 1088, y: 378 }
      ],
      turretPads: [
        { id: "G1", x: 304, y: 304 }, { id: "G2", x: 304, y: 420 },
        { id: "M1", x: 472, y: 252 }, { id: "M2", x: 594, y: 252 }, { id: "M3", x: 716, y: 252 },
        { id: "M4", x: 472, y: 474 }, { id: "M5", x: 594, y: 474 }, { id: "M6", x: 716, y: 474 },
        { id: "S1", x: 856, y: 304 }
      ],
      roadPads: [
        { id: "RG1", x: 270, y: 192 }, { id: "RG2", x: 594, y: 120 }, { id: "RG3", x: 904, y: 194 },
        { id: "RG4", x: 270, y: 528 }, { id: "RG5", x: 594, y: 602 }
      ],
      stations: [
        { id: "berry_box", type: "dispenser", gives: "raw_berry", x: 210, y: 326, label: "浆果筐" },
        { id: "chili_box", type: "dispenser", gives: "raw_chili", x: 210, y: 398, label: "辣椒筐" },
        { id: "wok_1", type: "wok", x: 468, y: 326, label: "爆炒锅" },
        { id: "wok_2", type: "wok", x: 468, y: 400, label: "爆炒锅" },
        { id: "lever_l", type: "lever", side: "left", x: 548, y: 362, label: "中左大招" },
        { id: "feast_horn", type: "gold_horn", x: 594, y: 316, label: "狂欢号角" },
        { id: "fairy_nest", type: "gold_fairy", x: 594, y: 406, label: "小精灵巢" },
        { id: "lever_r", type: "lever", side: "right", x: 874, y: 404, label: "东泉大招" },
        { id: "water_well", type: "dispenser", gives: "ice_water", x: 938, y: 324, label: "冰水井" }
      ],
      altarCenter: { x: 676, y: 362 },
      altarSlots: [
        { idx: 0, x: 638, y: 326 }, { idx: 1, x: 714, y: 326 },
        { idx: 2, x: 638, y: 400 }, { idx: 3, x: 714, y: 400 }
      ],
      waves: [
        {
          name: "Wave 1 / 12 · 菌林秘境初探",
          hint: "全新中心圣殿布局！西岛采原料，中心大岛爆炒+召唤，东岛取冰水，敌军沿 S 弯绕袭！",
          bonusGold: 45,
          spawns: seq(0.8, 1.9, [
            ["top", "grunt"], ["bot", "boar"], ["top", "boar"], ["bot", "grunt"],
            ["top", "balloon"], ["bot", "boar"], ["top", "grunt"], ["bot", "balloon"]
          ])
        },
        {
          name: "Wave 2 / 12 · 丛林突袭队",
          hint: "中心岛南北各有 3 个黄金塔位，覆盖整段 S 弯道！",
          bonusGold: 50,
          spawns: seq(0.8, 1.85, [
            ["top", "knight"], ["bot", "boar"], ["top", "balloon"], ["bot", "knight"],
            ["top", "boar"], ["bot", "balloon"], ["top", "grunt"], ["bot", "arson"], ["top", "knight"]
          ])
        },
        {
          name: "Wave 3 / 12 · 火把与偷猎潜行",
          hint: "纵火兵与偷猎贼顺着 S 弯逼近中心岛，留神西侧与东侧翼塔！",
          bonusGold: 55,
          spawns: seq(0.8, 1.8, [
            ["top", "arson"], ["bot", "poacher"], ["top", "boar"], ["bot", "arson"],
            ["top", "knight"], ["bot", "poacher"], ["top", "balloon"], ["bot", "knight"],
            ["top", "poacher"], ["bot", "boar"]
          ])
        },
        {
          name: "Wave 4 / 12 · 幽光孢子雾弥漫！",
          hint: "🍄 第 4 波起菌林会周期性飘起【紫色孢子雾】，使英雄移速略降（卡皮巴拉免疫）！",
          bonusGold: 60,
          spawns: seq(0.8, 1.7, [
            ["top", "knight"], ["bot", "balloon"], ["top", "boar"], ["bot", "knight"],
            ["top", "arson"], ["bot", "poacher"], ["top", "balloon"], ["bot", "boar"],
            ["top", "knight"], ["bot", "arson"], ["top", "balloon"]
          ])
        },
        {
          name: "Wave 5 / 12 · 铁蹄冲阵",
          hint: "高密度重甲与野猪混编，善用石龟卡住 S 弯拐点！",
          bonusGold: 65,
          spawns: seq(0.7, 1.55, [
            ["top", "boar"], ["bot", "boar"], ["top", "knight"], ["bot", "knight"],
            ["top", "balloon"], ["bot", "arson"], ["top", "poacher"], ["bot", "boar"],
            ["top", "knight"], ["bot", "balloon"], ["top", "boar"], ["bot", "knight"]
          ])
        },
        {
          name: "Wave 6 / 12 · 中盘强敌：寒霜酒桶领主！",
          hint: "❄️ 寒霜领主降临菌林！被冰封的锅与魔兽记得第一时间按 E/J 砸冰！",
          bonusGold: 95,
          spawns: [
            { t: 1.0, lane: "top", kind: "boss_frost" },
            { t: 3.5, lane: "bot", kind: "boar" }, { t: 5.5, lane: "top", kind: "balloon" },
            { t: 8.0, lane: "bot", kind: "knight" }, { t: 10.5, lane: "top", kind: "arson" },
            { t: 13.0, lane: "bot", kind: "poacher" }, { t: 15.5, lane: "top", kind: "boar" },
            { t: 18.0, lane: "bot", kind: "balloon" }, { t: 20.5, lane: "top", kind: "knight" }
          ]
        },
        {
          name: "Wave 7 / 12 · 飞艇集群压境",
          hint: "双路气球猎人潮！把防空魔兽升到 Lv.2–Lv.3 提升射速与单弹续航！",
          bonusGold: 75,
          spawns: seq(0.7, 1.45, [
            ["top", "balloon"], ["bot", "balloon"], ["top", "balloon"], ["bot", "knight"],
            ["top", "poacher"], ["bot", "balloon"], ["top", "boar"], ["bot", "balloon"],
            ["top", "arson"], ["bot", "balloon"], ["top", "knight"], ["bot", "balloon"], ["top", "boar"]
          ])
        },
        {
          name: "Wave 8 / 12 · 纵火偷猎双人组",
          hint: "纵火兵和偷猎贼频繁出没，优先点杀偷猎贼防止高级塔被扛走！",
          bonusGold: 80,
          spawns: seq(0.7, 1.4, [
            ["top", "poacher"], ["bot", "arson"], ["top", "arson"], ["bot", "poacher"],
            ["top", "knight"], ["bot", "boar"], ["top", "poacher"], ["bot", "knight"],
            ["top", "balloon"], ["bot", "arson"], ["top", "poacher"], ["bot", "boar"], ["top", "knight"]
          ])
        },
        {
          name: "Wave 9 / 12 · 二号强敌：断桥巨蟹！",
          hint: "🦀 巨蟹会剪断西岛原料桥！提前备好原料在中心岛或派袋鼠/鸭嘴兽运货！",
          bonusGold: 105,
          spawns: [
            { t: 1.0, lane: "bot", kind: "boss" },
            { t: 3.2, lane: "top", kind: "knight" }, { t: 5.2, lane: "bot", kind: "balloon" },
            { t: 7.4, lane: "top", kind: "poacher" }, { t: 9.6, lane: "bot", kind: "boar" },
            { t: 11.8, lane: "top", kind: "arson" }, { t: 14.0, lane: "bot", kind: "knight" },
            { t: 16.2, lane: "top", kind: "balloon" }, { t: 18.4, lane: "bot", kind: "poacher" },
            { t: 20.6, lane: "top", kind: "boar" }, { t: 22.8, lane: "bot", kind: "knight" }
          ]
        },
        {
          name: "Wave 10 / 12 · 菌林重装军团",
          hint: "重甲骑士 + 野猪双路强推，闪电刺猬配寒霜史莱姆感电暴击清场极快！",
          bonusGold: 95,
          spawns: seq(0.6, 1.32, [
            ["top", "knight"], ["bot", "knight"], ["top", "boar"], ["bot", "balloon"],
            ["top", "arson"], ["bot", "poacher"], ["top", "knight"], ["bot", "boar"],
            ["top", "balloon"], ["bot", "knight"], ["top", "poacher"], ["bot", "arson"],
            ["top", "knight"], ["bot", "boar"], ["top", "balloon"]
          ])
        },
        {
          name: "Wave 11 / 12 · 菇王亲卫队",
          hint: "终局前最后整备！补满所有防御塔弹药，留好喷嚏大招与英雄必杀！",
          bonusGold: 115,
          spawns: seq(0.6, 1.25, [
            ["top", "knight"], ["bot", "boar"], ["top", "balloon"], ["bot", "poacher"],
            ["top", "arson"], ["bot", "knight"], ["top", "boar"], ["bot", "balloon"],
            ["top", "poacher"], ["bot", "arson"], ["top", "knight"], ["bot", "knight"],
            ["top", "boar"], ["bot", "balloon"], ["top", "poacher"], ["bot", "arson"]
          ])
        },
        {
          name: "Wave 12 / 12 · 关底 BOSS：幽光毒孢菇王！！",
          hint: "🍄 毒孢菇王会周期性喷撒毒孢【召唤极速野猪突袭】并减速附近魔兽！全火力集火轰杀！",
          bonusGold: 220,
          spawns: [
            { t: 1.0, lane: "top", kind: "boss_spore" },
            { t: 3.8, lane: "bot", kind: "knight" }, { t: 6.2, lane: "top", kind: "balloon" },
            { t: 8.6, lane: "bot", kind: "arson" }, { t: 11.0, lane: "top", kind: "poacher" },
            { t: 13.4, lane: "bot", kind: "boar" }, { t: 15.8, lane: "top", kind: "knight" },
            { t: 18.2, lane: "bot", kind: "balloon" }, { t: 20.6, lane: "top", kind: "arson" },
            { t: 23.0, lane: "bot", kind: "poacher" }, { t: 25.4, lane: "top", kind: "knight" },
            { t: 27.8, lane: "bot", kind: "boar" }, { t: 30.2, lane: "top", kind: "balloon" }
          ]
        }
      ]
    },

    // ========================================================================
    // STAGE 5: 黑曜龙巢终极决战 (15 Waves · NEW 2x2 Four-Bastion Grand Citadel!)
    // ========================================================================
    5: {
      id: 5,
      unlocked: true,
      mapKey: "battle_map_5",
      title: "第 5 关 · 黑曜龙巢终极决战",
      shortName: "黑曜龙巢终极决战",
      tag: "15 波 · 四堡决战",
      desc: "史诗终章【四堡十字熔岩要塞 + 四座环形桥】！10 个黄金塔位 + 6 个石龟卡位点，15 波终极车轮战（巨蟹→寒霜→圣骑士），第 15 波决战【黑曜魔龙王】！",
      wavesLabel: "15 波攻势",
      bossLabel: "🐉 黑曜魔龙王",
      startGold: 220,
      chasmType: "lava",
      iceZone: null,
      lavaHeatRight: true,
      windFromWave: 6,  // Wave 7+
      sporeFromWave: 99,
      spawns: [{ x: 300, y: 248, fx: 1 }, { x: 620, y: 248, fx: -1 }],
      islands: [
        { x1: 118, y1: 174, x2: 452, y2: 322 },
        { x1: 118, y1: 398, x2: 452, y2: 546 },
        { x1: 544, y1: 174, x2: 882, y2: 322 },
        { x1: 544, y1: 398, x2: 882, y2: 546 }
      ],
      chasmZones: [
        { x1: 452, y1: 174, x2: 544, y2: 546 },
        { x1: 118, y1: 322, x2: 882, y2: 398 }
      ],
      bridges: [
        { id: "w_v", x1: 252, y1: 308, x2: 318, y2: 412, orientation: "v" },
        { id: "e_v", x1: 664, y1: 308, x2: 730, y2: 412, orientation: "v" },
        { id: "n_h", x1: 438, y1: 218, x2: 558, y2: 278, orientation: "h" },
        { id: "s_h", x1: 438, y1: 442, x2: 558, y2: 502, orientation: "h" }
      ],
      pathTop: [{ x: -35, y: 78 }, { x: 945, y: 78 }, { x: 1055, y: 158 }, { x: 1088, y: 342 }],
      pathBot: [{ x: -35, y: 644 }, { x: 945, y: 644 }, { x: 1055, y: 564 }, { x: 1088, y: 378 }],
      turretPads: [
        { id: "NW1", x: 185, y: 196 }, { id: "NW2", x: 386, y: 196 },
        { id: "SW1", x: 185, y: 522 }, { id: "SW2", x: 386, y: 522 },
        { id: "NE1", x: 598, y: 196 }, { id: "NE2", x: 690, y: 196 }, { id: "NE3", x: 846, y: 196 },
        { id: "SE1", x: 598, y: 522 }, { id: "SE2", x: 716, y: 522 }, { id: "SE3", x: 846, y: 522 }
      ],
      roadPads: [
        { id: "RO1", x: 235, y: 82 }, { id: "RO2", x: 500, y: 82 }, { id: "RO3", x: 820, y: 82 },
        { id: "RO4", x: 235, y: 640 }, { id: "RO5", x: 500, y: 640 }, { id: "RO6", x: 820, y: 640 }
      ],
      stations: [
        { id: "berry_box", type: "dispenser", gives: "raw_berry", x: 164, y: 274, label: "浆果筐" },
        { id: "chili_box", type: "dispenser", gives: "raw_chili", x: 242, y: 274, label: "辣椒筐" },
        { id: "wok_1", type: "wok", x: 384, y: 274, label: "北爆炒锅" },
        { id: "wok_2", type: "wok", x: 204, y: 454, label: "南爆炒锅" },
        { id: "lever_l", type: "lever", side: "left", x: 384, y: 454, label: "西大招杆" },
        { id: "feast_horn", type: "gold_horn", x: 294, y: 454, label: "狂欢号角" },
        { id: "lever_r", type: "lever", side: "right", x: 604, y: 456, label: "东大招杆" },
        { id: "fairy_nest", type: "gold_fairy", x: 716, y: 456, label: "小精灵巢" },
        { id: "water_well", type: "dispenser", gives: "ice_water", x: 832, y: 456, label: "冰水井" }
      ],
      altarCenter: { x: 778, y: 268 },
      altarSlots: [
        { idx: 0, x: 742, y: 242 }, { idx: 1, x: 814, y: 242 },
        { idx: 2, x: 742, y: 298 }, { idx: 3, x: 814, y: 298 }
      ],
      waves: [
        {
          name: "Wave 1 / 15 · 黑曜四堡集结",
          hint: "终极四堡十字要塞！西北产料、西南炒菜、东北祭坛、东南冰水，4 座环桥四通八达！",
          bonusGold: 50,
          spawns: seq(0.8, 1.85, [
            ["top", "grunt"], ["bot", "boar"], ["top", "boar"], ["bot", "knight"],
            ["top", "balloon"], ["bot", "boar"], ["top", "knight"], ["bot", "balloon"], ["top", "grunt"]
          ])
        },
        {
          name: "Wave 2 / 15 · 熔岩前哨突击",
          hint: "开局 220G 充裕资金，迅速铺开上下防线！",
          bonusGold: 55,
          spawns: seq(0.8, 1.75, [
            ["top", "knight"], ["bot", "balloon"], ["top", "boar"], ["bot", "knight"],
            ["top", "arson"], ["bot", "boar"], ["top", "balloon"], ["bot", "arson"], ["top", "knight"], ["bot", "boar"]
          ])
        },
        {
          name: "Wave 3 / 15 · 偷猎飞艇协攻",
          hint: "四座堡垒路线宽阔，防好偷猎贼与纵火兵！",
          bonusGold: 60,
          spawns: seq(0.75, 1.68, [
            ["top", "poacher"], ["bot", "balloon"], ["top", "arson"], ["bot", "poacher"],
            ["top", "knight"], ["bot", "boar"], ["top", "balloon"], ["bot", "knight"],
            ["top", "poacher"], ["bot", "arson"], ["top", "boar"]
          ])
        },
        {
          name: "Wave 4 / 15 · 黑曜重甲洪流",
          hint: "重甲骑士大队压境！记得提前给主力升级 Lv.2 提升破甲和单弹续航。",
          bonusGold: 65,
          spawns: seq(0.7, 1.55, [
            ["top", "knight"], ["bot", "knight"], ["top", "boar"], ["bot", "boar"],
            ["top", "balloon"], ["bot", "arson"], ["top", "knight"], ["bot", "poacher"],
            ["top", "boar"], ["bot", "knight"], ["top", "balloon"], ["bot", "knight"]
          ])
        },
        {
          name: "Wave 5 / 15 · 一号 Boss：断桥巨蟹！",
          hint: "🦀 巨蟹剪断一座环桥也别慌，另外三座环桥照样通行！",
          bonusGold: 95,
          spawns: [
            { t: 1.0, lane: "top", kind: "boss" },
            { t: 3.4, lane: "bot", kind: "knight" }, { t: 5.4, lane: "top", kind: "balloon" },
            { t: 7.6, lane: "bot", kind: "boar" }, { t: 9.8, lane: "top", kind: "arson" },
            { t: 12.0, lane: "bot", kind: "poacher" }, { t: 14.2, lane: "top", kind: "knight" },
            { t: 16.4, lane: "bot", kind: "balloon" }, { t: 18.6, lane: "top", kind: "boar" }
          ]
        },
        {
          name: "Wave 6 / 15 · 空中纵火编队",
          hint: "气球 + 纵火兵齐飞，备好冰水井！",
          bonusGold: 75,
          spawns: seq(0.7, 1.45, [
            ["top", "balloon"], ["bot", "arson"], ["top", "balloon"], ["bot", "balloon"],
            ["top", "arson"], ["bot", "poacher"], ["top", "knight"], ["bot", "balloon"],
            ["top", "boar"], ["bot", "arson"], ["top", "balloon"], ["bot", "knight"], ["top", "balloon"]
          ])
        },
        {
          name: "Wave 7 / 15 · 火山热风来袭！",
          hint: "🌪️ 第 7 波起火山口将刮起热风推力，小心走位别滑偏！",
          bonusGold: 80,
          spawns: seq(0.7, 1.4, [
            ["top", "boar"], ["bot", "knight"], ["top", "poacher"], ["bot", "boar"],
            ["top", "balloon"], ["bot", "arson"], ["top", "knight"], ["bot", "poacher"],
            ["top", "boar"], ["bot", "balloon"], ["top", "knight"], ["bot", "boar"], ["top", "arson"]
          ])
        },
        {
          name: "Wave 8 / 15 · 铁壁合围",
          hint: "高强度混合推进！逐步将主力防御塔全部拉满 Lv.3 金冠！",
          bonusGold: 85,
          spawns: seq(0.65, 1.35, [
            ["top", "knight"], ["bot", "knight"], ["top", "arson"], ["bot", "poacher"],
            ["top", "balloon"], ["bot", "boar"], ["top", "knight"], ["bot", "balloon"],
            ["top", "poacher"], ["bot", "knight"], ["top", "arson"], ["bot", "boar"],
            ["top", "knight"], ["bot", "balloon"]
          ])
        },
        {
          name: "Wave 9 / 15 · 二号 Boss：寒霜酒桶领主！",
          hint: "❄️ 寒霜领主登场！及时敲碎冰块解冻魔兽和锅！",
          bonusGold: 110,
          spawns: [
            { t: 1.0, lane: "bot", kind: "boss_frost" },
            { t: 3.2, lane: "top", kind: "knight" }, { t: 5.0, lane: "bot", kind: "balloon" },
            { t: 7.0, lane: "top", kind: "boar" }, { t: 9.0, lane: "bot", kind: "poacher" },
            { t: 11.0, lane: "top", kind: "arson" }, { t: 13.0, lane: "bot", kind: "knight" },
            { t: 15.0, lane: "top", kind: "balloon" }, { t: 17.0, lane: "bot", kind: "boar" },
            { t: 19.0, lane: "top", kind: "poacher" }, { t: 21.0, lane: "bot", kind: "knight" }
          ]
        },
        {
          name: "Wave 10 / 15 · 狂暴野猪冲锋潮",
          hint: "双路高速野猪群！石龟卡位 + 寒霜减速 + 闪电刺猬感电清场！",
          bonusGold: 95,
          spawns: seq(0.6, 1.18, [
            ["top", "boar"], ["bot", "boar"], ["top", "boar"], ["bot", "boar"],
            ["top", "balloon"], ["bot", "knight"], ["top", "boar"], ["bot", "boar"],
            ["top", "poacher"], ["bot", "arson"], ["top", "boar"], ["bot", "boar"],
            ["top", "knight"], ["bot", "balloon"], ["top", "boar"], ["bot", "boar"]
          ])
        },
        {
          name: "Wave 11 / 15 · 三号 Boss：毒孢菇王！",
          hint: "🍄 毒孢菇王卷土重来！快集火秒掉，防止它不断召唤野猪！",
          bonusGold: 120,
          spawns: [
            { t: 1.0, lane: "top", kind: "boss_spore" },
            { t: 3.2, lane: "bot", kind: "knight" }, { t: 5.2, lane: "top", kind: "balloon" },
            { t: 7.2, lane: "bot", kind: "poacher" }, { t: 9.2, lane: "top", kind: "arson" },
            { t: 11.2, lane: "bot", kind: "boar" }, { t: 13.2, lane: "top", kind: "knight" },
            { t: 15.2, lane: "bot", kind: "balloon" }, { t: 17.2, lane: "top", kind: "poacher" },
            { t: 19.2, lane: "bot", kind: "knight" }
          ]
        },
        {
          name: "Wave 12 / 15 · 四号 Boss：黄金屠龙圣骑士！",
          hint: "⚔️ 圣骑士举起黄金圣盾！爆炒辣 + 强酸 + 英雄破甲技全力破盾！",
          bonusGold: 135,
          spawns: [
            { t: 1.0, lane: "bot", kind: "boss_paladin" },
            { t: 3.2, lane: "top", kind: "knight" }, { t: 5.2, lane: "bot", kind: "balloon" },
            { t: 7.2, lane: "top", kind: "arson" }, { t: 9.2, lane: "bot", kind: "poacher" },
            { t: 11.2, lane: "top", kind: "boar" }, { t: 13.2, lane: "bot", kind: "knight" },
            { t: 15.2, lane: "top", kind: "balloon" }, { t: 17.2, lane: "bot", kind: "arson" },
            { t: 19.2, lane: "top", kind: "knight" }, { t: 21.2, lane: "bot", kind: "poacher" }
          ]
        },
        {
          name: "Wave 13 / 15 · 皇家精锐总攻",
          hint: "最后 3 波！把多余金币砸给吞金巨蛙或升级所有 Lv.3 防御塔！",
          bonusGold: 115,
          spawns: seq(0.6, 1.15, [
            ["top", "knight"], ["bot", "knight"], ["top", "balloon"], ["bot", "boar"],
            ["top", "poacher"], ["bot", "arson"], ["top", "knight"], ["bot", "balloon"],
            ["top", "boar"], ["bot", "poacher"], ["top", "arson"], ["bot", "knight"],
            ["top", "balloon"], ["bot", "boar"], ["top", "knight"], ["bot", "knight"]
          ])
        },
        {
          name: "Wave 14 / 15 · 魔龙前哨终极潮",
          hint: "终极决战前夜！攒满古龙喷嚏与英雄大招，迎接第 15 波黑曜魔龙王！",
          bonusGold: 135,
          spawns: seq(0.55, 1.1, [
            ["top", "knight"], ["bot", "boar"], ["top", "balloon"], ["bot", "poacher"],
            ["top", "arson"], ["bot", "knight"], ["top", "knight"], ["bot", "balloon"],
            ["top", "boar"], ["bot", "arson"], ["top", "poacher"], ["bot", "knight"],
            ["top", "balloon"], ["bot", "boar"], ["top", "knight"], ["bot", "poacher"],
            ["top", "arson"], ["bot", "knight"]
          ])
        },
        {
          name: "Wave 15 / 15 · 终极 BOSS：黑曜魔龙王！！！",
          hint: "🐉 终极 Boss 黑曜魔龙王降临！它会同时点火、冰封并举起黑曜圣盾！倾尽全部火力与英雄大招击败它！",
          bonusGold: 300,
          spawns: [
            { t: 1.0, lane: "top", kind: "boss_obsidian" },
            { t: 3.6, lane: "bot", kind: "knight" }, { t: 5.8, lane: "top", kind: "balloon" },
            { t: 8.0, lane: "bot", kind: "arson" }, { t: 10.2, lane: "top", kind: "poacher" },
            { t: 12.4, lane: "bot", kind: "boar" }, { t: 14.6, lane: "top", kind: "knight" },
            { t: 16.8, lane: "bot", kind: "balloon" }, { t: 19.0, lane: "top", kind: "arson" },
            { t: 21.2, lane: "bot", kind: "poacher" }, { t: 23.4, lane: "top", kind: "knight" },
            { t: 25.6, lane: "bot", kind: "boar" }, { t: 27.8, lane: "top", kind: "balloon" },
            { t: 30.0, lane: "bot", kind: "knight" }, { t: 32.2, lane: "top", kind: "poacher" }
          ]
        }
      ]
    }
  };

  return { STAGES };
})();
