# RPG 2D Fantasy — Eldoria

RPG 2D de plataforma em Godot 4.3 + GDScript, inspirado nos sistemas de
Ragnarok Online (classes, progressão, economia) com identidade própria.
Single-player na primeira versão, com arquitetura preparada para multiplayer
cooperativo no futuro.

## Etapa atual: 5 — Evoluções de classe, novas regiões, áudio, conquistas e aprimoramento

Tela de título com criação de personagem (nome + 1 das 4 classes: Espadachim,
Mago, Arqueiro, Gatuno) e botão Continuar com o save. Em jogo: ataque básico
com crítico e números de dano, habilidade ativa com recarga e custo de mana
(projéteis para Mago e Arqueiro), slimes que morrem e dão XP e ouro, dano por
contato, morte com respawn, barras de vida/mana/XP, painel de atributos e
poções de vida. **Novo na Etapa 4:** evoluções de classe no nível 10
(Cavaleiro, Templário, Mago Arcano, Caçador, Assassino) com habilidades
assinatura; Minas Abandonadas, Caverna dos Monstros (dungeon com o chefe
Guardião da Caverna) e Cidade Principal, ligadas por portais, com morcegos,
esqueletos, golem, aranhas e novos materiais de loot. **Novo na Etapa 5:**
efeitos sonoros e música por região gerados por código, 7 conquistas com
recompensas, aprimoramento de equipamentos até +5 (ouro + Pedras de Forja) e
mais itens e receitas. Saves em JSON com versão, incluindo classe, evolução,
inventário, equipamentos, missões, habilidades, conquistas e aprimoramento.

## Como rodar

Pré-requisito: Godot 4.3 (binário em `~/workspace/tools/godot/godot`, ou
baixe em https://github.com/godotengine/godot/releases).

```bash
# Abrir no editor
godot --path ~/workspace/rpg-fantasy-2d

# Rodar a cena de teste sem janela (3 segundos)
godot --headless --path ~/workspace/rpg-fantasy-2d --quit-after 180

# Rodar os testes (fórmulas, cena, combate, etapa 3, toque, etapas 4 e 5)
godot --headless --path ~/workspace/rpg-fantasy-2d -s res://scripts/core/test_foundation.gd
godot --headless --path ~/workspace/rpg-fantasy-2d -s res://scripts/core/test_scene.gd
godot --headless --path ~/workspace/rpg-fantasy-2d -s res://scripts/core/test_combat.gd
godot --headless --path ~/workspace/rpg-fantasy-2d -s res://scripts/core/test_stage3.gd
godot --headless --path ~/workspace/rpg-fantasy-2d -s res://scripts/core/test_touch.gd
godot --headless --path ~/workspace/rpg-fantasy-2d -s res://scripts/core/test_etapa4.gd
godot --headless --path ~/workspace/rpg-fantasy-2d -s res://scripts/core/test_etapa5.gd
```

### Versão web (celular)

A versão HTML5 está exportada em `exports/web/` (preset "Web" em
`export_presets.cfg`, sem suporte a threads, para funcionar no GitHub
Pages). Para publicar, basta hospedar o conteúdo de `exports/web/` num
servidor estático — o primeiro carregamento baixa ~36 MB (o motor Godot
em WebAssembly). Jogue com o celular na horizontal: os botões de toque
aparecem na tela. O save do jogo fica guardado no navegador. Os arquivos
de `exports/` não são versionados (o `.gitignore` já exclui a pasta).

## Controles

| Ação | Teclas | Toque (celular) |
|---|---|---|
| Mover | A / D ou ← / → | Botões ◀ ▶ no canto inferior esquerdo (segure) |
| Pular (segure para pular mais alto) | Espaço, W ou ↑ | Botão PULAR no canto inferior direito |
| Falar com o NPC / abrir a loja | E (perto do aldeão ou do comerciante) | Botão FALAR |
| Atacar | J ou Z | Botão ATK |
| Habilidade da classe | K ou X | Botão HAB |
| Usar poção de vida | Q | Botão POÇÃO |
| Mostrar/esconder atributos | C ou Tab | — |
| Tela de progressão (pontos e habilidades) | H | — |
| Diário de missões | L | — |
| Pausar | Esc ou P (reservado para a Etapa 4) | — |

Os botões de toque (`scripts/core/touch_controls.gd`) aparecem só em
aparelhos com tela de toque; no PC ficam escondidos. Cada botão aciona a
mesma ação de Input do teclado, então o jogo não precisa de lógica
separada para o toque. Na versão web, jogue com o celular na horizontal.

## Estrutura

```
scenes/    title (tela inicial), main (vila), forest (Floresta Antiga),
           mines (Minas Abandonadas), cave (Caverna dos Monstros, dungeon),
           city (Cidade Principal), player, coin, npc, slime, wolf, mushroom,
           boss_wolf, merchant, bat, skeleton, golem, spider, cave_boss
scripts/   core (Game, Main, Title, SpriteFactory, TouchControls, Evolution, testes)
           player (Player, PlayerStats)
           enemies (Enemy, Slime, Wolf, Mushroom, BossWolf, Bat, Skeleton,
                    Golem, Spider, CaveBoss, EnemyData, EnemySprites)
           combat (Combat, Projectile)
           systems (Coin, NPC, Goal, Merchant, Portal, DataLoader, SaveManager,
                    DamageNumber, Inventory, Equipment, Loot, Shop, Crafting,
                    Quests, ProgressionUI, ShopUI, QuestUI, Dungeon,
                    AudioManager, Achievements, Enhancement)
data/      attributes.json, classes.json, skills.json, skill_tree.json,
           items.json, monsters.json, enemies.json, loot_etapa4.json,
           quests.json, recipes.json, achievements.json
docs/      ARCHITECTURE.md, CHANGELOG.md
assets/    pixel art final (Etapa 4+)
```

Ver `docs/ARCHITECTURE.md` para o desenho dos sistemas e `docs/CHANGELOG.md`
para o que foi feito e o que falta.
