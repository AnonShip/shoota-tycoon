extends CharacterBody3D

var aimPoint: Vector3 = Vector3.ZERO
var primaryEquipSlots: Dictionary
var currentPrimarySlot: int = 0

func _ready():
	primaryEquipSlots[0] = Item.new()
	primaryEquipSlots[0]._type = "Empty"
	equipItem(0)
	var testerGun = Gun.new()
	testerGun._type = "Gun"
	testerGun._action = "Break"
	primaryEquipSlots[currentPrimarySlot + 1] = testerGun
	%RightArm.play("ADSStart")

func _physics_process(_delta: float) -> void:
	if %CrosshairTargetRay.is_colliding():
		# Target found: place the point at the exact collision spot
		aimPoint = %CrosshairTargetRay.get_collision_point()
	else:
		# Nothing hit: place the point at the max distance in front of the camera
		aimPoint = to_global(%CrosshairTargetRay.target_position)
	if primaryEquipSlots[currentPrimarySlot]._type == "Gun":
		%LowerArmRight.look_at(aimPoint)
	if Input.is_action_just_pressed("Primary"):
		%RightArm.play(""+primaryEquipSlots[currentPrimarySlot].type)
		pass
	if Input.is_action_just_pressed("CasterE"):
		%LeftArm.play("Cast")
	if Input.is_action_just_pressed("EquipEmpty"):
		if currentPrimarySlot != 0:
			equipItem(0)
	if Input.is_action_just_pressed("Equip1"):
		if currentPrimarySlot != 1:
			equipItem(1)
	if Input.is_action_just_pressed("Equip2"):
		if currentPrimarySlot != 2:
			equipItem(2)

func equipItem(index: int):
	if primaryEquipSlots.has(index) and currentPrimarySlot != index:
		%RightHandSlot.remove_child(primaryEquipSlots[currentPrimarySlot])
		if primaryEquipSlots[index]._type == "Gun":
			var Grip = loadAsset("Grip","GripTester",true)
			primaryEquipSlots[index].add_child(Grip)
			Grip.position = Vector3.ZERO
			var Upper = loadAsset("Upper","UpperTester",true)
			primaryEquipSlots[index].add_child(Upper)
			Upper.position = Vector3.ZERO
			var Barrel = loadAsset("Barrel","BarrelTester",true)
			primaryEquipSlots[index].add_child(Barrel)
			Barrel.position = Vector3.ZERO
			var Chamber = loadAsset("Chamber","ChamberTester",true)
			primaryEquipSlots[index].add_child(Chamber)
			Chamber.position = Vector3.ZERO
		%RightHandSlot.add_child(primaryEquipSlots[index])
		currentPrimarySlot = index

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
