extends Area2D

@export var speed = 1200

func _process(delta):
	position.y -= speed * delta
	
	if position.y < -50:
		queue_free()
		
func _on_area_entered(area):
	if area.is_in_group("aliens"):
		area.queue_free()
		queue_free()
		
		var main_node = get_tree().current_scene
		if main_node.has_method("add_score"):
			main_node.add_score(10)
			
	area.queue_free()
		
	queue_free()
		
