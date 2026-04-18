extends Node

var gold: int = 150:
	set(v): gold = max(0, v); SignalManager.gold_changed.emit(gold)

var resources = {
	"grain": 10,
	"meat": 5,
	"potion": 2
}:
	set(v): resources = v; SignalManager.resources_list_changed.emit()

var is_night: bool = false:
	set(v): is_night = v; SignalManager.time_changed.emit(is_night)

var my_birds: Array[BirdResource] = []:
	set(v): my_birds = v; SignalManager.birds_list_changed.emit()

func add_bird(bird: BirdResource):
	my_birds.append(bird)
	SignalManager.birds_list_changed.emit()

func change_resource(type: String, amount: int):
	if resources.has(type):
		resources[type] = max(0, resources[type] + amount)
		SignalManager.resources_list_changed.emit()
