# RPG 2D Fantasy — Eldoria

RPG 2D de plataforma em Godot 4.3 + GDScript, inspirado nos sistemas de
Ragnarok Online (classes, progressão, economia) com identidade própria.
Single-player na primeira versão, com arquitetura preparada para multiplayer
cooperativo no futuro.

## Etapa atual: 3 — Progressão, equipamentos, economia, missões e Floresta Antiga

Tela de título com criação de personagem (nome + 1 das 4 classes: Espadachim,
Mago, Arqueiro, Gatuno) e botão Continuar com o save. Em jogo: ataque básico
com crítico e números de dano, habilidade ativa com recarga e custo de mana
(projéteis para Mago e Arqueiro), slimes que morrem e dão XP e ouro, dano por
contato, morte com respawn, barras de vida/mana/XP, painel de atributos e
poções de vida. **Novo na Etapa 3:** pontos de atributo e de habilidade ao
subir de nível, com tela de progressão (H) e árvore de habilidades (3 por
classe); equipamentos com raridades (Comum a Lendário) que dão bônus de
atributos; comerciante Fenn na vila com loja de comprar/vender e crafting;
diário de missões (L) com 3 missões e recompensas; Floresta Antiga conectada
por portais, com lobos, cogumelos e o mini-chefe Rei Lobo. Saves em JSON com
versão, incluindo classe, inventário, equipamentos, missões e habilidades.

## Como rodar

Pré-requisito: Godot 4.3 (binário em `~/workspace/tools/godot/godot`, ou
baixe em https://github.com/godotengine/godot/releases).

```bash
# Abrir no editor
godot --path ~/workspace/rpg-fantasy-2d

# Rodar a cena de teste sem janela (3 segundos)
godot --headless --path ~/workspace/rpg-fantasy-2d --quit-after 180

# Rodar os testes (fórmulas, cena, combate, etapa 3)
godot --headless --path ~/workspace/rpg-fantasy-2d -s res://scripts/core/test_foundation.gd
godot --headless --path ~/workspace/rpg-fantasy-2d -s res://scripts/core/test_scene.gd
godot --headless --path ~/workspace/rpg-fantasy-2d -s res://scripts/core/test_combat.gd
godot --headless --path ~/workspace/rpg-fantasy-2d -s res://scripts/core/test_stage3.gd
```

## Controles

| Ação | Teclas |
|---|---|
| Mover | A / D ou ← / → |
| Pular (segure para pular mais alto) | Espaço, W ou ↑ |
| Falar com o NPC / abrir a loja | E (perto do aldeão ou do comerciante) |
| Atacar | J ou Z |
| Habilidade da classe | K ou X |
| Usar poção de vida | Q |
| Mostrar/esconder atributos | C ou Tab |
| Tela de progressão (pontos e habilidades) | H |
| Diário de missões | L |
| Pausar | Esc ou P (reservado para a Etapa 4) |

## Estrutura

```
scenes/    title (tela inicial), main (vila), forest (Floresta Antiga),
           player, coin, npc, slime, wolf, mushroom, boss_wolf, merchant
scripts/   core (Game, Main, Title, SpriteFactory, testes)
           player (Player, PlayerStats)
           enemies (Enemy, Slime, Wolf, Mushroom, BossWolf)
           combat (Combat, Projectile)
           systems (Coin, NPC, Goal, Merchant, Portal, DataLoader, SaveManager,
                    DamageNumber, Inventory, Equipment, Loot, Shop, Crafting,
                    Quests, ProgressionUI, ShopUI, QuestUI)
data/      attributes.json, classes.json, skills.json, skill_tree.json,
           items.json, monsters.json, quests.json, recipes.json
docs/      ARCHITECTURE.md, CHANGELOG.md
assets/    pixel art final (Etapa 4+)
```

Ver `docs/ARCHITECTURE.md` para o desenho dos sistemas e `docs/CHANGELOG.md`
para o que foi feito e o que falta.
