extends Node

var window_rect : Rect2
var window_size : Vector2

var session_elapsed_time := [] ## Seconds, Minutes, Hours, Days


signal second_r_changed()
signal second_l_changed()
signal second_l_loop(steps : int, duration : float)
signal minute_r_changed()
signal minute_l_changed()
signal hour_r_changed()
signal hour_l_changed()
signal day_r_changed()
signal day_l_changed()
signal timer_ended()
