class_name LevelData
extends Resource

@export var level_number: int = 1
@export var duration: float = 90.0
@export var customer_patience: float = 25.0
@export var one_star_orders: int = 2
@export var two_star_orders: int = 3
@export var three_star_orders: int = 4
@export var orders: Array[Dictionary] = []
@export var recipes: Array[RecipeData] = []
@export var next_level_path: String = ""
## Quantos clientes podem estar esperando ao mesmo tempo (1 a 3).
@export var max_customers: int = 1
## Segundos entre a chegada de um cliente e o próximo.
@export var spawn_interval: float = 10.0
## Fogão e caldeirão queimam a comida se você esquecer.
@export var burn_enabled: bool = false
## Nomes dos nós de bancada que existem na fase (vazio = todas).
@export var stations: Array[String] = []
## Dica mostrada na contagem inicial.
@export var tip: String = ""
