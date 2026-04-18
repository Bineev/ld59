extends Node

# --- ЕНАМЫ ---
enum BirdType { DOVE, RAVEN, OWL }
enum OrderStatus { WAITING, IN_PROGRESS, COMPLETED, FAILED }
enum Gender { MALE, FEMALE }
enum BirdGrade { COMMON, UNCOMMON, RARE, EPIC, LEGENDARY }
enum Province { CAPITAL, GREEN_FIELDS, DARK_MARSH, IRON_PEAKS, SILENT_DESERT }
enum BiomeType { SAFE, FOREST, MOUNTAIN, WASTELAND, DESERT }
enum Perk { NONE, NIMBLE, TROPICAL, NIGHT_EYE, STURDY, SCAVENGER }

# --- ГЕНЕРАЦИЯ ---
const GRADE_CHANCES = {
	BirdGrade.COMMON: 60, BirdGrade.UNCOMMON: 25, 
	BirdGrade.RARE: 10, BirdGrade.EPIC: 4, BirdGrade.LEGENDARY: 1
}
const PERK_CHANCE_BY_GRADE = {
	BirdGrade.COMMON: 0.1, BirdGrade.UNCOMMON: 0.2, 
	BirdGrade.RARE: 0.3, BirdGrade.EPIC: 0.4, BirdGrade.LEGENDARY: 0.5
}

# --- РЕСУРСЫ (Pixel Art размеры указаны в комментариях) ---
const BIRD_TYPE_DATA = {
	BirdType.DOVE: {
		"name": "Голубь",
		"icon": preload("res://assets/birds/icon_dove.png"), # 48x48
		"prefixes": ["Белый", "Почтовый", "Южный"]
	},
	BirdType.RAVEN: {
		"name": "Ворон",
		"icon": preload("res://assets/birds/icon_raven.png"), # 48x48
		"prefixes": ["Мрачный", "Мудрый", "Старый"]
	},
	BirdType.OWL: {
		"name": "Сова",
		"icon": preload("res://assets/birds/icon_owl.png"), # 48x48
		"prefixes": ["Ночной", "Зоркий", "Лесной"]
	}
}

const PROVINCE_DATA = {
	Province.CAPITAL: {"name":"Столица", "color":Color("f2e5d5"), "seal":preload("res://assets/ui/seals/seal_capital.png")}, # 16x16
	Province.GREEN_FIELDS: {"name":"Поля", "color":Color("7eb06a"), "seal":preload("res://assets/ui/seals/seal_fields.png")},
	Province.DARK_MARSH: {"name":"Топи", "color":Color("4a5d4e"), "seal":preload("res://assets/ui/seals/seal_marsh.png")},
	Province.IRON_PEAKS: {"name":"Пики", "color":Color("7c8a99"), "seal":preload("res://assets/ui/seals/seal_peaks.png")},
	Province.SILENT_DESERT: {"name":"Пустыня", "color":Color("e3a857"), "seal":preload("res://assets/ui/seals/seal_desert.png")}
}

const GENDER_ICONS = {
	Gender.MALE: preload("res://assets/ui/icons/gender_m.png"), # 8x8
	Gender.FEMALE: preload("res://assets/ui/icons/gender_f.png")
}

const PERK_DATA = {
	Perk.NIMBLE: {"name":"Верткий", "icon":preload("res://assets/ui/perks/perk_nimble.png")}, # 10x10
	Perk.TROPICAL: {"name":"Тропический", "icon":preload("res://assets/ui/perks/perk_tropical.png")},
	Perk.NIGHT_EYE: {"name":"Ночной", "icon":preload("res://assets/ui/perks/perk_night.png")},
	Perk.STURDY: {"name":"Крепкий", "icon":preload("res://assets/ui/perks/perk_sturdy.png")},
	Perk.SCAVENGER: {"name":"Падальщик", "icon":preload("res://assets/ui/perks/perk_scavenger.png")}
}


# Новый енам для ресурсов
enum ResourceType { GRAIN, MEAT, POTION }

# Обновляем словари, используя енам как ключ
static var RESOURCE_ICONS = {
	ResourceType.GRAIN: preload("res://assets/ui/resources/grain.png"),
	ResourceType.MEAT: preload("res://assets/ui/resources/meat.png"),
	ResourceType.POTION: preload("res://assets/ui/resources/potion.png")
}

const REPAIR_VALUES = {
	ResourceType.GRAIN: 20.0,
	ResourceType.MEAT: 30.0,
	ResourceType.POTION: 100.0
}

const STATUS_ICONS = {
	"injured": preload("res://assets/ui/icons/status_sick.png") # 12x12
}

var GRADE_DATA = {
	BirdGrade.COMMON: {"color": Color.WHITE},
	BirdGrade.UNCOMMON: {"color": Color.hex(0x42f54e)},
	BirdGrade.RARE: {"color": Color.hex(0x4287f5)},
	BirdGrade.EPIC: {"color": Color.hex(0x9d42f5)},
	BirdGrade.LEGENDARY: {"color": Color.hex(0xf5a442)}
}

const BIRD_NAME_SUFFIXES = ["Вестник", "Крыло", "Скиталец", "Дух"]


# --- ХЕЛПЕРЫ (DataManager.gd) ---

## Возвращает тип биома для конкретной провинции
func get_biome_for_province(p: Province) -> BiomeType:
	return PROVINCE_DATA[p]["biome"]

## Возвращает человекочитаемое название провинции
func get_province_name(p: Province) -> String:
	return PROVINCE_DATA[p]["name"]

## Возвращает цвет грейда
func get_grade_color(g: BirdGrade) -> Color:
	return GRADE_DATA[g]["color"]

## Возвращает иконку ресурса по его ключу ("grain", "meat", "potion")
func get_resource_icon(res_name: String) -> Texture2D:
	if RESOURCE_ICONS.has(res_name):
		return RESOURCE_ICONS[res_name]
	return null
# --- НАСТРОЙКИ ИНТЕРФЕЙСА (DataManager.gd) ---

const BIRDHOUSE_COLUMNS = 3
const BIRDHOUSE_ROWS = 4
const BIRDHOUSE_SLOTS = 12 # Например, 3 этажа по 4 колонки
## Геттер для получения общего кол-ва слотов
func get_total_bird_slots() -> int:
	return BIRDHOUSE_COLUMNS * BIRDHOUSE_ROWS

# В DataManager.gd в раздел КОНСТАНТЫ БАЛАНСА

const STAMINA_REGEN_RATE = 2.0  # Восстановление выносливости в сек
const HEALTH_DECAY_NORMAL = 0.5 # Обычный голод (урон в сек)
const HEALTH_DECAY_SICK = 3.0   # Урон от болезни в сек
