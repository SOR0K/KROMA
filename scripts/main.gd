extends Node2D
# KROMA · Soroma Games — 로봇 군단 서바이벌 (1차 플레이 버전)

const D := preload("res://scripts/data.gd")
const WIN_T := 1200.0
const CELL := 80.0

var scene := "lobby"          # lobby · game · end
var sel_char := "guard"
var rng := RandomNumberGenerator.new()
var cam: Camera2D
var touch_ui := false
var auto := false             # 자동 조종 (점검 · 미리보기 영상)
var ext := false              # 바깥에서 한 칸씩 진행 (영상 만들기)
var cine := false             # 영상용: 화면 정보(HUD) 숨기기
var selftest := false

# ── 판 상태 ──
var T := 0.0
var P := {}
var ST := {}
var W := {}                   # 무기 id → 레벨
var WS := {}                  # 무기 타이머
var SL := {}                  # 능력 id → 레벨
var CA := {}                  # 캐릭터 전용 · 전설 증강 (id → true)
var SQ: Array = []            # 동료 로봇
var E: Array = []             # 적
var PR: Array = []            # 우리 투사체
var EB: Array = []            # 적 탄환
var PK: Array = []            # 광산 · 힐팩 · 상자 · 회복 구슬
var MN: Array = []            # 냉기 지뢰
var TR: Array = []            # 러너 잔상
var TU: Array = []            # 포탑
var FX: Array = []
var TXT: Array = []
var grid := {}
var uid := 0
var lvl := 1
var xp := 0.0
var kills := 0
var pend := 0                 # 밀린 레벨업
var cards: Array = []         # 지금 고르는 증강 카드
var card_title := ""
var card_rects: Array = []
var card_t := 0.0
var rerolls := 3
var taken: Array = []         # 고른 증강 기록
var spawn_acc := 0.0
var next_elite := 45.0
var bosses_done := 0
var won := false
var paused := false
var end_t := 0.0
var bolt_t := 8.0
var nova_t := 15.0
var syn := {}
var revives := 0
var msg_s := ""
var msg_t := 0.0
var mine_t := 10.0
var pack_t := 8.0
var mv := Vector2.ZERO        # 이번 프레임 이동 입력
var face := Vector2.RIGHT

# ── 입력 ──
var joy_on := false
var joy_o := Vector2.ZERO
var joy_p := Vector2.ZERO
var joy_id := -1
var mouse_hold := false
var btns: Array = []          # [Rect2, id]
var hov := ""
var bx := Transform2D.IDENTITY

# ── 기록 ──
var REC := {}
const SAVE_P := "user://kroma.save"

func _ready() -> void:
	get_window().content_scale_size = Vector2i(1280, 720)
	get_window().content_scale_mode = Window.CONTENT_SCALE_MODE_CANVAS_ITEMS
	get_window().content_scale_aspect = Window.CONTENT_SCALE_ASPECT_EXPAND
	RenderingServer.set_default_clear_color(Color("#06080d"))
	touch_ui = DisplayServer.is_touchscreen_available() or OS.get_cmdline_user_args().has("--touchui")
	if touch_ui:
		get_window().content_scale_size = Vector2i(1440, 810)
	rng.randomize()
	cam = Camera2D.new()
	add_child(cam)
	cam.make_current()
	_load_rec()
	if OS.get_cmdline_user_args().has("--selftest"):
		selftest = true
		call_deferred("_selftest")

# ═════════ 판 시작 ═════════
func start(ch: String) -> void:
	var C: Dictionary = D.CHARS[ch]
	sel_char = ch
	scene = "game"
	T = 0.0
	P = {"p": Vector2.ZERO, "hp": C.hp, "mh": C.hp, "ch": ch, "rage": 0, "focus": 0.0, "keep": 0.0, "pkatk": 0.0, "trail_t": 0.0, "on_mine": null, "spd_now": 0.0, "hurt_t": 0.0, "dbl": -1.0}
	ST = {"atk": 1.0, "cdm": 1.0, "spd": 1.0, "mh_add": 0.0, "armor": C.armor, "regen": 0.0, "area": 1.0, "proj": 0, "xpm": 1.0, "crit": 0.05, "critd": 1.5, "sqatk": 1.0, "sqcap": 12, "gold": 0.0, "pmul": 1.0, "dmg_in": 1.0, "aspd": 1.0, "eslow": 1.0}
	W = {C.w: 1}
	WS = {}
	SL = {}
	CA = {}
	SQ.clear()
	E.clear()
	PR.clear()
	EB.clear()
	PK.clear()
	MN.clear()
	TR.clear()
	TU.clear()
	FX.clear()
	TXT.clear()
	lvl = 1
	xp = 0.0
	kills = 0
	pend = 0
	cards = []
	taken = []
	spawn_acc = 0.0
	next_elite = 45.0
	bosses_done = 0
	won = false
	paused = false
	bolt_t = 8.0
	nova_t = 15.0
	revives = 0
	rerolls = 3
	mine_t = 8.0
	pack_t = 6.0
	syn = {}
	face = Vector2.RIGHT
	cam.position = Vector2.ZERO
	cam.zoom = Vector2(0.85, 0.85) if touch_ui else Vector2.ONE
	_calc_syn()
	msg(C.n + " 출격! · " + C.tip)

func msg(s: String) -> void:
	msg_s = s
	msg_t = 3.0

func need() -> float:
	return 6.0 + lvl * 3.5 + pow(lvl, 1.55)

# ═════════ 수치 ═════════
func dmg_mul() -> float:
	var m: float = ST.atk + P.pkatk
	if P.ch == "snipe":
		m += 0.6 * P.focus * (1.3 if CA.has("s_max") else 1.0)
	if P.ch == "runner":
		m += _run_bonus() * 0.9
	return m

func _run_bonus() -> float:
	if P.ch != "runner":
		return 0.0
	var sp: float = P.spd_now if P.keep <= 0.0 else maxf(P.spd_now, max_speed())
	var b := maxf(0.0, sp / 150.0 - 1.0)
	return b * (1.5 if CA.has("r_eff") else 1.0)

func cd_mul() -> float:
	var m: float = ST.cdm / ST.aspd
	if P.ch == "runner":
		m /= (1.0 + _run_bonus() * 0.8)
	return m

func max_speed() -> float:
	return float(D.CHARS[P.ch].sp) * ST.spd

func area() -> float:
	return ST.area

func proj_n() -> int:
	return int(ST.proj)

func sq_mul() -> float:
	var m: float = ST.sqatk * (1.0 + lvl * 0.05)
	if syn.get("steel", 0) >= 5:
		m *= 1.5
	return m

func hscale() -> float:
	return 1.0 + T / 80.0 + pow(T / 360.0, 2.0)

func dscale() -> float:
	return 1.4 * (1.0 + T / 200.0)

# ═════════ 시너지 ═════════
func _calc_syn() -> void:
	var s := {}
	for w in W:
		var tg: String = D.WEAPONS[w].tag
		s[tg] = int(s.get(tg, 0)) + 1
	for b in SQ:
		var tg: String = D.BOTS[b.k].tag
		s[tg] = int(s.get(tg, 0)) + int(b.star)
	syn = s

# ═════════ 격자 (적 찾기) ═════════
func _grid_build() -> void:
	grid.clear()
	for e in E:
		var k := Vector2i(floori(e.p.x / CELL), floori(e.p.y / CELL))
		if grid.has(k):
			grid[k].append(e)
		else:
			grid[k] = [e]

func near(p: Vector2, r: float) -> Array:
	var o: Array = []
	var a := Vector2i(floori((p.x - r) / CELL), floori((p.y - r) / CELL))
	var b := Vector2i(floori((p.x + r) / CELL), floori((p.y + r) / CELL))
	var r2 := r * r
	for i in range(a.x, b.x + 1):
		for j in range(a.y, b.y + 1):
			var L = grid.get(Vector2i(i, j))
			if L == null:
				continue
			for e in L:
				if e.hp > 0 and (e.p as Vector2).distance_squared_to(p) <= r2:
					o.append(e)
	return o

func nearest(p: Vector2, r: float):
	var best = null
	var bd := r * r
	for e in near(p, r):
		var d := (e.p as Vector2).distance_squared_to(p)
		if d < bd:
			bd = d
			best = e
	return best

# ═════════ 피해 ═════════
func hurt(e: Dictionary, dmg: float, src: String = "", crit_ok: bool = true) -> void:
	if e.hp <= 0:
		return
	var d := dmg
	var cr := false
	if crit_ok and rng.randf() < ST.crit:
		d *= ST.critd
		cr = true
	e.hp -= d
	e.flash = 0.1
	if CA.has("g_steal"):
		P.hp = minf(P.mh, P.hp + d * 0.02)
	if src != "burn" and src != "syn":
		if syn.get("fire", 0) >= 3:
			e.burn = 3.0
		if syn.get("ice", 0) >= 3:
			e.slow = maxf(e.slow, 1.5)
		if syn.get("ice", 0) >= 5 and rng.randf() < 0.1:
			e.frz = 1.2
		if syn.get("bolt", 0) >= 3 and rng.randf() < 0.25:
			var o = null
			for q in near(e.p, 150.0):
				if not is_same(q, e):
					o = q
					break
			if o != null:
				FX.append({"k": "zap", "a": e.p, "b": o.p, "t": 0.18})
				hurt(o, d * 0.5, "syn", false)
	if cr and d > 20.0:
		TXT.append({"p": e.p + Vector2(0, -20), "s": str(int(d)), "t": 0.7, "c": Color("#ffe14a")})
	if e.hp <= 0:
		_kill(e)

func _kill(e: Dictionary) -> void:
	kills += 1
	var g: float = e.xp * ST.xpm * (1.0 + 0.05 * SQ.filter(func(b): return b.k == "collect").size())
	xp += g
	while xp >= need():
		xp -= need()
		lvl += 1
		pend += 1
	FX.append({"k": "pop", "p": e.p, "t": 0.35, "c": e.col, "r": e.r})
	if syn.get("fire", 0) >= 5:
		FX.append({"k": "ring", "p": e.p, "t": 0.3, "r": 60.0 * area(), "c": Color("#ff7a3a")})
		for q in near(e.p, 60.0 * area()):
			hurt(q, 15.0 * dmg_mul(), "syn", false)
	if e.t == "elite":
		PK.append({"k": "chest", "p": e.p, "t": 0.0, "min": 1})
	if e.t == "boss":
		PK.append({"k": "chest", "p": e.p, "t": 0.0, "min": 2})
		msg("수호자 격파! 보물 상자를 주우세요")

func hurt_player(d: float) -> void:
	if won or P.hp <= 0:
		return
	if P.ch == "runner" and CA.has("r_dodge") and mv.length() > 0.1 and rng.randf() < 0.2:
		return
	var x := maxf(1.0, d * ST.dmg_in - ST.armor - (3.0 if syn.get("steel", 0) >= 3 else 0.0))
	if CA.has("g_dr"):
		x *= 0.92
	if P.on_mine != null and CA.has("m_safe"):
		x *= 0.6
	P.hp -= x
	P.hurt_t = 0.15
	if CA.has("g_thorn"):
		for q in near(P.p, 60.0):
			hurt(q, x * 0.6 * 3.0, "syn", false)
	if P.ch == "guard":
		P.rage += 1
		var need_r := 4 if CA.has("g_fast") else 5
		if P.rage >= need_r:
			P.rage = 0
			_whirl()
			if CA.has("g_dbl"):
				P.dbl = 0.4
	if P.hp <= 0:
		if CA.has("L_rev") and revives < 1 + (1 if syn.get("light", 0) >= 5 else 0):
			revives += 1
			P.hp = P.mh * 0.5
			FX.append({"k": "ring", "p": P.p, "t": 0.6, "r": 220.0, "c": Color("#fff1a8")})
			msg("부활!")
		elif syn.get("light", 0) >= 5 and revives == 0:
			revives = 1
			P.hp = P.mh * 0.5
			FX.append({"k": "ring", "p": P.p, "t": 0.6, "r": 220.0, "c": Color("#fff1a8")})
			msg("✦ 빛 시너지로 부활!")
		else:
			_end(false)

func _whirl() -> void:
	var r := 150.0 * area() * (1.35 if CA.has("g_area") else 1.0)
	FX.append({"k": "whirl", "p": P.p, "t": 0.45, "r": r})
	for q in near(P.p, r):
		hurt(q, (30.0 + 6.0 * lvl) * dmg_mul(), "whirl")
		var dv: Vector2 = (q.p as Vector2) - P.p
		q.kb = dv.normalized() * 420.0
		q.slow = maxf(q.slow, 2.0)
		if CA.has("g_stun"):
			q.frz = maxf(q.frz, 1.0)
	if CA.has("g_heal"):
		P.hp = minf(P.mh, P.hp + P.mh * 0.08)

# ═════════ 적 ═════════
func _mk_enemy(t: String, p: Vector2) -> Dictionary:
	uid += 1
	var h := hscale()
	var base = {"grunt": [10.0, 72.0, 13.0, 6.0, 1.0, "#c24b68"], "runner": [6.0, 118.0, 10.0, 5.0, 1.0, "#e0703a"], "tank": [46.0, 50.0, 22.0, 12.0, 3.0, "#8a3a5a"],
		"spit": [14.0, 66.0, 13.0, 6.0, 2.0, "#c98a46"], "elite": [140.0, 80.0, 20.0, 14.0, 15.0, "#9a5ad0"], "boss": [1100.0, 64.0, 46.0, 24.0, 60.0, "#ff3a5a"]}[t]
	var hp: float = base[0] * h * (1.0 + 0.6 * bosses_done if t == "boss" else 1.0)
	return {"id": uid, "t": t, "p": p, "hp": hp, "mh": hp, "sp": base[1] * (1.0 + T / 2400.0), "r": base[2], "dmg": base[3] * dscale(), "xp": base[4], "col": Color(base[5]),
		"cd": 0.0, "scd": rng.randf_range(1.0, 2.5), "kb": Vector2.ZERO, "slow": 0.0, "frz": 0.0, "burn": 0.0, "flash": 0.0, "hl": {}}

func _spawn_pos() -> Vector2:
	var vs := get_viewport_rect().size / cam.zoom
	var r := vs.length() * 0.55 + 40.0
	return P.p + Vector2.from_angle(rng.randf() * TAU) * r

func _director(dt: float) -> void:
	var cap := 260 if touch_ui else 340
	var rate := minf(18.0, 1.3 + T * 0.025)
	spawn_acc += rate * dt
	while spawn_acc >= 1.0:
		spawn_acc -= 1.0
		if E.size() >= cap:
			continue
		var r := rng.randf()
		var t := "grunt"
		if T > 60.0 and r < 0.22:
			t = "runner"
		elif T > 180.0 and r < 0.34:
			t = "tank"
		elif T > 300.0 and r < 0.46:
			t = "spit"
		E.append(_mk_enemy(t, _spawn_pos()))
	if T >= next_elite:
		next_elite += 45.0
		E.append(_mk_enemy("elite", _spawn_pos()))
	var bt := [300.0, 600.0, 900.0, 1140.0]
	if bosses_done < bt.size() and T >= bt[bosses_done]:
		E.append(_mk_enemy("boss", _spawn_pos()))
		bosses_done += 1
		msg("⚠ 외계 기지 수호자 출현!")

func _enemies(dt: float) -> void:
	var tslow: float = 0.8 if CA.has("L_time") else 1.0
	for e in E:
		if e.hp <= 0:
			continue
		e.flash = maxf(0.0, e.flash - dt)
		if e.burn > 0.0:
			e.burn -= dt
			hurt(e, 4.0 * dmg_mul() * (1.0 + lvl * 0.08) * dt, "burn", false)
			if e.hp <= 0:
				continue
		if e.frz > 0.0:
			e.frz -= dt
			continue
		e.slow = maxf(0.0, e.slow - dt)
		var sp: float = e.sp * (0.6 if e.slow > 0.0 else 1.0) * tslow
		var dv: Vector2 = P.p - (e.p as Vector2)
		var d := dv.length()
		if e.t == "spit" and d < 260.0:
			dv = -dv
		if e.kb.length() > 5.0:
			e.p += e.kb * dt
			e.kb = e.kb.lerp(Vector2.ZERO, minf(1.0, dt * 6.0))
		elif d > 1.0:
			e.p += dv / maxf(d, 1.0) * sp * dt
		# 멀리 떨어지면 앞쪽으로 다시 불러와요
		if d > 1400.0:
			e.p = _spawn_pos()
		e.cd -= dt
		if d < e.r + 16.0 and e.cd <= 0.0:
			e.cd = 0.6
			hurt_player(e.dmg)
		if e.t == "spit" or e.t == "boss":
			e.scd -= dt
			if e.scd <= 0.0:
				if e.t == "spit":
					e.scd = 2.4
					EB.append({"p": e.p, "v": (P.p - (e.p as Vector2)).normalized() * 230.0, "dmg": e.dmg * 1.3, "t": 4.0})
				else:
					e.scd = 3.5
					for i in 18:
						EB.append({"p": e.p, "v": Vector2.from_angle(i * TAU / 18.0 + T) * 200.0, "dmg": e.dmg, "t": 5.0})
	# 서로 밀어내기 (같은 칸만)
	for k in grid:
		var L: Array = grid[k]
		if L.size() < 2:
			continue
		for i in mini(L.size(), 12):
			for j in range(i + 1, mini(L.size(), 12)):
				var a: Dictionary = L[i]
				var b: Dictionary = L[j]
				var dv: Vector2 = (b.p as Vector2) - (a.p as Vector2)
				var mn: float = a.r + b.r
				var dl := dv.length()
				if dl < mn and dl > 0.01:
					var push := dv / dl * (mn - dl) * 0.5
					a.p -= push
					b.p += push

# ═════════ 무기 ═════════
func _wcd(id: String, base: float) -> bool:
	var t: float = WS.get(id, 0.0) - get_physics_process_delta_time()
	WS[id] = t
	if t <= 0.0:
		WS[id] = base * cd_mul()
		return true
	return false

func _shoot(p: Vector2, v: Vector2, dmg: float, o: Dictionary = {}) -> void:
	var b := {"p": p, "v": v, "dmg": dmg, "t": o.get("life", 1.4), "r": o.get("r", 6.0), "pierce": o.get("pierce", 0), "k": o.get("k", "bullet"), "col": o.get("col", Color.WHITE), "hit": {}}
	b.merge(o)
	PR.append(b)

func _weapons(dt: float) -> void:
	var dm := dmg_mul()
	for id in W:
		var L: int = W[id]
		match id:
			"blade":
				var n := 1 + L
				var rad := 72.0 * area()
				for i in n:
					var a := T * 3.2 + i * TAU / n
					var bp = P.p + Vector2.from_angle(a) * rad
					for e in near(bp, 18.0 * area()):
						if T - float(e.hl.get("blade", -9.0)) > 0.35:
							e.hl.blade = T
							hurt(e, (8.0 + 4.0 * L) * dm)
			"rifle":
				var rngv = 420.0 * (1.0 + 0.4 * P.focus) * (1.2 if CA.has("s_rng") else 1.0)
				if _wcd("rifle", 0.45 * (1.0 - 0.06 * L)):
					var tg = nearest(P.p, rngv)
					if tg != null:
						var full: bool = P.ch == "snipe" and P.focus >= 0.99
						var n := 1 + L / 3 + proj_n() + (1 if full and CA.has("s_multi") else 0)
						var dir: Vector2 = ((tg.p as Vector2) - P.p).normalized()
						face = dir
						for i in n:
							var sp := (i - (n - 1) / 2.0) * 0.12
							_shoot(P.p, dir.rotated(sp) * 760.0, (9.0 + 3.0 * L) * dm, {"pierce": 2 if (full and CA.has("s_pierce")) else 0, "col": Color("#bff7fb"), "life": rngv / 760.0 + 0.1})
			"chain":
				if _wcd("chain", 1.6 - 0.15 * L):
					var tg = nearest(P.p, 450.0)
					var hitn := {}
					var from = P.p
					for j in 3 + L:
						if tg == null:
							break
						FX.append({"k": "zap", "a": from, "b": tg.p, "t": 0.2})
						hitn[tg.id] = true
						hurt(tg, (12.0 + 5.0 * L) * dm)
						from = tg.p
						var nx = null
						for q in near(from, 260.0):
							if not hitn.has(q.id):
								nx = q
								break
						tg = nx
			"aura":
				var r := (70.0 + 12.0 * L) * area()
				for e in near(P.p, r):
					hurt(e, (10.0 + 5.0 * L) * dm * dt, "burn", false)
					if syn.get("fire", 0) >= 3:
						e.burn = maxf(e.burn, 1.0)
			"missile":
				if _wcd("missile", 1.2 - 0.1 * L):
					var n := 1 + L / 2 + proj_n()
					for i in n:
						_shoot(P.p, Vector2.from_angle(rng.randf() * TAU) * 260.0, (14.0 + 5.0 * L) * dm, {"k": "missile", "life": 3.0, "col": Color("#ffb04a"), "boom": 50.0 * area()})
			"shard", "pick":
				var cdv := (1.0 - 0.08 * L) if id == "shard" else (0.9 - 0.06 * L)
				if _wcd(id, cdv):
					var n := (3 + L + proj_n()) if id == "shard" else (4 + L + proj_n() + (2 if CA.has("m_pick") else 0))
					var base := face
					var tg = nearest(P.p, 380.0)
					if tg != null:
						base = ((tg.p as Vector2) - P.p).normalized()
					for i in n:
						var a := rng.randf() * TAU if id == "shard" else base.angle() + rng.randf_range(-0.6, 0.6)
						_shoot(P.p, Vector2.from_angle(a) * (520.0 if id == "shard" else 480.0), ((7.0 if id == "shard" else 8.0) + 3.0 * L) * dm,
							{"k": id, "life": 0.9 if id == "shard" else 0.6, "col": Color(D.WEAPONS[id].col), "slow": id == "shard", "pierce": 1 if id == "pick" else 0})
			"laser":
				if _wcd("laser", 2.2 - 0.2 * L):
					var tg = nearest(P.p, 600.0)
					var dir = face if tg == null else ((tg.p as Vector2) - P.p).normalized()
					var w := 14.0 * area()
					var a = P.p
					var b = P.p + dir * 560.0
					FX.append({"k": "laser", "a": a, "b": b, "t": 0.3, "w": w})
					for e in near((a + b) / 2.0, 290.0):
						var q := Geometry2D.get_closest_point_to_segment(e.p, a, b)
						if q.distance_to(e.p) < w + e.r:
							hurt(e, (22.0 + 10.0 * L) * dm)
			"sat":
				var n := 1 + L / 2
				var rad := 150.0 * area()
				for i in n:
					var a := -T * 1.6 + i * TAU / n
					var sp = P.p + Vector2.from_angle(a) * rad
					for e in near(sp, 24.0 * area()):
						if T - float(e.hl.get("sat", -9.0)) > 0.6:
							e.hl.sat = T
							hurt(e, (15.0 + 6.0 * L) * dm)
							e.kb = ((e.p as Vector2) - P.p).normalized() * 260.0
			"boom":
				if _wcd("boom", 1.4 - 0.1 * L):
					var n := 1 + L / 3 + proj_n()
					var tg = nearest(P.p, 400.0)
					var dir = face if tg == null else ((tg.p as Vector2) - P.p).normalized()
					for i in n:
						_shoot(P.p, dir.rotated((i - (n - 1) / 2.0) * 0.35) * 520.0, (12.0 + 5.0 * L) * dm, {"k": "boom", "life": 1.6, "pierce": 999, "col": Color("#c8ccd8"), "r": 12.0, "hcd": 0.4})
			"mine":
				if _wcd("mine", 1.6 - 0.15 * L) and MN.size() < 12:
					MN.append({"p": P.p, "t": 0.0, "L": L})
			"pulse":
				if _wcd("pulse", 1.6 - 0.12 * L):
					var r := (140.0 + 15.0 * L) * area() * (1.3 if CA.has("d_pulse") else 1.0)
					FX.append({"k": "ring", "p": P.p, "t": 0.4, "r": r, "c": Color("#b0ffb8")})
					for e in near(P.p, r):
						hurt(e, (18.0 + 6.0 * L) * dm)
					P.hp = minf(P.mh, P.hp + 2.0 + L)
	# 냉기 지뢰
	for m in MN:
		m.t += dt
		if m.t < 0.5:
			continue
		var hit_any := not near(m.p, 26.0).is_empty()
		if hit_any or m.t > 12.0:
			m.done = true
			var r := 70.0 * area()
			FX.append({"k": "ring", "p": m.p, "t": 0.35, "r": r, "c": Color("#7ad8ff")})
			for e in near(m.p, r):
				hurt(e, (25.0 + 10.0 * m.L) * dm)
				e.frz = maxf(e.frz, 1.0)
	MN = MN.filter(func(m): return not m.has("done"))

func _projectiles(dt: float) -> void:
	for b in PR:
		b.t -= dt
		if b.k == "missile":
			var tg = nearest(b.p, 500.0)
			if tg != null:
				var want: Vector2 = ((tg.p as Vector2) - (b.p as Vector2)).normalized() * 420.0
				b.v = (b.v as Vector2).lerp(want, minf(1.0, dt * 4.0))
		elif b.k == "boom":
			if b.t < 0.8:
				var back: Vector2 = (P.p - (b.p as Vector2))
				b.v = (b.v as Vector2).lerp(back.normalized() * 620.0, minf(1.0, dt * 5.0))
				if back.length() < 24.0:
					b.t = 0.0
		b.p += b.v * dt
		for e in near(b.p, b.r + 26.0):
			if (e.p as Vector2).distance_to(b.p) > b.r + e.r:
				continue
			if b.k == "boom":
				if T - float(b.hit.get(e.id, -9.0)) < b.hcd:
					continue
				b.hit[e.id] = T
				hurt(e, b.dmg)
				continue
			if b.hit.has(e.id):
				continue
			b.hit[e.id] = T
			if b.k == "missile":
				FX.append({"k": "ring", "p": b.p, "t": 0.3, "r": b.boom, "c": Color("#ffb04a")})
				for q in near(b.p, b.boom):
					hurt(q, b.dmg)
				b.t = 0.0
				break
			hurt(e, b.dmg)
			if b.get("slow", false):
				e.slow = maxf(e.slow, 1.5)
			if b.get("frost", false):
				e.slow = maxf(e.slow, 2.0)
			if b.pierce <= 0:
				b.t = 0.0
				break
			b.pierce -= 1
	PR = PR.filter(func(b): return b.t > 0.0)
	for b in EB:
		b.t -= dt
		b.p += b.v * dt
		if (b.p as Vector2).distance_to(P.p) < 14.0:
			hurt_player(b.dmg)
			b.t = 0.0
	EB = EB.filter(func(b): return b.t > 0.0)

# ═════════ 동료 로봇 ═════════
func add_bot(k: String) -> void:
	if SQ.size() >= int(ST.sqcap):
		return
	SQ.append({"k": k, "star": 1, "p": P.p + Vector2.from_angle(rng.randf() * TAU) * 40.0, "cd": rng.randf(), "st": "", "tg": null, "home": Vector2.ZERO, "rt": 0.0, "fa": 0.0})
	FX.append({"k": "ring", "p": P.p, "t": 0.5, "r": 80.0, "c": Color(D.BOTS[k].col)})
	_merge()
	_calc_syn()

func _merge() -> void:
	var again := true
	while again:
		again = false
		for k in D.BOTS:
			for s in [1, 2]:
				var L: Array = SQ.filter(func(b): return b.k == k and b.star == s)
				if L.size() >= 3:
					for i in 3:
						SQ.erase(L[i])
					SQ.append({"k": k, "star": s + 1, "p": L[0].p, "cd": 0.0, "st": "", "tg": null, "home": Vector2.ZERO, "rt": 0.0, "fa": 0.0})
					FX.append({"k": "ring", "p": L[0].p, "t": 0.7, "r": 120.0, "c": Color("#ffe14a")})
					msg("합체! " + (D.BOTS[k].up if s + 1 == 2 else "★3 " + D.BOTS[k].up))
					again = true

func _squad(dt: float) -> void:
	var n := SQ.size()
	var m := sq_mul()
	for i in n:
		var b: Dictionary = SQ[i]
		var star_m: float = [1.0, 2.6, 6.0][int(b.star) - 1]
		var ring := 62.0 if i < 8 else 104.0
		var cnt := mini(n, 8) if i < 8 else n - 8
		var a := T * 0.7 + (i % 8) * TAU / maxf(cnt, 1)
		b.home = P.p + Vector2.from_angle(a) * ring
		if b.k == "shield":
			b.home = P.p + face * 46.0 + face.orthogonal() * (i % 2 * 2 - 1) * 14.0
		b.cd -= dt
		var go: Vector2 = b.home
		match b.k:
			"melee", "bomb":
				if b.k == "bomb" and b.rt > 0.0:
					b.rt -= dt
					b.p = P.p
					continue
				if b.tg == null or b.tg.hp <= 0 or (b.tg.p as Vector2).distance_to(P.p) > 320.0:
					b.tg = nearest(b.home, 200.0 if b.k == "melee" else 300.0)
				if b.tg != null:
					go = b.tg.p
					if (b.p as Vector2).distance_to(b.tg.p) < b.tg.r + 14.0:
						if b.k == "bomb":
							var r = 80.0 * area() * (1.0 + 0.3 * (b.star - 1))
							FX.append({"k": "ring", "p": b.p, "t": 0.35, "r": r, "c": Color("#ff5a6a")})
							for q in near(b.p, r):
								hurt(q, 35.0 * star_m * m)
							b.rt = 5.0
							b.tg = null
							continue
						elif b.cd <= 0.0:
							b.cd = 0.5
							hurt(b.tg, 10.0 * star_m * m)
							FX.append({"k": "slash", "p": b.tg.p, "t": 0.15, "a": ((b.tg.p as Vector2) - (b.p as Vector2)).angle()})
				var sp := 380.0 if b.tg != null else 300.0
				b.p = (b.p as Vector2).move_toward(go, sp * dt)
				continue
			"gun", "frost":
				if b.cd <= 0.0:
					var tg = nearest(b.p, 380.0)
					if tg != null:
						b.cd = 0.7 if b.k == "gun" else 1.0
						var dv: Vector2 = ((tg.p as Vector2) - (b.p as Vector2)).normalized()
						b.fa = dv.angle()
						_shoot(b.p, dv * 640.0, (8.0 if b.k == "gun" else 6.0) * star_m * m, {"col": Color(D.BOTS[b.k].col), "frost": b.k == "frost", "life": 0.8})
			"heal":
				P.hp = minf(P.mh, P.hp + 1.2 * star_m * dt)
			"shield":
				for e in near(b.p, 40.0):
					e.kb = ((e.p as Vector2) - P.p).normalized() * 200.0
					if T - float(e.hl.get("shd", -9.0)) > 0.5:
						e.hl.shd = T
						hurt(e, 6.0 * star_m * m)
			"flame":
				var tg = nearest(b.p, 120.0)
				if tg != null:
					b.fa = ((tg.p as Vector2) - (b.p as Vector2)).angle()
					for e in near(b.p, 120.0):
						var dv: Vector2 = (e.p as Vector2) - (b.p as Vector2)
						if absf(angle_difference(dv.angle(), b.fa)) < 0.5:
							hurt(e, 14.0 * star_m * m * dt, "burn", false)
							e.burn = maxf(e.burn, 1.5)
					if rng.randf() < dt * 20.0:
						FX.append({"k": "flame", "p": b.p, "a": b.fa + rng.randf_range(-0.4, 0.4), "t": 0.3})
			"collect":
				if b.cd <= 0.0:
					b.cd = 10.0 / star_m
					PK.append({"k": "orb", "p": P.p + Vector2.from_angle(rng.randf() * TAU) * 120.0, "t": 0.0})
			"turret":
				if b.cd <= 0.0:
					b.cd = 8.0
					TU.append({"p": b.p, "t": 8.0, "cd": 0.0, "m": star_m * m})
		b.p = (b.p as Vector2).lerp(go, minf(1.0, dt * 6.0))
	for u in TU:
		u.t -= dt
		u.cd -= dt
		if u.cd <= 0.0:
			var tg = nearest(u.p, 320.0)
			if tg != null:
				u.cd = 0.4
				_shoot(u.p, ((tg.p as Vector2) - (u.p as Vector2)).normalized() * 700.0, 7.0 * u.m, {"col": Color("#ffd76a"), "life": 0.6})
	TU = TU.filter(func(u): return u.t > 0.0)

# ═════════ 캐릭터 패시브 · 줍는 것 ═════════
func _passives(dt: float) -> void:
	var moving := mv.length() > 0.1
	match P.ch:
		"snipe":
			if moving:
				P.focus = maxf(0.5 if CA.has("s_keep") else 0.0, P.focus - dt * 1.5)
			else:
				P.focus = minf(1.0, P.focus + dt / 2.5 * (2.0 if CA.has("s_fast") else 1.0))
		"runner":
			if moving:
				P.keep = 2.0 if CA.has("r_keep") else 0.0
				P.trail_t -= dt
				if P.trail_t <= 0.0:
					P.trail_t = 0.07
					TR.append({"p": P.p, "t": 2.2 if CA.has("r_long") else 1.2})
				if CA.has("r_regen"):
					P.hp = minf(P.mh, P.hp + 1.5 * dt)
			else:
				P.keep = maxf(0.0, P.keep - dt)
		"miner":
			mine_t -= dt
			if mine_t <= 0.0:
				mine_t = 13.0 if CA.has("m_more") else 20.0
				if PK.filter(func(q): return q.k == "mine").size() < 3:
					PK.append({"k": "mine", "p": P.p + Vector2.from_angle(rng.randf() * TAU) * rng.randf_range(300, 600), "t": 0.0, "prog": 0.0, "jack": rng.randf() < 0.12})
					msg("광산이 솟았어요!")
		"medic":
			pack_t -= dt
			if pack_t <= 0.0:
				pack_t = 8.0 if CA.has("d_more") else 12.0
				if PK.filter(func(q): return q.k == "pack").size() < 4:
					PK.append({"k": "pack", "p": P.p + Vector2.from_angle(rng.randf() * TAU) * rng.randf_range(260, 560), "t": 0.0})
	if P.dbl >= 0.0:
		P.dbl -= dt
		if P.dbl < 0.0:
			_whirl()
	# 잔상 피해
	for tr in TR:
		tr.t -= dt
	TR = TR.filter(func(q): return q.t > 0.0)
	if P.ch == "runner" and TR.size() > 0:
		var dps := (6.0 + lvl * 0.8) * (1.6 if CA.has("r_trail") else 1.0) * dmg_mul()
		for i in range(0, TR.size(), 3):
			for e in near(TR[i].p, 22.0):
				if T - float(e.hl.get("tr", -9.0)) > 0.3:
					e.hl.tr = T
					hurt(e, dps * 0.3, "burn", false)
	# 줍는 것
	P.on_mine = null
	for q in PK:
		q.t += dt
		var d := (q.p as Vector2).distance_to(P.p)
		match q.k:
			"mine":
				if d < 46.0:
					P.on_mine = q
					var need_t := 4.5 if CA.has("m_quick") else 6.0
					q.prog += dt / need_t
					if CA.has("m_regen"):
						P.hp = minf(P.mh, P.hp + 3.0 * dt)
					if q.prog >= 1.0:
						q.done = true
						_mine_reward(q)
				else:
					q.prog = maxf(0.0, q.prog - dt * 0.15)
			"pack":
				var rr := 160.0 if CA.has("d_mag") else 30.0
				if d < rr:
					q.p = (q.p as Vector2).move_toward(P.p, 500.0 * dt)
				if d < 26.0:
					q.done = true
					var k := 1.6 if CA.has("d_big") else 1.0
					P.mh += 6.0 * k
					P.hp = minf(P.mh, P.hp + P.mh * 0.25 * k)
					P.pkatk += 0.05 * k
					if CA.has("d_sq"):
						ST.sqatk += 0.04
					if CA.has("d_wave"):
						FX.append({"k": "ring", "p": P.p, "t": 0.4, "r": 200.0, "c": Color("#8be28b")})
						for e in near(P.p, 200.0):
							hurt(e, 40.0 * dmg_mul())
					FX.append({"k": "ring", "p": P.p, "t": 0.4, "r": 60.0, "c": Color("#8be28b")})
					TXT.append({"p": P.p + Vector2(0, -30), "s": "+체력 +공격", "t": 0.9, "c": Color("#8be28b")})
			"orb":
				if d < 120.0:
					q.p = (q.p as Vector2).move_toward(P.p, 420.0 * dt)
				if d < 20.0:
					q.done = true
					P.hp = minf(P.mh, P.hp + 8.0)
			"chest":
				if d < 30.0:
					q.done = true
					_open_cards("보물 상자!", int(q.min))
	PK = PK.filter(func(q): return not q.has("done"))
	if P.on_mine != null and P.ch == "miner":
		pass

func _mine_reward(q: Dictionary) -> void:
	if CA.has("m_blast"):
		FX.append({"k": "ring", "p": q.p, "t": 0.5, "r": 180.0, "c": Color("#f2a64e")})
		for e in near(q.p, 180.0):
			hurt(e, (50.0 + 8.0 * lvl) * dmg_mul())
	var times := 2 if CA.has("m_two") else 1
	for i in times:
		if rng.randf() < 0.3:
			P.hp = minf(P.mh, P.hp + P.mh * 0.4)
			TXT.append({"p": P.p + Vector2(0, -30), "s": "체력 회복!", "t": 1.0, "c": Color("#8be28b")})
		else:
			var mn := 0
			if q.jack:
				mn = 2
			if CA.has("m_jack") and rng.randf() < 0.25:
				mn += 1
			_open_cards("광산 보상!", mini(mn, 2))

# ═════════ 증강 카드 ═════════
func _roll_rar(mn: int = 0) -> int:
	var tot := 0.0
	for r in D.RAR:
		tot += r.w
	var x := rng.randf() * tot
	var i := 0
	for r in D.RAR:
		x -= r.w
		if x <= 0.0:
			break
		i += 1
	i = mini(i, 3)
	if CA.has("L_gold") and i < 3 and rng.randf() < 0.2:
		i += 1
	return maxi(i, mn)

func _pool() -> Array:
	var o: Array = []
	var wn := W.size()
	for id in D.WEAPONS:
		var w: Dictionary = D.WEAPONS[id]
		if w.has("only") and w.only != P.ch:
			continue
		if W.has(id):
			if W[id] < 5:
				o.append({"ty": "w", "id": id, "w": 3.0})
		elif wn < 6:
			o.append({"ty": "w", "id": id, "w": 2.5})
	var sn := SL.size()
	for id in D.STATS:
		if SL.has(id):
			if SL[id] < 5:
				o.append({"ty": "s", "id": id, "w": 2.0})
		elif sn < 6:
			o.append({"ty": "s", "id": id, "w": 1.8})
	if SQ.size() < int(ST.sqcap):
		for id in D.BOTS:
			o.append({"ty": "b", "id": id, "w": 2.2})
	for a in D.CHAR_AUG[P.ch]:
		if not CA.has(a[0]):
			o.append({"ty": "c", "id": a[0], "n": a[1], "d": a[2], "w": 2.0})
	return o

func _open_cards(title: String, mn: int = 0) -> void:
	var pool := _pool()
	cards = []
	for k in 3:
		var r := _roll_rar(mn)
		if r == 3:
			var L: Array = D.LEGEND.filter(func(a): return not CA.has(a[0]) and not cards.any(func(c): return c.get("id", "") == a[0]))
			if not L.is_empty():
				var a: Array = L[rng.randi() % L.size()]
				cards.append({"ty": "L", "id": a[0], "n": a[1], "d": a[2], "r": 3})
				continue
			r = 2
		var tot := 0.0
		var avail: Array = pool.filter(func(q): return not cards.any(func(c): return c.ty == q.ty and c.id == q.id))
		if avail.is_empty():
			cards.append({"ty": "heal", "id": "heal", "n": "응급 수리", "d": "체력 50% 회복", "r": 0})
			continue
		for q in avail:
			tot += q.w
		var x := rng.randf() * tot
		var pick: Dictionary = avail[0]
		for q in avail:
			x -= q.w
			if x <= 0.0:
				pick = q
				break
		var c := pick.duplicate()
		c.r = r if pick.ty != "c" else maxi(1, r)
		cards.append(c)
	card_title = title
	card_t = 0.0

func reroll(i: int) -> void:
	if rerolls <= 0 or i < 0 or i >= cards.size():
		return
	rerolls -= 1
	var keep := cards.duplicate()
	var title := card_title
	var old: Dictionary = cards[i]
	for t in 8:
		_open_cards(title)
		var nc: Dictionary = cards[0]
		if not keep.any(func(c): return c.ty == nc.ty and c.get("id", "") == nc.get("id", "")):
			break
	var nc: Dictionary = cards[0]
	cards = keep
	cards[i] = nc
	card_t = 0.34
	FX.append({"k": "ring", "p": P.p, "t": 0.3, "r": 40.0, "c": Color("#ffd76a")})

func card_text(c: Dictionary) -> Array:
	var r: int = c.r
	var add: int = [1, 2, 3, 3][r]
	match c.ty:
		"w":
			var w: Dictionary = D.WEAPONS[c.id]
			var cur: int = W.get(c.id, 0)
			var nl: int = mini(5, cur + add)
			return ["무기", w.n, (w.d if cur == 0 else "레벨 " + str(cur) + " → " + str(nl)) + (" (Lv " + str(nl) + "로 시작)" if cur == 0 and nl > 1 else ""), w.tag]
		"s":
			var s: Dictionary = D.STATS[c.id]
			var cur: int = SL.get(c.id, 0)
			return ["능력", s.n, s.d + (" ×" + str(add) if add > 1 else "") + " · Lv " + str(mini(5, cur + add)), ""]
		"b":
			var b: Dictionary = D.BOTS[c.id]
			return ["로봇 동료", b.n + (" ×" + str(add) if add > 1 else ""), b.d + " · 3대 모이면 " + b.up, b.tag]
		"c":
			return [D.CHARS[P.ch].n + " 전용", c.n, c.d, ""]
		"L":
			return ["전설", c.n, c.d, ""]
	return ["", c.n, c.d, ""]

func pick_card(i: int) -> void:
	if i < 0 or i >= cards.size():
		return
	var c: Dictionary = cards[i]
	var add: int = [1, 2, 3, 3][int(c.r)]
	var info := card_text(c)
	taken.append([info[1], int(c.r)])
	match c.ty:
		"w":
			W[c.id] = mini(5, int(W.get(c.id, 0)) + add)
		"s":
			var old: int = SL.get(c.id, 0)
			var nl: int = mini(5, old + add)
			SL[c.id] = nl
			var dl := nl - old
			var v: float = D.STATS[c.id].v * dl
			match c.id:
				"atk": ST.atk += v
				"cd": ST.cdm = maxf(0.4, ST.cdm - v)
				"spd": ST.spd += v
				"hp":
					P.mh += v
					P.hp += v
				"armor": ST.armor += v
				"regen": ST.regen += v
				"area": ST.area += v
				"proj": ST.proj = int(floor(nl * 0.5))
				"xp": ST.xpm += v
				"crit": ST.crit += v
				"sqatk": ST.sqatk += v
				"sqcap": ST.sqcap = int(ST.sqcap) + int(v)
		"b":
			for k in add:
				add_bot(c.id)
		"c":
			CA[c.id] = true
			match c.id:
				"s_crit": ST.crit += 0.12
				"s_critd": ST.critd += 0.6
				"r_spd": ST.spd += 0.12
				"r_hp", "d_hp":
					var hv := 30.0 if c.id == "r_hp" else 35.0
					P.mh += hv
					P.hp += hv
				"d_regen": ST.regen += 1.0
		"L":
			CA[c.id] = true
			match c.id:
				"L_army":
					var ks := D.BOTS.keys()
					for k in 3:
						ST.sqcap = maxi(int(ST.sqcap), SQ.size() + 1)
						add_bot(ks[rng.randi() % ks.size()])
				"L_wlv":
					for w in W:
						W[w] = mini(5, int(W[w]) + 1)
				"L_gamble":
					ST.proj = int(ST.proj) * 2 + 2
					ST.spd *= 0.75
				"L_berserk":
					ST.aspd *= 1.4
					ST.dmg_in *= 1.25
				"L_giant":
					P.mh += 100.0
					P.hp += 100.0
					ST.area += 0.3
				"L_star":
					for b in SQ:
						b.star = mini(3, int(b.star) + 1)
		"heal":
			P.hp = minf(P.mh, P.hp + P.mh * 0.5)
	_calc_syn()
	cards = []
	FX.append({"k": "ring", "p": P.p, "t": 0.5, "r": 90.0, "c": Color(D.RAR[int(c.r)].c)})

# ═════════ 진행 ═════════
func _physics_process(dt: float) -> void:
	if ext:
		return
	if scene != "game" or paused or won or P.hp <= 0 or not cards.is_empty():
		if not cards.is_empty():
			card_t += dt
		return
	if pend > 0:
		pend -= 1
		_open_cards("레벨 업!  Lv " + str(lvl - pend))
		return
	step(dt)

func step(dt: float) -> void:
	T += dt
	_grid_build()
	_input_move()
	var sp := max_speed()
	if P.on_mine != null and P.ch == "miner":
		sp *= 1.0
	P.spd_now = sp if mv.length() > 0.1 else 0.0
	P.p += mv * sp * dt
	if mv.length() > 0.1:
		face = mv.normalized()
	P.hp = minf(P.mh, P.hp + (ST.regen + (1.5 if syn.get("light", 0) >= 3 else 0.0)) * dt)
	P.hurt_t = maxf(0.0, P.hurt_t - dt)
	_director(dt)
	_passives(dt)
	_weapons(dt)
	_squad(dt)
	_enemies(dt)
	_projectiles(dt)
	if syn.get("bolt", 0) >= 5:
		bolt_t -= dt
		if bolt_t <= 0.0:
			bolt_t = 8.0
			var L := near(P.p, 600.0)
			L.shuffle()
			for i in mini(10, L.size()):
				FX.append({"k": "strike", "p": L[i].p, "t": 0.35})
				hurt(L[i], 40.0 * dmg_mul() * (1.0 + T / 300.0), "syn", false)
	if CA.has("L_nova"):
		nova_t -= dt
		if nova_t <= 0.0:
			nova_t = 15.0
			FX.append({"k": "ring", "p": P.p, "t": 0.6, "r": 700.0, "c": Color("#ffcc33")})
			for e in near(P.p, 700.0):
				hurt(e, 60.0 * dmg_mul() * (1.0 + T / 300.0), "syn", false)
	E = E.filter(func(e): return e.hp > 0)
	for f in FX:
		f.t -= dt
	FX = FX.filter(func(f): return f.t > 0.0)
	for q in TXT:
		q.t -= dt
		q.p += Vector2(0, -30) * dt
	TXT = TXT.filter(func(q): return q.t > 0.0)
	msg_t = maxf(0.0, msg_t - dt)
	cam.position = cam.position.lerp(P.p, minf(1.0, dt * 8.0))
	if T >= WIN_T and not won:
		_end(true)

func _end(win: bool) -> void:
	won = win
	if not win:
		P.hp = 0.0
	end_t = 0.0
	scene = "end"
	var R: Dictionary = REC.get(P.ch, {})
	R.runs = int(R.get("runs", 0)) + 1
	R.best = maxf(float(R.get("best", 0.0)), T)
	R.kills = maxi(int(R.get("kills", 0)), kills)
	if win:
		R.wins = int(R.get("wins", 0)) + 1
	REC[P.ch] = R
	_save_rec()

func _load_rec() -> void:
	if FileAccess.file_exists(SAVE_P):
		var f := FileAccess.open(SAVE_P, FileAccess.READ)
		var v = f.get_var()
		if v is Dictionary:
			REC = v

func _save_rec() -> void:
	if selftest:
		return
	var f := FileAccess.open(SAVE_P, FileAccess.WRITE)
	if f != null:
		f.store_var(REC)

# ═════════ 입력 ═════════
func _input_move() -> void:
	if auto:
		mv = _auto_dir()
		return
	var v := Vector2.ZERO
	if Input.is_key_pressed(KEY_W) or Input.is_key_pressed(KEY_UP):
		v.y -= 1
	if Input.is_key_pressed(KEY_S) or Input.is_key_pressed(KEY_DOWN):
		v.y += 1
	if Input.is_key_pressed(KEY_A) or Input.is_key_pressed(KEY_LEFT):
		v.x -= 1
	if Input.is_key_pressed(KEY_D) or Input.is_key_pressed(KEY_RIGHT):
		v.x += 1
	if joy_on:
		var dv := joy_p - joy_o
		if dv.length() > 8.0:
			v = dv / maxf(dv.length(), 60.0)
	elif mouse_hold and v == Vector2.ZERO:
		var w = get_global_mouse_position() - P.p
		if w.length() > 12.0:
			v = w.normalized()
	mv = v.limit_length(1.0)

# 자동 조종: 적을 피하면서 광산 · 힐팩 · 상자로 이동
func _auto_dir() -> Vector2:
	var rep := Vector2.ZERO
	for e in near(P.p, 240.0):
		var dv: Vector2 = P.p - (e.p as Vector2)
		var d := maxf(dv.length(), 8.0)
		rep += dv / d * (1.0 / d) * (3.0 if e.t == "boss" else 1.0)
	for b in EB:
		var dv: Vector2 = P.p - (b.p as Vector2)
		var d := maxf(dv.length(), 8.0)
		if d < 120.0:
			rep += dv / d * (1.5 / d)
	var tgt = null
	var bd := 1e9
	for q in PK:
		if q.k == "orb":
			continue
		var d := (q.p as Vector2).distance_to(P.p)
		if d < bd:
			bd = d
			tgt = q
	var att := Vector2.ZERO
	if tgt != null:
		var dv: Vector2 = (tgt.p as Vector2) - P.p
		if tgt.k == "mine" and dv.length() < 30.0:
			att = Vector2.ZERO
		else:
			att = dv.normalized() * 0.03
	var drift := Vector2.from_angle(T * 0.35) * 0.012
	if P.ch == "snipe" and rep.length() < 0.006:
		return Vector2.ZERO
	var v := rep * 2.2 + att + drift
	if tgt != null and tgt.k == "mine" and (tgt.p as Vector2).distance_to(P.p) < 30.0 and rep.length() < 0.02:
		return Vector2.ZERO
	return v.normalized() if v.length() > 0.001 else Vector2.ZERO

func _unhandled_input(ev: InputEvent) -> void:
	if ev is InputEventKey and ev.pressed and not ev.echo:
		var k: int = ev.keycode
		if scene == "game" and not cards.is_empty() and k >= KEY_1 and k <= KEY_3:
			pick_card(k - KEY_1)
			return
		if scene == "game" and (k == KEY_ESCAPE or k == KEY_P):
			paused = not paused
			return
		if scene == "lobby" and (k == KEY_ENTER or k == KEY_SPACE):
			start(sel_char)
			return
		if scene == "end" and (k == KEY_ENTER or k == KEY_SPACE):
			start(P.ch)
			return
	var ui_p = null
	if ev is InputEventMouseButton and ev.button_index == MOUSE_BUTTON_LEFT:
		if ev.pressed:
			ui_p = ev.position
		else:
			mouse_hold = false
	if ev is InputEventScreenTouch:
		if ev.pressed:
			if _hit_btn(_vp(ev.position)) != "":
				ui_p = ev.position
			elif scene == "game" and not joy_on:
				joy_on = true
				joy_id = ev.index
				joy_o = _vp(ev.position)
				joy_p = joy_o
		elif ev.index == joy_id:
			joy_on = false
			joy_id = -1
	if ev is InputEventScreenDrag and joy_on and ev.index == joy_id:
		joy_p = _vp(ev.position)
	if ui_p != null:
		var id := _hit_btn(_vp(ui_p))
		if id != "":
			_press(id)
		elif scene == "game" and cards.is_empty() and not paused and ev is InputEventMouseButton:
			mouse_hold = true

func _vp(p: Vector2) -> Vector2:
	# 입력 좌표는 이미 가상 화면 좌표예요
	return p

func _hit_btn(p: Vector2) -> String:
	for b in btns:
		if (b[0] as Rect2).has_point(p):
			return b[1]
	return ""

func _press(id: String) -> void:
	if id.begins_with("ch_"):
		sel_char = id.substr(3)
	elif id == "go":
		start(sel_char)
	elif id.begins_with("card_"):
		pick_card(int(id.substr(5)))
	elif id.begins_with("reroll_"):
		reroll(int(id.substr(7)))
	elif id == "pause":
		paused = true
	elif id == "resume":
		paused = false
	elif id == "quit" or id == "lobby":
		scene = "lobby"
		paused = false
		cards = []
	elif id == "retry":
		start(P.ch)

func _process(_dt: float) -> void:
	queue_redraw()

# ═════════ 그리기 ═════════
func _draw() -> void:
	btns.clear()
	var vs := get_viewport_rect().size
	if scene == "lobby":
		bx = get_canvas_transform().affine_inverse()
		draw_set_transform_matrix(bx)
		_lobby(vs)
		return
	bx = Transform2D.IDENTITY
	draw_set_transform_matrix(bx)
	_world(vs)
	bx = get_canvas_transform().affine_inverse()
	draw_set_transform_matrix(bx)
	if not cine:
		_hud(vs)
	if not cards.is_empty():
		_cards_ui(vs)
	elif paused:
		_pause_ui(vs)
	if scene == "end":
		_end_ui(vs)

const FONT_B := preload("res://fonts/NotoSansKR-Bold.otf")
const FONT_K := preload("res://fonts/NotoSansKR-Black.otf")
const FONT_M := preload("res://fonts/NotoSansKR-Medium.otf")
func F() -> Font:
	return FONT_B
func FT() -> Font:
	return FONT_K
func FM() -> Font:
	return FONT_M

func tx(s: String, p: Vector2, sz: int, c: Color, al := HORIZONTAL_ALIGNMENT_LEFT, w := -1.0) -> void:
	draw_string(F(), p, s, al, w, sz, c)

func txc(s: String, cx: float, y: float, sz: int, c: Color, f: Font = null) -> void:
	draw_string(f if f != null else F(), Vector2(cx - 1000.0, y), s, HORIZONTAL_ALIGNMENT_CENTER, 2000.0, sz, c)

func box(r: Rect2, bg: Color, bd: Color = Color(0, 0, 0, 0), w := 2.0, rad := 12.0) -> void:
	var sb := StyleBoxFlat.new()
	sb.bg_color = bg
	sb.border_color = bd
	sb.set_border_width_all(int(w) if bd.a > 0.0 else 0)
	sb.set_corner_radius_all(int(rad))
	sb.draw(get_canvas_item(), r)

func button(r: Rect2, id: String, label: String, main := false, sz := 20) -> void:
	btns.append([r, id])
	box(r, Color("#d9b04e") if main else Color(0.08, 0.11, 0.15, 0.95), Color("#ffd76a") if main else Color(1, 1, 1, 0.2), 2.0, 10.0)
	txc(label, r.get_center().x, r.get_center().y + sz * 0.36, sz, Color("#2a1a02") if main else Color.WHITE)

# ── 로봇 그림 (위에서 본 모습 · 앞쪽 +x) ──
func bot_art(p: Vector2, k: String, fa: float, s: float, col: Color, star: int = 1) -> void:
	draw_set_transform_matrix(bx * Transform2D(fa, Vector2(s, s), 0.0, p))
	var K := Color("#0e1420")
	var acc := Color(1, 1, 1, 0.9)
	match k:
		"guard", "melee", "shield":
			draw_colored_polygon(PackedVector2Array([Vector2(13, 0), Vector2(6, -12), Vector2(-10, -11), Vector2(-13, 0), Vector2(-10, 11), Vector2(6, 12)]), K)
			draw_colored_polygon(PackedVector2Array([Vector2(11, 0), Vector2(5, -10), Vector2(-8, -9), Vector2(-11, 0), Vector2(-8, 9), Vector2(5, 10)]), col)
			if k == "shield":
				draw_arc(Vector2(8, 0), 14, -1.2, 1.2, 10, Color("#dfe6f0"), 4.0)
			else:
				draw_rect(Rect2(3, -6, 5, 12), acc)
		"snipe", "gun", "frost", "turret":
			draw_rect(Rect2(-10, -10, 20, 20), K)
			draw_rect(Rect2(-9, -9, 18, 18), col)
			draw_rect(Rect2(2, -3, 18, 6), K)
			draw_rect(Rect2(16, -3, 4, 6), acc)
		"medic", "heal", "collect":
			draw_circle(Vector2.ZERO, 11, K)
			draw_circle(Vector2.ZERO, 9.5, col)
			draw_rect(Rect2(-1.5, -6, 3, 12), acc)
			draw_rect(Rect2(-6, -1.5, 12, 3), acc)
		"miner":
			draw_rect(Rect2(-12, -10, 24, 20), K)
			draw_rect(Rect2(-11, -9, 17, 18), col)
			draw_colored_polygon(PackedVector2Array([Vector2(6, -7), Vector2(17, 0), Vector2(6, 7)]), Color("#c8d0d8"))
		"runner":
			draw_colored_polygon(PackedVector2Array([Vector2(14, 0), Vector2(-8, -10), Vector2(-4, 0), Vector2(-8, 10)]), K)
			draw_colored_polygon(PackedVector2Array([Vector2(11, 0), Vector2(-6, -8), Vector2(-3, 0), Vector2(-6, 8)]), col)
		"flame", "bomb":
			draw_circle(Vector2.ZERO, 10, K)
			draw_circle(Vector2.ZERO, 8.5, col)
			draw_circle(Vector2(4, 0), 3.5, Color("#ffe26a"))
		_:
			draw_circle(Vector2.ZERO, 9, col)
	draw_set_transform_matrix(bx)
	if star > 1:
		for i in star - 1:
			draw_circle(p + Vector2(-5 + i * 10, -16 * s), 3.0, Color("#ffe14a"))

func _ground(vs: Vector2) -> void:
	var z := cam.zoom.x
	var half := vs / z / 2.0
	var c := cam.position
	draw_rect(Rect2(c - half - Vector2(80, 80), half * 2.0 + Vector2(160, 160)), Color("#262e24"))
	var s := 96.0
	var i0 := floori((c.x - half.x) / s) - 1
	var j0 := floori((c.y - half.y) / s) - 1
	var i1 := ceili((c.x + half.x) / s) + 1
	var j1 := ceili((c.y + half.y) / s) + 1
	for i in range(i0, i1):
		for j in range(j0, j1):
			if (i + j) % 2 == 0:
				draw_rect(Rect2(i * s, j * s, s, s), Color("#2b3428"))
			var h := absi((i * 73856093) ^ (j * 19349663)) % 23
			if h == 1:
				draw_rect(Rect2(i * s + 30, j * s + 40, 3, 7), Color(0.47, 0.59, 0.35, 0.4))
				draw_rect(Rect2(i * s + 36, j * s + 42, 3, 5), Color(0.47, 0.59, 0.35, 0.4))
			elif h == 7:
				draw_colored_polygon(_ell(Vector2(i * s + 50, j * s + 50), 10, 6), Color(0, 0, 0, 0.18))

func _ell(c: Vector2, rx: float, ry: float, n := 14) -> PackedVector2Array:
	var p := PackedVector2Array()
	for i in n:
		var a := TAU * i / n
		p.append(c + Vector2(cos(a) * rx, sin(a) * ry))
	return p

func _world(vs: Vector2) -> void:
	_ground(vs)
	# 줍는 것
	for q in PK:
		match q.k:
			"mine":
				var col := Color("#c08cff") if q.jack else Color("#f2a64e")
				draw_colored_polygon(_ell(q.p + Vector2(0, 10), 34, 12), Color(0, 0, 0, 0.3))
				draw_circle(q.p, 46, Color(col, 0.12 + 0.05 * sin(T * 4.0)))
				for c in [[-12.0, 6.0, 0.7], [12.0, 5.0, 0.6], [0.0, 0.0, 1.0]]:
					var px: float = q.p.x + c[0]
					var py: float = q.p.y + c[1]
					var h: float = 24.0 * c[2]
					var w: float = 10.0 * c[2]
					draw_colored_polygon(PackedVector2Array([Vector2(px, py - h), Vector2(px + w, py), Vector2(px, py + h * 0.35), Vector2(px - w, py)]), col.darkened(0.3))
					draw_colored_polygon(PackedVector2Array([Vector2(px, py - h), Vector2(px + w, py), Vector2(px, py)]), col.lightened(0.3))
				if q.prog > 0.0:
					draw_arc(q.p, 52, -PI / 2.0, -PI / 2.0 + TAU * q.prog, 40, Color("#ffe14a"), 5.0)
			"pack":
				var bob := sin(T * 3.0 + q.p.x) * 3.0
				draw_circle(q.p + Vector2(0, bob), 20, Color(0.55, 0.89, 0.55, 0.25))
				draw_rect(Rect2(q.p.x - 13, q.p.y - 13 + bob, 26, 26), Color("#f4fbff"))
				draw_rect(Rect2(q.p.x - 3.5, q.p.y - 10 + bob, 7, 20), Color("#e83a4a"))
				draw_rect(Rect2(q.p.x - 10, q.p.y - 3.5 + bob, 20, 7), Color("#e83a4a"))
			"orb":
				draw_circle(q.p, 7, Color(1, 0.95, 0.6, 0.4))
				draw_circle(q.p, 4, Color("#fff1a8"))
			"chest":
				var gc := Color("#ffcc33") if q.min >= 2 else Color("#c07aff")
				draw_circle(q.p, 30 + 4 * sin(T * 5.0), Color(gc, 0.25))
				draw_rect(Rect2(q.p.x - 16, q.p.y - 11, 32, 22), Color("#6a4a2a"))
				draw_rect(Rect2(q.p.x - 16, q.p.y - 11, 32, 7), gc)
				draw_rect(Rect2(q.p.x - 3, q.p.y - 4, 6, 7), gc)
	for m in MN:
		draw_circle(m.p, 9, Color("#1a3a5a"))
		draw_circle(m.p, 5, Color("#7ad8ff") if int(T * 4.0) % 2 == 0 else Color("#2a6aa8"))
	# 잔상
	for tr in TR:
		var a: float = clampf(tr.t / 1.2, 0.0, 1.0)
		draw_circle(tr.p, 12.0 * a + 3.0, Color(1.0, 0.55, 0.15, 0.35 * a))
	# 화염 장판
	if W.has("aura"):
		var r = (70.0 + 12.0 * W.aura) * area()
		draw_circle(P.p, r, Color(1.0, 0.45, 0.15, 0.14 + 0.04 * sin(T * 6.0)))
		draw_arc(P.p, r, 0, TAU, 48, Color(1.0, 0.55, 0.2, 0.5), 2.0)
	for u in TU:
		draw_circle(u.p, 12, Color("#3a2a10"))
		draw_circle(u.p, 9, Color("#c8a040"))
		draw_rect(Rect2(u.p.x - 2, u.p.y - 14, 4, 10), Color("#ffd76a"))
	# 적
	for e in E:
		var p: Vector2 = e.p
		var r: float = e.r
		draw_colored_polygon(_ell(p + Vector2(0, r * 0.8), r, r * 0.35, 10), Color(0, 0, 0, 0.25))
		var col: Color = Color.WHITE if e.flash > 0.0 else e.col
		if e.frz > 0.0:
			col = Color("#bfe8ff")
		var a = (P.p - p).angle()
		var pts := PackedVector2Array()
		for i in 6:
			pts.append(p + Vector2.from_angle(a + i * TAU / 6.0) * r)
		draw_colored_polygon(pts, Color("#1c0e14"))
		var pts2 := PackedVector2Array()
		for i in 6:
			pts2.append(p + Vector2.from_angle(a + i * TAU / 6.0) * (r - 2.5))
		draw_colored_polygon(pts2, col)
		draw_circle(p + Vector2.from_angle(a) * r * 0.4, r * 0.22, Color("#ffe26a"))
		if e.burn > 0.0:
			draw_circle(p + Vector2(0, -r), 3.0, Color("#ff7a3a"))
		if e.t == "elite" or e.t == "boss":
			draw_rect(Rect2(p.x - r, p.y - r - 10, r * 2.0, 4), Color(0, 0, 0, 0.6))
			draw_rect(Rect2(p.x - r, p.y - r - 10, r * 2.0 * maxf(0.0, e.hp / e.mh), 4), Color("#ff5a4a"))
	# 동료
	for b in SQ:
		if b.k == "bomb" and b.rt > 0.0:
			continue
		bot_art(b.p, b.k, b.fa if b.fa != 0.0 else ((b.p as Vector2) - P.p).angle() + PI / 2.0, 1.0 + 0.18 * (b.star - 1), Color(D.BOTS[b.k].col), b.star)
	# 칼날 · 위성
	if W.has("blade"):
		var n: int = 1 + W.blade
		for i in n:
			var a := T * 3.2 + i * TAU / n
			var bp = P.p + Vector2.from_angle(a) * 72.0 * area()
			draw_set_transform_matrix(bx * Transform2D(a * 3.0, Vector2.ONE * area(), 0.0, bp))
			draw_colored_polygon(PackedVector2Array([Vector2(16, 0), Vector2(0, -5), Vector2(-16, 0), Vector2(0, 5)]), Color("#dff0ff"))
			draw_set_transform_matrix(bx)
	if W.has("sat"):
		var n: int = 1 + W.sat / 2
		for i in n:
			var a := -T * 1.6 + i * TAU / n
			var sp = P.p + Vector2.from_angle(a) * 150.0 * area()
			draw_circle(sp, 16 * area(), Color(0.78, 0.69, 1.0, 0.3))
			draw_circle(sp, 10 * area(), Color("#c8b0ff"))
			draw_arc(sp, 14 * area(), 0, TAU, 16, Color("#ffffff"), 1.5)
	# 플레이어
	var C: Dictionary = D.CHARS[P.ch]
	draw_colored_polygon(_ell(P.p + Vector2(0, 14), 16, 5), Color(0, 0, 0, 0.3))
	draw_circle(P.p, 24, Color(Color(C.col), 0.15))
	if P.ch == "snipe" and P.focus > 0.05:
		draw_arc(P.p, 30, -PI / 2.0, -PI / 2.0 + TAU * P.focus, 30, Color("#ffe14a") if P.focus >= 0.99 else Color("#bff7fb"), 3.0)
	if P.ch == "guard":
		var need_r := 4 if CA.has("g_fast") else 5
		for i in need_r:
			draw_circle(P.p + Vector2(-((need_r - 1) * 7) / 2.0 + i * 7, 30), 2.5, Color("#ff7a3a") if i < P.rage else Color(1, 1, 1, 0.2))
	bot_art(P.p, P.ch, face.angle(), 1.5, Color("#ffffff") if P.hurt_t > 0.0 else Color(C.col))
	# 투사체
	for b in PR:
		var col: Color = b.col
		match b.k:
			"missile":
				draw_circle(b.p, 5, col)
				draw_line(b.p, (b.p as Vector2) - (b.v as Vector2).normalized() * 14.0, Color(col, 0.5), 3.0)
			"boom":
				draw_set_transform_matrix(bx * Transform2D(T * 14.0, Vector2.ONE, 0.0, b.p))
				draw_colored_polygon(PackedVector2Array([Vector2(12, 0), Vector2(-6, -9), Vector2(-2, 0), Vector2(-6, 9)]), col)
				draw_set_transform_matrix(bx)
			"shard", "pick":
				var d: Vector2 = (b.v as Vector2).normalized()
				draw_colored_polygon(PackedVector2Array([b.p + d * 8.0, b.p + d.orthogonal() * 3.0, b.p - d * 6.0, b.p - d.orthogonal() * 3.0]), col)
			_:
				draw_line(b.p, (b.p as Vector2) - (b.v as Vector2).normalized() * 12.0, Color(col, 0.5), 3.0)
				draw_circle(b.p, 3.5, col)
	for b in EB:
		draw_circle(b.p, 7, Color(1.0, 0.35, 0.25, 0.35))
		draw_circle(b.p, 4, Color("#ff8a6a"))
	# 효과
	for f in FX:
		match f.k:
			"pop":
				var q: float = 1.0 - f.t / 0.35
				for i in 6:
					draw_circle(f.p + Vector2.from_angle(i * TAU / 6.0) * q * 26.0, 3.0 * (1.0 - q) + 0.5, f.c)
			"ring":
				var q: float = clampf(1.0 - f.t / 0.4, 0.0, 1.0)
				draw_arc(f.p, f.r * (0.3 + 0.7 * q), 0, TAU, 48, Color(f.c, 1.0 - q), 4.0)
				draw_circle(f.p, f.r * (0.3 + 0.7 * q), Color(f.c, 0.15 * (1.0 - q)))
			"zap":
				var mid: Vector2 = ((f.a as Vector2) + (f.b as Vector2)) / 2.0 + Vector2(rng.randf_range(-10, 10), rng.randf_range(-10, 10))
				draw_polyline(PackedVector2Array([f.a, mid, f.b]), Color(1.0, 0.88, 0.3, f.t / 0.2), 3.0)
			"laser":
				var a: float = f.t / 0.3
				draw_line(f.a, f.b, Color(1.0, 0.95, 0.66, 0.35 * a), f.w * 2.0)
				draw_line(f.a, f.b, Color(1, 1, 1, a), f.w * 0.6)
			"whirl":
				var q: float = 1.0 - f.t / 0.45
				for i in 3:
					draw_arc(f.p, f.r * (0.4 + 0.6 * q) - i * 12.0, q * 8.0 + i, q * 8.0 + i + 4.0, 32, Color(0.6, 0.8, 1.0, 0.8 * (1.0 - q)), 6.0)
			"slash":
				draw_arc(f.p, 16, f.a - 1.0, f.a + 1.0, 10, Color(1, 1, 1, f.t / 0.15), 3.0)
			"flame":
				var q: float = 1.0 - f.t / 0.3
				draw_circle(f.p + Vector2.from_angle(f.a) * (20.0 + q * 90.0), 6.0 + q * 10.0, Color(1.0, 0.5 + 0.3 * (1.0 - q), 0.15, 0.6 * (1.0 - q)))
			"strike":
				var a: float = f.t / 0.35
				draw_line(f.p + Vector2(0, -500), f.p, Color(1.0, 0.95, 0.5, a), 5.0)
				draw_circle(f.p, 30.0 * (1.0 - a) + 10.0, Color(1.0, 0.9, 0.3, 0.5 * a))
	for q in TXT:
		txc(q.s, q.p.x, q.p.y, 16, Color(q.c, minf(1.0, q.t * 2.0)))

func _hud(vs: Vector2) -> void:
	# 경험치 바
	draw_rect(Rect2(0, 0, vs.x, 12), Color(0, 0, 0, 0.6))
	draw_rect(Rect2(0, 0, vs.x * clampf(xp / need(), 0.0, 1.0), 12), Color("#5ad8ff"))
	tx("Lv " + str(lvl), Vector2(20, 38), 20, Color("#e6f6ff"))
	var tl := maxf(0.0, T)
	txc("%d:%02d" % [int(tl / 60.0), int(tl) % 60], vs.x / 2.0, 46, 30, Color.WHITE, FT())
	txc("20:00 생존", vs.x / 2.0, 68, 13, Color(1, 1, 1, 0.45))
	tx("처치 " + str(kills), Vector2(vs.x - 220, 38), 18, Color("#ffd0c0"), HORIZONTAL_ALIGNMENT_RIGHT, 140)
	button(Rect2(vs.x - 66, 20, 46, 40), "pause", "Ⅱ", false, 18)
	# 체력
	var hw := 260.0
	var hp_r := Rect2(20, 52, hw, 14)
	draw_rect(hp_r, Color(0, 0, 0, 0.6))
	draw_rect(Rect2(hp_r.position, Vector2(hw * clampf(P.hp / P.mh, 0.0, 1.0), 14)), Color("#4cd06a"))
	tx(str(int(maxf(0.0, P.hp))) + " / " + str(int(P.mh)), Vector2(26, 64), 12, Color.WHITE)
	# 캐릭터 패시브 표시
	var C: Dictionary = D.CHARS[P.ch]
	var pt := ""
	match P.ch:
		"guard": pt = "분쇄 " + str(P.rage) + " / " + str(4 if CA.has("g_fast") else 5)
		"snipe": pt = "집중 " + str(int(P.focus * 100.0)) + "%"
		"runner": pt = "질주 보너스 +" + str(int(_run_bonus() * 90.0)) + "%"
		"miner": pt = "광산 " + str(PK.filter(func(q): return q.k == "mine").size()) + "개"
		"medic": pt = "힐팩 공격 +" + str(int(P.pkatk * 100.0)) + "%"
	tx(C.n + " · " + pt, Vector2(20, 88), 14, Color(C.col))
	# 무기 · 능력
	var y := 110.0
	for w in W:
		tx(D.WEAPONS[w].n + " Lv" + str(W[w]), Vector2(20, y), 13, Color(D.WEAPONS[w].col))
		y += 18.0
	# 군단
	if not SQ.is_empty():
		var bx := Rect2(16, vs.y - 64, 20 + 58 * 9, 48)
		box(bx, Color(0.03, 0.05, 0.08, 0.7), Color(1, 1, 1, 0.12), 1.0, 10.0)
		tx("군단 " + str(SQ.size()) + "/" + str(ST.sqcap), Vector2(26, vs.y - 70), 13, Color("#9fb0c0"))
		var x := 40.0
		for k in D.BOTS:
			var n := 0
			for b in SQ:
				if b.k == k:
					n += int(pow(3, int(b.star) - 1))
			if n == 0:
				continue
			bot_art(Vector2(x, vs.y - 40), k, -PI / 2.0, 0.9, Color(D.BOTS[k].col))
			tx("×" + str(n), Vector2(x + 14, vs.y - 34), 14, Color.WHITE)
			x += 58.0
	# 시너지
	var sy := 100.0
	var shown := false
	for k in D.TAGS:
		var n: int = syn.get(k, 0)
		if n <= 0:
			continue
		if not shown:
			box(Rect2(vs.x - 236, 84, 220, 24 + 22 * syn.keys().filter(func(q): return syn[q] > 0).size()), Color(0.03, 0.05, 0.08, 0.7), Color(1, 1, 1, 0.12), 1.0, 10.0)
			shown = true
		var on := n >= 3
		tx(D.TAGS[k].n, Vector2(vs.x - 224, sy + 12), 14, Color(D.TAGS[k].c) if on else Color("#c8d0d8"))
		for i in 5:
			draw_circle(Vector2(vs.x - 120 + i * 16, sy + 7), 5, (Color(D.TAGS[k].c) if on else Color("#9fb0c0")) if i < n else Color(1, 1, 1, 0.15))
		sy += 22.0
	if msg_t > 0.0:
		var a := minf(1.0, msg_t * 2.0)
		txc(msg_s, vs.x / 2.0, 110, 20, Color(1.0, 0.9, 0.6, a))
	if joy_on:
		draw_circle(joy_o, 60, Color(1, 1, 1, 0.08))
		draw_arc(joy_o, 60, 0, TAU, 32, Color(1, 1, 1, 0.25), 2.0)
		draw_circle(joy_o + (joy_p - joy_o).limit_length(60.0), 24, Color(1, 1, 1, 0.3))

func _cards_ui(vs: Vector2) -> void:
	var q := clampf(card_t * 3.0, 0.0, 1.0)
	draw_rect(Rect2(Vector2.ZERO, vs), Color(0.02, 0.03, 0.06, 0.74 * q))
	txc(card_title, vs.x / 2.0, vs.y * 0.14, 40, Color("#ffe9a0"), FT())
	txc("증강을 하나 골라요" + ("" if touch_ui else "  (1 · 2 · 3)"), vs.x / 2.0, vs.y * 0.14 + 34, 17, Color(1, 1, 1, 0.6), FM())
	var n := cards.size()
	var cw := minf(270.0, (vs.x - 60.0) / n - 22.0)
	var ch := minf(400.0, vs.y * 0.56)
	var gap := 22.0
	var x0 := vs.x / 2.0 - (cw * n + gap * (n - 1)) / 2.0
	var y0 := vs.y * 0.22
	var mp := get_viewport().get_mouse_position()
	for i in n:
		var c: Dictionary = cards[i]
		var info := card_text(c)
		var tier: int = int(c.r)
		var rc := Color(D.RAR[tier].c)
		var up := (1.0 - ease(clampf(card_t * 3.0 - i * 0.2, 0.0, 1.0), 0.4)) * 50.0
		var r := Rect2(x0 + i * (cw + gap), y0 + up, cw, ch)
		var hv := r.has_point(mp) and not touch_ui
		if hv:
			r = r.grow(6.0)
		btns.append([r, "card_" + str(i)])
		_card_frame(r, tier, hv)
		# 아이콘
		var ic := r.position + Vector2(r.size.x / 2.0, r.size.y * 0.27)
		draw_circle(ic, minf(64.0, cw * 0.24), Color(1, 1, 1, 0.045))
		var icol := rc
		if tier == 2:
			icol = Color.from_hsv(fmod(T * 0.08 + 0.75, 1.0), 0.35, 1.0)
		match c.ty:
			"b": bot_art(ic, c.id, -PI / 2.0, 2.6, Color(D.BOTS[c.id].col))
			"w": _wicon(ic, c.id, icol)
			"s": _sicon(ic, icol)
			"c": bot_art(ic, P.ch, -PI / 2.0, 2.3, Color(D.CHARS[P.ch].col))
			"L":
				var st := PackedVector2Array()
				for k in 10:
					st.append(ic + Vector2.from_angle(k * PI / 5.0 - PI / 2.0 + T * 0.6) * (40.0 if k % 2 == 0 else 17.0))
				draw_colored_polygon(st, icol)
			_:
				draw_rect(Rect2(ic - Vector2(6, 22), Vector2(12, 44)), Color("#e83a4a"))
				draw_rect(Rect2(ic - Vector2(22, 6), Vector2(44, 12)), Color("#e83a4a"))
		# 이름 · 칩 · 설명
		var ny := r.position.y + r.size.y * 0.53
		txc(info[1], r.get_center().x, ny, 25 if info[1].length() < 9 else 21, Color.WHITE, FT())
		var chips: Array = []
		if info[3] != "":
			chips.append([D.TAGS[info[3]].n.substr(2), Color(D.TAGS[info[3]].c)])
		chips.append([info[0], rc])
		var cwid := 74.0
		var cx := r.get_center().x - (chips.size() * (cwid + 8.0) - 8.0) / 2.0
		for chp in chips:
			var cr := Rect2(cx, ny + 14, cwid, 24)
			box(cr, Color(1, 1, 1, 0.07), Color(chp[1], 0.9), 1.5, 6.0)
			txc(chp[0], cr.get_center().x, cr.get_center().y + 5, 13, chp[1], F())
			cx += cwid + 8.0
		draw_multiline_string(FM(), Vector2(r.position.x + 30, ny + 70), info[2], HORIZONTAL_ALIGNMENT_CENTER, r.size.x - 60, 15, 4, Color(0.88, 0.92, 0.95, 0.9))
		txc(D.RAR[tier].n, r.get_center().x, r.end.y - 30, 14, rc, F())
		# 카드 바꾸기
		if rerolls > 0:
			var rb := Rect2(r.get_center().x - 32, r.end.y + 14, 64, 40)
			btns.append([rb, "reroll_" + str(i)])
			box(rb, Color("#2a2010"), Color("#c9a255"), 2.0, 8.0)
			draw_arc(rb.get_center(), 10, 0.5, 5.6, 16, Color("#ffd76a"), 3.0)
			var tip := rb.get_center() + Vector2.from_angle(0.5) * 10.0
			draw_colored_polygon(PackedVector2Array([tip + Vector2(-6, -2), tip + Vector2(5, -6), tip + Vector2(2, 5)]), Color("#ffd76a"))
	if rerolls > 0:
		txc("↻ 카드 바꾸기 · 남은 횟수 " + str(rerolls), vs.x / 2.0, y0 + ch + 92, 15, Color(1, 1, 1, 0.55), FM())

# 롤 증강처럼 등급별 테두리 (실버 · 골드 · 프리즘 · 전설)
const FRAME := [["#eef1f5", "#8a94a2", "#dfe4ea", "#6a7482"], ["#fff1b0", "#c9962e", "#ffe08a", "#8a5a14"], [], ["#7ff0ff", "#1a6aa8", "#ffcc66", "#ff5a3a"]]

func _fcol(tier: int, s: float) -> Color:
	if tier == 2:
		return Color.from_hsv(fmod(s * 0.9 + T * 0.12, 1.0), 0.32, 1.0)
	var st: Array = FRAME[tier]
	var x := clampf(s, 0.0, 1.0) * (st.size() - 1)
	var i := mini(int(x), st.size() - 2)
	return Color(st[i]).lerp(Color(st[i + 1]), x - i)

func _rrect(r: Rect2, rad: float) -> PackedVector2Array:
	var p := PackedVector2Array()
	var cs := [[r.end.x - rad, r.position.y + rad, -PI / 2.0], [r.end.x - rad, r.end.y - rad, 0.0], [r.position.x + rad, r.end.y - rad, PI / 2.0], [r.position.x + rad, r.position.y + rad, PI]]
	for c in cs:
		for k in 7:
			p.append(Vector2(c[0], c[1]) + Vector2.from_angle(c[2] + k * PI / 12.0) * rad)
	return p

func _card_frame(r: Rect2, tier: int, hv: bool) -> void:
	var fs := func(p: Vector2) -> float: return ((p.x - r.position.x) / r.size.x * 0.6 + (p.y - r.position.y) / r.size.y) / 1.6
	var gc: Color = Color(D.RAR[tier].c)
	# 바깥 빛
	for k in 4:
		var g := r.grow(4.0 + k * 5.0)
		draw_colored_polygon(_rrect(g, 22.0 + k * 5.0), Color(gc, (0.10 if tier >= 1 else 0.05) * (1.0 if not hv else 1.6) * (1.0 - k * 0.22)))
	# 테두리 (그라데이션)
	var op := _rrect(r, 20.0)
	var oc := PackedColorArray()
	for p in op:
		oc.append(_fcol(tier, fs.call(p)))
	draw_polygon(op, oc)
	# 안쪽 판
	var ir := r.grow(-9.0)
	var ip := _rrect(ir, 14.0)
	var icc := PackedColorArray()
	for p in ip:
		icc.append(Color("#17282c").lerp(Color("#0a1216"), (p.y - ir.position.y) / ir.size.y))
	draw_polygon(ip, icc)
	if tier == 2:
		for k in 9:
			var xt := ir.position.x + 30.0 + k * (ir.size.x - 20.0) / 8.0 + fmod(T * 30.0, 30.0)
			var a := Vector2(clampf(xt, ir.position.x + 4, ir.end.x - 4), ir.position.y + 6)
			var b := Vector2(clampf(xt - ir.size.y * 0.5, ir.position.x + 4, ir.end.x - 4), ir.end.y - 6)
			draw_line(a, b, Color.from_hsv(fmod(k * 0.11 + T * 0.1, 1.0), 0.5, 1.0, 0.07), 14.0)
	if tier == 3:
		for k in 5:
			draw_circle(r.position + Vector2(r.size.x / 2.0, r.size.y * 0.27), 40.0 + k * 22.0, Color(0.35, 0.85, 1.0, 0.05))
	# 안쪽 장식선 · 모서리 다이아
	var lr := r.grow(-19.0)
	var lp := _rrect(lr, 8.0)
	lp.append(lp[0])
	var lc := PackedColorArray()
	for p in lp:
		lc.append(Color(_fcol(tier, fs.call(p)), 0.8))
	draw_polyline_colors(lp, lc, 1.5)
	for cpt in [lr.position, Vector2(lr.end.x, lr.position.y), Vector2(lr.position.x, lr.end.y), lr.end]:
		var col := _fcol(tier, fs.call(cpt))
		draw_colored_polygon(PackedVector2Array([cpt + Vector2(0, -7), cpt + Vector2(7, 0), cpt + Vector2(0, 7), cpt + Vector2(-7, 0)]), col)

func _wicon(c: Vector2, id: String, col: Color) -> void:
	match id:
		"blade":
			for k in 3:
				var a := T * 2.0 + k * TAU / 3.0
				draw_colored_polygon(PackedVector2Array([c + Vector2.from_angle(a) * 46.0, c + Vector2.from_angle(a + 0.25) * 18.0, c + Vector2.from_angle(a - 0.25) * 18.0]), col)
			draw_circle(c, 12, col)
		"rifle", "laser":
			draw_rect(Rect2(c + Vector2(-38, -10), Vector2(64, 20)), col)
			draw_rect(Rect2(c + Vector2(26, -5), Vector2(16, 10)), col)
			if id == "laser":
				draw_line(c + Vector2(42, 0), c + Vector2(60, 0), Color(col, 0.6), 6.0)
		"chain":
			draw_colored_polygon(PackedVector2Array([c + Vector2(10, -48), c + Vector2(-22, 4), c + Vector2(2, 4), c + Vector2(-10, 48), c + Vector2(26, -8), c + Vector2(2, -8)]), col)
		"aura", "pulse":
			for k in 3:
				draw_arc(c, 14.0 + k * 14.0, 0, TAU, 32, Color(col, 1.0 - k * 0.25), 6.0)
		"missile":
			draw_colored_polygon(PackedVector2Array([c + Vector2(0, -46), c + Vector2(14, -18), c + Vector2(14, 24), c + Vector2(-14, 24), c + Vector2(-14, -18)]), col)
			draw_colored_polygon(PackedVector2Array([c + Vector2(-8, 24), c + Vector2(8, 24), c + Vector2(0, 46)]), Color("#ff7a3a"))
		"shard", "pick":
			for k in 5:
				var a := k * TAU / 5.0 - PI / 2.0
				draw_colored_polygon(PackedVector2Array([c + Vector2.from_angle(a) * 46.0, c + Vector2.from_angle(a + 0.3) * 14.0, c, c + Vector2.from_angle(a - 0.3) * 14.0]), col)
		"sat":
			draw_circle(c, 18, col)
			draw_arc(c, 38, 0, TAU, 32, Color(col, 0.7), 4.0)
			draw_circle(c + Vector2.from_angle(T * 2.0) * 38.0, 8, col)
		"boom":
			draw_arc(c, 34, -0.4, PI + 0.4, 20, col, 14.0)
		"mine":
			draw_circle(c, 26, col)
			draw_circle(c, 12, Color("#0a1216"))
			for k in 6:
				draw_line(c + Vector2.from_angle(k * TAU / 6.0) * 28.0, c + Vector2.from_angle(k * TAU / 6.0) * 42.0, col, 5.0)

func _sicon(c: Vector2, col: Color) -> void:
	draw_colored_polygon(PackedVector2Array([c + Vector2(0, -44), c + Vector2(34, -4), c + Vector2(12, -4), c + Vector2(12, 40), c + Vector2(-12, 40), c + Vector2(-12, -4), c + Vector2(-34, -4)]), col)

func _pause_ui(vs: Vector2) -> void:
	draw_rect(Rect2(Vector2.ZERO, vs), Color(0, 0, 0, 0.6))
	txc("일시정지", vs.x / 2.0, vs.y * 0.3, 42, Color.WHITE, FT())
	var y := vs.y * 0.38
	for t in taken:
		pass
	button(Rect2(vs.x / 2.0 - 120, y, 240, 54), "resume", "계속하기", true)
	button(Rect2(vs.x / 2.0 - 120, y + 70, 240, 54), "quit", "로비로 나가기")
	var s := "고른 증강 " + str(taken.size()) + "개 · 동료 " + str(SQ.size()) + "대 · 처치 " + str(kills)
	txc(s, vs.x / 2.0, y + 170, 16, Color(1, 1, 1, 0.7))

func _end_ui(vs: Vector2) -> void:
	end_t += get_process_delta_time()
	var a := clampf(end_t * 2.0, 0.0, 1.0)
	draw_rect(Rect2(Vector2.ZERO, vs), Color(0.02, 0.03, 0.06, 0.8 * a))
	if won:
		txc("생존 성공!", vs.x / 2.0, vs.y * 0.24, 66, Color(1.0, 0.91, 0.6, a), FT())
	else:
		txc("쓰러졌어요", vs.x / 2.0, vs.y * 0.24, 66, Color(1.0, 0.42, 0.36, a), FT())
	var s := "%d:%02d 생존 · Lv %d · 처치 %d · 동료 %d대" % [int(T / 60.0), int(T) % 60, lvl, kills, SQ.size()]
	txc(s, vs.x / 2.0, vs.y * 0.24 + 44, 20, Color(1, 1, 1, a))
	# 고른 증강
	var y := vs.y * 0.24 + 80
	var cnt := {}
	var order: Array = []
	for t in taken:
		if not cnt.has(t[0]):
			order.append(t[0])
		cnt[t[0]] = int(cnt.get(t[0], 0)) + 1
	var line := ""
	var n := 0
	for nm in order:
		line += nm + (" ×" + str(cnt[nm]) if cnt[nm] > 1 else "") + "   "
		n += 1
		if n % 6 == 0:
			txc(line, vs.x / 2.0, y, 14, Color(1, 1, 1, 0.7 * a))
			y += 20
			line = ""
			if y > vs.y * 0.66:
				break
	if line != "" and y <= vs.y * 0.66:
		txc(line, vs.x / 2.0, y, 14, Color(1, 1, 1, 0.7 * a))
	var R: Dictionary = REC.get(P.ch, {})
	txc("최고 기록 %d:%02d · 최다 처치 %d" % [int(float(R.get("best", 0.0)) / 60.0), int(R.get("best", 0.0)) % 60, int(R.get("kills", 0))], vs.x / 2.0, vs.y * 0.72, 16, Color("#ffd76a"))
	button(Rect2(vs.x / 2.0 - 250, vs.y * 0.78, 240, 56), "retry", "다시 하기", true)
	button(Rect2(vs.x / 2.0 + 10, vs.y * 0.78, 240, 56), "lobby", "로비")

func _lobby(vs: Vector2) -> void:
	draw_rect(Rect2(Vector2.ZERO, vs), Color("#05070d"))
	var t := Time.get_ticks_msec() / 1000.0
	for i in 140:
		var x := fmod(i * 97.0 + t * (4.0 + i % 5), vs.x)
		var y := fmod(i * 211.0, vs.y)
		draw_circle(Vector2(x, y), 1.0 + (i % 3) * 0.5, Color(1, 1, 1, 0.25 + 0.45 * absf(sin(t * 1.5 + i))))
	txc("Soroma Games", vs.x / 2.0, 70, 16, Color("#9fb0c0"))
	txc("KROMA", vs.x / 2.0, 140, 80, Color("#e6f6ff"), FT())
	var pts := PackedVector2Array()
	for k in 61:
		var x := vs.x / 2.0 - 240.0 + k * 8.0
		pts.append(Vector2(x, 162 + sin(x * 0.03 + t * 3.0) * 6.0))
	draw_polyline(pts, Color("#5ab0ff"), 3.0)
	txc("부대를 키워 밀려오는 파도를 버텨라", vs.x / 2.0, 196, 19, Color("#ffd76a"))
	# 캐릭터 고르기
	var n := D.CHAR_ORDER.size()
	var cw := minf(220.0, (vs.x - 60.0) / n - 12.0)
	var ch := 290.0
	var x0 := vs.x / 2.0 - (cw * n + 12.0 * (n - 1)) / 2.0
	for i in n:
		var id: String = D.CHAR_ORDER[i]
		var C: Dictionary = D.CHARS[id]
		var on := id == sel_char
		var r := Rect2(x0 + i * (cw + 12.0), 230, cw, ch)
		btns.append([r, "ch_" + id])
		box(r, Color("#16202c") if on else Color("#0e141c"), Color(C.col) if on else Color(1, 1, 1, 0.12), 3.0 if on else 1.0, 14.0)
		txc(C.role, r.get_center().x, r.position.y + 28, 14, Color(C.col))
		bot_art(r.position + Vector2(cw / 2.0, 92), id, -PI / 2.0 + (sin(t * 2.0) * 0.2 if on else 0.0), 3.0 if on else 2.6, Color(C.col))
		txc(C.n, r.get_center().x, r.position.y + 160, 25, Color.WHITE, FT())
		draw_multiline_string(FM(), Vector2(r.position.x + 10, r.position.y + 186), C.p, HORIZONTAL_ALIGNMENT_CENTER, cw - 20, 13, 4, Color(1, 1, 1, 0.72))
		txc("시작 무기 · " + D.WEAPONS[C.w].n, r.get_center().x, r.end.y - 34, 13, Color("#9fb0c0"))
		var R: Dictionary = REC.get(id, {})
		if R.has("best"):
			txc("최고 %d:%02d" % [int(float(R.best) / 60.0), int(R.best) % 60], r.get_center().x, r.end.y - 14, 12, Color("#ffd76a"))
	var C: Dictionary = D.CHARS[sel_char]
	txc(C.n + " · " + C.tip, vs.x / 2.0, 556, 16, Color(C.col))
	button(Rect2(vs.x / 2.0 - 150, 580, 300, 64), "go", "출격", true, 28)
	txc("WASD · 방향키 · 마우스 누르고 있기로 이동  ·  공격은 자동" if not touch_ui else "화면을 누르고 끌어서 이동 · 공격은 자동", vs.x / 2.0, 672, 14, Color(1, 1, 1, 0.45))

# ═════════ 자동 점검 (--selftest) ═════════
func _shot(name: String) -> void:
	await get_tree().process_frame
	await get_tree().process_frame
	var dir := ProjectSettings.globalize_path("res://shots")
	DirAccess.make_dir_recursive_absolute(dir)
	get_viewport().get_texture().get_image().save_png(dir + "/" + name + ".png")

func _selftest() -> void:
	await get_tree().process_frame
	await _shot("00_lobby")
	for ch in D.CHAR_ORDER:
		auto = true
		start(ch)
		rng.seed = 7
		var steps := 0
		# 모든 증강을 한 번씩 써 보기 (오류 찾기)
		for id in D.WEAPONS:
			if not D.WEAPONS[id].has("only") or D.WEAPONS[id].only == ch:
				W[id] = 3
		for id in D.BOTS:
			ST.sqcap = 30
			add_bot(id)
		for a in D.CHAR_AUG[ch]:
			cards = [{"ty": "c", "id": a[0], "n": a[1], "d": a[2], "r": 1}]
			pick_card(0)
		for a in D.LEGEND:
			cards = [{"ty": "L", "id": a[0], "n": a[1], "d": a[2], "r": 3}]
			pick_card(0)
		for id in D.STATS:
			cards = [{"ty": "s", "id": id, "r": 2}]
			pick_card(0)
		T = 280.0
		while T < 330.0 and P.hp > 0 and steps < 3000:
			if not cards.is_empty():
				pick_card(0)
			if pend > 0:
				pend -= 1
				_open_cards("레벨 업!")
				pick_card(rng.randi() % 3)
			step(1.0 / 30.0)
			steps += 1
		print("SELFTEST ", ch, " T=", int(T), " E=", E.size(), " Lv=", lvl, " kills=", kills, " squad=", SQ.size(), " hp=", int(P.hp))
		await _shot("01_game_" + ch)
		_open_cards("레벨 업!")
		reroll(1)
		card_t = 2.0
		await _shot("02_cards_" + ch)
		cards = []
	_end(true)
	await _shot("03_end")
	paused = false
	scene = "lobby"
	print("SELFTEST_DONE")
	get_tree().quit()
