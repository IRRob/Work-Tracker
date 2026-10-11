extends AspectRatioContainer

@onready var save_button: Button = $TBCHbox/LeftButton/AspectRatioContainer/SaveButton
@onready var load_button: Button = $TBCHbox/MiddleButton/AspectRatioContainer/LoadButton


var sm : SessionManager

func _ready() -> void:
	save_button.connect("pressed", _save_pressed)	
	find_session_manager()


## Find the current session manager (will only ever be one)
## Delay needed to give everything time to instantialise
func find_session_manager() -> void:
	await get_tree().create_timer(0.1).timeout
	sm = get_tree().get_first_node_in_group("session_manager")


## Run the compile function on the SessionManager.. which then compiles all relevant data into JSON
func _save_pressed() -> void:
	if sm:
		sm.compile_data_to_save()
