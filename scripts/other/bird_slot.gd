extends PanelContainer

# Ссылки на узлы (используем уникальные имена %)
@onready var bird_icon: TextureRect = %BirdIcon
@onready var province_seal: TextureRect = %ProvinceSeal
@onready var gender_icon: TextureRect = %GenderIcon
@onready var status_icon: TextureRect = %StatusIcon
@onready var health_bar: ProgressBar = %HealthBar
@onready var stamina_bar: ProgressBar = %StaminaBar
@onready var perk_container: HBoxContainer = %PerkContainer
@onready var content: Control = %Content
@onready var bars: Control = %Bars

var bird_data: BirdResource
var slot_index: int = -1 # Устанавливается при создании в BirdhouseManager


func _process(_delta):
	# Если птицы нет, ВООБЩЕ ничего не делаем с барами
	if bird_data == null:
		return
	
	# Обновляем только если контент виден
	if content.visible:
		health_bar.value = bird_data.health
		stamina_bar.value = bird_data.stamina

func set_bird(new_bird: BirdResource):
	bird_data = new_bird
	
	if bird_data:
		# 1. Настройка стиля грейда (Безопасно)
		content.show()
		bars.show()
		_update_grade_visual()
		
		# 2. Базовые иконки
		bird_icon.texture = bird_data.icon
		province_seal.texture = DataManager.PROVINCE_DATA[bird_data.home_province]["seal"]
		gender_icon.texture = DataManager.GENDER_ICONS[bird_data.gender]
		# Обновляем статы сразу, чтобы бары не "прыгали"
		health_bar.value = bird_data.health
		stamina_bar.value = bird_data.stamina
		
		# 3. Состояние болезни
		if bird_data.is_injured:
			status_icon.texture = DataManager.STATUS_ICONS["injured"]
			status_icon.show()
			bird_icon.self_modulate = Color(0.7, 0.9, 0.7) # Болезненный вид
		else:
			status_icon.hide()
			bird_icon.self_modulate = Color.WHITE
		
		# 4. Перки
		_update_perks()
		
		# Визуальное состояние занятости (в полете)
		modulate.a = 0.5 if bird_data.is_busy else 1.0
		content.show()
	else:
		print("Слот пуст. Скрываю bars: ", bars.name) # Проверка в консоли
		bars.hide()
		content.hide()
		remove_theme_stylebox_override("panel")

func _update_grade_visual():
	var style: StyleBoxFlat
	# Если стиль уже переопределен — дублируем, если нет — создаем новый
	if has_theme_stylebox_override("panel"):
		style = get_theme_stylebox("panel").duplicate()
	else:
		style = StyleBoxFlat.new()
		# Добавляем небольшую рамку для пиксель-арта
		style.set_border_width_all(1)
	
	style.bg_color = DataManager.GRADE_DATA[bird_data.grade]["color"]
	style.bg_color.a = 0.3 # Прозрачность фона
	style.border_color = style.bg_color.lightened(0.2)
	add_theme_stylebox_override("panel", style)

func _update_perks():
	for c in perk_container.get_children(): c.queue_free()
	for p_id in bird_data.perks:
		if p_id == DataManager.Perk.NONE: continue
		var p_rect = TextureRect.new()
		p_rect.texture = DataManager.PERK_DATA[p_id]["icon"]
		p_rect.custom_minimum_size = Vector2(10, 10)
		p_rect.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		perk_container.add_child(p_rect)

# --- Drag and Drop ---

func _get_drag_data(_at_position):
	if not bird_data or bird_data.is_busy: return null
	
	# 1. Создаем контейнер-обертку для центрирования
	var preview_container = Control.new()
	
	# 2. Создаем саму иконку
	var preview = TextureRect.new()
	preview.texture = bird_icon.texture
	preview.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	preview.custom_minimum_size = Vector2(48, 48)
	preview.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	
	# 3. Смещаем иконку так, чтобы центр был в (0,0)
	# (Половина размера иконки: 48 / 2 = 24)
	preview.position = Vector2(-24, -24)
	
	# Собираем иерархию
	preview_container.add_child(preview)
	set_drag_preview(preview_container)
	
	# 2. СКРЫВАЕМ всё в текущем слоте, пока идет перенос
	content.modulate.a = 0.0
	bars.modulate.a = 0.0 # Теперь и полоски исчезнут
	return bird_data


func _can_drop_data(_at_position, data):
	# Принимаем птиц для обмена
	print("tuta")
	
	if data is BirdResource:
		return true
	# Принимаем ресурсы для лечения
	if data is Dictionary and data.get("type") == "resource":
		return _can_use_resource(data["id"])
	return false

func _drop_data(_at_position, data):
	if data is BirdResource:
		_swap_birds(data)
	elif data is Dictionary and data.get("type") == "resource":
		_apply_resource(data["id"])

# --- Логика взаимодействия ---

func _can_use_resource(res_id: DataManager.ResourceType) -> bool:
	if not bird_data or bird_data.is_busy: return false
	
	match res_id:
		DataManager.ResourceType.GRAIN: 
			return bird_data.type == DataManager.BirdType.DOVE and bird_data.health < 100
		DataManager.ResourceType.MEAT: 
			return bird_data.type in [DataManager.BirdType.RAVEN, DataManager.BirdType.OWL] and bird_data.health < 100
		DataManager.ResourceType.POTION: 
			return bird_data.is_injured or bird_data.health < 100
	return false


func _apply_resource(res_id: DataManager.ResourceType):
	# 1. Получаем значение исцеления из справочника
	var heal_val = DataManager.REPAIR_VALUES.get(res_id, 0.0)
	
	# 2. Применяем исцеление
	bird_data.health += heal_val
	
	# 3. Специфическая логика для зелья (лечит травму/болезнь)
	if res_id == DataManager.ResourceType.POTION:
		bird_data.is_injured = false
		# Опционально: зелье может восстанавливать немного выносливости
		bird_data.stamina += 20.0 
	
	# 4. Списываем ресурс из глобального состояния
	GameState.change_resource(res_id, -1)
	
	# 5. Визуальный фидбек: вспышка иконки птицы
	var tween = create_tween()
	# Делаем иконку ярче на мгновение
	tween.tween_property(bird_icon, "self_modulate", Color(2, 2, 2), 0.1)
	tween.tween_property(bird_icon, "self_modulate", Color.WHITE, 0.1)
	
	print("Ресурс ", res_id, " применен к ", bird_data.bird_name)

func _swap_birds(dragged_bird: BirdResource):
	var my_birds = GameState.my_birds
	
	# 1. Находим старый индекс птицы в массиве
	var old_idx = my_birds.find(dragged_bird)
	
	# Если птица не найдена (странно, но для безопасности) 
	# или мы бросаем птицу саму в себя
	if old_idx == -1 or old_idx == slot_index:
		return

	# 2. Сохраняем то, что сейчас находится в этой ячейке (птица или null)
	var target_content = my_birds[slot_index]
	
	# 3. Производим обмен в массиве GameState
	my_birds[slot_index] = dragged_bird
	my_birds[old_idx] = target_content
	
	# 4. ВАЖНО: Эмитим сигнал один раз, чтобы перерисовать птичник
	SignalManager.birds_list_changed.emit()


func _notification(what):
	if what == NOTIFICATION_DRAG_END:
		# Если в этом слоте была птица и её контент скрыт — возвращаем видимость
		if bird_data and content:
			content.modulate.a = 1.0
			bars.modulate.a = 1.0
