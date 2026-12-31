extends Node

@export var chimney_scene : PackedScene

var scoring : bool
var game_running : bool
var game_over : bool
var scroll
var score
var SCROLL_SPEED : float = 4.0
var screen_size : Vector2i
var ground_height : int
var chimneys : Array
const PIPE_DELAY : int = 100
const PIPE_RANGE : int = 200
const a = 1.01

func _ready():
	$ChimneyTimer.wait_time = 1.5
	SCROLL_SPEED = 4.0
	$Santa.GRAVITY = 1000.0
	$Santa.MAX_VEL = 600.0
	$Santa.FLAP_SPEED = -500.0
	scoring = false
	screen_size = get_window().size
	ground_height = $Ground.get_node("Sprite2D").texture.get_height()
	new_game()

func new_game():
	score = 0
	$Score.text = "SCORE: " + str(score)
	game_running = false
	game_over = false
	score = 0
	scroll = 0
	$GameOver.hide()
	get_tree().call_group("chimneys", "queue_free")
	chimneys.clear()
	generate_chimneys()
	$Santa.reset()
	await get_tree().create_timer(5)
	scoring = true

func _input(event):
	if game_over == false:
		if event is InputEventMouseButton:
			if event.button_index == MOUSE_BUTTON_LEFT and event.pressed:
				if game_running == false:
					start_game()
				else:
					if $Santa.flying:
						$Santa.flap()
						check_top()

func start_game():
	$ChimneyTimer.wait_time = 1.5
	SCROLL_SPEED = 4.0
	$Santa.GRAVITY = 1000.0
	$Santa.MAX_VEL = 600.0
	$Santa.FLAP_SPEED = -500.0
	game_running = true
	$Santa.flying = true
	$Santa.flap()
	$ChimneyTimer.start()

func _process(delta):
	if game_running:
		scroll += SCROLL_SPEED
		if scroll >= screen_size.x:
			scroll = 0
		for chimney in chimneys:
			chimney.position.x -= SCROLL_SPEED

func _on_chimney_timer_timeout():
	generate_chimneys()
	$ChimneyTimer.wait_time *= 2-a
	SCROLL_SPEED *= a
	#$Santa.GRAVITY *= a
	$Santa.MAX_VEL *= a
	#$Santa.FLAP_SPEED *= a
	await get_tree().create_timer($ChimneyTimer.wait_time/3)
	if scoring:
		score += 1
	$Score.text = "SCORE: " + str(score)

func generate_chimneys():
	var chimney = chimney_scene.instantiate()
	chimney.position.x = screen_size.x + PIPE_DELAY
	chimney.position.y = (screen_size.y - ground_height) / 2 + randi_range(-PIPE_RANGE, PIPE_RANGE * 0.75)
	chimney.hit.connect(santa_hit)
	add_child(chimney)
	chimneys.append(chimney)

func check_top():
	if $Santa.position.y < 0:
		$Santa.falling = true
		stop_game()

func stop_game():
	scoring = false
	$ChimneyTimer.stop()
	$GameOver.show()
	$Santa.flying = false
	game_running = false
	game_over = true

func santa_hit():
	$Santa.falling = true
	stop_game()


func _on_ground_hit():
	$Santa.falling = false
	stop_game()


func _on_game_over_restart():
	new_game()
