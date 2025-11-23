extends Control

@onready var battle_timer: Timer = $BattleTimer

const MAIN_BUTTON_SCENE = preload('res://Battle/UI/main_button.tscn')
const PLAYER_SCENE = preload('res://Battle/UI/character.tscn')
const ENEMY_SCENE = preload('res://Battle/UI/enemy.tscn')

var player : Array
var iplayer: int = 0

func _ready():
	battle_timer.start()
		
	for c in B.Command.values():
		var b = MAIN_BUTTON_SCENE.instantiate()
		b.setup(B.commandLabel(c), func():
			#$Cursor.show()
			S.do_command(c)
		)
		$MainButtons.add_child(b)
	
	S.add_players()
	for p in S.player:
		var bp = PLAYER_SCENE.instantiate()
		$Characters.add_child(bp)
		bp.setup_battle_stats(p)
		#p.connect('im_ready', character_ready)
		#p.connect('im_not_ready', character_not_ready)
		
	S.add_enemies()
	for i in range(S.enemy.size()):
		var e = ENEMY_SCENE.instantiate()
		$Enemies.add_child(e)
		e.position = Vector2(i * Global.ENEMY_SPACING, 0)
		e.data = S.enemy[i]
		e.build_enemy()
		B.enemy.append(e)

func _process(_delta):
	var i = B.battle_state.handle_input()
	if i != null and i >= 0:
		var e = B.enemy[i]
		e.healthbar.value = e.health
		#attacker.action_timer.value = 0
		if e.health <= 0:
			B.enemy.remove_at(i)
			e.queue_free()
			#check_enemies(S.enemies)
		for c in $MagicList/VBoxContainer.get_children():
			c.queue_free()
		$BattleTimer.start()
