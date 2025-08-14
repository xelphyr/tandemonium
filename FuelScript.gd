extends Panel

@export var bar : Panel

func _ready():
	# If you know where the player is in the scene:
	var player = get_tree().get_first_node_in_group("player") # Or $Player
	if player:
		player.airtime_signal.connect(update_bar)
		print("conectun sucesd")
		
func update_bar(t : float, max_t : float) -> void:
	print("fli")
	bar.scale.x = t/max_t
