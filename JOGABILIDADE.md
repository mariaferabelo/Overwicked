# Overwicked — Jogabilidade (versão 2)

## Como se joga
Anda com **WASD/Setas**, interage com **E**, dá **dash com Shift** (recarrega em ~1s), pausa com **Esc**, liga/desliga a música com **M**.
Clientes aparecem com um balão mostrando a poção desejada e uma barra de paciência. Prepare e entregue antes que ele perca a paciência.

## Bancadas
| Bancada | O que faz |
|---|---|
| Caixas (pétalas, folhas, sementes, cogumelos, cristais, penas) | Fornecem ingredientes; dá para devolver o item |
| Tábua | Pétalas → Pétalas picadas · Cogumelo → Cogumelo fatiado |
| Fogão | Folhas → Folhas cozidas · Pena de Fênix → Pena ardente (queima se esquecido) |
| Pilão (novo) | Cristal de Gelo → Pó de Gelo — **aperte E várias vezes** |
| Canteiro | Semente de Ditamno → Ditamno cultivado (cresce em etapas) |
| Caldeirão | Mistura os ingredientes da receita; a cor do líquido muda; com mãos vazias tira o último ingrediente de volta; queima se esquecido |
| Bancada de apoio | Guarda um item |
| Lixeira (nova) | Descarta itens errados ou resíduos queimados |

## Receitas
| Poção | Ingredientes | Galeões |
|---|---|---|
| Poção do Amor | Pétalas picadas + Folhas cozidas | 10 |
| Wiggenweld | Ditamno cultivado + Folhas cozidas | 14 |
| Poção da Calma | Pétalas picadas + Ditamno cultivado | 16 |
| Tônico Gelado | Pó de Gelo + Folhas cozidas | 18 |
| Poção da Verdade | Cogumelo fatiado + Pétalas picadas | 20 |
| Elixir Ígneo | Pena ardente + Ditamno cultivado | 24 |
| Elixir da Sorte | Pétalas picadas + Pena ardente + Pó de Gelo | 35 |

## Fases (6)
1. Aprendiz de Poções — 1 cliente, sem queima
2. Clientes com Pressa — 2 clientes
3. Mestre das Poções — queima ativada, Poção da Calma
4. Cristais Gelados — Pilão e Tônico Gelado
5. Cogumelos Misteriosos — 3 clientes, Poção da Verdade
6. Fênix e Sorte — todas as bancadas, Elixir da Sorte (3 ingredientes)

## Combo e pontuação
Entregas seguidas em até 16 s aumentam o combo (×1, ×1,25, ×1,5 … até ×3) e multiplicam a pontuação.
Perder um cliente zera o combo. As estrelas continuam sendo por número de pedidos entregues.

## Criar/editar fases
Cada fase é um `LevelData` em `resources/levels/`. Campos novos: `max_customers`, `spawn_interval`,
`burn_enabled`, `stations` (nomes dos nós de bancada que existem) e `tip` (dica na contagem).
Novos itens/receitas: adicione ícone em `Assets/items/` e registre em `scripts/items/item_db.gd`.
