/* ============================================================================
 * OverRushed v1.0 — 3D Maps & Nintendo Toybox Diorama Architect
 * Exports window.OverRushedMaps3D = { STAGES, buildStageDiorama, updateStageDiorama }
 * Classic <script> module (NO ES modules). Uses window.OverRushed3D helpers.
 * World Coordinate Contract:
 *   X: [-16, +16] (left -> right)
 *   Z: [-9.5, +9.5] (north -> south)
 *   Y = 0.0  walkable island top
 *   Y = -1.6 water / lava / canyon mist bed
 * ============================================================================ */

window.OverRushedMaps3D = (() => {
  "use strict";

  const R3D = window.OverRushed3D;

  // ==========================================================================
  // STAGE DEFINITIONS (3 Distinct Nintendo 2.5D Diorama Stages)
  // ==========================================================================
  const STAGES = [
    // ------------------------------------------------------------------------
    // STAGE 1: 断桥辣椒工坊 (5 Waves, Boss: 皇家断桥巨蟹)
    // ------------------------------------------------------------------------
    {
      id: 1,
      unlocked: true,
      title: "第一关 · 断桥辣椒工坊",
      shortName: "断桥工坊",
      tag: "经典分工 · 跨河抛接",
      desc: "左岸采摘爆炒、右岸建塔召宠！跨河投递可触发【双人共鸣核心】，野猪撞断木桥时快抢修，巨蟹开盾时双人同步敲响两岸共鸣钟！",
      wavesLabel: "5 波 · 断桥试炼",
      bossLabel: "皇家断桥巨蟹",
      startGold: 140,
      chasmType: "water",
      skyColor: 0x8fe3ff,
      fogColor: 0xbef0ff,
      iceZone: null,
      lavaHeatSouth: false,
      windFromWave: 99,
      babyDragonPos: { x: 14.2, z: 0 },
      spawns: [
        { x: -6.2, z: 0.0, fx: 1 },
        { x: 5.4, z: 0.0, fx: -1 }
      ],
      islands: [
        { x1: -13.5, z1: -5.2, x2: -2.2, z2: 5.2 },
        { x1: 2.2, z1: -5.2, x2: 13.0, z2: 5.2 }
      ],
      chasmZones: [
        { x1: -2.2, z1: -9.5, x2: 2.2, z2: 9.5 }
      ],
      bridges: [
        { id: "main_bridge", x1: -2.6, z1: -1.2, x2: 2.6, z2: 1.2, orientation: "h" }
      ],
      pathTop: [
        { x: -17.5, z: -7.4 },
        { x: -12.0, z: -7.4 },
        { x: -5.0, z: -7.4 },
        { x: 0.0, z: -7.4 },
        { x: 6.5, z: -7.4 },
        { x: 12.6, z: -7.4 },
        { x: 14.2, z: -5.4 },
        { x: 14.2, z: -2.4 },
        { x: 13.8, z: -0.6 }
      ],
      pathBot: [
        { x: -17.5, z: 7.4 },
        { x: -12.0, z: 7.4 },
        { x: -5.0, z: 7.4 },
        { x: 0.0, z: 7.4 },
        { x: 6.5, z: 7.4 },
        { x: 12.6, z: 7.4 },
        { x: 14.2, z: 5.4 },
        { x: 14.2, z: 2.4 },
        { x: 13.8, z: 0.6 }
      ],
      turretPads: [
        { id: "t1", x: -11.2, z: -4.3 },
        { id: "t2", x: -5.6, z: -4.3 },
        { id: "t3", x: 4.8, z: -4.3 },
        { id: "t4", x: 10.4, z: -4.3 },
        { id: "t5", x: -11.2, z: 4.3 },
        { id: "t6", x: -5.6, z: 4.3 },
        { id: "t7", x: 4.8, z: 4.3 },
        { id: "t8", x: 10.4, z: 4.3 }
      ],
      roadPads: [
        { id: "r1", x: -8.4, z: -7.4 },
        { id: "r2", x: 7.6, z: -7.4 },
        { id: "r3", x: -8.4, z: 7.4 },
        { id: "r4", x: 7.6, z: 7.4 }
      ],
      altarCenter: { x: 8.8, z: 0.0 },
      altarSlots: [
        { idx: 0, x: 7.7, z: -1.1 },
        { idx: 1, x: 9.9, z: -1.1 },
        { idx: 2, x: 7.7, z: 1.1 },
        { idx: 3, x: 9.9, z: 1.1 }
      ],
      stations: [
        { id: "berry_box", type: "dispenser", gives: "raw_berry", x: -11.8, z: -1.6, label: "蓝莓箱" },
        { id: "chili_box", type: "dispenser", gives: "raw_chili", x: -11.8, z: 1.6, label: "辣椒箱" },
        { id: "bell_l", type: "coop_bell", side: "left", x: -10.2, z: 0.0, label: "左共鸣钟" },
        { id: "wok_1", type: "wok", x: -8.2, z: -1.8, label: "爆炒灶①" },
        { id: "wok_2", type: "wok", x: -8.2, z: 1.8, label: "爆炒灶②" },
        { id: "lever_l", type: "lever", side: "left", x: -4.2, z: -2.3, label: "左合体杆" },
        { id: "water_well", type: "dispenser", gives: "ice_water", x: -4.5, z: 2.2, label: "冰水井" },
        { id: "lever_r", type: "lever", side: "right", x: 4.2, z: -2.3, label: "右合体杆" },
        { id: "bell_r", type: "coop_bell", side: "right", x: 11.8, z: 0.0, label: "右共鸣钟" }
      ],
      waves: [
        {
          name: "第1波 · 工坊热身",
          hint: "左岸炒爆炒辣椒、右岸在祭坛召唤萌宠守路！试试跨河抛接触发【共鸣核心】",
          bonusGold: 50,
          spawns: [
            { t: 1.0, lane: "top", kind: "grunt" },
            { t: 4.0, lane: "bot", kind: "grunt" },
            { t: 7.5, lane: "top", kind: "grunt" },
            { t: 10.5, lane: "bot", kind: "grunt" },
            { t: 14.0, lane: "top", kind: "grunt" },
            { t: 16.5, lane: "bot", kind: "grunt" }
          ]
        },
        {
          name: "第2波 · 铁甲与纵火贼",
          hint: "纵火贼会让灶台着火！快去冰水井取冰水灭火，同时用爆炒辣椒击破重甲骑士",
          bonusGold: 60,
          spawns: [
            { t: 1.0, lane: "top", kind: "grunt" },
            { t: 3.5, lane: "bot", kind: "knight" },
            { t: 7.0, lane: "top", kind: "arson" },
            { t: 10.0, lane: "bot", kind: "grunt" },
            { t: 13.0, lane: "top", kind: "knight" },
            { t: 16.5, lane: "bot", kind: "arson" },
            { t: 19.5, lane: "top", kind: "grunt" }
          ]
        },
        {
          name: "第3波 · 气球空袭与偷猎者",
          hint: "蓝莓射手擅长打空中气球，偷猎者会直奔萌宠——记得给防线补弹！",
          bonusGold: 70,
          spawns: [
            { t: 1.0, lane: "top", kind: "balloon" },
            { t: 3.5, lane: "bot", kind: "grunt" },
            { t: 6.5, lane: "bot", kind: "poacher" },
            { t: 9.5, lane: "top", kind: "balloon" },
            { t: 12.5, lane: "top", kind: "knight" },
            { t: 15.5, lane: "bot", kind: "balloon" },
            { t: 18.5, lane: "top", kind: "poacher" },
            { t: 21.5, lane: "bot", kind: "knight" }
          ]
        },
        {
          name: "第4波 · 冲桥野猪大军",
          hint: "注意野猪会撞断木桥！桥断后仍可跨河抛投食材，别忘了趁隙修好木桥",
          bonusGold: 85,
          spawns: [
            { t: 1.0, lane: "top", kind: "boar" },
            { t: 3.5, lane: "bot", kind: "grunt" },
            { t: 6.0, lane: "top", kind: "arson" },
            { t: 9.0, lane: "bot", kind: "boar" },
            { t: 12.0, lane: "top", kind: "balloon" },
            { t: 14.5, lane: "bot", kind: "knight" },
            { t: 17.5, lane: "top", kind: "poacher" },
            { t: 20.5, lane: "bot", kind: "balloon" },
            { t: 23.0, lane: "top", kind: "knight" }
          ]
        },
        {
          name: "第5波 · 皇家断桥巨蟹降临",
          hint: "BOSS 登场！巨蟹举起皇家护盾时，双人必须同步敲响左右【共鸣钟】破盾！",
          bonusGold: 160,
          spawns: [
            { t: 1.2, lane: "top", kind: "grunt" },
            { t: 2.5, lane: "bot", kind: "grunt" },
            { t: 5.0, lane: "top", kind: "boss" },
            { t: 9.5, lane: "bot", kind: "arson" },
            { t: 13.0, lane: "top", kind: "balloon" },
            { t: 16.5, lane: "bot", kind: "boar" },
            { t: 20.5, lane: "top", kind: "knight" },
            { t: 24.5, lane: "bot", kind: "poacher" },
            { t: 28.0, lane: "top", kind: "balloon" }
          ]
        }
      ]
    },

    // ------------------------------------------------------------------------
    // STAGE 2: 冰火双岛酒馆 (8 Waves, Boss: 寒霜酒桶领主)
    // ------------------------------------------------------------------------
    {
      id: 2,
      unlocked: true,
      title: "第二关 · 冰火双岛酒馆",
      shortName: "冰火酒馆",
      tag: "南北割裂 · 冰滑熔炉",
      desc: "北岸寒霜岛光滑打滑但盛产原料与冰水，南岸熔岩酒馆热浪加快爆炒却极易起火！善用双竖桥与跨沟抛接，合鸣南北双钟击败寒霜酒桶领主！",
      wavesLabel: "8 波 · 冰火双岛",
      bossLabel: "寒霜酒桶领主",
      startGold: 160,
      chasmType: "lava",
      skyColor: 0x3b2654,
      fogColor: 0x522e5f,
      iceZone: { x1: -13.0, z1: -5.4, x2: 12.3, z2: -1.4 },
      lavaHeatSouth: true,
      windFromWave: 99,
      babyDragonPos: { x: 14.2, z: 0 },
      spawns: [
        { x: -5.4, z: -3.2, fx: 1 },
        { x: -5.4, z: 3.2, fx: 1 }
      ],
      islands: [
        { x1: -13.5, z1: -5.6, x2: 12.8, z2: -1.3 },
        { x1: -13.5, z1: 1.3, x2: 12.8, z2: 5.6 }
      ],
      chasmZones: [
        { x1: -16.0, z1: -1.3, x2: 16.0, z2: 1.3 }
      ],
      bridges: [
        { id: "west_vbridge", x1: -6.5, z1: -1.8, x2: -4.3, z2: 1.8, orientation: "v" },
        { id: "east_vbridge", x1: 3.5, z1: -1.8, x2: 5.7, z2: 1.8, orientation: "v" }
      ],
      pathTop: [
        { x: -17.5, z: -7.6 },
        { x: -10.5, z: -7.6 },
        { x: -2.0, z: -7.6 },
        { x: 6.0, z: -7.6 },
        { x: 12.6, z: -7.6 },
        { x: 14.2, z: -5.4 },
        { x: 14.2, z: -2.4 },
        { x: 13.8, z: -0.6 }
      ],
      pathBot: [
        { x: -17.5, z: 7.6 },
        { x: -10.5, z: 7.6 },
        { x: -2.0, z: 7.6 },
        { x: 6.0, z: 7.6 },
        { x: 12.6, z: 7.6 },
        { x: 14.2, z: 5.4 },
        { x: 14.2, z: 2.4 },
        { x: 13.8, z: 0.6 }
      ],
      turretPads: [
        { id: "t1", x: -11.4, z: -4.8 },
        { id: "t2", x: -6.0, z: -4.8 },
        { id: "t3", x: -0.4, z: -4.8 },
        { id: "t4", x: 5.2, z: -4.8 },
        { id: "t5", x: 10.6, z: -4.8 },
        { id: "t6", x: -10.8, z: 4.8 },
        { id: "t7", x: -3.6, z: 4.8 },
        { id: "t8", x: 2.4, z: 4.8 },
        { id: "t9", x: 11.6, z: 4.8 }
      ],
      roadPads: [
        { id: "r1", x: -8.5, z: -7.6 },
        { id: "r2", x: 2.4, z: -7.6 },
        { id: "r3", x: -7.2, z: 7.6 },
        { id: "r4", x: 7.2, z: 7.6 }
      ],
      altarCenter: { x: 7.8, z: 3.1 },
      altarSlots: [
        { idx: 0, x: 6.8, z: 2.1 },
        { idx: 1, x: 8.8, z: 2.1 },
        { idx: 2, x: 6.8, z: 4.1 },
        { idx: 3, x: 8.8, z: 4.1 }
      ],
      stations: [
        { id: "bell_l", type: "coop_bell", side: "left", x: -11.8, z: -2.5, label: "北霜共鸣钟" },
        { id: "berry_box", type: "dispenser", gives: "raw_berry", x: -9.2, z: -2.5, label: "霜冻蓝莓箱" },
        { id: "chili_box", type: "dispenser", gives: "raw_chili", x: -2.5, z: -2.5, label: "红椒箱" },
        { id: "water_well", type: "dispenser", gives: "ice_water", x: 1.2, z: -2.5, label: "寒霜冰井" },
        { id: "lever_l", type: "lever", side: "left", x: 8.2, z: -2.5, label: "北合体杆" },
        { id: "wok_1", type: "wok", x: -10.8, z: 2.5, label: "熔岩大灶①" },
        { id: "wok_2", type: "wok", x: -7.8, z: 2.5, label: "熔岩大灶②" },
        { id: "lever_r", type: "lever", side: "right", x: -1.6, z: 2.5, label: "南合体杆" },
        { id: "bell_r", type: "coop_bell", side: "right", x: 11.5, z: 2.4, label: "南焰共鸣钟" }
      ],
      waves: [
        {
          name: "第1波 · 酒馆开张",
          hint: "北岛冰面微滑、南岛熔炉加温！北岸直接把生辣椒隔沟抛给南岸队友下锅吧",
          bonusGold: 55,
          spawns: [
            { t: 1.0, lane: "top", kind: "grunt" },
            { t: 3.5, lane: "bot", kind: "grunt" },
            { t: 6.5, lane: "top", kind: "grunt" },
            { t: 9.5, lane: "bot", kind: "knight" },
            { t: 13.0, lane: "top", kind: "grunt" },
            { t: 16.0, lane: "bot", kind: "grunt" }
          ]
        },
        {
          name: "第2波 · 烈焰试探",
          hint: "南岸熔岩灶台更容易起火，北岸随时准备抛送冰水桶支援灭火！",
          bonusGold: 65,
          spawns: [
            { t: 1.0, lane: "bot", kind: "arson" },
            { t: 3.5, lane: "top", kind: "grunt" },
            { t: 6.5, lane: "top", kind: "knight" },
            { t: 9.5, lane: "bot", kind: "poacher" },
            { t: 12.5, lane: "top", kind: "arson" },
            { t: 15.5, lane: "bot", kind: "grunt" },
            { t: 18.5, lane: "top", kind: "knight" }
          ]
        },
        {
          name: "第3波 · 冰空飘球",
          hint: "大量气球从南北双路逼近！尽快在冰岸与火岸都部署对空蓝莓塔",
          bonusGold: 75,
          spawns: [
            { t: 1.0, lane: "top", kind: "balloon" },
            { t: 3.0, lane: "bot", kind: "balloon" },
            { t: 6.0, lane: "top", kind: "grunt" },
            { t: 8.5, lane: "bot", kind: "knight" },
            { t: 11.5, lane: "top", kind: "balloon" },
            { t: 14.5, lane: "bot", kind: "balloon" },
            { t: 17.5, lane: "top", kind: "poacher" },
            { t: 20.5, lane: "bot", kind: "grunt" }
          ]
        },
        {
          name: "第4波 · 双桥野猪冲击",
          hint: "野猪专撞南北竖桥！保留至少一座桥畅通，或靠跨沟投接稳住节奏",
          bonusGold: 85,
          spawns: [
            { t: 1.0, lane: "top", kind: "boar" },
            { t: 3.5, lane: "bot", kind: "boar" },
            { t: 6.5, lane: "top", kind: "arson" },
            { t: 9.5, lane: "bot", kind: "grunt" },
            { t: 12.5, lane: "top", kind: "knight" },
            { t: 15.5, lane: "bot", kind: "arson" },
            { t: 18.5, lane: "top", kind: "boar" },
            { t: 21.5, lane: "bot", kind: "balloon" }
          ]
        },
        {
          name: "第5波 · 暗影偷猎团",
          hint: "偷猎者与铁甲混编突袭，优先保护东侧祭坛与关键主力输出宠！",
          bonusGold: 95,
          spawns: [
            { t: 1.0, lane: "top", kind: "poacher" },
            { t: 3.0, lane: "bot", kind: "poacher" },
            { t: 6.0, lane: "top", kind: "knight" },
            { t: 8.5, lane: "bot", kind: "knight" },
            { t: 11.5, lane: "top", kind: "balloon" },
            { t: 14.0, lane: "bot", kind: "arson" },
            { t: 17.0, lane: "top", kind: "poacher" },
            { t: 19.5, lane: "bot", kind: "balloon" },
            { t: 22.5, lane: "top", kind: "knight" }
          ]
        },
        {
          name: "第6波 · 冰火夹击",
          hint: "双线高密度攻势！别忘了攒满能量后双人同步拉下南北【合体拉杆】清场",
          bonusGold: 105,
          spawns: [
            { t: 1.0, lane: "top", kind: "boar" },
            { t: 2.8, lane: "bot", kind: "arson" },
            { t: 5.5, lane: "top", kind: "balloon" },
            { t: 7.5, lane: "bot", kind: "knight" },
            { t: 10.5, lane: "top", kind: "knight" },
            { t: 12.8, lane: "bot", kind: "boar" },
            { t: 15.5, lane: "top", kind: "arson" },
            { t: 18.0, lane: "bot", kind: "balloon" },
            { t: 21.0, lane: "top", kind: "poacher" },
            { t: 23.5, lane: "bot", kind: "knight" }
          ]
        },
        {
          name: "第7波 · 领主禁卫军",
          hint: "Boss 马上到来！趁本波攒足金币与爆炒弹药，提前规划双人敲钟路线",
          bonusGold: 120,
          spawns: [
            { t: 1.0, lane: "top", kind: "knight" },
            { t: 2.5, lane: "bot", kind: "knight" },
            { t: 5.5, lane: "top", kind: "boar" },
            { t: 8.0, lane: "bot", kind: "poacher" },
            { t: 10.5, lane: "top", kind: "balloon" },
            { t: 13.0, lane: "bot", kind: "balloon" },
            { t: 15.5, lane: "top", kind: "arson" },
            { t: 18.0, lane: "bot", kind: "boar" },
            { t: 21.0, lane: "top", kind: "poacher" },
            { t: 23.5, lane: "bot", kind: "arson" }
          ]
        },
        {
          name: "第8波 · 寒霜酒桶领主现身",
          hint: "BOSS 寒霜酒桶领主会冻结灶台并开启寒冰护盾！双人同步敲响【北霜钟+南焰钟】破盾！",
          bonusGold: 220,
          spawns: [
            { t: 1.0, lane: "top", kind: "knight" },
            { t: 2.5, lane: "bot", kind: "grunt" },
            { t: 5.0, lane: "bot", kind: "boss_frost" },
            { t: 9.0, lane: "top", kind: "balloon" },
            { t: 12.5, lane: "bot", kind: "arson" },
            { t: 16.0, lane: "top", kind: "boar" },
            { t: 19.5, lane: "bot", kind: "poacher" },
            { t: 23.5, lane: "top", kind: "knight" },
            { t: 27.0, lane: "bot", kind: "balloon" },
            { t: 30.5, lane: "top", kind: "boar" }
          ]
        }
      ]
    },

    // ------------------------------------------------------------------------
    // STAGE 3: 皇家三台大峡谷 (10 Waves, Boss: 黄金屠龙圣骑士)
    // ------------------------------------------------------------------------
    {
      id: 3,
      unlocked: true,
      title: "第三关 · 皇家三台大峡谷",
      shortName: "三台峡谷",
      tag: "终局挑战 · Z桥狂风",
      desc: "赤岩三台由错位Z字双桥相连：西台采摘、中台指挥堡垒爆炒控场、东台圣坛召宠！第6波起峡谷狂风席卷，携手双钟破盾迎战黄金屠龙圣骑士！",
      wavesLabel: "10 波 · 终局峡谷",
      bossLabel: "黄金屠龙圣骑士",
      startGold: 180,
      chasmType: "canyon",
      skyColor: 0xf4a261,
      fogColor: 0xf6c28b,
      iceZone: null,
      lavaHeatSouth: false,
      windFromWave: 5,
      babyDragonPos: { x: 14.2, z: 0 },
      spawns: [
        { x: -10.0, z: 0.0, fx: 1 },
        { x: 0.0, z: 0.0, fx: 1 }
      ],
      islands: [
        { x1: -14.2, z1: -5.0, x2: -5.8, z2: 5.0 },
        { x1: -3.2, z1: -4.4, x2: 3.2, z2: 4.4 },
        { x1: 5.8, z1: -4.4, x2: 13.2, z2: 4.4 }
      ],
      chasmZones: [
        { x1: -5.8, z1: -9.5, x2: -3.2, z2: 9.5 },
        { x1: 3.2, z1: -9.5, x2: 5.8, z2: 9.5 }
      ],
      bridges: [
        { id: "west_mid", x1: -6.2, z1: -2.4, x2: -2.8, z2: -0.2, orientation: "h" },
        { id: "mid_east", x1: 2.8, z1: 0.2, x2: 6.2, z2: 2.4, orientation: "h" }
      ],
      pathTop: [
        { x: -17.5, z: -7.6 },
        { x: -11.5, z: -7.4 },
        { x: -4.5, z: -7.0 },
        { x: 1.5, z: -6.6 },
        { x: 8.5, z: -6.2 },
        { x: 13.2, z: -5.0 },
        { x: 14.2, z: -2.4 },
        { x: 13.8, z: -0.6 }
      ],
      pathBot: [
        { x: -17.5, z: 7.6 },
        { x: -11.5, z: 7.4 },
        { x: -4.5, z: 7.0 },
        { x: 1.5, z: 6.6 },
        { x: 8.5, z: 6.2 },
        { x: 13.2, z: 5.0 },
        { x: 14.2, z: 2.4 },
        { x: 13.8, z: 0.6 }
      ],
      turretPads: [
        { id: "t1", x: -12.4, z: -4.1 },
        { id: "t2", x: -7.8, z: -4.1 },
        { id: "t3", x: -12.4, z: 4.1 },
        { id: "t4", x: -7.8, z: 4.1 },
        { id: "t5", x: 0.0, z: -3.6 },
        { id: "t6", x: 0.0, z: 3.6 },
        { id: "t7", x: 9.5, z: -3.6 },
        { id: "t8", x: 9.5, z: 3.6 }
      ],
      roadPads: [
        { id: "r1", x: -10.2, z: -7.3 },
        { id: "r2", x: 0.0, z: -6.7 },
        { id: "r3", x: 9.5, z: -6.0 },
        { id: "r4", x: -10.2, z: 7.3 },
        { id: "r5", x: 0.0, z: 6.7 }
      ],
      altarCenter: { x: 9.2, z: 0.0 },
      altarSlots: [
        { idx: 0, x: 8.2, z: -1.05 },
        { idx: 1, x: 10.2, z: -1.05 },
        { idx: 2, x: 8.2, z: 1.05 },
        { idx: 3, x: 10.2, z: 1.05 }
      ],
      stations: [
        { id: "berry_box", type: "dispenser", gives: "raw_berry", x: -12.6, z: -1.4, label: "峡谷蓝莓箱" },
        { id: "chili_box", type: "dispenser", gives: "raw_chili", x: -12.6, z: 1.4, label: "赤岩辣椒箱" },
        { id: "water_well", type: "dispenser", gives: "ice_water", x: -10.0, z: -1.6, label: "绿洲冰井" },
        { id: "bell_l", type: "coop_bell", side: "left", x: -10.0, z: 1.8, label: "西台战钟" },
        { id: "lever_l", type: "lever", side: "left", x: -7.6, z: 1.4, label: "西合体杆" },
        { id: "wok_1", type: "wok", x: -1.5, z: 1.5, label: "中台指挥灶①" },
        { id: "wok_2", type: "wok", x: 1.5, z: -1.5, label: "中台指挥灶②" },
        { id: "lever_r", type: "lever", side: "right", x: 12.2, z: -2.0, label: "东合体杆" },
        { id: "bell_r", type: "coop_bell", side: "right", x: 12.2, z: 2.0, label: "东台圣钟" }
      ],
      waves: [
        {
          name: "第1波 · 赤岩前哨",
          hint: "三台距离较长！西台供料→中台爆炒→东台召宠，善用跨峡谷接力抛投提速！",
          bonusGold: 60,
          spawns: [
            { t: 1.0, lane: "top", kind: "grunt" },
            { t: 3.5, lane: "bot", kind: "grunt" },
            { t: 6.5, lane: "top", kind: "knight" },
            { t: 9.5, lane: "bot", kind: "grunt" },
            { t: 12.5, lane: "top", kind: "grunt" },
            { t: 15.5, lane: "bot", kind: "knight" }
          ]
        },
        {
          name: "第2波 · 峡谷纵火队",
          hint: "中台两口指挥灶距离绿洲冰井有一峡之隔，提前备好冰水桶以防着火！",
          bonusGold: 70,
          spawns: [
            { t: 1.0, lane: "top", kind: "arson" },
            { t: 3.5, lane: "bot", kind: "grunt" },
            { t: 6.5, lane: "bot", kind: "poacher" },
            { t: 9.5, lane: "top", kind: "knight" },
            { t: 12.5, lane: "bot", kind: "arson" },
            { t: 15.5, lane: "top", kind: "grunt" },
            { t: 18.5, lane: "bot", kind: "knight" }
          ]
        },
        {
          name: "第3波 · 飞艇侦察群",
          hint: "V字双路越靠近幼龙越密集，在中台与东台补足对空炮台！",
          bonusGold: 80,
          spawns: [
            { t: 1.0, lane: "top", kind: "balloon" },
            { t: 3.0, lane: "bot", kind: "balloon" },
            { t: 6.0, lane: "top", kind: "grunt" },
            { t: 8.5, lane: "bot", kind: "knight" },
            { t: 11.5, lane: "top", kind: "balloon" },
            { t: 14.0, lane: "bot", kind: "poacher" },
            { t: 17.0, lane: "top", kind: "knight" },
            { t: 20.0, lane: "bot", kind: "balloon" }
          ]
        },
        {
          name: "第4波 · Z字断桥冲锋",
          hint: "野猪会冲毁错位Z字桥！保持中台接力运转，绝不让防线断粮",
          bonusGold: 90,
          spawns: [
            { t: 1.0, lane: "top", kind: "boar" },
            { t: 3.5, lane: "bot", kind: "boar" },
            { t: 6.5, lane: "top", kind: "knight" },
            { t: 9.0, lane: "bot", kind: "arson" },
            { t: 12.0, lane: "top", kind: "balloon" },
            { t: 15.0, lane: "bot", kind: "boar" },
            { t: 18.0, lane: "top", kind: "arson" },
            { t: 21.0, lane: "bot", kind: "knight" }
          ]
        },
        {
          name: "第5波 · 皇家先遣团",
          hint: "全兵种混编逼近！善用5个路障位拖慢高危敌人脚步",
          bonusGold: 100,
          spawns: [
            { t: 1.0, lane: "top", kind: "poacher" },
            { t: 3.0, lane: "bot", kind: "knight" },
            { t: 5.8, lane: "top", kind: "balloon" },
            { t: 8.2, lane: "bot", kind: "poacher" },
            { t: 11.0, lane: "top", kind: "arson" },
            { t: 13.5, lane: "bot", kind: "boar" },
            { t: 16.5, lane: "top", kind: "knight" },
            { t: 19.0, lane: "bot", kind: "balloon" },
            { t: 22.0, lane: "top", kind: "boar" }
          ]
        },
        {
          name: "第6波 · 峡谷狂风起！",
          hint: "⚠️ 警告：峡谷狂风已苏醒！走位与跨桥移动受侧风影响，小心别掉进峡谷！",
          bonusGold: 115,
          spawns: [
            { t: 1.0, lane: "top", kind: "grunt" },
            { t: 2.8, lane: "bot", kind: "balloon" },
            { t: 5.5, lane: "top", kind: "boar" },
            { t: 8.0, lane: "bot", kind: "arson" },
            { t: 10.5, lane: "top", kind: "balloon" },
            { t: 13.2, lane: "bot", kind: "knight" },
            { t: 16.0, lane: "top", kind: "poacher" },
            { t: 18.8, lane: "bot", kind: "boar" },
            { t: 21.5, lane: "top", kind: "knight" },
            { t: 24.0, lane: "bot", kind: "balloon" }
          ]
        },
        {
          name: "第7波 · 狂风猎手",
          hint: "偷猎者趁狂风袭扰阵地！顺风冲刺、逆风稳步，用共鸣核心瞬间清场",
          bonusGold: 125,
          spawns: [
            { t: 1.0, lane: "top", kind: "poacher" },
            { t: 2.8, lane: "bot", kind: "poacher" },
            { t: 5.5, lane: "top", kind: "knight" },
            { t: 8.0, lane: "bot", kind: "balloon" },
            { t: 10.8, lane: "top", kind: "boar" },
            { t: 13.2, lane: "bot", kind: "arson" },
            { t: 16.0, lane: "top", kind: "balloon" },
            { t: 18.5, lane: "bot", kind: "poacher" },
            { t: 21.0, lane: "top", kind: "knight" },
            { t: 23.8, lane: "bot", kind: "boar" }
          ]
        },
        {
          name: "第8波 · 铁骑漫卷",
          hint: "重甲与野猪连续撞击双路！把主力炮台升级到 Lv.3 迎战终极冲锋",
          bonusGold: 140,
          spawns: [
            { t: 1.0, lane: "top", kind: "knight" },
            { t: 2.5, lane: "bot", kind: "boar" },
            { t: 5.0, lane: "top", kind: "boar" },
            { t: 7.5, lane: "bot", kind: "knight" },
            { t: 10.0, lane: "top", kind: "arson" },
            { t: 12.2, lane: "bot", kind: "balloon" },
            { t: 14.8, lane: "top", kind: "balloon" },
            { t: 17.0, lane: "bot", kind: "poacher" },
            { t: 19.5, lane: "top", kind: "knight" },
            { t: 22.0, lane: "bot", kind: "arson" },
            { t: 24.5, lane: "top", kind: "boar" }
          ]
        },
        {
          name: "第9波 · 圣殿仪仗军",
          hint: "最终决战前夜！双人合力攒满合体能量，修好两座Z字桥准备迎战圣骑士",
          bonusGold: 160,
          spawns: [
            { t: 1.0, lane: "top", kind: "boar" },
            { t: 2.4, lane: "bot", kind: "knight" },
            { t: 4.8, lane: "top", kind: "balloon" },
            { t: 6.8, lane: "bot", kind: "poacher" },
            { t: 9.2, lane: "top", kind: "arson" },
            { t: 11.4, lane: "bot", kind: "boar" },
            { t: 14.0, lane: "top", kind: "knight" },
            { t: 16.4, lane: "bot", kind: "balloon" },
            { t: 19.0, lane: "top", kind: "poacher" },
            { t: 21.4, lane: "bot", kind: "arson" },
            { t: 24.0, lane: "top", kind: "knight" },
            { t: 26.5, lane: "bot", kind: "boar" }
          ]
        },
        {
          name: "第10波 · 黄金屠龙圣骑士降临！",
          hint: "终极 BOSS 驾到！圣光护盾坚不可摧——必须双人分赴西东双台同步敲响【共鸣战钟】破盾，并拉响合体大招！",
          bonusGold: 320,
          spawns: [
            { t: 1.0, lane: "top", kind: "knight" },
            { t: 2.5, lane: "bot", kind: "knight" },
            { t: 5.0, lane: "top", kind: "boss_paladin" },
            { t: 8.5, lane: "bot", kind: "boar" },
            { t: 12.0, lane: "top", kind: "balloon" },
            { t: 15.5, lane: "bot", kind: "arson" },
            { t: 19.0, lane: "top", kind: "poacher" },
            { t: 22.5, lane: "bot", kind: "knight" },
            { t: 26.0, lane: "top", kind: "boar" },
            { t: 29.5, lane: "bot", kind: "balloon" },
            { t: 33.0, lane: "top", kind: "arson" },
            { t: 36.5, lane: "bot", kind: "poacher" }
          ]
        }
      ]
    }
  ];

  // ==========================================================================
  // HELPER: Resolve Stage by ID, Index, or Stage Object
  // ==========================================================================
  function resolveStage(stageId) {
    if (stageId && typeof stageId === "object" && Array.isArray(stageId.islands)) {
      return stageId;
    }
    const found = STAGES.find(
      s => s.id === stageId || String(s.id) === String(stageId) || s.shortName === stageId
    );
    if (found) return found;
    if (typeof stageId === "number" && STAGES[stageId]) return STAGES[stageId];
    return STAGES[0];
  }

  // ==========================================================================
  // DECORATIVE SCENERY BUILDERS (Placed Strictly Outside Playable Walk Zones!)
  // ==========================================================================
  function createToyPineTree(scale = 1.0) {
    const g = new THREE.Group();
    const trunkMat = R3D.makeToonMat(R3D.PALETTE.woodDark);
    const leafDark = R3D.makeToonMat(R3D.PALETTE.grassDark);
    const leafMid = R3D.makeToonMat(R3D.PALETTE.grassMid);
    const leafTop = R3D.makeToonMat(R3D.PALETTE.grassLight);

    R3D.addPart(g, new THREE.CylinderGeometry(0.16, 0.24, 0.75, 8), trunkMat, [0, 0.37, 0]);
    R3D.addPart(g, new THREE.ConeGeometry(0.88, 1.05, 8), leafDark, [0, 1.05, 0]);
    R3D.addPart(g, new THREE.ConeGeometry(0.68, 0.92, 8), leafMid, [0, 1.62, 0]);
    R3D.addPart(g, new THREE.ConeGeometry(0.44, 0.72, 8), leafTop, [0, 2.12, 0]);
    g.scale.setScalar(scale);
    return g;
  }

  function createShrub(scale = 1.0, hasFlowers = true) {
    const g = new THREE.Group();
    const bushMat = R3D.makeToonMat(R3D.PALETTE.grassMid);
    const bushHi = R3D.makeToonMat(R3D.PALETTE.grassLight);
    R3D.addPart(g, new THREE.SphereGeometry(0.42, 10, 8), bushMat, [0, 0.28, 0]);
    R3D.addPart(g, new THREE.SphereGeometry(0.32, 10, 8), bushHi, [-0.28, 0.22, 0.14]);
    R3D.addPart(g, new THREE.SphereGeometry(0.30, 10, 8), bushHi, [0.28, 0.24, -0.10]);
    if (hasFlowers) {
      const fMat1 = R3D.makeToonMat(R3D.PALETTE.gold);
      const fMat2 = R3D.makeToonMat(R3D.PALETTE.pinkSakura);
      R3D.addPart(g, new THREE.SphereGeometry(0.08, 7, 7), fMat1, [-0.22, 0.48, 0.22], [0, 0, 0], [1, 1, 1], false);
      R3D.addPart(g, new THREE.SphereGeometry(0.08, 7, 7), fMat2, [0.20, 0.52, 0.14], [0, 0, 0], [1, 1, 1], false);
      R3D.addPart(g, new THREE.SphereGeometry(0.07, 7, 7), fMat1, [0.05, 0.65, -0.05], [0, 0, 0], [1, 1, 1], false);
    }
    g.scale.setScalar(scale);
    return g;
  }

  function createIceCrystalCluster(scale = 1.0) {
    const g = new THREE.Group();
    const iceMat = R3D.makeToonMat(R3D.PALETTE.iceMid, {
      emissive: 0x4cc9f0,
      emissiveIntensity: 0.35,
      transparent: true,
      opacity: 0.9,
      flatShading: true
    });
    const tipMat = R3D.makeToonMat(R3D.PALETTE.iceLight, {
      emissive: 0x90e0ef,
      emissiveIntensity: 0.4,
      flatShading: true
    });
    R3D.addPart(g, new THREE.ConeGeometry(0.28, 1.35, 6), iceMat, [0, 0.65, 0], [0.05, 0.2, -0.08]);
    R3D.addPart(g, new THREE.ConeGeometry(0.20, 0.92, 6), tipMat, [-0.26, 0.42, 0.14], [0.22, 0.4, 0.34]);
    R3D.addPart(g, new THREE.ConeGeometry(0.18, 0.80, 6), iceMat, [0.24, 0.36, -0.10], [-0.18, 0.1, -0.32]);
    g.scale.setScalar(scale);
    return g;
  }

  function createCactus(scale = 1.0) {
    const g = new THREE.Group();
    const cMat = R3D.makeToonMat(0x4f9d5a);
    const flMat = R3D.makeToonMat(0xff6b8b);
    R3D.addPart(g, new THREE.CapsuleGeometry(0.20, 0.95, 6, 10), cMat, [0, 0.68, 0]);
    R3D.addPart(g, new THREE.CapsuleGeometry(0.13, 0.42, 5, 8), cMat, [-0.30, 0.72, 0], [0, 0, 0.45]);
    R3D.addPart(g, new THREE.CapsuleGeometry(0.13, 0.36, 5, 8), cMat, [0.28, 0.85, 0.04], [0, 0, -0.45]);
    R3D.addPart(g, new THREE.SphereGeometry(0.10, 8, 8), flMat, [0, 1.32, 0], [0, 0, 0], [1, 0.8, 1], false);
    g.scale.setScalar(scale);
    return g;
  }

  function createTavernLanternPost(scale = 1.0) {
    const g = new THREE.Group();
    const woodMat = R3D.makeToonMat(R3D.PALETTE.woodDark);
    const ironMat = R3D.makeToonMat(R3D.PALETTE.stoneDark);
    const glowMat = R3D.makeToonMat(R3D.PALETTE.lavaBright, {
      emissive: 0xff9f1c,
      emissiveIntensity: 0.75
    });
    R3D.addPart(g, new THREE.CylinderGeometry(0.08, 0.11, 1.65, 8), woodMat, [0, 0.82, 0]);
    R3D.addPart(g, new THREE.BoxGeometry(0.55, 0.09, 0.09), woodMat, [0.22, 1.58, 0]);
    R3D.addPart(g, new THREE.CylinderGeometry(0.14, 0.18, 0.30, 6), glowMat, [0.42, 1.32, 0], [0, 0, 0], [1, 1, 1], false);
    R3D.addPart(g, new THREE.ConeGeometry(0.22, 0.16, 6), ironMat, [0.42, 1.50, 0]);
    g.scale.setScalar(scale);
    return g;
  }

  function createRoyalBanner(animatedProps) {
    const g = new THREE.Group();
    const poleMat = R3D.makeToonMat(R3D.PALETTE.stoneLight);
    const goldMat = R3D.makeToonMat(R3D.PALETTE.gold, { emissive: 0xffb703, emissiveIntensity: 0.2 });
    const flagMat = R3D.makeToonMat(R3D.PALETTE.crimson, { side: THREE.DoubleSide });

    R3D.addPart(g, new THREE.CylinderGeometry(0.055, 0.07, 1.9, 8), poleMat, [0, 0.95, 0]);
    R3D.addPart(g, new THREE.SphereGeometry(0.11, 8, 8), goldMat, [0, 1.94, 0]);

    const flagPivot = new THREE.Group();
    flagPivot.position.set(0, 1.56, 0);
    const flagGeo = new THREE.PlaneGeometry(0.82, 0.46, 5, 1);
    flagGeo.translate(0.41, 0, 0);
    const flagMesh = new THREE.Mesh(flagGeo, flagMat);
    flagMesh.castShadow = true;
    flagPivot.add(flagMesh);
    // Gold stripe accent on banner
    R3D.addPart(flagPivot, new THREE.BoxGeometry(0.76, 0.08, 0.025), goldMat, [0.41, 0, 0], [0, 0, 0], [1, 1, 1], false);
    g.add(flagPivot);

    animatedProps.push({
      type: "banner",
      mesh: flagPivot,
      phase: Math.random() * Math.PI * 2
    });
    return g;
  }

  // ==========================================================================
  // DIORAMA CHASM + WATER / LAVA / CANYON BED
  // ==========================================================================
  function buildChasmAndSurface(root, stage, animatedProps) {
    const chasmType = stage.chasmType || "water";
    const bedY = -2.25;
    const surfY = -1.6;

    // Deep under-bed so edges never show sky void
    let bedColor = R3D.PALETTE.waterDeep;
    let surfColor = R3D.PALETTE.waterTop;
    let surfEmissive = 0x0e6e8a;
    let surfEmissiveInt = 0.16;
    let surfOpacity = 0.88;

    if (chasmType === "lava") {
      bedColor = 0x3a0f12;
      surfColor = R3D.PALETTE.lavaCore;
      surfEmissive = 0xff5a1f;
      surfEmissiveInt = 0.58;
      surfOpacity = 0.96;
    } else if (chasmType === "canyon") {
      bedColor = 0x5c2618;
      surfColor = 0xe89b66;
      surfEmissive = 0xc76238;
      surfEmissiveInt = 0.18;
      surfOpacity = 0.72;
    }

    const bedGeo = new THREE.PlaneGeometry(54, 34);
    bedGeo.rotateX(-Math.PI / 2);
    const bedMesh = new THREE.Mesh(bedGeo, R3D.makeToonMat(bedColor));
    bedMesh.position.y = bedY;
    bedMesh.receiveShadow = true;
    root.add(bedMesh);

    // Animated glistening textured surface plane (rich deep water / volcanic lava veins — ZERO blinding yellow!)
    const surfGeo = new THREE.PlaneGeometry(52, 34, 20, 14);
    surfGeo.rotateX(-Math.PI / 2);
    const surfTex = chasmType === "lava"
      ? R3D.makeSurfaceTexture("lava", 8, 5)
      : (chasmType === "water" ? R3D.makeSurfaceTexture("water", 10, 6) : null);
    const surfMat = R3D.makeToonMat(surfTex ? 0xffffff : surfColor, {
      map: surfTex,
      emissive: chasmType === "lava" ? 0xaa2800 : surfEmissive,
      emissiveIntensity: chasmType === "lava" ? 0.25 : Math.min(0.22, surfEmissiveInt),
      transparent: chasmType === "canyon",
      opacity: chasmType === "canyon" ? 0.72 : 1.0,
      unique: true
    });
    const waterMesh = new THREE.Mesh(surfGeo, surfMat);
    waterMesh.position.y = surfY;
    waterMesh.receiveShadow = true;
    waterMesh.userData.baseY = surfY;
    waterMesh.userData.chasmType = chasmType;
    waterMesh.userData.baseEmissiveIntensity = chasmType === "lava" ? 0.25 : Math.min(0.22, surfEmissiveInt);
    root.add(waterMesh);

    // Surface animated details (ripples / lava crust & bubbles / canyon mist puffs)
    if (chasmType === "water") {
      const foamMat = R3D.makeBasicMat(0xe0fbff, { transparent: true, opacity: 0.65 });
      const lilyMat = R3D.makeToonMat(0x52b788);
      for (let i = 0; i < 12; i++) {
        const z = -8.4 + i * 1.5;
        const x = (i % 2 === 0 ? -0.75 : 0.75) + (Math.sin(i * 2.1) * 0.45);
        const streak = R3D.addPart(
          root,
          new THREE.BoxGeometry(0.18, 0.03, 0.85),
          foamMat,
          [x, surfY + 0.03, z],
          [0, 0, 0],
          [1, 1, 1],
          false
        );
        animatedProps.push({
          type: "waterStreak",
          mesh: streak,
          baseZ: z,
          minZ: -9.0,
          maxZ: 9.0,
          speed: 0.7 + (i % 3) * 0.2,
          phase: i * 0.8
        });
      }
      // Cute floating lily pads in calm river spots
      [[-1.2, -4.4], [1.1, 4.1], [-1.0, 2.8], [1.2, -2.9]].forEach(([lx, lz], idx) => {
        const pad = R3D.addPart(
          root,
          new THREE.CylinderGeometry(0.36, 0.36, 0.04, 12, 1, false, 0.25, Math.PI * 1.85),
          lilyMat,
          [lx, surfY + 0.04, lz],
          [0, idx * 1.4, 0],
          [1, 1, 1],
          false
        );
        animatedProps.push({ type: "bob", mesh: pad, baseY: surfY + 0.04, amp: 0.04, speed: 2.1, phase: idx });
      });
    } else if (chasmType === "lava") {
      const brightMat = R3D.makeToonMat(R3D.PALETTE.lavaBright, {
        emissive: 0xffb703,
        emissiveIntensity: 0.85
      });
      const crustMat = R3D.makeToonMat(0x3a2433);
      for (let i = 0; i < 16; i++) {
        const x = -14.0 + i * 1.85;
        const z = Math.sin(i * 1.7) * 0.68;
        const isBubble = i % 2 === 0;
        const m = R3D.addPart(
          root,
          isBubble ? new THREE.SphereGeometry(0.20, 8, 8) : new THREE.BoxGeometry(0.75, 0.07, 0.42),
          isBubble ? brightMat : crustMat,
          [x, surfY + (isBubble ? 0.02 : 0.04), z],
          [0, i * 0.4, 0],
          [1, isBubble ? 0.65 : 1, 1],
          false
        );
        animatedProps.push({
          type: isBubble ? "lavaBubble" : "lavaDrift",
          mesh: m,
          baseX: x,
          baseY: surfY + 0.03,
          phase: i * 0.9
        });
      }
    } else {
      // Canyon golden mist puffs drifting through both ravines
      const mistMat = R3D.makeBasicMat(0xffe5b8, { transparent: true, opacity: 0.36, depthWrite: false });
      [-4.5, 4.5].forEach((gx, gIdx) => {
        for (let i = 0; i < 7; i++) {
          const z = -7.8 + i * 2.5;
          const puff = R3D.addPart(
            root,
            new THREE.SphereGeometry(0.65 + (i % 2) * 0.25, 10, 8),
            mistMat,
            [gx + (i % 2 === 0 ? -0.35 : 0.35), surfY + 0.12, z],
            [0, 0, 0],
            [1.3, 0.35, 1.5],
            false
          );
          animatedProps.push({
            type: "canyonMist",
            mesh: puff,
            baseZ: z,
            minZ: -9.2,
            maxZ: 9.2,
            speed: 0.55 + gIdx * 0.15,
            phase: i * 1.1 + gIdx
          });
        }
      });
    }

    return waterMesh;
  }

  // ==========================================================================
  // RAISED BEVELED 3D ISLANDS
  // ==========================================================================
  function buildIslands(root, stage, animatedProps) {
    const chasmType = stage.chasmType || "water";

    stage.islands.forEach((isl, idx) => {
      const w = isl.x2 - isl.x1;
      const d = isl.z2 - isl.z1;
      const cx = (isl.x1 + isl.x2) / 2;
      const cz = (isl.z1 + isl.z2) / 2;

      const islandGroup = new THREE.Group();
      islandGroup.position.set(cx, 0, cz);
      root.add(islandGroup);

      // Select biome palette per island
      let topColor = R3D.PALETTE.grassLight;
      let patchColor = R3D.PALETTE.grassMid;
      let trimColor = R3D.PALETTE.grassDark;
      let cliffTopColor = R3D.PALETTE.dirtEdge;
      let cliffDeepColor = R3D.PALETTE.woodDark;
      let cornerStoneColor = R3D.PALETTE.stoneLight;

      if (chasmType === "lava") {
        if (cz < 0) {
          // North Frost Island
          topColor = R3D.PALETTE.iceLight;
          patchColor = 0xbef2ff;
          trimColor = R3D.PALETTE.iceMid;
          cliffTopColor = R3D.PALETTE.stoneMid;
          cliffDeepColor = R3D.PALETTE.stoneDark;
          cornerStoneColor = R3D.PALETTE.iceMid;
        } else {
          // South Lava Tavern Island
          topColor = 0xd9a066;
          patchColor = 0xc5884f;
          trimColor = 0x8f562b;
          cliffTopColor = 0x4b384c;
          cliffDeepColor = 0x2d1f30;
          cornerStoneColor = 0x6c586d;
        }
      } else if (chasmType === "canyon") {
        topColor = R3D.PALETTE.canyonLight;
        patchColor = 0xd97a45;
        trimColor = R3D.PALETTE.canyonMid;
        cliffTopColor = R3D.PALETTE.canyonMid;
        cliffDeepColor = R3D.PALETTE.canyonDark;
        cornerStoneColor = 0xebd1b0;
      }

      // 1. Walkable Top Slab with Crisp Painted Nintendo Tile Texture (flush at y = 0, ZERO Z-fighting!)
      const topH = 0.24;
      const texKind = chasmType === "lava"
        ? (cz < 0 ? "ice" : "wood")
        : (chasmType === "canyon" ? "canyon" : "grass");
      const topTex = R3D.makeSurfaceTexture(texKind, Math.max(2, Math.round(w / 2.6)), Math.max(2, Math.round(d / 2.6)));
      R3D.addPart(
        islandGroup,
        new THREE.BoxGeometry(w, topH, d),
        R3D.makeToonMat(0xffffff, { map: topTex }),
        [0, -topH / 2, 0]
      );

      // 3. Beveled Lip / Rim Trim just under top surface
      R3D.addPart(
        islandGroup,
        new THREE.BoxGeometry(w + 0.16, 0.14, d + 0.16),
        R3D.makeToonMat(trimColor),
        [0, -topH - 0.05, 0]
      );

      // 4. Stepped Toybox Cliff Body down to y = -2.15
      R3D.addPart(
        islandGroup,
        new THREE.BoxGeometry(w - 0.16, 0.82, d - 0.16),
        R3D.makeToonMat(cliffTopColor),
        [0, -topH - 0.52, 0]
      );
      R3D.addPart(
        islandGroup,
        new THREE.BoxGeometry(w - 0.52, 1.05, d - 0.52),
        R3D.makeToonMat(cliffDeepColor),
        [0, -topH - 1.42, 0]
      );

      // 5. Cute Rounded Corner Cliff Stones (just outside walkable rim)
      const cornerMat = R3D.makeToonMat(cornerStoneColor);
      [
        [-w / 2 + 0.12, -d / 2 + 0.12],
        [w / 2 - 0.12, -d / 2 + 0.12],
        [-w / 2 + 0.12, d / 2 - 0.12],
        [w / 2 - 0.12, d / 2 - 0.12]
      ].forEach(([ox, oz]) => {
        R3D.addPart(
          islandGroup,
          new THREE.CylinderGeometry(0.28, 0.34, 0.26, 8),
          cornerMat,
          [ox, -0.08, oz],
          [0, 0, 0],
          [1, 1, 1],
          false
        );
      });

      // Stage 2 Biome Specials: Ice Skating Gloss + Lava Cracks on South Cliff
      if (chasmType === "lava") {
        if (cz < 0 && stage.iceZone) {
          const iz = stage.iceZone;
          const iw = iz.x2 - iz.x1;
          const id = iz.z2 - iz.z1;
          const icx = (iz.x1 + iz.x2) / 2 - cx;
          const icz = (iz.z1 + iz.z2) / 2 - cz;
          const iceSheetMat = R3D.makeToonMat(0x48cae4, {
            emissive: 0x0096c7,
            emissiveIntensity: 0.14,
            transparent: true,
            opacity: 0.22,
            depthWrite: false,
            polygonOffset: true
          });
          R3D.addPart(
            islandGroup,
            new THREE.PlaneGeometry(iw, id),
            iceSheetMat,
            [icx, 0.025, icz],
            [-Math.PI / 2, 0, 0],
            [1, 1, 1],
            false
          );
          // Corner glowing ice crystals tucked on cliff ledge
          [
            [-w / 2 - 0.22, -d / 2 + 0.2],
            [w / 2 + 0.22, -d / 2 + 0.2],
            [-w / 2 - 0.22, d / 2 - 0.2],
            [w / 2 + 0.22, d / 2 - 0.2]
          ].forEach(([px, pz], ci) => {
            const c = createIceCrystalCluster(0.75 + (ci % 2) * 0.18);
            c.position.set(px, -0.35, pz);
            islandGroup.add(c);
          });
        } else if (cz > 0) {
          // Glowing magma veins along South Lava Tavern cliff face
          const veinMat = R3D.makeToonMat(R3D.PALETTE.lavaBright, {
            emissive: 0xff6b00,
            emissiveIntensity: 0.85
          });
          for (let vx = -w / 2 + 2.0; vx <= w / 2 - 2.0; vx += 3.8) {
            R3D.addPart(
              islandGroup,
              new THREE.BoxGeometry(1.15, 0.14, 0.08),
              veinMat,
              [vx, -0.78, -d / 2 + 0.06],
              [0, 0, 0.14],
              [1, 1, 1],
              false
            );
            R3D.addPart(
              islandGroup,
              new THREE.BoxGeometry(1.05, 0.14, 0.08),
              veinMat,
              [vx + 0.8, -0.82, d / 2 - 0.06],
              [0, 0, -0.14],
              [1, 1, 1],
              false
            );
          }
          // Warm tavern lantern posts on outer corners
          [[-w / 2 - 0.28, d / 2 - 0.3], [w / 2 + 0.28, d / 2 - 0.3]].forEach(([lx, lz]) => {
            const lamp = createTavernLanternPost(0.88);
            lamp.position.set(lx, -0.25, lz);
            if (lx > 0) lamp.rotation.y = Math.PI;
            islandGroup.add(lamp);
          });
        }
      }

      // Stage 3 Center Command Mesa: Mini Battlements & Fluttering Royal Red Banners!
      if (chasmType === "canyon" && idx === 1) {
        const wallMat = R3D.makeToonMat(0xd6c7b2);
        const capMat = R3D.makeToonMat(R3D.PALETTE.canyonDark);
        // Place cute battlements on North & South outer flanks (avoiding t5/t6 pads at x=0)
        [-2.2, 2.2].forEach(bx => {
          [-d / 2 + 0.16, d / 2 - 0.16].forEach(bz => {
            R3D.addPart(islandGroup, new THREE.BoxGeometry(1.1, 0.42, 0.28), wallMat, [bx, 0.21, bz]);
            R3D.addPart(islandGroup, new THREE.BoxGeometry(0.32, 0.22, 0.30), capMat, [bx - 0.34, 0.52, bz]);
            R3D.addPart(islandGroup, new THREE.BoxGeometry(0.32, 0.22, 0.30), capMat, [bx + 0.34, 0.52, bz]);
          });
        });
        // Royal red banners at the 4 corners of the Center Command Mesa
        [
          [-w / 2 + 0.25, -d / 2 + 0.25],
          [w / 2 - 0.25, -d / 2 + 0.25],
          [-w / 2 + 0.25, d / 2 - 0.25],
          [w / 2 - 0.25, d / 2 - 0.25]
        ].forEach(([fx, fz]) => {
          const banner = createRoyalBanner(animatedProps);
          banner.position.set(fx, 0.0, fz);
          islandGroup.add(banner);
        });
      }
    });

    // Outer Toybox Border Props (Strictly outside islands & roads: Z <= -8.7 or Z >= 8.7 or far corners)
    const propGroup = new THREE.Group();
    root.add(propGroup);

    if (chasmType === "water") {
      // Cute scenic emerald islets along far north & south diorama border
      const edgeSpots = [
        [-15.2, -8.9, "tree"], [-11.0, -9.1, "shrub"], [-5.2, -9.0, "tree"],
        [5.0, -9.0, "tree"], [11.2, -9.1, "shrub"], [15.4, -8.7, "tree"],
        [-15.2, 8.9, "tree"], [-10.8, 9.1, "shrub"], [-4.8, 9.0, "tree"],
        [5.2, 9.0, "tree"], [11.0, 9.1, "shrub"], [15.4, 8.7, "tree"]
      ];
      edgeSpots.forEach(([px, pz, kind], i) => {
        R3D.addPart(
          propGroup,
          new THREE.CylinderGeometry(0.95, 1.15, 1.55, 10),
          R3D.makeToonMat(R3D.PALETTE.grassMid),
          [px, -0.82, pz]
        );
        const obj = kind === "tree"
          ? createToyPineTree(0.85 + (i % 3) * 0.12)
          : createShrub(0.95, true);
        obj.position.set(px, -0.05, pz);
        propGroup.add(obj);
      });
    } else if (chasmType === "lava") {
      // North frost spires & South basalt torches outside road edges
      [-14.8, -8.2, -1.4, 5.4, 12.2, 15.6].forEach((px, i) => {
        R3D.addPart(
          propGroup,
          new THREE.CylinderGeometry(0.9, 1.1, 1.5, 8),
          R3D.makeToonMat(R3D.PALETTE.iceMid),
          [px, -0.84, -9.1]
        );
        const crys = createIceCrystalCluster(0.85 + (i % 2) * 0.25);
        crys.position.set(px, -0.1, -9.1);
        propGroup.add(crys);

        R3D.addPart(
          propGroup,
          new THREE.CylinderGeometry(0.9, 1.1, 1.5, 8),
          R3D.makeToonMat(0x3a2a3f),
          [px, -0.84, 9.1]
        );
        const lamp = createTavernLanternPost(0.85);
        lamp.position.set(px, -0.1, 9.1);
        propGroup.add(lamp);
      });
    } else {
      // Canyon outer mesa rocks & cute desert cacti
      [-15.0, -9.2, -2.5, 4.2, 10.8, 15.6].forEach((px, i) => {
        [-9.1, 9.1].forEach((pz, sideIdx) => {
          R3D.addPart(
            propGroup,
            new THREE.CylinderGeometry(1.0, 1.25, 1.5, 7),
            R3D.makeToonMat(R3D.PALETTE.canyonMid),
            [px, -0.84, pz]
          );
          if ((i + sideIdx) % 2 === 0) {
            const cac = createCactus(0.85 + (i % 2) * 0.2);
            cac.position.set(px, -0.1, pz);
            propGroup.add(cac);
          } else {
            R3D.addPart(
              propGroup,
              new THREE.DodecahedronGeometry(0.55, 0),
              R3D.makeToonMat(R3D.PALETTE.canyonLight),
              [px, 0.2, pz],
              [0.3, i * 0.7, 0.2]
            );
          }
        });
      });
    }
  }

  // ==========================================================================
  // CARVED COBBLESTONE / SAND ROADS FOLLOWING pathTop & pathBot
  // ==========================================================================
  function buildRoads(root, stage) {
    const chasmType = stage.chasmType || "water";
    const roadWidth = 1.95;
    const roadThickness = 0.26;
    const roadColor = chasmType === "canyon" ? 0xeec995 : (chasmType === "lava" ? 0x8b8698 : R3D.PALETTE.dirtRoad);
    const curbColor = chasmType === "canyon" ? R3D.PALETTE.canyonDark : (chasmType === "lava" ? 0x565264 : R3D.PALETTE.dirtEdge);
    const stoneColor = chasmType === "canyon" ? 0xdba96b : (chasmType === "lava" ? 0xb4b8c8 : 0xf4d8ae);
    const pillarColor = chasmType === "canyon" ? R3D.PALETTE.canyonDark : R3D.PALETTE.stoneDark;

    const roadMat = R3D.makeToonMat(roadColor);
    const curbMat = R3D.makeToonMat(curbColor);
    const pebbleMat = R3D.makeToonMat(stoneColor);
    const pillarMat = R3D.makeToonMat(pillarColor);

    const roadGroup = new THREE.Group();
    root.add(roadGroup);

    [stage.pathTop, stage.pathBot].forEach(path => {
      for (let i = 0; i < path.length - 1; i++) {
        const a = path[i];
        const b = path[i + 1];
        const dx = b.x - a.x;
        const dz = b.z - a.z;
        const len = Math.hypot(dx, dz);
        if (len < 0.05) continue;

        const mx = (a.x + b.x) / 2;
        const mz = (a.z + b.z) / 2;
        const angle = -Math.atan2(dz, dx);

        const segGroup = new THREE.Group();
        segGroup.position.set(mx, 0, mz);
        segGroup.rotation.y = angle;
        roadGroup.add(segGroup);

        // Main road deck with Crisp Painted Cobblestone Texture (ZERO Z-fighting!)
        const roadTexKind = stage.chasmType === "lava" ? "road_stone" : "road_dirt";
        const segRoadMat = R3D.makeToonMat(0xffffff, { map: R3D.makeSurfaceTexture(roadTexKind, Math.max(1, Math.round(len / 2.2)), 1) });
        R3D.addPart(
          segGroup,
          new THREE.BoxGeometry(len, roadThickness, roadWidth),
          segRoadMat,
          [0, -0.15, 0]
        );
        // Cute side curbs
        R3D.addPart(
          segGroup,
          new THREE.BoxGeometry(len, 0.14, 0.16),
          curbMat,
          [0, -0.02, -roadWidth / 2 - 0.05],
          [0, 0, 0],
          [1, 1, 1],
          false
        );
        R3D.addPart(
          segGroup,
          new THREE.BoxGeometry(len, 0.14, 0.16),
          curbMat,
          [0, -0.02, roadWidth / 2 + 0.05],
          [0, 0, 0],
          [1, 1, 1],
          false
        );

        // Support viaduct piers down into chasm bed
        const piers = Math.max(1, Math.floor(len / 4.2));
        for (let p = 0; p < piers; p++) {
          const px = -len / 2 + ((p + 0.5) / piers) * len;
          R3D.addPart(
            segGroup,
            new THREE.CylinderGeometry(0.28, 0.36, 1.85, 8),
            pillarMat,
            [px, -1.2, 0],
            [0, 0, 0],
            [1, 1, 1],
            false
          );
        }
      }

      // Smooth rounded corner disks slightly recessed (0.012m below segment top to eliminate Z-fighting!)
      const cornerMat = R3D.makeToonMat(stage.chasmType === "lava" ? 0x626780 : 0xc9955d);
      path.forEach(pt => {
        R3D.addPart(
          roadGroup,
          new THREE.CylinderGeometry(roadWidth / 2 + 0.06, roadWidth / 2 + 0.1, roadThickness - 0.02, 14),
          cornerMat,
          [pt.x, -0.165, pt.z],
          [0, 0, 0],
          [1, 1, 1],
          false
        );
      });
    });

    // Enemy Spawn Archway Gate on far West (-16.2) for both lanes
    [stage.pathTop[0], stage.pathBot[0]].forEach(startPt => {
      const gate = new THREE.Group();
      gate.position.set(-15.9, 0, startPt.z);
      const postMat = R3D.makeToonMat(R3D.PALETTE.stoneDark);
      const bannerMat = R3D.makeToonMat(R3D.PALETTE.crimson);
      R3D.addPart(gate, new THREE.BoxGeometry(0.36, 1.6, 0.36), postMat, [0, 0.72, -1.05]);
      R3D.addPart(gate, new THREE.BoxGeometry(0.36, 1.6, 0.36), postMat, [0, 0.72, 1.05]);
      R3D.addPart(gate, new THREE.BoxGeometry(0.42, 0.32, 2.55), bannerMat, [0, 1.56, 0]);
      roadGroup.add(gate);
    });
  }

  // ==========================================================================
  // TURRET PADS & ROAD-BLOCK PADS
  // ==========================================================================
  function buildPads(root, stage, animatedProps) {
    const stoneBaseMat = R3D.makeToonMat(R3D.PALETTE.stoneLight);
    const stoneRimMat = R3D.makeToonMat(R3D.PALETTE.stoneMid);

    // 1. Turret Pads (Octagonal toybox pedestals + glowing gold-cyan ring)
    (stage.turretPads || []).forEach((pad, idx) => {
      const g = new THREE.Group();
      g.position.set(pad.x, 0, pad.z);
      R3D.addPart(g, new THREE.CylinderGeometry(0.76, 0.84, 0.08, 8), stoneRimMat, [0, 0.04, 0], [0, Math.PI / 8, 0], [1, 1, 1], false);
      R3D.addPart(g, new THREE.CylinderGeometry(0.62, 0.66, 0.11, 8), stoneBaseMat, [0, 0.06, 0], [0, Math.PI / 8, 0], [1, 1, 1], false);

      const ring = R3D.makeRing(0.56, 0.70, 0xffd166, 0.88);
      ring.position.y = 0.135;
      g.add(ring);

      const centerDot = R3D.makeRing(0.02, 0.16, 0x4cc9f0, 0.85);
      centerDot.position.y = 0.155;
      g.add(centerDot);

      animatedProps.push({
        type: "padPulse",
        mesh: ring,
        baseOpacity: 0.78,
        phase: idx * 0.65
      });
      root.add(g);
    });

    // 2. Road-Block Pads (Green dashed tactical outline on roads)
    const dashMat = R3D.makeBasicMat(0x52e58c, { transparent: true, opacity: 0.85, depthWrite: false });
    const innerMat = R3D.makeBasicMat(0x2ec4b6, { transparent: true, opacity: 0.22, depthWrite: false });

    (stage.roadPads || []).forEach((pad, idx) => {
      const g = new THREE.Group();
      g.position.set(pad.x, 0.025, pad.z);

      // Soft translucent green square interior (cleanly above road top y=-0.04!)
      const fillGeo = new THREE.PlaneGeometry(1.36, 1.36);
      fillGeo.rotateX(-Math.PI / 2);
      const fill = new THREE.Mesh(fillGeo, innerMat);
      g.add(fill);

      // 8 dashed border segments around perimeter
      const half = 0.72;
      [-0.32, 0.32].forEach(offset => {
        R3D.addPart(g, new THREE.BoxGeometry(0.42, 0.025, 0.09), dashMat, [offset, 0.025, -half], [0, 0, 0], [1, 1, 1], false);
        R3D.addPart(g, new THREE.BoxGeometry(0.42, 0.025, 0.09), dashMat, [offset, 0.025, half], [0, 0, 0], [1, 1, 1], false);
        R3D.addPart(g, new THREE.BoxGeometry(0.09, 0.025, 0.42), dashMat, [-half, 0.025, offset], [0, 0, 0], [1, 1, 1], false);
        R3D.addPart(g, new THREE.BoxGeometry(0.09, 0.025, 0.42), dashMat, [half, 0.025, offset], [0, 0, 0], [1, 1, 1], false);
      });

      const ring = R3D.makeRing(0.20, 0.30, 0x80ed99, 0.82);
      ring.position.y = 0.045;
      g.add(ring);
      animatedProps.push({
        type: "padPulse",
        mesh: ring,
        baseOpacity: 0.72,
        phase: idx * 0.9 + 1.2
      });

      root.add(g);
    });
  }

  // ==========================================================================
  // DYNAMIC 3D PLANK BRIDGES (intactGroup + brokenGroup)
  // ==========================================================================
  function buildBridges(root, stage) {
    const bridgeMeshes = {};
    const beamMat = R3D.makeToonMat(R3D.PALETTE.woodDark);
    const plankMatA = R3D.makeToonMat(R3D.PALETTE.woodLight);
    const plankMatB = R3D.makeToonMat(0xc98b49);
    const postMat = R3D.makeToonMat(0x704120);
    const ropeMat = R3D.makeToonMat(0xe9d8a6);
    const ironMat = R3D.makeToonMat(R3D.PALETTE.stoneDark);
    const warnMat = R3D.makeToonMat(R3D.PALETTE.crimson, { emissive: 0xe63946, emissiveIntensity: 0.35 });

    (stage.bridges || []).forEach(b => {
      const cx = (b.x1 + b.x2) / 2;
      const cz = (b.z1 + b.z2) / 2;
      const isV = b.orientation === "v";
      const spanLen = isV ? (b.z2 - b.z1) : (b.x2 - b.x1);
      const width = isV ? (b.x2 - b.x1) : (b.z2 - b.z1);

      const group = new THREE.Group();
      group.position.set(cx, 0, cz);
      if (isV) group.rotation.y = Math.PI / 2;
      root.add(group);

      // --- INTACT BRIDGE GROUP ---
      const intactGroup = new THREE.Group();
      group.add(intactGroup);

      // Twin heavy under-beams
      R3D.addPart(intactGroup, new THREE.BoxGeometry(spanLen, 0.18, 0.22), beamMat, [0, -0.14, -width * 0.34]);
      R3D.addPart(intactGroup, new THREE.BoxGeometry(spanLen, 0.18, 0.22), beamMat, [0, -0.14, width * 0.34]);

      // Individual beveled wooden planks across span
      const plankStep = 0.44;
      const count = Math.max(4, Math.floor((spanLen - 0.12) / plankStep));
      for (let i = 0; i < count; i++) {
        const px = -spanLen / 2 + ((i + 0.5) / count) * spanLen;
        const pMat = i % 2 === 0 ? plankMatA : plankMatB;
        // Individual beveled wooden planks sitting cleanly ON TOP of island edges (ZERO Z-fighting!)
        R3D.addPart(
          intactGroup,
          new THREE.BoxGeometry(plankStep * 0.86, 0.11, width - 0.08),
          pMat,
          [px, 0.065, 0]
        );
        // Cute bolt heads on both ends of plank
        R3D.addPart(intactGroup, new THREE.BoxGeometry(0.07, 0.04, 0.07), ironMat, [px, 0.13, -width * 0.38], [0, 0, 0], [1, 1, 1], false);
        R3D.addPart(intactGroup, new THREE.BoxGeometry(0.07, 0.04, 0.07), ironMat, [px, 0.13, width * 0.38], [0, 0, 0], [1, 1, 1], false);
      }

      // Cute side posts & rope railings
      const postCount = Math.max(3, Math.round(spanLen / 1.4) + 1);
      [-width / 2 + 0.06, width / 2 - 0.06].forEach(rz => {
        for (let p = 0; p < postCount; p++) {
          const px = -spanLen / 2 + 0.18 + (p / (postCount - 1)) * (spanLen - 0.36);
          R3D.addPart(intactGroup, new THREE.BoxGeometry(0.14, 0.56, 0.14), postMat, [px, 0.24, rz]);
          R3D.addPart(intactGroup, new THREE.BoxGeometry(0.18, 0.07, 0.18), plankMatA, [px, 0.54, rz]);
        }
        R3D.addPart(intactGroup, new THREE.CylinderGeometry(0.04, 0.04, spanLen - 0.3, 6), ropeMat, [0, 0.42, rz], [0, 0, Math.PI / 2]);
      });

      // --- BROKEN BRIDGE GROUP ---
      const brokenGroup = new THREE.Group();
      brokenGroup.visible = false;
      group.add(brokenGroup);

      // Splintered stubs clinging to both ends
      [-1, 1].forEach(dir => {
        const endX = dir * (spanLen / 2 - 0.36);
        R3D.addPart(brokenGroup, new THREE.BoxGeometry(0.75, 0.12, width * 0.42), plankMatA, [endX, -0.05, -width * 0.24], [0.06, 0.15 * dir, -0.22 * dir]);
        R3D.addPart(brokenGroup, new THREE.BoxGeometry(0.68, 0.12, width * 0.38), plankMatB, [endX - dir * 0.08, -0.10, width * 0.24], [-0.08, -0.18 * dir, -0.28 * dir]);
        // Tilted snapped railing posts
        R3D.addPart(brokenGroup, new THREE.BoxGeometry(0.14, 0.48, 0.14), postMat, [dir * (spanLen / 2 - 0.18), 0.18, -width / 2 + 0.06], [0, 0, -0.35 * dir]);
        R3D.addPart(brokenGroup, new THREE.BoxGeometry(0.14, 0.48, 0.14), postMat, [dir * (spanLen / 2 - 0.18), 0.18, width / 2 - 0.06], [0, 0, -0.25 * dir]);
      });

      // Floating red "X" warning icon in the center of the gap
      const warnGroup = new THREE.Group();
      warnGroup.position.set(0, 0.18, 0);
      R3D.addPart(warnGroup, new THREE.BoxGeometry(0.85, 0.10, 0.16), warnMat, [0, 0, 0], [0, Math.PI / 4, 0], [1, 1, 1], false);
      R3D.addPart(warnGroup, new THREE.BoxGeometry(0.85, 0.10, 0.16), warnMat, [0, 0, 0], [0, -Math.PI / 4, 0], [1, 1, 1], false);
      brokenGroup.add(warnGroup);

      const tag = R3D.makeBillboardTag("🔧 断桥! 按交互抢修", "#ffe5ec", "#b5173c", "#241634");
      tag.position.set(0, 1.35, 0);
      tag.scale.set(2.8, 0.66, 1);
      brokenGroup.add(tag);

      bridgeMeshes[b.id] = {
        id: b.id,
        group,
        intactGroup,
        brokenGroup,
        warnGroup,
        tag,
        bridgeData: b
      };
    });

    return bridgeMeshes;
  }

  // ==========================================================================
  // RICH 3D STATION MODELS
  // ==========================================================================
  function buildCrateDispenser(st) {
    const g = new THREE.Group();
    g.position.set(st.x, 0, st.z);

    const woodLight = R3D.makeToonMat(R3D.PALETTE.woodLight);
    const woodDark = R3D.makeToonMat(R3D.PALETTE.woodDark);
    const trimMat = R3D.makeToonMat(st.gives === "raw_berry" ? 0x7b4ce2 : 0xe63946);

    // Base crate box + raised rim slats
    R3D.addPart(g, new THREE.BoxGeometry(1.18, 0.72, 1.18), woodLight, [0, 0.36, 0]);
    // 4 vertical corner posts
    [-0.55, 0.55].forEach(ox => {
      [-0.55, 0.55].forEach(oz => {
        R3D.addPart(g, new THREE.BoxGeometry(0.16, 0.84, 0.16), woodDark, [ox, 0.42, oz]);
      });
    });
    // Colored badge band around crate
    R3D.addPart(g, new THREE.BoxGeometry(1.24, 0.16, 1.24), trimMat, [0, 0.64, 0]);

    // Pile of 3D fruit items nestled on top of the crate!
    const offsets = [
      [-0.24, 0.68, -0.18, 0.3],
      [0.24, 0.68, -0.16, -0.4],
      [0.0, 0.74, 0.18, 0.8],
      [-0.18, 0.82, 0.04, 1.4],
      [0.20, 0.80, 0.12, -1.1]
    ];
    offsets.forEach(([ox, oy, oz, ry]) => {
      const item = R3D.createItemMesh(st.gives);
      item.position.set(ox, oy, oz);
      item.rotation.y = ry;
      item.scale.setScalar(0.88);
      g.add(item);
    });

    const bgHex = st.gives === "raw_berry" ? "#f3e8ff" : "#ffe8e6";
    const fgHex = st.gives === "raw_berry" ? "#5a189a" : "#b5171e";
    const tag = R3D.makeBillboardTag(st.label || (st.gives === "raw_berry" ? "蓝莓箱" : "辣椒箱"), bgHex, fgHex);
    tag.position.set(0, 1.82, 0);
    g.add(tag);

    return g;
  }

  function buildWaterWell(st, animatedProps) {
    const g = new THREE.Group();
    g.position.set(st.x, 0, st.z);

    const stoneMat = R3D.makeToonMat(R3D.PALETTE.stoneLight);
    const stoneDark = R3D.makeToonMat(R3D.PALETTE.stoneMid);
    const woodMat = R3D.makeToonMat(R3D.PALETTE.woodDark);
    const roofMat = R3D.makeToonMat(0x2a9d8f);
    const waterMat = R3D.makeToonMat(0x48cae4, { emissive: 0x48cae4, emissiveIntensity: 0.32 });
    const iceMat = R3D.makeToonMat(R3D.PALETTE.iceLight);

    // Circular cobblestone base
    R3D.addPart(g, new THREE.CylinderGeometry(0.68, 0.76, 0.68, 12), stoneMat, [0, 0.34, 0]);
    R3D.addPart(g, new THREE.TorusGeometry(0.66, 0.10, 8, 16), stoneDark, [0, 0.68, 0], [Math.PI / 2, 0, 0]);
    // Shimmering ice water surface + floating ice cubes
    R3D.addPart(g, new THREE.CylinderGeometry(0.58, 0.58, 0.06, 12), waterMat, [0, 0.62, 0], [0, 0, 0], [1, 1, 1], false);
    R3D.addPart(g, new THREE.BoxGeometry(0.18, 0.14, 0.18), iceMat, [-0.16, 0.68, 0.12], [0.2, 0.6, 0.1], [1, 1, 1], false);
    R3D.addPart(g, new THREE.BoxGeometry(0.14, 0.12, 0.14), iceMat, [0.20, 0.68, -0.10], [-0.2, 0.3, 0.2], [1, 1, 1], false);

    // Twin roof posts + crossbeam + pitched roof
    R3D.addPart(g, new THREE.CylinderGeometry(0.07, 0.08, 1.38, 8), woodMat, [-0.60, 1.25, 0]);
    R3D.addPart(g, new THREE.CylinderGeometry(0.07, 0.08, 1.38, 8), woodMat, [0.60, 1.25, 0]);
    R3D.addPart(g, new THREE.CylinderGeometry(0.055, 0.055, 1.30, 8), woodMat, [0, 1.48, 0], [0, 0, Math.PI / 2]);

    // Pitched roof slopes
    R3D.addPart(g, new THREE.BoxGeometry(1.56, 0.12, 0.74), roofMat, [0, 2.02, -0.28], [0.48, 0, 0]);
    R3D.addPart(g, new THREE.BoxGeometry(1.56, 0.12, 0.74), roofMat, [0, 2.02, 0.28], [-0.48, 0, 0]);

    // Hanging mini ice bucket
    const bucket = R3D.createItemMesh("ice_water");
    bucket.position.set(0, 0.92, 0);
    bucket.scale.setScalar(0.75);
    g.add(bucket);
    animatedProps.push({ type: "bob", mesh: bucket, baseY: 0.92, amp: 0.06, speed: 2.2, phase: 0.4 });

    const tag = R3D.makeBillboardTag(st.label || "冰水井", "#e0fbfc", "#0077b6");
    tag.position.set(0, 2.65, 0);
    g.add(tag);

    return g;
  }

  function buildWokStation(st) {
    const g = new THREE.Group();
    g.position.set(st.x, 0, st.z);

    const brickMat = R3D.makeToonMat(0xc8553d);
    const counterMat = R3D.makeToonMat(R3D.PALETTE.stoneLight);
    const ironMat = R3D.makeToonMat(0x2b2d42);
    const woodMat = R3D.makeToonMat(R3D.PALETTE.woodLight);

    // Brick hearth stove body + stone counter top
    R3D.addPart(g, new THREE.BoxGeometry(1.26, 0.76, 1.18), brickMat, [0, 0.38, 0]);
    R3D.addPart(g, new THREE.BoxGeometry(1.36, 0.12, 1.28), counterMat, [0, 0.80, 0]);
    // Dark hearth firebox recess on front
    R3D.addPart(g, new THREE.BoxGeometry(0.66, 0.38, 0.10), ironMat, [0, 0.34, 0.56], [0, 0, 0], [1, 1, 1], false);

    // Cast-iron Wok bowl + cute twin handles
    const wokGeo = new THREE.SphereGeometry(0.56, 16, 10, 0, Math.PI * 2, Math.PI * 0.48, Math.PI * 0.52);
    const wokMesh = new THREE.Mesh(wokGeo, R3D.makeToonMat(0x2b2d42, { side: THREE.DoubleSide }));
    wokMesh.position.set(0, 1.16, 0);
    wokMesh.castShadow = true;
    wokMesh.receiveShadow = true;
    g.add(wokMesh);
    R3D.addPart(g, new THREE.CylinderGeometry(0.055, 0.055, 0.36, 8), woodMat, [-0.66, 1.16, 0], [0, 0, Math.PI / 2 - 0.25]);
    R3D.addPart(g, new THREE.CylinderGeometry(0.055, 0.055, 0.36, 8), woodMat, [0.66, 1.16, 0], [0, 0, Math.PI / 2 + 0.25]);

    // Burner Flame Mesh (under wok & inside firebox)
    const flameMesh = new THREE.Group();
    const flameOuterMat = R3D.makeToonMat(0xff6b00, { emissive: 0xff5400, emissiveIntensity: 0.85, unique: true });
    const flameInnerMat = R3D.makeToonMat(0xffd166, { emissive: 0xffbe0b, emissiveIntensity: 0.95, unique: true });
    R3D.addPart(flameMesh, new THREE.ConeGeometry(0.28, 0.40, 7), flameOuterMat, [0, 0.90, 0], [0, 0, 0], [1, 1, 1], false);
    R3D.addPart(flameMesh, new THREE.ConeGeometry(0.16, 0.28, 6), flameInnerMat, [0, 0.90, 0], [0, 0, 0], [1, 1, 1], false);
    R3D.addPart(flameMesh, new THREE.SphereGeometry(0.18, 8, 8), flameInnerMat, [0, 0.32, 0.58], [0, 0, 0], [1.2, 0.8, 0.5], false);
    g.add(flameMesh);

    // Content Anchor inside the wok bowl
    const contentAnchor = new THREE.Group();
    contentAnchor.position.set(0, 0.86, 0);
    g.add(contentAnchor);

    // Progress Ring around wok base
    const progressRing = R3D.makeRing(0.76, 0.94, 0xffd166, 0.9);
    progressRing.position.y = 0.08;
    progressRing.visible = false;
    g.add(progressRing);

    // Fire Hazard Mesh (big cartoon flames when wok catches fire!)
    const fireMesh = new THREE.Group();
    fireMesh.position.set(0, 1.05, 0);
    const bigFireMat = R3D.makeToonMat(0xff3b1f, { emissive: 0xff2a00, emissiveIntensity: 0.9 });
    const hotCoreMat = R3D.makeToonMat(0xffe066, { emissive: 0xffcc00, emissiveIntensity: 0.95 });
    R3D.addPart(fireMesh, new THREE.ConeGeometry(0.48, 1.15, 7), bigFireMat, [0, 0.45, 0], [0, 0, 0], [1, 1, 1], false);
    R3D.addPart(fireMesh, new THREE.ConeGeometry(0.32, 0.85, 7), hotCoreMat, [0.16, 0.35, 0.14], [0.12, 0, -0.18], [1, 1, 1], false);
    R3D.addPart(fireMesh, new THREE.ConeGeometry(0.30, 0.78, 7), bigFireMat, [-0.18, 0.32, -0.10], [-0.1, 0, 0.22], [1, 1, 1], false);
    fireMesh.visible = false;
    g.add(fireMesh);

    // Ice Freeze Hazard Mesh (frost block encasing wok!)
    const iceMesh = new THREE.Group();
    const frostMat = R3D.makeToonMat(0x90e0ef, {
      emissive: 0x48cae4,
      emissiveIntensity: 0.45,
      transparent: true,
      opacity: 0.72,
      flatShading: true
    });
    R3D.addPart(iceMesh, new THREE.BoxGeometry(1.48, 1.38, 1.40), frostMat, [0, 0.72, 0], [0, 0.08, 0], [1, 1, 1], false);
    R3D.addPart(iceMesh, new THREE.ConeGeometry(0.30, 0.65, 5), frostMat, [0.48, 1.55, 0.32], [0.2, 0.4, -0.2], [1, 1, 1], false);
    R3D.addPart(iceMesh, new THREE.ConeGeometry(0.24, 0.55, 5), frostMat, [-0.45, 1.48, -0.28], [-0.2, 0.2, 0.2], [1, 1, 1], false);
    iceMesh.visible = false;
    g.add(iceMesh);

    const tag = R3D.makeBillboardTag(st.label || "爆炒灶", "#fff3e0", "#c83e1b");
    tag.position.set(0, 2.25, 0);
    g.add(tag);

    return {
      id: st.id,
      group: g,
      flameMesh,
      contentAnchor,
      progressRing,
      fireMesh,
      iceMesh,
      tag,
      _lastItemKey: null
    };
  }

  function buildLeverStation(st) {
    const g = new THREE.Group();
    g.position.set(st.x, 0, st.z);

    const baseMat = R3D.makeToonMat(R3D.PALETTE.stoneDark);
    const goldMat = R3D.makeToonMat(R3D.PALETTE.gold, { emissive: 0xffb703, emissiveIntensity: 0.25 });
    const redMat = R3D.makeToonMat(R3D.PALETTE.crimson, { emissive: 0xe63946, emissiveIntensity: 0.25, unique: true });

    // Chunky brass-and-iron switch box
    R3D.addPart(g, new THREE.BoxGeometry(0.96, 0.36, 0.76), baseMat, [0, 0.18, 0]);
    R3D.addPart(g, new THREE.BoxGeometry(1.04, 0.10, 0.84), goldMat, [0, 0.38, 0]);
    // Center slot guide
    R3D.addPart(g, new THREE.BoxGeometry(0.62, 0.08, 0.18), R3D.makeToonMat(0x180e26), [0, 0.42, 0], [0, 0, 0], [1, 1, 1], false);

    // Pivoting Lever Handle
    const handlePivot = new THREE.Group();
    handlePivot.position.set(0, 0.40, 0);
    handlePivot.rotation.z = 0.42; // resting tilt
    R3D.addPart(handlePivot, new THREE.CylinderGeometry(0.065, 0.08, 0.96, 8), goldMat, [0, 0.48, 0]);
    R3D.addPart(handlePivot, new THREE.SphereGeometry(0.22, 12, 10), redMat, [0, 1.02, 0]);
    g.add(handlePivot);

    const glowRing = R3D.makeRing(0.64, 0.82, 0xffd166, 0.72);
    glowRing.position.y = 0.06;
    g.add(glowRing);

    const tag = R3D.makeBillboardTag(st.label || (st.side === "left" ? "左合体杆" : "右合体杆"), "#fff8d6", "#a4161a");
    tag.position.set(0, 2.05, 0);
    g.add(tag);

    return {
      id: st.id,
      side: st.side,
      group: g,
      handlePivot,
      glowRing,
      knobMat: redMat,
      tag
    };
  }

  function buildCoopBellStation(st) {
    const g = new THREE.Group();
    g.position.set(st.x, 0, st.z);

    const plinthMat = R3D.makeToonMat(R3D.PALETTE.stoneLight);
    const pillarMat = R3D.makeToonMat(R3D.PALETTE.crimson);
    const roofMat = R3D.makeToonMat(0x3a2c5a);
    const goldMat = R3D.makeToonMat(R3D.PALETTE.gold, {
      emissive: 0xffb703,
      emissiveIntensity: 0.35,
      unique: true
    });

    // Ornate stone plinth
    R3D.addPart(g, new THREE.CylinderGeometry(0.76, 0.88, 0.24, 8), plinthMat, [0, 0.12, 0]);

    // Twin painted belfry pillars
    R3D.addPart(g, new THREE.CylinderGeometry(0.10, 0.12, 1.72, 8), pillarMat, [-0.52, 1.04, 0]);
    R3D.addPart(g, new THREE.CylinderGeometry(0.10, 0.12, 1.72, 8), pillarMat, [0.52, 1.04, 0]);
    // Top crossbeam + cute curved temple cap + golden spire
    R3D.addPart(g, new THREE.BoxGeometry(1.42, 0.18, 0.34), pillarMat, [0, 1.90, 0]);
    R3D.addPart(g, new THREE.ConeGeometry(0.95, 0.44, 4), roofMat, [0, 2.20, 0], [0, Math.PI / 4, 0]);
    R3D.addPart(g, new THREE.SphereGeometry(0.14, 10, 8), goldMat, [0, 2.48, 0]);

    // Swinging Golden Bell Pivot
    const bellPivot = new THREE.Group();
    bellPivot.position.set(0, 1.80, 0);
    // Bell crown, body & flared lip
    R3D.addPart(bellPivot, new THREE.CylinderGeometry(0.16, 0.36, 0.62, 14), goldMat, [0, -0.44, 0]);
    R3D.addPart(bellPivot, new THREE.TorusGeometry(0.36, 0.06, 8, 16), goldMat, [0, -0.74, 0], [Math.PI / 2, 0, 0]);
    // Clapper sphere hanging beneath
    R3D.addPart(bellPivot, new THREE.SphereGeometry(0.11, 10, 8), R3D.makeToonMat(0xff9f1c), [0, -0.82, 0]);
    g.add(bellPivot);

    // Floor resonance ring
    const glowRing = R3D.makeRing(0.84, 1.08, 0x4cc9f0, 0.8);
    glowRing.position.y = 0.06;
    g.add(glowRing);

    const tag = R3D.makeBillboardTag(st.label || "双人共鸣钟", "#fff3bf", "#8f2d00");
    tag.position.set(0, 3.05, 0);
    g.add(tag);

    return {
      id: st.id,
      side: st.side,
      group: g,
      bellPivot,
      glowRing,
      bellMat: goldMat,
      tag
    };
  }

  // ==========================================================================
  // GLOWING PURPLE-GOLD 4-RUNE SUMMONING ALTAR
  // ==========================================================================
  function buildSummoningAltar(root, stage, animatedProps) {
    const altarSlotMeshes = [];
    const ac = stage.altarCenter;
    if (!ac) return altarSlotMeshes;

    const stoneMat = R3D.makeToonMat(R3D.PALETTE.stoneLight);
    const purpleMat = R3D.makeToonMat(R3D.PALETTE.purpleMagic, {
      emissive: 0x9d4edd,
      emissiveIntensity: 0.45
    });
    const goldMat = R3D.makeToonMat(R3D.PALETTE.gold, {
      emissive: 0xffbe0b,
      emissiveIntensity: 0.3
    });

    // Central altar magic dais
    const centerGroup = new THREE.Group();
    centerGroup.position.set(ac.x, 0, ac.z);
    root.add(centerGroup);

    R3D.addPart(centerGroup, new THREE.CylinderGeometry(1.75, 1.92, 0.07, 24), stoneMat, [0, 0.035, 0], [0, 0, 0], [1, 1, 1], false);
    const outerMagicRing = R3D.makeRing(1.58, 1.74, 0x9d4edd, 0.78);
    outerMagicRing.position.y = 0.08;
    centerGroup.add(outerMagicRing);
    const innerGoldRing = R3D.makeRing(0.45, 0.56, 0xffd166, 0.82);
    innerGoldRing.position.y = 0.085;
    centerGroup.add(innerGoldRing);

    // Floating central summoning crystal
    const centerCrystal = R3D.addPart(
      centerGroup,
      new THREE.OctahedronGeometry(0.28, 0),
      purpleMat,
      [0, 0.68, 0],
      [0, 0, 0],
      [0.85, 1.35, 0.85]
    );
    animatedProps.push({ type: "floatSpin", mesh: centerCrystal, baseY: 0.68, amp: 0.14, speed: 2.4, spin: 1.6, phase: 0 });

    const altarTag = R3D.makeBillboardTag("✨ 萌宠召唤祭坛", "#f3e8ff", "#5a189a");
    altarTag.position.set(0, 1.65, 0);
    centerGroup.add(altarTag);

    // 4 Individual Rune Slots
    (stage.altarSlots || []).forEach((slot, idx) => {
      const sg = new THREE.Group();
      sg.position.set(slot.x, 0, slot.z);
      root.add(sg);

      const coreMat = R3D.makeToonMat(R3D.PALETTE.purpleMagic, {
        emissive: 0x9d4edd,
        emissiveIntensity: 0.4,
        unique: true
      });
      R3D.addPart(sg, new THREE.CylinderGeometry(0.62, 0.70, 0.10, 12), stoneMat, [0, 0.05, 0], [0, 0, 0], [1, 1, 1], false);
      R3D.addPart(sg, new THREE.CylinderGeometry(0.48, 0.50, 0.12, 12), coreMat, [0, 0.06, 0], [0, 0, 0], [1, 1, 1], false);

      const ring = R3D.makeRing(0.54, 0.68, 0xffd166, 0.85);
      ring.position.y = 0.13;
      sg.add(ring);

      // Tiny hovering rune gem above each slot
      const gem = R3D.addPart(
        sg,
        new THREE.OctahedronGeometry(0.14, 0),
        goldMat,
        [0, 0.42, 0],
        [0, 0, 0],
        [0.85, 1.25, 0.85],
        false
      );
      animatedProps.push({
        type: "floatSpin",
        mesh: gem,
        baseY: 0.42,
        amp: 0.09,
        speed: 2.8,
        spin: 2.2,
        phase: idx * 1.3
      });

      altarSlotMeshes.push({
        idx: slot.idx !== undefined ? slot.idx : idx,
        group: sg,
        ring,
        coreMat,
        gem,
        slotData: slot
      });
    });

    return altarSlotMeshes;
  }

  // ==========================================================================
  // SUPER CUTE 3D SLEEPING BABY ELDER DRAGON ON GOLDEN CUSHION NEST
  // ==========================================================================
  function buildBabyDragon(root, stage) {
    const pos = stage.babyDragonPos || { x: 14.2, z: 0 };
    const group = new THREE.Group();
    group.position.set(pos.x, 0, pos.z);
    // Face slightly west-southwest toward incoming roads & camera!
    group.rotation.y = -Math.PI * 0.52;
    root.add(group);

    // Raised Sanctuary Island Pedestal beneath the Baby Dragon
    const stoneMat = R3D.makeToonMat(R3D.PALETTE.stoneLight);
    const goldMat = R3D.makeToonMat(R3D.PALETTE.gold, { emissive: 0xffb703, emissiveIntensity: 0.25 });
    const velvetMat = R3D.makeToonMat(0xd62828);
    const dragonBodyMat = R3D.makeToonMat(0x4ecdc4);
    const dragonBellyMat = R3D.makeToonMat(0xfff1c9);
    const dragonHornMat = R3D.makeToonMat(0xffd166);
    const wingMat = R3D.makeToonMat(0xff8fab);
    const sleepyEyeMat = R3D.makeToonMat(0x241634);

    // Toybox circular cliff pedestal supporting the nest
    R3D.addPart(group, new THREE.CylinderGeometry(1.75, 2.05, 1.95, 16), R3D.makeToonMat(R3D.PALETTE.stoneMid), [0, -1.02, 0]);
    R3D.addPart(group, new THREE.CylinderGeometry(1.85, 1.85, 0.22, 16), stoneMat, [0, -0.05, 0]);

    // Golden Nest Rim + Plush Crimson Cushion
    R3D.addPart(group, new THREE.TorusGeometry(1.32, 0.24, 10, 24), goldMat, [0, 0.22, 0], [Math.PI / 2, 0, 0]);
    R3D.addPart(group, new THREE.CylinderGeometry(1.22, 1.32, 0.28, 20), velvetMat, [0, 0.20, 0]);

    // Breathing Body Pivot
    const bodyPivot = new THREE.Group();
    bodyPivot.position.set(0, 0.36, 0);
    group.add(bodyPivot);

    // Chubby curled-up dragon torso & cream belly
    R3D.addPart(bodyPivot, new THREE.SphereGeometry(0.76, 16, 14), dragonBodyMat, [0, 0.42, -0.10], [0, 0, 0], [1.12, 0.78, 1.05]);
    R3D.addPart(bodyPivot, new THREE.SphereGeometry(0.56, 14, 12), dragonBellyMat, [0, 0.32, 0.24], [0, 0, 0], [1.0, 0.72, 0.85]);

    // Cute curved tail wrapping around the cushion
    R3D.addPart(bodyPivot, new THREE.TorusGeometry(0.72, 0.16, 8, 16, Math.PI * 1.1), dragonBodyMat, [-0.08, 0.22, -0.05], [Math.PI / 2, 0, -0.5]);
    // Heart/spade golden tail tip
    R3D.addPart(bodyPivot, new THREE.ConeGeometry(0.20, 0.34, 5), dragonHornMat, [0.68, 0.26, 0.48], [0, 0, -1.1]);

    // Cute tiny flapping dragon wings
    const wingL = new THREE.Group();
    wingL.position.set(-0.68, 0.62, -0.12);
    R3D.addPart(wingL, new THREE.BoxGeometry(0.56, 0.08, 0.42), wingMat, [-0.26, 0.08, 0], [0.15, 0.2, 0.45]);
    bodyPivot.add(wingL);

    const wingR = new THREE.Group();
    wingR.position.set(0.68, 0.62, -0.12);
    R3D.addPart(wingR, new THREE.BoxGeometry(0.56, 0.08, 0.42), wingMat, [0.26, 0.08, 0], [0.15, -0.2, -0.45]);
    bodyPivot.add(wingR);

    // Adorable Oversized Chibi Dragon Head
    const headGroup = new THREE.Group();
    headGroup.position.set(0, 0.78, 0.56);
    bodyPivot.add(headGroup);

    R3D.addPart(headGroup, new THREE.SphereGeometry(0.50, 16, 14), dragonBodyMat, [0, 0, 0], [0, 0, 0], [1.08, 0.94, 1.02]);
    // Cute round snout
    R3D.addPart(headGroup, new THREE.SphereGeometry(0.26, 12, 10), dragonBellyMat, [0, -0.10, 0.40], [0, 0, 0], [1.22, 0.78, 0.95]);
    // Tiny nostrils
    R3D.addPart(headGroup, new THREE.SphereGeometry(0.04, 6, 6), sleepyEyeMat, [-0.10, -0.05, 0.62], [0, 0, 0], [1, 1, 1], false);
    R3D.addPart(headGroup, new THREE.SphereGeometry(0.04, 6, 6), sleepyEyeMat, [0.10, -0.05, 0.62], [0, 0, 0], [1, 1, 1], false);

    // Sleepy closed eye crescents + rosy blush cheeks
    [-1, 1].forEach(side => {
      R3D.addPart(headGroup, new THREE.TorusGeometry(0.09, 0.025, 6, 12, Math.PI), sleepyEyeMat, [side * 0.22, 0.08, 0.44], [0, 0, Math.PI], [1, 0.8, 1], false);
      R3D.addPart(headGroup, new THREE.SphereGeometry(0.09, 8, 8), wingMat, [side * 0.34, -0.04, 0.36], [0, 0, 0], [1.15, 0.7, 0.4], false);
    });

    // Twin Golden Baby Horns & Mini Crown Tuft
    R3D.addPart(headGroup, new THREE.ConeGeometry(0.11, 0.34, 8), dragonHornMat, [-0.24, 0.42, -0.06], [-0.25, 0, 0.38]);
    R3D.addPart(headGroup, new THREE.ConeGeometry(0.11, 0.34, 8), dragonHornMat, [0.24, 0.42, -0.06], [-0.25, 0, -0.38]);

    // Golden Sneeze Flame Cone (flares out during dragon defense sneeze!)
    const sneezeCone = new THREE.Group();
    sneezeCone.position.set(0, -0.06, 0.68);
    const sneezeOuter = new THREE.Mesh(
      new THREE.ConeGeometry(0.95, 2.8, 14, 1, true),
      R3D.makeToonMat(0xff9f1c, {
        emissive: 0xff5400,
        emissiveIntensity: 0.9,
        transparent: true,
        opacity: 0.68,
        side: THREE.DoubleSide
      })
    );
    sneezeOuter.rotation.x = -Math.PI / 2;
    sneezeOuter.position.z = 1.4;
    sneezeCone.add(sneezeOuter);

    const sneezeCore = new THREE.Mesh(
      new THREE.ConeGeometry(0.52, 2.2, 10),
      R3D.makeToonMat(0xfff3b0, {
        emissive: 0xffd166,
        emissiveIntensity: 1.0,
        transparent: true,
        opacity: 0.82
      })
    );
    sneezeCore.rotation.x = -Math.PI / 2;
    sneezeCore.position.z = 1.1;
    sneezeCone.add(sneezeCore);
    sneezeCone.visible = false;
    headGroup.add(sneezeCone);

    // Sleepy "Zzz" floating tag
    const sleepTag = R3D.makeBillboardTag("💤 幼年古龙", "#fff8db", "#7f4f24");
    sleepTag.position.set(0, 2.45, 0);
    group.add(sleepTag);

    group.userData = {
      bodyPivot,
      headGroup,
      wingL,
      wingR,
      sneezeCone,
      sleepTag
    };

    return { babyDragonGroup: group, sneezeCone };
  }

  // ==========================================================================
  // BUILD STAGE DIORAMA
  // ==========================================================================
  function buildStageDiorama(scene, stageId) {
    const stage = resolveStage(stageId);
    const root = new THREE.Group();
    root.name = `OverRushed_Diorama_Stage_${stage.id}`;
    scene.add(root);

    const animatedProps = [];
    const wokMeshes = {};
    const leverMeshes = {};
    const bellMeshes = {};

    // 1. Deep chasm bed & animated glistening water / lava / canyon surface
    const waterMesh = buildChasmAndSurface(root, stage, animatedProps);

    // 2. Raised beveled 3D islands + biome outer scenery
    buildIslands(root, stage, animatedProps);

    // 3. Carved cobblestone / sand roads following pathTop & pathBot
    buildRoads(root, stage);

    // 4. Glowing turret pad rings & green dashed road-block pads
    buildPads(root, stage, animatedProps);

    // 5. Dynamic 3D plank bridges (intact + broken groups)
    const bridgeMeshes = buildBridges(root, stage);

    // 6. Stations (Crates, Woks, Water Well, Levers, Twin Co-op Bell Towers)
    (stage.stations || []).forEach(st => {
      if (st.type === "dispenser") {
        if (st.gives === "ice_water") {
          root.add(buildWaterWell(st, animatedProps));
        } else {
          root.add(buildCrateDispenser(st));
        }
      } else if (st.type === "wok") {
        const wokObj = buildWokStation(st);
        root.add(wokObj.group);
        wokMeshes[st.id] = wokObj;
      } else if (st.type === "lever") {
        const leverObj = buildLeverStation(st);
        root.add(leverObj.group);
        leverMeshes[st.id] = leverObj;
      } else if (st.type === "coop_bell") {
        const bellObj = buildCoopBellStation(st);
        root.add(bellObj.group);
        bellMeshes[st.id] = bellObj;
      }
    });

    // 7. Glowing Purple-Gold 4-Rune Summoning Altar
    const altarSlotMeshes = buildSummoningAltar(root, stage, animatedProps);

    // 8. Cute Sleeping Baby Elder Dragon on Golden Cushion Nest
    const { babyDragonGroup, sneezeCone } = buildBabyDragon(root, stage);

    return {
      stage,
      root,
      bridgeMeshes,
      wokMeshes,
      leverMeshes,
      bellMeshes,
      altarSlotMeshes,
      waterMesh,
      babyDragonGroup,
      sneezeCone,
      animatedProps
    };
  }

  // ==========================================================================
  // RUNTIME DIORAMA ANIMATION & STATE SYNC
  // ==========================================================================
  function lookupStateItem(collection, id, side) {
    if (!collection) return null;
    if (Array.isArray(collection)) {
      return (
        collection.find(item => item && (item.id === id || (side && item.side === side))) ||
        null
      );
    }
    if (collection[id]) return collection[id];
    if (side && collection[side]) return collection[side];
    return null;
  }

  function syncWokContentMesh(wokObj, itemKind) {
    const key = itemKind || "";
    if (wokObj._lastItemKey === key) return;
    wokObj._lastItemKey = key;

    while (wokObj.contentAnchor.children.length > 0) {
      wokObj.contentAnchor.remove(wokObj.contentAnchor.children[0]);
    }
    if (!key) return;

    if (key === "burnt" || key === "charred") {
      R3D.addPart(
        wokObj.contentAnchor,
        new THREE.DodecahedronGeometry(0.24, 0),
        R3D.makeToonMat(0x26212b),
        [0, 0.24, 0]
      );
    } else {
      const m = R3D.createItemMesh(key);
      m.scale.setScalar(1.08);
      wokObj.contentAnchor.add(m);
    }
  }

  function updateStageDiorama(diorama, state, dt, time) {
    if (!diorama) return;
    const t = typeof time === "number" ? time : performance.now() * 0.001;
    const delta = typeof dt === "number" ? dt : 0.016;
    const st = state || {};
    const stage = diorama.stage || {};

    // 1. Animated Water / Lava / Canyon Surface Shimmer
    if (diorama.waterMesh) {
      const wm = diorama.waterMesh;
      const cType = wm.userData.chasmType || "water";
      const baseY = wm.userData.baseY !== undefined ? wm.userData.baseY : -1.6;
      const baseEm = wm.userData.baseEmissiveIntensity || 0.2;

      wm.position.y = baseY + Math.sin(t * (cType === "lava" ? 1.8 : 2.3)) * 0.04;
      if (wm.material) {
        if (wm.material.map) {
          if (cType === "lava") wm.material.map.offset.x = (t * 0.045) % 1;
          else if (cType === "water") wm.material.map.offset.y = (t * 0.09) % 1;
        }
        if (cType === "lava") {
          wm.material.emissiveIntensity = baseEm + Math.sin(t * 2.8) * 0.08;
        } else if (cType === "water") {
          wm.material.emissiveIntensity = baseEm + Math.sin(t * 2.5) * 0.06;
        } else {
          wm.material.opacity = 0.68 + Math.sin(t * 1.4) * 0.08;
        }
      }
    }

    // 2. Animated Ambient Diorama Props (water streaks, lava bubbles, floating crystals, banners)
    const windActive = Boolean(
      st.windActive ||
      (typeof st.windForce === "number" && Math.abs(st.windForce) > 0.05) ||
      (typeof st.waveIndex === "number" && typeof stage.windFromWave === "number" && st.waveIndex >= stage.windFromWave)
    );
    const props = diorama.animatedProps || [];
    for (let i = 0; i < props.length; i++) {
      const p = props[i];
      if (!p || !p.mesh) continue;
      if (p.type === "waterStreak" || p.type === "canyonMist") {
        const span = p.maxZ - p.minZ;
        const speedMul = p.type === "canyonMist" && windActive ? 2.6 : 1.0;
        let nz = p.mesh.position.z + p.speed * speedMul * delta;
        if (nz > p.maxZ) nz -= span;
        p.mesh.position.z = nz;
      } else if (p.type === "bob") {
        p.mesh.position.y = p.baseY + Math.sin(t * p.speed + p.phase) * p.amp;
      } else if (p.type === "floatSpin") {
        p.mesh.position.y = p.baseY + Math.sin(t * p.speed + p.phase) * p.amp;
        p.mesh.rotation.y = t * p.spin + p.phase;
      } else if (p.type === "lavaBubble") {
        const s = 0.65 + (Math.sin(t * 3.4 + p.phase) * 0.5 + 0.5) * 0.75;
        p.mesh.scale.set(s, s * 0.65, s);
        p.mesh.position.y = p.baseY + (s - 0.65) * 0.14;
      } else if (p.type === "lavaDrift") {
        p.mesh.position.x = p.baseX + Math.sin(t * 0.9 + p.phase) * 0.35;
        p.mesh.rotation.y = Math.sin(t * 0.6 + p.phase) * 0.2;
      } else if (p.type === "padPulse") {
        if (p.mesh.material) {
          p.mesh.material.opacity = p.baseOpacity * (0.72 + 0.28 * Math.sin(t * 2.8 + p.phase));
        }
      } else if (p.type === "banner") {
        const spd = windActive ? 11.0 : 3.6;
        const amp = windActive ? 0.42 : 0.16;
        p.mesh.rotation.y = (windActive ? 0.35 : 0.0) + Math.sin(t * spd + p.phase) * amp;
      }
    }

    // 3. Dynamic Plank Bridges (intact vs broken visibility)
    const bMap = diorama.bridgeMeshes || {};
    Object.keys(bMap).forEach(bId => {
      const bm = bMap[bId];
      const bs = lookupStateItem(st.bridges, bId);
      const isBroken = Boolean(
        bs && (bs.broken === true || bs.intact === false || (typeof bs.hp === "number" && bs.hp <= 0))
      );
      bm.intactGroup.visible = !isBroken;
      bm.brokenGroup.visible = isBroken;

      if (isBroken && bm.warnGroup) {
        bm.warnGroup.position.y = 0.22 + Math.sin(t * 5.0) * 0.09;
        bm.warnGroup.rotation.y = t * 1.4;
      }
      if (bs && typeof bs.repairProgress === "number" && bs.repairProgress > 0 && isBroken && bm.tag) {
        const pct = Math.min(99, Math.round(bs.repairProgress * 100));
        bm.tag.userData.redraw(`🔧 抢修中 ${pct}%`, "#fff3bf", "#9c4221");
      } else if (isBroken && bm.tag) {
        bm.tag.userData.redraw("🔧 断桥! 按交互抢修", "#ffe5ec", "#b5173c");
      }
    });

    // 4. Wok Stoves (flame flicker, cooking content, progress ring, fire/ice hazards)
    const wMap = diorama.wokMeshes || {};
    Object.keys(wMap).forEach(wId => {
      const wm = wMap[wId];
      const ws =
        lookupStateItem(st.woks, wId) ||
        lookupStateItem(st.stations, wId);

      const isFire = Boolean(ws && (ws.onFire || ws.burning || ws.state === "fire" || (ws.fireTimer && ws.fireTimer > 0)));
      const isFrozen = Boolean(ws && (ws.frozen || ws.state === "frozen" || (ws.iceTimer && ws.iceTimer > 0) || (ws.freezeTimer && ws.freezeTimer > 0)));
      const rawProg = ws ? (ws.cookProgress ?? ws.progress ?? 0) : 0;
      const isCooking = Boolean(
        ws && !isFire && !isFrozen && (ws.cooking || ws.state === "cooking" || (rawProg > 0 && rawProg < 1))
      );
      const isDone = Boolean(
        ws && !isFire && !isFrozen && (ws.ready || ws.done || ws.state === "done" || ws.state === "ready" || ws.item === "fried_chili" || rawProg >= 1)
      );

      // Burner flame animation
      const hotFactor = stage.lavaHeatSouth ? 1.22 : 1.0;
      const flameScale = isFrozen
        ? 0.001
        : (isCooking ? 1.25 : 0.78) * hotFactor * (0.9 + Math.sin(t * 14 + wm.group.position.x) * 0.14);
      wm.flameMesh.visible = !isFrozen;
      wm.flameMesh.scale.set(flameScale, flameScale * (0.95 + Math.cos(t * 18) * 0.15), flameScale);

      // Fire & Ice hazard visibility + animation
      wm.fireMesh.visible = isFire;
      if (isFire) {
        const fs = 0.92 + Math.sin(t * 16) * 0.15;
        wm.fireMesh.scale.set(fs, 0.9 + Math.cos(t * 19) * 0.22, fs);
        wm.fireMesh.rotation.y = t * 4.5;
      }

      wm.iceMesh.visible = isFrozen;
      if (isFrozen) {
        wm.iceMesh.scale.setScalar(0.98 + Math.sin(t * 3.0) * 0.03);
      }

      // Progress ring
      if (isCooking || isDone) {
        wm.progressRing.visible = true;
        const clamped = Math.max(0.15, Math.min(1.0, isDone ? 1.0 : rawProg));
        wm.progressRing.scale.setScalar(0.75 + clamped * 0.35);
        if (wm.progressRing.material) {
          wm.progressRing.material.color.setHex(isDone ? 0x80ed99 : 0xffd166);
          wm.progressRing.material.opacity = isDone ? (0.65 + 0.35 * Math.sin(t * 8.0)) : 0.88;
        }
      } else {
        wm.progressRing.visible = false;
      }

      // Sync wok content mesh
      let contentKind = "";
      if (ws) {
        if (ws.item) contentKind = ws.item;
        else if (isDone) contentKind = "fried_chili";
        else if (isCooking) contentKind = ws.cookingItem || "raw_chili";
        else if (ws.burnt) contentKind = "burnt";
      }
      syncWokContentMesh(wm, contentKind);
      if (wm.contentAnchor.children.length > 0 && isCooking) {
        wm.contentAnchor.rotation.y = t * 3.2;
        wm.contentAnchor.position.y = 0.86 + Math.abs(Math.sin(t * 7.5)) * 0.14;
      } else {
        wm.contentAnchor.position.y = 0.86;
      }

      // Crisp status tag
      if (wm.tag && wm.tag.userData.redraw) {
        if (isFire) wm.tag.userData.redraw("🔥 着火! 快浇冰水", "#ffe5ec", "#d00000");
        else if (isFrozen) wm.tag.userData.redraw("❄️ 冰封! 按交互破冰", "#e0fbfc", "#0077b6");
        else if (isDone) wm.tag.userData.redraw("🌶️ 出锅! 快来取", "#d8f3dc", "#1b4332");
        else if (isCooking) wm.tag.userData.redraw(`🔥 爆炒 ${Math.round(rawProg * 100)}%`, "#fff3bf", "#c83e1b");
        else wm.tag.userData.redraw("爆炒灶", "#fff3e0", "#c83e1b");
      }
    });

    // 5. Twin Red/Gold Ultimate Levers (smooth tilt + readiness pulse)
    const lMap = diorama.leverMeshes || {};
    const ultReady = Boolean(
      st.ultReady ||
      (typeof st.ultCharge === "number" && st.ultCharge >= 100) ||
      (typeof st.comboCharge === "number" && st.comboCharge >= 100)
    );
    Object.keys(lMap).forEach(lId => {
      const lm = lMap[lId];
      const ls =
        lookupStateItem(st.levers, lId, lm.side) ||
        lookupStateItem(st.stations, lId, lm.side);
      const isPulled = Boolean(ls && (ls.pulled || ls.active || (ls.pullTimer && ls.pullTimer > 0) || (ls.timer && ls.timer > 0)));
      const targetAngle = isPulled ? -0.52 : 0.42;
      lm.handlePivot.rotation.z += (targetAngle - lm.handlePivot.rotation.z) * Math.min(1, delta * 12);

      if (lm.glowRing && lm.glowRing.material) {
        const pulse = ultReady || isPulled ? (0.55 + 0.45 * Math.sin(t * 7.5)) : 0.35;
        lm.glowRing.material.opacity = pulse;
        lm.glowRing.material.color.setHex(isPulled ? 0x80ed99 : (ultReady ? 0xffd166 : 0x9aa3b5));
      }
      if (lm.knobMat) {
        lm.knobMat.emissiveIntensity = ultReady || isPulled ? 0.7 + 0.3 * Math.sin(t * 7.5) : 0.2;
      }
    });

    // 6. Twin Golden Co-op Bell Towers (swing & Boss Shield-Break glow!)
    const bellMap = diorama.bellMeshes || {};
    const bossShieldActive = Boolean(
      st.bossShieldActive ||
      st.shieldActive ||
      (st.boss && (st.boss.shieldActive || (typeof st.boss.shield === "number" && st.boss.shield > 0)))
    );
    Object.keys(bellMap).forEach(bellId => {
      const bm = bellMap[bellId];
      const bs =
        lookupStateItem(st.bells, bellId, bm.side) ||
        lookupStateItem(st.coopBells, bellId, bm.side) ||
        lookupStateItem(st.stations, bellId, bm.side);

      const ringTimer = bs ? (bs.ringTimer ?? bs.activeTimer ?? bs.timer ?? 0) : 0;
      const isRinging = Boolean(ringTimer > 0 || (bs && (bs.rung || bs.active)));

      if (isRinging) {
        const swingAmp = Math.min(0.68, 0.28 + ringTimer * 0.32);
        bm.bellPivot.rotation.z = Math.sin(t * 22) * swingAmp;
      } else if (bossShieldActive) {
        bm.bellPivot.rotation.z = Math.sin(t * 6.5) * 0.14;
      } else {
        bm.bellPivot.rotation.z *= Math.max(0, 1 - delta * 6);
      }

      if (bm.glowRing && bm.glowRing.material) {
        if (isRinging) {
          bm.glowRing.material.color.setHex(0x80ed99);
          bm.glowRing.material.opacity = 0.85 + 0.15 * Math.sin(t * 14);
          bm.glowRing.scale.setScalar(1.08 + Math.sin(t * 14) * 0.08);
        } else if (bossShieldActive) {
          bm.glowRing.material.color.setHex(0xffd166);
          bm.glowRing.material.opacity = 0.55 + 0.45 * Math.sin(t * 9.0);
          bm.glowRing.scale.setScalar(1.0 + Math.sin(t * 9.0) * 0.12);
        } else {
          bm.glowRing.material.color.setHex(0x4cc9f0);
          bm.glowRing.material.opacity = 0.35 + 0.15 * Math.sin(t * 2.5);
          bm.glowRing.scale.setScalar(1.0);
        }
      }

      if (bm.bellMat) {
        bm.bellMat.emissiveIntensity = isRinging ? 0.95 : (bossShieldActive ? 0.55 + 0.35 * Math.sin(t * 9.0) : 0.25);
      }
      if (bm.tag && bm.tag.userData.redraw) {
        if (isRinging) bm.tag.userData.redraw("🔔 共鸣响起!", "#d8f3dc", "#1b4332");
        else if (bossShieldActive) bm.tag.userData.redraw("🔔 双人同敲破盾!", "#fff3bf", "#d00000");
        else bm.tag.userData.redraw("双人共鸣钟", "#fff3bf", "#8f2d00");
      }
    });

    // 7. 4-Rune Summoning Altar Affordability Pulse
    const gold = typeof st.gold === "number" ? st.gold : 0;
    const altarCost = typeof st.altarCost === "number" ? st.altarCost : (typeof st.summonCost === "number" ? st.summonCost : 60);
    (diorama.altarSlotMeshes || []).forEach((sm, idx) => {
      const slotState = Array.isArray(st.altarSlots) ? st.altarSlots[idx] : null;
      const affordable = Boolean(
        (slotState && slotState.affordable) ||
        (slotState && typeof slotState.cost === "number" && gold >= slotState.cost) ||
        (!slotState && gold >= altarCost)
      );
      const pulse = 0.5 + 0.5 * Math.sin(t * (affordable ? 5.6 : 2.2) + idx * 0.9);
      if (sm.ring && sm.ring.material) {
        sm.ring.material.color.setHex(affordable ? 0xffd166 : 0x9d4edd);
        sm.ring.material.opacity = affordable ? (0.55 + pulse * 0.45) : (0.35 + pulse * 0.25);
        sm.ring.scale.setScalar(affordable ? (0.98 + pulse * 0.08) : 1.0);
      }
      if (sm.coreMat) {
        sm.coreMat.emissiveIntensity = affordable ? (0.45 + pulse * 0.45) : 0.25;
      }
    });

    // 8. Sleeping Baby Elder Dragon Breathing & Sneeze Cone!
    if (diorama.babyDragonGroup) {
      const ud = diorama.babyDragonGroup.userData || {};
      const sneezeTimer = st.dragonSneezeTimer ?? st.sneezeTimer ?? 0;
      const hurtTimer = st.dragonHurtTimer ?? 0;
      const isSneezing = sneezeTimer > 0;

      if (ud.bodyPivot) {
        const breath = Math.sin(t * 2.4);
        ud.bodyPivot.scale.set(
          1.0 + breath * 0.045,
          1.0 - breath * 0.04,
          1.0 + breath * 0.045
        );
      }
      if (ud.headGroup) {
        if (isSneezing) {
          ud.headGroup.rotation.x = -0.22 + Math.sin(t * 28) * 0.14;
          ud.headGroup.position.z = 0.56 + Math.sin(t * 28) * 0.06;
        } else if (hurtTimer > 0) {
          ud.headGroup.rotation.z = Math.sin(t * 24) * 0.22;
        } else {
          ud.headGroup.rotation.x = Math.sin(t * 2.4 - 0.5) * 0.08;
          ud.headGroup.rotation.z = 0;
          ud.headGroup.position.z = 0.56;
        }
      }
      if (ud.wingL && ud.wingR) {
        const flap = isSneezing ? Math.sin(t * 24) * 0.45 : Math.sin(t * 2.4) * 0.08;
        ud.wingL.rotation.z = flap;
        ud.wingR.rotation.z = -flap;
      }
      const cone = ud.sneezeCone || diorama.sneezeCone;
      if (cone) {
        cone.visible = isSneezing;
        if (isSneezing) {
          const s = 0.85 + Math.sin(t * 26) * 0.22;
          cone.scale.set(s, s, 1.0 + Math.cos(t * 22) * 0.18);
          cone.rotation.z = t * 8.0;
        }
      }
      if (ud.sleepTag && ud.sleepTag.userData && ud.sleepTag.userData.redraw) {
        if (isSneezing) ud.sleepTag.userData.redraw("🔥 阿嚏!! 幼龙喷嚏!", "#fff3bf", "#d00000");
        else if (hurtTimer > 0) ud.sleepTag.userData.redraw("💦 幼龙受惊!", "#ffe5ec", "#c1121f");
        else ud.sleepTag.userData.redraw("💤 幼年古龙", "#fff8db", "#7f4f24");
      }
    }
  }

  return {
    STAGES,
    buildStageDiorama,
    updateStageDiorama
  };
})();
