extends Resource
class_name TodoItemResource

var UID := ""
var creation_time   := ""
var completion_time := ""
var is_complete := false

var text := ""


func _init() -> void:
	creation_time = get_time()

## Also used for completion time, hence why its a discrete function
func get_time() -> String:
	return Time.get_time_string_from_system()


func to_dict() -> Dictionary:
	var dict := {
		"UID" : str(UID),
		"Creation time" : str(creation_time),
		"Complete" : str(is_complete),
		"Completion time" : str(completion_time),
		"Content" : str(text)
	}
	
	if not is_complete: dict.set("Completion time", "N/A")
	
	return dict
