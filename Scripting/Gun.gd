class_name Gun
extends "res://Scripting/Item.gd"

var action: String = ""
var grip: Node3D = null
var upper: Node3D = null
var barrel: Node3D = null
var chamber: Node3D = null

func loadGun(gunData: Dictionary) -> Array:
	var result = []
	var Grip = loadAsset("Grip",gunData["Grip"],true)
	grip = Grip
	grip.position = Vector3.ZERO
	result.append(grip)
	var Upper = loadAsset("Upper",gunData["Upper"],true)
	upper = Upper
	upper.position = Vector3.ZERO
	result.append(upper)
	var Barrel = loadAsset("Barrel",gunData["Barrel"],true)
	barrel = Barrel
	barrel.position = Vector3.ZERO
	result.append(barrel)
	var Chamber = loadAsset("Chamber",gunData["Chamber"],true)
	chamber = Chamber
	chamber.position = Vector3.ZERO
	result.append(chamber)
	return result
