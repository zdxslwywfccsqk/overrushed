# OverRushed · Godot 4 工程架构规范 (Architecture Guide)

本文档参考大型游戏工作室（Nintendo EPD / Supergiant / Godot 官方工程实践）的**单向分层 + 领域模块化（Layered Domain Architecture）**规范编写，确保随着关卡、英雄、防御塔与多人联机网络同步的持续迭代，代码依然清晰、低耦合、易测试。

---

## 1. 目录结构规范

```text
overrushed/
├── project.godot                     # 引擎配置与 Autoload 注册表
├── .editorconfig                     # 统一缩进（Tab）、编码（UTF-8）与换行规范
├── docs/                             # 工程架构、编码规范与游戏设计文档（GDD）
│   ├── ARCHITECTURE.md
│   ├── STYLE_GUIDE.md
│   └── GDD.md
├── src/                              # 全部源代码与场景（按架构层严格隔离）
│   ├── autoload/                     # 薄层全局单例门面（仅做协调与转发，不含庞大实现）
│   │   ├── game_data.gd              # 数据目录 + 存档门面
│   │   ├── model_factory.gd          # 3D 模型工厂门面
│   │   └── sound_fx.gd               # 多声道音频池管理器
│   ├── core/                         # 零依赖核心层：常量、枚举、持久化仓库
│   │   ├── constants.gd              # 全局平衡数值、镜头参数、协作窗口常量
│   │   └── save_repository.gd        # user:// JSON 读写与存档清洗校验
│   ├── data/                         # 纯声明式静态配置表（严禁包含逻辑代码）
│   │   ├── hero_catalog.gd           # 5 英雄 + KR 5 技能树配置
│   │   ├── critter_catalog.gd        # 6 活体魔兽配置（二态装弹参数）
│   │   ├── enemy_catalog.gd          # 9 敌人与 3 关 Boss 属性
│   │   ├── upgrade_catalog.gd        # 波次三选一强化卡池
│   │   └── stage_catalog.gd          # 3 关 2.5D 沙盘坐标、路径、波次配置
│   ├── rendering/                    # 视觉与着色器层（零游戏状态依赖）
│   │   ├── shaders/
│   │   │   ├── nintendo_toon.gdshader
│   │   │   └── ink_outline.gdshader
│   │   ├── material_library.gd       # 材质缓存、基础几何体、3D 血条与标牌工厂
│   │   ├── hero_models.gd            # 5 英雄 3D 骨骼模型与动画驱动
│   │   ├── critter_models.gd         # 6 魔兽 3D 模型、皇冠与状态动效
│   │   ├── enemy_models.gd           # 9 敌人/Boss 模型与双人共鸣护盾穹顶
│   │   └── item_models.gd            # 5 种可搬运道具（含 🌟 合体超能弹）
│   ├── audio/                        # 音频合成与音色库层
│   │   ├── pcm_synth.gd              # 16-bit PCM 波形/包络/滤波器基础原语
│   │   └── sfx_library.gd            # 27 组任天堂风格程序化音效配方
│   ├── world/                        # 3D 沙盘场景与特效层
│   │   ├── stage_terrain.gd          # 岛屿、鹅卵石路、河流/岩浆/峡谷、动态断桥
│   │   ├── stage_props.gd            # 炒锅、水井、拉杆、双人共鸣钟、4格祭坛、幼年古龙
│   │   ├── stage_builder.gd          # 沙盘拼装与帧同步协调器
│   │   └── vfx_manager.gd            # 粒子爆发、冲击波环、天雷光柱、3D 双人牵引光束
│   ├── gameplay/                     # 纯玩法模拟层（完全独立于 UI，便于未来接联机同步）
│   │   ├── match_context.gd          # 单局上下文容器（state + 节点根 + 回调）
│   │   ├── navigation_system.gd      # 岛屿可行走判定、沟壑/冰面检测与安全回弹
│   │   ├── combat_system.gd          # 波次生成、敌人AI、Boss 机制、投射物与伤害结算
│   │   ├── turret_system.gd          # 魔兽召唤/升级、严格二态装弹与自动开火
│   │   ├── coop_system.gd            # 四大强制双人协作（接力、合抬、双钟破盾、双雄大招）
│   │   ├── hero_system.gd            # 英雄移动、冰面滑行、考拉睡眠、主动技与必杀技
│   │   └── interaction_system.gd     # 抱/放/扔/互动分发器与爆炒灶台
│   ├── ui/                           # 纯表现层（信号驱动，严禁直接修改 state）
│   │   ├── ui_theme.gd               # 集中式任天堂圆角描边配色与组件样式工厂
│   │   ├── menu_screens.gd           # 封面页与选关/6选4卡组/英雄配置页
│   │   ├── hud_overlay.gd            # 局内顶栏、波次横幅、双人协作警报、飘字系统
│   │   └── modal_manager.gd          # 英雄技能殿堂、双人机制指南、波次升级、暂停与结算弹窗
│   └── main/                         # 顶层组合根（Composition Root）
│       ├── main.tscn                 # 主场景树（光照、ACES 环境、2.5D 摄像机）
│       └── game_controller.gd        # 轻量级顶层调度器：仅负责串联 Input / World / Gameplay / UI
├── assets/                           # 美术源素材（含 .gdignore 避免无用导入）
├── tests/                            # 自动化回归测试（无头引擎验证）
│   └── smoke_test.gd
└── tools/                            # 研发效率与 CI 校验脚本
    └── verify_godot.ps1
```

---

## 2. 单向依赖规则（严禁循环依赖）

```text
core / data  (Level 0 · 纯常量与配置)
      │
      ├──► audio / rendering  (Level 1 · 纯资产与视觉合成)
      │           │
      │           ▼
      ├──► world / gameplay   (Level 2 · 场景与无头玩法模拟)
      │           │
      │           ▼
      └──► ui                 (Level 3 · 纯视图，只向上发 Signal，不改玩法数据)
                  │
                  ▼
      main/game_controller.gd (Level 4 · 顶层组装胶水)
```

### 玩法子系统内部无环依赖序
`match_context` / `navigation_system` → `combat_system` → `turret_system` → `coop_system` → `hero_system` → `interaction_system`

---

## 3. 核心设计原则（向一线游戏工作室看齐）

1. **职责单一 & 文件瘦身**：杜绝 3,000 行“上帝脚本”。每个文件只负责一个清晰领域，便于多人协作（Git 零冲突）与快速定位 Bug。
2. **数据与逻辑分离（Data-Driven）**：策划调数值只改 `src/data/*.gd`，无需触碰 `src/gameplay/*.gd`。
3. **视图与模拟解耦（MVC / Signal-Driven UI）**：`src/ui/` 不含任何战斗公式，所有按钮点击向上发射 Godot `signal`，由 `GameController` 路由至对应 Gameplay System；这同时为后续升级联机同步（RPC/状态复制）铺平道路。
4. **冷启动安全（Cold-Boot Safe）**：所有类声明 `class_name` 方便编辑器补全，同时跨文件引用统一使用 `const X = preload("res://src/...")`，确保全新 `git clone` 无 `.godot/` 缓存时直接运行零报错。
5. **每次改动必须跑自动化验证**：执行 `tools/verify_godot.ps1`，在真实 Godot 4.4.1 引擎中跑通全部 3 关实战、Boss 破盾与双人协作测试，确保零回归。
