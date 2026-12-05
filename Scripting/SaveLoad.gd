extends Node

const save_loc = "user://SaveFile.json"
var SaveData: Dictionary = {
	"Color" : "7fb8bb",
	"Player Inventory" : {
		"Weapon Slots" : {
			1 : {
			},
			2 : {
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

func Save():
	var file = FileAccess.open(save_loc, FileAccess.WRITE)
	var json_string = JSON.stringify(SaveData, "\t", false)
	file.store_string(json_string)
	file.close()

func Load():
	if FileAccess.file_exists(save_loc):
		SaveData = JSON.parse_string(FileAccess.get_file_as_string(save_loc))
	var reInt = {}
	for key in SaveData["Player Inventory"]["Weapon Slots"]:
		reInt[int(key)] = SaveData["Player Inventory"]["Weapon Slots"][key]
	for key in reInt:
		SaveData["Player Inventory"]["Weapon Slots"][key] = reInt[key]
		SaveData["Player Inventory"]["Weapon Slots"].erase(str(key))
	reInt = {}
	for key in SaveData["Stash Inventory"]:
		reInt[int(key)] = SaveData["Stash Inventory"][key]
	for key in reInt:
		SaveData["Stash Inventory"][key] = reInt[key]
		SaveData["Stash Inventory"].erase(str(key))
