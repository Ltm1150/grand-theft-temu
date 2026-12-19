extends CharacterBody3D

var speed := 7.0
var touch_input := Vector2.ZERO
var camera_pivot: Node3D
var camera: Camera3D
var pitch := -0.18

func _ready() -> void:
	var capsule := CapsuleMesh.new()
	capsule.radius = 0.42
	capsule.height = 1.8
	var mesh := MeshInstance3D.new()
	mesh.mesh = capsule
	var mat := StandardMaterial3D.new()
	mat.albedo_color = Color(0.08,0.62,0.82)
	mesh.material_override = mat
	mesh.position.y = 0.9
	add_child(mesh)
	var shape_node := CollisionShape3D.new()
	var shape := CapsuleShape3D.new()
	shape.radius = 0.42
	shape.height = 1.8
	shape_node.shape = shape
	shape_node.position.y = 0.9
	add_child(shape_node)
	camera_pivot = Node3D.new()
	camera_pivot.position.y = 1.5
	add_child(camera_pivot)
	camera = Camera3D.new()
	camera.position = Vector3(0, 2.0, 6.5)
	camera.look_at(Vector3(0, 1.2, 0))
	camera.current = true
	camera_pivot.add_child(camera)

func set_touch_input(value: Vector2) -> void:
	touch_input = value

func rotate_camera(yaw: float, vertical: float) -> void:
	rotate_y(yaw)
	pitch = clamp(pitch + vertical, -0.8, 0.45)
	camera_pivot.rotation.x = pitch

func toggle_camera() -> void:
	if camera.position.z > 0:
		camera.position = Vector3(0, 1.65, -0.3)
	else:
		camera.position = Vector3(0, 2.0, 6.5)
	camera.look_at(Vector3(0, 1.2, 0))

func _physics_process(delta: float) -> void:
	var input_dir := touch_input
	input_dir.x += Input.get_action_strength("move_right") - Input.get_action_strength("move_left")
	input_dir.y += Input.get_action_strength("move_back") - Input.get_action_strength("move_forward")
	input_dir = input_dir.limit_length(1.0)
	var direction := (transform.basis * Vector3(input_dir.x, 0, input_dir.y)).normalized()
	velocity.x = direction.x * speed
	velocity.z = direction.z * speed
	if not is_on_floor():
		velocity.y -= 24.0 * delta
	else:
		velocity.y = -0.2
	if direction.length() > 0.1:
		rotation.y = lerp_angle(rotation.y, atan2(-direction.x, -direction.z), delta * 8.0)
	move_and_slide()
