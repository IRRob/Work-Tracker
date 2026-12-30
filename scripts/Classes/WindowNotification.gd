extends Node
class_name WindowNotification

## Called externally, eg. when reminder_timer reaches 0
func notify() -> void:
	## Request focus if not already
	DisplayServer.window_request_attention()
