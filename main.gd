extends Node2D

@export var alien_scene: PackedScene #导出变量
@export var enemy_bullet_scene: PackedScene
@export var enemy_muzzle_flash: PackedScene

var rows = 5
var cols = 11
var spacing = Vector2(64, 48)
var direction = 1
var move_speed = 30.0

var score = 0

func _ready():
	spawn_formation()
	
func spawn_formation():
	for row in range(rows):
		for col in range(cols):
			var alien = alien_scene.instantiate()
			var x_pos = 200 + col * spacing.x
			var y_pos = 100 + row * spacing.y
			alien.position = Vector2(x_pos, y_pos)
			
			add_child(alien)
			
# --------------------------------------
			
func _process(delta):
	$ParallaxBackground.scroll_offset.y += 100 * delta
# $ParallaxBackground

	
	var all_aliens = get_tree().get_nodes_in_group("aliens")
	if all_aliens.size() == 0: 
		show_victory()
		return
		
	if all_aliens.size() == 0:
		print("Instruder has been killed, welldone")
		return
		
	var total_initial_aliens = rows * cols # 55
	var speed_boost = (total_initial_aliens - all_aliens.size()) * 25
	var current_speed = move_speed + speed_boost	
	
	var should_reverse = false
	var move_vector = Vector2(direction * current_speed * delta, 0)	

	for alien in all_aliens:
		alien.position += move_vector
		
		if (alien.global_position.x > 1230 and direction > 0) or (alien.global_position.x < 50 and direction < 0):
			should_reverse = true
			
		if alien.global_position.y > 650:
			show_game_over()	
			return
			
	for alien in all_aliens:
		
		if alien.global_position.y > 650:
			print("Game Over")
			get_tree().reload_current_scene
			return
			
			
	if should_reverse:
		descend_and_reverse(all_aliens)

		
func descend_and_reverse(aliens_list):
	direction *= -1
	for alien in aliens_list:
		alien.position.y += 20
		
func add_score(amount):
	score += amount
	update_score_label()
	
func update_score_label():
	$CanvasLayer/ScoreLabel.text = "Score: " + str(score)
		
func show_game_over():
	$CanvasLayer/GameOverLabel.visible = true
	
	set_process(false)
	
	await get_tree().create_timer(3.0).timeout
	get_tree().reload_current_scene()

func show_victory():
	$CanvasLayer/GameOverLabel.text = "YOU WIN"	
	$CanvasLayer/GameOverLabel.modulate = Color.GREEN
	$CanvasLayer/GameOverLabel.visible = true
	set_process(false)

	await get_tree().create_timer(3.0).timeout
	get_tree().reload_current_scene()

func _on_enemy_shoot_timer_timeout():
	var aliens = get_tree().get_nodes_in_group("aliens")
	
	if aliens.size() > 0:
		var random_alien = aliens[randi() % aliens.size()]
		
		shoot_enemy_bullet(random_alien.global_position)
		
func shoot_enemy_bullet(pos):
	var b = enemy_bullet_scene.instantiate()
	b.global_position = pos
	add_child(b)
	
	if enemy_muzzle_flash:
		var flash = enemy_muzzle_flash.instantiate()
		flash.global_position = pos + Vector2(0, 20)
		add_sibling(flash)
	
func _on_alien_killed():
	%EnemySootTimer.wait_time = max(0.5, $EnemyShootTimer.wait_time - 0.05)
	
	
