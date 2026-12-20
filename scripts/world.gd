extends Node3D

const PLAYER_SCRIPT = preload("res://scripts/player.gd")
const CAR_SCRIPT = preload("res://scripts/car.gd")
const JOYSTICK_SCRIPT = preload("res://scripts/virtual_joystick.gd")

var player: CharacterBody3D
var car: CharacterBody3D
var cars: Array[CharacterBody3D] = []
var joystick: Control
var hud: CanvasLayer
var status_label: Label
var driving := false
var touch_move := Vector2.ZERO
var held_buttons := {"forward": false, "back": false, "left": false, "right": false}
var look_finger := -1
var move_finger := -1
var last_touch := Vector2.ZERO
var cash := 500
var wanted_level := 0
var mission_active := false
var mission_complete := false
var mission_marker: MeshInstance3D
var shop_cooldown := 0.0
var weapon_equipped := false
var game_info: Label
var weapon_model: Node3D
var fire_cooldown := 0.0
var loading_layer: CanvasLayer
var loading_label: Label

func _ready() -> void:
	_show_loading_screen()
	_create_environment()
	await get_tree().process_frame
	_set_loading_text("STAD AAN HET LADEN...")
	await _create_city()
	_set_loading_text("PERSONAGE LADEN...")
	_create_player()
	await get_tree().process_frame
	_create_arcade_weapon()
	_set_loading_text("VOERTUIGEN LADEN...")
	_create_car()
	await get_tree().process_frame
	_set_loading_text("WINKELS EN MISSIES LADEN...")
	_create_shops()
	_create_citizens()
	_create_mission_marker()
	_create_hud()
	loading_layer.queue_free()

func _show_loading_screen() -> void:
	loading_layer = CanvasLayer.new()
	loading_layer.layer = 100
	add_child(loading_layer)
	var background := ColorRect.new()
	background.color = Color(0.025, 0.045, 0.07)
	background.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	loading_layer.add_child(background)
	loading_label = Label.new()
	loading_label.text = "GRAND THEFT TEMU\nWERELD STARTEN..."
	loading_label.position = Vector2(36.0, 300.0)
	loading_label.add_theme_color_override("font_color", Color(0.35, 0.9, 1.0))
	loading_label.add_theme_font_size_override("font_size", 30)
	loading_layer.add_child(loading_label)

func _set_loading_text(value: String) -> void:
	loading_label.text = "GRAND THEFT TEMU\n" + value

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
	# Ultra-light startup scene for Android: a small playable test area.
	_add_box(self, Vector3(0.0, -0.65, 0.0), Vector3(72.0, 1.0, 72.0), Color(0.12, 0.25, 0.15), true)
	_add_box(self, Vector3(0.0, -0.02, 0.0), Vector3(8.0, 0.16, 72.0), Color(0.075, 0.085, 0.095), false)
	_add_box(self, Vector3(0.0, -0.02, 0.0), Vector3(72.0, 0.16, 8.0), Color(0.075, 0.085, 0.095), false)
	_add_box(self, Vector3(0.0, 0.075, 0.0), Vector3(0.12, 0.035, 66.0), Color(0.55, 0.53, 0.43), false)
	_add_box(self, Vector3(0.0, 0.075, 0.0), Vector3(66.0, 0.035, 0.12), Color(0.55, 0.53, 0.43), false)
	# Four simple landmarks; detailed buildings are added only after startup is stable.
	_add_box(self, Vector3(-23.0, 3.0, -23.0), Vector3(10.0, 6.0, 10.0), Color(0.34, 0.39, 0.43), false)
	_add_box(self, Vector3(23.0, 4.0, -23.0), Vector3(11.0, 8.0, 10.0), Color(0.56, 0.43, 0.33), false)
	_add_box(self, Vector3(-23.0, 3.5, 23.0), Vector3(10.0, 7.0, 11.0), Color(0.27, 0.35, 0.42), false)
	_add_box(self, Vector3(23.0, 4.5, 23.0), Vector3(11.0, 9.0, 10.0), Color(0.49, 0.51, 0.52), false)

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
	player.position = Vector3(0.0, -0.18, 8.0)
	add_child(player)

func _create_car() -> void:
	car = _spawn_car(Vector3(5.0, 0.8, 8.0), "SPORT", Color(0.72, 0.035, 0.025), 1.0, 34.0, true)

func _spawn_car(at: Vector3, model: String, paint: Color, scale: float, speed: float, usable: bool) -> CharacterBody3D:
	var vehicle := CharacterBody3D.new()
	vehicle.set_script(CAR_SCRIPT)
	vehicle.set("model_name", model)
	vehicle.set("paint_color", paint)
	vehicle.set("body_scale", scale)
	vehicle.set("max_speed", speed)
	vehicle.set("driveable", usable)
	vehicle.position = at
	add_child(vehicle)
	cars.append(vehicle)
	return vehicle

func _nearest_car() -> CharacterBody3D:
	var nearest: CharacterBody3D = null
	var best_distance := 999999.0
	for vehicle in cars:
		var distance := player.global_position.distance_to(vehicle.global_position)
		if distance < best_distance:
			best_distance = distance
			nearest = vehicle
	return nearest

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

	joystick = Control.new()
	joystick.set_script(JOYSTICK_SCRIPT)
	joystick.position = Vector2(24.0, get_viewport().get_visible_rect().size.y - 190.0)
	joystick.size = Vector2(156.0, 156.0)
	joystick.z_index = 20
	joystick.mouse_filter = Control.MOUSE_FILTER_IGNORE
	hud.add_child(joystick)
	_add_control_button("VUUR", Vector2(-150.0, -190.0), Vector2(132.0, 44.0), "fire", true)
	_add_control_button("ACTIE", Vector2(-150.0, -138.0), Vector2(132.0, 48.0), "interact", true)
	_add_control_button("MISSIE", Vector2(-150.0, -84.0), Vector2(132.0, 44.0), "mission", true)
	_add_control_button("WAPEN", Vector2(-150.0, -34.0), Vector2(132.0, 44.0), "weapon", true)
	_add_control_button("CAMERA", Vector2(-150.0, 16.0), Vector2(132.0, 42.0), "camera", true)
	_add_move_button("▲", "forward", Vector2(430.0, get_viewport().get_visible_rect().size.y - 178.0))
	_add_move_button("◀", "left", Vector2(360.0, get_viewport().get_visible_rect().size.y - 108.0))
	_add_move_button("▼", "back", Vector2(430.0, get_viewport().get_visible_rect().size.y - 38.0))
	_add_move_button("▶", "right", Vector2(500.0, get_viewport().get_visible_rect().size.y - 108.0))
	game_info = Label.new()
	game_info.position = Vector2(16.0, 100.0)
	game_info.add_theme_color_override("font_color", Color(1.0, 0.88, 0.45))
	game_info.add_theme_font_size_override("font_size", 15)
	hud.add_child(game_info)
	_update_game_info()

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

func _add_move_button(caption: String, action: String, at: Vector2) -> void:
	var button := Button.new()
	button.text = caption
	button.position = at
	button.custom_minimum_size = Vector2(62.0, 62.0)
	button.add_theme_font_size_override("font_size", 25)
	button.add_theme_color_override("font_color", Color(0.82, 0.96, 1.0))
	var style := StyleBoxFlat.new()
	style.bg_color = Color(0.015, 0.07, 0.12, 0.82)
	style.border_color = Color(0.12, 0.75, 0.95, 0.9)
	style.set_border_width_all(2)
	style.set_corner_radius_all(14)
	button.add_theme_stylebox_override("normal", style)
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
	if action == "fire":
		if not weapon_equipped:
			weapon_equipped = true
			weapon_model.visible = true
		_fire_arcade_pulse()
	elif action == "interact":
		_interact_world()
	elif action == "mission":
		_start_or_finish_mission()
	elif action == "weapon":
		weapon_equipped = not weapon_equipped
		weapon_model.visible = weapon_equipped
		game_info.text = "Futuristische pulse-tool: " + ("uitgerust" if weapon_equipped else "opgeborgen")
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
		var nearby := _nearest_car()
		if nearby == null or player.global_position.distance_to(nearby.global_position) > 5.0:
			status_label.text = "LOOP NAAR EEN AUTO"
			return
		car = nearby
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

func _process(delta: float) -> void:
	shop_cooldown = maxf(0.0, shop_cooldown - delta)
	fire_cooldown = maxf(0.0, fire_cooldown - delta)
	if mission_marker != null:
		mission_marker.rotate_y(delta * 0.8)
	if driving:
		car.set_touch_input(touch_move)
	else:
		player.set_touch_input(touch_move)

func _input(event: InputEvent) -> void:
	var viewport_size := get_viewport().get_visible_rect().size
	var stick_center := Vector2(102.0, viewport_size.y - 112.0)
	if event is InputEventScreenTouch:
		if event.pressed:
			if event.position.x < viewport_size.x * 0.48 and event.position.y > viewport_size.y * 0.48 and move_finger == -1:
				move_finger = event.index
				_update_move_from_screen(event.position, stick_center)
			elif event.position.x > viewport_size.x * 0.48 and look_finger == -1:
				look_finger = event.index
				last_touch = event.position
		else:
			if event.index == move_finger:
				move_finger = -1
				touch_move = Vector2.ZERO
			if event.index == look_finger:
				look_finger = -1
	elif event is InputEventScreenDrag:
		if event.index == move_finger:
			_update_move_from_screen(event.position, stick_center)
		elif event.index == look_finger:
			var drag_delta: Vector2 = event.position - last_touch
			last_touch = event.position
			if driving:
				car.rotate_y(-drag_delta.x * 0.004)
			else:
				player.rotate_camera(-drag_delta.x * 0.004, -drag_delta.y * 0.003)

func _update_move_from_screen(screen_pos: Vector2, stick_center: Vector2) -> void:
	var offset := (screen_pos - stick_center) / 58.0
	touch_move = offset.limit_length(1.0)


func _create_shops() -> void:
	var shop_data := [
		{"pos": Vector3(-13.0, 0.0, -13.0), "name": "TEMU MART", "color": Color(0.08, 0.55, 0.82)},
		{"pos": Vector3(13.0, 0.0, -13.0), "name": "AUTO CLUB", "color": Color(0.82, 0.28, 0.08)},
		{"pos": Vector3(-13.0, 0.0, 13.0), "name": "24/7 SHOP", "color": Color(0.12, 0.62, 0.35)}
	]
	for item in shop_data:
		var root := Node3D.new()
		root.position = item["pos"]
		add_child(root)
		_add_box(root, Vector3(0.0, 2.2, 0.0), Vector3(9.0, 4.4, 6.0), Color(0.23, 0.27, 0.32), true)
		_add_box(root, Vector3(0.0, 3.9, 3.08), Vector3(8.4, 0.65, 0.18), item["color"], false)
		_add_box(root, Vector3(0.0, 1.35, 3.1), Vector3(2.3, 2.7, 0.16), Color(0.06, 0.18, 0.23), false)
		var sign := Label3D.new()
		sign.text = item["name"]
		sign.position = Vector3(0.0, 3.0, 3.22)
		sign.font_size = 48
		sign.modulate = Color(0.9, 0.98, 1.0)
		root.add_child(sign)

func _create_citizens() -> void:
	# NPCs disabled in the mobile stability build.
	return

func _create_mission_marker() -> void:
	mission_marker = MeshInstance3D.new()
	var marker_mesh := CylinderMesh.new()
	marker_mesh.top_radius = 0.9
	marker_mesh.bottom_radius = 0.9
	marker_mesh.height = 0.18
	mission_marker.mesh = marker_mesh
	mission_marker.position = Vector3(0.0, 0.18, -19.0)
	var marker_mat := StandardMaterial3D.new()
	marker_mat.albedo_color = Color(0.1, 0.85, 1.0)
	marker_mat.emission_enabled = true
	marker_mat.emission = Color(0.05, 0.5, 0.9)
	mission_marker.material_override = marker_mat
	add_child(mission_marker)
	var marker_text := Label3D.new()
	marker_text.text = "MISSIE"
	marker_text.position = Vector3(0.0, 1.8, -19.0)
	marker_text.font_size = 52
	marker_text.modulate = Color(0.2, 0.9, 1.0)
	add_child(marker_text)

func _interact_world() -> void:
	if not driving:
		var nearby := _nearest_car()
		if nearby != null and player.global_position.distance_to(nearby.global_position) <= 5.0:
			_toggle_vehicle()
			return
	if driving:
		_toggle_vehicle()
		return
	var shop_positions := [Vector3(-13.0, 0.0, -13.0), Vector3(13.0, 0.0, -13.0), Vector3(-13.0, 0.0, 13.0)]
	for shop_pos in shop_positions:
		if player.global_position.distance_to(shop_pos + Vector3(0.0, 0.0, 3.0)) < 9.0:
			if shop_cooldown > 0.0:
				game_info.text = "Wacht even voordat je opnieuw handelt."
				return
			cash += 100
			wanted_level = mini(5, wanted_level + 1)
			shop_cooldown = 8.0
			_update_game_info()
			game_info.text = "FICTIEVE OVERVAL: +$100  |  Politie-alert +1"
			return
	game_info.text = "Ga dichter bij je auto, een winkel of de missie-marker staan."

func _start_or_finish_mission() -> void:
	if driving:
		game_info.text = "Stap eerst uit om de missie te starten."
		return
	if player.global_position.distance_to(Vector3(0.0, 0.0, -19.0)) > 8.0:
		game_info.text = "Volg de blauwe MISSIE-marker op het plein."
		return
	if not mission_active and not mission_complete:
		mission_active = true
		game_info.text = "MISSIE: breng het pakket naar de blauwe zone bij de auto!"
	elif mission_active:
		if player.global_position.distance_to(car.global_position) < 7.0:
			mission_active = false
			mission_complete = true
			cash += 250
			_update_game_info()
			game_info.text = "MISSIE VOLTOOID! +$250"
		else:
			game_info.text = "Pakket bezorgen: ga naar je rode auto."
	else:
		game_info.text = "Nieuwe missies komen in de volgende update."

func _update_game_info() -> void:
	if game_info != null:
		game_info.text = "GELD: $" + str(cash) + "   POLITIE: " + str(wanted_level) + "/5"


func _create_arcade_weapon() -> void:
	weapon_model = Node3D.new()
	weapon_model.position = Vector3(0.42, 1.18, -0.48)
	weapon_model.visible = false
	player.add_child(weapon_model)
	var body := MeshInstance3D.new()
	var body_mesh := BoxMesh.new()
	body_mesh.size = Vector3(0.18, 0.2, 0.62)
	body.mesh = body_mesh
	var body_material := StandardMaterial3D.new()
	body_material.albedo_color = Color(0.035, 0.12, 0.18)
	body_material.metallic = 0.55
	body_material.roughness = 0.28
	body.material_override = body_material
	weapon_model.add_child(body)
	var core := MeshInstance3D.new()
	var core_mesh := BoxMesh.new()
	core_mesh.size = Vector3(0.19, 0.06, 0.3)
	core.mesh = core_mesh
	core.position.y = 0.11
	var glow := StandardMaterial3D.new()
	glow.albedo_color = Color(0.05, 0.9, 1.0)
	glow.emission_enabled = true
	glow.emission = Color(0.02, 0.65, 1.0)
	core.material_override = glow
	weapon_model.add_child(core)

func _fire_arcade_pulse() -> void:
	if not weapon_equipped or driving or fire_cooldown > 0.0:
		return
	fire_cooldown = 0.35
	var pulse := MeshInstance3D.new()
	var pulse_mesh := SphereMesh.new()
	pulse_mesh.radius = 0.16
	pulse_mesh.height = 0.32
	pulse.mesh = pulse_mesh
	var pulse_material := StandardMaterial3D.new()
	pulse_material.albedo_color = Color(0.1, 0.9, 1.0)
	pulse_material.emission_enabled = true
	pulse_material.emission = Color(0.05, 0.65, 1.0)
	pulse.material_override = pulse_material
	var camera := player.get_node("CameraPivot/Camera3D") as Camera3D
	pulse.global_position = camera.global_position + (-camera.global_transform.basis.z * 1.0)
	add_child(pulse)
	var destination := pulse.global_position + (-camera.global_transform.basis.z * 28.0)
	var tween := create_tween()
	tween.tween_property(pulse, "global_position", destination, 0.28)
	tween.tween_callback(pulse.queue_free)
