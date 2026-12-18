# Easter eggs (memórias) e desfecho

O jogo tem **6 memórias** (uma por fase, liberadas ao entregar o *pedido especial* da fase) e um **desfecho
("Sempre")** liberado ao vencer a Fase 6. Todas giram em torno do **Professor Snape**.

| Fase | Memória | Cena principal | Poção do pedido |
|---|---|---|---|
| 1 | Um jardim, há muito tempo | Severus menino e a menina ruiva; a flor que desabrocha | Poção do Amor |
| 2 | Margens do Livro | O garoto reescrevendo o livro de Poções (visto de cima) | Poção do Amor |
| 3 | A Corça de Prata | Snape conjura a corça na floresta | Poção da Calma |
| 4 | **A Espada sob o Gelo** | Observa de longe a corça guiar até a espada no lago | Tônico Gelado |
| 5 | **O Frasco de Memórias** | Recolhe os fios prateados e enche o frasco / penseira | Poção da Verdade |
| 6 | **Uma Pena de Fênix** | Torre, fênix e a pena dourada da sorte | Elixir da Sorte |
| Final | **Sempre** | A loja fecha, as 6 lembranças, a corça, o amanhecer, "ABERTO", "FIM" | (vencer a Fase 6) |

## Como funciona
* `scenes/memory/memory_scene.gd` – cinemática: cartão de título, barras de cinema, câmera (zoom/pan), transições
  (fade/flash/corte), digitação com som, trilha própria, cartão de desbloqueio e cartão "FIM".
* `scenes/memory/memory_art.gd` + `memory_art_b.gd` – arte em **pixel art** desenhada por código em 480x215 e
  ampliada 4x (nearest). Cada cena é função do tempo; nenhuma imagem externa é necessária.
* `scenes/memory/memory_post.gdshader` – brilho, tom de cor, vinheta e granulação de filme.
* `resources/memories/*.tres` – o roteiro de cada memória (`MemoryData`). Para editar texto, tempos, câmera ou
  sons, mexa aqui (ou em `tools/make_memories.py` e rode `python3 tools/make_memories.py`).
* Áudio: `tools/make_memory_audio.py` gera `Assets/sfx/mem_*.wav` e `Assets/music/memoria_*.ogg`.

### Chaves de cada quadro (todas opcionais)
`art` (shop/garden/book/doe/frost/vial/tower/montage) · `text` · `hold` · `trans` (fade/flash/cut) ·
`zoom` [de, até] · `pan` [Vector2, Vector2] · `t0` · `sfx` [[segundos, "nome", dB]] · `grade` (Color) · `image`
(caminho de um PNG 1920x860 próprio, se quiser trocar a arte de algum quadro).

## Progresso e controles
* `LevelProgress.MEMORY_IDS` (6) / `FINALE_ID`; `finale_unlocked` e `finale_seen` são salvos.
* Ao vencer a Fase 6 (>= 1 estrela) o botão do resultado vira **VER O FINAL** (só na primeira vez).
* A **Galeria de Memórias** mostra as 6 + "Sempre" (que fica bloqueado até vencer a Fase 6) e permite rever todas.
* Durante uma memória: **Espaço / clique / E** avançam; **Esc** pula (só em memórias já vistas).
