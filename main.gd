extends Node

#preload obstacles
var truck_kun_scene = preload("res://scenes/truck_kun.tscn")

const NOTMIKU_START_POS := Vector2i(150, 485)
const CAM_START_POS := Vector2i(576, 324)

var score : int
var high_score : int
const SCORE_MOD : int = 10
var time : float
var difficulty
const MAX_DIFFICULTY : int = 2

#NTS: LATER ON CHANGE THIS WITH THE KNOB SHIT 
var speed : float
const START_SPEED : float = 10.0
const MAX_SPEED : int = 25
const SPEED_MOD : int = 5000
var screen_size : Vector2i
var ground_height : int
var game_running : bool
var obstacle_types := [truck_kun_scene]
var obstacles : Array
var last_obs 

# Called when the node enters the scene tree for the first time.
func _ready():
	screen_size = get_window().size
	ground_height = $Ground.get_node("Sprite2D").texture.get_height()
	$Game_Over.get_node("Button").pressed.connect(new_game)
	$TitleScreen.get_node("Button").pressed.connect(start_game)
	new_game()# Replace with function body.
	
func start_game():
	$TitleScreen.hide()
	game_running = true

#restarts everything when a new game starts
func new_game():
	#reset variables
	score = 0
	show_score()
	get_tree().paused = false
	game_running = false
	
	difficulty = 0
	
	#reset obs
	for obs in obstacles:
		obs.queue_free()
	obstacles.clear()
		
	
	#reset the pos 
	$NotMiku.position = NOTMIKU_START_POS
	$NotMiku.velocity = Vector2i(0, 0)
	$Camera2D.position = CAM_START_POS
	$Ground.position = Vector2i(0, 0)
	
	#reset game over screen
	$Game_Over.hide()


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(_delta):
	if game_running:
		#speed up & adjust difficulty 
		speed = START_SPEED
		adjust_difficulty()
		
		#generating obstacles
		generate_obs()
		
		#move notmiku & camera
		$NotMiku.position.x += speed 
		$Camera2D.position.x += speed 
		
		#update score
		score += speed
		show_score()
		
		#update ground pos
		if $Camera2D.position.x - $Ground.position.x > screen_size.x * 1.5:
			$Ground.position.x += screen_size.x
			
		#remove dead obs 
		for obs in obstacles:
			if obs.position.x < ($Camera2D.position.x - screen_size.x):
				remove_obs(obs)
	else: 
		if Input.is_action_pressed("ui_accept"):
			start_game()
		
func generate_obs():
	var _spawn_trigger_x = $Camera2D.position.x + screen_size.x
	@warning_ignore("integer_division")
	if obstacles.is_empty() or last_obs.position.x < score + randi_range(300,500):
		var obs_type = obstacle_types[randi() % obstacle_types.size()]
		var obs 
		var max_obs = 1
		for i in range(randi() % max_obs + 1):
			obs = obs_type.instantiate()
			var obs_height = obs.get_node("Sprite2D").texture.get_height()
			var _obs_scale = obs.get_node("Sprite2D").scale
			
			var obs_x : int  = screen_size.x + float(score) + 150.0 * float(i * 100)
			var obs_y : int = screen_size.y - ground_height - (obs_height /2) + 750
			last_obs = obs
			add_obs(obs, obs_x, obs_y)
		
func add_obs(obs,x,y):
	obs.position = Vector2i(x, y)
	obs.body_entered.connect(hit_obs)
	add_child(obs)
	obstacles.append(obs)
		
func remove_obs(obs):
	obs.queue_free()
	obstacles.erase(obs)
	
func hit_obs(body):
	if body.name == "NotMiku":
		game_over()

func show_score():
	$HUD.get_node("Score").text = "SCORE: " + str(score / SCORE_MOD)
	
func check_high_score():
	if score > high_score:
		high_score = score 
	$HUD.get_node("HighScore").text = "HIGH SCORE: " + str(high_score / SCORE_MOD)
			
func adjust_difficulty():
	difficulty = score / SPEED_MOD
	if difficulty > MAX_DIFFICULTY:
		difficulty = MAX_DIFFICULTY
		
func game_over():
	check_high_score()
	get_tree().paused = true
	game_running = false
	$Game_Over.show()
	
	
