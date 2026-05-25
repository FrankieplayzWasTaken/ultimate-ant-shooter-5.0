extends Area2D

@export var speed = 500.0

var move_direction = Vector2.DOWN
var is_tracking = true

func _ready():
	if has_node("TrackingTimer"):
		$TrackingTimer.timeout.connect(_on_tracking_timer_timeout)
	else:
		print("error")
		
	lock_on_player()
	
func _process(delta):
	if is_tracking:
		lock_on_player()
	if move_direction == Vector2.ZERO:
		move_direction = Vector2.DOWN
	global_position += move_direction * speed * delta
	
	if global_position.y > 900 or global_position.y < -100 or global_position.x > 1600 or global_position.x < -200:
		queue_free()
		
func lock_on_player():
	var players = get_tree().get_nodes_in_group("player")
	if players.size() > 0:
		var target_player = players[0]
		var dir = (target_player.global_position - global_position). normalized()
		if dir != Vector2.ZERO:
			move_direction = dir

func _on_tracking_timer_timeout():
	is_tracking = false
	
func _on_area_entered(area):
	if area.is_in_group("player"):
		if area.has_method("die"):
			area.die()
			queue_free()
