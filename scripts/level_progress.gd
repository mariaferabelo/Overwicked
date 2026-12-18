extends Node
## Autoload: guarda a fase pedida e o progresso do jogador (fases liberadas e estrelas).

const SAVE_PATH := "user://progress.cfg"
const LEVEL_COUNT := 6
const MEMORY_IDS := ["memoria_lily", "memoria_livro", "memoria_corca", "memoria_gelo", "memoria_verdade", "memoria_fenix"]
const FINALE_ID := "memoria_final"

var pending_level_path := ""
var last_level_played := 0          # 0 = ainda não jogou nenhuma fase
var unlocked_levels := 1
var best_stars := {}                # número da fase -> melhor nota (0..3)
var discovered_memories: Array[String] = []
var finale_unlocked := false         # liberado ao vencer a Fase 6
var finale_seen := false             # já assistiu ao desfecho
var debug_unlock_all := false       # F1 no mapa alterna isso
var galleons := 0                   # carteira: galeões guardados entre as fases
var upgrades := {}                  # id da melhoria -> nível comprado na loja
var spawn_at_shop := false          # o mapa nasce o Snape na loja ao voltar de lá (não é salvo)

signal galleons_changed(total: int)


func _ready() -> void:
	_load()


func set_next_level(path: String) -> void:
	pending_level_path = path


func consume_level_path() -> String:
	var path := pending_level_path
	pending_level_path = ""
	return path


func is_unlocked(level_number: int) -> bool:
	return debug_unlock_all or level_number <= unlocked_levels


func get_stars(level_number: int) -> int:
	return int(best_stars.get(level_number, 0))


## Libera o desfecho (chamado ao vencer a última fase). Retorna true se foi a primeira vez.
func unlock_finale() -> bool:
	if finale_unlocked:
		return false
	finale_unlocked = true
	_save()
	return true


func mark_finale_seen() -> void:
	if not finale_seen:
		finale_seen = true
		_save()


func has_memory(id: String) -> bool:
	return discovered_memories.has(id)


## Marca a memória como descoberta. Retorna true se era nova.
func discover_memory(id: String) -> bool:
	if discovered_memories.has(id):
		return false
	discovered_memories.append(id)
	_save()
	return true


func register_result(level_number: int, stars: int) -> void:
	last_level_played = level_number
	if stars > get_stars(level_number):
		best_stars[level_number] = stars
	if stars >= 1:
		unlocked_levels = maxi(unlocked_levels, mini(level_number + 1, LEVEL_COUNT))
	_save()


## Guarda na carteira os galeões ganhos numa fase.
func add_galleons(amount: int) -> void:
	if amount <= 0:
		return
	galleons += amount
	_save()
	galleons_changed.emit(galleons)


## Gasta galeões. Retorna false (sem gastar nada) se não houver saldo.
func spend_galleons(amount: int) -> bool:
	if amount < 0 or amount > galleons:
		return false
	galleons -= amount
	_save()
	galleons_changed.emit(galleons)
	return true


func get_upgrade_level(id: String) -> int:
	return int(upgrades.get(id, 0))


func set_upgrade_level(id: String, level: int) -> void:
	upgrades[id] = level
	_save()


func reset_progress() -> void:
	unlocked_levels = 1
	last_level_played = 0
	best_stars.clear()
	discovered_memories.clear()
	finale_unlocked = false
	finale_seen = false
	galleons = 0
	upgrades.clear()
	_save()
	galleons_changed.emit(galleons)


func _save() -> void:
	var cfg := ConfigFile.new()
	cfg.set_value("progress", "unlocked_levels", unlocked_levels)
	cfg.set_value("progress", "last_level_played", last_level_played)
	cfg.set_value("progress", "memories", discovered_memories)
	cfg.set_value("progress", "finale_unlocked", finale_unlocked)
	cfg.set_value("progress", "finale_seen", finale_seen)
	cfg.set_value("progress", "galleons", galleons)
	for key in upgrades:
		cfg.set_value("upgrades", str(key), upgrades[key])
	for key in best_stars:
		cfg.set_value("stars", str(key), best_stars[key])
	cfg.save(SAVE_PATH)


func _load() -> void:
	var cfg := ConfigFile.new()
	if cfg.load(SAVE_PATH) != OK:
		return
	unlocked_levels = int(cfg.get_value("progress", "unlocked_levels", 1))
	last_level_played = int(cfg.get_value("progress", "last_level_played", 0))
	galleons = int(cfg.get_value("progress", "galleons", 0))
	for m in cfg.get_value("progress", "memories", []):
		discovered_memories.append(str(m))
	finale_unlocked = bool(cfg.get_value("progress", "finale_unlocked", false))
	finale_seen = bool(cfg.get_value("progress", "finale_seen", false))
	if cfg.has_section("upgrades"):
		for key in cfg.get_section_keys("upgrades"):
			upgrades[str(key)] = int(cfg.get_value("upgrades", key, 0))
	if cfg.has_section("stars"):
		for key in cfg.get_section_keys("stars"):
			best_stars[int(key)] = int(cfg.get_value("stars", key, 0))
