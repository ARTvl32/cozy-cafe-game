class_name DrawUtils

static func draw_customer(ci: CanvasItem, pos: Vector2, shirt_color: Color,
		hair_color: Color, expression: String, scale_f: float = 1.0) -> void:
	var s: float = scale_f
	ci.draw_rect(Rect2(pos + Vector2(-14*s, 0), Vector2(28*s, 35*s)), shirt_color)
	ci.draw_circle(pos + Vector2(0, -20*s), 18*s, Color(0.98, 0.85, 0.72))
	ci.draw_arc(pos + Vector2(0, -20*s), 18*s, PI, TAU, 12, hair_color, 8*s)
	ci.draw_circle(pos + Vector2(-6*s, -22*s), 2.5*s, Color(0.1, 0.1, 0.1))
	ci.draw_circle(pos + Vector2(6*s, -22*s), 2.5*s, Color(0.1, 0.1, 0.1))
	match expression:
		"happy":
			ci.draw_arc(pos + Vector2(0, -16*s), 6*s, 0, PI, 8, Color(0.1,0.1,0.1), 1.5*s)
		"anxious":
			ci.draw_line(pos+Vector2(-5*s,-15*s), pos+Vector2(5*s,-16*s), Color(0.1,0.1,0.1), 1.5*s)
		"calm":
			ci.draw_line(pos+Vector2(-5*s,-16*s), pos+Vector2(5*s,-16*s), Color(0.1,0.1,0.1), 1.5*s)
		"focused":
			ci.draw_line(pos+Vector2(-5*s,-15*s), pos+Vector2(5*s,-15*s), Color(0.1,0.1,0.1), 1.5*s)
			ci.draw_line(pos+Vector2(-7*s,-23*s), pos+Vector2(-3*s,-21*s), Color(0.1,0.1,0.1), 1.2*s)
			ci.draw_line(pos+Vector2(3*s,-21*s), pos+Vector2(7*s,-23*s), Color(0.1,0.1,0.1), 1.2*s)
	ci.draw_line(pos+Vector2(-14*s,5*s), pos+Vector2(-22*s,22*s), Color(0.98,0.85,0.72), 4*s)
	ci.draw_line(pos+Vector2(14*s,5*s), pos+Vector2(22*s,22*s), Color(0.98,0.85,0.72), 4*s)
	ci.draw_line(pos+Vector2(-7*s,35*s), pos+Vector2(-9*s,58*s), Color(0.30,0.25,0.40), 5*s)
	ci.draw_line(pos+Vector2(7*s,35*s), pos+Vector2(9*s,58*s), Color(0.30,0.25,0.40), 5*s)

static func draw_barista(ci: CanvasItem, pos: Vector2, walk_phase: float) -> void:
	var bob: float = sin(walk_phase) * 3.0
	ci.draw_rect(Rect2(pos+Vector2(-16,0+bob), Vector2(32,40)), Color(0.95,0.92,0.85))
	ci.draw_rect(Rect2(pos+Vector2(-13,2+bob), Vector2(26,36)), Color(0.50,0.70,0.85))
	ci.draw_circle(pos+Vector2(0,-22+bob), 18, Color(0.92,0.78,0.62))
	ci.draw_arc(pos+Vector2(0,-22+bob), 18, PI+0.2, TAU-0.2, 12, Color(0.10,0.08,0.08), 9)
	ci.draw_circle(pos+Vector2(-6,-24+bob), 2.5, Color(0.1,0.1,0.1))
	ci.draw_circle(pos+Vector2(6,-24+bob), 2.5, Color(0.1,0.1,0.1))
	ci.draw_arc(pos+Vector2(0,-18+bob), 6, 0, PI, 8, Color(0.1,0.1,0.1), 1.5)
	var arm_l: float = sin(walk_phase)*15.0
	var arm_r: float = -sin(walk_phase)*15.0
	ci.draw_line(pos+Vector2(-16,5+bob), pos+Vector2(-24,20+bob+arm_l), Color(0.92,0.78,0.62), 5)
	ci.draw_line(pos+Vector2(16,5+bob), pos+Vector2(24,20+bob+arm_r), Color(0.92,0.78,0.62), 5)
	var leg_l: float = sin(walk_phase)*10.0
	var leg_r: float = -sin(walk_phase)*10.0
	ci.draw_line(pos+Vector2(-8,40+bob), pos+Vector2(-10,60+bob+leg_l), Color(0.20,0.18,0.25), 6)
	ci.draw_line(pos+Vector2(8,40+bob), pos+Vector2(10,60+bob+leg_r), Color(0.20,0.18,0.25), 6)

static func draw_cup(ci: CanvasItem, pos: Vector2, liquid_color: Color, size: float = 1.0) -> void:
	var w: float = 22.0 * size
	var h: float = 28.0 * size
	var pts := PackedVector2Array([
		pos+Vector2(-w*0.5, 0), pos+Vector2(w*0.5, 0),
		pos+Vector2(w*0.4, h),  pos+Vector2(-w*0.4, h),
	])
	ci.draw_colored_polygon(pts, Color(0.95, 0.93, 0.90))
	var pts2 := PackedVector2Array([
		pos+Vector2(-w*0.45, h*0.3), pos+Vector2(w*0.45, h*0.3),
		pos+Vector2(w*0.38, h*0.95), pos+Vector2(-w*0.38, h*0.95),
	])
	ci.draw_colored_polygon(pts2, liquid_color)
	ci.draw_polyline(pts, Color(0.70,0.65,0.60), 1.5)
	ci.draw_arc(pos+Vector2(w*0.5+4*size, h*0.4), 7*size, -PI*0.5, PI*0.5, 8, Color(0.70,0.65,0.60), 2.0)

static func draw_ingredient_icon(ci: CanvasItem, pos: Vector2,
		icon: String, color: Color, size: float = 1.0) -> void:
	match icon:
		"leaf", "leaf2":
			var pts := PackedVector2Array([
				pos+Vector2(0,-14*size), pos+Vector2(10*size,0),
				pos+Vector2(0,10*size),  pos+Vector2(-10*size,0),
			])
			ci.draw_colored_polygon(pts, color)
			ci.draw_line(pos+Vector2(0,-14*size), pos+Vector2(0,10*size), color.darkened(0.3), 1.5)
		"drop":
			# Garrafa de leite: corpo + gargalo + tampa
			var body := PackedVector2Array([
				pos+Vector2(-8*size, -2*size), pos+Vector2(8*size, -2*size),
				pos+Vector2(9*size, 10*size),  pos+Vector2(-9*size, 10*size),
			])
			ci.draw_colored_polygon(body, color)
			ci.draw_polyline(body, color.darkened(0.25), 1.5)
			# Gargalo
			var neck := PackedVector2Array([
				pos+Vector2(-4*size, -8*size), pos+Vector2(4*size, -8*size),
				pos+Vector2(5*size, -2*size),  pos+Vector2(-5*size, -2*size),
			])
			ci.draw_colored_polygon(neck, color)
			ci.draw_polyline(neck, color.darkened(0.25), 1.5)
			# Tampa
			ci.draw_rect(Rect2(pos+Vector2(-5*size,-11*size), Vector2(10*size,4*size)),
					color.darkened(0.35))
			# Reflexo (brilho)
			ci.draw_line(pos+Vector2(-5*size,1*size), pos+Vector2(-5*size,8*size),
					Color(1,1,1,0.4), 2.0*size)
		"bean":
			ci.draw_circle(pos, 10*size, color)
			ci.draw_arc(pos, 10*size, 0, TAU, 12, color.darkened(0.3), 1.5)
			ci.draw_line(pos+Vector2(-6*size,-4*size), pos+Vector2(6*size,4*size), color.darkened(0.4), 2.0)
		"circle":
			ci.draw_circle(pos, 11*size, color)
			ci.draw_arc(pos+Vector2(0,2*size), 8*size, 0, TAU, 12, color.darkened(0.2), 1.5)
		"moon":
			ci.draw_circle(pos, 11*size, color)
			ci.draw_circle(pos+Vector2(5*size,-3*size), 8*size, Color(0.97,0.94,0.87))
		"star":
			var pts2 := PackedVector2Array()
			for i in 10:
				var angle: float = TAU * float(i) / 10.0 - PI * 0.5
				var r: float = 11.0*size if i % 2 == 0 else 5.0*size
				pts2.append(pos + Vector2(cos(angle)*r, sin(angle)*r))
			ci.draw_colored_polygon(pts2, color)
		"wave":
			for i in 3:
				var ox: float = (-8.0 + float(i)*8.0) * size
				ci.draw_arc(pos+Vector2(ox,0), 6*size, PI, TAU, 8, color, 2.5*size)

# Balão de pedido — nome da receita em destaque + ingredientes escritos + ícones
static func draw_order_balloon(ci: CanvasItem, pos: Vector2,
		steps: Array, current_step: int, recipe_name: String = "") -> void:
	if steps.is_empty():
		return
	var cfg = Engine.get_singleton("GameConfig")
	var n: int = steps.size()

	# Largura mínima para caber o nome da receita (aprox 10px por char)
	var name_w: float = float(recipe_name.length()) * 11.0 + 24.0
	var slots_w: float = float(n) * 78.0 + 16.0
	var bw: float = maxf(name_w, slots_w)
	const BH: float = 118.0   # altura total do balão
	const BALLOON_OFFSET_Y: float = -155.0   # quanto sobe a partir do centro do cliente

	var bpos: Vector2 = pos + Vector2(-bw * 0.5, BALLOON_OFFSET_Y - BH)

	# Sombra
	ci.draw_rect(Rect2(bpos + Vector2(4, 4), Vector2(bw, BH)), Color(0,0,0,0.20))
	# Fundo creme
	ci.draw_rect(Rect2(bpos, Vector2(bw, BH)), Color(1.0, 0.98, 0.93))
	# Borda marrom
	ci.draw_rect(Rect2(bpos, Vector2(bw, BH)), Color(0.55, 0.38, 0.20), false, 2.5)

	# ── NOME DA RECEITA ──────────────────────────────────────────────────────
	# Faixa colorida no topo com o nome
	draw_ingredient_icon(ci, bpos + Vector2(16, 14), "bean",
			Color(0.55, 0.38, 0.20, 0.4), 0.7)
	ci.draw_string(ThemeDB.fallback_font,
			bpos + Vector2(30, 20),
			recipe_name if recipe_name != "" else "Pedido",
			HORIZONTAL_ALIGNMENT_LEFT, -1, 17,
			Color(0.35, 0.18, 0.05))
	# Linha separadora abaixo do nome
	ci.draw_line(bpos + Vector2(8, 26), bpos + Vector2(bw - 8, 26),
			Color(0.72, 0.55, 0.35), 1.5)

	# ── INGREDIENTES ─────────────────────────────────────────────────────────
	var slot_w: float = (bw - 16.0) / float(n)
	for i in n:
		var ing_key: String = steps[i]
		if not cfg.INGREDIENTS.has(ing_key):
			continue
		var ing: Dictionary = cfg.INGREDIENTS[ing_key]
		var sx: float = bpos.x + 8.0 + float(i) * slot_w
		var sy: float = bpos.y + 32.0
		var sw: float = slot_w - 6.0

		var is_done: bool = i < current_step
		var is_next: bool = i == current_step

		# Fundo do slot
		var slot_bg: Color
		if is_done:
			slot_bg = Color(0.82, 0.94, 0.82)
		elif is_next:
			slot_bg = Color(1.0, 0.94, 0.72)
		else:
			slot_bg = Color(0.92, 0.90, 0.87)
		ci.draw_rect(Rect2(sx, sy, sw, 78), slot_bg)
		var border_c: Color = Color(0.40, 0.72, 0.40) if is_done \
				else (Color(0.90, 0.65, 0.10) if is_next else Color(0.75, 0.72, 0.68))
		ci.draw_rect(Rect2(sx, sy, sw, 78), border_c, false, 2.0)

		# Ícone centralizado no slot
		var cx: float = sx + sw * 0.5
		var icon_color: Color = ing.get("color", Color.WHITE)
		if is_done:
			icon_color = icon_color.lerp(Color(0.6, 0.6, 0.6), 0.45)
		draw_ingredient_icon(ci, Vector2(cx, sy + 26.0),
				ing.get("icon", ""), icon_color, 1.3)

		# Nome escrito do ingrediente — centralizado, fonte legível
		var label: String = ing.get("label", "")
		var lw: float = float(label.length()) * 7.2
		ci.draw_string(ThemeDB.fallback_font,
				Vector2(cx - lw * 0.5, sy + 58.0),
				label, HORIZONTAL_ALIGNMENT_LEFT, -1, 13,
				Color(0.18, 0.12, 0.05))

		# Número de ordem no canto superior esquerdo
		ci.draw_circle(Vector2(sx + 11, sy + 11), 9.0,
				Color(0.55, 0.38, 0.20) if not is_done else Color(0.35, 0.72, 0.35))
		ci.draw_string(ThemeDB.fallback_font, Vector2(sx + 7, sy + 17),
				str(i + 1), HORIZONTAL_ALIGNMENT_LEFT, -1, 13, Color(1,1,1))

		# Check ✓ se feito
		if is_done:
			var ck: Vector2 = Vector2(sx + sw - 13, sy + 11)
			ci.draw_circle(ck, 9.0, Color(0.30, 0.70, 0.30))
			ci.draw_line(ck+Vector2(-5,0), ck+Vector2(-1,5), Color(1,1,1), 2.5)
			ci.draw_line(ck+Vector2(-1,5), ck+Vector2(6,-5), Color(1,1,1), 2.5)

		# Seta → entre slots
		if i < n - 1:
			ci.draw_string(ThemeDB.fallback_font,
					Vector2(sx + sw + 1, sy + 45),
					"→", HORIZONTAL_ALIGNMENT_LEFT, -1, 16, Color(0.55,0.38,0.20))

	# Cauda do balão apontando para o cliente
	var tail_y_top: float = bpos.y + BH
	var tail_y_bot: float = pos.y + BALLOON_OFFSET_Y
	var tail := PackedVector2Array([
		pos + Vector2(-9, tail_y_top - pos.y),
		pos + Vector2(9,  tail_y_top - pos.y),
		pos + Vector2(0,  tail_y_bot - pos.y),
	])
	ci.draw_colored_polygon(tail, Color(1.0, 0.98, 0.93))
	ci.draw_line(tail[0], tail[2], Color(0.55,0.38,0.20), 2.5)
	ci.draw_line(tail[1], tail[2], Color(0.55,0.38,0.20), 2.5)
