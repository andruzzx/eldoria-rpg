# RPG 2D Fantasy — Eldoria

RPG 2D de plataforma em Godot 4.3 + GDScript, inspirado nos sistemas de
Ragnarok Online (classes, progressão, economia) com identidade própria.
Single-player na primeira versão, com arquitetura preparada para multiplayer
cooperativo no futuro.

## Etapa atual: 2 — Combate, classes e interface

Tela de título com criação de personagem (nome + 1 das 4 classes: Espadachim,
Mago, Arqueiro, Gatuno) e botão Continuar com o save. Em jogo: ataque básico
com crítico e números de dano, 1 habilidade ativa por classe com recarga e
custo de mana (projéteis para Mago e Arqueiro), slimes que morrem e dão XP e
ouro, dano por contato, morte com respawn, barras de vida/mana/XP, painel de
atributos e poções de vida. Saves em JSON com versão, incluindo classe e
inventário.

## Como rodar

Pré-requisito: Godot 4.3 (binário em `~/workspace/tools/godot/godot`, ou
baixe em https://github.com/godotengine/godot/releases).

```bash
# Abrir no editor
godot --path ~/workspace/rpg-fantasy-2d

# Rodar a cena de teste sem janela (3 segundos)
godot --headless --path ~/workspace/rpg-fantasy-2d --quit-after 180

# Rodar os testes (fórmulas, cena, combate)
godot --headless --path ~/workspace/rpg-fantasy-2d -s res://scripts/core/test_foundation.gd
godot --headless --path ~/workspace/rpg-fantasy-2d -s res://scripts/core/test_scene.gd
godot --headless --path ~/workspace/rpg-fantasy-2d -s res://scripts/core/test_combat.gd
```

## Controles

| Ação | Teclas |
|---|---|
| Mover | A / D ou ← / → |
| Pular (segure para pular mais alto) | Espaço, W ou ↑ |
| Falar com o NPC | E (perto do aldeão) |
| Atacar | J ou Z |
| Habilidade da classe | K ou X |
| Usar poção de vida | Q ou H |
| Mostrar/esconder atributos | C ou Tab |
| Pausar | Esc ou P (reservado para a Etapa 3) |

## Estrutura

```
scenes/    title (tela inicial), main (cenário de teste), player, coin, npc, slime
scripts/   core (Game, Main, Title, SpriteFactory, testes)
           player (Player, PlayerStats)
           enemies (Enemy, Slime)
           combat (Combat, Projectile)
           systems (Coin, NPC, Goal, DataLoader, SaveManager, DamageNumber, Inventory)
data/      attributes.json, classes.json, skills.json
docs/      ARCHITECTURE.md, CHANGELOG.md
assets/    pixel art final (Etapa 3+)
```

Ver `docs/ARCHITECTURE.md` para o desenho dos sistemas e `docs/CHANGELOG.md`
para o que foi feito e o que falta.
