extends CharacterBody3D

var speed := 5.0
var jump_velocity := 4.5
var mouse_sensitivity := 0.002
var spawn_position: Vector3

var strength := 1
var pick_strength := 1
var sell_bonus := 0.0
var bag_capacity := 10
var bag := {"wood": 0, "stone": 0}
var money := 0
var lifetime_earnings := 0
var swing_delay := 0.5
var swing_timer := 0.0

@onready var head: Node3D = $Head
@onready var ray: RayCast3D = $Head/Camera3D/RayCast3D
@onready var info: Label = $HUD/Info

func _ready() -> void:
	spawn_position = global_position
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
	
func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventMouseMotion and Input.mouse_mode == Input.MOUSE_MODE_CAPTURED:
		rotate_y(-event.screen_relative.x * mouse_sensitivity)
		head.rotate_x(-event.screen_relative.y * mouse_sensitivity)
		head.rotation.x = clamp(head.rotation.x, deg_to_rad(-89), deg_to_rad(89))
	elif event.is_action_pressed("ui_cancel"):
		Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	elif event is InputEventMouseButton and event.pressed:
		Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
	elif OS.is_debug_build() and event is InputEventKey and event.pressed and not event.echo and event.keycode == KEY_M:
		money += 100
		lifetime_earnings += 100
		
func _physics_process(delta: float) -> void:
	if not is_on_floor():
		velocity += get_gravity() * delta
		
	if Input.is_action_just_pressed("jump") and is_on_floor():
		velocity.y = jump_velocity
		
	var input := Input.get_vector("move_left", "move_right", "move_forward", "move_back")
	var direction := (transform.basis * Vector3(input.x, 0, input.y)).normalized()
	velocity.x = direction.x * speed
	velocity.z = direction.z * speed
	
	move_and_slide()
	
	if global_position.y < -3.0:
		global_position = spawn_position
		velocity = Vector3.ZERO

func _process(delta: float) -> void:
	info.text = "Wood: %d   Stone: %d   Bag: %d/%d\nMoney: $%d   Earned this life: $%d\nSell bonus: +%d%%" % [bag.wood, bag.stone, bag.wood + bag.stone, bag_capacity, money, lifetime_earnings, roundi(sell_bonus * 100)]
	swing_timer -= delta
	
	var target = ray.get_collider()
	if target == null:
		return
		
	if Input.is_action_pressed("hit") and swing_timer <= 0.0 and target.has_method("hit"):
		swing_timer = swing_delay
		var power: int = pick_strength if target.tool_type == "pickaxe" else strength
		target.hit(power)
		
	if Input.is_action_just_pressed("pickup"):
		if target.has_method("interact"):
			target.interact(self)
		elif "item_name" in target and bag.wood + bag.stone < bag_capacity:
			bag[target.item_name] += 1
			target.queue_free()

func sell(prices: Dictionary) -> void:
	var base: int = bag.wood * prices.wood + bag.stone * prices.stone
	var total := roundi(base * (1.0 + sell_bonus))
	money += total
	lifetime_earnings += total
	bag.wood = 0
	bag.stone = 0
	
func apply_upgrade(kind: String) -> void:
	match kind:
		"axe":
			strength += 1
		"pickaxe":
			pick_strength += 1
		"boots":
			speed += 1.0
		"backpack":
			bag_capacity+= 5
		"land":
			get_tree().current_scene.expand_island()
