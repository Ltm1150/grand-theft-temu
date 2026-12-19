extends CharacterBody3D

var model_name := "SPORT"
var paint_color := Color(0.72, 0.035, 0.025)
var body_scale := 1.0
var max_speed := 34.0
var driveable := true
const ACCELERATION := 17.0
const BRAKING := 22.0
var touch_input := Vector2.ZERO
var current_speed := 0.0

func _ready() -> void:
	var shell := MeshInstance3D.new()
	var shell_mesh := SphereMesh.new()
	shell_mesh.radius = 1.0
	shell_mesh.height = 2.0
	shell.mesh = shell_mesh
	shell.scale = Vector3(1.0, 0.36, 2.12) * body_scale
	shell.position.y = 0.72 * body_scale
	var paint := StandardMaterial3D.new()
	paint.albedo_color = paint_color
	paint.metallic = 0.68
	paint.roughness = 0.24
	shell.material_override = paint
	add_child(shell)

	var hood := MeshInstance3D.new()
	var hood_mesh := SphereMesh.new()
	hood_mesh.radius = 1.0
	hood_mesh.height = 2.0
	hood.mesh = hood_mesh
	hood.scale = Vector3(0.91, 0.12, 0.72) * body_scale
	hood.position = Vector3(0.0, 0.91, -1.18) * body_scale
	hood.material_override = paint
	add_child(hood)

	var cabin_mesh := MeshInstance3D.new()
	var cabin := SphereMesh.new()
	cabin.radius = 1.0
	cabin.height = 2.0
	cabin_mesh.mesh = cabin
	cabin_mesh.scale = Vector3(0.76, 0.38, 0.95) * body_scale
	cabin_mesh.position = Vector3(0.0, 1.22, 0.0) * body_scale
	var glass := StandardMaterial3D.new()
	glass.albedo_color = Color(0.025, 0.075, 0.105)
	glass.metallic = 0.45
	glass.roughness = 0.12
	cabin_mesh.material_override = glass
	add_child(cabin_mesh)

	var roof := MeshInstance3D.new()
	var roof_mesh := SphereMesh.new()
	roof_mesh.radius = 1.0
	roof_mesh.height = 2.0
	roof.mesh = roof_mesh
	roof.scale = Vector3(0.70, 0.07, 0.61) * body_scale
	roof.position = Vector3(0.0, 1.56, 0.0) * body_scale
	roof.material_override = paint
	add_child(roof)

	for side in [-1.0, 1.0]:
		for z in [-1.42, 1.42]:
			var wheel := MeshInstance3D.new()
			var cylinder := CylinderMesh.new()
			cylinder.top_radius = 0.39 * body_scale
			cylinder.bottom_radius = 0.39 * body_scale
			cylinder.height = 0.27 * body_scale
			wheel.mesh = cylinder
			wheel.rotation.z = PI / 2.0
			wheel.position = Vector3(side * 1.02, 0.42, z) * body_scale
			var rubber := StandardMaterial3D.new()
			rubber.albedo_color = Color(0.018, 0.02, 0.025)
			wheel.material_override = rubber
			add_child(wheel)

			var rim := MeshInstance3D.new()
			var rim_mesh := CylinderMesh.new()
			rim_mesh.top_radius = 0.2 * body_scale
			rim_mesh.bottom_radius = 0.2 * body_scale
			rim_mesh.height = 0.285 * body_scale
			rim.mesh = rim_mesh
			rim.rotation.z = PI / 2.0
			rim.position = Vector3(side * 1.035, 0.42, z) * body_scale
			var metal := StandardMaterial3D.new()
			metal.albedo_color = Color(0.62, 0.68, 0.73)
			metal.metallic = 0.9
			rim.material_override = metal
			add_child(rim)

	for x in [-0.67, 0.67]:
		_add_lamp(Vector3(x, 0.78, -2.02) * body_scale, Color(0.78, 0.9, 1.0))
		_add_lamp(Vector3(x, 0.78, 2.02) * body_scale, Color(0.95, 0.025, 0.015))

	# Front fascia, grille, side skirts, mirrors and rear spoiler.
	var grille := MeshInstance3D.new()
	var grille_mesh := BoxMesh.new()
	grille_mesh.size = Vector3(0.72, 0.22, 0.08) * body_scale
	grille.mesh = grille_mesh
	grille.position = Vector3(0.0, 0.69, -2.055) * body_scale
	var grille_mat := StandardMaterial3D.new()
	grille_mat.albedo_color = Color(0.008, 0.012, 0.016)
	grille_mat.metallic = 0.75
	grille.material_override = grille_mat
	add_child(grille)

	for side in [-1.0, 1.0]:
		var mirror := MeshInstance3D.new()
		var mirror_mesh := SphereMesh.new()
		mirror_mesh.radius = 0.13 * body_scale
		mirror_mesh.height = 0.16 * body_scale
		mirror.mesh = mirror_mesh
		mirror.scale = Vector3(1.25, 0.7, 0.8)
		mirror.position = Vector3(side * 0.82, 1.3, -0.62) * body_scale
		mirror.material_override = paint
		add_child(mirror)
		var skirt := MeshInstance3D.new()
		var skirt_mesh := BoxMesh.new()
		skirt_mesh.size = Vector3(0.12, 0.2, 2.35) * body_scale
		skirt.mesh = skirt_mesh
		skirt.position = Vector3(side * 0.96, 0.48, 0.0) * body_scale
		skirt.material_override = glass
		add_child(skirt)

	var rear_spoiler := MeshInstance3D.new()
	var spoiler_mesh := BoxMesh.new()
	spoiler_mesh.size = Vector3(1.75, 0.09, 0.32) * body_scale
	rear_spoiler.mesh = spoiler_mesh
	rear_spoiler.position = Vector3(0.0, 1.48, 1.78) * body_scale
	rear_spoiler.material_override = paint
	add_child(rear_spoiler)
	for side in [-0.62, 0.62]:
		var support := MeshInstance3D.new()
		var support_mesh := BoxMesh.new()
		support_mesh.size = Vector3(0.07, 0.28, 0.08) * body_scale
		support.mesh = support_mesh
		support.position = Vector3(side, 1.32, 1.72) * body_scale
		support.material_override = glass
		add_child(support)

	var bumper := MeshInstance3D.new()
	var bumper_mesh := BoxMesh.new()
	bumper_mesh.size = Vector3(1.92, 0.16, 0.16) * body_scale
	bumper.mesh = bumper_mesh
	bumper.position = Vector3(0.0, 0.48, -2.02) * body_scale
	bumper.material_override = glass
	add_child(bumper)

	var collision := CollisionShape3D.new()
	var box_shape := BoxShape3D.new()
	box_shape.size = Vector3(2.1, 1.55, 4.15) * body_scale
	collision.shape = box_shape
	collision.position.y = 0.8 * body_scale
	add_child(collision)

	var camera := Camera3D.new()
	camera.position = Vector3(0.0, 5.1, 8.5) * body_scale
	camera.look_at(Vector3(0.0, 0.8, 0.0))
	camera.current = false
	camera.name = "Camera3D"
	add_child(camera)
	set_physics_process(false)

func _add_lamp(at: Vector3, color: Color) -> void:
	var lamp := MeshInstance3D.new()
	var mesh := BoxMesh.new()
	mesh.size = Vector3(0.42, 0.13, 0.07) * body_scale
	lamp.mesh = mesh
	lamp.position = at
	var material := StandardMaterial3D.new()
	material.albedo_color = color
	material.emission_enabled = true
	material.emission = color * 0.45
	lamp.material_override = material
	add_child(lamp)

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
		current_speed = move_toward(current_speed, throttle * max_speed, ACCELERATION * delta)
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
