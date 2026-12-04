extends Node3D

var pcloadr = preload("res://Entities/Living/Player/PlayerCharacter.tscn")
var BaseSlotLoader = preload("res://Entities/Environmental/BaseSlot.tscn")

func _ready():
	var baseSloti = 0
	for StashSlot in SaveLoad.SaveData["Stash Inventory"]:
		var slot = BaseSlotLoader.instantiate()
		slot.SlotNumber = baseSloti
		get_node("BaseSlot"+str(baseSloti)).add_child(slot)
		baseSloti += 1
	var pc = pcloadr.instantiate()
	add_child(pc)
