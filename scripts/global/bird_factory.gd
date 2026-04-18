extends Node

# --- ОСНОВНЫЕ МЕТОДЫ ГЕНЕРАЦИИ ---

## Главный конструктор. Создает птицу по всем заданным параметрам.
## Если forced_perks пуст, они будут рассчитаны автоматически на основе грейда.
func create_bird(
	grade: DataManager.BirdGrade, 
	province: DataManager.Province, 
	gender: DataManager.Gender, 
	forced_perks: Array[DataManager.Perk] = [],
	type: DataManager.BirdType = DataManager.BirdType.DOVE
) -> BirdResource:
	
	var bird = BirdResource.new()
	
	# Установка базовых свойств
	bird.grade = grade
	bird.home_province = province
	bird.gender = gender
	bird.type = type
	
	# Получаем данные типа из DataManager (иконка и пулы имен)
	var type_data = DataManager.BIRD_TYPE_DATA[type]
	bird.icon = type_data["icon"]
	
	# Генерация имени: случайный префикс из типа + случайный общий суффикс
	var pfx = type_data["prefixes"].pick_random()
	var sfx = DataManager.BIRD_NAME_SUFFIXES.pick_random()
	bird.bird_name = pfx + " " + sfx
	
	# Логика перков
	if forced_perks.is_empty():
		bird.perks = _roll_perks(grade)
	else:
		bird.perks = forced_perks
	
	# Начальное состояние характеристик
	bird.health = 100.0
	bird.stamina = 100.0
	bird.can_breed = true
	bird.breeding_cooldown = 0
	bird.is_busy = false
	bird.is_injured = false
	
	# Базовые модификаторы (можно расширить, добавив данные в BIRD_TYPE_DATA)
	bird.speed_modifier = 1.0
	bird.survival_bonus = 0.0
	
	return bird

## Возвращает полностью случайную птицу (с учетом весов грейдов)
func get_random_bird() -> BirdResource:
	return create_bird(
		_roll_grade(),
		DataManager.Province.values().pick_random(),
		DataManager.Gender.values().pick_random(),
		[],
		DataManager.BirdType.values().pick_random()
	)

## Возвращает случайную птицу конкретного грейда
func get_bird_by_grade(grade: DataManager.BirdGrade) -> BirdResource:
	return create_bird(
		grade,
		DataManager.Province.values().pick_random(),
		DataManager.Gender.values().pick_random(),
		[],
		DataManager.BirdType.values().pick_random()
	)

## Возвращает случайную птицу конкретной провинции
func get_bird_by_province(province: DataManager.Province) -> BirdResource:
	return create_bird(
		_roll_grade(),
		province,
		DataManager.Gender.values().pick_random(),
		[],
		DataManager.BirdType.values().pick_random()
	)

# --- ВНУТРЕННЯЯ ЛОГИКА РАНДОМА ---

# Выбор грейда на основе шансов из DataManager
func _roll_grade() -> DataManager.BirdGrade:
	var roll = randi() % 100
	var cumulative = 0
	for grade in DataManager.GRADE_CHANCES:
		cumulative += DataManager.GRADE_CHANCES[grade]
		if roll < cumulative:
			return grade
	return DataManager.BirdGrade.COMMON

# Расчет перков на основе грейда
func _roll_perks(grade: DataManager.BirdGrade) -> Array[DataManager.Perk]:
	var result: Array[DataManager.Perk] = []
	var chance = DataManager.PERK_CHANCE_BY_GRADE[grade]
	
	# Шанс на первый перк
	if randf() < chance:
		var available = DataManager.Perk.values()
		available.erase(DataManager.Perk.NONE)
		
		var first_perk = available.pick_random()
		result.append(first_perk)
		
		# Шанс на второй перк для высоких грейдов (EPIC и выше)
		# Шанс второго перка равен половине шанса первого
		if grade >= DataManager.BirdGrade.EPIC and randf() < (chance * 0.5):
			var second_perk = available.pick_random()
			if not second_perk in result:
				result.append(second_perk)
	
	# Если перков нет, добавляем пустую метку (для порядка)
	if result.is_empty():
		result.append(DataManager.Perk.NONE)
		
	return result
