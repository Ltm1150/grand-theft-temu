extends CharacterBody3D

const MAX_SPEED := 30.0
const ACCELERATION := 17.0
const BRAKING := 22.0

var touch_input := Vector2.ZERO
var current_speed := 0.0

func _ready() -> void:
	var body_mesh := MeshInstance3D.new()
	var body := BoxMesh.new()
	body.size = Vector3(2.1, 0.75, 4.1)
	body_mesh.mesh = body
	body_mesh.position.y = 0.8
	var paint := StandardMaterial3D.new()
	paint.albedo_color = Color(0.72, 0.12, 0.08)
	paint.metallic = 0.45
	paint.roughness = 0.32
	body_mesh.material_override = paint
	add_child(body_mesh)

	var cabin_mesh := MeshInstance3D.new()
	var cabin := BoxMesh.new()
	cabin.size = Vector3(1.55, 0.62, 1.9)
	cabin_mesh.mesh = cabin
	cabin_mesh.position = Vector3(0.0, 1.45, -0.1)
	var glass := StandardMaterial3D.new()
	glass.albedo_color = Color(0.035, 0.12, 0.18)
	glass.metallic = 0.25
	cabin_mesh.material_override = glass
	add_child(cabin_mesh)

	var collision := CollisionShape3D.new()
	var box_shape := BoxShape3D.new()
	box_shape.size = Vector3(2.1, 1.5, 4.1)
	collision.shape = box_shape
	collision.position.y = 0.8
	add_child(collision)

	for x in [-1.12, 1.12]:
		for z in [-1.35, 1.35]:
			var wheel := MeshInstance3D.new()
			var cylinder := CylinderMesh.new()
			cylinder.top_radius = 0.38
			cylinder.bottom_radius = 0.38
			cylinder.height = 0.28
			wheel.mesh = cylinder
			wheel.rotation.z = PI / 2.0
			wheel.position = Vector3(x, 0.4, z)
			var rubber := StandardMaterial3D.new()
			rubber.albedo_color = Color(0.025, 0.025, 0.03)
			wheel.material_override = rubber
			add_child(wheel)

	var camera := Camera3D.new()
	camera.position = Vector3(0.0, 5.1, 8.5)
	camera.look_at(Vector3(0.0, 0.8, 0.0))
	camera.current = false
	camera.name = "Camera3D"
	add_child(camera)

	set_physics_process(false)

func set_touch_input(value: Vector2) -> void:
	touch_input = value.limit_length(1.0)

func _physics_process(delta: float) -> void:
	var throttle := -touch_input.y
	var steering := touch_input.x
	throttle += Input.get_action_strength("move_forward") - Input.get_action_strength("move_back")
	steering += Input.get_action_strength("move_right") - Input.get_action_strength("move_left")
	throttle = clampf(throttle, -1.0, 1.0)
	steering = clampf(steering, -1.0, 1.0)

	if absf(throttle) > 0.05:
		current_speed = move_toward(current_speed, throttle * MAX_SPEED, ACCELERATION * delta)
	else:
		current_speed = move_toward(current_speed, 0.0, BRAKING * delta)

	if absf(current_speed) > 0.35:
		rotate_y(-steering * delta * 1.5 * signf(current_speed))
		var forward := -global_transform.basis.z
		velocity.x = forward.x * current_speed
		velocity.z = forward.z * current_speed
	else:
		velocity.x = move_toward(velocity.x, 0.0, BRAKING * delta)
		velocity.z = move_toward(velocity.z, 0.0, BRAKING * delta)

	velocity.y = -0.25
	move_and_slide()
