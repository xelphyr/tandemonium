extends CharacterBody2D

const SPEED = 100.0              # Sideways speed
const FLY_VELOCITY = 1000.0     #Max fly speed (up)
const DAMAGE_FACTOR = 0.4        #What percent of the FLY_VELOCITY you have to be to crash into a ceiling?
const FLY_ACCEL = -500.0         #Acceleration of flight
const FALLDOWN_THRUST_MULT = 3   #When falling down, how much more intense should FLY_ACCEL be?
const DAMAGE_COOLDOWN = 0.3;
const RESTITUTION = 0.5;

const FLY_TIME = 1.5; #Seconds of fly time

var maxHealth : int = 5;
var health : int = 5;
var dmgCooldown : float = 0.0;
var airTime : float = 1.5;

var isFlying : bool = false

signal health_changed(current: int, max: int)
signal airtime_signal(t: float, max_t : float)

func _ready():
	call_deferred("initialize")

func initialize():
	emit_signal("health_changed", health, maxHealth) # Initial update
	print("Sent signal")

func _physics_process(delta: float) -> void:
	isFlying = Input.is_action_pressed("fly") && (airTime > 0)
	
	# All Fly-time checks
	if isFlying:
		if velocity.y > 0:
			velocity.y = max(velocity.y+FLY_ACCEL*delta*FALLDOWN_THRUST_MULT, -FLY_VELOCITY);
		else:
			velocity.y = max(velocity.y+FLY_ACCEL*delta, -FLY_VELOCITY);
			
	#Gravity
	if not is_on_floor() and not isFlying:
		velocity += get_gravity() * delta
		
	var direction : float = Input.get_axis("left", "right")
	if direction:
		velocity.x = direction * SPEED
	else:
		velocity.x = move_toward(velocity.x, 0, SPEED)
	
	var oldVelocity := velocity
	
	var isOnGround : bool = false
	
	move_and_slide()
	for i in get_slide_collision_count():
		var collision = get_slide_collision(i)
		var normal := collision.get_normal()
		var collider = collision.get_collider()
		
		if is_on_floor():
			isOnGround = true
		
		if collider.is_in_group("Damaging") and dmgCooldown <= 0.0:
			velocity = oldVelocity.bounce(normal)
			dmgCooldown = DAMAGE_COOLDOWN
			takeDmg(1)
			print("Health lost from deadly object!")  
			print(health)
			
		elif collider.is_in_group("Hard") and (normal * oldVelocity.dot(normal)).length() > FLY_VELOCITY*DAMAGE_FACTOR and dmgCooldown <= 0.0:
			dmgCooldown = DAMAGE_COOLDOWN
			velocity = oldVelocity.bounce(normal)*RESTITUTION
			takeDmg((normal * oldVelocity.dot(normal)).length() / ( FLY_VELOCITY*DAMAGE_FACTOR))
			print("Health lost from headbonk!")  
			print(health)
	
	
	if dmgCooldown > 0 :
		dmgCooldown -= delta
	
	if isFlying:
		airTime = max(airTime - delta, 0)
	elif isOnGround:
		airTime = min(airTime + delta, FLY_TIME)
	emit_signal("airtime_signal", airTime, FLY_TIME)



func takeDmg(h: int) -> void:
	health = max(health-h, 0)
	if health == 0:
		triggerDeath()
	emit_signal("health_changed", health, maxHealth)
	
func heal(h: int) -> void:
	health = min(health+h, maxHealth)
	emit_signal("health_changed", health, maxHealth)

func setMaxHealth(h: int) -> void:
	maxHealth = h
	emit_signal("health_changed", health, maxHealth)
	
func triggerDeath() -> void:
	position = Vector2(0,-5)
	health = 5
	velocity = Vector2(0,0)
	emit_signal("health_changed", health, maxHealth)
