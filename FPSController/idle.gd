extends StateBase

## 玩家控制器节点
@export var fps_controller: FPS_controller

func enter() -> void:
	super.enter()
	print("[Idle]")
	fps_controller.character_skin.is_moving = false

func physics_process_update(delta: float) -> void:
	super.physics_process_update(delta)
	if fps_controller.wish_dir:
		state_mechine.change_state("Walk")
