extends CharacterBody2D
@export var player_id:int

const SPEED = 300.0
const JUMP_VELOCITY = -400.0
const HIT_LENGTH = 0.5

var hitting = false
var run = false
var dead = false

var lives = 3



func hit():
	%Character.play("hit")
	%HitSfx.play()
	hitting = true
	await get_tree().create_timer(HIT_LENGTH).timeout
	var sword = get_node_or_null("%Sword")
	if is_instance_valid(sword):
		%Sword.monitoring = true
	await get_tree().create_timer(HIT_LENGTH).timeout
	hitting = false
	if is_instance_valid(sword):
		%Sword.monitoring = false
		%Character.play("idle")


func die():
	%Sword.queue_free()
	dead = true
	%HurtSfx.play()
	set_collision_layer_value(1, false)
	set_collision_mask_value(1, false)
	#set_collision_layer_value(2, true)
	set_collision_mask_value(2, true)
	self.remove_from_group("player")
	%Character.play("die")
	var level = get_tree().get_first_node_in_group("level")
	otherplayerdirection()
	level.player_died(player_id)
	
	lives -= 1
	#queue_free()
	
	
#func get_player_by_id(player_id):
	#var players = get_tree().get_nodes_in_group("player")
	#for i in players:
		
	
func color():
	if player_id == 2:
		modulate = Color(0.389, 1.0, 0.22, 1.0)

func otherplayerdirection():
	var players = get_tree().get_nodes_in_group("player")
	var own_x_pos = self.global_position.x
	var other_player = null
	for i in players:
		if i != self:
			other_player = i
			break
	if other_player:
		var direction = other_player.global_position.x - own_x_pos
		if direction >= 0:
			%Visual.scale.x = 1
		else:
			%Visual.scale.x = -1
	
func get_hit():
	die()

func handle_movement(delta):
	# Add the gravity
	if not is_on_floor():
		velocity += get_gravity() * delta
	
	# Handle jump.
	if Input.is_action_just_pressed("p%s_jump" %player_id) and is_on_floor():
		velocity.y = JUMP_VELOCITY

	# Get the input direction and handle the movement/deceleration.
	# As good practice, you should replace UI actions with custom gameplay actions.
	var direction := Input.get_axis("p%s_left" %player_id, "p%s_right" %player_id)
	if direction == 0 and not hitting:
		%Character.play("idle")
	if direction:
		velocity.x = direction * SPEED
		%Visual.scale.x = direction
		if not hitting:
			%Character.play("run")
	else:
		velocity.x = move_toward(velocity.x, 0, SPEED)
		run = false
	move_and_slide()

func handle_input():
	if Input.is_action_just_pressed("p%s_hit" %player_id):
		if not hitting:
			hit()
		
		
func _physics_process(delta: float) -> void:
	if dead:
		if not is_on_floor():
			velocity += get_gravity() * delta
		velocity.x = move_toward(velocity.x, 0, 5)
		move_and_slide()
		return
		
	handle_movement(delta)
	handle_input()


func _ready():
	otherplayerdirection()
	
