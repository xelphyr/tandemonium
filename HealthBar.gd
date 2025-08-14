# HealthBar.gd
extends HBoxContainer

@export var full_heart: Texture2D
@export var empty_heart: Texture2D

var current_health: int
var max_health: int

func _ready():
	# If you know where the player is in the scene:
	var player = get_tree().get_first_node_in_group("player") # Or $Player
	if player:
		player.health_changed.connect(update_health)

func update_health(current: int, max: int):
	current_health = current
	max_health = max
	_draw_hearts()

func _draw_hearts():
	# Clear existing hearts
	for child in get_children():
		child.queue_free()

	# Add new hearts
	for i in range(max_health):
		var heart = TextureRect.new()
		heart.texture = full_heart if (i < current_health) else empty_heart
		heart.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		heart.custom_minimum_size = Vector2(32, 32) # Heart size
		add_child(heart)
