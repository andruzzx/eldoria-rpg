# Changelog — Etapa 4 (trabalho isolado, sem push)

> Esta etapa foi construída EM PARALELO com a Etapa 5, em cópia isolada
> (`~/workspace/rpg-etapa4/`), sem tocar no diretório principal e sem
> push para o GitHub. Arquivos criados/alterados e notas de integração
> estão no relatório final da etapa. Sprites continuam placeholders
> gerados por código.

## Etapa 4 — Evoluções de classe, Minas, Caverna (dungeon) e Cidade Principal (2026-12-07)

### Criado

- **Evoluções de classe** (`scripts/core/evolution.gd` + `data/classes.json`
  + `PlayerStats.evolve_to`): ao atingir o nível 10, cada classe pode
  evoluir — Espadachim → Cavaleiro ou Templário, Mago → Mago Arcano,
  Arqueiro → Caçador, Gatuno → Assassino. A evolução aplica bônus de
  atributos e percentuais (vida/mana/crítico), desbloqueia de graça a
  habilidade assinatura (que vira a ativa) e enche vida/mana. Só uma
  evolução por personagem; classe base errada, nível abaixo de 10 e id
  inexistente são recusados. `unlock_skill` passou a aceitar habilidades
  da classe evoluída. Salvo no save (`evolution_id`, `evolution_bonus`).
- **Habilidades das evoluções** (`data/skill_tree.json`, +10): Carga do
  Cavaleiro (3x, nv 10) e Escudo Divino (+10% vida, nv 11); Julgamento
  Sagrado (3x, +20 crítico) e Aura Sagrada (+10% vida e mana);
  Chuva Arcana (2.5x mágico) e Foco Arcano (+15% mana); Flecha
  Perfurante (3.5x) e Rastreador (+10 crítico); Lâmina Fantasma (3x,
  sempre crítico) e Sombra Eterna (+2 AGI).
- **Monstros novos** (`data/enemies.json` + `scripts/enemies/enemy_data.gd`):
  Morcego da Mina, Esqueleto Mineiro e Golem de Pedra (Minas); Morcego
  da Caverna, Aranha Venenosa e Esqueleto Guerreiro (Caverna); Guardião
  da Caverna (chefe da dungeon, vida 400, dano 18, 300 XP + 150 ouro).
  Scripts: `bat.gd` (voa em patrulha, sem gravidade), `skeleton.gd`
  (variante por `monster_id`), `golem.gd`, `spider.gd`, `cave_boss.gd`
  (emite `boss_defeated` ao morrer). Cenas: `bat.tscn`, `skeleton.tscn`,
  `golem.tscn`, `spider.tscn`, `cave_boss.tscn`.
- **Sprites novos** (`scripts/enemies/enemy_sprites.gd`): texturas
  procedurais de morcego, esqueleto, golem, aranha, guardião e cidadão.
  Ficam neste arquivo para não tocar no SpriteFactory compartilhado.
- **Minas Abandonadas** (`scenes/mines.tscn`): céu escuro, estalactites,
  lanternas, 2 morcegos, 2 esqueletos, 1 golem, o NPC Mineiro Duro,
  6 moedas, portal de volta para a vila (surge em 1650,656) e portal
  para a Cidade Principal.
- **Caverna dos Monstros** (`scenes/cave.tscn`): céu roxo, cristais,
  2 morcegos da caverna, 2 aranhas, 2 esqueletos guerreiros, o chefe
  Guardião da Caverna e o nó da dungeon, portal de volta para a
  Floresta Antiga (surge em 2400,656).
- **Dungeon** (`scripts/systems/dungeon.gd`): nó `Dungeon` na caverna
  com `dungeon_id`/`boss_id`, estados entrada/concluída, sinal
  `dungeon_cleared` e rótulo que muda ao concluir. O chefe errado não
  conclui; o Guardião conclui.
- **Cidade Principal** (`scenes/city.tscn`): céu claro, 3 prédios, a
  Guarda Lena, a Cidadã Mira e a Comerciante Yara (segunda loja),
  6 moedas, portal de volta para as Minas (surge em 2400,656).
  Zona segura: sem monstros.
- **Loot novo** (`data/loot_etapa4.json`): 9 itens no formato de
  `data/items.json`, prontos para mesclar — Asa de Morcego, Pedra Bruta,
  Núcleo de Pedra, Osso Antigo, Veneno de Aranha, Teia de Aranha,
  Espada Antiga, Coração de Pedra e Armadura do Guardião (Lendário).
- **Testes** (`scripts/core/test_etapa4.gd`).

### Não feito nesta etapa (integração pendente, ver relatório)

- Portais DE ENTRADA nas cenas existentes (vila → Minas, floresta →
  Caverna): as cenas `main.tscn` e `forest.tscn` são compartilhadas com
  a Etapa 5 e não foram editadas; as linhas exatas estão nas notas de
  integração do relatório.
- `Combat.skill_damage` e `Player.use_skill` tratam a Chuva Arcana
  (classe `mago_arcano`) como ataque físico e projétil de flecha; as
  linhas exatas da correção estão nas notas de integração.
- Interface de evolução (botão na tela de progressão): `ProgressionUI`
  é compartilhado e não foi editado; a evolução hoje é por código
  (`stats.evolve_to`), com os dados e testes prontos.
- Pixel art final (sprites continuam placeholders gerados por código).

### Testado de verdade

- Importação com `godot --headless --path . --import`: saída limpa, exit 0.
- `test_etapa4.gd`: **90/90 PASS** — 5 evoluções com portões (nv 9 não
  evolui, classe errada não evolui, já evoluído não evolui de novo),
  Cavaleiro (FOR/VIT 11, vida 225, Carga 96), Templário (vida 214, mana
  85, Julgamento 90), Mago Arcano (INT 13, mana 170), Caçador (crítico
  19.9, Flecha 77), Assassino (crítico 26.8, Lâmina 60), Escudo Divino
  (vida 252 no nv 11), save/load preservando evolução, morcego/golem/
  guardião com dados certos, morte com sinais, as 3 regiões com
  monstros/NPCs/portais, dungeon (chefe errado não conclui, Guardião
  conclui e atualiza o rótulo). Exit 0.
- Suites anteriores sem regressão: `test_foundation.gd` 34/34,
  `test_scene.gd` 12/12, `test_combat.gd` 41/41, `test_stage3.gd` 85/85,
  `test_touch.gd` 28 PASS / 0 FAIL ("todos os testes de toque
  passaram").
- Tela de título com `--headless --quit-after 180`: saída limpa, exit 0.
- Correção durante os testes: o teste esperava vida 246 para o
  Escudo Divino no nv 11, mas a base correta no nv 11 é 210 (não 205),
  então 210 × 1,20 = 252 — o código estava certo, a expectativa do
  teste foi corrigida.
