extends CharacterBody3D

func _ready():
	var testerGun = Gun.new()
	testerGun.initialize()
	print(testerGun.type)
	equipItem(testerGun)
	%RightHandSlot.add_child(testerGun)

func equipItem(item: Node3D):
	if item.type == "Gun":
		var Grip = loadAsset("Grip","GripTester",true)
		item.add_child(Grip)
		Grip.position = Vector3.ZERO
		var Upper = loadAsset("Upper","UpperTester",true)
		item.add_child(Upper)
		Upper.position = Vector3.ZERO
		var Barrel = loadAsset("Barrel","BarrelTester",true)
		item.add_child(Barrel)
		Barrel.position = Vector3.ZERO
		var Chamber = loadAsset("Chamber","ChamberTester",true)
		item.add_child(Chamber)
		Chamber.position = Vector3.ZERO
	

func loadAsset(assetType: String, assetName: String, gunTog:bool) -> Node3D:
	if gunTog == true:
		var path: String = "res://GunParts/" + assetType+ "/" +assetName +".tscn"
		var packed_scene: PackedScene = load(path)
		var instance: Node = packed_scene.instantiate()
		return instance
	else:
		var path: String = "res://Assets/" + assetType+ "/" +assetName +".tscn"
		var packed_scene: PackedScene = load(path)
		var instance: Node = packed_scene.instantiate()
		return instance
