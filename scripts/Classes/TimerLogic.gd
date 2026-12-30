extends Node
class_name TimerLogic
 
@onready var seconds_timer: Timer = $Timer

##### ONLY DISABLED IF THERE IS A REMINDER BEING USED INSTEAD
@export var ENABLED := true

#####

@export var timer_start_button : Button 
@export var timer_pause_button : Button 
@export var timer_end_button   : Button 

@export var day_counter : Label
@export var hour_counter : Label
@export var minute_counter : Label
@export var second_counter : Label
#####

var current_date := {}

var timer_started := false
var timer_paused  := false
var timer_stopped := false

var elapsed_seconds := 0
var elapsed_minutes := 0
var elapsed_hours   := 0
var elapsed_days    := 0

var total_seconds := 0
var total_minutes := 0
var total_hours   := 0
var total_days    := 0

var duration := "00:00:00:00"

var string_output = ""

func _ready() -> void:
	add_to_group("session_timer")
	add_to_group("save")
	if ENABLED:
		Globals.connect("pause_timer", _pause_timer)
	if not ENABLED:
		queue_free()
	
	current_date = Time.get_datetime_dict_from_system() # Date, time @ start of session
	#current_date.erase("hour")
	#current_date.erase("minute")
	#current_date.erase("second")
	#current_date.erase("dst")
	
	seconds_timer.one_shot = false
	seconds_timer.connect("timeout", _update)
	
	timer_start_button.connect("toggled", _start_timer)
	timer_pause_button.connect("toggled", _pause_timer)
	timer_end_button.connect("toggled",   _stop_timer)


func _start_timer(is_toggled : bool) -> void:
	if is_toggled and not seconds_timer.paused or total_seconds == 0:
		_zero_time()
		seconds_timer.start(1) ## CHANGE BACK TO 1 WHEN DONE
		
	elif is_toggled and timer_paused:
		seconds_timer.paused = false


func _zero_time() -> void:
	elapsed_seconds = 0
	elapsed_minutes = 0
	elapsed_hours   = 0
	elapsed_days    = 0


func _stop_timer(is_toggled : bool) -> void:
	if is_toggled:
		seconds_timer.stop()
		get_elapsed_time()
		_zero_time()


func _pause_timer(is_toggled : bool) -> void:
	if is_toggled and seconds_timer.time_left != 0.00:
		timer_paused = true
		seconds_timer.paused = true
		## Toggles button press. Used when saving calls pause function.
		if not timer_pause_button.button_pressed:
			timer_pause_button.button_pressed = true


func _update() -> void:
	elapsed_seconds += 1 ## Used for time calc only
	total_seconds   += 1 ## Persistent
	
	_update_seconds_minutes()


func _update_seconds_minutes():

	if elapsed_seconds >= 60:
		elapsed_seconds = 0
		elapsed_minutes += 1
		#Globals.emit_signal("minute_r_changed")
		
	if elapsed_minutes >= 60:
		elapsed_minutes = 0
		elapsed_hours += 1
		#Globals.emit_signal("hour_changed")
	
	if elapsed_hours >= 24:
		elapsed_hours = 0
		elapsed_days += 1
		#Globals.emit_signal("day_changed")
		
	get_elapsed_time()
	_update_time_display()




func _update_time_display() -> void:
	second_counter.text = str(int(elapsed_seconds)).pad_zeros(2) 
	minute_counter.text = str(int(elapsed_minutes)).pad_zeros(2)
	hour_counter.text   = str(elapsed_hours).pad_zeros(2)
	day_counter.text    = str(elapsed_days).pad_zeros(2)



func get_elapsed_time():
	duration = str(str(elapsed_days).pad_zeros(2), ":", str(elapsed_hours).pad_zeros(2), ":",
	str(elapsed_minutes).pad_zeros(2), ":", str(elapsed_seconds).pad_zeros(2))



func save_data() -> void:
	print(duration)
	Globals.active_session_manager._resource.duration = duration
