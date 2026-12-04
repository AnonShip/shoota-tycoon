class_name Item
extends Node3D

var _type = ""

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
