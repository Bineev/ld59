extends Resource
class_name BirdResource

@export_group("Визуальные данные")
@export var bird_name: String = "Новая птица"
@export var type: DataManager.BirdType = DataManager.BirdType.DOVE
@export var grade: DataManager.BirdGrade = DataManager.BirdGrade.COMMON
@export var icon: Texture2D

@export_group("Биология")
@export var gender: DataManager.Gender = DataManager.Gender.MALE
@export var can_breed: bool = true # Может ли птица размножаться в принципе (напр. из-за возраста или перков)
@export var breeding_cooldown: int = 0 # Откат в днях или миссиях

@export_group("Происхождение")
@export var home_province: DataManager.Province = DataManager.Province.CAPITAL

@export_group("Характеристики (0-100)")
@export var health: float = 100.0:
	set(v): health = clamp(v, 0, 100)
@export var stamina: float = 100.0:
	set(v): stamina = clamp(v, 0, 100)

@export_group("Модификаторы")
@export var speed_modifier: float = 1.0
@export var survival_bonus: float = 0.0
@export var perks: Array[DataManager.Perk] = []

@export_group("Текущее состояние")
@export var is_busy: bool = false
@export var is_injured: bool = false

# --- Методы хелперы ---

func get_province_color() -> Color:
	return DataManager.PROVINCE_DATA[home_province]["color"]

func get_grade_color() -> Color:
	return DataManager.GRADE_DATA[grade]["color"]

# Проверка возможности размножения в данный момент
func is_ready_to_breed() -> bool:
	return can_breed and breeding_cooldown == 0 and not is_busy and not is_injured

# Снижение отката (вызывать при смене дня)
func update_cooldown():
	if breeding_cooldown > 0:
		breeding_cooldown -= 1
