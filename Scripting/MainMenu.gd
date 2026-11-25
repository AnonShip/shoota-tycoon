extends Control

func StartGame():
	get_tree().change_scene_to_file("res://Levels/Hub.tscn")

func _on_new_game_pressed() -> void:
	SaveLoad._save()
	StartGame()


func _on_load_game_pressed() -> void:
	SaveLoad._load()
	StartGame()
