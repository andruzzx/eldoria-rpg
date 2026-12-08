# Arquitetura — RPG 2D Fantasy (Eldoria)

> Etapa 1 — fundação. Este documento descreve a arquitetura planejada e o que já
> existe. Nada aqui é promessa de funcionalidade pronta: o que está marcado como
> "Etapa 2+" ainda não foi implementado.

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
├── scenes/                # cenas: main, player, coin, npc, slime
├── scripts/
│   ├── core/              # Game (autoload), Main, SpriteFactory, testes
│   ├── player/            # Player (CharacterBody2D), PlayerStats (Resource)
│   ├── enemies/           # Enemy (base), Slime
│   └── systems/           # Coin, NPC, Goal, DataLoader, SaveManager
├── data/                  # JSON: attributes, classes (monsters e items na Etapa 2)
├── docs/                  # esta arquitetura, changelog
└── assets/                # pixel art final (Etapa 2+)
```

## Módulos

| Módulo | Estado | Descrição |
|---|---|---|
| Core / Game | Etapa 1 | Autoload: sinais, constantes do mundo, estado da sessão |
| Player | Etapa 1 | Movimento, pulo variável, gravidade, colisão, câmera, animações |
| PlayerStats | Etapa 1 | Atributos FOR/AGI/VIT/INT/DES/SOR, vida/mana, nível/XP, fórmulas |
| Inimigos | Etapa 1 (base) | Classe base `Enemy` + Slime patrulhando; dano e recompensa na Etapa 2 |
| Itens / Moedas | Etapa 1 (base) | Moeda coletável; inventário e raridades na Etapa 2 |
| NPCs | Etapa 1 (base) | Diálogo simples com E; loja e missões na Etapa 2 |
| Dados (JSON) | Etapa 1 | Atributos e classes validados pelo DataLoader |
| Salvamento | Etapa 1 (base) | SaveManager em JSON com versão; tela de título na Etapa 2 |
| Combate | Etapa 2 | Ataque básico, habilidades, recargas, crítico, status |
| Classes | Etapa 2 | Escolha de classe na criação, árvore de habilidades, evoluções |
| Inventário | Etapa 2 | Armas, armaduras, acessórios, consumíveis, materiais |
| Economia | Etapa 2 | NPCs comerciantes, compra/venda, crafting, aprimoramento |
| Dungeons | Etapa 3 | Regiões com dificuldade, chefes, recompensas, segredos |
| Missões | Etapa 2 | Diário de missões, recompensas, itens de missão |
| Mundo | Etapa 2+ | Vila, Floresta Antiga, Minas, Caverna, Cidade Principal |
| Multiplayer | Futuro | IDs únicos, servidor autoritativo, grupos, guildas, mercado |

## Fluxo de dados (Etapa 1)

```
Entrada (Input Map) → Player._physics_process → move_and_slide
Coin/NPC/Goal (Area2D) → sinais do Game → Main (HUD)
PlayerStats ← fórmulas ← data/attributes.json (via DataLoader)
SaveManager ⇄ user://savegame.json (JSON + save_version)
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
- **JSON para dados na Etapa 1.** Na Etapa 2, parte dos dados vira Resources
  (classes, monstros, habilidades, equipamentos), como planejado no projeto.
- **Câmera filha do jogador**, com limites do mapa e suavização.

## Testes

- `scripts/core/test_foundation.gd`: valida fórmulas, JSON, save/load, sprites e
  Input Map. Roda sem janela: `godot --headless --path . -s res://scripts/core/test_foundation.gd`
- Cena principal: `godot --headless --path . --quit-after 180` roda 180 quadros
  da cena de teste e sai (valida `_ready`, física e sinais sem erros).
- Checagem de sintaxe: `godot --headless --path . --check-only --script <arquivo.gd>`

## Multiplayer futuro (preparação, não implementação)

- Cada personagem terá um ID único (a definir na criação de personagem, Etapa 2).
- Sistemas não acessam nós de cena de outros sistemas: usam sinais do `Game`.
- `PlayerStats` é um Resource serializável (dicionário JSON) — o mesmo formato
  pode trafegar em pacotes de rede.
- O servidor, quando existir, será autoritativo: o cliente envia intenções
  (mover, atacar), o servidor valida e devolve o estado.
