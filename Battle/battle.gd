extends Control

@onready var character_scene = load("res://Battle/UI/character.tscn")
@onready var battle_timer: Timer = $BattleTimer
@onready var main_button_scene = load("res://Battle/UI/main_button.tscn")
@onready var enemy_scene = load('res://Battle/UI/enemy.tscn')
@onready var spell_button_scene = load("res://Battle/UI/Spell Buttons/spell_button.tscn")

var enemy_amount : int = 1
var active_queue : Array = []
var active_index : int = 0
var current_enemies : Array
var current_enemies_index: int
var current_actor_index: int
var current_spell: Global.CharacterSpells
var current_target_index : int
var current_actor: Control
var current_spell_index: int
var current_spell_list: Array
var current_gold_drop: int = 0
var fight_over: bool = false

func _ready() -> void:
	
	$VictoryDefeat.hide()

	battle_timer.start()
	
	#Cursor initially not visible
	$Cursor.visible = false
	
	#place player's party members
	for party_member in Global.current_party:
		var new_member = character_scene.instantiate()
		$Characters.add_child(new_member)
		new_member.setup_battle_stats(Global.character_stats_data[party_member])
		new_member.connect('im_ready', character_ready)
		new_member.connect('im_not_ready', character_not_ready)
		
	#place player's main UI buttons
	for button in Global.battle_buttons:
		print('making buttons' + str(button))
		var new_button = main_button_scene.instantiate()
		new_button.press.connect(button_handler)
		new_button.setup(button - 1)
		$MainButtons.add_child(new_button)
		$MainButtons.show()
		
	#place enemies
	var initial_enemy_pos = Vector2.ZERO
	for i in range (0, 4):
		var chosen_type = random_enemy(Global.current_biome)
		var new_enemy = enemy_scene.instantiate()
		$Enemies.add_child(new_enemy)
		new_enemy.position = initial_enemy_pos
		initial_enemy_pos += Vector2(256,0)
		new_enemy.data = get_mon_data(Global.current_biome, chosen_type)
		current_enemies.append(new_enemy)
		new_enemy.build_enemy()
		
func random_enemy(biome):
	match biome:
		'plains':
			return randi_range(0, len(Global.PlainsMonsters) -1)
		'cave':
			return randi_range(0, len(Global.CaveMonsters) - 1)
			
func get_mon_data(biome, chosen_type):
	match biome:
		'plains':
			return Global.plains_mon_data[chosen_type]
		'cave':
			return Global.cave_mon_data[chosen_type]
		
func button_handler(type):
	if len(active_queue) >= 1:
		match type:
			0:
				$Cursor.visible = true
				current_enemies_index = 0
				Global.battle_state = Global.BattleStates.TARGET
				var target = await choose_target(current_enemies)
				var attacker = current_actor
				
				var damage = calc_damage(attacker, target, 'attack', null)
				deal_damage(target, attacker, damage)
			1:
				$Cursor.visible = true
				current_enemies_index = 0
				Global.battle_state = Global.BattleStates.MAGIC
				current_spell_list = create_spell_list(current_actor)
				var selected_spell = await choose_spell()
				
				var target = await choose_target(current_enemies)
				var attacker = current_actor
				var damage = calc_damage(attacker, target, 'magic', selected_spell)
				deal_damage(target, attacker, damage)
				
			2:
				print('Item')
			3:
				print('Defend')
				
func calc_damage(attacker, target, type, spell):
	match type:
		'attack':
			return attacker.strength * attacker.equipment['main hand']['atkpow']
		'magic':
			return attacker.magic * spell['magepow'] * check_element(target, spell)
			

func check_element(target, spell):
	print(target.weakness)
	return 1
		
func _process(_delta: float) -> void:
	for child in $Characters.get_children():
		if child.action_timer.value >= 100:
			current_actor = child
			$BattleTimer.stop()
	

func deal_damage(target, attacker, damage):
	target.health -= damage
	target.healthbar.value = target.health
	attacker.action_timer.value = 0
	if target.health <= 0:
		current_enemies.erase(target)
		current_gold_drop += target.gold_drop
		target.queue_free()
		check_enemies(current_enemies)
	if Global.battle_state == Global.BattleStates.VICTORY:
		return
	for children in $MagicList/VBoxContainer.get_children():
		children.queue_free()
	$Cursor.visible = false
	Global.battle_state = Global.BattleStates.MAIN
	current_actor = null
	$BattleTimer.start()
	
func choose_target(options):
	while Global.battle_state == Global.BattleStates.TARGET:
		await get_tree().process_frame
		if options == current_enemies:
			if Input.is_action_just_pressed('right'):
				current_enemies_index = (current_enemies_index + 1) % len(current_enemies)
			if Input.is_action_just_pressed('left'):
				current_enemies_index = (current_enemies_index - 1) % len(current_enemies)
			$Cursor.position = current_enemies[current_enemies_index].position
			if Input.is_action_just_pressed('circle-confirm'):
				break
	Global.battle_state = Global.BattleStates.MAIN
	return current_enemies[current_enemies_index]

func choose_spell():
	while Global.battle_state == Global.BattleStates.MAGIC:
		await get_tree().process_frame
		if Input.is_action_just_pressed('down'):
			current_spell_index = (current_spell_index + 1) % len(current_spell_list)
		if Input.is_action_just_pressed('up'):
			current_spell_index = (current_spell_index - 1) % len(current_spell_list)
		$Cursor.global_position = current_spell_list[current_spell_index].global_position + Vector2(-64,0)
		if Input.is_action_just_pressed('circle-confirm'):
			break
	Global.battle_state = Global.BattleStates.TARGET
	return current_spell_list[current_spell_index]		
	
func create_spell_list(actor):
	for spell in actor.data['known spells']:
		var new_spell = spell_button_scene.instantiate()
		$MagicList/VBoxContainer.add_child(new_spell)
		new_spell.setup(Global.character_magic_data[spell])
	return $MagicList/VBoxContainer.get_children()
		
func _on_battle_timer_timeout() -> void:
	for character in $Characters.get_children():
		character.action_timer.value += character.speed
	for enemy in $Enemies.get_children():
		pass
	battle_timer.stop()
	battle_timer.start()
	
func character_ready(character):
	active_queue.append(character)
	
func character_not_ready(character):
	if character in active_queue:
		active_queue.erase(character)
	
func _unhandled_input(event: InputEvent) -> void:
	if Global.battle_state == Global.BattleStates.MAIN:
		if Input.is_action_just_pressed('toggle'):
			print('toggle')
			if len(active_queue) >= 1:
				current_actor_index = (current_actor_index + 1) % len(active_queue)
				current_actor = active_queue[current_actor_index]
		if Input.is_action_just_released("circle-confirm") and not event.is_echo():
			for button in $MainButtons.get_children():
				if button.type == 0:
					print('Attack')
					button._on_pressed()
					await get_tree().process_frame
		if Input.is_action_just_released("square-magic") and not event.is_echo():
			for button in $MainButtons.get_children():
				if button.type == 1:
					print('Magic')
					button._on_pressed()
					await get_tree().process_frame

func check_enemies(enemies):
	if enemies.is_empty():
		Global.battle_state = Global.BattleStates.VICTORY
		var next_scene_path = await victory()
		get_tree().change_scene_to_file(next_scene_path)
					
func victory():
	Global.battle_state = Global.BattleStates.VICTORY
	print('VICTORY')
	battle_timer.stop()
	for child in get_children():
		if child is not Timer:
			if child.visible:
				child.visible = false
		$VictoryDefeat.show()
		$VictoryDefeat.visible = true
		$BG.visible = true
		
	await get_tree().process_frame  

	while Global.battle_state == Global.BattleStates.VICTORY:
		await get_tree().process_frame
		if Input.is_action_just_pressed("start"):
			Global.battle_state = Global.BattleStates.MAIN
			break
		if Input.is_action_just_pressed("circle-confirm"):
			print(current_gold_drop)
			
	return "res://Map/map.tscn"
			
		
		
	
