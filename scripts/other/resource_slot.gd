extends TextureRect

@export var resource_type: DataManager.ResourceType = DataManager.ResourceType.GRAIN

# Твоя переменная с уникальным именем
@onready var count_label: Label = %CountLabel 

func _ready() -> void:
	# Убеждаемся, что пиксели будут четкими
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	
	# Подписываемся на обновления
	SignalManager.resources_list_changed.connect(update_ui)
	
	# Первичная отрисовка
	update_ui()

func update_ui() -> void:
	# 1. Обновляем количество
	var count = GameState.resources.get(resource_type, 0)
	count_label.text = str(count)
	
	# 2. Устанавливаем текстуру напрямую из DataManager
	texture = DataManager.RESOURCE_ICONS[resource_type]
	
	# 3. Визуальный отклик: если 0, то иконка тускнеет
	modulate.a = 1.0 if count > 0 else 0.4

func _get_drag_data(_at_position: Vector2):
	if GameState.resources.get(resource_type, 0) <= 0:
		return null
	
	# Центрированное превью для Drag-and-Drop
	var preview_container = Control.new()
	var preview = TextureRect.new()
	preview.texture = texture
	preview.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	preview.custom_minimum_size = Vector2(16, 16)
	preview.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	
	# Центрируем (половина от 16x16)
	preview.position = Vector2(-8, -8)
	
	preview_container.add_child(preview)
	set_drag_preview(preview_container)
	
	return {"type": "resource", "id": resource_type}
