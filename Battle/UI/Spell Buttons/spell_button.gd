extends Button

var type
var magepow: int
var cost: int
signal press(type)
var data: Dictionary
# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	pass # Replace with function body.


func setup(spell_data):
	data = spell_data
	text = data['name']
	magepow = data['magepow']
	cost = data['cost']
	icon = load("res://Battle/UI/Spell Buttons/" + str(data['name']) + ".png")


func _on_pressed() -> void:
	press.emit(type)
