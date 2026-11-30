extends Node3D

## 角色状态机
class_name StateMachine

@export var current_state: StateBase

func _ready() -> void:
	for state in get_children():
		if state is StateBase:
			state.state_mechine = self
	await get_parent().ready
	current_state.enter()

func _process(_delta: float) -> void:
	current_state.process_update(_delta)

func _physics_process(_delta: float) -> void:
	current_state.physics_process_update(_delta)

## 修改状态
func change_state(target_state_name: String) -> void:
	var target_state = get_node_or_null(target_state_name)
	if target_state == null:
		printerr("状态机切换失败，目标状态不存在")
		return 
	
	current_state.exit()
	current_state = target_state
	current_state.enter()
