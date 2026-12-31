extends CharacterBody2D

var GRAVITY : float = 1000.0
var MAX_VEL : float = 600.0
var FLAP_SPEED : float = -500.0
var flying : bool = false
var falling : bool = false
const START_POS = Vector2(100, 400)

func _ready():
	reset()

func reset():
	falling = false
	flying = false
	position = START_POS
	set_rotation(0)

func _physics_process(delta):
	if flying or falling:
		velocity.y += GRAVITY * delta
		if velocity.y > MAX_VEL:
			velocity.y = MAX_VEL
		if flying:
			set_rotation(deg_to_rad(velocity.y * 0.05))
		elif falling:
			set_rotation(PI/2)
		move_and_collide(velocity * delta)
	else:
		pass

func flap():
	velocity.y = FLAP_SPEED
