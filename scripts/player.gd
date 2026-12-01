extends CharacterBody3D
const SPEED: float = 4.0
const RUN_SPEED: float = 7.0
var yaw := 0.0
var pitch := -0.22
var pivot := Node3D.new()
var arm := SpringArm3D.new()
var camera := Camera3D.new()
var avatar := Node3D.new()
var touch_directions: Dictionary = {}
var touch_jump := false
var enabled := false
var swimming := false

func _ready() -> void:
	var collider := CollisionShape3D.new()
	var cap := CapsuleShape3D.new()
	cap.radius = 0.32
	cap.height = 1.7
	collider.shape = cap
	collider.position.y = 0.85
	add_child(collider)
	add_child(avatar)
	# Abstract human proxy, no manufactured starter items; final model pending.
	var body := CapsuleMesh.new()
	body.radius = 0.28
	body.height = 1.05
	_part(body,Vector3(0,0.83,0),Color("9e765a"))
	var head := SphereMesh.new()
	head.radius = 0.24
	head.height = 0.48
	_part(head,Vector3(0,1.59,0),Color("a77e61"))
	var leg := CapsuleMesh.new()
	leg.radius = 0.11
	leg.height = 0.7
	_part(leg,Vector3(-0.15,0.38,0),Color("89634c"))
	_part(leg,Vector3(0.15,0.38,0),Color("89634c"))
	pivot.position.y = 1.45
	add_child(pivot)
	arm.spring_length = 4.8
	arm.margin = 0.2
	arm.add_excluded_object(get_rid())
	pivot.add_child(arm)
	arm.add_child(camera)
	camera.current = true
	camera.fov = 70
	camera.far = 210
	_update_camera()

func _part(mesh: Mesh,pos: Vector3,color: Color) -> void:
	var instance := MeshInstance3D.new()
	instance.mesh = mesh
	var material := StandardMaterial3D.new()
	material.albedo_color = color
	instance.material_override = material
	instance.position = pos
	avatar.add_child(instance)

func look(delta: Vector2) -> void:
	if not enabled: return
	yaw -= delta.x * 0.004
	pitch = clampf(pitch-delta.y*0.004,-1.1,0.45)
	_update_camera()

func _update_camera() -> void:
	pivot.rotation.y = yaw
	arm.rotation.x = pitch

func _unhandled_input(event: InputEvent) -> void:
	if not enabled: return
	if event is InputEventMouseMotion and Input.is_mouse_button_pressed(MOUSE_BUTTON_RIGHT):
		look(event.relative)
	elif event is InputEventScreenDrag and event.position.x > get_viewport().get_visible_rect().size.x * 0.45:
		look(event.relative)

func set_touch_direction(direction: Vector2, active: bool) -> void:
	if active and enabled:
		touch_directions[direction] = true
	else:
		touch_directions.erase(direction)

func _notification(what: int) -> void:
	if what == NOTIFICATION_APPLICATION_FOCUS_OUT or what == NOTIFICATION_APPLICATION_PAUSED:
		touch_directions.clear()
		touch_jump = false

func _physics_process(delta: float) -> void:
	if not enabled: return
	var move := Input.get_vector("move_left","move_right","move_forward","move_back")
	for direction in touch_directions:
		move += Vector2(direction)
	move = move.limit_length(1.0)
	var dir := Vector3(move.x,0,move.y).rotated(Vector3.UP,yaw)
	var speed := RUN_SPEED if Input.is_action_pressed("run") else SPEED
	swimming = global_position.y < -0.55
	if swimming: speed *= 0.55
	velocity.x = dir.x * speed
	velocity.z = dir.z * speed
	var jump := Input.is_action_just_pressed("jump") or touch_jump
	touch_jump = false
	if swimming:
		velocity.y = clampf((-0.55-global_position.y)*3.0,-2.0,3.0)
	elif not is_on_floor():
		velocity.y -= 9.8*delta
	elif jump:
		velocity.y = 4.3
	else:
		velocity.y = 0.0
	if dir.length_squared() > 0.01:
		avatar.rotation.y = atan2(dir.x,dir.z)
	move_and_slide()
