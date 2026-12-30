extends CharacterBody3D

@export var move_speed := 7.0
@export var jump_velocity := 7.0
var gravity := 20.0
var camera_pivot: Node3D
var camera: Camera3D

func _ready() -> void:
	_build_avatar()
	camera_pivot = Node3D.new()
	camera_pivot.position = Vector3(0, 2.0, 0)
	add_child(camera_pivot)
	camera = Camera3D.new()
	camera.position = Vector3(0, 2.4, 6.5)
	camera.rotation_degrees.x = -12
	camera.current = true
	camera_pivot.add_child(camera)
	if not OS.has_feature("mobile"):
		Input.mouse_mode = Input.MOUSE_MODE_CAPTURED

func _build_avatar() -> void:
	add_child(_cube(Vector3(0, 1.35, 0), Vector3(0.9, 1.15, 0.48), Color(0.12, 0.48, 0.95)))
	add_child(_cube(Vector3(0, 2.18, 0), Vector3(0.78, 0.78, 0.72), Color(1.0, 0.76, 0.52)))
	add_child(_cube(Vector3(-0.23, 0.48, 0), Vector3(0.32, 0.85, 0.38), Color(0.12, 0.16, 0.28)))
	add_child(_cube(Vector3(0.23, 0.48, 0), Vector3(0.32, 0.85, 0.38), Color(0.12, 0.16, 0.28)))
	add_child(_cube(Vector3(-0.62, 1.35, 0), Vector3(0.28, 0.95, 0.32), Color(1.0, 0.76, 0.52)))
	add_child(_cube(Vector3(0.62, 1.35, 0), Vector3(0.28, 0.95, 0.32), Color(1.0, 0.76, 0.52)))

func _cube(pos: Vector3, size: Vector3, color: Color) -> MeshInstance3D:
	var obj := MeshInstance3D.new()
	var mesh := BoxMesh.new()
	mesh.size = size
	obj.mesh = mesh
	obj.position = pos
	var material := StandardMaterial3D.new()
	material.albedo_color = color
	material.roughness = 0.78
	obj.material_override = material
	return obj

func _physics_process(delta: float) -> void:
	if not is_on_floor():
		velocity.y -= gravity * delta
	elif Input.is_action_just_pressed("jump"):
		velocity.y = jump_velocity
	var input_dir := Input.get_vector("move_left", "move_right", "move_forward", "move_back")
	var basis := camera_pivot.global_transform.basis
	var direction := basis.x * input_dir.x + -basis.z * input_dir.y
	direction.y = 0
	direction = direction.normalized()
	if direction.length() > 0.05:
		velocity.x = direction.x * move_speed
		velocity.z = direction.z * move_speed
		rotation.y = lerp_angle(rotation.y, atan2(-direction.x, -direction.z), delta * 10.0)
	else:
		velocity.x = move_toward(velocity.x, 0, move_speed * 5 * delta)
		velocity.z = move_toward(velocity.z, 0, move_speed * 5 * delta)
	move_and_slide()

func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventMouseMotion and Input.mouse_mode == Input.MOUSE_MODE_CAPTURED:
		camera_pivot.rotate_y(-event.relative.x * 0.004)
		camera.rotation.x = clamp(camera.rotation.x - event.relative.y * 0.003, -0.8, 0.15)
	elif event is InputEventKey and event.keycode == KEY_ESCAPE and event.pressed:
		Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	elif event is InputEventScreenDrag:
		camera_pivot.rotate_y(-event.relative.x * 0.006)
		camera.rotation.x = clamp(camera.rotation.x - event.relative.y * 0.004, -0.8, 0.15)
