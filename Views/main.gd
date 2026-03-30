extends Node2D
var levels = [
	preload("res://Entities/Levels/level_1.tscn"),
	preload("res://Entities/Levels/level_2.tscn"),
	preload("res://Entities/Levels/level_3.tscn")
]
@onready var level = $LevelContainer/Level1
var player_progressing = null
var index = 1
# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	pass
#@onready var player = %Player

# Called every frame. 'delta' is the elapsed time since the previous frame.
		
	

func nextlevel():
	print("testi")
	print("Mitä paskaa")
	var array_size = levels.size() - 1
	if index < array_size:
		index += 1
	else:
		return
	for c in %LevelContainer.get_children():
		c.queue_free()

		
	
	var scene_instance = levels[index].instantiate()
	scene_instance.turnarrowright()
	scene_instance.activate_area_by_str("right")
	%LevelContainer.add_child(scene_instance)
	
func previouslevel():
	print("hehhasfklaj")
	if index > 0 :
		index -= 1
	#if index == 0 and %LeftCheck.Monitoring == true:
		#win("2")
		
	else:
		return
	for c in %LevelContainer.get_children():
		c.queue_free()
	var scene_instance = levels[index].instantiate()
	scene_instance.turnarrowleft()
	scene_instance.activate_area_by_str("left")
	%LevelContainer.add_child(scene_instance)
	
	

func reset():
	get_tree().reload_current_scene()
	

func get_other_player(exported_id:int):
	if exported_id == 2:
		return 1
	elif exported_id:
		return 2
	assert(exported_id, "Exported id not found.")

func delete_level():
	for c in %LevelContainer.get_children():
		c.queue_free()
	 


func win(id):
	var lid = get_other_player(id)
	print("Player %s wins!" %id)
	%WinningScene.show()
	%WinningScene.text(id, lid)
	delete_level()
