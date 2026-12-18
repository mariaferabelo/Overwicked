# OVER WICKED — ETAPA 6: Mapa de seleção de fases

Fluxo: Menu → **Mapa de fases** → Fase (contagem 3-2-1) → Resultado → Mapa

## Novos arquivos
- `scenes/level_select/level_select.tscn` / `.gd` — cena principal do mapa (Snape andando, HUD, transições)
- `scenes/level_select/level_station.gd` — parada de cada fase (caldeirão, número, estrelas, cadeado)
- `scenes/level_select/map_art.gd` — céu, castelo, vila, trilha e árvores (desenhados por código)

## Arquivos alterados
- `scripts/level_progress.gd` — agora guarda fases liberadas e estrelas (salvo em `user://progress.cfg`)
- `scripts/game_manager.gd` — registra estrelas ao fim da fase; botão MENU da pausa volta ao mapa
- `scenes/menu.gd` — botão JOGAR abre o mapa

## Controles do mapa
Setas / WASD andar · E / Enter entrar na fase · Esc voltar ao menu · F1 libera todas as fases (teste)

## Ajustes rápidos (topo de `level_select.gd`)
- `LEVELS`: nome e arquivo de cada fase
- `ROAD_POINTS`: formato da trilha
- `HERO_SPEED`, `HERO_SCALE`: velocidade e tamanho do Snape
