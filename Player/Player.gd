extends RigidBody3D

@onready var bottom_ray_cast: RayCast3D = $BottomRayCast
@onready var top_ray_cast: RayCast3D = $TopRayCast
@onready var explosion_audio: AudioStreamPlayer = $ExplosionAudio
@onready var success_audio = $SuccessAudio
@onready var boost_audio = $BoostAudio
@onready var booster_particles_left = $BoosterParticlesLeft
@onready var booster_particles_right = $BoosterParticlesRight
@onready var booster_particles_center = $BoosterParticlesCenter
@onready var explosion_particles = $ExplosionParticles
@onready var success_particles = $SuccessParticles


@export var rocket_power := 1000
@export_range(750, 2000) var rocket_power_range: float
@export_enum("Warrior", "Magician", "foo") var pepino: String

var is_sequenting: bool = false
var is_moving_up: bool = false

@export var rotating_speed := 100

func _physics_process(delta: float) -> void:
	if Input.is_action_pressed("move_up"):
		apply_central_force(transform.basis.y * delta * rocket_power_range)
		if booster_particles_center.emitting == false:
			booster_particles_center.emitting = true
		
		if boost_audio.playing == false:
			boost_audio.play()
	if Input.is_action_just_released("move_up"):
		boost_audio.stop()
		booster_particles_center.emitting = false
		

	if Input.is_action_pressed("rotate_left"):
		apply_torque(Vector3(0, 0, rotating_speed * delta))
		if booster_particles_left.emitting == false:
			booster_particles_left.emitting = true
	if Input.is_action_just_released("rotate_left"):
		booster_particles_left.emitting = false
	

	if Input.is_action_pressed("rotate_right"):
		apply_torque(Vector3(0, 0, rotating_speed * -delta))
		if booster_particles_right.emitting == false:
			booster_particles_right.emitting = true
	if Input.is_action_just_released("rotate_right"):
		booster_particles_right.emitting = false


func _on_body_entered(body: Node) -> void:
	if bottom_ray_cast.is_colliding() && body.is_in_group("Goal") && is_sequenting == false:
		if body.next_level && body.next_level is String:
			complete_level(body.next_level)
		else:
			var tween: Tween = create_tween()
			tween.tween_interval(1.0)
			tween.tween_callback(get_tree().quit)
	if body.is_in_group("Fail") || top_ray_cast.is_colliding():
		if is_sequenting == false:
			crash_sequence()
	

func crash_sequence() -> void:
	is_sequenting = true
	explosion_particles.emitting = true
	print("fuck")
	explosion_audio.play()
	set_physics_process(false)
	explosion_audio.finished.connect(crash_tween)
func crash_tween() -> void:
	var tween: Tween = create_tween()
	tween.tween_interval(1.0)
	tween.tween_callback(get_tree().reload_current_scene)
	

func complete_level(next_level_file: String) -> void:
	is_sequenting = true
	success_particles.emitting = true
	success_audio.play()
	var tween := create_tween()
	tween.tween_interval(1.5)
	tween.tween_callback(get_tree().change_scene_to_file.bind(next_level_file))
	
	#get_tree().change_scene_to_file(next_level_file)
