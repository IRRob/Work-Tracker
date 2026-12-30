extends Node
#lass_name ReminderLogic

@export var ENABLED := true

@export var day_label    : Label
@export var hour_label   : Label
@export var minute_label : Label
@export var second_label : Label

@export var day_spinbox    : SpinBox
@export var hour_spinbox   : SpinBox
@export var minute_spinbox : SpinBox
@export var second_spinbox : SpinBox

@export var start_button : Button
@export var pause_button : Button
@export var stop_button  : Button


@onready var seconds_timer: Timer = $SecondsTimer


var set_day    := 0
var set_hour   := 0
var set_minute := 0
var set_second := 0


var reminder_seconds_remaining := 0.0

var started := false
var paused  := false

var _display_day := 0
var _display_hr  := 0
var _display_min := 0
var _display_sec := 0


func _ready() -> void:
	if not ENABLED:
		queue_free()
		
	seconds_timer.autostart = false
	seconds_timer.one_shot  = false
	
	seconds_timer.connect("timeout", _decrement_time)
	
	start_button.connect("toggled", _start_pressed)
	pause_button.connect("toggled", _pause_pressed)
	stop_button.connect( "toggled", _stop_pressed)


## Logic performed every second. 
func _decrement_time() -> void:
	reminder_seconds_remaining = clampf(reminder_seconds_remaining - 1.0, 0.0, reminder_seconds_remaining)
	
	if reminder_seconds_remaining <= 0:
		seconds_timer.stop() ##################### COUNTDOWN ENDED LOGIC HERE. SIGNAL PROBABLY

	_convert_from_seconds(reminder_seconds_remaining)
	_update_all_labels(false)
	
	if reminder_seconds_remaining == 0:
		_stop_pressed(true)
		start_button.button_pressed = false

#region BUTTON LOGIC

func _start_pressed(is_toggled : bool) -> void:
	var time_left := 0.00
	## Used to keep continuous timing when pause button used.
	if seconds_timer.time_left > 0.00:
		time_left = seconds_timer.time_left

	show_hide_spinboxes(false) ## hides spinboxes whilst running
	_get_times()               ## read time from spinboxes
	convert_time_to_sec(true)  ## converts spinbox time to seconds
	
	if is_toggled:
		if not paused and reminder_seconds_remaining > 0.00:
			seconds_timer.start(1)
		
		elif paused:
			seconds_timer.paused = false
			seconds_timer.start(1 + time_left)
			paused = false
	
	if not seconds_timer.is_stopped(): started = true


func _pause_pressed(is_toggled : bool) -> void:
	if is_toggled and started:
		paused = true
		seconds_timer.paused = true
		_update_spinbox_values(false)
		_convert_from_seconds(reminder_seconds_remaining)
		show_hide_spinboxes(true)


func _stop_pressed(is_toggled : bool) -> void:
	if is_toggled and (started or paused):
		seconds_timer.stop()
		
		show_hide_spinboxes(true)
		_update_spinbox_values(true)
		_update_all_labels(true)
		
		started = false
		paused  = false
#endregion


## Gets the values from the spinboxes. Does not perform any calculations
func _get_times() -> void:
	set_day    = int(day_spinbox.value)
	set_hour   = int(hour_spinbox.value)
	set_minute = int(minute_spinbox.value)
	set_second = int(second_spinbox.value)


## Converts day, hour, minutes from spinboxes into seconds for timer
func convert_time_to_sec(reset_time : bool) -> void:
	if reset_time:
		reminder_seconds_remaining = 0
	
	reminder_seconds_remaining += set_second
	reminder_seconds_remaining += set_minute * 60
	reminder_seconds_remaining += set_hour * 3600
	reminder_seconds_remaining += set_day * 86400


## Update relevant label text with the given value
func update_label(_label : Label, value : int) -> void:
	_label.text = str(value).pad_zeros(2)


## Update all labels to represent the time calculated in _convert_from_seconds, or reset them to zero
func _update_all_labels(reset_to_zero : bool) -> void:
	if reset_to_zero:
		update_label(day_label,    0)
		update_label(hour_label,   0)
		update_label(minute_label, 0)
		update_label(second_label, 0)
	else:
		update_label(day_label, _display_day)
		update_label(hour_label, _display_hr)
		update_label(minute_label, _display_min)
		update_label(second_label, _display_sec)


## Update spinbox values to represent labels, or reset them to zero
func _update_spinbox_values(reset_to_zero) -> void:
	if reset_to_zero:
		day_spinbox.value    = 0
		hour_spinbox.value   = 0
		minute_spinbox.value = 0
		second_spinbox.value = 0
	else:
		day_spinbox.value    = int(day_label.text)
		hour_spinbox.value   = int(hour_label.text)
		minute_spinbox.value = int(minute_label.text)
		second_spinbox.value = int(second_label.text)
	

## Converts back into days, hours, minutes, seconds from pure seconds value
func _convert_from_seconds(_seconds : int) -> void:
	var remainder := 0.0
	
	if _seconds % 86400 >= 0.0:
		_display_day = _seconds / 86400.0
		remainder = _seconds % 86400
		
	if _seconds % 3600 >= 0:
		_display_hr = remainder / 3600
		remainder = _seconds % 3600
		
	if _seconds % 60 >= 0:
		_display_min = remainder / 60
		remainder = _seconds % 60
	
	_display_sec = clampi(remainder, 0, 59)


func show_hide_spinboxes(show : bool) -> void:
	if show:
		day_spinbox.visible    = true
		hour_spinbox.visible   = true
		minute_spinbox.visible = true
		second_spinbox.visible = true
	else:
		day_spinbox.visible    = false
		hour_spinbox.visible   = false
		minute_spinbox.visible = false
		second_spinbox.visible = false
