extends VBoxContainer

@onready var new_item_button: Button = $NewItemButton


const TODO_ITEM = preload("uid://b5ianpgrtkydm")


var all_todo_items := [TodoItem] ## Used to handle deletion criteria
#var complete_todo_items   := []
#var incomplete_todo_items := []

var _initial : Control
var most_recent_item : Control


func _ready() -> void:
	all_todo_items.clear()
	add_to_group("save_manager")
	new_item_button.connect("pressed", _add_new_item)
	
	if all_todo_items.is_empty():
		_add_new_item()


## Adds a new todo item only if the previous one has text
func _add_new_item() -> void:
	var x 
	if all_todo_items.size() <= 0:
			x = TODO_ITEM.instantiate() as TodoItem
			x.connect("created", _item_created)
			_initial = x
			most_recent_item = x
			
			add_child(x)
			new_item_button.reparent(x)
			new_item_button.reparent(self)
		
	if most_recent_item:
		if most_recent_item.text_entered == true:
			x = TODO_ITEM.instantiate() as TodoItem
			x.connect("created", _item_created)
			
			add_child(x)
			
			most_recent_item = x
			
			new_item_button.reparent(x)
			new_item_button.reparent(self)
		
		if x:
			x.connect("completed", _item_completed)
			x.connect("not_completed", _item_not_completed)
			x.connect("deleted", _item_deleted)
		
	## ie, if the previous entry that ISNT the intial is removed, default to initial state
	## The initial entry cant be removed, so that isnt an issue
	## If an entry is removed and there is still another entry (not the initial), this isnt called
	else: 
		most_recent_item = _initial
		_add_new_item()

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
	## Fixes problem of cross being hoverable on multiple entries due to mouse detection handling
	for item in all_todo_items:
		item._hide_cross()
