extends VBoxContainer

@onready var new_item_button: Button = $NewItemButton


const TODO_ITEM = preload("uid://b5ianpgrtkydm")


var all_todo_items : Array[TodoItem]  = [] ## Used to handle deletion criteria
#var complete_todo_items   := []
#var incomplete_todo_items := []

var _initial : Control
var most_recent_item : Control


func _ready() -> void:
	add_to_group("save")
	add_to_group("load")
	
	new_item_button.connect("pressed", _add_new_item)
	
	if all_todo_items.is_empty():
		_add_new_item()


## Adds a new todo item only if the previous one has text
func _add_new_item() -> void:
	var x : TodoItem
	## Creates the initial entry. There will always be at least one as this is non-deletable.
	if all_todo_items.is_empty():
			x = TODO_ITEM.instantiate() as TodoItem
			_initial = x
			most_recent_item = x
			
	if most_recent_item:
		if most_recent_item.text_entered == true: ## Set in TodoItem. Also excludes whitespace only entry
			x = TODO_ITEM.instantiate() as TodoItem
			most_recent_item = x
		
	## ie, if the previous entry that ISNT the intial is removed, default to initial state
	## The initial entry cant be removed, so that isnt an issue
	## If an entry is removed and there is still another entry (not the initial), this isnt called
	else: 
		most_recent_item = _initial
		_add_new_item()
	
	## Connects signals to associated functions
	if x:
		x.connect("created", _item_created)
		x.connect("completed", _item_completed)
		x.connect("not_completed", _item_not_completed)
		x.connect("deleted", _item_deleted)
	
	## Keeps the "new item" button beneath the latest todoitem.
		new_item_button.reparent(x)
		add_child(x)
		
	new_item_button.reparent(self) ## Reclaims ownership from TodoItem into the TodoItemManager



func _item_created(_item : TodoItem) -> void:
	if not all_todo_items.has(_item):
		all_todo_items.append(_item)


func _item_completed(_item : TodoItem) -> void:
	prints(_item, "was completed")

	
func _item_not_completed(_item : TodoItem) -> void:
	prints(_item, "no longer completed")


func _item_deleted(_item : TodoItem) -> void:
	prints(_item, "was deleted")
	if all_todo_items.has(_item):
		all_todo_items.erase(_item)
	
		
	## Disgusting way of force hiding cross to stop every todo item being deleted.
	## Fixes problem of cross being hoverable on multiple entries due to bad mouse detection handling
	for item: TodoItem in all_todo_items:
		item._hide_cross()



## This is handled here, becuase it seems more logical, despite the literal logic being in the todo item.
func save_data() -> void:
	for item in all_todo_items:
		item.save_todo()


## Deletes all todoitems. Should only be called when loading data.
func clear_all_items():
	var z = all_todo_items.size() ## No compensation here because of array size of 1 becoming 0 (OOB)
	while z > 0:
		all_todo_items[z - 1]._remove_todo_item() ## Includes 0-index compensation.
		z -= 1



## Adds todo items from saved JSON data
func load_data() -> void:
	var data : Array = Globals.active_session_manager._loaded_resource.todo_items
	
	if not data.is_empty(): ## If there are no todo items, don't remove remove the initial one.
		clear_all_items() ## Blank slate for new items to be loaded into
	
	
	if all_todo_items.is_empty():
		for item: Dictionary in data:
			## Same as _add_new_item(), just kept separate. Could be added as arg to that func
			## but I don't want to because that func is already disgusting
			var x = TODO_ITEM.instantiate() as TodoItem
			
			x.connect("created", _item_created)
			x.connect("completed", _item_completed)
			x.connect("not_completed", _item_not_completed)
			x.connect("deleted", _item_deleted)
			
			add_child(x)
			
			## Passes data through to item from saved file
			x.create_from_load(
				item.get("Complete"), 
				item.get("Completion time"),
				item.get("Content"), 
				item.get("UID")
				)
				
			## Important to keep the new item button at the bottom of the Vscroll list
			new_item_button.reparent(x)
			most_recent_item = x
			
		new_item_button.reparent(self)
