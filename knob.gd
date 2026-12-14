extends Node2D

signal turnedKnob

const MAX_DIST := 7000
var following := false

func _process(delta: float) -> void:
	var mouseDist := get_global_mouse_position().distance_squared_to($Knob.global_position)
	if mouseDist < MAX_DIST and Input.is_action_just_pressed("click"):
		following = true
	if Input.is_action_just_released("click"):
		following = false
		
	if following: 
		var angle := get_global_mouse_position().angle_to_point($Knob.global_position) + PI /2
		var d : Vector2 = ($Knob/KnobTop/knobPoint.position.rotated($Knob.rotation))
		var a : float = $Knob/middlePoint.position.angle_to(d)
		$Knob.rotation = angle 


# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	pass # Replace with function body.


# Called every frame. 'delta' is the elapsed time since the previous frame.
