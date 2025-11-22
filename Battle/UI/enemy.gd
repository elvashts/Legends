extends Control

var object_name
var speed
var health
var maxhealth
var strength
var magic
var defense
var actions: Array = []
var data: Dictionary
var quarter_resist
var half_resist
var weakness
var critical_weakness
var gold_drop

@onready var enemy_sprite: TextureRect = $VBoxContainer/EnemySprite
@onready var enemy_title: Label = $VBoxContainer/EnemyName
@onready var healthbar: ProgressBar = $VBoxContainer/Health

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	enemy_sprite.scale = Vector2(3,3)

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(_delta: float) -> void:
	pass
	
func build_enemy():
	enemy_sprite.texture = load(data['sprite'])
	enemy_title.text = data['name']
	object_name = data['name']
	healthbar.max_value = data['maxhealth']
	healthbar.value = data['health']
	speed = data['speed']
	maxhealth = data['maxhealth']
	health = data['health']
	strength = data['strength']
	magic = data['magic']
	defense = data['defense']
	actions = data['actions']
	quarter_resist = data['quarter resist']
	half_resist = data['half resist']
	weakness = data['weakness']
	critical_weakness = data['critical weakness']
	gold_drop = data['gold drop']
	
func death():
	queue_free()
