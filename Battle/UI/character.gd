extends Control

var speed: int 
var strength : int 
var magic: int
var maxhealth: int 
var health: int
var defense: int
var data : Dictionary
var object_name: String
var equipment: Dictionary
@onready var action_timer: ProgressBar = $HBoxContainer/ActionTimer

signal im_ready(character)
signal im_not_ready(character)

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	pass # Replace with function body.


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(_delta: float) -> void:
	pass

func setup_battle_stats(char_data):
	data = char_data
	object_name = data['name']
	$HBoxContainer/Label.text = object_name
	speed = data['speed']
	maxhealth = data['maxhealth']
	health = data['health']
	strength = data['strength']
	magic = data['magic']
	defense = data['defense']
	equipment = data['equipment']
	$HBoxContainer/Photo.texture = load(data['sprite'])
	


func _on_action_timer_value_changed(value: float) -> void:
	if value >= 100:
		im_ready.emit(self)
	if value == 0:
		im_not_ready.emit(self)
