extends Node

var gold: int = 150:
	set(v): gold = max(0, v); SignalManager.gold_changed.emit(gold)

var resources = {
	DataManager.ResourceType.GRAIN: 10,
	DataManager.ResourceType.MEAT: 5,
	DataManager.ResourceType.POTION: 2
}:
	set(v): resources = v; SignalManager.resources_list_changed.emit()

var is_night: bool = false:
	set(v): is_night = v; SignalManager.time_changed.emit(is_night)

var my_birds: Array[BirdResource] = []:
	set(v): my_birds = v; SignalManager.birds_list_changed.emit()


func add_bird(bird: BirdResource):
	my_birds.append(bird)
	SignalManager.birds_list_changed.emit()

func change_resource(type: DataManager.ResourceType, amount: int):
	if resources.has(type):
		resources[type] = max(0, resources[type] + amount)
		SignalManager.resources_list_changed.emit()

func _ready():
	# Инициализируем пустой птичник
	my_birds.resize(DataManager.BIRDHOUSE_SLOTS)
	my_birds.fill(null)
	
	# Точка входа для теста: добавим пару птиц в разные места
	await get_tree().process_frame
	my_birds[0] = BirdFactory.get_random_bird()
	my_birds[5] = BirdFactory.get_random_bird()
	SignalManager.birds_list_changed.emit()
	# ... твоя инициализация птиц ...
	SignalManager.resources_list_changed.emit() # Чтобы UI обновился при старте

func initialize_starter_birds():
	# 1. Создаем временный пустой массив нужного размера
	var new_birds_list = []
	new_birds_list.resize(DataManager.BIRDHOUSE_SLOTS)
	new_birds_list.fill(null)
	
	# 2. Наполняем его птицами в конкретные позиции
	# Например: первые три слота
	new_birds_list[0] = BirdFactory.get_random_bird()
	new_birds_list[1] = BirdFactory.get_bird_by_grade(DataManager.BirdGrade.RARE)
	new_birds_list[2] = BirdFactory.get_random_bird()
	
	# 3. ПРИСВАИВАЕМ массив целиком ОДИН РАЗ
	# Это вызовет сеттер, который один раз эмитит SignalManager.birds_list_changed
	my_birds = new_birds_list
	
	print("Стартовые птицы инициализированы. Всего слотов: ", my_birds.size())



# В GameState.gd

func _process(delta):
	# Обновляем статы раз в секунду (или каждый кадр, умножая на delta)
	update_birds_status(delta)

func update_birds_status(delta):
	var changed = false
	
	for bird in my_birds:
		# ПРОВЕРКА: Если в слоте нет птицы (null), просто идем дальше
		if bird == null: 
			continue
		
		# Теперь безопасно проверяем занятость
		if bird.is_busy: 
			continue
		
		# 1. Регенерация выносливости
		if bird.stamina < 100:
			bird.stamina += DataManager.STAMINA_REGEN_RATE * delta
			changed = true
			
		# 2. Потеря здоровья (Голод / Болезнь)
		var decay = DataManager.HEALTH_DECAY_NORMAL
		if bird.is_injured:
			decay = DataManager.HEALTH_DECAY_SICK
			
		if bird.health > 0:
			bird.health -= decay * delta
			changed = true
			
			if bird.health <= 0:
				handle_bird_death(bird)
	
	# SignalManager.birds_list_changed.emit() здесь НЕ вызываем, 
	# чтобы не пересоздавать ячейки каждый кадр. 
	# Бары в BirdSlot сами подхватят значения в своем _process.

func handle_bird_death(bird: BirdResource):
	var idx = my_birds.find(bird)
	if idx != -1:
		my_birds[idx] = null # Очищаем слот, не меняя размер массива
		SignalManager.birds_list_changed.emit()
		print("Птица погибла в слоте: ", idx)


## Удаление птицы из списка игрока (смерть или продажа)
func remove_bird(bird: BirdResource):
	if my_birds.has(bird):
		var b_name = bird.bird_name # Сохраняем имя для некролога в логе
		my_birds.erase(bird)
		
		# Оповещаем UI, что нужно перерисовать сетку (убрать слот или очистить его)
		SignalManager.birds_list_changed.emit()
		
		# (Опционально) Оповещаем систему логов или звуков
		if SignalManager.has_signal("bird_died"):
			SignalManager.bird_died.emit(b_name)
		
		print("GameState: Птица ", b_name, " успешно удалена из реестра.")
