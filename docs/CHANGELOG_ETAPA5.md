# Changelog — Etapa 5 (áudio, conquistas, aprimoramento, economia)

Trabalho feito em cópia isolada (`~/workspace/rpg-etapa5/`, base Etapa 3,
commit `145694a749d3c46ec8eb68c207fc881fc0031221`), em paralelo com a
Etapa 4. **Nenhum push ao GitHub foi feito nesta etapa** — ver a lista de
arquivos e as notas de integração no fim deste documento.

## Criado

- **Áudio** (`scripts/systems/audio_manager.gd`, novo): efeitos sonoros e
  música gerados por código (AudioStreamWAV sintetizado, 22050 Hz, 8 bits),
  sem nenhum arquivo de áudio baixado. Efeitos: ataque, dano recebido,
  moeda coletada, morte de monstro e subida de nível. Música: um loop por
  região (vila e floresta), com volume (0.0–1.0) e mudo, e persistência
  das configurações (`to_dict`/`from_dict`). `play_sfx(id)` devolve false
  para id desconhecido; `set_music("vila"|"floresta")` troca o loop.
- **Conquistas** (`scripts/systems/achievements.gd` + `data/achievements.json`,
  novos): 7 conquistas — Caçador iniciante (10 mortes), Colecionador de
  moedas (50), Matador do Rei Lobo, Veterano (nível 5), Herói de Aldoria
  (3 missões), Primeira forja (aprimorar) e Bolso cheio (500 de ouro) —
  cada uma com recompensa em XP/ouro. Desbloqueio por eventos
  (`on_enemy_killed`, `on_coin_collected`, `on_boss_defeated`,
  `on_level_changed`, `on_quest_completed`, `on_enhanced`,
  `on_gold_changed`), sinal `unlocked(id)` e fila de avisos
  (`drain_newly_unlocked()`), com save/load (`to_dict`/`from_dict`) e
  validação do JSON (`validate_data`).
- **Aprimoramento** (`scripts/systems/enhancement.gd`, novo): cada item
  equipável sobe até +5, gastando ouro (20% do preço de compra × nível)
  e Pedras de Forja (nível + 1 por aprimoramento). Cada nível soma +1 em
  cada atributo do bônus-base do item. `bonus_for_equipment()` soma o
  bônus extra de tudo que está equipado; `cost_for()`/`can_enhance()`/
  `enhance()` validam ouro, materiais e nível máximo. Save/load por
  `to_dict`/`from_dict`.

## Economia — novos itens e receitas

- **Itens** (`data/items.json`, 20 → 31): 3 materiais (Pedra de Forja,
  Essência Arcana, Lingote de Aço) e 8 equipamentos — Espada do Lobo,
  Elmo do Guardião, Capa da Floresta, Colar do Caçador, Cajado da
  Tempestade, Lâmina Sombria (épico), Armadura de Placas (épico) e
  Amuleto do Rei Lobo (lendário). Loja passa de 10 para 16 itens.
- **Receitas** (`data/recipes.json`, 3 → 12): Espada do Lobo, Elmo do
  Guardião, Capa da Floresta, Colar do Caçador, Cajado da Tempestade,
  Lâmina Sombria, Pedra de Forja (x2), Essência Arcana e Lingote de Aço.
  Todas usam apenas materiais já existentes ou os 3 novos; todas passam
  pelo `Crafting` existente sem nenhuma mudança nele.

## Testes

- **Novo** (`scripts/core/test_etapa5.gd`): **49/49 PASS** — validação dos
  JSONs, 5 efeitos + música por região + volume/mudo, todos os 7
  desbloqueios de conquista (incluindo os limites 9/10, 49/50, nv 4/5),
  recompensas, save/load de conquistas e de aprimoramento, custos e
  consumo do aprimoramento, nível máximo +5, bônus de equipamento
  equipado, e as novas receitas no crafting existente.
- **Regressão (na cópia)**: `test_foundation.gd` 34/34, `test_scene.gd`
  12/12, `test_combat.gd` 41/41, `test_stage3.gd` 85/85, `test_touch.gd`
  28/28 (o changelog anterior dizia 29; o projeto original também dá 28
  hoje — contagem anterior errada em 1, não regressão). Importação limpa,
  exit 0; cena de título 180 quadros sem erro.
- Um teste falhou durante o desenvolvimento (expectativa errada: 10 mortes
  em vez de 11, por uma morte extra no próprio teste) e foi corrigido no
  teste, não no código.

## Arquivos criados / alterados (lista exata para o merge)

Criados:
- `scripts/systems/audio_manager.gd`
- `scripts/systems/achievements.gd`
- `scripts/systems/enhancement.gd`
- `data/achievements.json`
- `scripts/core/test_etapa5.gd`
- `docs/CHANGELOG_ETAPA5.md` (este arquivo)

Alterados:
- `data/items.json` (11 itens novos + 6 entradas novas na loja)
- `data/recipes.json` (9 receitas novas)

Nada mais foi tocado. A pasta `.godot/` foi recriada pelo `--import` dentro
da cópia e NÃO deve ser copiada no merge.

## Notas de integração (para o merge com a Etapa 4)

Nenhum arquivo compartilhado foi editado aqui. Para ligar os sistemas
novos ao jogo, no projeto principal:

1. **Áudio** — em `scripts/core/main.gd`, no `_ready()`, depois de
   `_apply_bonuses()`:
   ```gdscript
   var audio := AudioManager.new()
   audio.name = "AudioManager"
   add_child(audio)
   audio.set_music("vila" if scene_file_path.ends_with("main.tscn") else "floresta")
   ```
   E nos handlers existentes: `_on_coin_collected` → `audio.play_sfx("moeda")`;
   `_on_damage_dealt` → `audio.play_sfx("ataque")`; `_on_player_died` →
   `audio.play_sfx("dano")`; `_on_enemy_defeated` → `audio.play_sfx("morte_monstro")`
   e, quando `stats.level > old_level`, `audio.play_sfx("subiu_nivel")`.
   Configurações: carregar com `AudioManager.from_dict(save.get("audio", {}))`.
2. **Conquistas** — em `main.gd`, criar `Achievements.new()` como filho e
   conectar `unlocked` a um aviso na tela (reaproveitar `_show_notice`):
   chamar `on_enemy_killed` em `_on_enemy_killed`, `on_coin_collected` em
   `_on_coin_collected`, `on_boss_defeated` em `_on_boss_defeated`,
   `on_level_changed` em `_on_enemy_defeated` (quando subir de nível),
   `on_quest_completed` em `_on_quest_complete_requested` (com o total de
   missões concluídas), `on_enhanced` quando o aprimoramento for aplicado
   e `on_gold_changed` quando o ouro mudar. Aplicar a recompensa com
   `reward_for(id)`: `stats.gain_xp(recompensa.xp)` e `stats.gold += recompensa.ouro`.
3. **Aprimoramento** — em `main.gd`, em `_apply_bonuses()`, depois da linha
   `stats.equipment_bonus = equipment.bonus(DataLoader.items())`, somar o
   bônus extra:
   ```gdscript
   var extra: Dictionary = enhancement.bonus_for_equipment(equipment, DataLoader.items())
   for attr in extra:
       stats.equipment_bonus[attr] = int(stats.equipment_bonus.get(attr, 0)) + int(extra[attr])
   ```
   onde `enhancement` é um `Enhancement.new()` guardado no Main (e no
   `Game.session_enhancement`, como `session_equipment`). A interface de
   aprimorar (botão na loja ou no painel de progressão) chama
   `enhancement.enhance(item_id, inventory, stats, DataLoader.items(), owned)`
   e depois `_apply_bonuses()` + `_save()`.
4. **Save/load** — em `scripts/systems/save_manager.gd`, aceitar parâmetros
   opcionais `achievements: Achievements = null` e
   `enhancement: Enhancement = null` (e `audio: AudioManager = null`) em
   `save_game()`, gravando `data["achievements"]`, `data["enhancement"]` e
   `data["audio"]`; e criar `load_achievements()` /
   `load_enhancement()` no mesmo padrão de `load_quests()`, com
   `from_dict` quando a chave existir. Saves antigos sem essas chaves
   carregam com os padrões (nenhuma conquista, nenhum aprimoramento).
5. **Atenção ao merge com a Etapa 4**: `data/items.json` e
   `data/recipes.json` podem ter sido alterados pela Etapa 4 também —
   juntar item por item / receita por receita, sem sobrescrever o arquivo
   inteiro. `DataLoader` não foi alterado aqui; se a Etapa 4 adicionar
   `achievements()` ao DataLoader, preferir a versão dela e remover o
   `Achievements.load_data()` direto.

## Limitações

- Áudio testado só em headless (driver de áudio dummy): os sons são
  gerados e os players tocam sem erro, mas ninguém ouviu o resultado num
  navegador ou no editor — os timbres podem precisar de ajuste.
- As telas de conquistas e de aprimoramento (interface) não foram criadas:
  os sistemas existem e funcionam, mas precisam da integração acima (itens
  1–3) para aparecer no jogo.
- A música é um loop simples de 8 s por região; não há variação por
  combate/chefe.
