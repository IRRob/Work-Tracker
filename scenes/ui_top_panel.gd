extends Control

## Updated bastardisation of https://www.youtube.com/watch?v=alKdkRJy-iY

var is_being_dragged := false
var dragging_start_pos := Vector2i.ZERO

func _ready() -> void:
	connect("gui_input", _on_bar_grabbed)


## Check if the bar is being clicked on and if it is start the dragging op. Called by gui_input signal
func _on_bar_grabbed(event) -> void:
	if event is InputEventMouseButton:
		if event.button_index == MOUSE_BUTTON_LEFT and event.pressed:
			is_being_dragged = true
			dragging_start_pos =  DisplayServer.mouse_get_position()
		else:
			is_being_dragged = false ## Stop dragging



func _process(_delta: float) -> void:
	if is_being_dragged:
		var mouse_pos = DisplayServer.mouse_get_position()
		var difference = mouse_pos - dragging_start_pos
		## OS.set_window_position no longer exists, uses DisplayServer instead
		## also handles the mouse position now, instead of using global_mouse_pos from video
		DisplayServer.window_set_position(DisplayServer.window_get_position() + difference)
	
		dragging_start_pos = mouse_pos ## Follow mouse
