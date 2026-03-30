extends Control


# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	pass # Replace with function body.


# Called every frame. 'delta' is the elapsed time since the previous frame.



func text(winner, loser):
	var teksti = %Label
	teksti.text = "Player %s wins! \n Any last words Player %s" %[winner, loser]
