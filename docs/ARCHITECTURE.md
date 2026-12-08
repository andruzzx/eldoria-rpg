# Arquitetura — RPG 2D Fantasy (Eldoria)

> Etapa 2 — combate, classes e interface. Este documento descreve a arquitetura
> planejada e o que já existe. Nada aqui é promessa de funcionalidade pronta:
> o que está marcado como "Etapa 3+" ainda não foi implementado.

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
├── scenes/                # title, main, player, coin, npc, slime
├── scripts/
│   ├── core/              # Game (autoload), Main, Title, SpriteFactory, testes
│   ├── player/            # Player (CharacterBody2D), PlayerStats (Resource)
│   ├── enemies/           # Enemy (base), Slime
│   ├── combat/            # Combat (regras puras), Projectile
│   └── systems/           # Coin, NPC, Goal, DataLoader, SaveManager,
│                          # DamageNumber, Inventory
├── data/                  # JSON: attributes, classes, skills
├── docs/                  # esta arquitetura, changelog
└── assets/                # pixel art final (Etapa 3+)
```

## Módulos

| Módulo | Estado | Descrição |
|---|---|---|
| Core / Game | Etapa 2 | Autoload: sinais, constantes do mundo, estado da sessão |
| Player | Etapa 2 | Movimento, pulo variável, gravidade, colisão, câmera, animações, combate, habilidades, poções |
| PlayerStats | Etapa 2 | Atributos FOR/AGI/VIT/INT/DES/SOR, vida/mana, nível/XP, fórmulas, aplicação de classe |
| Inimigos | Etapa 2 | Classe base `Enemy` + Slime: vida, morte com XP/ouro, dano por contato |
| Itens / Moedas | Etapa 2 (base) | Moeda coletável; inventário simples com poções de vida |
| NPCs | Etapa 1 (base) | Diálogo simples com E; loja e missões na Etapa 3 |
| Dados (JSON) | Etapa 2 | Atributos, classes e habilidades validados pelo DataLoader |
| Salvamento | Etapa 2 | SaveManager em JSON com versão; tela de título com Novo Jogo / Continuar |
| Combate | Etapa 2 | Ataque básico, habilidades, recargas, crítico, projéteis, números de dano |
| Classes | Etapa 2 | Escolha de classe na criação (4 iniciais); árvore de habilidades e evoluções na Etapa 3 |
| Inventário | Etapa 2 | Poções de vida; armas, armaduras, acessórios e materiais na Etapa 3 |
| Economia | Etapa 3 | NPCs comerciantes, compra/venda, crafting, aprimoramento |
| Dungeons | Etapa 3 | Regiões com dificuldade, chefes, recompensas, segredos |
| Missões | Etapa 3 | Diário de missões, recompensas, itens de missão |
| Mundo | Etapa 3+ | Vila, Floresta Antiga, Minas, Caverna, Cidade Principal |
| Multiplayer | Futuro | IDs únicos, servidor autoritativo, grupos, guildas, mercado |

## Fluxo de dados (Etapa 2)

```
Tela de título → Game.session_stats/session_inventory → Main.setup(Player)
Entrada (Input Map) → Player._physics_process → move_and_slide
Ataque (J) → Combat.query_enemies → Enemy.take_damage → Game.damage_dealt
  → Main (número de dano) ; morte → Game.enemy_defeated → Main (XP/ouro)
Habilidade (K) → Combat.skill_damage → projétil (Mago/Arqueiro) ou golpe (Espadachim/Gatuno)
Contato com slime → Player.take_damage → morte → respawn + save
PlayerStats ← fórmulas ← data/attributes.json + data/classes.json + data/skills.json
SaveManager ⇄ user://savegame.json (JSON + save_version + inventário)
HUD (Main) ← sinais Game.stats_changed / potion_used / skill_used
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
- **JSON para dados.** Na Etapa 2, parte dos dados vira Resources
  (classes, monstros, habilidades, equipamentos), como planejado no projeto.
  Por enquanto, habilidades também vivem em `data/skills.json`, validadas
  pelo DataLoader — a migração para Resources fica para a Etapa 3.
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
- Cena principal: `godot --headless --path . --quit-after 180` roda 180 quadros
  da cena inicial (tela de título, desde a Etapa 2) e sai (valida `_ready`
  sem erros).
- Checagem de sintaxe: `godot --headless --path . --check-only --script <arquivo.gd>`
- Limitação conhecida: testes `-s` não podem usar o identificador `Game`
  (autoload) na compilação isolada; acessam o autoload por
  `root.get_node("Game")`, como o `test_scene.gd` já fazia. Os scripts do
  jogo usam `Game` normalmente, pois no jogo o autoload existe.

## Multiplayer futuro (preparação, não implementação)

- Cada personagem terá um ID único (a definir na criação de personagem, Etapa 2).
- Sistemas não acessam nós de cena de outros sistemas: usam sinais do `Game`.
- `PlayerStats` é um Resource serializável (dicionário JSON) — o mesmo formato
  pode trafegar em pacotes de rede.
- O servidor, quando existir, será autoritativo: o cliente envia intenções
  (mover, atacar), o servidor valida e devolve o estado.
