extends LineEdit
## stupid and disgusting.
## Quick link to directly set title whenever lineedit is updated
## Repeat of code from SaveLoadCluster

var sm : SessionManager

func _ready() -> void:
	connect("text_changed", _update_title)
	await get_tree().create_timer(0.1).timeout
	sm = get_tree().get_first_node_in_group("session_manager")

	text = sm.FILEPATH

func _update_title(_text : String) -> void:
	sm._resource.title = _text
