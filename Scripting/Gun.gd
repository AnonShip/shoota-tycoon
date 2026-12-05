class_name Gun
extends "res://Scripting/Item.gd"

var action: String
var chambered: bool

var grip: Node3D = null
var upper: Node3D = null
var barrel: Node3D = null
var ammo: Node3D = null

func generateGun(gunData: Dictionary) -> Array:
	type = "Gun"
	var result = []
	var Grip = loadAsset("Grip",gunData["Parts"]["Grip"],true)
	grip = Grip
	grip.position = Vector3.ZERO
	result.append(grip)
	var Upper = loadAsset("Upper",gunData["Parts"]["Upper"],true)
	upper = Upper
	upper.position = Vector3.ZERO
	action = gunData["Action"]
	chambered = gunData["Chambered"]
	result.append(upper)
	var Barrel = loadAsset("Barrel",gunData["Parts"]["Barrel"],true)
	barrel = Barrel
	barrel.position = Vector3.ZERO
	result.append(barrel)
	if chambered:
		var Ammo = loadAsset("Ammo","AmmoTester",true)
		ammo = Ammo
		ammo.position = Vector3.ZERO
		result.append(ammo)
	return result
