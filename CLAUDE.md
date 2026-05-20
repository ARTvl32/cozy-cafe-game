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
