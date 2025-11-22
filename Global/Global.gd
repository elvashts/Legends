extends Node

enum BattleStates {MAIN, ATTACK, MAGIC, ITEM, DEFEND, TARGET, VICTORY}
enum CaveMonsters {STALAG, BEHOLDER}
enum PlainsMonsters {JAGUAR, OGRE, CHOCO}
enum Weapon {SWORD, AXE, GLOVES}
enum MonsterActions {CLAW, HEAL, SHELL, LEAPINGSTRIKE, STAB}
enum PlayableCharacters {CLOUD, TIFA, BARRETT}
enum CharacterSpells {FIRE, WATER, ICE, THUNDER, BIO, NONE}
enum ElementalDamage {FIRE, WATER, ICE, THUNDER, BIO, EARTH, HOLY, DARKNESS, NONE}

var battle_state = BattleStates.MAIN
var battle_buttons = [BattleStates.ATTACK, BattleStates.MAGIC, BattleStates.ITEM, BattleStates.DEFEND]
var battle_buttons_text = ['Attack', 'Magic', 'Item', 'Defend']
var cave_spawn = [CaveMonsters.STALAG, CaveMonsters.BEHOLDER]
var plains_spawn = [PlainsMonsters.JAGUAR, PlainsMonsters.OGRE, PlainsMonsters.CHOCO]
var current_biome = 'plains'
var pre_battle_position : Vector2 = Vector2.ZERO


var party_gold: int
var current_party : Array = [PlayableCharacters.CLOUD, PlayableCharacters.TIFA]

var character_one_equipment: Dictionary = {
	'main hand': weapon_data[Weapon.SWORD],
	'off hand': null,
	
}

var character_two_equipment: Dictionary = {
	'main hand': weapon_data[Weapon.GLOVES],
	'off hand': null,
}

var character_stats_data: Dictionary[PlayableCharacters, Dictionary] = {
	PlayableCharacters.CLOUD : {
	'name': 'Cloud',
	'speed': 18,
	'maxhealth': 100,
	'health': 100,
	'maxmana': 40,
	'mana': 40,
	'strength': 5,
	'magic': 4,
	'defense': 5,
	'equipment': character_one_equipment,
	'known spells': [CharacterSpells.THUNDER, CharacterSpells.WATER, CharacterSpells.ICE],
	'sprite': "res://Battle/Player Sprites/cloud.png",
	
	},
	PlayableCharacters.TIFA : {
	'name': 'Tifa',
	'speed': 22,
	'maxhealth': 60,
	'health': 60,
	'maxmana': 60,
	'mana': 60,
	'strength': 3,
	'magic': 5,
	'defense': 4,
	'equipment': character_two_equipment,
	'known spells': [CharacterSpells.FIRE, CharacterSpells.WATER, CharacterSpells.ICE],
	'sprite': "res://Battle/Player Sprites/tifa.png",
	},
}




const weapon_data: Dictionary[Weapon, Dictionary] = {
	Weapon.SWORD: {
		'name': 'Sword',
		'atkpow': 4,
		'crit chance': .05,
		},
	Weapon.AXE: {
		'name': 'Axe',
		'atkpow': 6,
		'crit chance': 0,
		},
	Weapon.GLOVES: {
		'name': 'Gloves',
		'atkpow': 3,
		'crit chance': .15,
		},
}

const cave_mon_data : Dictionary[CaveMonsters, Dictionary] = {
	CaveMonsters.STALAG: {
		'name': 'Stalag',
		'speed': 20,
		'maxhealth': 20,
		'health': 20,
		'strength': 3,
		'magic': 3,
		'defense': 5,
		'actions': [MonsterActions.CLAW, MonsterActions.HEAL],
		'quarter resist': [ElementalDamage.NONE],
		'half resist': [ElementalDamage.NONE],
		'weakness': [ElementalDamage.FIRE],
		'critical weakness': [ElementalDamage.NONE],
		'sprite': "res://Battle/Enemy Sprites/Stalag.png",
		'drop table': 'lol',
		'gold drop': 40
	},
	CaveMonsters.BEHOLDER: {
		'name': 'Beholder',
		'speed': 20,
		'maxhealth': 20,
		'health': 20,
		'strength': 5,
		'magic': 3,
		'defense': 0,
		'actions': [MonsterActions.CLAW, MonsterActions.HEAL],
		'quarter resist': [ElementalDamage.NONE],
		'half resist': [ElementalDamage.NONE],
		'weakness': [ElementalDamage.THUNDER],
		'critical weakness': [ElementalDamage.NONE],
		'sprite': "res://Battle/Enemy Sprites/beholder.png",
		'drop table': 'lol',
		'gold drop': 40,
		},
}

const plains_mon_data : Dictionary[PlainsMonsters, Dictionary] = {
	PlainsMonsters.JAGUAR: {
		'name': 'Jaguar',
		'speed': 20,
		'maxhealth': 16,
		'health': 16,
		'strength': 10,
		'magic': 3,
		'defense': 0,
		'actions': [MonsterActions.CLAW, MonsterActions.HEAL],
		'quarter resist': [ElementalDamage.NONE],
		'half resist': [ElementalDamage.NONE],
		'weakness': [ElementalDamage.WATER],
		'critical weakness': [ElementalDamage.NONE],
		'sprite': "res://Battle/Enemy Sprites/Jaguar.png",
		'drop table': 'lol',
		'gold drop': 40,
		
	},
	PlainsMonsters.OGRE: {
		'name': 'Ogre',
		'speed': 20,
		'maxhealth': 32,
		'health': 32,
		'strength': 10,
		'magic': 3,
		'defense': 2,
		'actions': [MonsterActions.CLAW, MonsterActions.HEAL],
		'quarter resist': [ElementalDamage.NONE],
		'half resist': [ElementalDamage.NONE],
		'weakness': [ElementalDamage.ICE],
		'critical weakness': [ElementalDamage.NONE],
		'sprite': "res://Battle/Enemy Sprites/ogre.png",
		'drop table': 'lol',
		'gold drop': 40,
		},
	PlainsMonsters.CHOCO: {
		'name': 'Choco',
		'speed': 20,
		'maxhealth': 24,
		'health': 24,
		'strength': 5,
		'magic': 3,
		'defense': 1,
		'actions': [MonsterActions.CLAW, MonsterActions.HEAL],
		'quarter resist': [ElementalDamage.WATER],
		'half resist': [ElementalDamage.NONE],
		'weakness': [ElementalDamage.ICE],
		'critical weakness': [ElementalDamage.NONE],
		'sprite': "res://Battle/Enemy Sprites/Choco.png",
		'drop table': 'lol',
		'gold drop': 40,
		},
}

const monster_action_data : Dictionary[MonsterActions, Dictionary] = {
	MonsterActions.CLAW: {
		'name': 'Claw',
		'atkpow': 4,
		'magepow': 0,
		'target': 1,
		},
	MonsterActions.HEAL: {
		'name': 'Heal',
		'atkpow': 0,
		'magepow': 4,
		'target': 0,
	},
}

const character_magic_data: Dictionary[CharacterSpells, Dictionary] = {
	CharacterSpells.FIRE : {
		'name': 'Fire',
		'magepow': 4,
		'element': ElementalDamage.FIRE,
		'cost': 10,
		'icon': "res://Battle/UI/Spell Buttons/fire.png",
		},
	CharacterSpells.WATER : {
		'name': 'Water',
		'magepow': 4,
		'element': ElementalDamage.WATER,
		'cost': 10,	
		'icon': "res://Battle/UI/Spell Buttons/water.png",
	},
	CharacterSpells.ICE : {
		'name': 'Ice',
		'magepow': 4,
		'element': ElementalDamage.ICE,
		'cost': 10,	
		'icon': "res://Battle/UI/Spell Buttons/ice.png",
	},
	CharacterSpells.THUNDER : {
		'name': 'Thunder',
		'magepow': 4,
		'element': ElementalDamage.THUNDER,
		'cost': 10,
		'icon': "res://Battle/UI/Spell Buttons/thunder.png",
	},
}
