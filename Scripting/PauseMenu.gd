extends CanvasLayer

func _ready():
	%QuitGame.pressed.connect(quit)

func quit():
	SaveLoad.Save()
	get_tree().quit()
