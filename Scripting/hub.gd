extends Node3D

var pcloadr = preload("res://Entities/Living/Player/PlayerCharacter.tscn")

func _ready():
	var pc = pcloadr.instantiate()
	add_child(pc)
	%MovingWorldParts.play("MovingPiece")
