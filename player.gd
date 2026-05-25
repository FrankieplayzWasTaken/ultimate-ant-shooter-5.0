extends Area2D
var health = 10

@export var bullet_scene: PackedScene
@export var acceleration = 1500.0
@export var friction = 1000.0
@export var max_speed = 450.0
@export var muzzle_flash_scene: PackedScene
@export var explosion_scene: PackedScene


var velocity = Vector2.ZERO
var screen_size

func _ready():
	add_to_group("player")
	screen_size = get_viewport_rect().size
	area_entered.connect(_on_area_entered)
	
	update_hp_ui()
	
func _process(delta):
	handle_movement(delta)
	if Input	.is_action_just_pressed("shoot"):
		shoot()
		
func handle_movement(delta):
	var input_dir = 0
	
	if Input.is_action_pressed("left"):
		input_dir -= 1
	if Input.is_action_pressed("right"):
		input_dir += 1

	if input_dir != 0:
		velocity.x = move_toward(velocity.x, input_dir * max_speed, acceleration * delta)
	else:
		velocity.x = move_toward(velocity.x, 0, friction * delta)
	
	position += velocity * delta
	
	var margin = 20
	position.x = clamp(position.x, margin, screen_size.x - margin)
	
func shoot():
	if bullet_scene:
		var bullet = bullet_scene.instantiate()
		bullet.position = position + Vector2(0, -20)
		get_tree().current_scene.add_child(bullet)
	else:
		print("未在Inspector中为Player指定子弹场景")
		
	if muzzle_flash_scene:
		var flash = muzzle_flash_scene.instantiate()
		flash.global_position = global_position
		get_tree().current_scene.add_child(flash)

func take_damage():
	health -= 1
	print("-1")
	
	update_hp_ui()
	
	if health == 1:
		if has_node("SmokeParticles"):
			%SmokeParticles.emitting = true
		if has_node("FireParticles"):
			$FireParticles.emitting = true
			
	if health <= 0:
		die()
		
func update_hp_ui():
	var hp_label = get_node_or_null("/root/Main/UI/HPLabel")

func die():
	if explosion_scene:
		var e = explosion_scene.instantiate()
		e.global_position = global_position
		get_tree().current_scene.add_child(e)
		
	print("GameOver")
	queue_free()
	
func _on_area_entered(area):
	if area.is_in_group("enemy_bullet"):
		take_damage()
		area.queue_free()
