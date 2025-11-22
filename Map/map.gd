extends Control

@onready var player: CharacterBody2D = $Player


# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	$Player.position = Global.pre_battle_position
	print('hello!')

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(_delta: float) -> void:
	get_input()
	
	
func encounter():
	var x = randi_range(1000, 0)
	print(x)
	if  x >= 850:
		Global.pre_battle_position = $Player.position
		get_tree().change_scene_to_file("res://Battle/battle.tscn")


func get_input():
	if Input.is_action_just_pressed('map inventory'):
		print(Global.player_equipment)
		   
func _on_encounter_timer_timeout() -> void:
	if player.direction != Vector2.ZERO:
		encounter()
