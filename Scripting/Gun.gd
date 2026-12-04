class_name Gun
extends "res://Scripting/Item.gd"

var _action: String = ""
var _grip: Node3D = null
var _upper: Node3D = null
var _barrel: Node3D = null
var _chamber: Node3D = null

func loadGun(gunData: Dictionary) -> Array:
	var result = []
	var Grip = loadAsset("Grip",gunData["Grip"],true)
	_grip = Grip
	_grip.position = Vector3.ZERO
	result.append(_grip)
	var Upper = loadAsset("Upper",gunData["Upper"],true)
	_upper = Upper
	_upper.position = Vector3.ZERO
	result.append(_upper)
	var Barrel = loadAsset("Barrel",gunData["Barrel"],true)
	_barrel = Barrel
	_barrel.position = Vector3.ZERO
	result.append(_barrel)
	var Chamber = loadAsset("Chamber",gunData["Chamber"],true)
	_chamber = Chamber
	_chamber.position = Vector3.ZERO
	result.append(_chamber)
	return result
