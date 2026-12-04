extends Node3D
var SlotNumber: int

func _ready():
	if SaveLoad.SaveData["Stash Inventory"][SlotNumber]["Item Type"] == "Gun":
		loadGun()
	else:
		var item = Item.new()
		get_node("WeaponSlot").add_child(item)

func swap(PCSlot: int):
	if PCSlot == 0:
		if SaveLoad.SaveData["Player Inventory"]["Weapon Slots"][1].is_empty():
			PCSlot = 1
		elif SaveLoad.SaveData["Player Inventory"]["Weapon Slots"][2].is_empty():
			PCSlot = 2
	var slotImport = SaveLoad.SaveData["Player Inventory"]["Weapon Slots"][PCSlot]
	SaveLoad.SaveData["Player Inventory"]["Weapon Slots"][PCSlot] = SaveLoad.SaveData["Stash Inventory"][SlotNumber]
	SaveLoad.SaveData["Stash Inventory"][SlotNumber] = slotImport
	loadGun()

func loadGun():
	for child in get_node("WeaponSlot").get_children():
		child.queue_free()
	var gun = Gun.new()
	if !SaveLoad.SaveData["Stash Inventory"][SlotNumber].is_empty():
		for part in gun.loadGun(SaveLoad.SaveData["Stash Inventory"][SlotNumber]):
			get_node("WeaponSlot").add_child(part)
