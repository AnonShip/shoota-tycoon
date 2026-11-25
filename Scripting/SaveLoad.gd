extends Node

const save_loc = "user://SaveFile.json"
var contents_to_save: Dictionary = {
	"Color" : "7fb8bb",
	"Player Inventory" : {
		"Weaon Slots" : {
			0 : {
				"Grip" : "GripName",
				"Chamber" : "ChamberName",
				"Barrel" : "BarrelName",
				"Shot Capacity" : 1
			}
		}
	},
	"Stash Inventory" : {
		"Weapon Slots" : {
			0 : {
				"Grip" : "GripName",
				"Chamber" : "ChamberName",
				"Barrel" : "BarrelName",
				"Shot Capacity" : 1
			}
		}
	}
}

func _save():
	var file = FileAccess.open(save_loc, FileAccess.WRITE)
	file.store_var(contents_to_save.duplicate())
	file.close()
	print("saved")

func _load():
	var file = FileAccess.open(save_loc, FileAccess.READ)
	var data = file.get_var()
	file.close()
	
	var save_data = data.duplicate()
	contents_to_save = save_data
	print("Loaded from save data")
