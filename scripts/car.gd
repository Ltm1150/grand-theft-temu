extends CharacterBody3D

var touch_input := Vector2.ZERO
var throttle := 0.0
var steering := 0.0
var speed := 0.0
var max_speed := 32.0
var acceleration := 18.0
var brake := 24.0
var driving_enabled := false

func _ready() -> void:
	var body_mesh := MeshInstance3D.new()
	var body := BoxMesh.new()
	body.size = Vector3(2.1, 0.75, 4.1)
	body_mesh.mesh = body
	body_mesh.position.y = 0.85
	var paint := StandardMaterial3D.new()
	paint.albedo_color = Color(0.72,0.12,0.08)
	paint.metallic = 0.65
	paint.roughness = 0.28
	body_mesh.material_override = paint
	add_child(body_mesh)
	var roof_mesh := MeshInstance3D.new()
	var roof := BoxMesh.new()
	roof.size = Vector3(1.55,0.62,1.9)
	roof_mesh.mesh = roof
	roof_mesh.position = Vector3(0,1.48,-0.1)
	var glass := StandardMaterial3D.new()
	glass.albedo_color = Color(0.035,0.12,0.18)
	glass.metallic = 0.35
	roof_mesh.material_override = glass
	add_child(roof_mesh)
	var collision := CollisionShape3D.new()
	var shape := BoxShape3D.new()
	shape.size = Vector3(2.1,1.5,4.1)
	collision.shape = shape
	collision.position.y = 0.85
	add_child(collision)
	for x in [-1.12,1.12]:
		for z in [-1.35,1.35]:
			var wheel := MeshInstance3D.new()
			var cylinder := CylinderMesh.new()
			cylinder.top_radius = 0.38
			cylinder.bottom_radius = 0.38
			cylinder.height = 0.28
			wheel.mesh = cylinder
			wheel.rotation.z = PI/2
			wheel.position = Vector3(x,0.42,z)
			var rubber := StandardMaterial3D.new()
			rubber.albedo_color = Color(0.025,0.025,0.03)
			wheel.material_override = rubber
			add_child(wheel)
	var cam := Camera3D.new()
	cam.position = Vector3(0,5.1,8.5)
	cam.look_at(Vector3(0,0.8,0))
	cam.current = false
	add_child(cam)
	set_physics_process(false)

func set_touch_input(value: Vector2) -> void:
	touch_input = value

func _physics_process(delta: float) -> void:
	var forward_input := -touch_input.y
	var steer_input := touch_input.x
	forward_input += Input.get_action_strength("move_forward") - Input.get_action_strength("move_back")
	steer_input += Input.get_action_strength("move_right") - Input.get_action_strength("move_left")
	if abs(forward_input) > 0.05:
		speed = move_toward(speed, forward_input * max_speed, acceleration * delta)
	else:
		speed = move_toward(speed, 0.0, brake * delta)
	if abs(speed) > 0.5:
		rotate_y(-steer_input * delta * 1.65 * sign(speed))
		var forward := -global_transform.basis.z
		velocity.x = forward.x * speed
		velocity.z = forward.z * speed
	else:
		velocity.x = move_toward(velocity.x,0,brake*delta)
		velocity.z = move_toward(velocity.z,0,brake*delta)
	velocity.y = -0.3
	move_and_slide()
