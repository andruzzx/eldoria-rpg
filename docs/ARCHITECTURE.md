# Arquitetura — RPG 2D Fantasy (Eldoria)

> Etapa 3 — progressão, equipamentos, economia, missões e Floresta Antiga.
> Este documento descreve a arquitetura planejada e o que já existe. Nada
> aqui é promessa de funcionalidade pronta: o que está marcado como
> "Etapa 4+" ainda não foi implementado.

## Visão geral

RPG 2D de plataforma, visão lateral, single-player na primeira versão, com a
arquitetura preparada para multiplayer cooperativo no futuro. Inspiração de
sistemas: Ragnarok Online (classes, progressão, economia). Identidade própria:
mundo de Eldoria, vila inicial de Aldoria, personagens, monstros e itens originais.
Nenhum recurso protegido de outros jogos é usado.

## Princípios

1. **Dados separados da lógica.** Atributos, classes, monstros e itens vivem em
   `data/*.json` (na Etapa 2, parte migra para Resources do Godot). Balancear não
   exige tocar em código.
2. **Sistemas independentes.** Cada sistema é um script pequeno, com uma
   responsabilidade, comunicando-se por sinais através do autoload `Game`.
3. **Lógica separada da apresentação.** Regras (dano, XP, economia) não dependem
   de nós de cena. Isso permite, no futuro, rodar a mesma lógica no servidor
   (autoritativo) e no cliente.
4. **Sem scripts gigantes.** Um script por conceito; se um arquivo passar de
   ~250 linhas, ele deve ser dividido.
5. **Salvamento com versão.** Todo save carrega `save_version`; versões
   diferentes geram aviso e migração (Etapa 2).

## Estrutura de pastas

```
rpg-fantasy-2d/
├── project.godot          # Godot 4.3, janela 1280x720, pixel art (nearest)
├── icon.svg               # ícone provisório
├── scenes/                # title, main (vila), forest, player, coin, npc,
│                          # slime, wolf, mushroom, boss_wolf, merchant
├── scripts/
│   ├── core/              # Game (autoload), Main, Title, SpriteFactory, testes
│   ├── player/            # Player (CharacterBody2D), PlayerStats (Resource)
│   ├── enemies/           # Enemy (base), Slime, Wolf, Mushroom, BossWolf
│   ├── combat/            # Combat (regras puras), Projectile
│   └── systems/           # Coin, NPC, Goal, Merchant, Portal, DataLoader,
│                          # SaveManager, DamageNumber, Inventory, Equipment,
│                          # Loot, Shop, Crafting, Quests, ProgressionUI,
│                          # ShopUI, QuestUI
├── data/                  # JSON: attributes, classes, skills, skill_tree,
│                          # items, monsters, quests, recipes
├── docs/                  # esta arquitetura, changelog
└── assets/                # pixel art final (Etapa 4+)
```

## Módulos

| Módulo | Estado | Descrição |
|---|---|---|
| Core / Game | Etapa 3 | Autoload: sinais, constantes do mundo, estado da sessão (stats, inventário, equipamento, missões, `ui_open`, `next_spawn`) |
| Player | Etapa 3 | Movimento, pulo variável, gravidade, colisão, câmera, animações, combate, habilidades (ativa da árvore), poções; parado com painel aberto |
| PlayerStats | Etapa 3 | Atributos FOR/AGI/VIT/INT/DES/SOR, vida/mana, nível/XP, fórmulas, aplicação de classe, pontos de atributo/habilidade, árvore de habilidades, bônus de equipamento e passivas |
| Inimigos | Etapa 3 | Classe base `Enemy` + Slime, Lobo, Cogumelo e Rei Lobo (chefe), todos por `setup_from_data()` com `data/monsters.json` |
| Itens / Moedas | Etapa 3 | Moeda coletável; inventário genérico (itens + poções); equipamentos com raridades; materiais |
| NPCs | Etapa 3 | Diálogo simples com E; comerciante Fenn com loja |
| Dados (JSON) | Etapa 3 | Atributos, classes, habilidades iniciais, árvore de habilidades, itens/loja, monstros, missões e receitas, validados pelo DataLoader |
| Salvamento | Etapa 3 | SaveManager em JSON com versão; guarda stats, inventário, equipamento, missões e habilidades; título com Novo Jogo / Continuar |
| Combate | Etapa 3 | Ataque básico, habilidades (inclui as novas da árvore), recargas, crítico, projéteis, números de dano |
| Classes | Etapa 3 | Escolha de classe na criação (4 iniciais); árvore de habilidades com 3 por classe; evoluções na Etapa 4 |
| Inventário | Etapa 3 | Poções de vida + itens genéricos; equipar/desequipar no painel de progressão |
| Economia | Etapa 3 | Comerciante (comprar/vender), crafting de equipamentos e poções |
| Dungeons | Etapa 3 (base) | Floresta Antiga com mini-chefe; dungeons maiores na Etapa 4 |
| Missões | Etapa 3 | Diário de missões (L), 3 missões com objetivos e recompensas |
| Mundo | Etapa 3 (base) | Vila + Floresta Antiga ligadas por portais; Minas, Caverna e Cidade Principal na Etapa 4 |
| Multiplayer | Futuro | IDs únicos, servidor autoritativo, grupos, guildas, mercado |

## Fluxo de dados (Etapa 3)

```
Tela de título → Game.session_stats/session_inventory/session_equipment/session_quests → Main.setup(Player)
Entrada (Input Map) → Player._physics_process → move_and_slide (travado se Game.ui_open)
Ataque (J) → Combat.query_enemies → Enemy.take_damage → Game.damage_dealt
  → Main (número de dano) ; morte → Game.enemy_killed → Main (missões) +
  Game.enemy_defeated → Main (XP/ouro) ; Game.item_dropped → Main (inventário + aviso)
Habilidade (K) → Combat.skill_damage (habilidade ativa da árvore) → projétil ou golpe
Contato com inimigo → Player.take_damage → morte → respawn + save
Subir de nível → +5 pontos de atributo, +1 de habilidade → painel H (ProgressionUI)
  → PlayerStats.allocate_stat / unlock_skill → Main._apply_bonuses → save
Equipar → Equipment.equip → Main._apply_bonuses (bônus em effective_attr) → save
Loja (E no comerciante) → ShopUI → Shop.buy/sell, Crafting.craft → inventário/ouro → save
Missões → Quests.accept/complete → diário L (QuestUI) → recompensas (XP/ouro/itens)
Portal → Game.next_spawn + change_scene → Main posiciona o jogador no destino
PlayerStats ← fórmulas ← data/attributes.json + data/classes.json +
  data/skills.json (iniciais, título) + data/skill_tree.json (árvore) +
  data/items.json (bônus de equipamento) 
SaveManager ⇄ user://savegame.json (JSON + save_version + inventário + equipamento + missões + habilidades)
HUD (Main) ← sinais Game.stats_changed / potion_used / skill_used / quest_completed
```

## Decisões técnicas

- **Godot 4.3 + GDScript.** Editor e runtime estáveis, exportação para Android e PC
  pelo mesmo projeto.
- **Física 2D do Godot** (`CharacterBody2D` + `move_and_slide`), gravidade 980,
  60 ticks/s. Sem motor de física próprio.
- **Pixel art com filtro nearest** (`default_texture_filter=0`), janela 1280x720
  com stretch `canvas_items`.
- **Sprites procedurais na Etapa 1** (`SpriteFactory` gera texturas por código).
  A pixel art final substituirá as funções da fábrica sem mudar cenas ou gameplay.
- **JSON para dados.** As 4 habilidades iniciais vivem em `data/skills.json`
  (mostradas na tela de título); a árvore completa vive em
  `data/skill_tree.json`. Itens, monstros, missões e receitas têm seus
  próprios JSONs, todos validados pelo DataLoader — balancear não exige
  tocar em código.
- **Portais entre regiões**: um `Portal` (Area2D) guarda `target_scene` e
  `spawn_position`; ao entrar, grava `Game.next_spawn` e troca de cena, e o
  `Main` da cena de destino posiciona o jogador. A vila e a Floresta Antiga
  se ligam assim nos dois sentidos.
- **Painéis de interface montados em código** (`ProgressionUI`, `ShopUI`,
  `QuestUI`): são `PanelContainer`s filhos do HUD, criados pelo `Main`, com
  tamanho e posição fixos em código (filhos de CanvasLayer não herdam
  tamanho). Abrir um painel fecha os outros; `Game.ui_open` trava o
  jogador e o NPC enquanto um painel está aberto.
- **Câmera filha do jogador**, com limites do mapa e suavização.
- **Regras de combate puras** (`scripts/combat/combat.gd`): dano, crítico e
  consulta de inimigos não dependem de nós de cena, então podem ser testadas
  sem abrir o jogo e, no futuro, rodar no servidor autoritativo.
- **HUD montado em código** (`Main._build_hud`): barras e rótulos são criados
  pelo script para não depender de edição manual da cena.
- **Tela de título separada** (`scenes/title.tscn` + `title.gd`): é a cena
  inicial do projeto; a cena de teste continua acessível direto por
  `res://scenes/main.tscn`.

## Testes

- `scripts/core/test_foundation.gd`: valida fórmulas, JSON, save/load, sprites e
  Input Map. Roda sem janela: `godot --headless --path . -s res://scripts/core/test_foundation.gd`
- `scripts/core/test_scene.gd`: valida a cena principal (andar, pular, coletar,
  respawn, fim). Roda sem janela: `godot --headless --path . -s res://scripts/core/test_scene.gd`
- `scripts/core/test_combat.gd`: valida combate, classes, habilidades, poções,
  morte/respawn, save/load com classe e inventário, e a tela de título.
  Roda sem janela: `godot --headless --path . -s res://scripts/core/test_combat.gd`
- `scripts/core/test_stage3.gd`: valida progressão (pontos e árvore),
  equipamentos, loja, crafting, missões, drops, a cena da floresta e o
  chefe, save/load com os novos dados e os painéis. Roda sem janela:
  `godot --headless --path . -s res://scripts/core/test_stage3.gd`
- Cena principal: `godot --headless --path . --quit-after 180` roda 180 quadros
  da cena inicial (tela de título, desde a Etapa 2) e sai (valida `_ready`
  sem erros).
- Checagem de sintaxe: `godot --headless --path . --check-only --script <arquivo.gd>`
- Limitação conhecida: testes `-s` não podem usar o identificador `Game`
  (autoload) na compilação isolada; acessam o autoload por
  `root.get_node("Game")`, como o `test_scene.gd` já fazia. Os scripts do
  jogo usam `Game` normalmente, pois no jogo o autoload existe.
- **Armadilha do harness headless (Etapa 3)**: um teste `-s` que referencia
  uma classe global (ex.: `Portal`) estaticamente faz o Godot compilar
  esse script no arranque, antes de registrar o autoload `Game`; o script
  falha ("Identifier not found: Game") e fica quebrado no resto da
  execução. Testes devem acessar propriedades desses scripts por `get()`
  dinâmico (ex.: `node.get("target_scene")`), nunca com cast estático para
  a classe. No jogo isso não acontece, porque quando a cena carrega o
  autoload já existe.

## Multiplayer futuro (preparação, não implementação)

- Cada personagem terá um ID único (a definir na criação de personagem, Etapa 2).
- Sistemas não acessam nós de cena de outros sistemas: usam sinais do `Game`.
- `PlayerStats` é um Resource serializável (dicionário JSON) — o mesmo formato
  pode trafegar em pacotes de rede.
- O servidor, quando existir, será autoritativo: o cliente envia intenções
  (mover, atacar), o servidor valida e devolve o estado.
