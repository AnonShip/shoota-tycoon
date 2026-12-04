extends Node3D
var SlotNumber: int

func _ready():
	if SaveLoad.SaveData["Stash Inventory"].has(SlotNumber):
		if SaveLoad.SaveData["Stash Inventory"][SlotNumber]["Item Type"] == "Gun":
			var gun = Gun.new()
			for part in gun.loadGun(SaveLoad.SaveData["Stash Inventory"][SlotNumber]):
				get_node("WeaponSlot").add_child(part)
		else:
			var item = Item.new()
			get_node("WeaponSlot").add_child(item)
		
