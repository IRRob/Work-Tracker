extends Node
class_name ReminderLogic

@export var spin_box_day:    SpinBox
@export var spin_box_hour:   SpinBox
@export var spin_box_minute: SpinBox
@export var spin_box_second: SpinBox

@export var start_button: Button
@export var pause_button: Button
@export var stop_button:  Button 

@export var reminder_timer : Timer ## 1 Second timer, recursive. DO NOT SET MANUALLY

@export var ENABLED := true

## Values visible to user
var spinbox_days_value    := 0
var spinbox_hours_value   := 0
var spinbox_minutes_value := 0
var spinbox_seconds_value := 0

var original_total_time := 0 ## Time (seconds) from spinbox values
var remaining_time := 0 ## Time remaining from the original_total_time


var timer_is_paused  := false



func _ready() -> void:
	if not ENABLED: ## Not used since changing. Keeping for now
		call_deferred("queue_free")
	
	start_button.connect("toggled", start_timer)
	pause_button.connect("toggled", pause_timer)
	stop_button.connect("toggled", stop_timer)
	
	reminder_timer.connect("timeout", decrement_time)



## Starts the timer if its not already running, or if its paused - unpauses it
func start_timer(toggled : bool) -> void:
	get_time_from_spinboxes()
	
	## Button pressed and timer not running already
	if toggled and reminder_timer.is_stopped():
		## If the timer is not 0 and a time has also been entered...
		if (not reminder_timer.time_left > 0) and (original_total_time > 0):
			reminder_timer.start()
	
	if timer_is_paused:
		reminder_timer.paused = false
	
	show_hide_spinboxes(false)



## Pauses timer and sets timer_is_paused = true
func pause_timer(toggled : bool) -> void:
	if toggled and (reminder_timer.time_left > 0.0):
		reminder_timer.paused = true
		timer_is_paused = true
	
	show_hide_spinboxes(true)



## Stops the timer and resets all spinbox values to 0. Probably configurable in settings...
func stop_timer(toggled : bool) -> void:
	if toggled and not (reminder_timer.is_stopped()):
		reminder_timer.stop()
	
		reset_sponbox_values_to_zero()
		show_hide_spinboxes(true)



## Gets the user inputted values and converts to seconds for use in Timer.
func get_time_from_spinboxes() -> void:
	## Forcing int values to remove any chance of floating conversion warning. I don't think this is
	## needed here at all but it doesnt hurt either
	spinbox_days_value    = int(spin_box_day.value)
	spinbox_hours_value   = int(spin_box_hour.value)
	spinbox_minutes_value = int(spin_box_minute.value)
	spinbox_seconds_value = int(spin_box_second.value)
	
	## Convert all to seconds - The total time of the set reminder, ie 1hr 10m, 10s = 4210s
	original_total_time = 0 ## Always start from 0
	original_total_time += spinbox_days_value * 86400
	original_total_time += spinbox_hours_value * 3600
	original_total_time += spinbox_minutes_value * 60
	original_total_time += spinbox_seconds_value
	
	remaining_time = original_total_time 


## Reduces time each second, called by reminder_timer.timeout, all self explanatory
func decrement_time() -> void:
	remaining_time = clampi(remaining_time - 1, 0, remaining_time)
	print(remaining_time)
	
	if remaining_time == 0:
		reminder_timer.stop()
		var x = WindowNotification.new()
		x.notify()

	convert_remaining_time_to_spinbox_time()



## Converts to days, hours, minutes, and seconds from the remaining_time, then updates spinbox
## values to reflect new ones.
func convert_remaining_time_to_spinbox_time() -> void:
	var remainder := 0.0
	
	if remaining_time % 86400 >= 0:
		spinbox_days_value = int((float(remaining_time) / 86400)) ## Ew. Stops float conversion warning
		remainder = remaining_time % 86400
		
	if remaining_time % 3600 >= 0:
		spinbox_hours_value = int(remainder / 3600)
		remainder = remaining_time % 3600
		
	if remaining_time % 60 >= 0:
		spinbox_minutes_value = int(remainder / 60)
		remainder = remaining_time % 60
	
	spinbox_seconds_value = clampi(int(remainder), 0, 59)
	
	## Setting spinbox values to the onces calculated above. 
	spin_box_day.value = spinbox_days_value
	spin_box_hour.value = spinbox_hours_value
	spin_box_minute.value = spinbox_minutes_value
	spin_box_second.value = spinbox_seconds_value



## Resets all spinbox values to 0, called from stop_timer only
func reset_sponbox_values_to_zero() -> void:
	spin_box_day.value = 0
	spin_box_hour.value = 0
	spin_box_minute.value = 0
	spin_box_second.value = 0



## Visiblility of spinboxes to stop being able to edit while timer is running.
func show_hide_spinboxes(show : bool) -> void:
	if show:
		spin_box_day.visible    = true
		spin_box_hour.visible   = true
		spin_box_minute.visible = true
		spin_box_second.visible = true
	else:
		spin_box_day.visible    = false
		spin_box_hour.visible   = false
		spin_box_minute.visible = false
		spin_box_second.visible = false
