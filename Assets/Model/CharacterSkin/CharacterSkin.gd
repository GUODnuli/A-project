extends Node3D
## 玩家骨骼
class_name CharacterSkin

## 玩家动画节点
@onready var animation_player: AnimationPlayer = $AnimationPlayer
## 动画树节点
@onready var animation_tree: AnimationTree = $AnimationTree
## 动画状态机
@onready var state_machine: AnimationNodeStateMachinePlayback = animation_tree.get("parameters/StateMachine/playback")
## 玩家移动状态
@onready var is_moving : bool = false :
	set(value):
		is_moving = value
		if is_moving:
			state_machine.travel("Walk")
		else:
			state_machine.travel("Idle")

## 播放跳跃动画
func jump() -> void:
	state_machine.travel("Jump")

## 播放下落动画
func fall() -> void:
	state_machine.travel("Fall")
