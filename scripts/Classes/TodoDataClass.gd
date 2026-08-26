extends Resource
class_name TodoItemData

var creation_time   := ""
var completion_time := ""
var is_complete := false

var text := ""


func _init() -> void:
	creation_time = get_time()

func get_time() -> String:
	return Time.get_time_string_from_system()
