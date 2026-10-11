extends Node
class_name SessionManager


var children : Array[Node]
var savable_items : Array
var _resource = SessionDataResource.new()



func _ready() -> void:
	add_to_group("session_manager")
	
	_resource.uid = str(ResourceUID.create_id())
	_resource.creation_date = Time.get_date_string_from_system()
	_resource.creation_time = Time.get_time_string_from_system()


#region Compiling and Saving Data
func update_title(new_value : String) -> void:
	if not new_value.is_empty():
		_resource.title = new_value


## Loops through nodes marked "savable" ie. TodoItems and Notes, and converts resource data to dict --
## (for JSON formatting) before writing to session resource.
func compile_data_to_save():
	get_all_children_nodes(self, children) # FIND SAVABLE NODES
	_resource.todo_items.clear()           # Easiest way to handle node deletion
	
	for item in savable_items:
		if item: ## NEEDED FOT DEBUG TESTING, WHERE REMOVING/ ADDING STUFF IN SAME INSTANCE.
				 ## POSSIBLY NEEDED FOR FINAL? IF OPENING OLD SESSION AND CHANGING STUFF THERE? 
			
			item.save_data() # Make sure everything is written to resource at point of completion
			if item is TodoItem and not _resource.todo_items.has(item):
				_resource.todo_items.append(item._resource.to_dict())
		
			if item is TextEdit:
				_resource.notes = item.text

## Default title if none set
	if _resource.title.is_empty():
		_resource.title = str("New session ", _resource.creation_time)
		
	
	
	#print(_resource.to_dict()) ## DEBUG PRINT
	print(JSON.stringify(_resource.to_dict(), "\t"))


## Loops recursively through every node that is a child. Has to be done like this because 
## get_children(true) didn't work for me :(.
##Any node with "save" group is appended to array to be processed in compile_data_to_save(
func get_all_children_nodes(current_node, results : Array[Node]):
	children.clear()
	var all_children = current_node.get_children(true)
	
	for child in all_children:
		if not results.has(child):
			results.append(child)
			get_all_children_nodes(child, results)
			
			if not (savable_items.has(child) ) and child.is_in_group("save"):
				savable_items.append(child)
			if not (savable_items.has(child) ) and child.is_in_group("session_timer"):
				_resource.duration = child.duration
#endregion


func _input(_event: InputEvent) -> void:
	if Input.is_action_just_pressed("quick_save"):
		compile_data_to_save()
