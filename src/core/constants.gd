class_name GameConstants
extends RefCounted
## Central immutable tuning, progression, dual-economy, casino, and co-op constants for OverRushed v3.2.

# === HERO PROGRESSION ===
const MAX_HERO_LEVEL: int = 5
const HERO_STARTER_POINTS: int = 3
const HERO_POINTS_PER_LEVEL: int = 2
const HERO_XP_THRESHOLDS: Array[int] = [0, 120, 220, 360, 540]
const MAX_DECK: int = 4
const MAX_PLAYER_TOWERS: int = 2
const MAX_STARS_PER_STAGE: int = 3

# === DUAL-ECONOMY & CASINO TUNING ===
const SLOT_MACHINE_COST_GEMS: int = 10
const ARCADE_COST_GOLD: int = 50
const ARCADE_COOLDOWN_SEC: float = 2.5
const SLOT_BULLET_TIME_SCALE: float = 0.20

# === SAVE FILE PATHS ===
const HERO_SAVE_PATH: String = "user://overrushed_heroes.json"
const STARS_SAVE_PATH: String = "user://overrushed_stars.json"

# === CAMERA & PHYSICS TUNING ===
const CAM_BASE_POS: Vector3 = Vector3(0.0, 52.0, 34.5)
const CAM_LOOK: Vector3 = Vector3(0.0, 0.0, 0.4)
const MAX_DELTA_SEC: float = 0.05
const HERO_BASIC_CD: float = 0.52

# === CO-OP WINDOW TUNING ===
const RELAY_WINDOW_SEC: float = 1.8
const HEAVY_LIFT_WAIT_SEC: float = 4.5
const HEAVY_LIFT_LINK_RADIUS: float = 3.6
const HEAVY_LIFT_SNAP_RADIUS: float = 3.2
const BELL_SYNC_WINDOW_SEC: float = 2.8
const DUAL_ULT_WINDOW_SEC: float = 2.6
const DUAL_ULT_COOLDOWN_SEC: float = 12.0

# === ORDERED CATALOG IDS ===
const HERO_IDS: Array = ["koala", "kangaroo", "rabbit", "capybara", "platypus"]
const CRITTER_IDS: Array = ["frog", "hedgehog", "dragon", "turtle", "greedfrog"]
const STAGE_IDS: Array = [1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11, 12]

# === DEFAULT SESSION SELECTIONS ===
const DEFAULT_STAGE_ID: int = 1
const DEFAULT_P1_HERO: String = "koala"
const DEFAULT_P2_HERO: String = "kangaroo"
const DEFAULT_P1_TOWERS: Array = ["frog", "hedgehog"]
const DEFAULT_P2_TOWERS: Array = ["dragon", "greedfrog"]
const DEFAULT_DECK: Array = ["frog", "hedgehog", "dragon", "greedfrog"]
