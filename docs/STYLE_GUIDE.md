# OverRushed · GDScript 编码规范 (Style Guide)

本规范遵循 [Godot 官方 GDScript Style Guide](https://docs.godotengine.org/en/stable/tutorials/scripting/gdscript/gdscript_styleguide.html) 与大型游戏项目实践。

---

## 1. 命名规范

| 元素 | 规范 | 示例 |
| :--- | :--- | :--- |
| 文件名 / 目录名 | `snake_case` | `coop_system.gd`, `hero_models.gd` |
| 类名 (`class_name`) / 节点名 | `PascalCase` | `class_name CoopSystem`, `StageRoot` |
| 函数与变量 | `snake_case` | `update_critters()`, `aim_charge` |
| 私有成员 / 内部辅助函数 | `_leading_underscore` | `_build_hero_koala()`, `_particles` |
| 常量与枚举成员 | `UPPER_SNAKE_CASE` | `MAX_HERO_LEVEL`, `CAM_BASE_POS` |
| 信号 (`signal`) | 过去式动宾 `snake_case` | `stage_selected`, `upgrade_chosen` |

---

## 2. 脚本内部段落排序（统一阅读动线）

所有 `.gd` 文件严格按以下顺序组织，并用 `# === SECTION ===` 分隔：

1. `class_name` 与 `extends`
2. `##` 模块文档注释（职责、所属层级、依赖说明）
3. `signal` 声明
4. `enum` 声明
5. `const` 声明（含 `preload(...)` 依赖）
6. `@export` 导出变量
7. 公开成员变量（必须显式标注类型）
8. 私有成员变量（`_prefix`，显式标注类型）
9. `@onready` 节点引用
10. 引擎生命周期回调（`_init`, `_ready`, `_process`, `_unhandled_input`）
11. 公开 API 方法（显式参数类型与返回类型）
12. 私有辅助方法（`_helper()`）

---

## 3. 静态类型与安全铁律

- **全量静态类型**：所有函数参数、返回值、局部变量均标注类型（如 `var hp: float = 100.0`），让 Godot 4 编译器在导入期即拦截低级错误并开启 GDScript 静态优化。
- **循环变量显式转类型**：遍历 `Array` 字典或混合字面量（如 `for dir_v in [-1.0, 1.0]:`）时，禁止直接对 `Variant` 推导 `:=`，必须显式转型 `var dir: float = float(dir_v)`。
- **字典读取始终带默认值**：使用 `float(d.get("hp", 0.0))` 防止缺键崩溃。
- **跨脚本依赖使用 `preload()`**：在 `const` 区块集中声明 `const CombatSystem = preload("res://src/gameplay/combat_system.gd")`，严禁循环引用。

---

## 4. 格式与排版

- 缩进：统一使用 **Tab**（宽度 4），由根目录 `.editorconfig` 强制约束。
- 空行：顶级函数之间空 **2 行**；类内逻辑分段空 **1 行**。
- 注释：注释解释 **“为什么（Why）”** 而非重复代码字面含义；对外 API 使用 `##` 文档注释以便 Godot 编辑器内建文档直接索引。
