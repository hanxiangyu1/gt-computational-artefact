extends Node

signal state_changed(state: int)

enum State { STOPPED, WALKING, TURNING }

# Starting values only. Tune these on the iPhone in its intended carrying position.
@export var start_threshold := 1.2
@export var stop_threshold := 0.6
@export var start_delay := 0.2
@export var stop_delay := 1.0
@export var smoothing_speed := 6.0
@export var turn_start_threshold := 0.45
@export var turn_stop_threshold := 0.25
@export var turn_start_delay := 0.15
@export var turn_stop_delay := 0.35

var moving := false
var turning := false
var state := State.STOPPED
var movement_strength := 0.0
var turn_strength := 0.0
var sensor_available := false
var acceleration := Vector3.ZERO
var gyroscope := Vector3.ZERO
var _start_timer := 0.0
var _stop_timer := 0.0
var _turn_start_timer := 0.0
var _turn_stop_timer := 0.0


func _process(delta: float) -> void:
	acceleration = Input.get_accelerometer()
	gyroscope = Input.get_gyroscope()
	var gravity := Input.get_gravity()
	var is_mobile := OS.has_feature("ios") or OS.has_feature("android")
	# A gravity reading confirms the input is active before enabling detection.
	sensor_available = is_mobile and gravity.length() > 1.0
	var strength := 0.0
	var rotation_strength := 0.0
	if sensor_available:
		strength = (acceleration - gravity).length()
		# Rotation about the vertical axis, independent of how the phone is held.
		rotation_strength = absf(gyroscope.dot(gravity.normalized()))
	elif not is_mobile:
		if Input.is_key_pressed(KEY_SPACE):
			strength = start_threshold + 1.0
		if Input.is_key_pressed(KEY_R):
			rotation_strength = turn_start_threshold + 1.0

	movement_strength = lerpf(movement_strength, strength, 1.0 - exp(-smoothing_speed * delta))
	turn_strength = lerpf(turn_strength, rotation_strength, 1.0 - exp(-smoothing_speed * delta))
	_update_state(delta)


func _update_state(delta: float) -> void:
	if not moving:
		_start_timer = _start_timer + delta if movement_strength >= start_threshold else 0.0
		if _start_timer >= start_delay:
			_set_moving(true)
	else:
		_stop_timer = _stop_timer + delta if movement_strength <= stop_threshold else 0.0
		if _stop_timer >= stop_delay:
			_set_moving(false)

	if not turning:
		_turn_start_timer = _turn_start_timer + delta if turn_strength >= turn_start_threshold else 0.0
		if _turn_start_timer >= turn_start_delay:
			turning = true
			_turn_start_timer = 0.0
	else:
		_turn_stop_timer = _turn_stop_timer + delta if turn_strength <= turn_stop_threshold else 0.0
		if _turn_stop_timer >= turn_stop_delay:
			turning = false
			_turn_stop_timer = 0.0

	# Walking takes priority even when both detectors are active.
	var next_state: int = State.WALKING if moving else (State.TURNING if turning else State.STOPPED)
	if next_state != state:
		state = next_state
		state_changed.emit(state)


func _set_moving(value: bool) -> void:
	moving = value
	_start_timer = 0.0
	_stop_timer = 0.0
