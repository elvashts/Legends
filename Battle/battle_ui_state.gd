extends Node

#region Command
enum Command { ATTACK, MAGIC, ITEM, DEFEND }

func commandLabel(c):
	match c:
		Command.ATTACK: return 'Attack'
		Command.MAGIC: return 'Magic'
		Command.ITEM: return 'Item'
		Command.DEFEND: return 'Defend'
#endregion

var battle_state: BattleState
var enemy: Array = []

func cursor(): return get_node('../Battle/Cursor')
func mbs(): return get_node('../Battle/MainButtons')
func mb(i): return mbs().get_child(i)
#func hide_cursor(): $Cursor.hide()
func move_cursor_to_enemy(i):#ith enemy
	cursor().position = enemy[i].global_position
func move_cursor_to_main_button(i):#ith button
	cursor().position = mb(i).global_position

class BattleState:
	func handle_input():
		pass

class BSCommand extends BattleState:
	var p: Node
	var x: int
	var y: int
	
	func _init(parent):
		p = parent
		x = 0
		y = 0
	
	func handle_input():
		if Input.is_action_just_pressed('left'):
			x = clamp(x - 1, 0, 1)
		if Input.is_action_just_pressed('right'):
			x = clamp(x + 1, 0, 1)
		if Input.is_action_just_pressed('up'):
			y = clamp(y - 1, 0, 1)
		if Input.is_action_just_pressed('down'):
			y = clamp(y + 1, 0, 1)
		else:
			var i#relies on the order of the enum
			if y == 0:
				if x == 0: i = 0
				else: i = 1
			else:
				if x == 0: i = 2
				else: i = 3
			if Input.is_action_just_pressed('circle-confirm'):
				p.battle_state = BSTarget.new(p, i)
			else:
				p.move_cursor_to_main_button(i)

class BSTarget extends BattleState:
	var p: Node
	var c: Command
	var i: int
	
	func _init(parent, command):
		p = parent
		c = command
		i = 0
	
	func handle_input():
		if Input.is_action_just_pressed('left'):
			i = (i - 1) % len(p.enemy)
		if Input.is_action_just_pressed('right'):
			i = (i + 1) % len(p.enemy)
		if Input.is_action_just_pressed('circle-confirm'):
			match c:
				Command.ATTACK:
					S.attack(i)
				_: push_error('BSTarget::confirm: unknown command: ', c)
			return i
		else:
			p.move_cursor_to_enemy(i)
		

func _ready():
	battle_state = BSCommand.new(self)
