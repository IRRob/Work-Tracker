extends Node

var window_rect : Rect2
var window_size : Vector2

var session_elapsed_time := [] ## Seconds, Minutes, Hours, Days
var current_version := 0.5
#
#signal second_r_changed()
#signal second_l_changed()
#signal second_l_loop(steps : int, duration : float)
#signal minute_r_changed()
#signal minute_l_changed()
#signal hour_r_changed()
#signal hour_l_changed()
#signal day_r_changed()
#signal day_l_changed()
#signal timer_ended()

signal pause_timer(toggled : bool)

var active_session_manager : SessionManager = null
func _ready() -> void:
	await get_tree().create_timer(0.1).timeout
	active_session_manager = get_tree().get_first_node_in_group("session_manager")
	prints("GLOBALS: Active session manager: ", active_session_manager)
