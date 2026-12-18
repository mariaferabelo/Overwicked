class_name MemoryData
extends Resource
## Uma "memória" (easter egg): sequência de quadros com texto, mostrada ao entregar um pedido especial.
##
## Cada quadro é um Dictionary:
##   "text":  frase mostrada na parte de baixo (efeito de digitação)
##   "hold":  segundos de espera depois do texto (opcional, padrão 3.2)
##   "image": caminho de uma imagem, ex. "res://Assets/memories/lily_01.png" (opcional)
##            -> se existir, substitui a arte desenhada por código (use 1920x860)
##   "art":   arte procedural usada quando não há imagem: "shop", "garden", "book" ou "doe"
##   + parâmetros da arte (tint, boy, lily, open, full, inscription, mode)

@export var id: String = ""
@export var title: String = ""
@export var hint: String = ""
@export var frames: Array[Dictionary] = []
## Trilha da memória (arquivo em res://Assets/music/<music>.ogg).
@export var music: String = "memoria_pad"
## true = é o desfecho do jogo (cartão final "FIM" em vez do cartão de desbloqueio).
@export var finale: bool = false

## Chaves extras de cada quadro (todas opcionais):
##   "same": true      continua a cena anterior sem transição (mantém o tempo)
##   "t0":   float     tempo inicial da animação do quadro
##   "trans": "fade" | "flash" | "cut"
##   "zoom": [de, até] e "pan": [Vector2 de, Vector2 até] (-1..1)  -> movimento de câmera
##   "sfx":  [[segundos, "nome", volume_db], ...]  efeitos sonoros sincronizados
##   "grade": Color    tom de cor aplicado à cena
