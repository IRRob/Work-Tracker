extends Control
class_name TodoItem

@onready var check_box: CheckBox = $MarginContainer/HBox/CheckBox
@onready var text_edit: TextEdit = $MarginContainer/HBox/TextEdit

@onready var deletion_button_hbox: HBoxContainer = $MarginContainer/DeletionButtonHbox
@onready var confirm_button: Button = $MarginContainer/DeletionButtonHbox/ConfirmButton
@onready var cross_button: Button = $MarginContainer/DeletionButtonHbox/CrossButton


signal completed(item_instance : TodoItem)
signal not_completed(item_instance : TodoItem)
signal deleted(item_instance : TodoItem)

var is_complete  := false
var text_entered := false ## Used to determine whether a new TodoItem can be created

var _resource := TodoItemResource.new()


# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	add_to_group("save")
	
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


## Called wheenever text is changed in the textedit
func _text_entered() -> void:
	_update_vertical_size()
	
	# Resource
	_resource.text = text_edit.text
	 
	# Used to determine whether a new todo_item can be created in TodoItemVbox parent
	if text_edit.text.is_empty():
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
	if checked:
		is_complete = true
		completed.emit(self)
		
		# Resource
		_update_resource(false)
		
		text_edit.add_theme_color_override("font_color", Color.WEB_GREEN)
	else:
		is_complete = false
		not_completed.emit(self)
		
		# Resource
		_update_resource(true)
		
		# default font colour needed because the override changes the actual default?
		text_edit.add_theme_color_override("font_color", 
		text_edit.get_theme_color("default_font_color"))


#region A lot of nonsense for removing todo item

func _show_cross() -> void:
	if not self == get_parent()._initial: # Prevent default initial entry being removed
		deletion_button_hbox.visible = true


func _hide_cross() -> void:
	deletion_button_hbox.visible = false
	confirm_button.visible = false


func _cross_pressed() -> void:
	confirm_button.visible = true


func _remove_todo_item() -> void:
	deleted.emit(self)
	_resource = null
	self.queue_free()
	
#endregion


func _update_resource(removing_completion : bool) -> void:
	_resource.UID = str(ResourceUID.create_id())
	_resource.is_complete = is_complete
	_resource.text = text_edit.text
	_resource.completion_time = _resource.get_time()
		
	if removing_completion:
		_resource.completion_time = ""


## Why have I dont it like this? Should probably fix...
func save_data():
	_update_resource(false)
