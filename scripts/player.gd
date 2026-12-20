extends CharacterBody3D

const WALK_SPEED := 6.2
const TURN_SPEED := 2.5
const GRAVITY := 24.0

var touch_input := Vector2.ZERO
var camera_pivot: Node3D
var camera: Camera3D
var camera_pitch := -0.18
var character_visual: Node3D
var animation_player: AnimationPlayer
var idle_animation := ""
var walk_animation := ""

func _ready() -> void:
	# Load the rigged GLB character while keeping movement and collision on this node.
	var character_scene: PackedScene = preload("res://assets/characters/lod1.glb")
	character_visual = character_scene.instantiate() as Node3D
	if character_visual:
		character_visual.name = "CharacterVisual"
		character_visual.position = Vector3.ZERO
		character_visual.scale = Vector3.ONE
		add_child(character_visual)
		_find_character_animations()
		_play_idle()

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

func _find_character_animations() -> void:
	if not character_visual:
		return
	var players := character_visual.find_children("*", "AnimationPlayer", true, false)
	for candidate in players:
		if candidate is AnimationPlayer:
			animation_player = candidate as AnimationPlayer
			break
	if not animation_player:
		return
	for animation_name in animation_player.get_animation_list():
		var key := animation_name.to_lower()
		if idle_animation.is_empty() and (key.contains("idle") or key.contains("stand")):
			idle_animation = animation_name
		if walk_animation.is_empty() and key.contains("walk"):
			walk_animation = animation_name

func _play_idle() -> void:
	if animation_player and not idle_animation.is_empty():
		if animation_player.current_animation != idle_animation:
			animation_player.play(idle_animation)

func _play_walk() -> void:
	if animation_player and not walk_animation.is_empty():
		if animation_player.current_animation != walk_animation:
			animation_player.play(walk_animation)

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
	if absf(forward_amount) > 0.08:
		_play_walk()
	else:
		_play_idle()
