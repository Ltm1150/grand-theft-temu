extends Node3D

const PLAYER_SCRIPT = preload("res://scripts/player.gd")
const CAR_SCRIPT = preload("res://scripts/car.gd")

var player: CharacterBody3D
var car: CharacterBody3D
var hud: CanvasLayer
var status_label: Label
var driving := false
var touch_move := Vector2.ZERO
var held_buttons := {"forward": false, "back": false, "left": false, "right": false}
var look_finger := -1
var last_touch := Vector2.ZERO

func _ready() -> void:
	_create_environment()
	_create_city()
	_create_player()
	_create_car()
	_create_hud()

func _create_environment() -> void:
	var sun := DirectionalLight3D.new()
	sun.rotation_degrees = Vector3(-48.0, -32.0, 0.0)
	sun.light_energy = 1.15
	add_child(sun)

	var world_env := WorldEnvironment.new()
	var environment := Environment.new()
	environment.background_mode = Environment.BG_SKY
	var sky := Sky.new()
	var sky_material := ProceduralSkyMaterial.new()
	sky_material.sky_top_color = Color(0.12, 0.27, 0.48)
	sky_material.sky_horizon_color = Color(0.68, 0.76, 0.83)
	sky.sky_material = sky_material
	environment.sky = sky
	environment.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	environment.ambient_light_color = Color(0.55, 0.62, 0.72)
	environment.ambient_light_energy = 0.65
	world_env.environment = environment
	add_child(world_env)

func _create_city() -> void:
	_add_box(self, Vector3(0.0, -0.6, 0.0), Vector3(240.0, 1.0, 240.0), Color(0.16, 0.34, 0.19), true)

	for road_index in range(-3, 4):
		var offset := float(road_index) * 32.0
		_add_box(self, Vector3(offset, -0.02, 0.0), Vector3(9.0, 0.12, 240.0), Color(0.105, 0.12, 0.14), false)
		_add_box(self, Vector3(0.0, -0.01, offset), Vector3(240.0, 0.12, 9.0), Color(0.105, 0.12, 0.14), false)

	var building_colors := [
		Color(0.42, 0.48, 0.55),
		Color(0.62, 0.48, 0.37),
		Color(0.35, 0.43, 0.51),
		Color(0.52, 0.55, 0.58),
		Color(0.72, 0.62, 0.46)
	]
	var rng := RandomNumberGenerator.new()
	rng.seed = 60419

	for block_x in range(-3, 3):
		for block_z in range(-3, 3):
			if abs(block_x) <= 1 and abs(block_z) <= 1:
				continue
			var height := rng.randf_range(8.0, 28.0)
			var width := rng.randf_range(9.0, 13.0)
			var depth := rng.randf_range(9.0, 13.0)
			var center_x := float(block_x) * 32.0 + 16.0
			var center_z := float(block_z) * 32.0 + 16.0
			var building_position := Vector3(
				center_x + rng.randf_range(-3.0, 3.0),
				height * 0.5,
				center_z + rng.randf_range(-3.0, 3.0)
			)
			var color: Color = building_colors[rng.randi_range(0, building_colors.size() - 1)]
			_add_box(self, building_position, Vector3(width, height, depth), color, true)

	_add_box(self, Vector3(72.0, 0.08, 72.0), Vector3(42.0, 0.15, 42.0), Color(0.08, 0.31, 0.19), false)
	for tree_index in range(18):
		var tree_x := rng.randf_range(54.0, 90.0)
		var tree_z := rng.randf_range(54.0, 90.0)
		_add_box(self, Vector3(tree_x, 1.4, tree_z), Vector3(0.6, 2.8, 0.6), Color(0.28, 0.16, 0.08), false)
		_add_sphere(self, Vector3(tree_x, 3.5, tree_z), 1.8, Color(0.08, 0.34, 0.16))

func _add_box(parent: Node3D, position: Vector3, size: Vector3, color: Color, solid: bool) -> void:
	var body: Node3D
	if solid:
		body = StaticBody3D.new()
	else:
		body = Node3D.new()
	body.position = position
	parent.add_child(body)

	var mesh_instance := MeshInstance3D.new()
	var box_mesh := BoxMesh.new()
	box_mesh.size = size
	mesh_instance.mesh = box_mesh
	var material := StandardMaterial3D.new()
	material.albedo_color = color
	material.roughness = 0.88
	mesh_instance.material_override = material
	body.add_child(mesh_instance)

	if solid:
		var collision := CollisionShape3D.new()
		var shape := BoxShape3D.new()
		shape.size = size
		collision.shape = shape
		body.add_child(collision)

func _add_sphere(parent: Node3D, position: Vector3, radius: float, color: Color) -> void:
	var mesh_instance := MeshInstance3D.new()
	mesh_instance.position = position
	var sphere := SphereMesh.new()
	sphere.radius = radius
	sphere.height = radius * 2.0
	mesh_instance.mesh = sphere
	var material := StandardMaterial3D.new()
	material.albedo_color = color
	mesh_instance.material_override = material
	parent.add_child(mesh_instance)

func _create_player() -> void:
	player = CharacterBody3D.new()
	player.set_script(PLAYER_SCRIPT)
	player.position = Vector3(0.0, 1.2, 8.0)
	add_child(player)

func _create_car() -> void:
	car = CharacterBody3D.new()
	car.set_script(CAR_SCRIPT)
	car.position = Vector3(5.0, 0.8, 8.0)
	add_child(car)

func _create_hud() -> void:
	hud = CanvasLayer.new()
	add_child(hud)

	var panel := PanelContainer.new()
	panel.position = Vector2(16.0, 16.0)
	panel.custom_minimum_size = Vector2(310.0, 76.0)
	var panel_style := StyleBoxFlat.new()
	panel_style.bg_color = Color(0.015, 0.035, 0.065, 0.9)
	panel_style.border_color = Color(0.1, 0.75, 0.95, 0.85)
	panel_style.set_border_width_all(2)
	panel_style.set_corner_radius_all(12)
	panel.add_theme_stylebox_override("panel", panel_style)
	hud.add_child(panel)

	var labels := VBoxContainer.new()
	panel.add_child(labels)
	var title := Label.new()
	title.text = "GRAND THEFT TEMU"
	title.add_theme_color_override("font_color", Color(0.25, 0.9, 1.0))
	title.add_theme_font_size_override("font_size", 18)
	labels.add_child(title)

	status_label = Label.new()
	status_label.text = "DOWNTOWN  |  ON FOOT"
	status_label.add_theme_color_override("font_color", Color(0.88, 0.94, 1.0))
	labels.add_child(status_label)

	_add_control_button("▲", Vector2(76.0, -1.0), Vector2(58.0, 58.0), "forward", false)
	_add_control_button("◀", Vector2(12.0, 62.0), Vector2(58.0, 58.0), "left", false)
	_add_control_button("▼", Vector2(76.0, 62.0), Vector2(58.0, 58.0), "back", false)
	_add_control_button("▶", Vector2(140.0, 62.0), Vector2(58.0, 58.0), "right", false)
	_add_control_button("ACTIE / AUTO", Vector2(-190.0, -76.0), Vector2(170.0, 58.0), "interact", true)
	_add_control_button("CAMERA", Vector2(-190.0, -10.0), Vector2(170.0, 48.0), "camera", true)

func _add_control_button(caption: String, offset: Vector2, button_size: Vector2, action: String, right_side: bool) -> void:
	var button := Button.new()
	button.text = caption
	button.custom_minimum_size = button_size
	var viewport_size := get_viewport().get_visible_rect().size
	if right_side:
		button.position = Vector2(viewport_size.x - 205.0, viewport_size.y - 105.0) + offset
	else:
		button.position = Vector2(18.0, viewport_size.y - 145.0) + offset
	button.add_theme_font_size_override("font_size", 16)

	var normal := StyleBoxFlat.new()
	normal.bg_color = Color(0.015, 0.07, 0.12, 0.86)
	normal.border_color = Color(0.12, 0.75, 0.95, 0.9)
	normal.set_border_width_all(2)
	normal.set_corner_radius_all(12)
	button.add_theme_stylebox_override("normal", normal)
	button.add_theme_color_override("font_color", Color(0.72, 0.95, 1.0))
	button.button_down.connect(func(): _button_action(action, true))
	button.button_up.connect(func(): _button_action(action, false))
	hud.add_child(button)

func _button_action(action: String, pressed: bool) -> void:
	if held_buttons.has(action):
		held_buttons[action] = pressed
		_refresh_touch_input()
		return

	if not pressed:
		return
	if action == "interact":
		_toggle_vehicle()
	elif action == "camera" and not driving:
		player.call("toggle_camera")

func _refresh_touch_input() -> void:
	touch_move = Vector2.ZERO
	if held_buttons["left"]:
		touch_move.x -= 1.0
	if held_buttons["right"]:
		touch_move.x += 1.0
	if held_buttons["forward"]:
		touch_move.y -= 1.0
	if held_buttons["back"]:
		touch_move.y += 1.0
	touch_move = touch_move.limit_length(1.0)

func _toggle_vehicle() -> void:
	if not driving:
		if player.global_position.distance_to(car.global_position) > 5.0:
			status_label.text = "LOOP NAAR DE RODE AUTO"
			return
		driving = true
		player.visible = false
		player.set_physics_process(false)
		car.set_physics_process(true)
		(car.get_node("Camera3D") as Camera3D).current = true
		status_label.text = "DOWNTOWN  |  AAN HET RIJDEN"
	else:
		driving = false
		player.global_position = car.global_position + Vector3(2.5, 0.3, 0.0)
		player.visible = true
		player.set_physics_process(true)
		(player.get_node("CameraPivot/Camera3D") as Camera3D).current = true
		car.set_physics_process(false)
		status_label.text = "DOWNTOWN  |  TE VOET"

func _process(_delta: float) -> void:
	if driving:
		car.set_touch_input(touch_move)
	else:
		player.set_touch_input(touch_move)

func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventScreenTouch:
		if event.pressed and event.position.x > get_viewport().get_visible_rect().size.x * 0.35:
			look_finger = event.index
			last_touch = event.position
		elif not event.pressed and event.index == look_finger:
			look_finger = -1
	elif event is InputEventScreenDrag and event.index == look_finger:
		var drag_delta: Vector2 = event.position - last_touch
		last_touch = event.position
		if driving:
			car.rotate_y(-drag_delta.x * 0.004)
		else:
			player.rotate_camera(-drag_delta.x * 0.004, -drag_delta.y * 0.003)
