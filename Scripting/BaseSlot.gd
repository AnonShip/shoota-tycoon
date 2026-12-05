extends Node3D
@export var SlotNumber: int

func _ready():
	if !SaveLoad.SaveData["Stash Slots"][SlotNumber].is_empty():
		generateGun()

func swap(PCSlot: int) -> int:
	if PCSlot == 0:
		if SaveLoad.SaveData["Weapon Slots"][1].is_empty():
			PCSlot = 1
		elif SaveLoad.SaveData["Weapon Slots"][2].is_empty():
			PCSlot = 2
		else:
			return PCSlot
	var slotImport = SaveLoad.SaveData["Weapon Slots"][PCSlot]
	SaveLoad.SaveData["Weapon Slots"][PCSlot] = SaveLoad.SaveData["Stash Slots"][SlotNumber]
	SaveLoad.SaveData["Stash Slots"][SlotNumber] = slotImport
	generateGun()
	return PCSlot

func generateGun():
	for child in get_node("WeaponSlot").get_children():
		child.queue_free()
	var gun = Gun.new()
	if !SaveLoad.SaveData["Stash Slots"].values()[SlotNumber].is_empty():
		for part in gun.generateGun(SaveLoad.SaveData["Stash Slots"].values()[SlotNumber]):
			get_node("WeaponSlot").add_child(part)
