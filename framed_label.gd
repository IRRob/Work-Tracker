extends Control

@onready var texture_rect: TextureRect = $TextureRect
@onready var label: Label = $Label
@onready var texture_rect_2: TextureRect = $TextureRect2


#@export var _font_size := 25
@export var _text := ""
@export var frame_colour : Color


func _ready() -> void:
	label.text = _text
	texture_rect.self_modulate = frame_colour
	texture_rect_2.self_modulate = frame_colour

func save_data() -> void:
	Globals.active_session_manager._resource.notes = self.text
