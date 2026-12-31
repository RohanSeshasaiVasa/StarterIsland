extends StaticBody3D

@export var max_health := 3
@export var drop_scene: PackedScene
@export var drop_count := 3
@export var respawn_time := 20.0
@export var respawns := true
@export_enum("axe", "pickaxe") var tool_type: String = "axe"

var health := 0

func _ready() -> void:
	health = max_health
	 
func hit(damage: int) -> void:
	health -= damage
	if health > 0:
		return
		
	for i in drop_count:
		var drop = drop_scene.instantiate()
		get_parent().add_child(drop)
		var angle := randf() * TAU
		drop.global_position = global_position + Vector3(cos(angle) * 1.3, 0.3, sin(angle) * 1.3)
		
	if not respawns:
		queue_free()
		return
		
	visible = false
	$CollisionShape3D.disabled = true
	await get_tree().create_timer(respawn_time).timeout
	health = max_health
	visible = true
	$CollisionShape3D.disabled = false
