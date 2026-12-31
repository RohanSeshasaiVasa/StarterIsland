extends StaticBody3D

const PRICES := [200, 600, 1500]
const NAMES := ["Floor", "Walls", "Roof"]
const C := Vector3(2.5, 0, 4.5)
const WOOD := Color(0.72, 0.52, 0.32)
const RED := Color(0.65, 0.22, 0.18)

var level := 0

@onready var label: Label3D = $Label3D

func _ready() -> void:
	update_level()
	
func interact(player) -> void:
	if level >= PRICES.size() or player.money < PRICES[level]:
		return
	player.money -= PRICES[level]
	player.sell_bonus += 0.1
	level += 1
	build(level)
	update_level()

func build(stage: int) -> void:
	if stage == 1:
		add_box(Vector3(6, 0.08, 5), Vector3(0, 0.04, 0), WOOD)
	elif stage == 2:
		add_box(Vector3(6, 3, 0.2), Vector3(0, 1.5, 2.4), WOOD)
		add_box(Vector3(0.2, 3, 5), Vector3(-2.9, 1.5, 0), WOOD)
		add_box(Vector3(0.2, 3, 5), Vector3(2.9, 1.5, 0), WOOD)
		add_box(Vector3(2.2, 3, 0.2), Vector3(-1.9, 1.5, -2.4), WOOD)
		add_box(Vector3(2.2, 3, 0.2), Vector3(1.9, 1.5, -2.4), WOOD)
		add_box(Vector3(1.6, 0.8, 0.2), Vector3(0, 2.6, -2.4), WOOD)
	elif stage == 3:
		add_box(Vector3(6.6, 0.3, 5.6), Vector3(0, 3.15, 0), RED)
		
func add_box(size: Vector3, pos: Vector3, color: Color) -> void:
	var body := StaticBody3D.new()
	var mesh := MeshInstance3D.new()
	var box := BoxMesh.new()
	var material := StandardMaterial3D.new()
	var collision := CollisionShape3D.new()
	var shape := BoxShape3D.new()
	box.size = size
	shape.size = size
	material.albedo_color = color
	mesh.mesh = box
	mesh.material_override = material
	collision.shape = shape
	body.add_child(mesh)
	body.add_child(collision)
	body.position = C + pos
	add_child(body)
	
func update_level() -> void:
	if level >= PRICES.size():
		label.text = "Home\nComplete"
	else:
		label.text = "Build %s\n$%d [E]" % [NAMES[level], PRICES[level]]
