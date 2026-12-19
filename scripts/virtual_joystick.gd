extends Control

signal vector_changed(value: Vector2)

var active := false
var finger_id := -1
var knob := Vector2.ZERO
var radius := 58.0

func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_STOP
	queue_redraw()

func _draw() -> void:
	var center := size * 0.5
	draw_circle(center, radius + 10.0, Color(0.015, 0.025, 0.04, 0.5))
	draw_arc(center, radius, 0.0, TAU, 64, Color(0.35, 0.82, 0.95, 0.85), 3.0)
	draw_circle(center, radius - 3.0, Color(0.12, 0.2, 0.26, 0.38))
	var knob_pos := center + knob * radius
	draw_circle(knob_pos, 27.0, Color(0.12, 0.72, 0.9, 0.92))
	draw_arc(knob_pos, 27.0, 0.0, TAU, 48, Color(0.8, 0.96, 1.0, 0.95), 2.0)

func _gui_input(event: InputEvent) -> void:
	if event is InputEventScreenTouch:
		if event.pressed and finger_id == -1:
			finger_id = event.index
			active = true
			_update_knob(event.position)
		elif not event.pressed and event.index == finger_id:
			_release()
	elif event is InputEventScreenDrag and event.index == finger_id:
		_update_knob(event.position)
	elif event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT:
		if event.pressed:
			active = true
			_update_knob(event.position)
		else:
			_release()
	elif event is InputEventMouseMotion and active:
		_update_knob(event.position)

func _update_knob(local_pos: Vector2) -> void:
	var offset := (local_pos - size * 0.5) / radius
	knob = offset.limit_length(1.0)
	vector_changed.emit(knob)
	queue_redraw()

func _release() -> void:
	active = false
	finger_id = -1
	knob = Vector2.ZERO
	vector_changed.emit(Vector2.ZERO)
	queue_redraw()
