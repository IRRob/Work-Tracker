extends Control
class_name TodoItem

@onready var check_box: CheckBox = $MarginContainer/HBox/CheckBox
@onready var text_edit: TextEdit = $MarginContainer/HBox/TextEdit

@onready var deletion_button_hbox: HBoxContainer = $MarginContainer/DeletionButtonHbox
@onready var confirm_button: Button = $MarginContainer/DeletionButtonHbox/ConfirmButton
@onready var cross_button: Button = $MarginContainer/DeletionButtonHbox/CrossButton


signal created(item_instance : TodoItem) ## This item has been created
signal completed(item_instance : TodoItem) ## This item has been marked as completed
signal not_completed(item_instance : TodoItem) ## This item has NOT been marked as completed
signal deleted(item_instance : TodoItem) ## This item is being marked for deletion

var is_complete  := false ## Has this item been harked as complete
var text_entered := false ## Used to determine whether a new TodoItem can be created
var has_uid := false ## Does this item have a UID assigned?


var UID := -1 ## If this remains -1 at any point something is wrong.
var _resource := TodoItemResource.new() ## The data and format to be saved
var _res_dict : Dictionary = {} ## Local access for resource data after to_dict is run from _resource



func _ready() -> void:
	
	if not has_uid:
		UID = randi()
		has_uid = true
	
	check_box.connect("toggled", _checkbox_ticked)
	text_edit.connect("text_changed", _text_entered)
	
	cross_button.connect("pressed", _cross_pressed)
	confirm_button.connect("pressed", _remove_todo_item)
	
	text_edit.connect("mouse_entered", _show_cross)
	$MarginContainer.connect("mouse_exited", _hide_cross)
	
	
	# Ensures correct sizing if entry loaded with text. Timer needed.
	if not text_edit.text.is_empty():
		await get_tree().create_timer(0.05).timeout
		_text_entered()
	
	created.emit(self)

## Called wheenever text is changed in the textedit
func _text_entered() -> void:
	_update_vertical_size()
	
	# Resource
	_resource.text = text_edit.text
	 
	# Used to determine whether a new todo_item can be created in TodoItemVbox parent
	# Checks whether there is text and if the 'text' only contains spaces, tabs, indents, etc and no characters
	if text_edit.text.strip_edges().is_empty():
		text_entered = false
	else:
		text_entered = true


## Resize to fit text correctly, and allow for dynamic sizing withing the vbox. 
## The text edit size is determined by fit_content. This is only for vbox correction.
func _update_vertical_size() -> void:
	if text_edit.size.y >= self.custom_minimum_size.y:
		var new_min = text_edit.size.y
		self.custom_minimum_size.y = new_min
		
	else: self.custom_minimum_size.y = 50


## What to do with the text formatting when the checkbox is toggled on / off
func _checkbox_ticked(checked : bool) -> void:
	if checked: ## Marked as complete
		is_complete = true
		completed.emit(self)
		
		# Resource
		_update_resource(false)
		# Font
		text_edit.add_theme_color_override("font_color", Color.WEB_GREEN)
	
	else: ## Not marked as complete
		is_complete = false
		not_completed.emit(self)
		
		# Resource
		_update_resource(true)
		
		# default font colour needed because the override changes the actual default?
		text_edit.add_theme_color_override("font_color", 
		text_edit.get_theme_color("default_font_color"))



#region A lot of nonsense for removing todo item
## Shows the cross for removing a todo item. Doesn't show for first item.
func _show_cross() -> void:
	var all_todo_items = get_parent().all_todo_items
	
	if all_todo_items.size() > 1:
		deletion_button_hbox.visible = true

## Hides the cross when not hovered on the todo item
func _hide_cross() -> void:
	deletion_button_hbox.visible = false
	confirm_button.visible = false

## Shows the confirmation option for item deletion
func _cross_pressed() -> void:
	confirm_button.visible = true

## Item is kil.
func _remove_todo_item() -> void:
	remove_todo_from_save()
	deleted.emit(self)
	_resource = null
	self.queue_free()
	
#endregion



## Compiles all variables of the todo item into a nice dict which is then used
## as a line item by the session manager.
func _update_resource(removing_completion : bool) -> void:
	if _resource.UID == -1: ## Should never be the true. Set in _ready but just in case...
		_resource.UID = UID
		
	_resource.is_complete = is_complete
	_resource.completion_time = _resource.get_time()
	
	## Only save the item if there it actually has content
	_resource.text = text_edit.text
	
	## Removes the completion time from an item when it is un-checked
	if removing_completion:
		_resource.completion_time = ""
	

	_res_dict = _resource.to_dict() ## Setting of local var, used for saving function


## Removes a TodoItem entry from the savable resource by finding its index position in the resource array
func remove_todo_from_save() -> void:
	var _global = Globals.active_session_manager._resource.todo_items
	
	for v in _global.size():
		if _global[v].get("UID") == UID:
			_global.remove_at(v) 
			break # Needed because _globals.size() changes when entry is removed, otherwise it tries to loop over old length
			
			#print("TODO_ITEM: UID found at index ", v, " and removed")


func save_todo() -> void:
	var _global = Globals.active_session_manager._resource.todo_items
	
	_update_resource(false) # Makes sure all data is up to date just before saving
	
	## If the text has been removed since the last save, get rid of the entry
	if not text_entered:
		remove_todo_from_save()
		
	## Updates todo items instead of creating a new entry when text is changed
	# I hate this.
	if text_entered:
		var exists := false
		for v in _global.size():
			if _global[v].get("UID") == UID:
				_global[v] = _res_dict
				
				#print("TODO_ITEM: UID found at index ", v)
				exists = true
				
		## If the entry doesnt already exist, create it
		if not exists:
			_global.append(_res_dict)
			#print("TODO_ITEM: No UID matched, entry added")
	
## Called by TodoItem manager, populates relevant fields with info from saved file.
func create_from_load(_status : bool, _completion_time : String, _content : String, _uid : int) -> void:
	is_complete = _status
	#completion_time =  _completion_time ## Change to date? Not currently used
	text_edit.text = str(_content)
	UID = _uid
	
	text_entered = true ## Fixes new item creation issues. Stuff can only save WITH text anyway so shouldnt cause a problem
	_update_resource(false) ## I don't think this is needed but it makes me feel good being here
	
	if is_complete:
		_checkbox_ticked(true) ## Box ticking :)
		check_box.button_pressed = true
