extends Node
class_name SessionManager
## THIS SCRIPT IS A MESS...
@export var has_been_saved := false
var children : Array[Node]
var savable_items : Array
var _resource = SessionDataResource.new()
var _loaded_resource = SessionDataResource.new()
var FILEPATH := "" ## To be added during save. Not yet implemented anywhere
var save_dict : Dictionary

func _ready() -> void:
	add_to_group("session_manager")
	
	_resource.uid = ResourceUID.create_id()
	_resource.creation_date = Time.get_date_string_from_system()
	_resource.creation_time = Time.get_time_string_from_system()
	
	if not Globals.active_session_manager:
		Globals.active_session_manager = self

## Default title if none set
	if _resource.title.is_empty():
		var x = str("New session ", _resource.creation_date)
		x = x.replace(":",".") # Colons not allowed in file names - OS rules
		_resource.title = x
		
	#print(_resource.to_dict()) ## DEBUG PRINT

#endregion
