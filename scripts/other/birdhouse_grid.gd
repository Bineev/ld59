extends GridContainer

@export var slot_scene: PackedScene = preload("res://scenes/bird_slot.tscn")
var is_refreshing = false

func _ready():
	# Настраиваем сетку согласно DataManager
	columns = DataManager.BIRDHOUSE_COLUMNS
	
	# Центрирование или выравнивание внутри MarginContainer (обычно по умолчанию Top Left)
	# Если сетка "схлопывается", проверь этот параметр:
	size_flags_horizontal = SIZE_SHRINK_BEGIN
	size_flags_vertical = SIZE_SHRINK_BEGIN
	# Подписываемся на события
	SignalManager.birds_list_changed.connect(refresh_birds)
	
	# Ждем кадр для инициализации и рисуем
	await get_tree().process_frame
	refresh_birds()


func refresh_birds():
	if is_refreshing: return # Защита от рекурсии
	is_refreshing = true
	
	# 1. Очистка старых нод
	for child in get_children():
		# Переименовываем, чтобы они не мешали поиску по Unique Names, 
		# пока ждут удаления в конце кадра
		child.name = "DELETING_" + child.name 
		child.queue_free() 
	
	# 2. Отрисовка
	for i in range(GameState.my_birds.size()):
		var slot = slot_scene.instantiate()
		add_child(slot)
		slot.slot_index = i
		slot.set_bird(GameState.my_birds[i])
	
	is_refreshing = false
