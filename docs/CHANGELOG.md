# Changelog — RPG 2D Fantasy (Eldoria)

## Etapas 4 e 5 — Evoluções, novas regiões, áudio, conquistas e aprimoramento (2026-12-07)

As Etapas 4 e 5 foram construídas **em paralelo**, em cópias isoladas
(`~/workspace/rpg-etapa4/` e `~/workspace/rpg-etapa5/`), e juntadas neste
merge no projeto principal. Arquivos compartilhados foram mesclados item
por item: `data/items.json` (31 itens da Etapa 5 + 9 do loot da Etapa 4 =
40 itens, loja com 16), `data/classes.json` e `data/skill_tree.json`
(Etapa 4: chave `evolucoes` e 12 → 22 habilidades),
`scripts/player/player_stats.gd` (Etapa 4: `evolution_id`,
`evolution_bonus`, `evolve_to`).

### Etapa 4 — Evoluções de classe, Minas, Caverna (dungeon) e Cidade Principal

- **Evoluções de classe** (`scripts/core/evolution.gd` +
  `data/classes.json` + `PlayerStats.evolve_to`): no nível 10, cada classe
  pode evoluir — Espadachim → Cavaleiro ou Templário, Mago → Mago Arcano,
  Arqueiro → Caçador, Gatuno → Assassino. A evolução aplica bônus de
  atributos e percentuais, desbloqueia de graça a habilidade assinatura
  (que vira a ativa) e enche vida/mana. Só uma evolução por personagem.
  `unlock_skill` passou a aceitar habilidades da classe evoluída. Salvo
  no save (`evolution_id`, `evolution_bonus`).
- **Habilidades das evoluções** (`data/skill_tree.json`, +10): Carga do
  Cavaleiro, Escudo Divino, Julgamento Sagrado, Aura Sagrada, Chuva
  Arcana, Foco Arcano, Flecha Perfurante, Rastreador, Lâmina Fantasma e
  Sombra Eterna.
- **Monstros novos** (`data/enemies.json` + `scripts/enemies/enemy_data.gd`):
  Morcego da Mina, Esqueleto Mineiro e Golem de Pedra (Minas); Morcego da
  Caverna, Aranha Venenosa e Esqueleto Guerreiro (Caverna); Guardião da
  Caverna (chefe da dungeon, vida 400, 300 XP + 150 ouro).
- **Minas Abandonadas** (`scenes/mines.tscn`), **Caverna dos Monstros**
  (`scenes/cave.tscn`, com o nó `Dungeon` em `scripts/systems/dungeon.gd`)
  e **Cidade Principal** (`scenes/city.tscn`, zona segura com a
  Comerciante Yara). Portais de entrada adicionados no merge:
  `PortalMines` na vila (1650,656) e `PortalCave` na floresta (2400,656).
- **Loot novo** (`data/loot_etapa4.json`, mesclado em `items.json`): 9
  itens — Asa de Morcego, Pedra Bruta, Núcleo de Pedra, Osso Antigo,
  Veneno de Aranha, Teia de Aranha, Espada Antiga, Coração de Pedra e
  Armadura do Guardião (Lendário).
- **Correção no merge**: `Combat.skill_damage` e `Player.use_skill`
  tratavam a Chuva Arcana (`mago_arcano`) como ataque físico e projétil
  de flecha; agora `mago` e `mago_arcano` usam poder mágico e projétil de
  bola de fogo. `Combat.skill_for_class` também mapeia as 5 classes
  evoluídas para suas habilidades assinatura.

### Etapa 5 — Áudio, conquistas, aprimoramento e economia

- **Áudio** (`scripts/systems/audio_manager.gd`): efeitos sonoros e
  música gerados por código (AudioStreamWAV sintetizado, 22050 Hz, 8
  bits), sem arquivos baixados. Efeitos: ataque, dano recebido, moeda,
  morte de monstro e subida de nível. Música: um loop por região (vila e
  floresta), com volume e mudo. Ligado no `Main`: `AudioManager` criado
  como filho, `set_music` por cena e `play_sfx` nos handlers de moeda,
  dano, morte e subida de nível.
- **Conquistas** (`scripts/systems/achievements.gd` +
  `data/achievements.json`): 7 conquistas com recompensa em XP/ouro
  (Caçador iniciante, Colecionador de moedas, Matador do Rei Lobo,
  Veterano, Herói de Aldoria, Primeira forja e Bolso cheio). Ligadas no
  `Main`: eventos de morte, moeda, chefe, nível, missão e ouro; o sinal
  `unlocked` mostra o aviso na tela e aplica a recompensa.
- **Aprimoramento** (`scripts/systems/enhancement.gd`): cada item
  equipável sobe até +5, gastando ouro e Pedras de Forja; cada nível soma
  +1 em cada atributo do bônus-base. O bônus extra é somado em
  `Main._apply_bonuses()`. Guardado no `Game.session_enhancement`, como
  os equipamentos, para sobreviver às trocas de região.
- **Economia**: `data/items.json` 20 → 31 itens (3 materiais novos e 8
  equipamentos, incluindo a Lâmina Sombria épica e o Amuleto do Rei Lobo
  lendário; loja com 16 itens) e `data/recipes.json` 3 → 12 receitas.
- **Save/load** (`scripts/systems/save_manager.gd`): `save_game()` aceita
  `achievements`, `enhancement` e `audio` (opcionais); novos
  `load_achievements()`, `load_enhancement()` e `load_audio()`. Saves
  antigos sem essas chaves carregam com os padrões. A tela de título
  zera/carrega conquistas e aprimoramento junto com o resto da sessão.

### Testado de verdade (no projeto principal, após o merge)

- Importação com `godot --headless --path . --import`: saída limpa, exit 0.
- `test_foundation.gd`: **34/34 PASS** · `test_scene.gd`: **12/12 PASS** ·
  `test_combat.gd`: **41/41 PASS** · `test_stage3.gd`: **85/85 PASS** ·
  `test_touch.gd`: **28/28 PASS** · `test_etapa4.gd`: **90/90 PASS** ·
  `test_etapa5.gd`: **49/49 PASS** — **339 testes, 0 falhas**.
- Tela de título (`--quit-after 180`): saída limpa, exit 0.

### Não feito (fica para as próximas etapas)

- Interface de evolução (botão na tela de progressão): a evolução hoje é
  por código (`stats.evolve_to`); os dados e testes estão prontos.
- Interface de aprimoramento (botão na loja ou no painel de progressão):
  o sistema e o bônus já funcionam, mas não há botão para aprimorar.
- Tela de lista de conquistas: os desbloqueios avisam na tela, mas não há
  painel para ver todas.
- Música por região só cobre vila/floresta; Minas, Caverna e Cidade usam
  o loop da floresta.
- Pixel art final (sprites continuam placeholders gerados por código).

## Versão web + controles de toque (2026-12-07)

Versão HTML5 do jogo para jogar no celular, com botões de toque na tela.
Exportada com Godot 4.3 (preset "Web", threads desligadas para funcionar
sem os cabeçalhos COOP/COEP do GitHub Pages). Arquivos em
`exports/web/` (não versionados; o `.gitignore` já exclui `exports/`).

### Criado

- **Controles de toque** (`scripts/core/touch_controls.gd`): botões grandes
  na tela — ◀ ▶ mover (segurar), PULAR, ATK, HAB, POÇÃO e FALAR — que
  acionam as mesmas ações de Input do teclado (`Input.action_press` /
  `Input.action_release`), sem lógica separada no jogo. Aparecem só em
  aparelhos com tela de toque (`DisplayServer.is_touchscreen_available()`);
  no PC ficam escondidos. O texto de ajuda do HUD muda para os botões
  quando há toque. Testes em `scripts/core/test_touch.gd`.
- **Exportação web** (`export_presets.cfg`): preset "Web" com
  `variant/thread_support=false`, `canvas_resize_policy=2` (adaptativo) e
  `html/focus_canvas_on_start=true`. Templates oficiais do Godot 4.3
  instalados em `~/.local/share/godot/export_templates/4.3.stable/`.
- **Testes** (`scripts/core/test_touch.gd`): 29 verificações — 7 botões com
  as ações certas, escondidos sem toque, `force_show()`, segurar/soltar
  acionando e liberando as ações, e montagem no HUD da cena principal.

### Testado de verdade

- Importação com `godot --headless --path . --import`: saída limpa, exit 0.
- `test_touch.gd`: **29/29 PASS**.
- `test_foundation.gd`: **34/34 PASS** (sem regressão).
- `test_scene.gd`: **12/12 PASS** (sem regressão).
- `test_combat.gd`: **41/41 PASS** (sem regressão).
- `test_stage3.gd`: **85/85 PASS** (sem regressão).
- Exportação web: `godot --headless --path . --export-release "Web"
  exports/web/index.html` — exit 0. Arquivos gerados: `index.html` (4.841 B),
  `index.js` (331.495 B), `index.wasm` (35.376.909 B, o motor Godot),
  `index.pck` (168.240 B, o jogo), `index.audio.worklet.js` e ícones — total
  ~36 MB. Servido localmente com `python3 -m http.server`: `index.html`,
  `index.js`, `index.wasm`, `index.pck` e `index.audio.worklet.js` todos com
  HTTP 200 e tamanhos conferidos. Sem threads (`variant/thread_support=false`),
  então não precisa dos cabeçalhos COOP/COEP — funciona no GitHub Pages.
  Não testado em navegador real com toque (só headless + curl); o primeiro
  carregamento no celular baixa ~36 MB.

## Etapa 3 — Progressão, equipamentos, economia, missões e Floresta Antiga (2026-12-07)

Progressão com pontos, árvore de habilidades, equipamentos com raridades,
loja e crafting, 3 missões com diário, e uma nova região com mini-chefe.
Enviado ao GitHub `andruzzx/eldoria-rpg` (branch main).

### Criado

- **Progressão** (`PlayerStats` + `data/skill_tree.json`): ao subir de nível
  o herói ganha 5 pontos de atributo e 1 ponto de habilidade. Tela de
  progressão (tecla H) para distribuir FOR/AGI/VIT/INT/DES/SOR e desbloquear
  habilidades. Árvore com 3 habilidades por classe (a inicial + 1 ativa +
  1 passiva), com pré-requisito de nível e custo em pontos: Espadachim
  "Golpe Firme" (2.5x ataque, nv 3) e "Postura Defensiva" (+15% de vida, nv
  2); Mago "Raio de Gelo" (2.5x poder mágico, nv 3) e "Mente Arcana" (+20%
  de mana, nv 2); Arqueiro "Tiro Certeiro" (3x ataque, nv 3) e "Mira
  Aguçada" (+10 de crítico, nv 2); Gatuno "Passo Sombrio" (3x ataque com
  +30 de crítico, nv 3) e "Agilidade Felina" (+2 AGI, nv 2). A habilidade
  desbloqueada vira a ativa do K; passivas entram no cálculo de vida/mana/
  crítico. Bônus de equipamento e passivas somam em `effective_attr()`.
- **Equipamentos** (`scripts/systems/equipment.gd` + `data/items.json`):
  armas, armaduras e acessórios com raridades Comum, Incomum, Raro, Épico e
  Lendário, cada um com bônus de atributos. Equipar/desequipar no painel de
  progressão; o item equipado sai do inventário e volta ao desequipar.
  Ex.: Espada de Ferro (+4 FOR, Comum), Espada do Guarda (+8 FOR, Raro),
  Adaga Sombria (+6 AGI, Épico), Túnica de Couro (+2 VIT), Amuleto da
  Floresta (+2 SOR, Lendário).
- **Drops** (`scripts/systems/loot.gd` + `data/monsters.json`): monstros com
  vida, dano, XP, ouro e tabela de drops por chance (sementeada nos testes).
  Slime Verde deixa Gosma de Slime (60%) e, raramente, Espada de Ferro
  (2%); Lobo Cinzento deixa Presa de Lobo e Cogumelo Brilhante; o chefe
  deixa Amuleto da Floresta (100%). O drop aparece como aviso na tela e
  entra no inventário; drops de missão atualizam o diário.
- **Economia** (`scripts/systems/shop.gd`, `crafting.gd`, `merchant.gd`):
  Comerciante Fenn na vila (perto da casa, em 720,656) — fale com E para
  abrir a loja com abas Comprar / Vender / Criar. Preços em `data/items.json`
  (campo `loja`), venda devolve metade do preço. Crafting em
  `data/recipes.json`: Espada de Ferro (3 Presas de Lobo), Poção de Vida x2
  (2 Gosmas + 1 Cogumelo Brilhante) e Amuleto da Floresta (2 Presas + 1
  Cogumelo). Materiais são consumidos; o resultado entra no inventário.
- **Missões** (`scripts/systems/quests.gd` + `data/quests.json` + diário com
  L): 3 missões — "Caça aos Slimes" (derrotar 3 slimes, 50 XP + 20 ouro),
  "Gosmas para Fenn" (coletar 3 Gosmas de Slime, 40 XP + 15 ouro + 1 poção)
  e "O Rei da Floresta" (derrotar o Rei Lobo, 200 XP + 100 ouro + Amuleto da
  Floresta). Estados disponível → ativa → pronta → concluída; o diário
  mostra ativas, disponíveis e concluídas, com botão de aceitar e de concluir
  quando pronta. Matar, coletar e derrotar o chefe atualizam o progresso
  automaticamente.
- **Mundo — Floresta Antiga** (`scenes/forest.tscn`): nova região conectada à
  vila por portais (`scripts/systems/portal.gd`): na vila, um portal azul em
  (2500,656) leva à floresta (surge em 120,656); na floresta, um portal em
  (60,656) volta à vila (surge em 2400,656). A floresta tem céu escuro, 5
  árvores, 5 plataformas, 6 moedas, 3 Lobos Cinzentos, 2 Cogumelos
  Venenosos e o mini-chefe **Rei Lobo** (vida 300, escala 1.6, coroa dourada)
  no fim. A bandeira de fim da vila mudou de 2480 para 2400 para não
  sobrepor o portal.
- **Monstros novos** (`data/monsters.json` + `wolf.gd`, `mushroom.gd`,
  `boss_wolf.gd`): Lobo Cinzento (vida 40, dano 8, patrulha 100), Cogumelo
  Venenoso (vida 30, dano 6, dá 15 XP) e Rei Lobo (vida 300, dano 15, dá
  150 XP + 80 ouro). Todos usam `Enemy.setup_from_data()` com os dados do
  JSON. Sprites procedurais novos no SpriteFactory (lobo, cogumelo, chefe
  com coroa, comerciante de manto roxo).
- **Interface nova**: painel de progressão (H), painel da loja (abre com E
  no comerciante) e diário de missões (L), todos montados em código como
  painéis do HUD; abrir um fecha os outros; enquanto abertos, o jogador
  não se move nem ataca (`Game.ui_open`). Aviso temporário na tela para
  drops e missões prontas. Ajuda de controles atualizada (H e L).
- **Salvamento ampliado**: `savegame.json` agora guarda também equipamentos,
  missões (estados e progresso), habilidades desbloqueadas/ativa e o
  inventário genérico; saves antigos carregam com valores padrão. Tela de
  título zera equipamentos e missões no Novo Jogo e carrega tudo no
  Continuar.
- **Testes** (`scripts/core/test_stage3.gd`): 85 verificações de progressão,
  equipamentos, economia, missões, drops, floresta/chefe, save/load com os
  novos dados e painéis.

### Testado de verdade

- Importação com `godot --headless --path . --import`: saída limpa, exit 0.
- `test_foundation.gd`: **34/34 PASS** (sem regressão).
- `test_scene.gd`: **12/12 PASS** (sem regressão).
- `test_combat.gd`: **41/41 PASS** (sem regressão).
- `test_stage3.gd`: **85/85 PASS** — subida para nv 2 (5 pontos de atributo,
  1 de habilidade), FOR 8→9 com ataque 20, Golpe Firme bloqueado no nv 2 e
  liberado no nv 3 com 52 de dano, Postura Defensiva com vida máx 155,
  Espada de Ferro equipada com ataque 29 e desequipada com volta para 21,
  Túnica de Couro com vida máx 184, compra (120 ouro) e venda (60 ouro),
  crafting de Poção de Vida x2 consumindo os materiais, missão dos slimes
  (3 mortes, 50 XP + 20 ouro), missão das gosmas (coleta, +1 poção),
  missão do Rei Lobo pronta ao derrotar o chefe, drops determinísticos
  (chance 1.0/0.0), floresta com chefe, 3 lobos, 2 cogumelos e portais nos
  dois sentidos, save/load preservando nível, habilidades, espada equipada,
  missões e poções, loja abrindo e fechando. Exit 0.
- Tela de título com 180 quadros (`--headless -s` com cena carregada):
  saída limpa, sem erros.

### Corrigido durante a etapa

- **Bandeira da vila**: o teste de cena falhava porque a bandeira mudou de
  2480 para 2400 (para abrir espaço para o portal); o teste teleportava o
  jogador para a posição antiga. Corrigido o teleporte para 2380.
- **Teste de combate flaky**: o drop de poção de 25% ao matar o slime
  tornava a contagem de poções do save/load aleatória. O teste agora guarda
  a contagem real após usar a poção e compara com ela.
- **Armadilha do harness headless**: um teste `-s` que referencia uma
  classe global (`Portal`) estaticamente faz o Godot compilar esse script
  no arranque, antes de registrar o autoload `Game`, e o script fica
  quebrado no resto da execução ("Identifier not found: Game"). O teste da
  Etapa 3 acessa `target_scene`/`spawn_position` por `get()` dinâmico, como
  os outros testes fazem. **No jogo isso não acontece**: quando a cena
  carrega, o autoload já existe. Documentado em `docs/ARCHITECTURE.md`.

### Não feito nesta etapa (vai para a Etapa 4)

- Evoluções de classe (Cavaleiro/Templário, Mago Arcano, Caçador, Assassino).
- Mais regiões (Minas, Caverna, Cidade Principal), dungeons e chefes.
- Aprimoramento de equipamentos e mais receitas/itens.
- Pixel art final (sprites continuam placeholders gerados por código; a
  Etapa 3 só adicionou lobo, cogumelo, chefe e comerciante procedurais).
- Exportação para Android/PC.

## Etapa 2 — Combate, classes e interface (2026-12-07)

Combate em tempo real, escolha de classe na tela de título e HUD de RPG.
Enviado ao GitHub `andruzzx/eldoria-rpg` (branch main).

### Criado

- **Combate em tempo real**: ataque básico do jogador (J ou Z) com alcance
  corpo a corpo à frente, consulta direta ao espaço físico
  (`Combat.query_enemies`), dano com números flutuantes na tela (branco
  normal, dourado com "!" no crítico) e animação de ataque do cavaleiro.
  Slime com vida: ao chegar a 0, morre, some e dá 10 de XP + 3 de ouro, com
  25% de chance de deixar uma poção de vida.
- **Dano por contato**: encostar no slime tira 5 de vida do jogador, com
  invulnerabilidade de 0,6 s (e piscada do sprite) para não levar vários
  golpes no mesmo toque. Morte do jogador restaura a vida/mana, volta ao
  spawn, mostra "Você morreu! Renascendo..." e salva o jogo.
- **Regras puras de combate** (`scripts/combat/combat.gd`): dano, crítico
  (base, ou base x2 no crítico), poder mágico (INT*2 + nível), dano de
  habilidade e mapeamento classe → habilidade. Sem nós de cena, testável
  sem abrir o jogo.
- **Classes** (`data/skills.json` + `PlayerStats.apply_class`): tela de
  título (`scenes/title.tscn`, agora a cena inicial do projeto) com nome do
  herói, escolha entre Espadachim, Mago, Arqueiro e Gatuno (atributos-base,
  descrição e habilidade mostrados) e botões Novo Jogo / Continuar (usa o
  save, quando existe). Cada classe dá 1 habilidade ativa com recarga:
  Espadachim "Golpe Poderoso" (2x ataque corpo a corpo, 10 MP, 4 s), Mago
  "Bola de Fogo" (projétil, 2x poder mágico, 12 MP, 3 s), Arqueiro "Flecha
  Dupla" (2 projéteis, 1x ataque cada, 8 MP, 3 s) e Gatuno "Golpe Furtivo"
  (2x ataque com +50 de crítico, 8 MP, 5 s). A habilidade aparece na HUD
  com o tempo de recarga; mana regenera 2/s.
- **Projéteis** (`scripts/combat/projectile.gd`): Area2D criada por código,
  com textura procedural de bola de fogo ou flecha (novas no SpriteFactory),
  velocidade 420, vida de 2 s; some ao atingir inimigo (causa o dano) ou o
  cenário. Não acerta o jogador.
- **Interface de RPG** (`Main._build_hud`): barras de vida (vermelha), mana
  (azul) e XP (dourada), nível, nome da habilidade com recarga, contador de
  poções, painel de atributos (FOR/AGI/VIT/INT/DES/SOR, ouro e pontos,
  abre/fecha com C ou Tab) e aviso de morte. Moedas e fim da demo continuam
  como na Etapa 1.
- **Inventário simples** (`scripts/systems/inventory.gd`): poções de vida
  (começa com 3, usa com Q), cura de 40% da vida máxima (mínimo 30), sem
  uso com vida cheia ou sem poção. Salvo junto no `savegame.json`.
- **Novos sinais no autoload Game**: `enemy_defeated`, `player_died`,
  `player_hurt`, `damage_dealt`, `stats_changed`, `potion_used`,
  `skill_used`; estado da sessão (`session_stats`, `session_inventory`).
- **Testes** (`scripts/core/test_combat.gd`): 41 verificações de combate e
  classes (ataque, morte de slime com XP/ouro, dano por contato, poção,
  habilidades e recarga, projétil, morte/respawn, save/load com classe e
  inventário, tela de título).

### Testado de verdade

- Importação com `godot --headless --path . --import`: saída limpa, exit 0.
- `test_foundation.gd`: **34/34 PASS** (sem regressão).
- `test_scene.gd`: **12/12 PASS** (sem regressão).
- `test_combat.gd`: **41/41 PASS** — HUD com vida máx 130 (Espadachim VIT 8),
  ataque de 17 de dano no slime, número de dano na cena, morte do slime com
  +10 XP e +3 ouro, dano por contato, poção curando até a vida cheia (3→2),
  Mago com INT 9 / vida 90 / mana 92, Bola de Fogo com 38 de dano, Flecha
  Dupla com 11 por flecha, Golpe Furtivo com 22, habilidade custando 12 de MP
  com recarga e projétil na cena, morte com respawn e aviso, save/load
  preservando classe Mago, INT 9, XP 10, ouro 3 e 2 poções, tela de título
  com 4 botões de classe e Novo Jogo. Exit 0.
- Cena inicial (tela de título) com `--headless --quit-after 180`: saída
  limpa, exit 0, sem erros.

### Corrigido durante a etapa

- Primeira rodada do teste de combate falhou em 1 de 41: o número de dano
  não aparecia na contagem do teste porque o nó criado com
  `DamageNumber.new()` não recebe o nome da classe automaticamente.
  Corrigido nomeando o nó explicitamente no Main.
- Erro de script na tela de título (`_desc_label` nulo): a descrição da
  classe era atualizada antes do rótulo existir. Corrigido reordenando o
  `_ready` do título.

### Não feito nesta etapa (vai para a Etapa 3)

- Árvore de habilidades, evoluções de classe e pontos de atributo/habilidade.
- Armas, armaduras, acessórios, raridades, loja, crafting e economia.
- Missões, diário de missões e novas regiões (Floresta Antiga, Minas, etc.).
- Dungeons, chefes e monstros novos (só o Slime Verde existe).
- Pixel art final (sprites continuam placeholders gerados por código).
- Exportação para Android/PC.

## Etapa 1 — Fundação (2026-12-07)

Fundação jogável do projeto Godot 4.3. Enviada ao GitHub `andruzzx/eldoria-rpg`
(branch main, commit `86033abbc00fbf815981018163c375dec9caf575`).

### Criado

- **Projeto Godot 4.3** (`project.godot`): janela 1280x720, stretch `canvas_items`,
  pixel art com filtro nearest, gravidade 2D 980, 60 ticks/s de física.
  Ações de entrada: `move_left` (A / ←), `move_right` (D / →), `jump`
  (Espaço / W / ↑), `interact` (E), `pause` (Esc / P).
- **Autoload `Game`** (`scripts/core/game.gd`): sinais `coin_collected`,
  `goal_reached`, `player_fell`; constantes do mundo (2560x720) e versão do save.
- **Jogador** (`scripts/player/player.gd`, `scenes/player.tscn`): `CharacterBody2D`
  com movimento lateral, aceleração/fricção, pulo com altura variável (cortar o
  pulo ao soltar o botão), coyote time (0,10 s), jump buffer (0,10 s), colisões,
  câmera que segue com suavização e limites do mapa, respawn ao cair no buraco.
- **Animações básicas**: `SpriteFactory` gera por código as texturas do cavaleiro
  (túnica branca, cruz vermelha, elmo e espada) com poses idle, corrida (2 quadros)
  e pulo. Placeholder documentado — a pixel art final virá depois.
- **Cenário de teste** (`scenes/main.tscn`): mundo de 2560x720 com céu, sol,
  nuvens, colinas, chão com um buraco, 7 plataformas, casa, placa "Vila de
  Aldoria", NPC, 11 moedas, 2 slimes e bandeira de fim da demo. HUD com contador
  de moedas, ajuda de controles e mensagem de fim.
- **NPC de exemplo** (`scripts/systems/npc.gd`): parado, com diálogo em 3 linhas,
  ativado com E quando o jogador está perto.
- **Moedas coletáveis** (`scripts/systems/coin.gd`): `Area2D` que some ao toque e
  atualiza o contador no HUD.
- **Inimigos — base** (`scripts/enemies/enemy.gd`, `slime.gd`): classe base com
  vida, velocidade, dano, recompensa de XP, `take_damage` e `die`; Slime Verde
  patrulha de um lado para o outro. Sem ataque ao jogador nesta etapa.
- **Progressão — estrutura** (`scripts/player/player_stats.gd`): Resource com
  nível, nível de classe, XP, pontos de atributo/habilidade, atributos
  FOR/AGI/VIT/INT/DES/SOR, vida/mana/ouro e fórmulas documentadas:
  XP `100 * nível ^ 1.5`, HP `50 + VIT*10 + (nível-1)*5`, MP `20 + INT*8 +
  (nível-1)*2`, dano `FOR*2 + nível`, crítico `5 + SOR*0.5 + DES*0.2`.
- **Dados** (`data/attributes.json`, `data/classes.json`): atributos e as 4
  classes iniciais (Espadachim, Mago, Arqueiro, Gatuno) com atributos-base,
  crescimento, arma inicial, habilidades iniciais e evoluções futuras
  (Cavaleiro/Templário, Mago Arcano/Sábio, Caçador, Assassino).
- **Carregamento de dados** (`scripts/systems/data_loader.gd`): lê e valida os
  JSONs, com cache.
- **Salvamento** (`scripts/systems/save_manager.gd`): save/load em JSON
  (`user://savegame.json`) com `save_version`, aviso de versão diferente e
  tratamento de save corrompido. Ainda sem tela de título (Etapa 2).
- **Documentação**: `docs/ARCHITECTURE.md` (módulos, fluxo de dados, decisões,
  preparação para multiplayer) e este changelog.
- **Testes** (`scripts/core/test_foundation.gd` e `test_scene.gd`): 46
  verificações automatizadas (34 de fórmulas/dados/save/sprites/Input Map +
  12 de cena: andar, correr, pular, coletar moeda, HUD, respawn e fim da demo).

### Testado de verdade

- Godot 4.3.stable oficial baixado de github.com/godotengine/godot/releases e
  instalado em `~/workspace/tools/godot/godot` (`--version` confirma
  `4.3.stable.official.77dcf97d8`).
- Importação do projeto com `godot --headless --path . --import`: saída limpa,
  exit 0, sem erros.
- `test_foundation.gd` com `--headless -s`: **34/34 PASS** (fórmulas de
  progressão, subida de nível, validação dos JSONs, save/load com ida e volta,
  sprites procedurais, Input Map). Exit 0.
- `test_scene.gd` com `--headless -s`: **12/12 PASS** — jogador no chão, câmera
  atual, 11 moedas e 2 slimes na cena, HUD em "Moedas: 0", andar para a direita
  com animação de corrida, pulo tirando o jogador do chão, coleta de moeda
  (Game.coins == 1 e HUD "Moedas: 1"), queda no buraco com volta ao spawn e
  chegada na bandeira mostrando a mensagem de fim. Exit 0.
- Cena principal com `--headless --quit-after 180` (180 quadros): saída limpa,
  exit 0, sem erros.

### Limitação conhecida (não é bug do jogo)

- `godot --headless --check-only --script` falha em 4 scripts (`main.gd`,
  `player.gd`, `coin.gd`, `goal.gd`) com "Identifier not found: Game". Isso
  acontece porque o modo `--check-only` compila o script isolado, sem registrar
  os autoloads do projeto. No editor e ao rodar o jogo, o autoload `Game` existe
  e esses scripts compilam e funcionam — comprovado pela importação, pelo teste
  de cena (12/12) e pela rodada da cena principal, todos sem erros. Os outros
  8 scripts passam no `--check-only`.

### Resultados dos testes

- `test_foundation.gd`: 34/34 PASS (ver acima).
- `test_scene.gd`: 12/12 PASS (ver acima).
- Cena principal (`--quit-after 180`): sem erros, exit 0.

### Não feito nesta etapa (vai para a Etapa 2)

- Combate (ataque, habilidades, dano ao jogador, morte de monstros com recompensa).
- Criação/seleção de classe e tela de título.
- Inventário, equipamentos, loja, crafting e economia.
- Interface de RPG (barras de vida/mana, atributos, mapa, diário de missões).
- Dungeons, chefes, missões e novas regiões.
- Pixel art final (sprites atuais são placeholders gerados por código).
- Exportação para Android/PC.
