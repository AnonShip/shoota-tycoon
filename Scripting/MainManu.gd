extends Control

func _on_new_game_pressed() -> void:
	SaveLoad._save()

func _on_load_game_pressed() -> void:
	SaveLoad._load()
