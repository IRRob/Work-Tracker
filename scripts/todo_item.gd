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


var UID := ""
var _resource := TodoItemResource.new() ## The data and format to be saved


# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	add_to_group("save")
	
	if not has_uid:
		UID = str(randi())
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
	if checked: ## Marked as complete
		is_complete = true
		completed.emit(self)
		
		# Resource
		_update_resource(false)
		#Font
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
	#if not self == get_parent()._initial: # Prevent default initial entry being removed
		#deletion_button_hbox.visible = true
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
	deleted.emit(self)
	_resource = null
	self.queue_free()
	
#endregion

## Compiles all variables of the todo item into a nice dict which is then used
## as a line item by the session manager.
func _update_resource(removing_completion : bool) -> void:

	_resource.UID = UID
	_resource.is_complete = is_complete
	_resource.completion_time = _resource.get_time()
	
	## Only save the item if there it actually has content
	if text_entered:
		_resource.text = text_edit.text
		
## It's been about 4 months since I worked on this so I don't know what this is for.
## I think its for marking a previously complete item as incomplete, therefore
## removing the completion time :)
	if removing_completion:
		_resource.completion_time = ""


## Why have I done it like this? Should probably fix...
## ^ This comment is from many months ago and I don't know what it refers to
func save_data():
	_update_resource(false)
