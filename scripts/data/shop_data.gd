class_name ShopData
extends RefCounted
## Catálogo da loja (Empório da Coruja Dourada) e os multiplicadores que o gameplay consulta.
## Os níveis comprados ficam guardados em LevelProgress.upgrades.

const TAB_CHARACTER := "char"
const TAB_SKILL := "skill"

# icon = nome de um ícone desenhado em ShopIcon. costs = preço de cada nível (tamanho == max).
const ITEMS := [
	{
		"id": "boots", "tab": "char", "icon": "boots", "name": "Botas de Sete Léguas",
		"desc": "Mais velocidade ao correr pelo laboratório.",
		"costs": [60, 110, 170, 250, 360],
		"say": "Botas de Sete Léguas! Cada par rende passos mais leves. Perfeitas para quem vive correndo atrás de clientes.",
	},
	{
		"id": "dash", "tab": "char", "icon": "cape", "name": "Capa Veloz",
		"desc": "O impulso (Shift) recarrega mais rápido.",
		"costs": [70, 130, 210, 320],
		"say": "Esta capa foi tecida com vento de inverno. O impulso volta bem mais depressa!",
	},
	{
		"id": "gloves", "tab": "char", "icon": "glove", "name": "Luvas de Dragão",
		"desc": "Panelas e fogão demoram mais para queimar.",
		"costs": [80, 150, 240],
		"say": "Couro de dragão, querido. Pode esquecer a panela no fogo por mais tempo... mas não abuse.",
	},
	{
		"id": "hourglass", "tab": "char", "icon": "hourglass", "name": "Ampulheta Encantada",
		"desc": "Segundos extras em todas as fases.",
		"costs": [90, 160, 260, 400],
		"say": "Uma ampulheta que não termina tão cedo. Alguns segundinhos a mais fazem toda a diferença!",
	},
	{
		"id": "trail", "tab": "char", "icon": "sparkle", "name": "Rastro Dourado",
		"desc": "Seu impulso deixa um rastro de ouro. Só estilo!",
		"costs": [150],
		"say": "Puro luxo! Quando você der o impulso, vai deixar um rastro de ouro. Estilo nunca é demais.",
	},
	{
		"id": "spoon", "tab": "skill", "icon": "spoon", "name": "Colher de Prata",
		"desc": "O caldeirão prepara as poções mais rápido.",
		"costs": [70, 120, 190, 280, 400],
		"say": "Prata pura para mexer o caldeirão. Poção pronta em menos tempo, e sem grumos!",
	},
	{
		"id": "knife", "tab": "skill", "icon": "knife", "name": "Facas Afiadas",
		"desc": "Tábua, fogão e canteiro trabalham mais rápido.",
		"costs": [70, 120, 190, 280, 400],
		"say": "Afiadas como língua de dragão! Cortar, cozer e crescer, tudo mais depressa.",
	},
	{
		"id": "pestle", "tab": "skill", "icon": "pestle", "name": "Pilão Encantado",
		"desc": "Menos socos para moer os ingredientes.",
		"costs": [80, 160, 260],
		"say": "Este pilão bate sozinho, quase. Menos socos para moer, e os braços agradecem.",
	},
	{
		"id": "purse", "tab": "skill", "icon": "purse", "name": "Bolsa de Veludo",
		"desc": "Mais galeões por cada poção entregue.",
		"costs": [100, 180, 290, 430, 600],
		"say": "A bolsa preferida dos mercadores! Cada poção entregue rende mais galeões. Negócio é negócio.",
	},
	{
		"id": "tea", "tab": "skill", "icon": "tea", "name": "Chá Calmante",
		"desc": "Os clientes esperam mais antes de perder a paciência.",
		"costs": [60, 110, 180, 270],
		"say": "Uma xícara de chá e até o freguês mais apressado espera mais um pouquinho.",
	},
	{
		"id": "feather", "tab": "skill", "icon": "feather", "name": "Pena de Ouro",
		"desc": "O combo dura mais tempo entre as entregas.",
		"costs": [80, 150, 250],
		"say": "Pena de fênix dourada! Mantém o combo aceso por mais tempo entre uma entrega e outra.",
	},
]


static func all() -> Array:
	return ITEMS


static func items_for_tab(tab: String) -> Array:
	var out: Array = []
	for it in ITEMS:
		var d: Dictionary = it
		if str(d["tab"]) == tab:
			out.append(d)
	return out


static func get_def(id: String) -> Dictionary:
	for it in ITEMS:
		var d: Dictionary = it
		if str(d["id"]) == id:
			return d
	return {}


static func max_level(id: String) -> int:
	var d := get_def(id)
	if d.is_empty():
		return 0
	var costs: Array = d["costs"]
	return costs.size()


static func level(id: String) -> int:
	return LevelProgress.get_upgrade_level(id)


static func is_maxed(id: String) -> bool:
	return level(id) >= max_level(id)


## Preço do próximo nível, ou -1 se já estiver no máximo.
static func next_cost(id: String) -> int:
	var d := get_def(id)
	if d.is_empty():
		return -1
	var lv := level(id)
	var costs: Array = d["costs"]
	if lv >= costs.size():
		return -1
	return int(costs[lv])


## Tenta comprar o próximo nível. Retorna "ok", "max" ou "poor".
static func buy(id: String) -> String:
	if is_maxed(id):
		return "max"
	var cost := next_cost(id)
	if cost < 0 or not LevelProgress.spend_galleons(cost):
		return "poor"
	LevelProgress.set_upgrade_level(id, level(id) + 1)
	return "ok"


## Texto do efeito para um nível específico (0 = sem a melhoria).
static func effect_text(id: String, lv: int) -> String:
	match id:
		"boots":
			return "Velocidade +%d%%" % (lv * 7)
		"dash":
			return "Recarga do impulso -%d%%" % (lv * 12)
		"gloves":
			return "Tempo até queimar +%d%%" % (lv * 25)
		"hourglass":
			return "Tempo da fase +%ds" % (lv * 6)
		"trail":
			return "Rastro dourado ativo" if lv > 0 else "Rastro padrão"
		"spoon":
			return "Preparo no caldeirão -%d%%" % (lv * 10)
		"knife":
			return "Tempo das bancadas -%d%%" % (lv * 10)
		"pestle":
			return "Socos no pilão -%d" % lv
		"purse":
			return "Galeões por poção +%d%%" % (lv * 10)
		"tea":
			return "Paciência dos clientes +%d%%" % (lv * 8)
		"feather":
			return "Duração do combo +%ds" % (lv * 2)
	return ""


# ---------------------------------------------------------------- multiplicadores de gameplay

static func speed_mult() -> float:
	return 1.0 + 0.07 * float(level("boots"))


static func dash_cooldown_mult() -> float:
	return maxf(1.0 - 0.12 * float(level("dash")), 0.3)


static func burn_time_mult() -> float:
	return 1.0 + 0.25 * float(level("gloves"))


static func extra_time() -> float:
	return 6.0 * float(level("hourglass"))


static func has_gold_trail() -> bool:
	return level("trail") > 0


static func mix_time_mult() -> float:
	return maxf(1.0 - 0.10 * float(level("spoon")), 0.3)


static func process_time_mult() -> float:
	return maxf(1.0 - 0.10 * float(level("knife")), 0.3)


static func grind_presses_less() -> int:
	return level("pestle")


static func reward_mult() -> float:
	return 1.0 + 0.10 * float(level("purse"))


static func patience_mult() -> float:
	return 1.0 + 0.08 * float(level("tea"))


static func combo_window_bonus() -> float:
	return 2.0 * float(level("feather"))
