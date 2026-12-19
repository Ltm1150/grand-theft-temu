extends Control

var elapsed := 0.0
var status_label: Label

func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var background := ColorRect.new()
	background.color = Color(0.055, 0.075, 0.105, 1.0)
	background.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(background)
	status_label = Label.new()
	status_label.text = "APP GESTART\n\nMINIMALE ANDROID-TEST\n\nAls je dit ziet, werkt de app-start."
	status_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	status_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	status_label.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	status_label.add_theme_color_override("font_color", Color(0.25, 0.95, 1.0))
	status_label.add_theme_font_size_override("font_size", 28)
	add_child(status_label)

func _process(delta: float) -> void:
	elapsed += delta
	if is_instance_valid(status_label):
		status_label.text = "APP GESTART\n\nMINIMALE ANDROID-TEST\n\nTijd actief: %.1f s" % elapsed
