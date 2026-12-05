extends CharacterBody3D
const speed = 3
const jumpVelocity = 4
const gravity = 9.8
const sensitivity = 0.005
var pauseLoader = preload("res://UI/PauseMenu.tscn")
var _pauseMenu: CanvasLayer
var inMenu = false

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
		%PlayerCam.rotate_x(-event.relative.y * sensitivity)
		%PlayerCam.rotation.x = clamp(%PlayerCam.rotation.x, deg_to_rad(-80), deg_to_rad(88))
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
	if not is_on_floor():
		velocity.y -= gravity * _delta
	
	if Input.is_action_just_pressed("Jump") and is_on_floor():
		velocity.y = jumpVelocity
	
	var inputDir = Input.get_vector("Left","Right","Up","Down")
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
			if primaryEquipSlots[currentPrimarySlot] is Gun:
				%RightArm.play("Primary"+primaryEquipSlots[currentPrimarySlot].type+primaryEquipSlots[currentPrimarySlot].action)
				fireRaycast()
		if Input.is_action_just_pressed("CasterE"):
			%LeftArm.play("Cast")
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

func fireRaycast():
	# Force an immediate update if the camera moved this frame
	%CrosshairTargetRay.force_raycast_update()
	if %CrosshairTargetRay.is_colliding():
		var collider = %CrosshairTargetRay.get_collider()
		if collider.has_method("takeDamage"):
			collider.takeDamage(primaryEquipSlots[currentPrimarySlot]._shotDamage, collider)

func takeDamage(shotDamage: int, colliderHit: CollisionShape3D):
	pass

func equipItem(index: int):
	clearRightHand()
	if index == 0:
		currentPrimarySlot = index
	elif !SaveLoad.SaveData["Player Inventory"]["Weapon Slots"][index].is_empty():
		if SaveLoad.SaveData["Player Inventory"]["Weapon Slots"][index]["Item Type"] == "Gun":
			primaryEquipSlots[index] = Gun.new()
			for part in primaryEquipSlots[index].loadGun(SaveLoad.SaveData["Player Inventory"]["Weapon Slots"][index]):
				%RightHandSlot.add_child(part)
	currentPrimarySlot = index

func swapItem(index: int):
	if currentPrimarySlot != index:
		if index == 0:
			equipItem(index)
		elif !SaveLoad.SaveData["Player Inventory"]["Weapon Slots"][index].is_empty():
			equipItem(index)

func clearRightHand():
	for child in %RightHandSlot.get_children():
		child.queue_free()
