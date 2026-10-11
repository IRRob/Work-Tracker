extends Resource
class_name SessionDataResource

var uid := ""
var creation_date := ""
var creation_time := ""
var duration := ""
var title := ""

var todo_items := []
var notes := ""

func to_dict() -> Dictionary:
	var dict := {
		"UID" : uid,
		"Title" : title,
		"Creation data" : creation_date,
		"Creation time" : creation_time,
		"Session Duration" : duration,
		"Todo Items" : todo_items,
		"Notes" : notes
	}
	
	return dict
