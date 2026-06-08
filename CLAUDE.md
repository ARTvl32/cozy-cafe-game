# Cozy Café — CLAUDE.md

## Visão Geral

**Título:** Cozy Café  
**Gênero:** Simulação / Gerenciamento Casual — 2D, PC (Windows)  
**Engine:** Godot 4 (GDScript)  
**Versão GDD:** 1.0 (Março 2026) — ICEV, Disciplina: Desenvolvimento de Jogos

**Elevator Pitch:** Um jovem barista abre seu café em Tóquio e conquista os clientes do bairro preparando drinks perfeitos ao som de lo-fi japonês.

---

## Equipe

| Integrante | Responsabilidade |
|---|---|
| José Arthur Vieira Lima | Lógica de gameplay (sistema de pedidos e fila) |
| Sean Victor Machado de Moraes | Transições de cena, HUD e sistema de reputação |
| Guilherme Dantas | Arte: sprites de clientes, ingredientes e cenário |
| Charles Lucas | Narrativa, textos e design de personagens |
| João Pedro Félix | Level design, balanceamento e build final |

---

## Stack e Ferramentas

- **Engine:** Godot 4 / GDScript
- **Arte:** Figma / Adobe Illustrator → exportar SVG ou PNG em alta resolução
- **Áudio:** Audacity para edição; assets de freesound.org / OpenGameArt (licença CC)
- **Versionamento:** Git + GitHub
- **Gestão:** Trello

---

## Arquitetura do Jogo

### Telas (Cenas Godot)

```
MenuPrincipal     → Jogar / Créditos / Sair — música lo-fi de fundo
SelecaoDeFase     → Grade de dias; dias concluídos exibem nota recebida
Gameplay          → Cena principal (balcão + HUD + fila de clientes)
TelaDeVitoria     → Resumo do dia: moedas, reputação final, item desbloqueado
TelaDeGameOver    → Mensagem de cliente insatisfeito; Tentar Novamente / Menu Principal
Creditos          → Lista da equipe com estética do café
```

### HUD (3 Zonas)

- **Superior:** Barra de reputação (corações/estrelas) + contador de moedas + timer do expediente
- **Central (Balcão):** Área de preparo — ingredientes clicáveis nas prateleiras
- **Inferior (Fila):** Clientes enfileirados com balão de pedido e timer individual acima de cada um

---

## Mecânicas Principais

### Controles

| Ação | Controle |
|---|---|
| Selecionar ingrediente / item | Clique esquerdo do mouse |
| Confirmar preparo / servir pedido | Clique esquerdo no balcão |
| Cancelar ação atual | Clique direito do mouse |
| Pausar o jogo | ESC |
| Navegar pelo menu | Mouse |

### Sistemas

**Sistema de Pedidos**
- Cliente exibe balão com o pedido (ex: matcha latte + dorayaki)
- Jogador clica nos ingredientes na ordem correta para preparar
- Acerto → animação de preparo + som de aprovação + reputação sobe + moedas

**Sistema de Reputação**
- Barra visível na HUD
- Acertos aumentam; erros e demoras reduzem
- Vitória: reputação ≥ 70% ao fim do expediente
- Game Over: reputação zera por erros consecutivos ou timers esgotados

**Sistema de Pontuação (Moedas)**
- Cada pedido bem-sucedido gera moedas
- Moedas gastas entre os dias para desbloquear novos itens no menu

**Fila de Clientes**
- Timer visual acima de cada cliente
- Timer esgotado = cliente insatisfeito → perde reputação

---

## Game Loop

### Micro Loop (~10 segundos por ciclo)

```
ENTRADA       → Jogador lê o pedido do cliente e clica no ingrediente correto
PROCESSAMENTO → Sistema verifica a sequência (acerto ou erro)
FEEDBACK      → Animação de preparo + som; reputação sobe ou desce
CONCLUSÃO     → Drink entregue; moedas adicionadas ao contador da HUD
```

**Exemplo:** Ver pedido (matcha + mochi) → Clicar matcha → Clicar mochi → Servir → Cliente sorri + +15 moedas + reputação sobe.

### Macro Loop (progressão entre dias)

1. Completar pedidos → ganhar moedas e reputação
2. Encerrar o dia com nota alta → desbloquear novo item do cardápio / novo cliente regular
3. Gastar moedas entre os dias para adicionar drinks mais complexos ao menu
4. Cada fase/dia: fila cresce, timers ficam mais curtos, pedidos têm mais ingredientes

---

## Level Design — Progressão de Dificuldade

| Momento | Fase/Dia | Desafio |
|---|---|---|
| Apresentação | Dia 1 | Clientes simples, pedidos de 1 ingrediente, timer longo — fase tutorial |
| Teste | Dias 2–3 | 2–3 clientes, pedidos de 2 ingredientes, timer moderado, clientes impacientes |
| Clímax | Hora Rush (Dia 4+) | 6+ clientes simultâneos, pedidos de 3 ingredientes, cliente VIP exigente como mini-boss |

---

## Narrativa

**Protagonista — Kaito:** Jovem barista de 22 anos que herda da avó um pequeno café em Shimokitazawa, Tóquio. Reabriu o local honrando a memória da avó; sua motivação é manter o legado vivo.

**Clientes Regulares:**
- **Hana** — Estudante universitária, matcha latte toda manhã. Ansiosa mas carinhosa.
- **Sr. Tanaka** — Idoso aposentado, chá preto, conta histórias do bairro antigo.
- **Yuki** — Designer freelancer que trabalha no café o dia todo. Pedidos elaborados, gorjetas generosas.

**Cenário:** Shimokitazawa — bairro boêmio com livrarias, cafés independentes e cultura jovem. Interior: madeira clara + papel shoji + plantas + iluminação LED quente + menu digital. Exterior: rua movimentada com estações de trem, guarda-chuvas coloridos e flores de sakura.

---

## Direção de Arte

- **Estilo:** Vetorial/cartoon, paleta quente e suave inspirada no Japão moderno
- **Cores predominantes:** Rosa sakura, bege washi, verde matcha, vermelho torii
- **Personagens:** Traços simples e expressivos, sem contorno muito pesado
- **Cenário:** Parallax leve — fundo (rua de Tóquio) / camada intermediária (janelas do café) / camada frontal (balcão)
- **Referências visuais:** Coffee Talk, Spiritfarer, ilustrações 'slice of life' de cafés japoneses, papelaria Hobonichi/Midori
- **Fonte:** Rounded sans-serif para menus e HUD

**Áudio:**
- Trilha: Lo-Fi Hip Hop / Jazz japonês — calmo, não cansa em loop longo
- SFX: café sendo preparado, xícara na mesa, sino de entrada de cliente, caixa registradora, chuva suave de fundo
- Fonte de assets: freesound.org, OpenGameArt (obrigatório licença CC)

---

## Cronograma (3 Semanas)

| Semana | Foco | Entregas |
|---|---|---|
| Semana 1 — Estrutura | Programação base | Cena de gameplay funcional, sistema de clique e preparo, HUD básica, fila de clientes |
| Semana 2 — Conteúdo | Arte + Mecânicas | Sprites de clientes e ingredientes, sistema de reputação e moedas, Menu Principal e telas de resultado |
| Semana 3 — Polimento | Integração + Build | Áudio integrado, balanceamento de dificuldade, testes e correção de bugs, build executável |

---

## Desafios Técnicos Conhecidos

1. **Múltiplos clientes simultâneos com timers independentes** → resolver com nodes filhos e sinais no Godot
2. **Balanceamento de dificuldade** → iterar nos testes da Semana 3
3. **Arte vetorial do Figma no Godot** → usar SVG ou PNG em alta resolução para evitar perda de qualidade

---

## Convenções de Código (GDScript)

- Nome de cenas: `PascalCase` (ex: `MenuPrincipal.tscn`, `TelaDeVitoria.tscn`)
- Scripts: `snake_case.gd` (ex: `order_system.gd`, `reputation_bar.gd`)
- Sinais: `snake_case` descritivo (ex: `order_completed`, `timer_expired`, `reputation_changed`)
- Nodes de UI: prefixo de tipo (ex: `LabelNomeCliente`, `ButtonServirPedido`)
- Constantes de balanceamento centralizadas em `globals/game_config.gd`

---

## Implementações Pendentes — Passo a Passo

Cada item abaixo é autônomo: pode ser implementado por um membro diferente da equipe ou entregue em commits separados. Siga a ordem para evitar dependências quebradas.

---

### ITEM 1 — BUG: `game_over` nunca emitido em `reputation_bar.gd`

**Arquivo:** `cozy_cafe/scripts/reputation_bar.gd`

**Problema:** A função `lose()` (linha 73) reduz `value` até 0.0 com `maxf`, mas nunca emite o sinal `game_over`. O sinal está declarado na linha 5 e conectado em `gameplay.gd` linha 66, mas a derrota por reputação jamais dispara.

**Passo 1 — Editar `lose()` em `reputation_bar.gd`:**

Localizar o bloco:
```gdscript
func lose(amount: float) -> void:
    value = maxf(value - amount, 0.0)
    _shake = 1.0
    _flash_color = GameConfig.COLOR_TORII
    _flash_t = 1.0
    reputation_changed.emit(value, max_value)
```

Substituir por:
```gdscript
func lose(amount: float) -> void:
    value = maxf(value - amount, 0.0)
    _shake = 1.0
    _flash_color = GameConfig.COLOR_TORII
    _flash_t = 1.0
    reputation_changed.emit(value, max_value)
    if value <= 0.0:
        game_over.emit()
```

**Verificação:** No Godot, rodar o Dia 1 e errar ingredientes consecutivamente até a barra zerar. A cena deve mudar para `TelaDeGameOver.tscn` após ~1.2 s (o `create_timer` já existente em `gameplay.gd:205`).

---

### ITEM 2 — BUG: "Tentar Novamente" leva ao Tutorial em vez de Gameplay

**Arquivo:** `cozy_cafe/scripts/tela_game_over.gd`

**Problema:** Linha 59 dentro de `_btn_pressed()` manda o jogador para `Tutorial.tscn`, obrigando-o a rever 2–4 slides antes de jogar novamente.

**Passo 1 — Alterar o destino em `_btn_pressed()`:**

Localizar:
```gdscript
"Tentar Novamente":
    get_tree().change_scene_to_file("res://scenes/Tutorial.tscn")
```

Substituir por:
```gdscript
"Tentar Novamente":
    get_tree().change_scene_to_file("res://scenes/Gameplay.tscn")
```

**Nota:** `GameState.current_day` já guarda o índice do dia que estava sendo jogado, então o `Gameplay.tscn` carrega o dia correto automaticamente (ver `gameplay.gd:33`).

**Verificação:** Perder uma partida e clicar "Tentar Novamente" deve iniciar o mesmo dia instantaneamente, sem tutorial.

---

### ITEM 3 — FEATURE: `save()` e `load()` em `game_state.gd`

**Arquivo:** `cozy_cafe/scripts/globals/game_state.gd`

**O que persiste:** `coins`, `unlocked_days`, `day_results`. `current_day` é estado de sessão e **não** deve ser salvo.

**Passo 1 — Adicionar constante de caminho e `_ready()` no topo do arquivo:**

Após as declarações de sinais (linha 3), adicionar:
```gdscript
const SAVE_PATH := "user://cozy_cafe_save.json"

func _ready() -> void:
    load_game()
```

**Passo 2 — Adicionar `save_game()` ao final do arquivo:**
```gdscript
func save_game() -> void:
    var data := {
        "coins": coins,
        "unlocked_days": unlocked_days,
        "day_results": day_results,
    }
    var file := FileAccess.open(SAVE_PATH, FileAccess.WRITE)
    if file:
        file.store_string(JSON.stringify(data))
        file.close()
```

**Passo 3 — Adicionar `load_game()` ao final do arquivo:**
```gdscript
func load_game() -> void:
    if not FileAccess.file_exists(SAVE_PATH):
        return
    var file := FileAccess.open(SAVE_PATH, FileAccess.READ)
    if not file:
        return
    var parsed: Variant = JSON.parse_string(file.get_as_text())
    file.close()
    if not parsed is Dictionary:
        return
    coins         = int(parsed.get("coins", 0))
    unlocked_days = int(parsed.get("unlocked_days", 1))
    day_results   = parsed.get("day_results", [])
    coins_changed.emit(coins)
```

**Passo 4 — Chamar `save_game()` no final de `complete_day()`:**

Localizar o final de `complete_day()` (linha 22, `coins_changed.emit(coins)`). Adicionar logo após:
```gdscript
    coins_changed.emit(coins)
    save_game()
```

**Passo 5 — Atualizar `reset()` para apagar o save (útil para "Novo Jogo"):**

Ao final de `reset()` (linha 33), adicionar:
```gdscript
    if FileAccess.file_exists(SAVE_PATH):
        DirAccess.remove_absolute(SAVE_PATH)
```

**Verificação:** Completar o Dia 1, fechar o jogo, reabrir. O botão do Dia 2 deve estar desbloqueado e as moedas preservadas em `SelecaoDeFase.tscn`.

---

### ITEM 4 — FEATURE: Função real para as moedas — Loja de Melhorias

**Contexto do GDD:** "Moedas gastas entre os dias para desbloquear novos itens no menu / desbloquear melhorias."

**Design escolhido:** Loja de boosts consumíveis, acessível na tela de seleção de fase. Cada boost dura apenas o próximo expediente e é consumido ao entrar em Gameplay.

#### 4A — Adicionar estado de boosts em `game_state.gd`

Após a declaração de `unlocked_days` (linha 9), adicionar:
```gdscript
var active_boosts: Dictionary = {
    "extra_rep": 0.0,      # reputação inicial adicional (pontos)
    "extra_timer": 0.0,    # segundos extras no timer de cada cliente
    "extra_duration": 0.0, # segundos extras no expediente
}
```

Adicionar ao final do arquivo:
```gdscript
func purchase_boost(boost_key: String, cost: int) -> bool:
    if coins < cost:
        return false
    coins -= cost
    active_boosts[boost_key] = active_boosts.get(boost_key, 0.0) + _boost_value(boost_key)
    coins_changed.emit(coins)
    save_game()
    return true

func consume_boosts() -> Dictionary:
    var b := active_boosts.duplicate()
    active_boosts = {"extra_rep": 0.0, "extra_timer": 0.0, "extra_duration": 0.0}
    return b

func _boost_value(key: String) -> float:
    match key:
        "extra_rep":      return 10.0
        "extra_timer":    return 6.0
        "extra_duration": return 15.0
    return 0.0
```

Garantir que `active_boosts` seja incluído no `save_game()` e `load_game()` (ITEM 3).

#### 4B — Criar `cozy_cafe/scripts/loja.gd`

```gdscript
extends Node2D

const ITEMS := [
    {
        "key":   "extra_rep",
        "nome":  "Café da Sorte",
        "desc":  "+10 de Reputação inicial\nno próximo expediente",
        "preco": 30,
        "cor":   Color(0.45, 0.70, 0.40),   # matcha
    },
    {
        "key":   "extra_timer",
        "nome":  "Clientes Pacientes",
        "desc":  "+6s no timer de cada\ncliente no próximo expediente",
        "preco": 25,
        "cor":   Color(1.00, 0.85, 0.30),   # gold
    },
    {
        "key":   "extra_duration",
        "nome":  "Expediente Longo",
        "desc":  "+15s no tempo total\ndo próximo expediente",
        "preco": 20,
        "cor":   Color(0.72, 0.52, 0.32),   # wood
    },
]

var _feedback_msg: String = ""
var _feedback_t: float = 0.0
var _time: float = 0.0

func _ready() -> void:
    _build_buttons()
    _build_back_button()

func _build_buttons() -> void:
    for i in ITEMS.size():
        var item: Dictionary = ITEMS[i]
        var btn := Button.new()
        btn.text = "Comprar  (%d ¥)" % item["preco"]
        btn.size = Vector2(200, 44)
        btn.position = Vector2(490 + i * 260, 500)
        btn.disabled = GameState.coins < int(item["preco"])
        var style := StyleBoxFlat.new()
        style.bg_color = item["cor"] if not btn.disabled else Color(0.5, 0.5, 0.5)
        style.corner_radius_top_left = 10; style.corner_radius_top_right = 10
        style.corner_radius_bottom_left = 10; style.corner_radius_bottom_right = 10
        btn.add_theme_stylebox_override("normal", style)
        btn.add_theme_color_override("font_color", GameConfig.COLOR_WASHI)
        btn.add_theme_font_size_override("font_size", 18)
        add_child(btn)
        btn.pressed.connect(_on_purchase.bind(item["key"], int(item["preco"])))

func _build_back_button() -> void:
    var btn := Button.new()
    btn.text = "← Voltar"
    btn.size = Vector2(140, 44)
    btn.position = Vector2(30, 30)
    var style := StyleBoxFlat.new()
    style.bg_color = GameConfig.COLOR_WOOD
    style.corner_radius_top_left = 8; style.corner_radius_top_right = 8
    style.corner_radius_bottom_left = 8; style.corner_radius_bottom_right = 8
    btn.add_theme_stylebox_override("normal", style)
    btn.add_theme_color_override("font_color", GameConfig.COLOR_WASHI)
    btn.add_theme_font_size_override("font_size", 18)
    add_child(btn)
    btn.pressed.connect(func():
        AudioManager.play_sfx("click")
        get_tree().change_scene_to_file("res://scenes/SelecaoDeFase.tscn"))

func _on_purchase(key: String, cost: int) -> void:
    AudioManager.play_sfx("click")
    if GameState.purchase_boost(key, cost):
        _feedback_msg = "Comprado! Ativo no próximo expediente."
        _feedback_t = 2.0
        # rebuild buttons to update disabled states
        for child in get_children():
            if child is Button and child.text.begins_with("Comprar"):
                child.queue_free()
        _build_buttons()
    else:
        _feedback_msg = "Moedas insuficientes!"
        _feedback_t = 1.5

func _process(delta: float) -> void:
    _time += delta
    if _feedback_t > 0.0:
        _feedback_t -= delta
    queue_redraw()

func _draw() -> void:
    draw_rect(Rect2(0, 0, 1280, 720), GameConfig.COLOR_WASHI.lerp(GameConfig.COLOR_SAKURA, 0.15))
    draw_string(ThemeDB.fallback_font, Vector2(460, 100),
        "Loja do Café", HORIZONTAL_ALIGNMENT_LEFT, -1, 48, GameConfig.COLOR_DARK)
    draw_string(ThemeDB.fallback_font, Vector2(490, 150),
        "Moedas disponíveis: %d ¥" % GameState.coins,
        HORIZONTAL_ALIGNMENT_LEFT, -1, 26, GameConfig.COLOR_WOOD)
    for i in ITEMS.size():
        var item: Dictionary = ITEMS[i]
        var cx: float = 490.0 + float(i) * 260.0
        var cor: Color = item["cor"] as Color
        draw_rect(Rect2(cx, 200, 220, 280), GameConfig.COLOR_WASHI)
        draw_rect(Rect2(cx, 200, 220, 280), cor, false, 3)
        draw_rect(Rect2(cx, 200, 220, 10), cor)
        draw_string(ThemeDB.fallback_font, Vector2(cx + 10, 245),
            item["nome"] as String, HORIZONTAL_ALIGNMENT_LEFT, -1, 22, GameConfig.COLOR_DARK)
        var lines: PackedStringArray = (item["desc"] as String).split("\n")
        for li in lines.size():
            draw_string(ThemeDB.fallback_font, Vector2(cx + 10, 285 + float(li) * 28),
                lines[li], HORIZONTAL_ALIGNMENT_LEFT, -1, 16, GameConfig.COLOR_WOOD)
        var boost_active: float = float(GameState.active_boosts.get(item["key"], 0.0))
        if boost_active > 0.0:
            draw_string(ThemeDB.fallback_font, Vector2(cx + 10, 430),
                "✓ Ativo", HORIZONTAL_ALIGNMENT_LEFT, -1, 16, item["cor"] as Color)
    if _feedback_t > 0.0:
        var a: float = clampf(_feedback_t, 0.0, 1.0)
        draw_string(ThemeDB.fallback_font, Vector2(400, 640),
            _feedback_msg, HORIZONTAL_ALIGNMENT_LEFT, -1, 22,
            Color(GameConfig.COLOR_DARK.r, GameConfig.COLOR_DARK.g, GameConfig.COLOR_DARK.b, a))
```

#### 4C — Criar `cozy_cafe/scenes/Loja.tscn`

No Godot Editor:
1. Criar nova cena (`Cena > Nova Cena`).
2. Nó raiz: `Node2D`, renomear para `Loja`.
3. Anexar script: `res://scripts/loja.gd`.
4. Salvar como `res://scenes/Loja.tscn`.

#### 4D — Adicionar botão "Loja" em `selecao_de_fase.gd`

Em `_build_back_button()` (linha 27), logo após construir o botão "← Voltar", adicionar:
```gdscript
func _build_shop_button() -> void:
    var btn := Button.new()
    btn.text = "Loja  ¥"
    btn.size = Vector2(140, 44)
    btn.position = Vector2(1110, 30)
    var style := StyleBoxFlat.new()
    style.bg_color = GameConfig.COLOR_GOLD
    style.corner_radius_top_left = 8; style.corner_radius_top_right = 8
    style.corner_radius_bottom_left = 8; style.corner_radius_bottom_right = 8
    btn.add_theme_stylebox_override("normal", style)
    btn.add_theme_color_override("font_color", GameConfig.COLOR_DARK)
    btn.add_theme_font_size_override("font_size", 18)
    add_child(btn)
    btn.pressed.connect(func():
        AudioManager.play_sfx("click")
        get_tree().change_scene_to_file("res://scenes/Loja.tscn"))
```

Chamar `_build_shop_button()` dentro de `_ready()`, após `_build_back_button()`.

#### 4E — Aplicar boosts em `gameplay.gd`

Em `_ready()` (por volta da linha 33), após `_day_timer = float(_day_config.get("duration", 90.0))`, adicionar:
```gdscript
    var boosts := GameState.consume_boosts()
    _day_timer += float(boosts.get("extra_duration", 0.0))
    _extra_client_timer = float(boosts.get("extra_timer", 0.0))
    _extra_rep = float(boosts.get("extra_rep", 0.0))
```

Declarar as vars no topo de `gameplay.gd` (junto com as outras vars de instância):
```gdscript
var _extra_client_timer: float = 0.0
var _extra_rep: float = 0.0
```

Após `_rep_bar` ser instanciado e ter `game_over` conectado (linha ~66), aplicar:
```gdscript
    if _extra_rep > 0.0:
        _rep_bar.gain(_extra_rep)
```

Para `_extra_client_timer`, passar para o `QueueManager`. Em `queue_manager.gd`, na chamada `setup()`, receber o parâmetro e somar ao `timer_per_customer` do `_day_config`:
```gdscript
# Em queue_manager.gd, na função setup():
func setup(day_config: Dictionary, order_system: Node, gameplay: Node2D, extra_timer: float = 0.0) -> void:
    _timer_per_customer = float(day_config.get("timer_per_customer", 30.0)) + extra_timer
    # ... restante do setup
```

E em `gameplay.gd`, na linha `_queue_manager.setup(_day_config, _order_system, self)`, alterar para:
```gdscript
    _queue_manager.setup(_day_config, _order_system, self, _extra_client_timer)
```

**Verificação:** Ganhar 30 moedas no Dia 1, ir à Loja, comprar "Café da Sorte", entrar no Dia 2. A barra de reputação deve iniciar visivelmente acima do meio (60/100 em vez de 50/100).

---

### ITEM 5 (Opcional) — Variação visual entre os dias

**Arquivo:** `cozy_cafe/scripts/gameplay.gd`

**Objetivo:** O jogador deve sentir que cada dia tem uma atmosfera diferente (manhã tranquila → tarde lotada → rush hour intenso).

**Passo 1 — Adicionar paleta de tints por dia em `game_config.gd`:**

Após `const COLOR_SKY` (linha 11), adicionar:
```gdscript
const DAY_SKY_COLORS := [
    Color(0.53, 0.81, 0.98),   # Dia 1 — manhã, céu azul claro (atual)
    Color(0.42, 0.72, 0.98),   # Dia 2 — meio-dia, azul mais vivo
    Color(0.95, 0.75, 0.45),   # Dia 3 — tarde, céu âmbar
    Color(0.90, 0.45, 0.25),   # Dia 4 — rush hour, pôr do sol intenso
]
const DAY_WALL_TINTS := [
    Color(0.96, 0.93, 0.86, 1.0),   # Dia 1 — washi neutro
    Color(0.94, 0.94, 0.92, 1.0),   # Dia 2 — levemente mais frio
    Color(0.98, 0.92, 0.80, 1.0),   # Dia 3 — âmbar quente
    Color(0.96, 0.87, 0.78, 1.0),   # Dia 4 — laranja avermelhado
]
```

**Passo 2 — Usar as cores em `_draw_bg()` de `gameplay.gd`:**

Localizar a linha 246:
```gdscript
    draw_rect(Rect2(0, 0, 1280, 370), Color(0.96, 0.93, 0.86))
```

Substituir por:
```gdscript
    var day_idx: int = clampi(int(_day_config.get("day", 1)) - 1, 0, 3)
    var wall_color: Color = GameConfig.DAY_WALL_TINTS[day_idx]
    draw_rect(Rect2(0, 0, 1280, 370), wall_color)
```

Localizar a linha de cor do céu na janela (linha 257):
```gdscript
    draw_rect(Rect2(990, 25, 240, 180), GameConfig.COLOR_SKY.lerp(Color(1,1,1), 0.3))
```

Substituir por:
```gdscript
    var sky_color: Color = GameConfig.DAY_SKY_COLORS[day_idx].lerp(Color(1,1,1), 0.3)
    draw_rect(Rect2(990, 25, 240, 180), sky_color)
```

**Passo 3 (opcional, sem áudio externo) — Indicador textual do período do dia:**

Na HUD (`_draw_hud()`, por volta da linha 356), adicionar ao final da função:
```gdscript
    const PERIODS := ["Manhã ☀", "Meio-dia ☀☀", "Tarde 🌇", "Rush Hour 🔥"]
    var period: String = PERIODS[clampi(int(_day_config.get("day", 1)) - 1, 0, 3)]
    draw_string(ThemeDB.fallback_font, Vector2(1080, 18),
        period, HORIZONTAL_ALIGNMENT_LEFT, -1, 14, GameConfig.COLOR_GOLD)
```

**Verificação:** Jogar cada dia e observar a mudança na cor da parede e do céu na janela. Dia 4 deve ter aparência claramente mais intensa/quente.

---

### ITEM 6 — PERFORMANCE: Remover `queue_redraw()` do `_process()` em `tutorial.gd`

**Arquivo:** `cozy_cafe/scripts/tutorial.gd`

**Problema:** `_process()` (linha 141–144) chama `queue_redraw()` a cada frame (~60×/s), mesmo quando o tutorial está parado no mesmo slide. Os elementos animados (`_draw_deco()` com pétalas flutuantes e `_demo_barista()` com bounce) dependem de `_time`, mas são decorativos e podem ser estatizados sem impacto na jogabilidade.

**Passo 1 — Tornar `_draw_deco()` estático (remover dependência de `_time`):**

Localizar `_draw_deco()` (linha ~153). Substituir o loop com variáveis de tempo por posições fixas:
```gdscript
func _draw_deco() -> void:
    for i in 12:
        var px: float = float(i) * 107.0 + 30.0
        var py: float = 350.0 + float(i % 4) * 90.0
        var sz: float = 5.0 + float(i % 3) * 3.0
        var rot: float = float(i) * 0.52
        var pts := PackedVector2Array()
        for j in 5:
            var a: float = rot + TAU * float(j) / 5.0
            pts.append(Vector2(px + cos(a) * sz, py + sin(a) * sz * 0.5))
        draw_colored_polygon(pts, GameConfig.COLOR_SAKURA.lerp(Color(1, 1, 1), 0.3))
    DrawUtils.draw_cup(self, Vector2(80, 660), GameConfig.COLOR_MATCHA, 1.2)
    DrawUtils.draw_cup(self, Vector2(1200, 660), GameConfig.COLOR_TORII.lerp(Color(0.8, 0.5, 0.2), 0.5), 1.2)
```

**Passo 2 — Usar fase fixa nos demos animados:**

Em `_demo_barista()` (linha ~222), substituir:
```gdscript
    var phase: float = _time * 3.0
```
Por:
```gdscript
    var phase: float = 0.0
```

Fazer o mesmo para qualquer outro demo que use `_time` diretamente.

**Passo 3 — Remover `queue_redraw()` de `_process()` e limpar `_time`:**

Localizar `_process()` (linha 141):
```gdscript
func _process(delta: float) -> void:
    _time += delta
    _slide_t += delta
    queue_redraw()
```

Substituir por:
```gdscript
func _process(delta: float) -> void:
    _slide_t += delta
    if _slide_t < 0.25:
        queue_redraw()
```

A animação de entrada do painel (`enter_y = clampf(_slide_t * 6.0, 0.0, 1.0)` em `_draw_panel()`) completa-se em ~0.17 s. Com o limite de 0.25 s há margem. Após isso, zero redraws até o próximo `_show_slide()`.

**Passo 4 — Garantir redraw inicial em `_show_slide()`:**

Localizar `_show_slide()` (linha 117). Já existe `queue_redraw()` lá (linha 122). Confirmar que está presente; se não estiver, adicionar após `_btn_next.text = ...`.

**Passo 5 — Remover a variável `_time` se não for mais usada:**

Verificar no arquivo inteiro se `_time` aparece em outros lugares além dos já tratados. Se não aparecer, remover a declaração `var _time: float = 0.0` (linha 9) para evitar dead code.

**Verificação:** No Godot, abrir o monitor de performance (`Debug > Monitor Performance`) durante o tutorial. O valor de "Draw Calls" deve cair significativamente após os primeiros 0.25 s de cada slide.

---

### ITEM 7 — FEATURE: Botão "Sair do Jogo" nas telas de resultado

**Arquivos:** `cozy_cafe/scripts/tela_vitoria.gd` e `cozy_cafe/scripts/tela_game_over.gd`

#### 7A — `tela_vitoria.gd`

Em `_build_buttons()` (linha 73), adicionar "Sair do Jogo" ao final dos arrays `labels` e `colors`:

Localizar:
```gdscript
    labels.append("Selecionar Fase"); colors.append(GameConfig.COLOR_WOOD)
    labels.append("Menu Principal");  colors.append(Color(0.5, 0.5, 0.5))
```

Adicionar após:
```gdscript
    labels.append("Sair do Jogo"); colors.append(Color(0.25, 0.25, 0.25))
```

Em `_btn_pressed()` (linha 96), adicionar o caso ao `match`:
```gdscript
        "Sair do Jogo":
            get_tree().quit()
```

**Ajuste de posição:** Com 4 botões (ou 5 se `has_next` for true), o botão mais baixo alcança y ≈ 682 + 50 = 732 — fora do viewport de 720px. Alterar `btn.position = Vector2(530, 490 + i * 64)` para `btn.position = Vector2(530, 460 + i * 58)`:

Localizar (linha ~85):
```gdscript
            btn.position = Vector2(530, 490 + i * 64)
```

Substituir por:
```gdscript
            btn.position = Vector2(530, 455 + i * 58)
```

#### 7B — `tela_game_over.gd`

Em `_build_buttons()` (linha 37), adicionar ao final dos arrays:

Localizar:
```gdscript
    var labels: Array[String] = ["Tentar Novamente", "Selecionar Fase", "Menu Principal"]
    var colors: Array[Color] = [GameConfig.COLOR_TORII, GameConfig.COLOR_WOOD, Color(0.4,0.4,0.4)]
```

Substituir por:
```gdscript
    var labels: Array[String] = ["Tentar Novamente", "Selecionar Fase", "Menu Principal", "Sair do Jogo"]
    var colors: Array[Color] = [GameConfig.COLOR_TORII, GameConfig.COLOR_WOOD, Color(0.4,0.4,0.4), Color(0.25,0.25,0.25)]
```

Em `_btn_pressed()` (linha 55), adicionar ao `match`:
```gdscript
        "Sair do Jogo":
            get_tree().quit()
```

**Ajuste de posição:** 4 botões com passo de 64 a partir de y=470 → último em y=662, bottom=712 — dentro do viewport. Nenhum ajuste necessário.

**Verificação:** Nas duas telas de resultado, verificar que o botão "Sair do Jogo" aparece por último, com cor cinza escura, e fecha o jogo ao ser clicado.

---

### Ordem de implementação recomendada

| Prioridade | Item | Tempo estimado | Responsável sugerido |
|---|---|---|---|
| 1 | ITEM 1 — Bug game_over | 5 min | José Arthur |
| 2 | ITEM 2 — Bug Tentar Novamente | 2 min | José Arthur |
| 3 | ITEM 7 — Botão Sair | 10 min | Sean |
| 4 | ITEM 3 — Save/Load | 20 min | Sean |
| 5 | ITEM 6 — Performance tutorial | 15 min | João Pedro |
| 6 | ITEM 4 — Loja de moedas | 60 min | Guilherme + José Arthur |
| 7 | ITEM 5 — Variação visual | 20 min | Guilherme |
