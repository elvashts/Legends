extends Node

#region Biome
enum Biome { PLAINS, CAVE }

const BIOME0 = Biome.PLAINS
#endregion

#region Element
enum Element { FIRE, WATER, ICE, THUNDER, BIO, EARTH, HOLY, DARKNESS, NONE }
#endregion

#region Enemy
const NUM_BATTLE_ENEMIES = 4
const ENEMY_SPACING = 256

enum Monster { STALAG, BEHOLDER, JAGUAR, OGRE, CHOCO }
enum MonsterAction { CLAW, HEAL, SHELL, LEAPING_STRIKE, STAB }

const MONSTER_BY_BIOME = {
	Biome.PLAINS: [Monster.STALAG, Monster.BEHOLDER],
	Biome.CAVE: [Monster.JAGUAR, Monster.OGRE, Monster.CHOCO]
}

const MONSTER_DATA = {
	Monster.JAGUAR: {
		'name': 'Jaguar',
		'speed': 20,
		'maxhealth': 16,
		'health': 16,
		'strength': 10,
		'magic': 3,
		'defense': 0,
		'actions': [MonsterAction.CLAW, MonsterAction.HEAL],
		'quarter resist': [Element.NONE],
		'half resist': [Element.NONE],
		'weakness': [Element.WATER],
		'critical weakness': [Element.NONE],
		'sprite': 'res://Battle/Enemy Sprites/Jaguar.png',
		'drop_table': 'lol',
		'gold_drop': 40,
	},
	Monster.OGRE: {
		'name': 'Ogre',
		'speed': 20,
		'maxhealth': 32,
		'health': 32,
		'strength': 10,
		'magic': 3,
		'defense': 2,
		'actions': [MonsterAction.CLAW, MonsterAction.HEAL],
		'quarter resist': [Element.NONE],
		'half resist': [Element.NONE],
		'weakness': [Element.ICE],
		'critical weakness': [Element.NONE],
		'sprite': "res://Battle/Enemy Sprites/ogre.png",
		'drop_table': 'lol',
		'gold_drop': 40,
	},
	Monster.CHOCO: {
		'name': 'Choco',
		'speed': 20,
		'maxhealth': 24,
		'health': 24,
		'strength': 5,
		'magic': 3,
		'defense': 1,
		'actions': [MonsterAction.CLAW, MonsterAction.HEAL],
		'quarter resist': [Element.WATER],
		'half resist': [Element.NONE],
		'weakness': [Element.ICE],
		'critical weakness': [Element.NONE],
		'sprite': "res://Battle/Enemy Sprites/Choco.png",
		'drop_table': 'lol',
		'gold_drop': 40,
	},
	Monster.STALAG: {
		'name': 'Stalag',
		'speed': 20,
		'maxhealth': 20,
		'health': 20,
		'strength': 3,
		'magic': 3,
		'defense': 5,
		'actions': [MonsterAction.CLAW, MonsterAction.HEAL],
		'quarter resist': [Element.NONE],
		'half resist': [Element.NONE],
		'weakness': [Element.FIRE],
		'critical weakness': [Element.NONE],
		'sprite': "res://Battle/Enemy Sprites/Stalag.png",
		'drop_table': 'lol',
		'gold_drop': 40
	},
	Monster.BEHOLDER: {
		'name': 'Beholder',
		'speed': 20,
		'maxhealth': 20,
		'health': 20,
		'strength': 5,
		'magic': 3,
		'defense': 0,
		'actions': [MonsterAction.CLAW, MonsterAction.HEAL],
		'quarter resist': [Element.NONE],
		'half resist': [Element.NONE],
		'weakness': [Element.THUNDER],
		'critical weakness': [Element.NONE],
		'sprite': "res://Battle/Enemy Sprites/beholder.png",
		'drop_table': 'lol',
		'gold_drop': 40,
	}
}
#endregion

#region PlayerSpell, Weapon
enum PlayerSpell { FIRE, WATER, ICE, THUNDER, BIO, NONE }

enum Weapon { SWORD, AXE, GLOVES }

const WEAPON_DATA = {
	Weapon.SWORD: {
		'key': Weapon.SWORD,
		'name': 'Sword',
		'atkpow': 4,
		'crit chance': .05
	},
	Weapon.AXE: {
		'key': Weapon.AXE,
		'name': 'Axe',
		'atkpow': 6,
		'crit chance': 0
	},
	Weapon.GLOVES: {
		'key': Weapon.GLOVES,
		'name': 'Gloves',
		'atkpow': 3,
		'crit chance': .15
	}
}
#endregion

#region Player
enum Player { CLOUD, TIFA, BARRETT }

const PLAYER0 = [Player.CLOUD, Player.TIFA]

const PLAYER_DATA = {
	Player.CLOUD : {
		'name': 'Cloud',
		'speed': 18,
		'maxhealth': 100,
		'health': 100,
		'maxmana': 40,
		'mana': 40,
		'strength': 5,
		'magic': 4,
		'defense': 5,
		'equipment': {
			'main hand': WEAPON_DATA[Weapon.SWORD],
			'off hand': null
		},
		'known spells': [PlayerSpell.THUNDER, PlayerSpell.WATER, PlayerSpell.ICE],
		'sprite': 'res://Battle/Player Sprites/cloud.png'
	},
	Player.TIFA : {
		'name': 'Tifa',
		'speed': 22,
		'maxhealth': 60,
		'health': 60,
		'maxmana': 60,
		'mana': 60,
		'strength': 3,
		'magic': 5,
		'defense': 4,
		'equipment': {
			'main hand': WEAPON_DATA[Weapon.GLOVES],
			'off hand': null
		},
		'known spells': [PlayerSpell.FIRE, PlayerSpell.WATER, PlayerSpell.ICE],
		'sprite': 'res://Battle/Player Sprites/tifa.png',
	}
}
#endregion

'''
var pre_battle_position : Vector2 = Vector2.ZERO
var party_gold: int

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
'''
