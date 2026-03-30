extends Node2D
@export var player_scene: PackedScene
var pause_menu_scene:PackedScene = preload("res://Entities/UI/pause_menu.tscn")

var dead_players: Array[int] = []
var alive_players: Array[int] = []
var initial = true



#Player position problems when entering a new scene due to unfinished spawning logic see lines below
func spawn_player(exported_id, skip_dead_check = false):
	if (not dead_players.has(exported_id)) and skip_dead_check == false:
		return
	var player_instance = player_scene.instantiate()
	var other_player = get_tree().get_first_node_in_group("player")
	var players = get_tree().get_nodes_in_group("player")
	if skip_dead_check == true:
		if exported_id == 1:
			player_instance.global_position = %Player1Spawn.global_position
		if exported_id == 2:
			player_instance.global_position = %Player2Spawn.global_position
		add_child(player_instance)
		dead_players.erase(exported_id)
		player_instance.player_id = exported_id
		player_instance.color()
		if not initial:
			arrow(exported_id)
		alive_players.append(exported_id)
		print(player_instance, player_instance.global_position)
		return
	
	if exported_id == 1 and other_player:
		var born_place = other_player.global_position.x - 400
		player_instance.global_position = Vector2(born_place, 550)
	if exported_id == 2 and other_player:
		var born_place = other_player.global_position.x + 400
		player_instance.global_position = Vector2(born_place, 550)
	elif exported_id == 2:
		player_instance.global_position = Vector2(1750, 550)
	#Players spawn otherwise in the same location, offset in order to avoid "teoreettisia voimia".
	#add_child(player_instance)
	call_deferred("add_child", player_instance)
	dead_players.erase(exported_id)
	player_instance.player_id = exported_id
	player_instance.color()
	if not initial:
		arrow(exported_id)
	alive_players.append(exported_id)
	print(player_instance, player_instance.global_position)
	
	
	#call_deferred("add_child", player_instance)
	#add_child(player_instance)
	#dead_players.erase(exported_id)
	#player_instance.player_id = exported_id
	#player_instance.color()
	#if not initial:
		#arrow(exported_id)
	#alive_players.append(exported_id)
	#print(player_instance, player_instance.global_position)


func player_died(exported_id):
	initial = false
	alive_players.erase(exported_id)
	print("jotain?")
	if not dead_players.has(exported_id):
		dead_players.append(exported_id)
	if not alive_players.has(exported_id):
		spawn_player(exported_id)
	
func reset_for_new_level():
	dead_players.clear()
	alive_players.clear()
	initial = true

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	reset_for_new_level()
	spawn_player(1, true)
	spawn_player(2, true)
	#var main = get_parent().get_parent()
	#main.nextlevel()

func arrow(dead_player_id):
	%Arrow.show()
	if dead_player_id == 1:
		turnarrowleft()
		activatearea(%LeftCheck)
		#%RightCheck.monitoring = false
		%RightCheck.set_deferred("monitoring", false)
	if dead_player_id == 2:
		turnarrowright()
		activatearea(%RightCheck)
		#%LeftCheck.monitoring = false
		%LeftCheck.set_deferred("monitoring", false)


func turnarrowright():
	%Arrow.scale.x = 1.0
	%Arrow.show()

func turnarrowleft():
	%Arrow.scale.x = -1.0
	%Arrow.show()


func activatearea(checkarea: Area2D):
	#checkarea.monitoring = true
	checkarea.set_deferred("monitoring", true)

func activate_area_by_str(direction: String):
	match direction:
		"left":
			%LeftCheck.monitoring = true
		"right":
			%RightCheck.monitoring = true
	




# Called every frame. 'delta' is the elapsed time since the previous frame.
	


func _on_left_check_body_entered(body: Node2D) -> void:
	if not body.player_id == 2:
		return
	var main = get_tree().get_first_node_in_group("main")
	if main.index == 0:
		main.win(body.player_id)
	elif body.player_id == 2:
		main.previouslevel() # Replace with function body.
func show_arrow():
	%Arrow.show()

func _on_right_check_body_entered(body: Node2D) -> void:
	var main = get_tree().get_first_node_in_group("main")
	if not body.player_id == 1:
		return
	if main.index == 2:
		main.win(body.player_id)
	elif body.player_id == 1:
		main.nextlevel() # Replace with function body.


func _process(_delta: float) -> void:
	if Input.is_action_just_pressed("pause"):
		var Canvas = CanvasLayer.new()
		add_child(Canvas)
		var pause_menu_instance = pause_menu_scene.instantiate()
		get_tree().paused = true
		Canvas.add_child(pause_menu_instance)
		
		
