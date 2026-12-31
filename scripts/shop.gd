extends StaticBody3D

@export var wood_price := 5
@export var stone_price := 8

func interact(player) -> void:
	player.sell({"wood": wood_price, "stone": stone_price})
