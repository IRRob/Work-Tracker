extends Node3D
@onready var s_m_clock_wheel_right: Node3D = $s_m_clock_wheel_right
@onready var s_m_clock_wheel_left: Node3D = $s_m_clock_wheel_left

@export var second_r := false
@export var second_l := false

@export var minute_r := false
@export var minute_l := false

@export var hour_r := false
@export var hour_l := false

@export var day_r := false
@export var day_l := false


func _ready() -> void:
	Globals.connect("timer_ended", reset_wheel_time)
	match true:
		second_r:
			Globals.connect("second_r_changed", rotate_single_digit)
			s_m_clock_wheel_right.visible = true
		second_l:
			Globals.connect("second_l_changed", rotate_single_digit)
			Globals.connect("second_l_loop", loop_digit)
			s_m_clock_wheel_right.visible = true
		minute_r:
			Globals.connect("minute_r_changed", rotate_single_digit)
			s_m_clock_wheel_right.visible = true
		minute_l:
			Globals.connect("minute_l_changed", rotate_single_digit)
			s_m_clock_wheel_left.visible = true
		hour_r:
			Globals.connect("hour_r_changed", rotate_single_digit)
		hour_l:
			Globals.connect("hour_l_changed", rotate_single_digit)
		day_r:
			Globals.connect("day_r_changed", rotate_single_digit)
		day_l:
			Globals.connect("day_l_changed", rotate_single_digit)




func _rotate_second_r() -> void:
	pass

func rotate_single_digit(degrees := 36, duration := 0.48) -> void:
	var tw := create_tween()
	tw.tween_property(self, "global_rotation_degrees",
	global_rotation_degrees + Vector3(degrees,0,0),
	duration)



func loop_digit(steps : int, duration : float) -> void:
	rotate_single_digit(36 * steps, duration)


func reset_wheel_time() -> void:
	var tw := create_tween()
	tw.tween_property(self, "global_rotation_degrees",
	Vector3(0,0,0),
	0.18)
