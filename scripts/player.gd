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

	var skin_material := StandardMaterial3D.new()
	skin_material.albedo_color = Color(0.72, 0.49, 0.35)
	var head := MeshInstance3D.new()
	var head_mesh := SphereMesh.new()
	head_mesh.radius = 0.25
	head_mesh.height = 0.5
	head.mesh = head_mesh
	head.position = Vector3(0.0, 1.82, 0.0)
	head.material_override = skin_material
	add_child(head)

	var hair := MeshInstance3D.new()
	var hair_mesh := SphereMesh.new()
	hair_mesh.radius = 0.26
	hair_mesh.height = 0.2
	hair.mesh = hair_mesh
	hair.position = Vector3(0.0, 2.0, 0.0)
	var hair_material := StandardMaterial3D.new()
	hair_material.albedo_color = Color(0.08, 0.055, 0.04)
	hair.material_override = hair_material
	add_child(hair)

	var limb_material := StandardMaterial3D.new()
	limb_material.albedo_color = Color(0.06, 0.22, 0.34)
	for side in [-1.0, 1.0]:
		var arm := MeshInstance3D.new()
		var arm_mesh := CapsuleMesh.new()
		arm_mesh.radius = 0.13
		arm_mesh.height = 0.78
		arm.mesh = arm_mesh
		arm.position = Vector3(side * 0.48, 1.08, 0.0)
		arm.rotation.z = side * -0.12
		arm.material_override = limb_material
		add_child(arm)
		var leg := MeshInstance3D.new()
		var leg_mesh := CapsuleMesh.new()
		leg_mesh.radius = 0.16
		leg_mesh.height = 0.8
		leg.mesh = leg_mesh
		leg.position = Vector3(side * 0.19, 0.35, 0.0)
		var pants := StandardMaterial3D.new()
		pants.albedo_color = Color(0.045, 0.07, 0.12)
		leg.material_override = pants
		add_child(leg)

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
