extends CharacterBody3D

const WALK_SPEED := 6.2
const TURN_SPEED := 2.5
const GRAVITY := 24.0

var touch_input := Vector2.ZERO
var camera_pivot: Node3D
var camera: Camera3D
var camera_pitch := -0.18
var left_leg: Node3D
var right_leg: Node3D
var left_arm: Node3D
var right_arm: Node3D
var walk_time := 0.0

func _ready() -> void:
	# A more complete low-poly human silhouette with layered clothing.
	var skin := _material(Color(0.68, 0.46, 0.34), 0.82)
	var shirt := _material(Color(0.045, 0.19, 0.28), 0.78)
	var pants := _material(Color(0.035, 0.055, 0.085), 0.9)
	var shoes := _material(Color(0.018, 0.022, 0.028), 0.55)
	var hair_mat := _material(Color(0.035, 0.025, 0.02), 0.95)

	_add_capsule(self, Vector3(0.0, 1.18, 0.0), 0.34, 0.92, shirt)
	_add_capsule(self, Vector3(0.0, 0.79, 0.0), 0.3, 0.38, pants)
	_add_capsule(self, Vector3(0.0, 1.78, 0.0), 0.205, 0.42, skin)
	_add_capsule(self, Vector3(0.0, 1.58, 0.0), 0.13, 0.18, skin)
	_add_sphere(self, Vector3(0.0, 2.02, 0.0), Vector3(0.23, 0.28, 0.22), skin)
	_add_sphere(self, Vector3(0.0, 2.19, 0.015), Vector3(0.235, 0.13, 0.23), hair_mat)
	_add_sphere(self, Vector3(-0.235, 2.02, 0.0), Vector3(0.055, 0.085, 0.07), skin)
	_add_sphere(self, Vector3(0.235, 2.02, 0.0), Vector3(0.055, 0.085, 0.07), skin)
	_add_sphere(self, Vector3(0.0, 2.01, -0.215), Vector3(0.045, 0.055, 0.06), skin)
	var eye_mat := _material(Color(0.018, 0.022, 0.028), 0.25)
	var eye_white := _material(Color(0.92, 0.9, 0.82), 0.3)
	for eye_x in [-0.085, 0.085]:
		_add_sphere(self, Vector3(eye_x, 2.055, -0.194), Vector3(0.043, 0.032, 0.025), eye_white)
		_add_sphere(self, Vector3(eye_x, 2.055, -0.218), Vector3(0.019, 0.023, 0.012), eye_mat)
		_add_sphere(self, Vector3(eye_x, 2.105, -0.2), Vector3(0.052, 0.018, 0.018), hair_mat)
	_add_box(self, Vector3(0.0, 2.04, -0.19), Vector3(0.34, 0.16, 0.08), hair_mat)
	# Layered collar and jacket seams give the torso more definition.
	_add_box(self, Vector3(0.0, 1.53, -0.19), Vector3(0.38, 0.12, 0.12), Color(0.025, 0.11, 0.17))
	_add_box(self, Vector3(0.0, 1.02, -0.345), Vector3(0.045, 0.55, 0.025), Color(0.18, 0.27, 0.31))
	_add_box(self, Vector3(0.0, 0.91, -0.02), Vector3(0.58, 0.07, 0.39), Color(0.12, 0.1, 0.08))

	left_arm = _make_limb(Vector3(-0.43, 1.48, 0.0), 0.13, 0.72, shirt)
	right_arm = _make_limb(Vector3(0.43, 1.48, 0.0), 0.13, 0.72, shirt)
	left_leg = _make_limb(Vector3(-0.18, 0.67, 0.0), 0.155, 0.78, pants)
	right_leg = _make_limb(Vector3(0.18, 0.67, 0.0), 0.155, 0.78, pants)
	_add_box(left_leg, Vector3(0.0, -0.38, -0.1), Vector3(0.29, 0.16, 0.46), shoes)
	_add_box(right_leg, Vector3(0.0, -0.38, -0.1), Vector3(0.29, 0.16, 0.46), shoes)
	_add_sphere(self, Vector3(-0.43, 1.08, 0.0), Vector3(0.13, 0.14, 0.13), skin)
	_add_sphere(self, Vector3(0.43, 1.08, 0.0), Vector3(0.13, 0.14, 0.13), skin)

	var collision := CollisionShape3D.new()
	var capsule_shape := CapsuleShape3D.new()
	capsule_shape.radius = 0.34
	capsule_shape.height = 1.9
	collision.shape = capsule_shape
	collision.position.y = 0.98
	add_child(collision)

	camera_pivot = Node3D.new()
	camera_pivot.name = "CameraPivot"
	camera_pivot.position.y = 1.55
	add_child(camera_pivot)
	camera = Camera3D.new()
	camera.name = "Camera3D"
	camera.position = Vector3(0.0, 2.2, 6.8)
	camera.fov = 72.0
	camera.near = 0.05
	camera.far = 1200.0
	camera.look_at(Vector3(0.0, 1.0, 0.0))
	camera.current = true
	camera_pivot.add_child(camera)

func _material(color: Color, roughness: float) -> StandardMaterial3D:
	var mat := StandardMaterial3D.new()
	mat.albedo_color = color
	mat.roughness = roughness
	return mat

func _add_capsule(parent: Node3D, at: Vector3, radius: float, height: float, mat: Material) -> MeshInstance3D:
	var part := MeshInstance3D.new()
	var mesh := CapsuleMesh.new()
	mesh.radius = radius
	mesh.height = height
	part.mesh = mesh
	part.position = at
	part.material_override = mat
	parent.add_child(part)
	return part

func _make_limb(at: Vector3, radius: float, height: float, mat: Material) -> Node3D:
	var pivot := Node3D.new()
	pivot.position = at
	add_child(pivot)
	_add_capsule(pivot, Vector3(0.0, -height * 0.5, 0.0), radius, height, mat)
	return pivot

func _add_sphere(parent: Node3D, at: Vector3, scale: Vector3, mat: Material) -> void:
	var part := MeshInstance3D.new()
	var mesh := SphereMesh.new()
	mesh.radius = 1.0
	mesh.height = 2.0
	part.mesh = mesh
	part.position = at
	part.scale = scale
	part.material_override = mat
	parent.add_child(part)

func _add_box(parent: Node3D, at: Vector3, size: Vector3, color: Color) -> void:
	var part := MeshInstance3D.new()
	var mesh := BoxMesh.new()
	mesh.size = size
	part.mesh = mesh
	part.position = at
	part.material_override = _material(color, 0.65)
	parent.add_child(part)

func set_touch_input(value: Vector2) -> void:
	touch_input = value.limit_length(1.0)

func rotate_camera(yaw: float, vertical: float) -> void:
	rotate_y(yaw)
	camera_pitch = clampf(camera_pitch + vertical, -0.75, 0.4)
	camera_pivot.rotation.x = camera_pitch

func toggle_camera() -> void:
	if camera.position.z > 0.0:
		camera.position = Vector3(0.0, 1.65, -0.35)
	else:
		camera.position = Vector3(0.0, 2.2, 6.8)
	camera.look_at(Vector3(0.0, 1.0, 0.0))

func _physics_process(delta: float) -> void:
	var input_dir := touch_input
	input_dir.x += Input.get_action_strength("move_right") - Input.get_action_strength("move_left")
	input_dir.y += Input.get_action_strength("move_back") - Input.get_action_strength("move_forward")
	input_dir = input_dir.limit_length(1.0)
	if absf(input_dir.x) > 0.08:
		rotate_y(-input_dir.x * TURN_SPEED * delta)
	var forward_amount := -input_dir.y
	var forward := -global_transform.basis.z
	var direction := forward * forward_amount
	velocity.x = direction.x * WALK_SPEED
	velocity.z = direction.z * WALK_SPEED
	if not is_on_floor():
		velocity.y -= GRAVITY * delta
	else:
		velocity.y = -0.2
	move_and_slide()
	var moving := absf(forward_amount) > 0.08
	if moving:
		walk_time += delta * 9.0
		var swing := sin(walk_time) * 0.62 * signf(forward_amount)
		left_leg.rotation.x = swing
		right_leg.rotation.x = -swing
		left_arm.rotation.x = -swing * 0.72
		right_arm.rotation.x = swing * 0.72
	else:
		left_leg.rotation.x = move_toward(left_leg.rotation.x, 0.0, delta * 5.0)
		right_leg.rotation.x = move_toward(right_leg.rotation.x, 0.0, delta * 5.0)
		left_arm.rotation.x = move_toward(left_arm.rotation.x, 0.0, delta * 5.0)
		right_arm.rotation.x = move_toward(right_arm.rotation.x, 0.0, delta * 5.0)
