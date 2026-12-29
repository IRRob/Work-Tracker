extends AspectRatioContainer

@onready var save_button: Button = $TBCHbox/LeftButton/AspectRatioContainer/SaveButton
@onready var load_button: Button = $TBCHbox/MiddleButton/AspectRatioContainer/LoadButton


var sm : SessionManager

func _ready() -> void:
	save_button.connect("pressed", _save_pressed)
	load_button.connect("pressed", _load_pressed)
	find_session_manager()


## Find the current session manager (will only ever be one)
## Delay needed to give everything time to instantialise
func find_session_manager() -> void:
	await get_tree().create_timer(0.1).timeout
	sm = get_tree().get_first_node_in_group("session_manager")

func _input(_event: InputEvent) -> void:
	if Input.is_action_just_pressed("quick_save"):
		_save_pressed()


## Called when the save button is pressed.
## Run the compile function on the SessionManager which converts all relevant data into JSON
func _save_pressed() -> void:
	if sm:
		Globals.emit_signal("pause_timer", true)
		get_tree().call_group("save", "save_data")
		if not sm.has_been_saved:
			open_dir_save() # Open FileDialog to select location. Will  also be used in Save As
		else:
			save_data()

## Actually saves data to a file on the PC as a sting which is populated with SessionData dictionary resource
func save_data() -> void:
	var _save_data = FileAccess.open(sm.FILEPATH, FileAccess.WRITE)
	
	if _save_data: ## If there is data to save, format it then store it on disk
		
		_save_data.store_string(JSON.stringify(sm._resource.to_dict(), "\t") )
		sm.has_been_saved = true # Conditional flag for displaying FileDialog box before save occurs
		print("saved to: ", sm.FILEPATH)
		
	else: printerr("Saving: ", FileAccess.get_open_error())


## Opens the save file dialog box and applies initial config and location
func open_dir_save() -> void:
	var fd = FileDialog.new()
	
	fd.set_access(fd.ACCESS_FILESYSTEM)
	fd.file_mode = FileDialog.FILE_MODE_SAVE_FILE
	fd.recent_list_enabled = true
	fd.add_filter("*.JSON", "JSON Files")
	fd.current_file = sm._resource.title
	add_child(fd) ## Added to session manager node as child... Maybe? DOesnt show up but it is there somewhere
	fd.popup_centered_ratio()
	fd.file_selected.connect(_set_dir)
	
	
## Gets the filepath from open_dir_save() and assigns it to the SessionManager, before saving using save_data()
func _set_dir(dir : String) -> void:
	sm.FILEPATH = dir
	prints("SAVE: Filepath: ", sm.FILEPATH)
	save_data()


func _load_pressed():
	var fd = FileDialog.new()
	
	fd.set_access(fd.ACCESS_FILESYSTEM)
	fd.file_mode = FileDialog.FILE_MODE_OPEN_FILE
	fd.recent_list_enabled = true
	fd.add_filter("*.JSON", "JSON Files")
	
	add_child(fd) ## Added to session manager node as child... Maybe? DOesnt show up but it is there somewhere
	fd.popup_centered_ratio()
	fd.file_selected.connect(_load_from_dir)



func _load_from_dir(dir : String) -> void:
	sm.FILEPATH = dir
	var data : Dictionary 
	var _saved_data = FileAccess.open(dir, FileAccess.READ)
	
	if _saved_data == null:
		push_error("Could not open file")
	
	sm.has_been_saved = true ## If it has been loaded, it must have been saved. Dialog box not necessary
	
	var content := _saved_data.get_as_text()
	#print("Contents:------\n\n", content)
	
	var json = JSON.new()
	var parsed = json.parse(content)
	
	if parsed == OK:
		data = json.data
		print("Parsed successfully")
		#print(parsed)
	else:
		print("JSON parsing failed!")
		print("Error: ", json.get_error_message())
		print("Line: ", json.get_error_line())
		print("Source: ", json.get_error_message())
	
	sm._loaded_resource.uid = data.get("UID")
	sm._loaded_resource.title = data.get("Title")
	sm._loaded_resource.creation_date = data.get("Creation date")
	sm._loaded_resource.creation_time = data.get("Creation time")
	sm._loaded_resource.duration = data.get("Session duration")
	sm._loaded_resource.todo_items = data.get("Todo Items")
	sm._loaded_resource.notes = data.get("Notes")
	
	get_tree().call_group("load", "load_data")
