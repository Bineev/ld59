extends Node
signal gold_changed(new_amount)
signal reputation_changed(new_value)
signal birds_list_changed
signal orders_list_changed
signal resources_list_changed # Новый сигнал
signal time_changed(is_night)
signal mission_started(bird, order)
signal mission_finished(result_data)
