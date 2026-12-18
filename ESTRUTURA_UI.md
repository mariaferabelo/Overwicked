# Interface do Overwicked — guia rápido

## Como funciona
- **Tema global**: `Assets/ui/ow_theme.tres` (definido em Project Settings → GUI → Theme → Custom).
  Todo `Button`, `Label`, `Panel`, `ProgressBar` e scrollbar do jogo herda o visual roxo/dourado daqui.
  Para trocar a fonte do jogo inteiro: abra o tema no editor → *Default Font* → escolha um `.ttf`
  (recomendado uma fonte pixel, ex.: *Pixelify Sans* ou *Press Start 2P*, ambas livres/OFL).
- **UIManager** (autoload, `scripts/ui/ui_manager.gd`): cortina de transição entre cenas
  (`UIManager.change_scene(path)` / `reload_scene()`) e anexa automaticamente o efeito de
  hover/clique (`OWButtonFx`) a todo botão.
  Para um botão ficar sem escala: `button.set_meta("no_scale", true)`.
- **Biblioteca** em `scripts/ui/`: `OWTheme` (paleta/estilos), `OWFx` (tweens, partículas, popups, blur),
  `OWIcon` (moeda, estrela, relógio, cadeado, brilho desenhados em código), `OWUI` (chips, teclas, rótulos).

## O que foi animado
| Tela | Destaques |
|---|---|
| Menu | luz de vela/lanterna tremulando, bolhas no caldeirão, brilhos no logo, poeira mágica, vinheta, brilho nos botões, anel pulsante no JOGAR, navegação por teclado, **Livro de Receitas** (botão do livro) |
| Mapa de fases | título/botões entrando, painel e dica estilizados |
| HUD da fase | cartão de pedido com chips de ingredientes + barra de paciência (verde→vermelho), carimbo ENTREGUE!/PERDIDO!, moedas com contagem e giro, cronômetro com alerta (laranja <30s, vermelho+pulso <10s), painel lateral de receitas e controles, dica de interação em "pílula" |
| Contagem | blur do jogo ao fundo, anéis e faíscas coloridos por número, "VAI!" |
| Pausa | blur + painel com pop-in |
| Resultado | título "slam", estatísticas com contagem, estrelas desenhadas surgindo com faíscas, confete, botão liberado no fim |
| Memórias | galeria com fundo mágico, cartões com entrada escalonada/hover/estrela flutuante; carta "Memória desbloqueada" com explosão de brilhos |

## Integração com o jogo (grupo `hud`)
`customer.gd`, `player.gd` e `game_manager.gd` chamam `get_tree().call_group("hud", ...)`:
`on_order_changed`, `on_order_delivered`, `on_order_lost`, `set_coins`, `set_time`, `setup_level`, `countdown_pulse`.
Os Labels antigos (CoinLabel, TimerLabel, OrderLabel) continuam existindo (ocultos) para não quebrar nada.
