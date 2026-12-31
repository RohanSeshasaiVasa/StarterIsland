extends Node3D

const OFFSETS := [Vector3(-30, 0, 0), Vector3(30, 0, 0)]

@export var expansion_scene: PackedScene

var expansions := 0

func expand_island() -> void:
	if expansions >= OFFSETS.size():
		return
	var land = expansion_scene.instantiate()
	land.position = OFFSETS[expansions]
	add_child(land)
	expansions += 1
