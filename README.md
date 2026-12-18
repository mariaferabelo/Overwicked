# 🧪 Overwicked — Memórias

> Um jogo cooperativo-frenético de preparar poções, no estilo *Overcooked*, ambientado numa loja de poções mágica — com memórias escondidas que contam a história do Professor Snape.

Projeto desenvolvido em **Godot 4** para a disciplina **Desenvolvimento de Jogos com Godot** (8º período).

<!-- Coloque aqui um print ou GIF do jogo, ex.: -->
<!-- ![Gameplay](docs/gameplay.gif) -->

---

## ✨ Sobre o jogo

Você comanda o balcão de uma loja de poções. Clientes chegam com um pedido no balão e uma barra de paciência: é preciso buscar ingredientes, processá-los nas bancadas certas, misturar no caldeirão e entregar a poção antes que eles desistam.

Além das fases, o jogo esconde **6 memórias** (uma por fase) desbloqueadas ao entregar o **pedido especial** de cada fase, e um **desfecho secreto — "Sempre"** — liberado ao vencer a última fase. As memórias são cinemáticas em pixel art desenhadas inteiramente por código.

### Destaques
- 🎮 **6 fases** com dificuldade crescente e novas mecânicas a cada uma
- 🧪 **7 receitas** de poções e **14 ingredientes** (crus e processados)
- 🔥 Bancadas que **queimam** o ingrediente se você se distrair
- ⚡ Sistema de **combo** (até ×3) por entregas seguidas
- ⭐ Até **3 estrelas** por fase, com progresso salvo
- 🗺️ **Mapa de fases** explorável
- 🦉 **Loja** (Empório da Coruja Dourada) com 11 melhorias compráveis com galeões
- 🎞️ **Galeria de Memórias** para rever as cinemáticas desbloqueadas
- 🎨 Interface animada com tema próprio (roxo/dourado), partículas e transições

---

## 🕹️ Controles

| Ação | Tecla |
|---|---|
| Andar | **WASD** / **Setas** |
| Interagir (pegar, soltar, usar bancada) | **E** |
| Impulso (dash) | **Shift** |
| Pausar | **Esc** |
| Liga/desliga música | **M** |

**No mapa de fases:** Setas/WASD andam · **E**/**Enter** entram na fase · **Esc** volta ao menu · **F1** libera todas as fases (modo de teste).

**Nas memórias:** **Espaço**/clique/**E** avançam · **Esc** pula (apenas memórias já vistas).

---

## 🧭 Como jogar

### Bancadas
| Bancada | Função |
|---|---|
| Caixas (pétalas, folhas, sementes, cogumelos, cristais, penas) | Fornecem ingredientes crus |
| Tábua | Pétalas → Pétalas picadas · Cogumelo → Cogumelo fatiado |
| Fogão | Folhas → Folhas cozidas · Pena de Fênix → Pena ardente |
| Pilão | Cristal de Gelo → Pó de Gelo (aperte **E** várias vezes) |
| Canteiro | Semente de Ditamno → Ditamno cultivado |
| Caldeirão | Mistura os ingredientes da receita (com as mãos vazias, devolve o último ingrediente) |
| Bancada de apoio | Guarda um item |
| Lixeira | Descarta itens errados ou resíduos queimados |

### Receitas
| Poção | Ingredientes | Galeões |
|---|---|---|
| Poção do Amor | Pétalas picadas + Folhas cozidas | 10 |
| Wiggenweld | Ditamno cultivado + Folhas cozidas | 14 |
| Poção da Calma | Pétalas picadas + Ditamno cultivado | 16 |
| Tônico Gelado | Pó de Gelo + Folhas cozidas | 18 |
| Poção da Verdade | Cogumelo fatiado + Pétalas picadas | 20 |
| Elixir Ígneo | Pena ardente + Ditamno cultivado | 24 |
| Elixir da Sorte | Pétalas picadas + Pena ardente + Pó de Gelo | 35 |

### Fases
1. **Aprendiz de Poções** — 1 cliente por vez, sem queima
2. **Clientes com Pressa** — 2 clientes
3. **Mestre das Poções** — queima ativada, Poção da Calma
4. **Cristais Gelados** — Pilão e Tônico Gelado
5. **Cogumelos Misteriosos** — 3 clientes, Poção da Verdade
6. **Fênix e Sorte** — todas as bancadas, Elixir da Sorte (3 ingredientes)

### Pontuação
Entregas seguidas em até 16 s aumentam o combo (×1 → ×1,25 → ×1,5 … até ×3). Perder um cliente zera o combo. As estrelas dependem do número de pedidos entregues.

---

## 🚀 Como rodar

### Pelo editor
1. Instale o [Godot 4](https://godotengine.org/download) (o projeto foi configurado na versão **4.7**, com renderizador *Forward+*).
2. Clone o repositório:
   ```bash
   git clone https://github.com/SEU-USUARIO/overwicked-memorias.git
   ```
3. Abra o Godot → **Importar** → selecione o arquivo `project.godot`.
4. Pressione **F5** para jogar.

### Exportar
O projeto já tem um preset **Windows Desktop** em `export_presets.cfg`. No editor: **Projeto → Exportar → Windows Desktop** (é preciso ter os *export templates* instalados).

### Progresso salvo
O progresso (fases liberadas, estrelas, galeões, melhorias e memórias) fica em `user://progress.cfg`. No Windows: `%APPDATA%\Godot\app_userdata\<nome do projeto>\`.

---

## 📁 Estrutura do projeto

```
├── Assets/            # Sprites, fontes, sons, músicas e tema da UI
│   ├── chars/         # Jogador, clientes, balão
│   ├── items/         # Ícones de ingredientes e poções
│   ├── stations/      # Bancadas, caixas, caldeirão
│   ├── shop/          # Arte da loja
│   ├── sfx/ music/    # Efeitos sonoros e trilhas
│   └── ui/            # Tema global (ow_theme.tres)
├── resources/
│   ├── levels/        # Fases (LevelData .tres)
│   └── memories/      # Roteiro das memórias (MemoryData .tres)
├── scenes/
│   ├── main.tscn      # Cena da fase
│   ├── menu.tscn      # Menu principal
│   ├── level_select/  # Mapa de fases
│   ├── memory/        # Cinemáticas + galeria + shader de pós-processamento
│   ├── shop/          # Loja de melhorias
│   ├── stations/      # Bancadas, cliente, caldeirão
│   └── ui/            # HUD e livro de receitas
├── scripts/
│   ├── game_manager.gd     # Fluxo da fase (contagem, cronômetro, resultado)
│   ├── level_progress.gd   # Autoload: progresso salvo
│   ├── data/               # LevelData, RecipeData, MemoryData, ShopData
│   ├── items/item_db.gd    # Banco de itens e processos das bancadas
│   ├── player/ stations/ interaction/ world/ audio/
│   └── ui/                 # Tema, efeitos, ícones desenhados em código
└── tools/             # Scripts Python que geram memórias e áudio
```

**Autoloads:** `LevelProgress` (progresso), `UIManager` (transições de cena e efeitos de botão), `Sfx` (áudio).

---

## 🛠️ Estendendo o jogo

- **Nova fase:** crie um `LevelData` em `resources/levels/` (campos: `duration`, `customer_patience`, `orders`, `recipes`, `max_customers`, `spawn_interval`, `burn_enabled`, `stations`, `tip`, `next_level_path`).
- **Novo item/receita:** adicione o ícone em `Assets/items/` e registre em `scripts/items/item_db.gd`.
- **Editar memórias:** altere os `.tres` em `resources/memories/` ou edite `tools/make_memories.py` e rode:
  ```bash
  python3 tools/make_memories.py
  ```
- **Regerar áudio das memórias** (requer `numpy` e `scipy`):
  ```bash
  python3 tools/make_memory_audio.py
  ```

Documentação extra do desenvolvimento: [`JOGABILIDADE.md`](JOGABILIDADE.md), [`ESTRUTURA.md`](ESTRUTURA.md), [`ESTRUTURA_UI.md`](ESTRUTURA_UI.md), [`ETAPA_6_MAPA_DE_FASES.md`](ETAPA_6_MAPA_DE_FASES.md), [`ETAPA_7_EASTER_EGGS.md`](ETAPA_7_EASTER_EGGS.md).

---

## 👥 Autoria

<!-- Preencha com os nomes do grupo -->
- **Maria** — [@seu-usuario](https://github.com/seu-usuario)

Disciplina: Desenvolvimento de Jogos com Godot — Faculdade.

---

## ⚖️ Aviso

Este é um **projeto acadêmico e de fã, sem fins lucrativos**. Personagens e elementos do universo *Harry Potter* pertencem a J.K. Rowling e Warner Bros. Este projeto não é afiliado nem endossado por eles. Inspirado na jogabilidade de *Overcooked* (Ghost Town Games / Team17).

Fonte: *Cinzel Decorative* (SIL Open Font License).
