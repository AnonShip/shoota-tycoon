extends Node

const save_loc = "user://SaveFile.json"
var SaveData: Dictionary = {
	"Color" : "7fb8bb",
	"Player Inventory" : {
		"Weapon Slots" : {
			1 : {
				"Item Type": "Gun",
				"Grip" : "GripTester",
				"Upper" : "UpperTester",
				"Chamber" : "ChamberTester",
				"Barrel" : "BarrelTesterLong",
				"Shot Capacity" : 1
			},
			2 : {
				"Item Type": "Gun",
				"Grip" : "GripTester",
				"Upper" : "UpperTester",
				"Chamber" : "ChamberTester",
				"Barrel" : "BarrelTester",
				"Shot Capacity" : 1
			}
		}
	},
	"Stash Inventory" : {
		0 : {
			"Item Type": "Gun",
			"Grip" : "GripTester",
			"Upper" : "UpperTester",
			"Chamber" : "ChamberTester",
			"Barrel" : "BarrelTester",
			"Shot Capacity" : 1
		}
	}
}

func _save():
	var file = FileAccess.open(save_loc, FileAccess.WRITE)
	var json_string = JSON.stringify(SaveData, "\t")
	file.store_string(json_string)
	file.close()
	print("saved")

func _load():
	SaveData = JSON.parse_string(FileAccess.get_file_as_string(save_loc))
	print("Loaded from save data")
