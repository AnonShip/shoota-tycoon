extends CharacterBody3D
const speed = 5.0
const jumpVelocity = 4
const gravity = 9.8
const sensitivity = 0.005

var hitPoint: Vector3 = Vector3.ZERO
var primaryEquipSlots: Dictionary
var currentPrimarySlot: int = 0

func _ready():
	Input.set_mouse_mode(Input.MOUSE_MODE_CAPTURED)
	primaryEquipSlots[0] = Item.new()
	primaryEquipSlots[0]._type = "Empty"
	primaryEquipSlots[1] = Gun.new()
	primaryEquipSlots[2] = Gun.new()
	equipItem(0)

func _unhandled_input(event):
	if event is InputEventMouseMotion:
		rotate_y(-event.relative.x * sensitivity)
		%PlayerCam.rotate_x(-event.relative.y * sensitivity)
		%PlayerCam.rotation.x = clamp(%PlayerCam.rotation.x, deg_to_rad(-80), deg_to_rad(88))
	if event.is_action_pressed("Esc"):
		Input.mouse_mode = Input.MOUSE_MODE_VISIBLE

func _physics_process(_delta: float) -> void:
	if not is_on_floor():
		velocity.y -= gravity * _delta
	
	if Input.is_action_just_pressed("Jump") and is_on_floor():
		velocity.y = jumpVelocity
	
	var inputDir = Input.get_vector("Left","Right","Up","Down")
	var direction = (transform.basis * Vector3(inputDir.x, 0,inputDir.y)).normalized()
	if is_on_floor():
		if direction:
			velocity.x = direction.x * speed
			velocity.z = direction.z * speed
		else:
			velocity.x = 0
			velocity.z = 0
	move_and_slide()
	if Input.is_action_just_pressed("Primary"):
		%RightArm.play("Primary"+primaryEquipSlots[currentPrimarySlot]._type+primaryEquipSlots[currentPrimarySlot]._action)
		fireRaycast()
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
	if currentPrimarySlot != index:
		for child in %RightHandSlot.get_children():
			child.queue_free()
		if primaryEquipSlots[index] is Gun:
			for part in primaryEquipSlots[index].loadGun(SaveLoad.SaveData["Player Inventory"]["Weapon Slots"][index]):
				%RightHandSlot.add_child(part)
		currentPrimarySlot = index
