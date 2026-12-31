extends StaticBody3D

const PRICES := {
	"axe": [100, 300],
	"pickaxe": [100, 300],
	"boots": [75, 200, 500],
	"backpack": [50, 150, 400, 1000],
	"land": [50, 100],
}

@export_enum("axe", "boots", "backpack", "land", "pickaxe") var upgrade: String = "axe"

var level := 0

@onready var label: Label3D = $Label3D

func _ready() -> void:
	update_label()
	
func interact(player) -> void:
	var costs: Array = PRICES[upgrade]
	if level >= costs.size() or player.money < costs[level]:
		return
	player.money -= costs[level]
	level += 1
	player.apply_upgrade(upgrade)
	update_label()
	
func update_label() -> void:
	var costs: Array = PRICES[upgrade]
	if level >= costs.size():
		label.text = "%s\nMAX" % upgrade.capitalize()
	else:
		label.text = "%s %d\n$%d [E]" % [upgrade.capitalize(), level + 1, costs[level]]
