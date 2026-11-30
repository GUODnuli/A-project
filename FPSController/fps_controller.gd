extends CharacterBody3D

## 玩家控制器
class_name FPS_controller

@export var look_sensitivity : float = 0.006
@export var jump_velocity := 6
@export var auto_bhop := true
@export var walk_speed := 7.0
@export var sprint_speed := 11.0
@export var current_speed := walk_speed
@onready var state_machine: StateMachine = $StateMachine
@onready var character_skin: CharacterSkin = $WorldModel/CharacterSkin

var gravity : float = ProjectSettings.get_setting("physics/3d/default_gravity")

const HEADBOB_MOVE_AMOUNT = 0.06
const HEADBOB_FREQUENCY = 2.4
var headbob_time := 0.0

# Air movement settings. Need to tweak these to get the feeling dialed in.
@export var air_cap := 0.85
@export var air_accel := 8.0
@export var air_move_speed := 5.0

var wish_dir := Vector3.ZERO

func _ready():
	for child in %WorldModel.find_children("*", "VisualInstance3D"):
		child.set_layer_mask_value(1, false)
		child.set_layer_mask_value(2, true)

func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventMouseButton:
		Input.set_mouse_mode(Input.MOUSE_MODE_CAPTURED)
	elif event.is_action_pressed("ui_cancel"):
		Input.set_mouse_mode(Input.MOUSE_MODE_VISIBLE)
	
	if Input.get_mouse_mode() == Input.MOUSE_MODE_CAPTURED:
		if event is InputEventMouseMotion:
			rotate_y(-event.relative.x * look_sensitivity)
			%Camera3D.rotate_x(-event.relative.y * look_sensitivity)
			%Camera3D.rotation.x = clamp(%Camera3D.rotation.x, deg_to_rad(-90.0), deg_to_rad(90.0))

func _physics_process(delta):
	if not is_on_floor():
		velocity.y -= gravity * delta
		if state_machine.current_state.name != "Jump" and state_machine.current_state.name != "Fall":
			state_machine.change_state("Fall")

	var input_dir := Input.get_vector("left", "right", "up", "down").normalized()
	wish_dir = self.global_transform.basis * Vector3(input_dir.x, 0, input_dir.y)

	if Input.is_action_pressed("run"):
		current_speed = sprint_speed
	else:
		current_speed = walk_speed

	if is_on_floor() and Input.is_action_just_pressed("jump"):
			state_machine.change_state("Jump")
	
	move_and_slide()
