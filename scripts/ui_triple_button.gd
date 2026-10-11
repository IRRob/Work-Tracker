extends AspectRatioContainer

@onready var minimise_button: Button = $TBCHbox/LeftButton/AspectRatioContainer/MinimiseButton
@onready var maximise_button: Button = $TBCHbox/MiddleButton/AspectRatioContainer/MaximiseButton
@onready var close_button:    Button = $TBCHbox/RightButton/AspectRatioContainer/CloseButton


func _ready() -> void:
	minimise_button.connect("pressed", _minimise_pressed)
	maximise_button.connect("pressed", _maximise_pressed)
	close_button.connect("pressed", _close_pressed)



func _minimise_pressed() -> void:
	get_tree().root.mode = Window.MODE_MINIMIZED

## Toggle between fullscreen or windowed
func _maximise_pressed() -> void:
	if get_tree().root.mode == Window.Mode.MODE_FULLSCREEN:
		get_tree().root.mode = Window.Mode.MODE_WINDOWED
	
	else: get_tree().root.mode = Window.MODE_FULLSCREEN


func _close_pressed() -> void:
	get_tree().quit() ## CHANGE
