class_name Gun
extends "res://Scripting/Item.gd"

var grip: MeshInstance3D = null
var upper: MeshInstance3D = null
var barrel: MeshInstance3D = null
var chamber: MeshInstance3D = null

func initialize():
	type = "Gun"
