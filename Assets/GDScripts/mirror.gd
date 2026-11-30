extends MeshInstance3D

@onready var dummy_cam = $DummyCam
@onready var mirror_cam = $SubViewport/Camera3D

func _ready() -> void:
	add_to_group("mirrors")
	$SubViewport.size = Vector2(ProjectSettings.get_setting("display/window/size/viewport_width"), ProjectSettings.get_setting("display/window/size/viewport_height"))

func update_cam(main_cam_transform) -> void:
	scale.y *= -1
	dummy_cam.global_transform = main_cam_transform
	scale.y *= -1
	mirror_cam.global_transform = dummy_cam.global_transform
	mirror_cam.global_transform.basis.x *= -1
