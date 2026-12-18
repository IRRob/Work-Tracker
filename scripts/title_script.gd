extends LineEdit


func _ready() -> void:
	add_to_group("save")
	add_to_group("load")
	await get_tree().create_timer(0.1).timeout
	self.text = str("New session ", Globals.active_session_manager._resource.creation_date)

func save_data() -> void:
	Globals.active_session_manager._resource.title = self.text
	
func load_data() -> void:
	self.text = Globals.active_session_manager._loaded_resource.title
