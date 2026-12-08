# Changelog — RPG 2D Fantasy (Eldoria)

## Etapa 1 — Fundação (2026-12-07)

Fundação jogável do projeto Godot 4.3. Repositório GitHub `andruzzx/eldoria-rpg`
criado (privado, vazio); esta etapa **não** foi enviada ao GitHub — fica local em
`~/workspace/rpg-fantasy-2d/` até a decisão de push.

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
- Push para o GitHub (aguardando decisão).
