extends Control

@onready var motion: Node = $MotionState
@onready var number: Label = $Center/Number
@onready var info: Label = $Info
@onready var idle_animation: AnimatedSprite2D = $IdleAnimation
@onready var walk_animation: AnimatedSprite2D = $WalkAnimation
@onready var turn_animation: AnimatedSprite2D = $TurnAnimation


func _ready() -> void:
	motion.state_changed.connect(_on_state_changed)
	resized.connect(_fit_idle_animation)
	_fit_idle_animation()
	_on_state_changed(motion.state)


func _process(_delta: float) -> void:
	var source := "iPhone sensors" if OS.has_feature("ios") else "Desktop: hold SPACE to walk, R to turn"
	if OS.has_feature("ios") and not motion.sensor_available:
		source = "Waiting for sensor data"
	info.text = "%s\nMovement: %.2f   Turn: %.2f rad/s\nAccel: %s\nGyro: %s" % [
		source, motion.movement_strength, motion.turn_strength, motion.acceleration, motion.gyroscope
	]


func _on_state_changed(state: int) -> void:
	var is_idle := state == 0
	var is_walking := state == 1
	var is_turning := state == 2
	idle_animation.visible = is_idle
	walk_animation.visible = is_walking
	turn_animation.visible = is_turning
	number.visible = false
	if is_idle:
		idle_animation.play("idle")
	else:
		idle_animation.stop()
	if is_walking:
		walk_animation.play("walk")
	else:
		walk_animation.stop()
	if is_turning:
		turn_animation.play("turn")
	else:
		turn_animation.stop()
	number.text = str(state)


func _fit_idle_animation() -> void:
	# Fit the original composition without stretching or cropping.
	var frame_size := idle_animation.sprite_frames.get_frame_texture("idle", 0).get_size()
	var fit := minf(size.x / frame_size.x, size.y / frame_size.y)
	idle_animation.position = size / 2.0
	idle_animation.scale = Vector2(fit, fit)
	var walk_size := walk_animation.sprite_frames.get_frame_texture("walk", 0).get_size()
	var walk_fit := minf(size.x / walk_size.x, size.y / walk_size.y)
	walk_animation.position = size / 2.0
	walk_animation.scale = Vector2(walk_fit, walk_fit)
	var turn_size := turn_animation.sprite_frames.get_frame_texture("turn", 0).get_size()
	var turn_fit := minf(size.x / turn_size.x, size.y / turn_size.y)
	turn_animation.position = size / 2.0
	turn_animation.scale = Vector2(turn_fit, turn_fit)
