extends StateBase

## 玩家控制器节点
@export var fps_controller: FPS_controller

func enter() -> void:
	super.enter()
	print("[Jump]")
	fps_controller.character_skin.jump()
	fps_controller.velocity.y = fps_controller.jump_velocity

func physics_process_update(delta: float) -> void:
	super.physics_process_update(delta)
	
	if fps_controller.is_on_floor():
		fps_controller.wish_dir = Vector3.ZERO
		# 重置水平速度，使人落地后停下来
		fps_controller.velocity.x = 0
		fps_controller.velocity.z = 0
		state_mechine.change_state("Idle")
	
	if fps_controller.velocity.y < 0:
		state_mechine.change_state("Fall")
	
	_handle_air_physics(delta)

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
