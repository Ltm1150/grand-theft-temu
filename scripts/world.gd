extends Node3D

const PLAYER_SCRIPT = preload("res://scripts/player.gd")
const JOYSTICK_SCRIPT = preload("res://scripts/virtual_joystick.gd")

var player: CharacterBody3D
var touch_move := Vector2.ZERO
var joystick: Control
var status_label: Label

func _ready() -> void:
	# Diagnostic build: remove environment, cars, shops, weapons and async startup.
	# This isolates the player/camera and basic mobile rendering.
	var ground := MeshInstance3D.new()
	var ground_mesh := PlaneMesh.new()
	ground_mesh.size = Vector2(48.0, 48.0)
	ground.mesh = ground_mesh
	var ground_material := StandardMaterial3D.new()
	ground_material.albedo_color = Color(0.12, 0.25, 0.15)
	ground.material_override = ground_material
	ground.position.y = -0.08
	add_child(ground)

	var player_body := StaticBody3D.new()
	var floor_shape := CollisionShape3D.new()
	var floor_box := BoxShape3D.new()
	floor_box.size = Vector3(48.0, 0.2, 48.0)
	floor_shape.shape = floor_box
	floor_shape.position.y = -0.1
	player_body.add_child(floor_shape)
	add_child(player_body)

	player = CharacterBody3D.new()
	player.set_script(PLAYER_SCRIPT)
	player.position = Vector3(0.0, 0.2, 5.0)
	add_child(player)

	var hud := CanvasLayer.new()
	add_child(hud)
	status_label = Label.new()
	status_label.text = "TESTWERELD GESTART  |  DIAGNOSTISCHE BUILD"
	status_label.position = Vector2(18.0, 18.0)
	status_label.add_theme_color_override("font_color", Color(0.25, 0.95, 1.0))
	status_label.add_theme_font_size_override("font_size", 18)
	hud.add_child(status_label)

	joystick = Control.new()
	joystick.set_script(JOYSTICK_SCRIPT)
	joystick.position = Vector2(24.0, get_viewport().get_visible_rect().size.y - 190.0)
	joystick.size = Vector2(156.0, 156.0)
	joystick.z_index = 20
	joystick.vector_changed.connect(func(value: Vector2): touch_move = value)
	hud.add_child(joystick)

func _process(_delta: float) -> void:
	if is_instance_valid(player):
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
		player.rotate_camera(-drag_delta.x * 0.004, -drag_delta.y * 0.003)

var look_finger := -1
var last_touch := Vector2.ZERO
