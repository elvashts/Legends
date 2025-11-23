extends Node

var biome = Global.BIOME0
var player = []
var iplayer = 0
var enemy = []
var battle_gold = 0

func add_players():
	for p in Global.PLAYER0:
		player.append(Global.PLAYER_DATA[p].duplicate())

func add_enemies():
	for i in range(Global.NUM_BATTLE_ENEMIES):
		var type = Global.MONSTER_BY_BIOME[biome].pick_random()
		enemy.append(Global.MONSTER_DATA[type].duplicate())

func attack(i):#ienemy
	deal_damage(i, attack_damage(player[iplayer]))

func deal_damage(i, d):#ienemy, damage
	var e = enemy[i]
	e.health -= d
	if e.health <= 0:
		enemy.remove_at(i)
		battle_gold += e.gold_drop
		#check_enemies(S.enemies)
	#if Global.battle_state == Global.BattleStates.VICTORY:
	#	return
	for en in enemy:
		print(en.health)
	print()

func attack_damage(a):#attacker
	return a.strength * a.equipment['main hand'].atkpow

func check_element(t, _spell):#target
	print(t.weakness)
	return 1

func magic_damage(a, t, spell):#attacker, target
	return a.magic * spell.magepow * check_element(t, spell)
