extends Resource
class_name SessionDataResource

var uid := 0
var creation_date := ""
var creation_time := ""
var duration := ""
var title := ""

var todo_items := []
var notes := ""

func to_dict() -> Dictionary:
	var dict := {
		"Version" : str("WTv", Globals.current_version),
		"UID" : uid,
		"Title" : title,
		"Creation date" : creation_date,
		"Creation time" : creation_time,
		"Session duration" : duration,
		"Todo Items" : todo_items,
		"Notes" : notes
	}
	
	return dict
