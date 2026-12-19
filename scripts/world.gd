extends Node3D

const PLAYER_SCRIPT = preload("res://scripts/player.gd")
const CAR_SCRIPT = preload("res://scripts/car.gd")
var player: CharacterBody3D
var car: CharacterBody3D
var hud: CanvasLayer
var status_label: Label
var drive_mode := false
var touch_move := Vector2.ZERO
var look_delta := Vector2.ZERO
var last_touch := Vector2.ZERO
var look_finger := -1

func _ready() -> void:
	_build_world()
	_build_player()
	_build_car()
	_build_hud()

func _build_world() -> void:
	var sun := DirectionalLight3D.new()
	sun.rotation_degrees = Vector3(-48, -32, 0)
	sun.light_energy = 1.15
	add_child(sun)
	var env := WorldEnvironment.new()
	var environment := Environment.new()
	environment.background_mode = Environment.BG_SKY
	var sky := Sky.new()
	var sky_mat := ProceduralSkyMaterial.new()
	sky_mat.sky_top_color = Color(0.12, 0.27, 0.48)
	sky_mat.sky_horizon_color = Color(0.68, 0.76, 0.83)
	sky.sky_material = sky_mat
	environment.sky = sky
	environment.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	environment.ambient_light_color = Color(0.55, 0.62, 0.72)
	environment.ambient_light_energy = 0.65
	env.environment = environment
	add_child(env)
	_add_box(self, Vector3(0, -0.6, 0), Vector3(260, 1, 260), Color(0.16, 0.34, 0.19), true)
	# Broad road grid and sidewalks.
	for i in range(-5, 6):
		_add_box(self, Vector3(i * 24.0, -0.02, 0), Vector3(8.5, 0.12, 250), Color(0.105, 0.12, 0.14), false)
		_add_box(self, Vector3(0, -0.01, i * 24.0), Vector3(250, 0.12, 8.5), Color(0.105, 0.12, 0.14), false)
	# Buildings placed in blocks, leaving streets open.
	var colors := [Color(0.42,0.48,0.55), Color(0.62,0.48,0.37), Color(0.35,0.43,0.51), Color(0.52,0.55,0.58), Color(0.72,0.62,0.46)]
	var rng := RandomNumberGenerator.new()
	rng.seed = 60419
	for x in range(-5, 6):
		for z in range(-5, 6):
			if abs(x) < 2 and abs(z) < 2:
				continue
			var h := rng.randf_range(7.0, 29.0)
			var sx := rng.randf_range(8.0, 13.0)
			var sz := rng.randf_range(8.0, 13.0)
			var px := x * 24.0 + rng.randf_range(-4.0, 4.0)
			var pz := z * 24.0 + rng.randf_range(-4.0, 4.0)
			_add_box(self, Vector3(px, h * 0.5, pz), Vector3(sx, h, sz), colors[rng.randi_range(0, colors.size()-1)], true)
	# Park and waterfront marker.
	_add_box(self, Vector3(0, 0.08, 112), Vector3(70, 0.15, 24), Color(0.08,0.31,0.19), false)
	_add_box(self, Vector3(0, -0.12, 139), Vector3(260, 0.1, 18), Color(0.08,0.31,0.42), false)
	for n in range(24):
		var tree_x := rng.randf_range(-32, 32)
		var tree_z := rng.randf_range(100, 124)
		_add_box(self, Vector3(tree_x, 1.7, tree_z), Vector3(0.7, 3.4, 0.7), Color(0.28,0.16,0.08), false)
		_add_sphere(self, Vector3(tree_x, 4.0, tree_z), 2.2, Color(0.08,0.34,0.16))

func _add_box(parent: Node3D, pos: Vector3, size: Vector3, color: Color, solid: bool) -> void:
	var body := StaticBody3D.new() if solid else Node3D.new()
	body.position = pos
	parent.add_child(body)
	var mesh := MeshInstance3D.new()
	var box := BoxMesh.new()
	box.size = size
	mesh.mesh = box
	var mat := StandardMaterial3D.new()
	mat.albedo_color = color
	mat.roughness = 0.88
	mesh.material_override = mat
	body.add_child(mesh)
	if solid:
		var shape_node := CollisionShape3D.new()
		var shape := BoxShape3D.new()
		shape.size = size
		shape_node.shape = shape
		body.add_child(shape_node)

func _add_sphere(parent: Node3D, pos: Vector3, radius: float, color: Color) -> void:
	var mesh := MeshInstance3D.new()
	mesh.position = pos
	var sphere := SphereMesh.new()
	sphere.radius = radius
	sphere.height = radius * 2.0
	mesh.mesh = sphere
	var mat := StandardMaterial3D.new()
	mat.albedo_color = color
	mesh.material_override = mat
	parent.add_child(mesh)

func _build_player() -> void:
	player = CharacterBody3D.new()
	player.set_script(PLAYER_SCRIPT)
	player.position = Vector3(0, 1.2, 8)
	add_child(player)

func _build_car() -> void:
	car = CharacterBody3D.new()
	car.set_script(CAR_SCRIPT)
	car.position = Vector3(5, 0.8, 8)
	add_child(car)

func _build_hud() -> void:
	hud = CanvasLayer.new()
	add_child(hud)
	var panel := PanelContainer.new()
	panel.position = Vector2(18, 16)
	panel.custom_minimum_size = Vector2(300, 76)
	var style := StyleBoxFlat.new()
	style.bg_color = Color(0.015,0.035,0.065,0.88)
	style.border_color = Color(0.1,0.75,0.95,0.8)
	style.set_border_width_all(2)
	style.corner_radius_top_left = 12
	style.corner_radius_top_right = 12
	style.corner_radius_bottom_left = 12
	style.corner_radius_bottom_right = 12
	panel.add_theme_stylebox_override("panel", style)
	hud.add_child(panel)
	var box := VBoxContainer.new()
	panel.add_child(box)
	var title := Label.new()
	title.text = "GRAND THEFT TEMU  •  EARLY ACCESS"
	title.add_theme_color_override("font_color", Color(0.25,0.9,1))
	title.add_theme_font_size_override("font_size", 16)
	box.add_child(title)
	status_label = Label.new()
	status_label.text = "DOWNTOWN  |  ON FOOT  |  Explore the city"
	status_label.add_theme_color_override("font_color", Color(0.88,0.94,1))
	box.add_child(status_label)
	_add_button("▲", Vector2(74, -1), Vector2(58,58), "forward")
	_add_button("◀", Vector2(12, 60), Vector2(58,58), "left")
	_add_button("▼", Vector2(74, 60), Vector2(58,58), "back")
	_add_button("▶", Vector2(136, 60), Vector2(58,58), "right")
	_add_button("ACTIE / AUTO", Vector2(-190, -78), Vector2(170,58), "interact", true)
	_add_button("CAMERA", Vector2(-190, -12), Vector2(170,48), "camera", true)

func _add_button(caption: String, offset: Vector2, size: Vector2, action: String, right_side := false) -> void:
	var b := Button.new()
	b.text = caption
	b.custom_minimum_size = size
	b.position = Vector2(18, get_viewport().get_visible_rect().size.y - 145) + offset if not right_side else Vector2(get_viewport().get_visible_rect().size.x - 205, get_viewport().get_visible_rect().size.y - 105) + offset
	b.add_theme_font_size_override("font_size", 17)
	var normal := StyleBoxFlat.new()
	normal.bg_color = Color(0.015,0.07,0.12,0.82)
	normal.border_color = Color(0.12,0.75,0.95,0.9)
	normal.set_border_width_all(2)
	normal.corner_radius_top_left = 12
	normal.corner_radius_top_right = 12
	normal.corner_radius_bottom_left = 12
	normal.corner_radius_bottom_right = 12
	b.add_theme_stylebox_override("normal", normal)
	b.add_theme_color_override("font_color", Color(0.72,0.95,1))
	b.button_down.connect(func(): _button_action(action, true))
	b.button_up.connect(func(): _button_action(action, false))
	hud.add_child(b)

func _button_action(action: String, pressed: bool) -> void:
	match action:
		"forward": touch_move.y = -1.0 if pressed else (0.0 if touch_move.y < 0 else touch_move.y)
		"back": touch_move.y = 1.0 if pressed else (0.0 if touch_move.y > 0 else touch_move.y)
		"left": touch_move.x = -1.0 if pressed else (0.0 if touch_move.x < 0 else touch_move.x)
		"right": touch_move.x = 1.0 if pressed else (0.0 if touch_move.x > 0 else touch_move.x)
		"interact":
			if pressed: _toggle_vehicle()
		"camera":
			if pressed and player: player.toggle_camera()

func _toggle_vehicle() -> void:
	if player.global_position.distance_to(car.global_position) > 5.0 and not drive_mode:
		status_label.text = "Walk closer to the car to enter it."
		return
	drive_mode = not drive_mode
	if drive_mode:
		player.visible = false
		player.set_physics_process(false)
		car.set_physics_process(true)
		car.get_node("Camera3D").current = true
		status_label.text = "DOWNTOWN  |  DRIVING  |  Touch controls"
	else:
		player.global_position = car.global_position + Vector3(2, 0.3, 0)
		player.visible = true
		player.set_physics_process(true)
		car.set_physics_process(false)
		status_label.text = "DOWNTOWN  |  ON FOOT  |  Explore the city"

func _process(_delta: float) -> void:
	if drive_mode:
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
		if drive_mode:
			car.rotate_y(-drag_delta.x * 0.004)
		else:
			player.rotate_camera(-drag_delta.x * 0.004, -drag_delta.y * 0.003)
