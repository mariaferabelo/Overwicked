# OVER WICKED — ETAPA 5

## Correções e novidades

### Transição de fases
- `scripts/game_manager.gd`
  - botão PRÓXIMA FASE agora faz a transição de forma adiada e segura;
  - guarda o caminho da próxima fase no `LevelProgress` antes de trocar a cena;
  - evita duplo clique/transições duplicadas;
  - reinicia a fase corretamente quando não existe próxima fase.

### Contagem regressiva
- `scripts/game_manager.gd`
  - contagem 3 → 2 → 1 → VAI!;
  - jogador e interação ficam bloqueados durante a preparação;
  - clientes ficam pausados durante a contagem;
  - cronômetro da fase só começa depois do VAI!.

- `scenes/ui/game_ui.tscn`
  - `CountdownOverlay` = tela de preparação;
  - `CountdownTitle` = PREPARE-SE / VAI!;
  - `CountdownNumber` = número grande animado;
  - `CountdownSubtitle` = instrução da fase.

- `scenes/main.tscn`
  - GameManager recebe as referências da nova tela de contagem.

## Fluxo atual

ABRIR FASE
  ↓
PREPARE-SE
  ↓
3
  ↓
2
  ↓
1
  ↓
VAI!
  ↓
JOGABILIDADE + CRONÔMETRO
  ↓
FIM DA FASE
  ↓
RESULTADO
  ↓
PRÓXIMA FASE
  ↓
NOVA CONTAGEM

## Atualização — Wiggenweld na Fase 1

- Nova estação de ingrediente: `DittanySeedStation`.
- Nova bancada: `PlantingStation` / Bancada de Cultivo.
- Novo fluxo: Semente de Ditamno → cultivo → Ditamno cultivado.
- Nova receita: `Wiggenweld = Ditamno cultivado + Folhas cozidas`.
- O caldeirão agora seleciona a receita a partir da combinação colocada nele e suporta múltiplas receitas na mesma fase.
- A Fase 1 agora sorteia pedidos entre Poção do Amor e Wiggenweld.
- Barra de paciência do cliente foi reconectada corretamente.
- Pedidos antigos sem campo `ingredients` não quebram mais a UI.
- Interação com estações próximas agora prioriza a estação mais próxima.
