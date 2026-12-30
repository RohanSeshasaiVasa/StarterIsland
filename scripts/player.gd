extends CharacterBody3D

var speed := 5.0
var jump_velocity := 4.5
var mouse_sensitivity := 0.002
var spawn_position: Vector3

var strength := 1
var bag_capacity := 10
var bag := {"wood": 0, "stone": 0}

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

func _process(_delta: float) -> void:
	info.text = "Wood: %d   Stone: %d   Bag: %d/%d" % [bag.wood, bag.stone, bag.wood + bag.stone, bag_capacity]
	
	var target = ray.get_collider()
	if target == null:
		return
		
	if Input.is_action_just_pressed("hit") and target.has_method("hit"):
		target.hit(strength)
		
	if Input.is_action_just_pressed("pickup") and "item_name" in target:
		if bag.wood + bag.stone < bag_capacity:
			bag[target.item_name] += 1
			target.queue_free()
