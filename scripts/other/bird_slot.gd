extends PanelContainer

@onready var bird_icon: TextureRect = %BirdIcon
@onready var province_seal: TextureRect = %ProvinceSeal
@onready var gender_icon: TextureRect = %GenderIcon
@onready var status_icon: TextureRect = %StatusIcon
@onready var health_bar: ProgressBar = %HealthBar
@onready var stamina_bar: ProgressBar = %StaminaBar
@onready var perk_container: HBoxContainer = %PerkContainer
@onready var content: Control = $MarginContainer/Content

var bird_data: BirdResource

func set_bird(new_bird: BirdResource):
	bird_data = new_bird
	if bird_data:
		# 1. Грейд (фон)
		var style = get_theme_stylebox("panel").duplicate() as StyleBoxFlat
		style.bg_color = DataManager.GRADE_DATA[bird_data.grade]["color"]
		style.bg_color.a = 0.3 # Полупрозрачный фон для пиксель-арта
		add_theme_stylebox_override("panel", style)
		
		# 2. Иконки
		bird_icon.texture = bird_data.icon
		province_seal.texture = DataManager.PROVINCE_DATA[bird_data.home_province]["seal"]
		gender_icon.texture = DataManager.GENDER_ICONS[bird_data.gender]
		
		# 3. Травма
		if bird_data.is_injured:
			status_icon.texture = DataManager.STATUS_ICONS["injured"]
			status_icon.show()
			bird_icon.self_modulate = Color(0.6, 0.8, 0.6) # Болезненный вид
		else:
			status_icon.hide()
			bird_icon.self_modulate = Color.WHITE
			
		# 4. Бары
		health_bar.value = bird_data.health
		stamina_bar.value = bird_data.stamina
		
		# 5. Перки
		_update_perks()
		
		# Состояние занятости
		modulate.a = 0.5 if bird_data.is_busy else 1.0
		content.show()
	else:
		content.hide()
		add_theme_stylebox_override("panel", null)

func _update_perks():
	for c in perk_container.get_children(): c.queue_free()
	for p_id in bird_data.perks:
		if p_id == DataManager.Perk.NONE: continue
		var p_rect = TextureRect.new()
		p_rect.texture = DataManager.PERK_DATA[p_id]["icon"]
		p_rect.custom_minimum_size = Vector2(10, 10)
		p_rect.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		perk_container.add_child(p_rect)
