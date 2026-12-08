# Changelog — RPG 2D Fantasy (Eldoria)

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
