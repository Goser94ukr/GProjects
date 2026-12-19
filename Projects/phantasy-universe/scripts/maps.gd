class_name Maps
## Усі локації гри. Кожен символ — одна клітинка.
##
## Надворі: T дерево, ~ вода, . трава, , висока трава*, _ дорога, H цілюще джерело
## Пустеля: a пісок, d дюни*, S скеля, y кактус, q камінь, i обеліск
## Печера:  : підлога, x каміння*, R скеля, v кристали
## Замок:   f підлога, r килим, W стіна, p колона, k трон, l світильник
## Будинок: o підлога, B стіна, b ліжко, t стіл, s шафа, l світильник
## Будівлі (літера в лівому верхньому куті, решта місця — #):
##          h будинок 3×3, C замок 7×5, E вхід у печеру 5×3, G стародавня брама 3×2
## Переходи: D двері будівлі, e поріг, u вихід із печери
## * тут трапляються вороги

const START_MAP := "village"
const START_CELL := Vector2i(9, 12)

const HOUSE_ROWS: Array[String] = [
	"BBBBBBBBBBB",
	"BBBBBBBBBBB",
	"BbooooossoB",
	"BoooooooooB",
	"BooooootooB",
	"BoooooooooB",
	"BlooooooooB",
	"BBBBBeBBBBB",
]

## exits: клітинка -> [локація, клітинка появи]
const ALL := {
	"village": {
		"name": "Селище біля замку",
		"music": "village",
		"ground": ".",
		"backdrop": "battle_field",
		"enemies": ["chick", "mole"],
		"exits": {
			Vector2i(9, 5): ["castle", Vector2i(9, 13)],
			Vector2i(3, 9): ["house_west", Vector2i(5, 6)],
			Vector2i(16, 9): ["house_east", Vector2i(5, 6)],
			Vector2i(3, 15): ["house_south", Vector2i(5, 6)],
			Vector2i(26, 19): ["desert", Vector2i(13, 1)],
		},
		"rows": [
			"TTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTT",
			"TT....C######...TT...,,,,,,,..TT",
			"T.....#######....T..,,,,,,,,,..T",
			"T.....#######.......,,,,,,,,,..T",
			"T.....#######......,,,,TT,,,,..T",
			"T.....###D###......,,,TTT,,,...T",
			"T.......___..........,,,,,,....T",
			"T.h##...._.....h##....,,,.....TT",
			"T.###...._.....###............TT",
			"T.#D#...._.....#D#......~~~~..TT",
			"T.._...._____..._.....~~~~~~~..T",
			"T.._______H______.....~~~~~~~~.T",
			"T.......______.........~~~~~~..T",
			"T.h##.......__..........~~~....T",
			"T.###........______............T",
			"T.#D#...T.........____,,,,.....T",
			"TT.....TTT......,,,,_______,,..T",
			"TTT..TTTTTT....,,,,,,,,,,,_,,..T",
			"TTTTTTTTTTTTT...,,,,,,TT,,_..TTT",
			"TTTTTTTTTTTTTTTTTTTTTTTTTT_TTTTT",
		],
	},
	"castle": {
		"name": "Тронна зала",
		"music": "castle",
		"ground": "f",
		"exits": {Vector2i(9, 14): ["village", Vector2i(9, 6)]},
		"rows": [
			"WWWWWWWWWWWWWWWWWWW",
			"WWWWWWWWWWWWWWWWWWW",
			"WlfffffffkffffffflW",
			"WffffffrrrrrffffffW",
			"WffffffrrrrrffffffW",
			"WffpfffffrfffffpffW",
			"WffffffffrffffffffW",
			"WffffffffrffffffffW",
			"WffpfffffrfffffpffW",
			"WffffffffrffffffffW",
			"WffffffffrffffffffW",
			"WffpfffffrfffffpffW",
			"WffffffffrffffffffW",
			"WlfffffffrffffffflW",
			"WWWWWWWWWeWWWWWWWWW",
		],
	},
	"house_west": {
		"name": "Будинок",
		"music": "village",
		"ground": "o",
		"exits": {Vector2i(5, 7): ["village", Vector2i(3, 10)]},
		"rows": HOUSE_ROWS,
	},
	"house_east": {
		"name": "Будинок",
		"music": "village",
		"ground": "o",
		"exits": {Vector2i(5, 7): ["village", Vector2i(16, 10)]},
		"rows": HOUSE_ROWS,
	},
	"house_south": {
		"name": "Будинок",
		"music": "village",
		"ground": "o",
		"exits": {Vector2i(5, 7): ["village", Vector2i(3, 16)]},
		"rows": HOUSE_ROWS,
	},
	"desert": {
		"name": "Пустеля обелісків",
		"music": "desert",
		"ground": "a",
		"backdrop": "battle_desert",
		"enemies": ["mole", "stag"],
		"exits": {
			Vector2i(13, 0): ["village", Vector2i(26, 18)],
			Vector2i(6, 15): ["cave", Vector2i(12, 16)],
		},
		"rows": [
			"SSSSSSSSSSSSSaSSSSSSSSSSSSSS",
			"SSSSSSaaaaaaaaaaaaaaSSSSSSSS",
			"SSSaaaaaaaaaaaaaaaaaaayaaaSS",
			"SSaayaaaaaaaaaaaaddddddaaaaS",
			"SSaaaaaaaaaaaaaddddddddddaaS",
			"SaaadddddaaaaaaaddddddddaaaS",
			"SaadddddddaaaaaaaddddddaaaaS",
			"SadddddddddaaaqaaaaaaaaaaaaS",
			"SaadddddddaaaaaaaaaaaaayaaSS",
			"SaaaddddaaaaaaiaaiaaaaaaaaSS",
			"SSaaaaaaaaaaaaaaaaaaaaaaaaaS",
			"SSayaaaaaaaaaaiaaiaaaadddaaS",
			"SSaaaaaaaqaaaaaaaaaadddddddS",
			"SaaaE####aaaaaaaaaaddddddddS",
			"Saaa#####aaaaaaaaadddddddddS",
			"Saaa##D##aaaaaaaaaadddddddaS",
			"SSaaaaaaaaaaaaaayaaaadddaaSS",
			"SSSSSSSSSSSSSSSSSSSSSSSSSSSS",
		],
	},
	"cave": {
		"name": "Кришталева печера",
		"music": "cave",
		"ground": ":",
		"backdrop": "battle_cave",
		"enemies": ["mole", "stag", "toad"],
		"exits": {Vector2i(12, 17): ["desert", Vector2i(6, 16)]},
		"rows": [
			"RRRRRRRRRRRRRRRRRRRRRRRRRR",
			"RRRRRRRRRRRRRG##RRRRRRRRRR",
			"RRRRRRRRRRRRR###RRRRRRRRRR",
			"RRRRRRRRRRv:::::::vRRRRRRR",
			"RRRRRRRRRR:::::::::RRRRRRR",
			"RRRRRRRRRRRRR:::RRRRRRRRRR",
			"RRRxxxxRRRRRR:::RRRRxxxRRR",
			"RRxxxxxxxRRxxxxxxxRxxxxxRR",
			"RxxxvxxxxxxxxxxxxxxxxxvxRR",
			"RxxxxxxxxRRxxxxxxxRxxxxxRR",
			"RRxxxxxRRRRRRxxxRRRRxxxRRR",
			"RRRxxxRRRRRRRRRRRRRRRxxRRR",
			"RRRxxxRRRRRRRRRRRRRRxxxRRR",
			"RRxxxxxxxxRRRRRRxxxxxxRRRR",
			"RR:vxxxxxxx::::xxxxxxRRRRR",
			"RRR::xxxxR:::::RxxxxRRRRRR",
			"RRRRRRRRRRR:::RRRRRRRRRRRR",
			"RRRRRRRRRRRRuRRRRRRRRRRRRR",
		],
	},
}
