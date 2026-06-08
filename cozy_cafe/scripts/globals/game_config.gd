extends Node

# ── Cores da paleta Cozy Café ──────────────────────────────────────────────
const COLOR_SAKURA      := Color(0.98, 0.75, 0.80)   # rosa sakura
const COLOR_MATCHA      := Color(0.45, 0.70, 0.40)   # verde matcha
const COLOR_WASHI       := Color(0.97, 0.94, 0.87)   # bege washi
const COLOR_TORII       := Color(0.85, 0.22, 0.12)   # vermelho torii
const COLOR_WOOD        := Color(0.72, 0.52, 0.32)   # madeira clara
const COLOR_DARK        := Color(0.15, 0.12, 0.10)   # escuro quente
const COLOR_GOLD        := Color(1.00, 0.85, 0.30)   # moeda dourada
const COLOR_SKY         := Color(0.53, 0.81, 0.98)   # céu

const DAY_WALL_TINTS := [
	Color(0.96, 0.93, 0.86),   # Dia 1 — manhã, washi neutro
	Color(0.94, 0.94, 0.92),   # Dia 2 — meio-dia, levemente mais frio
	Color(0.98, 0.92, 0.80),   # Dia 3 — tarde, âmbar quente
	Color(0.96, 0.87, 0.78),   # Dia 4 — rush hour, laranja avermelhado
]
const DAY_SKY_COLORS := [
	Color(0.53, 0.81, 0.98),   # Dia 1 — manhã, azul claro
	Color(0.42, 0.72, 0.98),   # Dia 2 — meio-dia, azul vivo
	Color(0.95, 0.75, 0.45),   # Dia 3 — tarde, céu âmbar
	Color(0.88, 0.42, 0.22),   # Dia 4 — rush hour, pôr do sol
]
const DAY_FLOOR_TINTS := [
	Color(0.65, 0.53, 0.39),   # Dia 1
	Color(0.60, 0.52, 0.42),   # Dia 2
	Color(0.68, 0.50, 0.32),   # Dia 3
	Color(0.62, 0.40, 0.28),   # Dia 4 — mais escuro, atmosfera intensa
]
const DAY_PERIODS := ["Manhã ☀", "Meio-dia ☀☀", "Tarde 🌇", "Rush Hour 🔥"]

# ── Configurações de dias ──────────────────────────────────────────────────
const DAYS := [
	{   # Dia 1 — Tutorial: 1 cliente de cada vez, 1 ingrediente, timer folgado
		"day": 1,
		"duration": 90.0,
		"max_customers": 4,
		"customer_interval": 18.0,
		"timer_per_customer": 35.0,
		"max_ingredients": 1,
		"win_reputation": 0.45,
		"coins_per_order": 10,
	},
	{   # Dia 2 — 2-3 clientes simultâneos, 2 ingredientes, timer médio
		"day": 2,
		"duration": 90.0,
		"max_customers": 7,
		"customer_interval": 10.0,
		"timer_per_customer": 24.0,
		"max_ingredients": 2,
		"win_reputation": 0.55,
		"coins_per_order": 15,
	},
	{   # Dia 3 — fila constante, 2-3 ingredientes, clientes impacientes
		"day": 3,
		"duration": 100.0,
		"max_customers": 10,
		"customer_interval": 7.0,
		"timer_per_customer": 18.0,
		"max_ingredients": 3,
		"win_reputation": 0.62,
		"coins_per_order": 20,
	},
	{   # Dia 4 — Rush Hour: fila cheia, timer apertado, receitas complexas
		"day": 4,
		"duration": 110.0,
		"max_customers": 14,
		"customer_interval": 5.0,
		"timer_per_customer": 13.0,
		"max_ingredients": 3,
		"win_reputation": 0.70,
		"coins_per_order": 28,
	},
]

# ── Cardápio de ingredientes ───────────────────────────────────────────────
const INGREDIENTS := {
	"matcha":    {"label": "Matcha",    "color": Color(0.45, 0.70, 0.40), "icon": "leaf",   "unlock_day": 1},
	"milk":      {"label": "Leite",     "color": Color(0.95, 0.95, 0.95), "icon": "drop",   "unlock_day": 1},
	"coffee":    {"label": "Café",      "color": Color(0.35, 0.20, 0.10), "icon": "bean",   "unlock_day": 1},
	"mochi":     {"label": "Mochi",     "color": Color(0.98, 0.82, 0.88), "icon": "circle", "unlock_day": 1},
	"dorayaki":  {"label": "Dorayaki",  "color": Color(0.85, 0.55, 0.20), "icon": "moon",   "unlock_day": 2},
	"black_tea": {"label": "Chá Preto", "color": Color(0.55, 0.30, 0.15), "icon": "leaf2",  "unlock_day": 2},
	"syrup":     {"label": "Syrup",     "color": Color(0.95, 0.50, 0.25), "icon": "star",   "unlock_day": 3},
	"cream":     {"label": "Creme",     "color": Color(1.00, 0.98, 0.90), "icon": "wave",   "unlock_day": 3},
}

# ── Receitas (pedidos possíveis) ──────────────────────────────────────────
const RECIPES := [
	# 1 ingrediente — Dia 1
	{"name": "Café Puro",        "steps": ["coffee"],                         "unlock_day": 1},
	{"name": "Matcha Simples",   "steps": ["matcha"],                         "unlock_day": 1},
	{"name": "Leite Quente",     "steps": ["milk"],                           "unlock_day": 1},
	{"name": "Mochi Avulso",     "steps": ["mochi"],                          "unlock_day": 1},
	# 2 ingredientes — Dia 1 e 2
	{"name": "Matcha Latte",     "steps": ["matcha", "milk"],                 "unlock_day": 1},
	{"name": "Mochi + Café",     "steps": ["coffee", "mochi"],                "unlock_day": 1},
	{"name": "Matcha + Mochi",   "steps": ["matcha", "mochi"],                "unlock_day": 1},
	{"name": "Café com Leite",   "steps": ["coffee", "milk"],                 "unlock_day": 1},
	{"name": "Dorayaki Set",     "steps": ["black_tea", "dorayaki"],          "unlock_day": 2},
	{"name": "Chá + Mochi",      "steps": ["black_tea", "mochi"],             "unlock_day": 2},
	{"name": "Leite + Dorayaki", "steps": ["milk", "dorayaki"],               "unlock_day": 2},
	# 3 ingredientes — Dia 3+
	{"name": "Matcha Special",   "steps": ["matcha", "milk", "syrup"],        "unlock_day": 3},
	{"name": "Café Premium",     "steps": ["coffee", "cream", "syrup"],       "unlock_day": 3},
	{"name": "Chá da Casa",      "steps": ["black_tea", "milk", "mochi"],     "unlock_day": 3},
	{"name": "Dream Latte",      "steps": ["matcha", "cream", "syrup"],       "unlock_day": 3},
	{"name": "Kaito Special",    "steps": ["coffee", "milk", "dorayaki"],     "unlock_day": 3},
]

# ── Clientes ──────────────────────────────────────────────────────────────
const CUSTOMERS := [
	{"name": "Hana",     "color": Color(0.98, 0.70, 0.75), "hair": Color(0.20, 0.15, 0.10), "expression": "anxious"},
	{"name": "Sr. Tanaka","color": Color(0.80, 0.85, 0.90), "hair": Color(0.85, 0.85, 0.85), "expression": "calm"},
	{"name": "Yuki",     "color": Color(0.75, 0.88, 0.98), "hair": Color(0.15, 0.12, 0.30), "expression": "focused"},
	{"name": "Anônimo A","color": Color(0.90, 0.80, 0.70), "hair": Color(0.45, 0.28, 0.10), "expression": "happy"},
	{"name": "Anônimo B","color": Color(0.85, 0.90, 0.78), "hair": Color(0.10, 0.10, 0.10), "expression": "happy"},
]

# ── Reputação ─────────────────────────────────────────────────────────────
const REP_MAX            := 100.0
const REP_GAIN_PERFECT   := 12.0
const REP_GAIN_OK        := 6.0
const REP_LOSS_WRONG     := 8.0
const REP_LOSS_TIMEOUT   := 15.0
const REP_INITIAL        := 50.0
