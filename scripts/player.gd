extends CharacterBody3D

const WALK_SPEED := 7.0
const GRAVITY := 24.0

var touch_input := Vector2.ZERO
var camera_pivot: Node3D
var camera: Camera3D
var camera_pitch := -0.18

func _ready() -> void:
	var visual := MeshInstance3D.new()
	var capsule := CapsuleMesh.new()
	capsule.radius = 0.4
	capsule.height = 1.8
	visual.mesh = capsule
	visual.position.y = 0.9
	var material := StandardMaterial3D.new()
	material.albedo_color = Color(0.08, 0.62, 0.82)
	material.roughness = 0.72
	visual.material_override = material
	add_child(visual)

	var collision := CollisionShape3D.new()
	var capsule_shape := CapsuleShape3D.new()
	capsule_shape.radius = 0.4
	capsule_shape.height = 1.8
	collision.shape = capsule_shape
	collision.position.y = 0.9
	add_child(collision)

	camera_pivot = Node3D.new()
	camera_pivot.name = "CameraPivot"
	camera_pivot.position.y = 1.5
	add_child(camera_pivot)

	camera = Camera3D.new()
	camera.name = "Camera3D"
	camera.position = Vector3(0.0, 2.0, 6.2)
	camera.look_at(Vector3(0.0, 1.0, 0.0))
	camera.current = true
	camera_pivot.add_child(camera)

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
		camera.position = Vector3(0.0, 2.0, 6.2)
	camera.look_at(Vector3(0.0, 1.0, 0.0))

func _physics_process(delta: float) -> void:
	var input_dir := touch_input
	input_dir.x += Input.get_action_strength("move_right") - Input.get_action_strength("move_left")
	input_dir.y += Input.get_action_strength("move_back") - Input.get_action_strength("move_forward")
	input_dir = input_dir.limit_length(1.0)

	var direction := (global_transform.basis * Vector3(input_dir.x, 0.0, input_dir.y)).normalized()
	velocity.x = direction.x * WALK_SPEED
	velocity.z = direction.z * WALK_SPEED

	if not is_on_floor():
		velocity.y -= GRAVITY * delta
	else:
		velocity.y = -0.2

	if direction.length_squared() > 0.01:
		var target_yaw := atan2(-direction.x, -direction.z)
		rotation.y = lerp_angle(rotation.y, target_yaw, delta * 8.0)

	move_and_slide()
