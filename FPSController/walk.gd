extends StateBase

## 玩家控制器节点
@export var fps_controller: FPS_controller

func enter() -> void:
	super.enter()
	print("[Walk]")
	fps_controller.character_skin.is_moving = true

func physics_process_update(delta: float) -> void:
	super.physics_process_update(delta)
	
	if fps_controller.is_on_floor():
		_handle_ground_physics(delta)
	else:
		_handle_air_physics(delta)

	if fps_controller.wish_dir == Vector3.ZERO:
		state_mechine.change_state("Idle")

func _handle_air_physics(delta) -> void:
	fps_controller.velocity.y -= fps_controller.gravity * delta

	#Classic battle tested & fan favorite source/quake air movement recipe.
	#CSS players gonna feel their gamer instincts kick in with this one
	var current_speed_in_wish_dir = fps_controller.velocity.dot(fps_controller.wish_dir)
	#Wish speed(if wish_dir >0 length)capped to air_cad
	var capped_speed = min((fps_controller.air_move_speed * fps_controller.wish_dir).length(), fps_controller.air_cap)
	# How much to get to the speed the player wishes (in the new dir)
	# Notice this allows for infinite speed. If wish _dir is perpendicular, we always need to add velocity
	# no matter how fast we're going. This is what allows for things like bhop in css & Quake.
	# Also happens to just give some very nice feeling movement & responsiveness when in the air.
	var add_speed_till_cap = capped_speed - current_speed_in_wish_dir
	if add_speed_till_cap > 0:
		var accel_speed = fps_controller.air_accel * fps_controller.air_move_speed * delta
		accel_speed = min(accel_speed, add_speed_till_cap)
		fps_controller.velocity += accel_speed * fps_controller.wish_dir    

func _handle_ground_physics(delta) -> void:
	fps_controller.velocity.x = fps_controller.wish_dir.x * fps_controller.current_speed
	fps_controller.velocity.z = fps_controller.wish_dir.z * fps_controller.current_speed
	_headbob_effect(delta)

func _headbob_effect(delta):
	fps_controller.headbob_time += delta * fps_controller.velocity.length()
	fps_controller.get_node("%Camera3D").transform.origin = Vector3(
		cos(fps_controller.headbob_time * fps_controller.HEADBOB_FREQUENCY * 0.5) * fps_controller.HEADBOB_MOVE_AMOUNT,
		sin(fps_controller.headbob_time * fps_controller.HEADBOB_FREQUENCY) * fps_controller.HEADBOB_MOVE_AMOUNT,
		0
	)
