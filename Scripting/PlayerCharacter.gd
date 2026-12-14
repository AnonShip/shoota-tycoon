extends CharacterBody3D

const speed = 3
const jumpVelocity = 4
const gravity = 9.8
const sensitivity = 0.005
var pauseLoader = preload("res://UI/PauseMenu.tscn")
var _pauseMenu: CanvasLayer
var inMenu = false

var standState = "Up"
var standSize = 2.3
var standHeight = 1.15
var crouchSize = 1.6
var crouchHeight = .8

var hitPoint: Vector3 = Vector3.ZERO
var primaryEquipSlots = {0:{},1:{},2:{}}
var currentPrimarySlot: int = 0

func _ready():
	_pauseMenu = pauseLoader.instantiate()
	Input.set_mouse_mode(Input.MOUSE_MODE_CAPTURED)
	equipItem(0)

func _unhandled_input(event):
	if event is InputEventMouseMotion:
		rotate_y(-event.relative.x * sensitivity)
		%CameraPivot.rotate_x(-event.relative.y * sensitivity)
		%CameraPivot.rotation.x = clamp(%CameraPivot.rotation.x, deg_to_rad(-80), deg_to_rad(88))
	if event.is_action_pressed("Esc"):
		if !inMenu:
			Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
			inMenu = true
			get_tree().current_scene.add_child(_pauseMenu)
		elif inMenu:
			Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
			inMenu = false
			get_tree().current_scene.remove_child(_pauseMenu)

func _physics_process(_delta: float) -> void:
	var targetSize: float =  crouchSize if Input.is_action_pressed("Crouch") else standSize
	var targetHeight: float = crouchHeight if Input.is_action_pressed("Crouch") else standHeight
	if targetHeight != %BodyCollision.shape.height:
		standState = "Down" if Input.is_action_pressed("Crouch") else "Up"
		%BodyCollision.shape.height = lerp(%BodyCollision.shape.height, targetSize, 30 * _delta)
		%BodyCollision.position.y = lerp(%BodyCollision.position.y, targetHeight * 0.5, 30 * _delta)
	if not is_on_floor():
		velocity.y -= gravity * _delta
	if Input.is_action_just_pressed("Jump") and is_on_floor():
		velocity.y = jumpVelocity
	
	var inputDir = Input.get_vector("Left","Right","Up","Down")
	var walkDir = ""
	if inputDir.y != 0:
		walkDir = "Forward" if inputDir.y < 0 else "Backward"
		if walkDir == "Forward":
			%Hips.rotation.y = 45 if inputDir.x < 0 else (-45 if inputDir.x > 0 else 0)
		if walkDir == "Backward":
			%Hips.rotation.y = -45 if inputDir.x < 0 else (45 if inputDir.x > 0 else 0)
		%Legs.play("Walk"+walkDir+standState)
	elif inputDir.x != 0:
		%Hips.rotation.y = 0
		walkDir = "Left" if inputDir.x < 0 else "Right"
		%Legs.play("Walk"+walkDir+standState)
	else:
		%Legs.play("Idle"+ standState)
	var direction = (transform.basis * Vector3(inputDir.x, 0,inputDir.y)).normalized()
	if is_on_floor():
		if direction:
			if Input.is_action_pressed("Dash"):
				velocity.x = direction.x * (speed + 2)
				velocity.z = direction.z * (speed + 2)
			else:
				velocity.x = direction.x * speed
				velocity.z = direction.z * speed
		else:
			velocity.x = 0
			velocity.z = 0
	move_and_slide()
	if !inMenu:
		if Input.is_action_just_pressed("Primary"):
			if primaryEquipSlots[currentPrimarySlot] is Gun and int(SaveLoad.SaveData["Weapon Slots"][currentPrimarySlot]["Loaded Capacity"]) >= (100.0/int(SaveLoad.SaveData["Weapon Slots"][currentPrimarySlot]["Shot Capacity"])) and SaveLoad.SaveData["Weapon Slots"][currentPrimarySlot]["Chambered"]:
				%PrimaryArm.play("Primary"+rightHandAnimTarget())
		if Input.is_action_just_pressed("CasterE"):
			%CasterArm.play("Cast")
		if Input.is_action_just_pressed("Reload"):
			if primaryEquipSlots[currentPrimarySlot] is Gun:
				if int(SaveLoad.SaveData["Weapon Slots"][currentPrimarySlot]["Loaded Capacity"]) != 100:
					if (primaryEquipSlots[currentPrimarySlot].ammo == null or primaryEquipSlots[currentPrimarySlot].ammo.get_child_count() == 0) and hasChargedAmmo():
						%PrimaryArm.play("Chamber" + rightHandAnimTarget())
					elif primaryEquipSlots[currentPrimarySlot].ammo != null and primaryEquipSlots[currentPrimarySlot].ammo.get_child_count() > 0:
							%PrimaryArm.play("Reload" + rightHandAnimTarget())
		if Input.is_action_just_pressed("EquipEmpty"):
			if currentPrimarySlot != 0:
				swapItem(0)
		if Input.is_action_just_pressed("Equip1"):
			if currentPrimarySlot != 1:
				swapItem(1)
		if Input.is_action_just_pressed("Equip2"):
			if currentPrimarySlot != 2:
				swapItem(2)
		if Input.is_action_just_pressed("Interact"):
			%CrosshairTargetRay.force_raycast_update()
			if %CrosshairTargetRay.is_colliding():
				var collider = %CrosshairTargetRay.get_collider()
				if collider.has_method("interact"):
					collider.interact()
				elif collider.get_parent().has_method("swap"):
					var newSlot = collider.get_parent().swap(currentPrimarySlot)
					equipItem(newSlot)

func equipItem(index: int):
	clearRightHand()
	currentPrimarySlot = index
	if index != 0 and !SaveLoad.SaveData["Weapon Slots"][index].is_empty():
		if SaveLoad.SaveData["Weapon Slots"][index]["Type"] == "Gun":
			primaryEquipSlots[index] = Gun.new()
			for part in primaryEquipSlots[index].generateGun(SaveLoad.SaveData["Weapon Slots"][index]):
				%RightHandSlot.add_child(part)
				primaryEquipSlots[index]

func swapItem(index: int):
	if currentPrimarySlot != index:
		if index == 0:
			equipItem(index)
		elif !SaveLoad.SaveData["Weapon Slots"][index].is_empty():
			equipItem(index)

func fireGun():
	var mathHolder = float(SaveLoad.SaveData["Weapon Slots"][currentPrimarySlot]["Loaded Capacity"]) - (100/float(SaveLoad.SaveData["Weapon Slots"][currentPrimarySlot]["Shot Capacity"]))
	SaveLoad.SaveData["Weapon Slots"][currentPrimarySlot]["Loaded Capacity"] = str(mathHolder)
	%CrosshairTargetRay.force_raycast_update()
	if %CrosshairTargetRay.is_colliding():
		var collider = %CrosshairTargetRay.get_collider()
		if collider.has_method("takeDamage"):
			collider.takeDamage(primaryEquipSlots[currentPrimarySlot]._shotDamage, collider)

func unloadGun():
	if SaveLoad.SaveData["Weapon Slots"][currentPrimarySlot]["Loaded Capacity"] != "Empty":
		SaveLoad.SaveData["Ammo"].append(SaveLoad.SaveData["Weapon Slots"][currentPrimarySlot]["Loaded Capacity"])
		SaveLoad.SaveData["Weapon Slots"][currentPrimarySlot]["Loaded Capacity"] = "Empty"
	if primaryEquipSlots[currentPrimarySlot].ammo != null:
		if primaryEquipSlots[currentPrimarySlot].ammo.get_child_count() > 0:
			for child in primaryEquipSlots[currentPrimarySlot].ammo.get_children():
				child.queue_free()
	SaveLoad.SaveData["Weapon Slots"][currentPrimarySlot]["Chambered"] = false

func loadGun():
	SaveLoad.SaveData["Weapon Slots"][currentPrimarySlot]["Loaded Capacity"] = SaveLoad.SaveData["Ammo"].pop_front()
	primaryEquipSlots[currentPrimarySlot].ammo = primaryEquipSlots[currentPrimarySlot].loadAsset("Ammo","AmmoTester",true)
	primaryEquipSlots[currentPrimarySlot].ammo.position = Vector3.ZERO
	%RightHandSlot.add_child(primaryEquipSlots[currentPrimarySlot].ammo)

func chamberStart():
	%PrimaryArm.stop()
	for ammo in SaveLoad.SaveData["Ammo"]:
		if int(ammo) > 0:
			%PrimaryArm.play("Chamber" + rightHandAnimTarget())

func chamberGun():
	SaveLoad.SaveData["Weapon Slots"][currentPrimarySlot]["Chambered"] = true

func hasChargedAmmo() -> bool:
	for ammo in SaveLoad.SaveData["Ammo"]:
		if int(ammo) == 100:
			return true
	return false

func clearRightHand():
	for child in %RightHandSlot.get_children():
		child.queue_free()

func rightHandAnimTarget() -> String:
	var result = primaryEquipSlots[currentPrimarySlot].type+primaryEquipSlots[currentPrimarySlot].action+primaryEquipSlots[currentPrimarySlot].barrel.get("metadata/Length")
	return result

func pullAmmo():
	var emptyFound = false
	for ammo in SaveLoad.SaveData["Ammo"]:
		if int(ammo) == 0 or int(ammo) < 100:
			emptyFound = true
			var item = Item.new()
			var ammoInst = item.loadAsset("Ammo","AmmoTester",true)
			%LeftHandSlot.add_child(ammoInst)
	if !emptyFound:
		%PrimaryArm.stop()
		%PrimaryArm.play("RESET")

func returnAmmo():
	for child in %LeftHandSlot.get_children():
		child.queue_free()

func chargeAmmo():
	var index = 0
	for ammo in SaveLoad.SaveData["Ammo"]:
		if int(ammo) < 100:
			SaveLoad.SaveData["Ammo"][index] = "100"
		else:
			index += 1

func takeDamage(shotDamage: int, colliderHit: CollisionShape3D):
	pass
