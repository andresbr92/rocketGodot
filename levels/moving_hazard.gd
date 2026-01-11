extends AnimatableBody3D


@export var direction := Vector3()
@export var animation_time: float = 1

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	var tween := create_tween()
	tween.set_loops()
	tween.set_trans(Tween.TRANS_ELASTIC)
	tween.tween_property(self, "global_position", global_position + direction, animation_time)
	tween.tween_interval(0.5)
	tween.tween_property(self, "global_position", global_position, animation_time)
	tween.tween_interval(0.5)
	
