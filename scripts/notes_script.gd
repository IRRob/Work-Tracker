extends TextEdit


# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	add_to_group("save")
	add_to_group("load")

func save_data() -> void:
	Globals.active_session_manager._resource.notes = self.text

func load_data() -> void:
	self.text = Globals.active_session_manager._loaded_resource.notes
