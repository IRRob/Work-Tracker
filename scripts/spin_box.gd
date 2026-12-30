extends SpinBox

# Label used to display spinbox contents
@export var _label : Label 


func _ready() -> void:
	
	connect("value_changed", _update_label)

	
	# Hidden line edit attached to spinbox
	var le = self.get_line_edit()
	
	var transparent_bg = StyleBoxEmpty.new()
	
	# Remove text
	le.add_theme_color_override("font_color", Color.TRANSPARENT)
	le.add_theme_color_override("selection_color", Color.TRANSPARENT)
	le.add_theme_color_override("font_selected_color", Color.TRANSPARENT)
	
	# Remove background
	le.add_theme_stylebox_override("normal",    transparent_bg)
	le.add_theme_stylebox_override("focus",     transparent_bg)
	le.add_theme_stylebox_override("read_only", transparent_bg)
	
	# Remove caret
	le.add_theme_constant_override("caret_width", 0)

	
## Change label text to match spinbox value
func _update_label(val : float) -> void:
	_label.text = str(int(val)).pad_zeros(2)
