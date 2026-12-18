class_name ItemDB
extends RefCounted
## Banco de itens: ícones, cores e o que cada tipo de bancada processa.

const ICON_DIR := "res://Assets/items/"

const ICONS := {
	"Pétalas": "petalas", "Pétalas picadas": "petalas_picadas",
	"Folhas": "folhas", "Folhas cozidas": "folhas_cozidas",
	"Semente de Ditamno": "semente", "Ditamno cultivado": "ditamno",
	"Cogumelo": "cogumelo", "Cogumelo fatiado": "cogumelo_fatiado",
	"Cristal de Gelo": "cristal", "Pó de Gelo": "po_gelo",
	"Pena de Fênix": "pena", "Pena ardente": "pena_ardente",
	"Resíduo": "residuo",
	"Poção do Amor": "pocao_amor", "Wiggenweld": "pocao_wiggenweld",
	"Poção da Calma": "pocao_calma", "Tônico Gelado": "pocao_gelado",
	"Poção da Verdade": "pocao_verdade", "Elixir Ígneo": "pocao_igneo",
	"Elixir da Sorte": "pocao_sorte",
}

const COLORS := {
	"Pétalas": Color("ff7eb6"), "Pétalas picadas": Color("ff7eb6"),
	"Folhas": Color("4ed16a"), "Folhas cozidas": Color("2f8f55"),
	"Semente de Ditamno": Color("a8743a"), "Ditamno cultivado": Color("b8ff6b"),
	"Cogumelo": Color("e04a4a"), "Cogumelo fatiado": Color("f3b0a0"),
	"Cristal de Gelo": Color("7fe3ff"), "Pó de Gelo": Color("bfeaff"),
	"Pena de Fênix": Color("ff8a3d"), "Pena ardente": Color("ffd54a"),
	"Resíduo": Color("3a3340"),
	"Poção do Amor": Color("ff5fa8"), "Wiggenweld": Color("3fe06a"),
	"Poção da Calma": Color("5a8dff"), "Tônico Gelado": Color("5fe6ff"),
	"Poção da Verdade": Color("a45cff"), "Elixir Ígneo": Color("ff6a2a"),
	"Elixir da Sorte": Color("ffd23d"),
}

## tipo de bancada -> { item de entrada: [item de saída, segundos] }
const PROCESSES := {
	"chop": {"Pétalas": ["Pétalas picadas", 3.0], "Cogumelo": ["Cogumelo fatiado", 3.0]},
	"cook": {"Folhas": ["Folhas cozidas", 4.0], "Pena de Fênix": ["Pena ardente", 4.0]},
	"grind": {"Cristal de Gelo": ["Pó de Gelo", 3.0]},
	"grow": {"Semente de Ditamno": ["Ditamno cultivado", 5.0]},
}

## Definido pelo GameManager a cada fase: bancadas que queimam se esquecidas.
static var burn_enabled := false
static var _cache: Dictionary = {}


static func icon(item: String) -> Texture2D:
	if item == "":
		return null
	if _cache.has(item):
		return _cache[item]
	var tex: Texture2D = null
	var slug: String = ICONS.get(item, "")
	if slug != "":
		tex = load(ICON_DIR + slug + ".png") as Texture2D
	_cache[item] = tex
	return tex


static func color_of(item: String) -> Color:
	return COLORS.get(item, Color.WHITE)


static func can_process(kind: String, item: String) -> bool:
	var table: Dictionary = PROCESSES.get(kind, {})
	return table.has(item)


static func result_of(kind: String, item: String) -> String:
	var table: Dictionary = PROCESSES.get(kind, {})
	var entry: Array = table.get(item, [])
	return str(entry[0]) if entry.size() > 0 else ""


static func time_of(kind: String, item: String) -> float:
	var table: Dictionary = PROCESSES.get(kind, {})
	var entry: Array = table.get(item, [])
	return float(entry[1]) if entry.size() > 1 else 3.0


static func inputs_of(kind: String) -> Array:
	var table: Dictionary = PROCESSES.get(kind, {})
	return table.keys()
