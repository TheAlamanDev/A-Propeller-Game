extends Node3D

@onready var cpu_particles_3d: CPUParticles3D = $CPUParticles3D
@onready var collision: AudioStreamPlayer3D = $Collision
@onready var level: Node3D = $"../.."
@onready var trail: CPUParticles3D = $"../Trail"

func _ready() -> void:
	cpu_particles_3d.restart()
	trail.restart()

func _on_area_entered(area: Area3D) -> void:
	if area.is_in_group("collectibles") :
		area.call("collected")
	if area.is_in_group("finish_line") :
		cpu_particles_3d.emitting = true
		collision.play()
		level.call("level_end_process")
		get_parent().call("end_of_level", area)


func _on_body_entered(body: Node3D) -> void:
	collision.play()
