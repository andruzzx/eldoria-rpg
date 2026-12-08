# RPG 2D Fantasy — Eldoria

RPG 2D de plataforma em Godot 4.3 + GDScript, inspirado nos sistemas de
Ragnarok Online (classes, progressão, economia) com identidade própria.
Single-player na primeira versão, com arquitetura preparada para multiplayer
cooperativo no futuro.

## Etapa atual: 1 — Fundação

Cenário de teste jogável: movimentação lateral, pulo com altura variável,
gravidade, colisões, câmera, NPC com diálogo, moedas coletáveis, slimes
patrulhando e bandeira de fim da demo. Estrutura de progressão (atributos,
nível, XP, fórmulas), dados em JSON e salvamento com versão já existem como
base — sem combate ainda.

## Como rodar

Pré-requisito: Godot 4.3 (binário em `~/workspace/tools/godot/godot`, ou
baixe em https://github.com/godotengine/godot/releases).

```bash
# Abrir no editor
godot --path ~/workspace/rpg-fantasy-2d

# Rodar a cena de teste sem janela (3 segundos)
godot --headless --path ~/workspace/rpg-fantasy-2d --quit-after 180

# Rodar os testes de fundação (fórmulas, JSON, save/load, sprites)
godot --headless --path ~/workspace/rpg-fantasy-2d -s res://scripts/core/test_foundation.gd
```

## Controles

| Ação | Teclas |
|---|---|
| Mover | A / D ou ← / → |
| Pular (segure para pular mais alto) | Espaço, W ou ↑ |
| Falar com o NPC | E (perto do aldeão) |
| Pausar | Esc ou P (reservado para a Etapa 2) |

## Estrutura

```
scenes/    main (cenário de teste), player, coin, npc, slime
scripts/   core (Game, Main, SpriteFactory, testes)
           player (Player, PlayerStats)
           enemies (Enemy, Slime)
           systems (Coin, NPC, Goal, DataLoader, SaveManager)
data/      attributes.json, classes.json
docs/      ARCHITECTURE.md, CHANGELOG.md
assets/    pixel art final (Etapa 2+)
```

Ver `docs/ARCHITECTURE.md` para o desenho dos sistemas e `docs/CHANGELOG.md`
para o que foi feito e o que falta.
