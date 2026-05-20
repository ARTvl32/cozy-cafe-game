# Cozy Café ☕

> *"Um jovem barista herda o café da avó em Shimokitazawa, Tóquio — e precisa conquistar o bairro, um drink de cada vez."*

![Godot 4](https://img.shields.io/badge/Godot-4.6-478CBF?logo=godot-engine&logoColor=white)
![GDScript](https://img.shields.io/badge/Language-GDScript-green)
![Platform](https://img.shields.io/badge/Platform-Windows-blue)

---

## Sobre o Jogo

**Cozy Café** é um jogo de simulação/gerenciamento casual 2D desenvolvido com Godot 4.  
Você é o **Kaito**, um barista de 22 anos que reabriu o pequeno café herdado de sua avó no bairro boêmio de Shimokitazawa, Tóquio.

Sua missão: atender os clientes do bairro preparando os drinks na ordem certa, mantendo a reputação do café no alto e conquistando novos clientes a cada dia.

---

## Mecânicas

- **Pedidos em sequência** — cada cliente exibe um balão com a receita. Clique nos ingredientes na ordem correta
- **Fila de clientes** — múltiplos clientes chegam ao mesmo tempo; gerencie o tempo de cada um
- **Timer individual** — cada cliente tem um timer; se esgotar, ele vai embora e sua reputação cai
- **Reputação** — acertos sobem a barra, erros e timeouts penalizam. Chegue à meta para vencer o dia
- **Manual in-game** — pressione clique direito ou o botão 📋 Manual para ver todas as receitas do dia

---

## Personagens

| Nome | Descrição |
|---|---|
| **Kaito** | Protagonista — barista jovem, herdeiro do café |
| **Hana** | Estudante universitária, pede matcha latte toda manhã |
| **Sr. Tanaka** | Aposentado, fiel ao chá preto e às histórias do bairro |
| **Yuki** | Designer freelancer, pedidos elaborados e gorjetas generosas |

---

## Progressão de Dias

| Dia | Clientes | Timer | Ingredientes | Meta de Rep. |
|---|---|---|---|---|
| Dia 1 — Tutorial | 4 | 35s | 1 | 45% |
| Dia 2 — Movimento | 7 | 24s | 2 | 55% |
| Dia 3 — Lotado | 10 | 18s | 3 | 62% |
| Dia 4 — Rush Hour | 14 | 13s | 3 | 70% |

---

## Como Jogar

| Ação | Controle |
|---|---|
| Selecionar cliente | Clique esquerdo no cliente |
| Adicionar ingrediente | Clique esquerdo no ingrediente da prateleira |
| Servir pedido | Clique em **▶ Servir Pedido** no balcão |
| Abrir manual de bebidas | Clique direito ou botão 📋 Manual |
| Pausar | ESC |

---

## Instalação (Windows)

1. Acesse a pasta **`CozyCoffe_windows`** neste repositório
2. Baixe o arquivo **`CozyCoffe.exe`**
3. Dê dois cliques no arquivo — o jogo abre direto, sem instalação

> O jogo é standalone: não precisa instalar o Godot nem nenhuma dependência.

---

## Instalação via Código-Fonte

Caso queira rodar o projeto pelo editor Godot:

1. Instale o **[Godot 4.6](https://godotengine.org/download)**
2. Clone o repositório:
   ```
   git clone https://github.com/Melquiadesjn/Cozy-coffe---.git
   ```
3. Abra o Godot → **Importar Projeto** → selecione a pasta `cozy_cafe/`
4. Clique em **▶ Executar**

---

## Equipe — ICEV

| Integrante | Responsabilidade |
|---|---|
| José Arthur Vieira Lima | Lógica de gameplay (sistema de pedidos e fila) |
| Sean Victor Machado de Moraes | Transições de cena, HUD e sistema de reputação |
| Guilherme Dantas | Arte: sprites de clientes, ingredientes e cenário |
| Charles Lucas | Narrativa, textos e design de personagens |
| João Pedro Félix | Level design, balanceamento e build final |

---

## Tecnologias

- **Engine:** Godot 4.6 / GDScript
- **Arte:** 100% procedural via `draw_*` (sem assets externos)
- **Áudio:** Gerado proceduralmente via `AudioStreamGenerator`
- **Plataforma:** Windows (executável standalone)

---

*Disciplina: Desenvolvimento de Jogos — ICEV, 2026*
