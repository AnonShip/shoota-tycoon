extends Node

const save_loc = "user://SaveFile.json"
var SaveData: Dictionary = {
	"Color" : "7fb8bb",
	"Weapon Slots" : {
			1 : {
			},
			2 : {
			}
		},
	"Ammo" : ["Empty"],
	"Stash Slots" : {
		0 : {
			"Parts" : {
				"Item Type": "Gun",
				"Grip" : "GripTester",
				"Upper" : "UpperTester",
				"Barrel" : "BarrelTester",
			},
			"Type" : "Gun",
			"Action" : "Break",
			"Shot Capacity" : 1,
			"Loaded Capacity" : 100,
			"Chambered" : true,
			"Ammo" : "AmmoTester"
		}
	},
	"Stash Ammo": [0,0,0]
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
	for key in SaveData["Weapon Slots"]:
		reInt[int(key)] = SaveData["Weapon Slots"][key]
	for key in reInt:
		SaveData["Weapon Slots"][key] = reInt[key]
		SaveData["Weapon Slots"].erase(str(key))
	reInt = {}
	for key in SaveData["Stash Slots"]:
		reInt[int(key)] = SaveData["Stash Slots"][key]
	for key in reInt:
		SaveData["Stash Slots"][key] = reInt[key]
		SaveData["Stash Slots"].erase(str(key))
