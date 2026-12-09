extends Node2D
# KROMA · Soroma Games — 로봇 군단 서바이벌 (2차: 평타 · 루미 · 상점)

const D = preload("res://scripts/data.gd")
const IA = preload("res://scripts/item_atlas.gd")
const LA_S = preload("res://scripts/leg_art.gd")
var LA = LA_S.new()
var lg_atk_ms := -9999
var lg_sk_ms := -9999
# 전설 스킨 → 몸 그림 함수
const LG_FN := {"lg_yone": "draw_d", "lg_lava": "draw_l", "lg_blade": "draw_s1", "lg_moon": "draw_s2", "lg_stealth": "draw_r1",
	"lg_bolt": "draw_r2c", "lg_mine": "draw_m1d", "lg_gem": "draw_m2c", "lg_rain": "draw_d1d", "lg_petal": "draw_d2c",
	"lg_dragon": "draw_p1", "lg_alch": "draw_p2", "lg_neon": "draw_sh1", "lg_west": "draw_sh2", "lg_mech": "draw_e1", "lg_pirate": "draw_e2", "lg_star": "draw_g1", "lg_clock": "draw_g3"}
var item_tex = null
const WIN_T = 1200.0
const CELL = 80.0

var scene = "lobby"          # lobby · game · end
var lpage = "main"           # 로비: main · lumi · char
var sel_char = "guard"
var rng = RandomNumberGenerator.new()
var cam: Camera2D
var touch_ui = false
var auto = false             # 자동 조종 (점검 · 미리보기 영상)
var ext = false              # 바깥에서 한 칸씩 진행 (영상 만들기)
var cine = false             # 영상용: 화면 정보(HUD) 숨기기
var selftest = false

# ── 판 상태 ──
var T = 0.0
var P = {}
var ST = {}
var W = {}                   # 무기 id → 레벨
var WS = {}                  # 무기 타이머
var SL = {}                  # 능력 id → 레벨
var OH = {}                  # 평타 강화 id → 레벨
var CA = {}                  # 캐릭터 전용 · 전설 (id → 횟수)
var LU = {}                  # 이번 판 루미 (id → true)
var INV = {}                 # 상점 아이템 id → 단계
var SQ: Array = []
var E: Array = []
var PR: Array = []
var EB: Array = []
var PK: Array = []
var MN: Array = []
var MR: Array = []   # 마이너 폭탄 돌
var TR: Array = []
var TU: Array = []
var FX: Array = []
const HERO_S = 2.2
var TXT: Array = []
var detail_hold = false
var dmg_open = false   # 일시정지: 피해 상세
var shop_tab = "all"
var shop_sel = ""
var aug_sel = -1       # 일시정지: 누른 증강 (터치)
var cur_src = ""
var DMG = {}
var dmg_nums = true
var grid = {}
var uid = 0
var lvl = 1
var xp = 0.0
var kills = 0
var gold = 0
var pend = 0
var cards: Array = []
var card_title = ""
var card_t = 0.0
var rerolls = 3
var taken: Array = []         # [이름, 등급, 종류, id]
var spawn_acc = 0.0
var next_elite = 60.0
var EBM: Array = []   # 폭탄병 폭탄 (떨어질 자리)
var SHL: Array = []   # 방패병 위치 (보호막 범위)
var ev_n = 0          # 습격 이벤트
var bosses_done = 0
var won = false
var paused = false
var shop_open = false
var end_t = 0.0
var bolt_t = 8.0
var nova_t = 15.0
var surge_t = 10.0
var dash_t = 8.0
var syn = {}
var revives = 0
var msg_s = ""
var msg_t = 0.0
var mine_t = 10.0
var pack_t = 8.0
var mv = Vector2.ZERO
var face = Vector2.RIGHT
var face_goal = Vector2.RIGHT
var cam_base = 0.9
var hov_aug = -1
var tip_p = null          # 폰: 꾹 누른 자리 (설명 말풍선)
var tip_t0 = 0.0
var tipz: Array = []      # 꾹 눌러 설명을 볼 수 있는 칸들
# ── 과부하 (무제한 20분~) · 최종 보스 (시간 모드 마지막 1분) ──
var ovl = 0                  # 과부하 단계
var ovl_cine = 0.0           # 진입 연출 남은 시간
var ovl_cine_max = 1.0
var CU = {}                  # 저주
var fin_on = false
var shake = 0.0
var hole_t = 8.0
var storm_t = 1.0
var tstop_t = 20.0
var NQ: Array = []           # 연쇄 폭발 대기
var SPQ: Array = []          # 보스가 부른 졸개 대기
var banner = {}
var res = ""                 # 결과: lose · survive · win · endless
var fin_left = 0.0           # 최종 수호자 남은 체력 비율
var AW = {"pts": 0, "lv": 0}  # 각성
var vib_on = true
# ── 메타 진행 ──
var END = {}                 # 판 결과 보상 (등급 · 숙련 · 결정 · 도전)
var daily = false            # 이번 판이 일일 도전인지
var theme_keep = ""
var tut = false              # 튜토리얼 판
var tut_step = 0
var tut_t = 0.0
var tut_d = 0.0
var skin_prev = ""
var evo_prev = false
const EVO_T = 780.0   # 13분이 되면 전설 스킨 진화
var theme_prev = ""
var sbox_res = {}
var giveup_t = -99.0
var contx_t = -99.0
var sbox_t = -99.0
var sbox_multi: Array = []
var sbox_set = false
var tbox_res = {}
var tbox_t = -99.0
var gift_res: Dictionary = {}
var gift_t := -99.0
var tbox_list: Array = []
var tbox_snd := 0
var rob_sel = ""
var rob_sub = "mast"     # 로봇 탭: 숙련 · 스킨
var rob_skin = ""        # 로봇 탭에서 고른 스킨
var rob_live = false     # 미리보기 (움직임) 켜짐
var rdemo := {}          # (안 씀)
var demo := false        # 스킨 미리보기용 작은 게임 (저장 · 소리 · 화면 UI 없음)
var demo_m = null
var demo_sv: SubViewport = null
var demo_key := ""
var demo_seen := 0
var demo_mv := Vector2.ZERO
var demo_t := 0.0
var demo_ch := ""
var demo_sk := ""
const DEMO_LEN := 14.0
var demo_one := 0
# ── 소리 ──
var mus_a: AudioStreamPlayer
var mus_b: AudioStreamPlayer
var mus_cur = ""
var mus_fade = 0.0
var sfx_p: Array = []
var sfx_t = {}
var SFX = {}
var MUS = {}
var vol_m = 0.8              # 음악 크기 0~1
var vol_s = 0.8              # 효과음 크기
var gfx = 2                  # 그래픽: 0 낮음 · 1 보통 · 2 높음
var PDMG = {}                # 점검용: 받은 피해 출처
var hit_tag = ""              # 큰 알림 (최종 수호자 등)
const FIN_HP = 10.0

# ── 입력 ──
var joy_on = false
var joy_o = Vector2.ZERO
var joy_p = Vector2.ZERO
var joy_id = -1
var mouse_hold = false
var btns: Array = []
var bx = Transform2D.IDENTITY

# ── 기록 · 루미 ──
var REC = {}
var intro_fake = -1.0
var intro_t0 = 0.0
var magf = 1.0
var mode_min = 20
var lumi_view = false
var einfo_open = false
var einfo_t = 10
var einfo_m = 20
var theme_id = ""
var theme_tab = "base"
var skin_id = ""
var lumi_hov = ""
var lumi_info = ""
var inf_gold = false
# 테스트 모드 비밀번호 (해시만 저장 · 켤 때마다 확인)
const TPW_HASH = "34b820073649567478dc3d326b9fca268565c5ece0ce7da52000c8f69672691b"
var tpw_open = false
var shake_on = true
var tpw_err = false
var test_mast = false
var test_skin = false
var set_open = false
var LS = {"main": "atk", "key": "k_combo", "a": "a_ad", "b": "a_cd", "sub": "hp", "s": "h_hp"}
const SAVE_P = "user://kroma.save"
const RUN_P = "user://kroma_run.save"   # 진행 중인 판 (중간에 나가도 이어하기)
var run_info = {}                      # 로비 이어하기 버튼용 요약
var save_acc = 0.0
var save_note = -99.0

var gnode: Node2D = null
var gtex: ImageTexture = null
var gtex_key := ""
const GT_N := 64

func _ready() -> void:
	gnode = Node2D.new()
	gnode.set_script(load("res://scripts/ground.gd"))
	gnode.m = self
	gnode.show_behind_parent = true
	gnode.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	add_child(gnode)
	if demo:
		selftest = true
		ext = true
		auto = true
		cam = Camera2D.new()
		add_child(cam)
		cam.make_current()
		return
	LA.cv = self
	get_window().content_scale_size = Vector2i(1280, 720)
	get_window().content_scale_mode = Window.CONTENT_SCALE_MODE_CANVAS_ITEMS
	get_window().content_scale_aspect = Window.CONTENT_SCALE_ASPECT_EXPAND
	RenderingServer.set_default_clear_color(Color("#06080d"))
	touch_ui = DisplayServer.is_touchscreen_available() or OS.get_cmdline_user_args().has("--touchui")
	if OS.has_feature("mobile"):
		Engine.max_fps = 60
		Engine.physics_ticks_per_second = 60
	if touch_ui:
		get_window().content_scale_size = Vector2i(1440, 810)
	else:
		get_window().content_scale_size = Vector2i(1600, 900)
		if not OS.get_cmdline_user_args().has("--selftest") and DisplayServer.window_get_mode() == DisplayServer.WINDOW_MODE_WINDOWED:
			DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_MAXIMIZED)
	rng.randomize()
	_audio_init()
	cam = Camera2D.new()
	add_child(cam)
	cam.make_current()
	_wipe_once()
	_load_rec()
	_run_peek()
	acc = load("res://scripts/account.gd").new()
	acc.g = self
	add_child(acc)
	if not OS.get_cmdline_user_args().has("--selftest"):
		acc.boot()
	if OS.get_cmdline_user_args().has("--selftest"):
		selftest = true
		call_deferred("_selftest")
	else:
		_check_update()
		lpage = "intro"
		intro_t0 = Time.get_ticks_msec() * 0.001

# ═════════ 판 시작 ═════════
func start(ch: String) -> void:
	var C: Dictionary = D.CHARS[ch]
	sel_char = ch
	if not selftest:
		skin_id = _skin_for(ch)
	scene = "game"
	T = 0.0
	P = {"p": Vector2.ZERO, "hp": C.hp, "mh": C.hp, "base_hp": C.hp, "ch": ch, "rage": 0, "focus": 0.0, "keep": 0.0, "trail_t": 0.0, "on_mine": null, "spd_now": 0.0, "hurt_t": 0.0, "dbl": -1.0,
		"acd": 0.0, "acnt": 0, "combo_id": -1, "combo": 0, "rush": 0.0, "kbuf": 0.0, "hitspd": 0.0, "apstk": 0.0, "stk": 0.0, "ign_cd": 0.0, "burst": 0.0, "burst_cd": 0.0, "was_mv": false}
	ST = {"apen": 0.0, "ad": 1.0, "ap": 1.0, "aspd": 1.0, "crit": 0.05, "critd": 1.5, "spd": 1.0, "armor": C.armor, "dodge": 0.1 if ch == "shadow" else 0.0, "regen": 0.0, "cdm": 1.0, "area": 1.0,
		"ls": 0.0, "reflect": 0.0, "xpm": 1.0, "sqatk": 1.0, "sqcap": 12, "sqaspd": 1.0, "dmg_in": 1.0, "rage_need": 5, "heal": 1.0, "extra_shot": 0, "goldm": 1.0, "rng": 1.0, "shield": 0.0, "exec": 0.0, "bers": 0.0, "movedr": 0.0}
	W = {}
	if C.w != "":
		W[C.w] = 1
	WS = {}
	SL = {}
	OH = {}
	CA = {}
	LU = {}
	INV = {}
	for a in [SQ, E, PR, EB, PK, MN, MR, TR, TU, FX, TXT]:
		a.clear()
	lvl = 1
	xp = 0.0
	kills = 0
	gold = 99999 if inf_gold else 0
	pend = 0
	cards = []
	taken = []
	CDV = {}
	DMG = {}
	ACT_T = {}
	tslow_t = 0.0
	_run_clear()
	save_acc = 0.0
	dmg_open = false
	aug_sel = -1
	spawn_acc = 0.0
	next_elite = 60.0
	EBM.clear()
	HZ.clear()
	WARN.clear()
	SHL.clear()
	ev_n = 0
	bosses_done = 0
	won = false
	paused = false
	shop_open = false
	bolt_t = 8.0
	nova_t = 15.0
	surge_t = 10.0
	dash_t = 8.0
	revives = 0
	rerolls = 3
	mine_t = 8.0
	pack_t = 6.0
	syn = {}
	ovl = 0
	ovl_cine = 0.0
	CU = {}
	fin_on = false
	shake = 0.0
	hole_t = 8.0
	storm_t = 1.0
	tstop_t = 20.0
	NQ.clear()
	SPQ.clear()
	PDMG = {}
	banner = {}
	res = ""
	AW = {"pts": 0, "lv": 0}
	face = Vector2.RIGHT
	face_goal = Vector2.RIGHT
	cam.position = Vector2.ZERO
	cam_base = 0.85 if touch_ui else 0.9
	cam.zoom = Vector2(cam_base, cam_base)
	_apply_lumi()
	tut = false
	daily = false
	END = {}
	_apply_meta()
	_calc_syn()
	msg(C.n + " 출격! · " + C.tip)

func msg(s: String) -> void:
	msg_s = s
	msg_t = 3.0

# 레벨업이 느려졌어요: 한 판에 증강 약 20장
func need() -> float:
	return 15.0 + lvl * 14.0 + pow(lvl, 2.15)

# ═════════ 효율 (캐릭터와 잘 맞는 능력은 효과 1.5배) ═════════
func eff(k: String) -> float:
	if P.is_empty():
		return 1.0
	var b: float = 1.5 if (D.CHARS[P.ch].eff as Array).has(k) else 1.0
	return b * float(D.EFFM.get(P.ch, {}).get(k, 1.0))

func add_stat(k: String, v: float) -> void:
	var x = v * eff(k)
	match k:
		"ad": ST.ad += x
		"ap": ST.ap += x
		"aspd": ST.aspd += x
		"crit": ST.crit += x
		"critd": ST.critd += x
		"spd": ST.spd += x
		"hp":
			P.mh += x
			P.hp += x
		"armor": ST.armor += x
		"dodge": ST.dodge = minf(0.6, ST.dodge + x)
		"regen": ST.regen += x
		"cd": ST.cdm = maxf(0.4, ST.cdm - x)
		"area": ST.area += x
		"ls": ST.ls += x
		"reflect": ST.reflect += x
		"xp": ST.xpm += x
		"sq": ST.sqatk += x
		"rage": ST.rage_need = maxi(2, int(ST.rage_need) - 1)
		"apen": ST.apen = minf(0.6, ST.apen + x)
		"goldm": ST.goldm += x
		"shield": ST.shield += x
		"exec": ST.exec = minf(0.2, ST.exec + x * 0.5 if ST.exec > 0.0 else x)
		"bers": ST.bers += x
		"heal": ST.heal += x
		"movedr": ST.movedr = minf(0.3, ST.movedr + x)

# ═════════ 루미 ═════════
func lumi_find(id: String) -> Array:
	for t in D.LUMI:
		var L: Dictionary = D.LUMI[t]
		for row in ["key", "r1", "r2"]:
			for e in L[row]:
				if e[0] == id:
					return [t, row, e]
	return []

func _apply_lumi() -> void:
	for id in [LS.key, LS.a, LS.b, LS.s]:
		LU[id] = true
	var c: String = P.ch
	if LU.has("a_ad"): add_stat("ad", 0.12)
	if LU.has("a_as"): add_stat("aspd", 0.12)
	if LU.has("a_cr"): add_stat("crit", 0.08)
	if LU.has("a_rng"): ST.rng += 0.15
	if LU.has("a_cd"): add_stat("critd", 0.35)
	if LU.has("m_apL"): add_stat("ap", 0.12)
	if LU.has("m_cdL"): add_stat("cd", 0.08)
	if LU.has("m_arL"): add_stat("area", 0.12)
	if LU.has("k_arsenal"):
		var ks: Array = (D.WPN[c] as Array).filter(func(k): return not W.has(k))
		W[ks[rng.randi() % ks.size()]] = 2
	if LU.has("m_lvL"):
		for w in W:
			W[w] = mini(5, int(W[w]) + 1)
		if W.is_empty():
			W["chain"] = 1
	if LU.has("k_giant"):
		add_stat("hp", P.mh * 0.25 / eff("hp"))
	if LU.has("h_hp"): add_stat("hp", 60.0)
	if LU.has("h_ar"): add_stat("armor", 2.0)
	if LU.has("h_rg"): add_stat("regen", 1.0)
	if LU.has("h_ref"): ST.reflect += 0.15
	if LU.has("h_ls"): ST.ls += 0.02
	if LU.has("h_heal"): ST.heal += 0.3
	if LU.has("k_shadow"): add_stat("dodge", 0.15)
	if LU.has("s_spdL"): add_stat("spd", 0.10)
	if LU.has("s_dgL"): add_stat("dodge", 0.06)
	if LU.has("s_xpL"): ST.xpm += 0.10
	if LU.has("q_atk"): ST.sqatk += 0.15
	if LU.has("q_cap"): ST.sqcap = int(ST.sqcap) + 2
	if LU.has("q_spd"): ST.sqaspd += 0.15
	if LU.has("k_cmd"):
		var ks = D.BOTS.keys()
		for i in 2:
			add_bot(ks[rng.randi() % ks.size()])
	if LU.has("q_bomb"):
		add_bot("bomb")

# ═════════ 피해 계산 ═════════
func _bond() -> float:
	if not LU.has("k_bond"):
		return 0.0
	var n = 0
	for b in SQ:
		n += int(b.star)
	return 0.02 * n

func _medic() -> float:
	if P.ch != "medic":
		return 0.0
	return 0.0

# 메딕: 빛의 고동 적 최대 체력 비례 피해 (마법력이 절반 효율로 키워요 · 엘리트 · 보스는 1/4)
func medic_pct(L: int) -> float:
	var pct: float = 0.15 + 0.0125 * (L - 1) + (0.03 if uq("u_d_pct") else 0.0)
	if awk(3):
		pct += 0.03
	return pct * (1.0 + 0.5 * maxf(0.0, dmg_ap() - 1.0)) * (1.4 if CA.has("d_heart") else 1.0)

func dmg_ad() -> float:
	var m: float = ST.ad + _bond() + _medic() + (ST.bers if P.hp < P.mh * 0.5 else 0.0)
	if P.ch == "snipe":
		m += 0.7 * P.focus * (1.3 if CA.has("s_max") else 1.0)
	if P.ch == "runner":
		m += _run_bonus()
	return m

func dmg_ap() -> float:
	var m: float = ST.ap + _bond() + _medic() + P.apstk + (ST.bers if P.hp < P.mh * 0.5 else 0.0)
	if LU.has("k_surge") and surge_t > 7.0:
		m += 0.6
	if P.ch == "miner":
		m *= 1.2
	if uq("u_cap"):
		m *= 1.3
	return m

func _run_bonus() -> float:
	if P.ch != "runner":
		return 0.0
	# 질주 스택 + 이동 속도가 빠를수록 더 아프게 (후반 성장)
	return P.stk * 0.025 + maxf(0.0, ST.spd - 1.0) * 0.6

func run_max() -> int:
	return (35 if CA.has("r_limit") else 20) + (10 if awk(1) else 0) + (5 if uq("u_r_stk") else 0)

func aspd_mul() -> float:
	var m: float = ST.aspd
	if uq("u_mcrown") and float(P.get("shd", 0.0)) > 0.0:
		m += 0.3
	if P.rush > 0.0:
		m += 0.35
	if P.kbuf > 0.0:
		m += 0.2
	if LU.has("k_gale") and mv.length() > 0.1:
		m += 0.2
	if P.ch == "runner":
		m += P.stk * 0.03
	m += 0.02 * int(P.get("heat", 0))
	if CA.has("L_berserk"):
		m *= 1.4
	if P.ch == "runner" and P.burst > 0.0:
		m *= 2.0
	return m

func cd_mul() -> float:
	return ST.cdm

func max_speed() -> float:
	var s: float = float(D.CHARS[P.ch].sp) * ST.spd
	if P.hitspd > 0.0:
		s *= 1.3
	if float(P.get("kspd", 0.0)) > 0.0:
		s *= 1.15
	if uq("u_momentum"):
		s *= 1.0 + 0.1 * float(P.get("mom", 0.0))
	if uq("u_ooc") and T - float(P.get("lhit", -9.0)) >= 5.0:
		s *= 1.1
	if uq("u_p_valve") and P.ch == "pyro":
		s *= 1.0 + 0.3 * float(P.get("pr", 0.0))
	if float(P.get("rk_spd", 0.0)) > 0.0:
		s *= 1.2
	if P.ch == "pyro" and CA.has("p_spd") and float(P.get("pr", 0.0)) >= 0.5:
		s *= 1.15
	return s

func area() -> float:
	return ST.area

func sq_mul() -> float:
	var m: float = ST.sqatk * (1.0 + lvl * 0.05)
	if syn_n("steel") >= 5:
		m *= 1.5
	return m

# 모드: 시간 모드는 판 길이에 맞춰 난이도 곡선을 늘려요 (20분 기준) · 무제한은 계속 올라가요
func te_at(t: float) -> float:
	return t if mode_min <= 0 else t * 20.0 / float(mode_min)

func te() -> float:
	return te_at(T)

func win_t() -> float:
	return INF if mode_min <= 0 else mode_min * 60.0

func hscale_at(x: float) -> float:
	return 1.0 + x / 95.0 + pow(x / 330.0, 2.0)

func dscale_at(x: float) -> float:
	# 후반엔 더 가파르게 (풀템이면 무적이 되던 것 방지)
	return 1.35 * (1.0 + x / 170.0 + pow(x / 600.0, 2.0))

# 적 마법 저항: 시간이 갈수록 올라가요 · 엘리트 +10% · 보스 +20% · 마법 관통으로 무시
func mres_at(x: float, t: String) -> float:
	return minf(0.45, x / 1200.0 * 0.25) + (0.1 if t == "elite" else (0.2 if t == "boss" else 0.0))

func mres_of(e: Dictionary) -> float:
	return mres_at(te(), e.t)

# 계수: 기본 대비 늘어난 공격력 · 마법력 중 얼마나 받는지 (100% = 다 받음, 0% = 낭비)
# 마이너: 기본 50:50 · 공격력을 올리면 공격력 계수 100% · 마법력을 올리면 마법력 계수 100%
func miner_c() -> Vector2:
	return Vector2(1.0 if ST.ad > 1.001 else 0.5, 1.0 if ST.ap > 1.001 else 0.5)

func mkmul() -> float:
	var c = miner_c()
	return kmul(c.x, c.y)

func mmagf() -> float:
	var c = miner_c()
	return c.y / (c.x + c.y)

func kmul(ad_c: float, ap_c: float) -> float:
	return 1.0 + ad_c * (dmg_ad() - 1.0) + ap_c * (dmg_ap() - 1.0)

func hscale() -> float:
	return hscale_at(te())

func dscale() -> float:
	return dscale_at(te())

func mode_name(m: int) -> String:
	return "무제한" if m <= 0 else ("1시간" if m == 60 else str(m) + "분")

# ═════════ 시너지 ═════════
func _calc_syn() -> void:
	var s = {}
	for w in W:
		var tg: String = D.WEAPONS[w].tag
		s[tg] = int(s.get(tg, 0)) + 1
	for o in OH:
		var tg: String = D.ONHIT[o].tag
		s[tg] = int(s.get(tg, 0)) + 1
	for b in SQ:
		var tg: String = D.BOTS[b.k].tag
		s[tg] = int(s.get(tg, 0)) + int(b.star)
	syn = s

func syn_n(k: String) -> int:
	return int(syn.get(k, 0)) + (1 if LU.has("k_reson") else 0)

# ═════════ 격자 ═════════
func _grid_build() -> void:
	grid.clear()
	for e in E:
		var k = Vector2i(floori(e.p.x / CELL), floori(e.p.y / CELL))
		if grid.has(k):
			grid[k].append(e)
		else:
			grid[k] = [e]

func near(p: Vector2, r: float) -> Array:
	var o: Array = []
	var a = Vector2i(floori((p.x - r) / CELL), floori((p.y - r) / CELL))
	var b = Vector2i(floori((p.x + r) / CELL), floori((p.y + r) / CELL))
	var r2 = r * r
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
	var bd = r * r
	for e in near(p, r):
		var d = (e.p as Vector2).distance_squared_to(p)
		if d < bd:
			bd = d
			best = e
	return best

# ═════════ 피해 ═════════
# src: "atk" 평타 (치명타 가능) · "w" 무기 · "burn" · "syn" · "sq"
func hurt(e: Dictionary, dmg: float, src: String = "w") -> void:
	if e.hp <= 0:
		return
	if ST.get("exec", 0.0) > 0.0 and e.t != "boss" and e.hp - dmg > 0.0 and e.hp - dmg < e.mh * ST.exec:
		dmg = e.hp + 1.0
		TXT.append({"p": e.p + Vector2(0, -20), "s": "처형", "t": 0.6, "c": Color("#ff4a5a")})
		if uq("u_exheal"):
			heal(P.mh * 0.02)
	var d = dmg
	var cr = false
	var rsd = 0.0
	if (src == "w" or (src == "atk" and (P.ch == "pyro" or P.ch == "grav"))) and not (cur_src == "missile" and P.ch == "runner"):
		var rf = 1.0 - maxf(0.0, mres_of(e) - ST.apen) * magf
		rsd = d * (1.0 - rf)
		d *= rf
	var mine_src: bool = src == "atk" or src == "w" or src == "p"
	if not SHL.is_empty() and e.t != "shield":
		for sp3 in SHL:
			if (sp3 as Vector2).distance_to(e.p) < 150.0:
				d *= 0.65
				break
	if float(e.get("shred", 0.0)) > 0.0:
		d *= 1.4 if uq("u_m_quake") else 1.2
	if CA.has("gv_crush") and T - float(e.get("grav_t", -9.0)) < 0.3:
		d *= 1.25
	if mine_src:
		if uq("u_weak") and e.hp < e.mh * 0.5:
			d *= 1.15
		if uq("u_hunt") and (e.t == "elite" or e.t == "boss"):
			d *= 1.12
		if src == "w" and uq("u_void"):
			d += float(e.hp) * 0.01
	if src == "atk" and P.ch == "snipe":
		P.fhit = T
		P.focus = minf(1.0, P.focus + 0.06 * (2.0 if CA.has("s_fast") else 1.0) * (1.5 if awk(1) else 1.0))
	if src == "atk":
		if uq("u_titan"):
			d += P.mh * 0.01
		if uq("u_s_ambush") and T - maxf(float(P.get("lhit", -9.0)), float(P.get("amb_t", -9.0))) >= 3.0:
			d *= 1.8
			P.amb_t = T
			TXT.append({"p": e.p + Vector2(0, -26), "s": "매복", "t": 0.5, "c": Color("#7ad0a0")})
		P.hits = int(P.get("hits", 0)) + 1
		var bmi: float = 0.25 if (e.t == "boss" or e.get("fin", false)) else (0.5 if e.t == "elite" else 1.0)
		if uq("u_third") and int(P.hits) % 3 == 0:
			d += D.CHARS[P.ch].atk.dmg * dmg_ad() * 1.5 + float(e.mh) * 0.04 * bmi
		if uq("u_bork"):
			d += float(e.hp) * 0.06 * bmi
		if uq("u_s_steady") and P.ch == "snipe" and P.focus >= 0.99 and int(P.hits) % 4 == 0:
			FX.append({"k": "ring", "p": e.p, "t": 0.3, "r": 80.0, "c": Color("#9ae8ff")})
			var sdm: float = D.CHARS.snipe.atk.dmg * (1.0 + lvl * 0.12) * dmg_ad() * 1.5
			for q in near(e.p, 80.0):
				if not is_same(q, e):
					hurt(q, sdm, "syn")
			d += sdm
		if uq("u_heat"):
			P.heat = mini(10, int(P.get("heat", 0)) + 1)
			P.heat_t = 2.0
		if uq("u_mstorm") and int(P.hits) % 8 == 0:
			var keep_m = cur_src
			cur_src = "mstorm"
			FX.append({"k": "ring", "p": P.p, "t": 0.35, "r": 260.0, "c": Color("#7ad8ff")})
			for q in near(P.p, 260.0):
				if not is_same(q, e):
					FX.append({"k": "zap", "a": P.p, "b": q.p, "t": 0.18})
					hurt(q, D.CHARS[P.ch].atk.dmg * (1.0 + lvl * 0.12) * dmg_ad() * 3.5, "p")
			cur_src = keep_m
		if uq("u_storm") and int(P.hits) % 5 == 0:
			var ns = 0
			for q in near(e.p, 180.0):
				if not is_same(q, e) and ns < 3:
					ns += 1
					FX.append({"k": "zap", "a": e.p, "b": q.p, "t": 0.18})
					hurt(q, D.CHARS[P.ch].atk.dmg * dmg_ad() * 1.2, "syn")
	var crx: float = (clampf(1.0 - P.hp / P.mh, 0.0, 1.0) * 0.25) if uq("u_berserk") else 0.0
	if src == "atk" and rng.randf() < ST.crit + crx:
		d *= ST.critd * ((ST.critd + 0.3) / ST.critd if (uq("u_s_focus") and P.ch == "snipe" and P.focus >= 0.99) else 1.0)
		cr = true
		if LU.has("k_critrush"):
			P.rush = 3.0
	elif (src == "w" or src == "p") and rng.randf() < ST.crit + crx:
		# 무기 · 패시브 치명타: 치명 피해의 절반 효율
		d *= 1.0 + (ST.critd - 1.0) * (1.0 if uq("u_nova") else 0.5)
		cr = true
	if cr and src == "atk" and uq("u_judge"):
		if e.t == "boss" or e.get("fin", false):
			d *= 1.5
		elif e.t == "elite":
			d *= 2.0
		elif float(e.hp) - d < float(e.mh) * 0.3:
			d = maxf(d, float(e.hp) + 1.0)
			FX.append({"k": "slash", "p": e.p, "t": 0.15, "a": rng.randf() * TAU})
	var real: float = minf(d, float(e.hp))
	e.hp -= d
	e.flash = 0.1
	# 타격감: 평타는 살짝 밀치고, 큰 한 방 · 치명타는 불꽃이 튀어요
	if src == "atk" and P.ch != "pyro" and e.t != "boss" and not e.get("fin", false) and (e.kb as Vector2).length() < 20.0:
		var kd: Vector2 = (e.p as Vector2) - P.p
		if kd.length() > 1.0:
			e.kb = kd.normalized() * (55.0 if e.t != "elite" else 25.0)
	if (cr or d >= float(e.mh) * 0.25) and FX.size() < 240 and src != "burn":
		FX.append({"k": "spark", "p": e.p, "t": 0.18, "a": rng.randf() * TAU, "c": Color("#ffe14a") if cr else Color(1, 1, 1)})
	var sk: String = src if (src == "burn" or src == "syn") else (cur_src if cur_src != "" else "etc")
	if not DMG.has(sk):
		DMG[sk] = {"tot": 0.0, "n": 0, "r": 0.0, "mx": 0.0, "c": 0, "k": 0, "rs": 0.0, "t0": T}
	DMG[sk].tot += real
	DMG[sk].n += 1
	DMG[sk].r += real
	DMG[sk].mx = maxf(float(DMG[sk].mx), d)
	DMG[sk].rs += rsd
	if cr:
		DMG[sk].c += 1
	e["ls"] = sk
	if dmg_nums and not cr and src != "burn" and TXT.size() < 70 and d >= 1.0:
		TXT.append({"p": e.p + Vector2(rng.randf_range(-8, 8), -16), "s": str(int(round(d))), "t": 0.45, "c": Color(1, 1, 1, 0.85), "z": 12})
	if ST.ls > 0.0 and src != "burn":
		var lsv: float = d * ST.ls * (2.0 if T < float(P.get("lb_t", -9.0)) else 1.0)
		if uq("u_bt") or uq("u_mcrown"):
			var over: float = P.hp + lsv * ST.heal - P.mh
			if over > 0.0:
				P.shd = maxf(float(P.get("shd", 0.0)), minf(float(P.get("shd", 0.0)) + over, P.mh * (0.5 if uq("u_mcrown") else 0.25)))
		heal(lsv)
	if src == "atk" or src == "w" or src == "p":
		if syn_n("fire") >= 3:
			e.burn = maxf(e.burn, 3.0)
		if syn_n("ice") >= 3:
			e.slow = maxf(e.slow, 1.5)
		if syn_n("ice") >= 5 and rng.randf() < 0.1:
			e.frz = 1.2
			_sfx("freeze", -8.0, 0.25)
		if syn_n("bolt") >= 3 and rng.randf() < 0.25:
			var o = null
			for q in near(e.p, 150.0):
				if not is_same(q, e):
					o = q
					break
			if o != null:
				FX.append({"k": "zap", "a": e.p, "b": o.p, "t": 0.18})
				_shock(o)
				hurt(o, d * 0.5, "syn")
	if cr:
		TXT.append({"p": e.p + Vector2(0, -20), "s": str(int(round(d))) + "!", "t": 0.7, "c": Color("#ffe14a"), "z": 18})
		if uq("u_comet") and T >= float(P.get("comet_t", -9.0)):
			P.comet_t = T + 1.0
			_comet(e.p)
		if uq("u_crheal"):
			heal(minf(d * 0.05, P.mh * 0.03))
		if uq("u_czap"):
			for q in near(e.p, 150.0):
				if not is_same(q, e):
					FX.append({"k": "zap", "a": e.p, "b": q.p, "t": 0.18})
					hurt(q, d * 0.5, "syn")
					break
		if uq("u_csplash"):
			FX.append({"k": "ring", "p": e.p, "t": 0.25, "r": 60.0, "c": Color("#ff3a5a")})
			for q in near(e.p, 60.0):
				if not is_same(q, e):
					hurt(q, d * 0.4, "syn")
	if src == "atk" and uq("u_hydra"):
		for q in near(e.p, 70.0):
			if not is_same(q, e):
				hurt(q, d * 0.4, "syn")
	if src == "w" and uq("u_mgrail") and T >= float(P.get("grail_t", -9.0)):
		P.grail_t = T + 0.5
		heal(P.mh * 0.015)
	if src == "w" and uq("u_mstar"):
		P.star_n = int(P.get("star_n", 0)) + 1
		if int(P.star_n) % 5 == 0:
			var hp0: Vector2 = e.p
			FX.append({"k": "ring", "p": hp0, "t": 0.45, "r": 120.0, "c": Color("#8a5aff")})
			FX.append({"k": "ring", "p": hp0, "t": 0.3, "r": 60.0, "c": Color("#1a0a30")})
			var keep_s = cur_src
			cur_src = "mstar"
			for q in near(hp0, 130.0):
				q.p = (q.p as Vector2).lerp(hp0, 0.5)
				hurt(q, (80.0 + 10.0 * lvl) * dmg_ap(), "p")
			cur_src = keep_s
	if (src == "w" or src == "p") and uq("u_torment"):
		var bmt: float = 0.25 if (e.t == "boss" or e.get("fin", false)) else (0.5 if e.t == "elite" else 1.0)
		e.burn = maxf(float(e.burn), 4.0)
		e.bdmg = maxf(float(e.bdmg), float(e.mh) * 0.02 * bmt)
	if src == "w" and uq("u_echo") and T >= float(P.get("echo_t", 0.0)):
		P.echo_t = T + 6.0
		cdreg("u_echo", 6.0)
		var ne = 0
		for q in near(e.p, 200.0):
			if not is_same(q, e) and ne < 5:
				ne += 1
				FX.append({"k": "zap", "a": e.p, "b": q.p, "t": 0.2})
				hurt(q, 40.0 * dmg_ap() * 0.8, "syn")
	if mine_src:
		if src == "w" and uq("u_frost"):
			e.slow = maxf(e.slow, 1.0)
		if src == "w" and uq("u_mburst"):
			P.mb = int(P.get("mb", 0)) + 1
			if int(P.mb) >= 10:
				P.mb = 0
				FX.append({"k": "ring", "p": e.p, "t": 0.3, "r": 90.0, "c": Color("#d07aff")})
				for q in near(e.p, 90.0):
					hurt(q, 30.0 * dmg_ap(), "syn")
		if uq("u_bloodls") and P.hp < P.mh * 0.5:
			heal(d * 0.04)
	if e.hp <= 0:
		_kill(e)

# ═════════ 아이템 고유 효과 ═════════
var UQ = {}
func _uq_calc() -> void:
	UQ = {}
	for k in INV:
		if D.ITEMS.has(k) and D.ITEMS[k].has("u"):
			UQ[D.ITEMS[k].u[0]] = true
		if D.ITEMS.has(k):
			for u2 in D.ITEMS[k].get("keep", []):
				UQ[u2] = true

# 마력 혜성: 비스듬히 떨어져 주변을 터뜨려요
func _comet(at: Vector2) -> void:
	FX.append({"k": "comet", "p": at, "t": 0.45})
	var dmg: float = 45.0 * dmg_ap() * (1.0 + lvl * 0.08)
	for q in near(at, 95.0):
		hurt(q, dmg, "syn")
	_sfx("lg_boom", -16.0, 0.15)

func uq(k: String) -> bool:
	return UQ.has(k)

var chain_on = false
func _uq_kill(e: Dictionary) -> void:
	if uq("u_kheal"):
		heal(P.mh * 0.01)
	if uq("u_kspd"):
		P.kspd = 1.5
	if uq("u_soul") and float(P.get("soul", 0.0)) < 0.1:
		P.soul = float(P.get("soul", 0.0)) + 0.0005
		ST.ad += 0.0005
		ST.ap += 0.0005
	if uq("u_msoul") and float(P.get("msoul", 0.0)) < 0.2:
		P.msoul = float(P.get("msoul", 0.0)) + 0.002
		ST.ap += 0.002
	if uq("u_bounty"):
		if e.t == "elite":
			add_gold(25)
		elif e.t == "boss":
			add_gold(75)
	if uq("u_chain") and not chain_on and rng.randf() < 0.25:
		chain_on = true
		FX.append({"k": "ring", "p": e.p, "t": 0.3, "r": 70.0 * area(), "c": Color("#ff6a4a")})
		for q in near(e.p, 70.0 * area()):
			hurt(q, 40.0 * dmg_ap(), "syn")
		chain_on = false

func _uq_tick(dt: float) -> void:
	for k in ["kspd", "heat_t"]:
		if float(P.get(k, 0.0)) > 0.0:
			P[k] = float(P[k]) - dt
	if float(P.get("heat_t", 0.0)) <= 0.0:
		P.heat = 0
	if uq("u_momentum"):
		P.mom = minf(1.0, float(P.get("mom", 0.0)) + dt / 3.0) if mv.length() > 0.1 else 0.0
	if uq("u_warmog") and T - float(P.get("lhit", -9.0)) >= 3.0:
		heal(P.mh * 0.05 * dt)
	if uq("u_regenlow") and P.hp < P.mh * 0.3:
		heal(P.mh * 0.01 * dt)
	if uq("u_sun"):
		P.sun_t = float(P.get("sun_t", 0.0)) - dt
		if P.sun_t <= 0.0:
			P.sun_t = 1.0
			var keep = cur_src
			cur_src = "item"
			for q in near(P.p, 120.0 * area()):
				hurt(q, P.mh * 0.02 + 10.0 * dmg_ap(), "syn")
			cur_src = keep

func heal(v: float) -> void:
	P.hp = minf(P.mh, P.hp + v * ST.heal)

func _kill(e: Dictionary) -> void:
	kills += 1
	gold += 1
	_uq_kill(e)
	_sfx("kill", -10.0, 0.05)
	if e.has("ls") and DMG.has(e.ls):
		DMG[e.ls].k += 1
	if CA.has("X_blood") and float(P.get("blood", 0.0)) < 1.0:
		P.blood = float(P.get("blood", 0.0)) + 0.001
		ST.ad += 0.001
		ST.ap += 0.001
	if CA.has("X_nova") and rng.randf() < 0.2 and NQ.size() < 30:
		NQ.append(e.p)
	if P.ch == "runner" and LU.has("k_gale"):
		P.stk = minf(float(run_max()), P.stk + 1.0)
	if P.ch == "shadow":
		_sh_on_kill()
	var g: float = e.xp * ST.xpm * (1.0 + 0.05 * SQ.filter(func(b): return b.k == "collect").size())
	xp += g
	while xp >= need():
		xp -= need()
		lvl += 1
		pend += 1
		if uq("u_lvheal"):
			heal(P.mh * 0.2)
	if LU.has("a_kill"):
		P.kbuf = 2.0
	if LU.has("m_stk"):
		P.apstk = minf(0.25, P.apstk + 0.001)
	FX.append({"k": "pop", "p": e.p, "t": 0.35, "c": e.col, "r": e.r})
	if skin_id != "" and FX.size() < 260:
		var sk: Dictionary = SKN()
		if not sk.is_empty():
			var pc: Array = sk.get("pc", ["#ffffff", "#ffffff"])
			FX.append({"k": "skd", "p": e.p, "t": 0.5, "r": float(e.r), "s": str(sk.get("pj", "")), "c": Color(pc[0]), "c2": Color(pc[1]), "a": rng.randf() * TAU})
	if syn_n("fire") >= 5:
		FX.append({"k": "ring", "p": e.p, "t": 0.3, "r": 60.0 * area(), "c": Color("#ff7a3a")})
		for q in near(e.p, 60.0 * area()):
			hurt(q, 15.0 * dmg_ap(), "syn")
	if e.t == "elite":
		if rng.randf() < 0.35:
			PK.append({"k": "chest", "p": e.p, "t": 0.0, "min": 1})
		add_gold(50)
	if e.t == "boss":
		PK.append({"k": "chest", "p": e.p, "t": 0.0, "min": 2})
		add_gold(150)
		msg("수호자 박살! 보급 +150G")

func add_gold(v: int) -> void:
	var g = int(v * ST.goldm)
	gold += g
	TXT.append({"p": P.p + Vector2(0, -44), "s": "+" + str(g) + " G", "t": 1.0, "c": Color("#ffd76a")})

func hurt_player(d: float, pct: float = 0.0) -> void:
	if won or P.hp <= 0:
		return
	if float(P.get("inv", 0.0)) > 0.0:
		return
	var dg: float = ST.dodge + (0.15 if (P.ch == "runner" and CA.has("r_dodge") and mv.length() > 0.1) else 0.0) + (minf(0.15, float(P.stk) * 0.005) if (P.ch == "runner" and awk(2)) else 0.0)
	if rng.randf() < minf(dg, 0.4):
		TXT.append({"p": P.p + Vector2(0, -30), "s": "회피", "t": 0.5, "c": Color("#9ae0ff")})
		if uq("u_counter"):
			FX.append({"k": "ring", "p": P.p, "t": 0.25, "r": 80.0, "c": Color("#9ae0ff")})
			for q in near(P.p, 80.0):
				hurt(q, maxf(20.0, D.CHARS[P.ch].atk.dmg) * maxf(dmg_ad(), dmg_ap()) * 0.5, "syn")
		return
	P.lhit = T
	var ar: float = ST.armor + (3.0 if syn_n("steel") >= 3 else 0.0) + (3.0 if (LU.has("s_stop") and mv.length() < 0.1) else 0.0) + (minf(6.0, SQ.size()) if uq("u_squad") else 0.0)
	if CU.has("C_pierce"):
		ar *= 0.5
	if ST.movedr > 0.0 and mv.length() > 0.1:
		d *= 1.0 - ST.movedr
	var red: float = clampf(ar / (ar + 20.0), 0.0, 0.65) if ar > 0.0 else 0.0
	var x = maxf(1.0, (d * (1.0 - red) + P.mh * pct) * ST.dmg_in * (1.25 if CA.has("L_berserk") else 1.0))
	if CA.has("g_dr"):
		x *= 0.92
	if float(P.get("sh_veil", 0.0)) > 0.0:
		x *= 0.6
	if P.ch == "eng" and uq("u_j_plate") and _near_tur(140.0):
		x *= 0.8
	if P.ch == "grav" and uq("u_v_anchor") and _near_hole(60.0):
		x *= 0.8
	if P.on_mine != null and CA.has("m_safe"):
		x *= 0.6
	if LU.has("k_unyield") and P.hp < P.mh * 0.3:
		x *= 0.6
	if uq("u_tough"):
		x = minf(x, P.mh * 0.15)
	if uq("u_randuin"):
		x *= 0.85
	if uq("u_p_valve") and float(P.get("oh", 0.0)) > 0.0:
		x *= 0.7
	if uq("u_mfort"):
		P.fort_pool = float(P.get("fort_pool", 0.0)) + x * 0.4
		x *= 0.6
	var xr: float = x   # 보호막 전 피해 (반사 · 가시 계산용)
	if float(P.get("shd", 0.0)) > 0.0:
		var ab = minf(float(P.shd), x)
		P.shd = float(P.shd) - ab
		x -= ab
		if P.shd <= 0.0 and uq("u_shdboom"):
			FX.append({"k": "ring", "p": P.p, "t": 0.4, "r": 130.0, "c": Color("#7ad8ff")})
			for q in near(P.p, 130.0):
				hurt(q, P.mh * 0.1, "syn")
				q.kb = ((q.p as Vector2) - P.p).normalized() * 300.0
		# 보호막이 다 막아도 맞은 걸로 처리 (분쇄 · 가시 · 반사 · 피격 효과)
		x = maxf(x, 0.0)
	P.hp -= x
	PDMG[hit_tag] = float(PDMG.get(hit_tag, 0.0)) + x
	if uq("u_lifebow") and P.hp > 0.0 and P.hp < P.mh * 0.35 and T >= float(P.get("lb_cd", -99.0)):
		P.lb_cd = T + 45.0
		P.lb_t = T + 3.0
		cdreg("u_lifebow", 45.0)
		P.shd = float(P.get("shd", 0.0)) + P.mh * 0.3
		FX.append({"k": "ring", "p": P.p, "t": 0.5, "r": 90.0, "c": Color("#ff6a5a")})
		TXT.append({"p": P.p + Vector2(0, -40), "s": "생명선", "t": 0.8, "c": Color("#ff8a7a"), "z": 16})
	if uq("u_life") and P.hp > 0.0 and P.hp < P.mh * 0.3 and T >= float(P.get("life_cd", -99.0)):
		P.life_cd = T + 40.0
		cdreg("u_life", 40.0)
		P.shd = float(P.get("shd", 0.0)) + P.mh * 0.25
		FX.append({"k": "ring", "p": P.p, "t": 0.5, "r": 90.0, "c": Color("#4cd06a")})
		TXT.append({"p": P.p + Vector2(0, -40), "s": "생명줄", "t": 0.8, "c": Color("#4cd06a"), "z": 16})
	_sfx("hurt", -8.0, 0.25)
	if x >= P.mh * 0.06:
		_vib(40)
	P.hurt_t = 0.15
	if LU.has("s_hit"):
		P.hitspd = 2.0
	var rf: float = ST.reflect + (0.6 if CA.has("g_thorn") else 0.0)
	if rf > 0.0:
		for q in near(P.p, 70.0):
			hurt(q, xr * rf * 3.0, "syn")
			if uq("u_tslow"):
				q.slow = maxf(q.slow, 1.5)
	if P.ch == "guard":
		P.rage += 1
		if P.rage >= int(ST.rage_need):
			P.rage = 0
			lg_sk_ms = Time.get_ticks_msec()
			_whirl()
			if uq("u_g_heal"):
				heal(P.mh * 0.05)
			if CA.has("g_dbl"):
				P.dbl = 0.4
	if tut and P.hp < 1.0:
		P.hp = 1.0
	if P.hp <= 0 and P.get("wsrev", false):
		P.wsrev = false
		P.hp = P.mh * 0.3
		FX.append({"k": "ring", "p": P.p, "t": 0.6, "r": 260.0, "c": Color("#ffcc55")})
		msg("비상 재부팅")
		return
	if P.hp <= 0 and uq("u_ga") and not P.get("ga_used", false):
		P.ga_used = true
		cdreg("u_ga", 1e9)
		P.hp = P.mh * 0.5
		P.inv = 1.5
		FX.append({"k": "ring", "p": P.p, "t": 0.7, "r": 240.0, "c": Color("#fff1a8")})
		msg("부활 코어")
	if P.hp <= 0 and CA.has("X_undying") and not P.get("undy", false):
		P.undy = true
		cdreg("X_undying", 1e9)
		P.hp = P.mh
		shake = 0.8
		FX.append({"k": "ring", "p": P.p, "t": 0.8, "r": 900.0, "c": Color("#ff4a5a")})
		for q in near(P.p, 900.0):
			hurt(q, q.mh * (0.15 if q.t == "boss" else 2.0), "syn")
		msg("불사 회로")
		return
	if P.hp <= 0:
		if CA.has("L_rev") and revives < 1 + (1 if syn_n("light") >= 5 else 0):
			revives += 1
			P.hp = P.mh * 0.5
			FX.append({"k": "ring", "p": P.p, "t": 0.6, "r": 220.0, "c": Color("#fff1a8")})
			msg("부활")
			if revives >= 1 + (1 if syn_n("light") >= 5 else 0):
				cdreg("L_rev", 1e9)
		elif syn_n("light") >= 5 and revives == 0:
			revives = 1
			P.hp = P.mh * 0.5
			FX.append({"k": "ring", "p": P.p, "t": 0.6, "r": 220.0, "c": Color("#fff1a8")})
			msg("빛 시너지 · 부활")
		else:
			_end(false)

# ═════════ 마이너: 폭탄 돌 · 지진 ═════════
func _rock_dmg() -> float:
	return (40.0 + 6.0 * lvl) * mkmul() * (1.8 if uq("u_m_rock") else 1.0)

func _rock_boom(p: Vector2) -> void:
	var r: float = 85.0 * area() * (1.2 if uq("u_m_rock") else 1.0)
	FX.append({"k": "rockboom", "p": p, "t": 0.6, "r": r, "a": rng.randf() * TAU})
	shake = maxf(shake, 0.12)
	var keep = cur_src
	cur_src = "rock"
	magf = mmagf()
	for q in near(p, r):
		hurt(q, _rock_dmg(), "w")
	if uq("u_m_chain"):
		for k in 3:
			var cp2: Vector2 = p + Vector2.from_angle(rng.randf() * TAU) * r * rng.randf_range(0.6, 1.0)
			FX.append({"k": "rockboom", "p": cp2, "t": 0.45, "r": r * 0.5, "a": rng.randf() * TAU})
			for q in near(cp2, r * 0.5):
				hurt(q, _rock_dmg() * 0.6, "w")
	magf = 1.0
	cur_src = keep
	_sfx("mine", -8.0, 0.4)

func _miner_kit(dt: float, _moving: bool) -> void:
	# 폭탄 돌 던지기
	P.rk_t = float(P.get("rk_t", 1.5)) - dt
	if P.rk_t <= 0.0:
		P.rk_t = (3.0 if uq("u_m_chain") else 4.0) * cd_mul()
		var dir: Vector2 = face.normalized()
		MR.append({"p": P.p, "a": P.p, "b": P.p + dir * 300.0, "t": 0.0, "st": "fly", "life": 3.0})
	for r in MR:
		if r.st == "fly":
			r.t = float(r.t) + dt / 0.6
			var q: float = minf(1.0, r.t)
			r.p = (r.a as Vector2).lerp(r.b, q)
			var hit = false
			for e in near(r.p, 30.0):
				if (e.p as Vector2).distance_to(r.p) < 18.0 + float(e.r):
					hit = true
					break
			if hit:
				_rock_boom(r.p)
				r.done = true
			elif q >= 1.0:
				r.st = "land"
		else:
			r.life = float(r.life) - dt
			if (r.p as Vector2).distance_to(P.p) < 30.0:
				# 주우면 보상
				r.done = true
				heal(P.mh * 0.06)
				if float(P.get("rk_ap", 0.0)) < 0.3:
					P.rk_ap = float(P.get("rk_ap", 0.0)) + 0.01
					ST.ap += 0.01
				P.rk_spd = 2.0
				FX.append({"k": "ring", "p": P.p, "t": 0.35, "r": 50.0, "c": Color("#ffd25a")})
				var rkn: int = int(round(float(P.get("rk_ap", 0.0)) * 100.0))
				TXT.append({"p": P.p + Vector2(0, -34), "s": ("마법력 +1% (" + str(rkn) + "/30)") if rkn < 30 or float(P.get("rk_full", 0.0)) <= 0.0 else "체력 회복", "t": 0.9, "c": Color("#d0a0ff")})
				if rkn >= 30:
					P.rk_full = 1.0
				_sfx("coin", -8.0)
			elif r.life <= 0.0:
				_rock_boom(r.p)
				r.done = true
	MR = MR.filter(func(r): return not r.has("done"))
	P.rk_spd = maxf(0.0, float(P.get("rk_spd", 0.0)) - dt)
	# 지진
	P.qk_t = float(P.get("qk_t", 3.0)) - dt
	if P.qk_t <= 0.0:
		P.qk_t = 7.0 * cd_mul()
		cdreg("m_quake", 7.0 * cd_mul())
		var rr: float = 190.0 * area() * (1.3 if uq("u_m_quake") else 1.0)
		FX.append({"k": "quake", "p": P.p, "t": 0.6, "r": rr})
		shake = maxf(shake, 0.2)
		var keep = cur_src
		cur_src = "quake"
		for q in near(P.p, rr):
			q.slow = maxf(q.slow, 1.5)
			q.shred = 4.0
			magf = mmagf()
			hurt(q, (12.0 + 2.0 * lvl) * mkmul(), "w")
			magf = 1.0
		cur_src = keep
		_sfx("boss", -14.0, 0.8)

# ═════════ 파이롯: 화염 방사 · 압력 · 과열 폭발 ═════════
func pyro_col(pr: float) -> Color:
	if pr < 0.5:
		return Color("#ff9a3a").lerp(Color("#ff3a2a"), pr * 2.0)
	return Color("#ff3a2a").lerp(Color("#2a7aff"), clampf((pr - 0.5) * 2.5, 0.0, 1.0))

func _pyro_rng() -> float:
	return D.CHARS.pyro.atk.rng * (1.3 if CA.has("p_long") else 1.0) * sqrt(area())

func _pyro_half() -> float:
	return 0.5 * (1.4 if CA.has("p_wide") else 1.0)

# ═════════ 중력술사: 블랙홀 ═════════
func _grav_var() -> String:
	if P.get("ch", "") != "grav":
		return ""
	return {"lg_star": "star", "lg_clock": "clock"}.get(skin_id, "")

func _hole_r() -> float:
	return 130.0 * area() * (1.4 if awk(1) else 1.0) * (1.3 if CA.has("gv_size") else 1.0)

func _near_hole(r: float) -> bool:
	for h in P.get("holes", []):
		if (h.p as Vector2).distance_to(P.p) < r + _hole_r():
			return true
	return false

func _hole_spot(avoid: Vector2) -> Vector2:
	# 가까운 적 중 주변에 적이 가장 많은 곳
	var best: Vector2 = P.p + face * 160.0
	var bn = -1
	var L: Array = near(P.p, 520.0)
	var step: int = maxi(1, L.size() / 24)
	for i in range(0, L.size(), step):
		var ep: Vector2 = L[i].p
		if avoid != Vector2.INF and ep.distance_to(avoid) < _hole_r() * 1.2:
			continue
		var n: int = near(ep, 110.0).size()
		if n > bn:
			bn = n
			best = ep
	return best

func _grav_kit(dt: float) -> void:
	var HO: Array = P.get("holes", [])
	P.hole_cd = float(P.get("hole_cd", 3.0)) - dt
	if P.hole_cd <= 0.0 and not near(P.p, 520.0).is_empty():
		P.hole_cd = 8.0 * cd_mul() * (0.8 if CA.has("gv_cd") else 1.0)
		var dur: float = 2.0 + (1.0 if CA.has("gv_dur") else 0.0)
		var p1: Vector2 = _hole_spot(Vector2.INF)
		HO.append({"p": p1, "t": dur, "d0": dur, "tk": 0.0})
		if awk(3):
			HO.append({"p": _hole_spot(p1), "t": dur, "d0": dur, "tk": 0.0})
		_sfx("lg_whoosh", -8.0, 0.1)
	var keep = cur_src
	cur_src = "hole"
	var R: float = _hole_r()
	var pull: float = 150.0 * (1.5 if CA.has("gv_pull") else 1.0)
	var tick: float = 10.0 * (1.0 + lvl * 0.12) * dmg_ap() * 0.25
	var alive: Array = []
	for h in HO:
		h.t -= dt
		h.tk -= dt
		var hp: Vector2 = h.p
		var dotick: bool = h.tk <= 0.0
		if dotick:
			h.tk = 0.25
			P.hole_max = maxi(int(P.get("hole_max", 0)), near(hp, R).size())
		for e in near(hp, R):
			var dv: Vector2 = hp - (e.p as Vector2)
			var L: float = dv.length()
			if L > 4.0:
				var bm: float = 0.25 if e.t == "boss" else (0.5 if e.t == "elite" else 1.0)
				e.p += dv / L * minf(L, pull * bm * dt * (0.6 + 0.8 * (1.0 - L / R)))
			e.grav_t = T
			if dotick:
				hurt(e, tick, "w")
		if h.t <= 0.0:
			_hole_boom(hp, R)
		else:
			alive.append(h)
	P.holes = alive
	cur_src = keep

func _hole_boom(hp: Vector2, R: float) -> void:
	var d: float = 45.0 * (1.0 + lvl * 0.12) * dmg_ap() * (1.5 if CA.has("gv_boom") else 1.0) * (1.4 if uq("u_v_core") else 1.0)
	FX.append({"k": "hboom", "p": hp, "t": 0.45, "r": R})
	shake = maxf(shake, 0.25)
	_sfx("lg_boom", -8.0, 0.1)
	for e in near(hp, R * 1.15):
		hurt(e, d, "w")
		if awk(2):
			e.slow = maxf(float(e.get("slow", 0.0)), 2.0)
	if CA.has("gv_shd"):
		P.shd = minf(float(P.get("shd", 0.0)) + P.mh * 0.05, P.mh * 0.4)

func _hole_draw() -> void:
	var gv: String = _grav_var()
	if gv != "":
		_hole_draw_leg(gv)
		return
	var cc: Color = Color(SKN().a) if skin_id != "" else Color("#8a5aff")
	var c2: Color = cc.lightened(0.5)
	var tm: float = Time.get_ticks_msec() * 0.001
	var R: float = _hole_r()
	for h in P.get("holes", []):
		var c: Vector2 = h.p
		var q: float = 1.0 - float(h.t) / float(h.d0)
		var g: float = clampf(q * 6.0, 0.0, 1.0)
		draw_circle(c, R * g, Color(cc, 0.07 + 0.06 * q))
		for k in 4:
			var rr: float = R * g * (1.0 - fmod(tm * 0.9 + k * 0.25, 1.0))
			draw_arc(c, rr, 0, TAU, 40, Color(c2, 0.12 + 0.35 * (1.0 - rr / R)), 1.5, true)
		for k in 12:
			var a: float = k * TAU / 12.0 + tm * 3.0
			var rr2: float = R * g * (1.0 - fmod(tm * 1.3 + k * 0.083, 1.0))
			draw_circle(c + Vector2.from_angle(a + rr2 * 0.01) * rr2, 1.8, Color(c2, 0.8))
		var core: float = 18.0 + 8.0 * q
		draw_circle(c, core + 8.0 + 4.0 * sin(tm * 10.0), Color(cc, 0.4))
		draw_circle(c, core, Color("#05020c"))
		draw_arc(c, core + 1.0, 0, TAU, 24, Color(c2, 0.9), 2.0, true)
		draw_arc(c, core + 5.0, tm * 4.0, tm * 4.0 + 2.2, 16, Color(c2, 0.7), 1.5, true)

func _star5r(c: Vector2, r: float, col: Color, rot: float) -> void:
	var p = PackedVector2Array()
	for i in 10:
		p.append(c + Vector2.from_angle(rot + i * PI / 5.0 - PI / 2.0) * (r if i % 2 == 0 else r * 0.45))
	draw_colored_polygon(p, col)

# 전설 스킨 블랙홀: 별자리 = 소용돌이 은하 · 시계공 = 바늘 도는 시계판
func _hole_draw_leg(gv: String) -> void:
	var tm: float = Time.get_ticks_msec() * 0.001
	var R: float = _hole_r()
	for h in P.get("holes", []):
		var c: Vector2 = h.p
		var q: float = 1.0 - float(h.t) / float(h.d0)
		var g: float = clampf(q * 6.0, 0.0, 1.0)
		var Rg: float = R * g
		if gv == "star":
			draw_circle(c, Rg, Color(0.25, 0.3, 0.8, 0.10 + 0.05 * q))
			for arm in 3:
				var pts = PackedVector2Array()
				for i in 24:
					var u: float = i / 23.0
					var a: float = arm * TAU / 3.0 + tm * 2.2 + u * 4.2
					pts.append(c + Vector2.from_angle(a) * Rg * (0.12 + 0.88 * u))
				draw_polyline(pts, Color(0.6, 0.8, 1.0, 0.35), 6.0, true)
				draw_polyline(pts, Color(1.0, 0.85, 0.95, 0.7), 1.6, true)
			for k in 14:
				var a2: float = k * 2.39 + tm * (1.0 + (k % 3) * 0.6)
				var rr: float = Rg * (1.0 - fmod(tm * 0.6 + k * 0.071, 1.0))
				_star5r(c + Vector2.from_angle(a2) * rr, 2.6, Color(1, 0.95, 0.7, 0.9), tm * 2.0 + k)
			draw_circle(c, 26.0, Color(1.0, 0.8, 1.0, 0.35))
			draw_circle(c, 17.0, Color("#05020c"))
			draw_arc(c, 18.0, 0, TAU, 24, Color(1.0, 0.9, 0.6, 0.95), 2.0, true)
		else:
			var GD = Color("#ffd86a")
			draw_circle(c, Rg, Color(0.16, 0.54, 0.54, 0.12 + 0.05 * q))
			draw_arc(c, Rg, 0, TAU, 48, Color(GD, 0.8), 3.0, true)
			draw_arc(c, Rg - 7.0, 0, TAU, 48, Color(GD, 0.35), 1.2, true)
			for i in 12:
				var a3: float = i * TAU / 12.0
				var L: float = 14.0 if i % 3 == 0 else 7.0
				draw_line(c + Vector2.from_angle(a3) * (Rg - 4.0), c + Vector2.from_angle(a3) * (Rg - 4.0 - L), Color(GD, 0.85), 2.4 if i % 3 == 0 else 1.4)
			# 거꾸로 빨리 도는 바늘 (시간이 감김)
			draw_line(c, c + Vector2.from_angle(-tm * 9.0) * Rg * 0.8, Color(GD, 0.95), 3.0)
			draw_line(c, c + Vector2.from_angle(-tm * 2.0) * Rg * 0.55, Color(GD, 0.95), 5.0)
			for k in 6:
				var a4: float = k * TAU / 6.0 + tm * 1.6
				var rr2: float = Rg * (1.0 - fmod(tm * 0.8 + k * 0.166, 1.0))
				draw_arc(c + Vector2.from_angle(a4) * rr2, 4.0, 0, TAU, 8, Color("#c8913a", 0.9), 2.0, true)
			draw_circle(c, 14.0, Color("#0a1414"))
			draw_arc(c, 15.0, 0, TAU, 24, GD, 2.4, true)
			draw_circle(c, 4.0, GD)

# ═════════ 엔지니어: 포탑 설치 ═════════
func _eng_var() -> String:
	if P.get("ch", "") != "eng":
		return ""
	return {"lg_mech": "mech", "lg_pirate": "pirate"}.get(skin_id, "")

func _tur_max() -> int:
	return 3 + (1 if awk(1) else 0) + (1 if CA.has("e_more") else 0)

func _tur_life() -> float:
	return 15.0 + (6.0 if CA.has("e_life") else 0.0) + (4.0 if uq("u_j_ovl") else 0.0)

func _tur_dmg() -> float:
	return 13.0 * (1.0 + lvl * 0.12) * dmg_ad() * (1.4 if CA.has("e_dmg") else 1.0) * (1.35 if uq("u_j_ctrl") else 1.0)

func _near_tur(r: float) -> bool:
	for tu in P.get("tur", []):
		if (tu.p as Vector2).distance_to(P.p) < r:
			return true
	return false

func _tur_gone(tu: Dictionary) -> void:
	FX.append({"k": "ring", "p": tu.p, "t": 0.3, "r": 30.0, "c": Color("#f0a030")})
	if CA.has("e_boom"):
		var keep = cur_src
		cur_src = "tboom"
		var d: float = D.CHARS.eng.atk.dmg * (1.0 + lvl * 0.12) * dmg_ad() * 3.0
		FX.append({"k": "ring", "p": tu.p, "t": 0.4, "r": 100.0 * area(), "c": Color("#ffb04a")})
		for q in near(tu.p, 100.0 * area()):
			hurt(q, d, "p")
		cur_src = keep

# 선분 위 적 전부 (레이저)
func _beam(a: Vector2, b: Vector2, w: float, d: float) -> void:
	var mid: Vector2 = (a + b) * 0.5
	var L: float = a.distance_to(b)
	for e in near(mid, L * 0.5 + 40.0):
		var ep: Vector2 = e.p
		var cp: Vector2 = Geometry2D.get_closest_point_to_segment(ep, a, b)
		if cp.distance_to(ep) <= w + float(e.r):
			hurt(e, d, "p")
			if CA.has("e_slow"):
				e.slow = maxf(float(e.get("slow", 0.0)), 0.8)

func _eng_kit(dt: float) -> void:
	var TU: Array = P.get("tur", [])
	P.tur_cd = float(P.get("tur_cd", 1.0)) - dt
	if P.tur_cd <= 0.0:
		P.tur_cd = 6.0 * cd_mul() * (0.75 if CA.has("e_fast") else 1.0)
		while TU.size() >= _tur_max():
			_tur_gone(TU.pop_front())
		TU.append({"p": P.p, "t": _tur_life(), "cd": 0.4, "a": face.angle(), "dep": 0.0, "fl": 0.0})
		FX.append({"k": "tdep", "p": P.p, "t": 0.4})
		_sfx("mine", -10.0, 0.1)
	var keep = cur_src
	cur_src = "tur"
	var rate: float = 0.6 / ((1.3 if CA.has("e_rate") else 1.0) * (1.4 if uq("u_j_ovl") else 1.0) * aspd_mul())
	var rg: float = 380.0 * (1.2 if uq("u_j_ctrl") else 1.0)
	var d: float = _tur_dmg()
	var alive: Array = []
	for tu in TU:
		tu.t -= dt
		tu.dep = minf(1.0, float(tu.dep) + dt / 0.4)
		tu.cd -= dt
		tu.fl = maxf(0.0, float(tu.fl) - dt)
		if tu.t <= 0.0:
			_tur_gone(tu)
			continue
		alive.append(tu)
		var tg = nearest(tu.p, rg)
		if tg == null:
			continue
		var dv: Vector2 = (tg.p as Vector2) - (tu.p as Vector2)
		tu.a = lerp_angle(float(tu.a), dv.angle(), minf(1.0, dt * 12.0))
		if tu.cd <= 0.0 and tu.dep >= 1.0:
			tu.cd = rate
			tu.fl = 0.08
			var mz: Vector2 = (tu.p as Vector2) + Vector2.from_angle(tu.a) * 26.0
			if awk(2):
				var end: Vector2 = (tu.p as Vector2) + dv.normalized() * rg
				_beam(mz, end, 8.0, d * 1.2)
				FX.append({"k": "tlz", "a": mz, "b": end, "t": 0.14, "w": 1.0})
			else:
				hurt(tg, d, "p")
				if CA.has("e_slow"):
					tg.slow = maxf(float(tg.get("slow", 0.0)), 0.8)
				FX.append({"k": "ttr", "a": mz, "b": tg.p, "t": 0.1})
	TU = alive
	P.tur_max = maxi(int(P.get("tur_max", 0)), TU.size())
	# 각성 3: 일제 사격
	if awk(3) and not TU.is_empty():
		P.vol_cd = float(P.get("vol_cd", 12.0)) - dt
		if P.vol_cd <= 0.0:
			P.vol_cd = 12.0
			cur_src = "tvol"
			shake = maxf(shake, 0.4)
			_sfx("zap", -4.0)
			for tu in TU:
				var tg = nearest(tu.p, 700.0)
				if tg == null:
					continue
				var dv2: Vector2 = ((tg.p as Vector2) - (tu.p as Vector2)).normalized()
				tu.a = dv2.angle()
				var mz2: Vector2 = (tu.p as Vector2) + dv2 * 26.0
				var end2: Vector2 = (tu.p as Vector2) + dv2 * 900.0
				_beam(mz2, end2, 22.0, d * 6.0)
				FX.append({"k": "tlz", "a": mz2, "b": end2, "t": 0.4, "w": 3.0})
	cur_src = keep
	P.tur = TU
	if CA.has("e_repair") and _near_tur(140.0):
		heal(P.mh * 0.01 * dt)

func _tur_draw() -> void:
	var ev: String = _eng_var()
	if ev != "":
		_tur_draw_leg(ev)
		return
	var cc: Color = Color(SKN().a) if skin_id != "" else Color("#f0a030")
	for tu in P.get("tur", []):
		var p: Vector2 = tu.p
		var s: float = clampf(float(tu.dep), 0.0, 1.0)
		var fade: float = clampf(float(tu.t) / 2.0, 0.3, 1.0)
		draw_set_transform_matrix(bx * Transform2D(0.0, Vector2(2.5, 2.5), 0.0, p))
		draw_colored_polygon(_ell(Vector2(0, 4), 11.0 * s, 4.0 * s), Color(0, 0, 0, 0.3))
		var K = Color("#0c0a14")
		for k in 3:
			var a = k * TAU / 3.0 + 0.5
			draw_line(Vector2.ZERO, Vector2.from_angle(a) * 10.0 * s, K, 3.2)
			draw_line(Vector2.ZERO, Vector2.from_angle(a) * 10.0 * s, Color("#6a6a78"), 2.0)
		if s > 0.4:
			var d = Vector2.from_angle(tu.a)
			var o = d.orthogonal()
			var kick: float = 2.0 if float(tu.fl) > 0.0 else 0.0
			var bp = PackedVector2Array([-d * 5 - o * 5, -d * 5 + o * 5, d * 4 + o * 5, d * 4 - o * 5])
			draw_colored_polygon(bp, Color("#4a4a56"))
			var bq = bp.duplicate()
			bq.append(bp[0])
			draw_polyline(bq, K, 1.2, true)
			var lz: bool = awk(2)
			for sd in [-1.0, 1.0]:
				draw_line(d * (3.0 - kick) + o * 1.8 * sd, d * (13.0 - kick) + o * 1.8 * sd, K, 3.2)
				draw_line(d * (3.0 - kick) + o * 1.8 * sd, d * (13.0 - kick) + o * 1.8 * sd, Color("#5ae0ff") if lz else Color("#c8ccd6"), 2.0)
			draw_circle(Vector2.ZERO, 2.6, Color(cc, fade))
			draw_arc(Vector2.ZERO, 3.6, 0, TAU, 12, Color("#ffd040"), 1.0)
			if float(tu.fl) > 0.0:
				draw_circle(d * 15.0, 3.5, Color(1, 0.9, 0.5, 0.9))
		# 남은 시간 고리
		draw_arc(Vector2.ZERO, 12.0, -PI / 2.0, -PI / 2.0 + TAU * clampf(float(tu.t) / _tur_life(), 0.0, 1.0), 20, Color(cc, 0.5), 1.0, true)
		draw_set_transform_matrix(bx)

# 전설 스킨 포탑: 메카 = 떠 있는 드론 · 해적 = 바퀴 달린 함선 대포
func _tur_draw_leg(ev: String) -> void:
	var K = Color("#0c0a14")
	var tm: float = Time.get_ticks_msec() * 0.001
	for tu in P.get("tur", []):
		var p: Vector2 = tu.p
		var s: float = clampf(float(tu.dep), 0.0, 1.0)
		var d = Vector2.from_angle(tu.a)
		var o = d.orthogonal()
		var kick: float = 2.0 if float(tu.fl) > 0.0 else 0.0
		draw_set_transform_matrix(bx * Transform2D(0.0, Vector2(2.5, 2.5), 0.0, p))
		draw_colored_polygon(_ell(Vector2(0, 5), 10.0 * s, 3.6 * s), Color(0, 0, 0, 0.3))
		if ev == "mech":
			var hov: float = -2.0 * sin(tm * 3.0 + p.x * 0.01) - 2.0
			for k in 3:
				var a = k * TAU / 3.0 + tm * 2.0
				draw_circle(Vector2.from_angle(a) * 10.0 * s + Vector2(0, hov), 1.6, Color("#5ac8ff"))
			draw_arc(Vector2(0, hov), 10.0 * s, tm * 2.0, tm * 2.0 + 1.6, 10, Color(0.35, 0.8, 1.0, 0.6), 1.0, true)
			draw_set_transform_matrix(bx * Transform2D(0.0, Vector2(2.5, 2.5), 0.0, p + Vector2(0, hov * 2.5)))
			var bd = _ell(Vector2.ZERO, 7.0 * s, 7.0 * s, 16)
			draw_colored_polygon(bd, Color("#eef2f8"))
			draw_polyline(bd + PackedVector2Array([bd[0]]), K, 1.2, true)
			if s > 0.4:
				var bar = PackedVector2Array([d * (3.0 - kick) + o * 2.4, d * (12.0 - kick) + o * 1.4, d * (12.0 - kick) - o * 1.4, d * (3.0 - kick) - o * 2.4])
				draw_colored_polygon(bar, Color("#9aa4b4"))
				draw_polyline(bar + PackedVector2Array([bar[0]]), K, 1.0, true)
				draw_circle(Vector2.ZERO, 3.0, Color("#3a7aff"))
				draw_circle(Vector2(-1, -1), 1.0, Color(1, 1, 1, 0.8))
				draw_circle(d * (12.0 - kick), 2.4, Color(0.6, 0.92, 1.0, 0.9))
				if float(tu.fl) > 0.0:
					draw_circle(d * 14.0, 4.0, Color(0.6, 0.92, 1.0, 0.6))
		else:
			for sd in [-1.0, 1.0]:
				var wp = -d * 2.0 + o * 6.0 * sd * s
				draw_circle(wp, 3.4 * s, Color("#6a4a2a"))
				draw_arc(wp, 3.4 * s, 0, TAU, 12, K, 1.0)
				for k in 4:
					draw_line(wp, wp + Vector2.from_angle(k * PI / 2.0 + float(tu.a)) * 3.0 * s, Color("#3a2a1a"), 0.8)
			var cr = PackedVector2Array([-d * 6.0 - o * 4.0 * s, -d * 6.0 + o * 4.0 * s, d * 3.0 + o * 4.0 * s, d * 3.0 - o * 4.0 * s])
			draw_colored_polygon(cr, Color("#8a5a32"))
			draw_polyline(cr + PackedVector2Array([cr[0]]), K, 1.0, true)
			if s > 0.4:
				var bar = PackedVector2Array([-d * (4.0 + kick) - o * 3.4, d * (13.0 - kick) - o * 2.4, d * (13.0 - kick) + o * 2.4, -d * (4.0 + kick) + o * 3.4])
				draw_colored_polygon(bar, Color("#2a2a34"))
				draw_polyline(bar + PackedVector2Array([bar[0]]), K, 1.2, true)
				draw_line(-d * 2.0 - o * 2.6, d * 10.0 - o * 1.8, Color(1, 1, 1, 0.25), 0.8)
				draw_line(d * (12.0 - kick) - o * 3.0, d * (12.0 - kick) + o * 3.0, Color("#e8b84a"), 1.6)
				draw_line(-d * 1.0 - o * 3.2, -d * 1.0 + o * 3.2, Color("#e8b84a"), 1.2)
				draw_circle(d * (13.5 - kick), 2.2, Color(0.35, 0.9, 1.0, 0.6 + 0.3 * sin(tm * 8.0)))
				draw_circle(-d * (4.5 + kick), 2.0, Color("#2a2a34"))
		draw_set_transform_matrix(bx * Transform2D(0.0, Vector2(2.5, 2.5), 0.0, p))
		var cc: Color = Color("#5ac8ff") if ev == "mech" else Color("#e8b84a")
		draw_arc(Vector2.ZERO, 12.0, -PI / 2.0, -PI / 2.0 + TAU * clampf(float(tu.t) / _tur_life(), 0.0, 1.0), 20, Color(cc, 0.5), 1.0, true)
		draw_set_transform_matrix(bx)

# ═════════ 그림자: 잡으면 다음 적에게 도약 ═════════
func _sh_range() -> float:
	return 250.0 * (1.4 if awk(1) else 1.0) * (1.3 if CA.has("sh_reach") else 1.0) * (1.2 if uq("u_h_mark") else 1.0)

func _sh_base() -> float:
	return D.CHARS.shadow.atk.dmg * (1.0 + lvl * 0.12) * dmg_ad()

func _sh_hit(dir: Vector2, dmg: float, rngv: float, side: int) -> void:
	FX.append({"k": "sswing", "p": P.p, "a": dir.angle(), "t": 0.18, "r": rngv, "sd": side})
	lg_atk_ms = Time.get_ticks_msec()
	P.sh_side = side
	for e in near(P.p, rngv + 40.0):
		var dv: Vector2 = (e.p as Vector2) - P.p
		if dv.length() <= rngv + float(e.r) and absf(angle_difference(dv.angle(), dir.angle())) < 1.3:
			_onhit(e, dmg)

func _sh_on_kill() -> void:
	P.sh_combo = int(P.get("sh_combo", 0)) + 1
	P.sh_cmax = maxi(int(P.get("sh_cmax", 0)), int(P.sh_combo))
	P.sh_ct = 3.0 + (2.0 if uq("u_h_mark") else 0.0)
	if awk(3) and int(P.sh_combo) % 10 == 0 and T - float(P.get("sh_storm_last", -99.0)) >= 6.0:
		P.sh_storm_last = T
		P.sh_storm = T + 0.15
	if float(P.get("sh_q", -9.0)) < 0.0:
		P.sh_q = T + 0.06

func _sh_cut(p: Vector2, mul: float, src: String) -> int:
	var keep = cur_src
	cur_src = src
	var r: float = 80.0 * area()
	var base: float = _sh_base() * 2.5 * mul * (1.6 if CA.has("sh_cut") else 1.0) * (1.5 if uq("u_h_fang") else 1.0)
	FX.append({"k": "sx", "p": p, "t": 0.32, "r": r, "a": rng.randf() * TAU})
	var nk = 0
	var crit_any = false
	for q in near(p, r + 10.0):
		var d: float = base
		if CA.has("sh_crit") or rng.randf() < ST.crit:
			d *= ST.critd
			crit_any = true
		hurt(q, d, "x")
		if q.hp <= 0:
			nk += 1
	if crit_any and uq("u_h_fang"):
		heal(P.mh * 0.02)
	cur_src = keep
	return nk

func _sh_leap() -> void:
	var tg = nearest(P.p, _sh_range())
	if tg == null:
		return
	var from: Vector2 = P.p
	var dv: Vector2 = (tg.p as Vector2) - from
	var dir: Vector2 = dv.normalized() if dv.length() > 1.0 else face
	P.p = (tg.p as Vector2) + dir * (float(tg.r) + 16.0)
	face = -dir
	face_goal = -dir
	P.aim_t = 0.3
	P.inv = maxf(float(P.get("inv", 0.0)), 0.3 * (2.0 if CA.has("sh_inv") else 1.0))
	P.sh_cd = 0.8 * (0.6 if uq("u_h_mark") else 1.0)
	FX.append({"k": "sleap", "a": from, "b": P.p, "t": 0.4})
	if CA.has("sh_heal"):
		heal(P.mh * 0.03)
	if uq("u_h_veil"):
		P.sh_veil = 1.5
	if awk(2):
		var eq: Array = P.get("sh_echo", [])
		eq.append([from, T + 0.25])
		P.sh_echo = eq
	var lsv: String = _sh_var()
	_sfx("lg_glitch" if lsv == "neon" else ("lg_bang" if lsv == "west" else "lg_whoosh"), -10.0 if lsv != "" else -8.0, 0.08)
	if lsv == "west":
		FX.append({"k": "smuz", "p": tg.p, "t": 0.2, "r": float(tg.r)})
	lg_sk_ms = Time.get_ticks_msec()
	if _sh_cut(P.p, 1.0, "leap") > 0 and CA.has("sh_chain"):
		P.sh_cd = 0.0

func _shadow_kit(dt: float) -> void:
	P.sh_cd = float(P.get("sh_cd", 0.0)) - dt
	P.sh_ct = float(P.get("sh_ct", 0.0)) - dt
	if P.sh_ct <= 0.0:
		P.sh_combo = 0
	P.sh_veil = maxf(0.0, float(P.get("sh_veil", 0.0)) - dt)
	var hq: Array = P.get("sh_hq", [])
	while not hq.is_empty() and T >= float(hq[0][0]):
		var h: Array = hq.pop_front()
		var keep = cur_src
		cur_src = "atk"
		_sh_hit(h[1], h[2], h[3], h[4])
		cur_src = keep
	var eq: Array = P.get("sh_echo", [])
	while not eq.is_empty() and T >= float(eq[0][1]):
		var ec: Array = eq.pop_front()
		FX.append({"k": "sghost", "p": ec[0], "t": 0.35, "a": face.angle()})
		_sh_cut(ec[0], 0.7, "secho")
	if float(P.get("sh_storm", -9.0)) > 0.0 and T >= float(P.sh_storm):
		P.sh_storm = -9.0
		_sh_storm()
	var q: float = float(P.get("sh_q", -9.0))
	if q > 0.0 and T >= q:
		if T - q > 0.6:
			P.sh_q = -9.0
		elif P.sh_cd <= 0.0:
			P.sh_q = -9.0
			_sh_leap()

# 각성 3: 연속 처치 10번마다 화면 안 모든 적을 벰
func _sh_storm() -> void:
	var keep = cur_src
	cur_src = "sstorm"
	FX.append({"k": "sstorm", "p": P.p, "t": 0.6})
	shake = maxf(shake, 0.45)
	_sfx("lg_slash", -4.0)
	var d: float = _sh_base() * 2.2
	for q in near(P.p, 760.0):
		hurt(q, d * (ST.critd if rng.randf() < ST.crit else 1.0), "x")
	cur_src = keep

func _sh_var() -> String:
	if P.get("ch", "") != "shadow":
		return ""
	return {"lg_neon": "neon", "lg_west": "west"}.get(skin_id, "")

func _sh_cols() -> Array:
	var sk: Dictionary = SKN()
	if sk.is_empty():
		return [Color("#b06aff"), Color("#e0c0ff")]
	return [Color(sk.a), Color(sk.a).lightened(0.5)]

func _sh_fx(f: Dictionary) -> void:
	var cc: Array = _sh_cols()
	var c1: Color = cc[0]
	var c2: Color = cc[1]
	match f.k:
		"sswing":
			# 역수 쌍검: 좌우 번갈아 얇은 초승달 두 줄
			var q: float = 1.0 - f.t / 0.18
			var al: float = 1.0 - q
			var sd: float = float(f.sd)
			var a0: float = f.a - 1.1 * sd
			var a1: float = a0 + 2.2 * sd * minf(1.0, q * 2.2)
			for k in 2:
				var rr: float = f.r * (0.82 + k * 0.16)
				draw_arc(f.p, rr, minf(a0, a1), maxf(a0, a1), 18, Color(c1 if k == 0 else c2, al * (0.75 - k * 0.2)), 6.0 - k * 3.0, true)
			var tip: Vector2 = f.p + Vector2.from_angle(a1) * f.r * 0.98
			draw_circle(tip, 3.0 * al + 1.0, Color(1, 1, 1, al))
		"sx":
			# 도약 베기: X자 섬광 + 퍼지는 고리
			var q: float = 1.0 - f.t / 0.32
			var al: float = 1.0 - q
			var L: float = f.r * minf(1.0, q * 3.0)
			for k in 2:
				var d: Vector2 = Vector2.from_angle(f.a + k * PI / 2.0 + 0.4)
				draw_line(f.p - d * L, f.p + d * L, Color(c1, al * 0.8), 9.0 * al + 2.0)
				draw_line(f.p - d * L, f.p + d * L, Color(1, 1, 1, al), 2.5 * al + 0.8)
			draw_arc(f.p, f.r * (0.5 + 0.6 * q), 0, TAU, 28, Color(c2, al * 0.6), 2.0, true)
			for k in 6:
				var sa: float = f.a + k * TAU / 6.0
				draw_circle(f.p + Vector2.from_angle(sa) * f.r * (0.3 + 0.9 * q), 2.5 * al, Color(c1, al))
		"sleap":
			# 지나간 길: 보라 띠 + 실루엣 잔상 3개
			var al: float = f.t / 0.4
			var A: Vector2 = f.a
			var B: Vector2 = f.b
			draw_line(A, B, Color(c1, 0.35 * al), 14.0 * al)
			draw_line(A, B, Color(c2, 0.8 * al), 2.0)
			var ang: float = (B - A).angle()
			for k in 3:
				var pp: Vector2 = A.lerp(B, 0.2 + k * 0.3)
				draw_set_transform_matrix(bx * Transform2D(ang, Vector2(HERO_S, HERO_S), 0.0, pp))
				_sh_sil(Color(c1, al * (0.25 + k * 0.15)))
				draw_set_transform_matrix(bx)
		"sghost":
			var al: float = f.t / 0.35
			draw_set_transform_matrix(bx * Transform2D(f.a, Vector2(HERO_S, HERO_S) * (1.0 + (1.0 - al) * 0.3), 0.0, f.p))
			_sh_sil(Color(c1, 0.6 * al))
			draw_set_transform_matrix(bx)
		"sstorm":
			# 화면 가득 사선 베기
			var q: float = 1.0 - f.t / 0.6
			var al: float = 1.0 - q
			var cnt = 9
			for k in cnt:
				var sa: float = -0.6 + (k % 3) * 0.55 + (0.2 if k % 2 else 0.0)
				var d: Vector2 = Vector2.from_angle(sa)
				var off: Vector2 = d.orthogonal() * (float(k) - cnt / 2.0) * 120.0
				var L: float = 900.0 * minf(1.0, q * 4.0 - k * 0.12)
				if L <= 0.0:
					continue
				var st: Vector2 = P.p + off - d * 900.0
				draw_line(st, st + d * L * 2.0, Color(c1, al * 0.55), 10.0)
				draw_line(st, st + d * L * 2.0, Color(1, 1, 1, al * 0.9), 2.5)
			draw_circle(P.p, 60.0 + 200.0 * q, Color(c1, 0.12 * al))

# 네온 섀도 효과: 청록 · 분홍 어긋난 빛 · 픽셀 파편 · 글리치
func _sh_fx_neon(f: Dictionary) -> void:
	var CY = Color("#3af0ff")
	var MG = Color("#ff3aa8")
	match f.k:
		"sswing":
			var q: float = 1.0 - f.t / 0.18
			var al: float = 1.0 - q
			var sd: float = float(f.sd)
			var a0: float = f.a - 1.1 * sd
			var a1: float = a0 + 2.2 * sd * minf(1.0, q * 2.2)
			var lo = minf(a0, a1)
			var hi = maxf(a0, a1)
			draw_arc(f.p, f.r * 0.9, lo, hi, 20, Color(CY, al * 0.15), 18.0, true)
			draw_arc(f.p + Vector2(-2, -1), f.r * 0.9, lo, hi, 20, Color(MG, al * 0.8), 5.0, true)
			draw_arc(f.p + Vector2(2, 1), f.r * 0.9, lo, hi, 20, Color(CY, al * 0.9), 5.0, true)
			draw_arc(f.p, f.r * 0.9, lo, hi, 20, Color(1, 1, 1, al), 1.8, true)
			for k in 4:
				var pp: Vector2 = f.p + Vector2.from_angle(lerpf(a0, a1, k / 3.0)) * (f.r * 0.9 + 6.0 + 8.0 * q)
				draw_rect(Rect2(pp - Vector2(2, 2), Vector2(4, 4)), Color(CY if k % 2 else MG, al))
		"sx":
			var q: float = 1.0 - f.t / 0.32
			var al: float = 1.0 - q
			var L: float = f.r * minf(1.0, q * 3.0)
			for k in 2:
				var d: Vector2 = Vector2.from_angle(f.a + k * PI / 2.0 + 0.4)
				var c: Color = CY if k == 0 else MG
				draw_line(f.p - d * L, f.p + d * L, Color(c, al * 0.25), 16.0 * al + 3.0)
				draw_line(f.p - d * L, f.p + d * L, Color(c, al * 0.9), 5.0 * al + 1.5)
				draw_line(f.p - d * L, f.p + d * L, Color(1, 1, 1, al), 1.6)
			# 육각 충격파
			var hx = PackedVector2Array()
			for k in 7:
				hx.append(f.p + Vector2.from_angle(f.a + k * TAU / 6.0) * f.r * (0.4 + 0.7 * q))
			draw_polyline(hx, Color(CY, al * 0.7), 2.0, true)
			for k in 8:
				var pp: Vector2 = f.p + Vector2.from_angle(f.a + k * 0.8) * f.r * (0.3 + 1.0 * q) + Vector2(0, -20.0 * q)
				var sz = 4.0 * al + 1.0
				draw_rect(Rect2(pp - Vector2(sz, sz) / 2.0, Vector2(sz, sz)), Color(CY if k % 2 else MG, al))
		"sleap":
			var al: float = f.t / 0.4
			var A: Vector2 = f.a
			var B: Vector2 = f.b
			var n: Vector2 = (B - A).normalized().orthogonal()
			draw_line(A + n * 2.5, B + n * 2.5, Color(MG, 0.5 * al), 3.0)
			draw_line(A - n * 2.5, B - n * 2.5, Color(CY, 0.6 * al), 3.0)
			draw_line(A, B, Color(1, 1, 1, 0.7 * al), 1.2)
			for k in 3:
				var pp: Vector2 = A.lerp(B, 0.2 + k * 0.3)
				var c = CY if k % 2 == 0 else MG
				for j in 5:
					var dx = sin(T * 37.0 + j * 2.3 + k) * 4.0 * HERO_S
					var y0 = (-13.0 + j * 5.4) * HERO_S
					var ang: float = (B - A).angle()
					draw_set_transform_matrix(bx * Transform2D(ang, Vector2.ONE, 0.0, pp))
					draw_rect(Rect2(-13 * HERO_S + dx, y0, 25 * HERO_S, 3.8 * HERO_S), Color(c, al * (0.3 + k * 0.15)))
					draw_set_transform_matrix(bx)
		"sghost":
			var al: float = f.t / 0.35
			for j in 5:
				var dx = sin(T * 37.0 + j * 2.3) * 4.0 * HERO_S
				draw_set_transform_matrix(bx * Transform2D(f.a, Vector2.ONE, 0.0, f.p))
				draw_rect(Rect2(-13 * HERO_S + dx, (-13.0 + j * 5.4) * HERO_S, 25 * HERO_S, 3.8 * HERO_S), Color(MG if j % 2 else CY, al * 0.6))
				draw_set_transform_matrix(bx)
		"sstorm":
			var q: float = 1.0 - f.t / 0.6
			var al: float = 1.0 - q
			var vh: float = 900.0
			var yb: float = P.p.y - vh / 2.0 + vh * q
			for k in 10:
				var y: float = yb - k * 26.0
				var w: float = 1400.0 * (0.4 + 0.6 * fmod(k * 0.37 + T * 3.0, 1.0))
				var x: float = P.p.x - 700.0 + fmod(k * 173.0 + T * 900.0, 1400.0) - w * 0.3
				draw_rect(Rect2(x - 8, y, w, 7), Color(MG, 0.35 * al))
				draw_rect(Rect2(x + 8, y + 3, w, 7), Color(CY, 0.45 * al))
			draw_line(Vector2(P.p.x - 900, yb), Vector2(P.p.x + 900, yb), Color(1, 1, 1, 0.9 * al), 3.0)

# 황야의 무법자 효과: 강철 베기 · 흙먼지 · 리볼버 섬광 · 하이 눈
func _sh_dust(p: Vector2, r: float, al: float) -> void:
	for k in 5:
		var a = k * 1.3 + p.x * 0.01
		draw_circle(p + Vector2(cos(a), sin(a)) * r * 0.6, r * (0.5 + 0.1 * k), Color(0.78, 0.62, 0.42, al * 0.35))

func _sh_fx_west(f: Dictionary) -> void:
	var GD = Color("#f0c060")
	var ST = Color("#d8dce0")
	var RB = Color("#c03a28")
	match f.k:
		"sswing":
			var q: float = 1.0 - f.t / 0.18
			var al: float = 1.0 - q
			var sd: float = float(f.sd)
			var a0: float = f.a - 1.1 * sd
			var a1: float = a0 + 2.2 * sd * minf(1.0, q * 2.2)
			var lo = minf(a0, a1)
			var hi = maxf(a0, a1)
			draw_arc(f.p, f.r * 0.9, lo, hi, 20, Color("#e8c890", al * 0.25), 14.0, true)
			draw_arc(f.p, f.r * 0.9, lo, hi, 20, Color(ST, al * 0.9), 3.5, true)
			draw_arc(f.p, f.r * 0.9, lo, hi, 20, Color(1, 1, 1, al), 1.2, true)
			var sp: Vector2 = f.p + Vector2.from_angle(a1) * f.r * 0.9
			for k in 4:
				draw_line(sp, sp + Vector2.from_angle(a1 + sd * (1.0 + k * 0.4)) * (5.0 + 9.0 * q), Color(GD, al), 1.2)
			_sh_dust(sp, 6.0 + 8.0 * q, al)
		"sx":
			var q: float = 1.0 - f.t / 0.32
			var al: float = 1.0 - q
			var L: float = f.r * minf(1.0, q * 3.0)
			for k in 2:
				var d: Vector2 = Vector2.from_angle(f.a + k * PI / 2.0 + 0.4)
				draw_line(f.p - d * L, f.p + d * L, Color(ST, al * 0.85), 5.0 * al + 1.5)
				draw_line(f.p - d * L, f.p + d * L, Color(1, 1, 1, al), 1.4)
			_sh_dust(f.p, f.r * (0.4 + 0.6 * q), al)
		"smuz":
			# 리볼버 속사: 표적에 총구 섬광
			var q: float = 1.0 - f.t / 0.2
			var al: float = 1.0 - q
			draw_circle(f.p, (f.r + 12.0) * al, Color(1, 0.85, 0.4, 0.8 * al))
			for k in 6:
				draw_line(f.p, f.p + Vector2.from_angle(k * TAU / 6.0) * (f.r + 16.0) * (0.5 + q), Color(GD, al), 2.0)
		"sleap":
			var al: float = f.t / 0.4
			var A: Vector2 = f.a
			var B: Vector2 = f.b
			for k in 4:
				_sh_dust(A.lerp(B, k / 3.0), 14.0 + k * 3.0, al)
			draw_line(A, B, Color(1, 0.9, 0.6, 0.4 * al), 1.5)
		"sghost":
			var al: float = f.t / 0.35
			_sh_dust(f.p, 22.0, al * 1.4)
		"sstorm":
			# 하이 눈: 세피아 + 모든 적에 표식 → 탕
			var q: float = 1.0 - f.t / 0.6
			var al: float = 1.0 - q
			draw_rect(Rect2(P.p - Vector2(1400, 900), Vector2(2800, 1800)), Color(0.55, 0.35, 0.12, 0.25 * sin(q * PI)))
			for e in near(P.p, 760.0):
				var ep: Vector2 = e.p
				var mr: float = float(e.r) + 8.0 + 10.0 * al
				draw_arc(ep, mr, 0, TAU, 18, Color(RB, 0.9 * al), 2.0, true)
				draw_line(ep - Vector2(mr + 4, 0), ep + Vector2(mr + 4, 0), Color(RB, 0.9 * al), 1.5)
				draw_line(ep - Vector2(0, mr + 4), ep + Vector2(0, mr + 4), Color(RB, 0.9 * al), 1.5)
			if q < 0.4:
				draw_circle(P.p, 40.0 + 300.0 * q, Color(1, 0.85, 0.4, 0.25 * (1.0 - q / 0.4)))

func _sh_sil(c: Color) -> void:
	var sil = PackedVector2Array([Vector2(12, 0), Vector2(2, -11), Vector2(-12, -9), Vector2(-16, 0), Vector2(-12, 9), Vector2(2, 11)])
	draw_colored_polygon(sil, c)
	draw_colored_polygon(PackedVector2Array([Vector2(-10, -2), Vector2(-30, 0), Vector2(-10, 6)]), Color(c, c.a * 0.7))

func _pyro_kit(dt: float, moving: bool) -> void:
	var pr: float = float(P.get("pr", 0.0))
	var oh: float = float(P.get("oh", 0.0))
	P.fl_on = false
	if oh > 0.0:
		oh -= dt
		P.oh = oh
		P.pr = clampf(oh / maxf(0.1, float(P.get("oh_d", 3.0))), 0.0, 1.0)
		return
	# 자동 조준: 사거리 안 가장 가까운 적 쪽으로 불을 뿜어 (멈춰 있어도)
	var tg = nearest(P.p, _pyro_rng() + 10.0)
	if tg != null:
		var to_t: Vector2 = (tg.p as Vector2) - P.p
		if to_t.length() > 1.0:
			face_goal = to_t.normalized()
			face = face.slerp(face_goal, minf(1.0, dt * 22.0)).normalized()
			P.aim_t = 0.3
		var fill: float = 10.0 * (0.6 if awk(1) else 1.0) * (0.7 if uq("u_p_tank") else 1.0)
		pr = minf(1.0, pr + dt / fill)
		P.fl_on = true
		P.fl_t = float(P.get("fl_t", 0.0)) - dt
		if P.fl_t <= 0.0:
			P.fl_t = 0.15
			var A: Dictionary = D.CHARS.pyro.atk
			var dmg: float = A.dmg * (1.0 + lvl * 0.12) * dmg_ap() * (1.0 + pr)
			var R: float = _pyro_rng()
			var hf: float = _pyro_half()
			var fd: Vector2 = face.normalized()
			var keep = cur_src
			cur_src = "flame"
			for e in near(P.p, R + 20.0):
				var to: Vector2 = (e.p as Vector2) - P.p
				if to.length() > 4.0 and absf(fd.angle_to(to)) > hf + float(e.r) / maxf(20.0, to.length()):
					continue
				var bmt: float = 0.25 if (e.t == "boss" or e.get("fin", false)) else (0.5 if e.t == "elite" else 1.0)
				var dd: float = dmg + (float(e.mh) * 0.006 * bmt if (pr >= 0.7 and uq("u_p_noz")) else 0.0)
				_onhit(e, dd)
				if CA.has("p_slow"):
					e.slow = maxf(e.slow, 0.4)
				if awk(2):
					e.burn = maxf(float(e.burn), 3.0)
					e.bdmg = maxf(float(e.get("bdmg", 0.0)), float(e.mh) * 0.01 * bmt)
			cur_src = keep

	elif not CA.has("p_hold"):
		pr = maxf(0.0, pr - dt * 0.08)
	P.pr = pr
	if pr >= 1.0:
		_overheat()

func _overheat() -> void:
	var R: float = 210.0 * area() * (1.5 if awk(3) else 1.0) * (1.4 if uq("u_p_tank") else 1.0)
	var keep = cur_src
	cur_src = "ovh"
	var base: float = 70.0 * (1.0 + lvl * 0.12) * dmg_ap() * (1.8 if CA.has("p_boom") else 1.0)
	for q in near(P.p, R):
		var bm: float = 0.25 if (q.t == "boss" or q.get("fin", false)) else (0.5 if q.t == "elite" else 1.0)
		hurt(q, base + float(q.mh) * 0.06 * bm, "w")
	cur_src = keep
	FX.append({"k": "ring", "p": P.p, "t": 0.5, "r": R, "c": Color("#4ac8ff")})
	FX.append({"k": "ring", "p": P.p, "t": 0.35, "r": R * 0.6, "c": Color("#ffffff")})
	FX.append({"k": "strike", "p": P.p, "t": 0.3})
	shake = maxf(shake, 0.35)
	_sfx("boss", -6.0)
	var od: float = 3.0 * (0.6 if CA.has("p_cool") else 1.0) * (0.5 if awk(3) else 1.0) * (0.7 if uq("u_p_valve") else 1.0)
	P.oh = od
	P.oh_d = od
	P.pr = 1.0
	cdreg("p_oh", od)
	TXT.append({"p": P.p + Vector2(0, -44), "s": "과열!", "t": 0.9, "c": Color("#4ac8ff")})
	_atk_sfx()

# 파이롯 압력 게이지 (체력바 아래) · 숫자 없이 색으로: 주황 → 빨강 → 파랑 · 과열이면 회색으로 거꾸로 빠지며 김
func _pyro_gauge(r: Rect2) -> void:
	var pr: float = float(P.get("pr", 0.0))
	var oh: float = float(P.get("oh", 0.0))
	var tm: float = Time.get_ticks_msec() * 0.001
	box(r.grow(2.0), Color(0, 0, 0, 0.65), Color(1, 1, 1, 0.12), 1.0, 5.0)
	var w: float = r.size.x * clampf(pr, 0.0, 1.0)
	if oh > 0.0:
		draw_rect(Rect2(r.position, Vector2(w, r.size.y)), Color(0.62, 0.66, 0.72, 0.85))
		for i in 4:
			var s4: float = fmod(tm * 1.3 + i * 0.25, 1.0)
			draw_circle(Vector2(r.position.x + w - 6.0 - i * 9.0, r.position.y - s4 * 14.0), 3.0 + 4.0 * s4, Color(0.9, 0.92, 0.95, 0.4 * (1.0 - s4)))
		return
	var n: int = 24
	for i in n:
		var f0: float = float(i) / n
		if f0 >= pr:
			break
		var c: Color = pyro_col(f0)
		draw_rect(Rect2(r.position.x + r.size.x * f0, r.position.y, minf(r.size.x / n + 0.5, w - r.size.x * f0), r.size.y), c)
	if pr >= 0.7:
		var sx: float = r.position.x + fmod(tm * 220.0, maxf(1.0, w))
		draw_rect(Rect2(sx, r.position.y, 10.0, r.size.y), Color(1, 1, 1, 0.35))
	if w > 2.0:
		draw_circle(Vector2(r.position.x + w, r.get_center().y), 5.0 + 1.5 * sin(tm * 14.0), Color(pyro_col(pr), 0.7))

func _draw_pyro() -> void:
	var pr: float = float(P.get("pr", 0.0))
	var oh: float = float(P.get("oh", 0.0))
	var pc: Color = pyro_col(pr)
	var fd: Vector2 = face.normalized()
	var fa: float = fd.angle()
	var alch: bool = skin_id == "lg_alch"
	# 불 색: 뜨거운 속 → 가운데 → 바깥 (압력이 차면 파랗게)
	var hot: Color = Color("#fffbe0")
	var mid: Color = Color("#ffd24a").lerp(Color("#9ae0ff"), clampf((pr - 0.6) * 2.5, 0.0, 1.0))
	var out: Color = pc
	if alch:
		mid = Color("#8ae8ff").lerp(Color("#c8a0ff"), pr)
		out = Color("#3a7aff").lerp(Color("#7a4aff"), pr)
	if bool(P.get("fl_on", false)):
		var R: float = _pyro_rng()
		var hf: float = _pyro_half()
		var org: Vector2 = P.p + fd * 18.0
		# 땅에 비친 열기
		for i in 5:
			var gq: float = (float(i) + 0.5) / 5.0
			draw_colored_polygon(_rot_ell(org + fd * R * gq * 0.85, R * 0.18 + 6.0, 8.0 + R * 0.3 * gq * sin(hf), fa), Color(out, 0.06))
		# 연기 (끝자락에서 피어오름)
		for i in 10:
			var sm: float = fmod(T * 1.1 + float(i) * 0.1, 1.0)
			var hs: float = fmod(float(i) * 0.618 + 0.2, 1.0) - 0.5
			var sp: Vector2 = org + Vector2.from_angle(fa + hs * 2.0 * hf * 0.9) * R * (0.75 + 0.35 * sm) + Vector2(0, -18.0 * sm)
			draw_circle(sp, 8.0 + 14.0 * sm, Color(0.22, 0.2, 0.22, 0.22 * sin(sm * PI)))
		# 바탕 불덩이 (불혀 사이를 메워요)
		for i in 18:
			var sb: float = fmod(T * 2.2 + float(i) * 0.0556, 1.0)
			var hb: float = fmod(float(i) * 0.6180339, 1.0) - 0.5
			var bp: Vector2 = org + Vector2.from_angle(fa + hb * 1.6 * hf * pow(sb, 0.4)) * R * sb * 0.95
			var bc: Color = mid.lerp(out, clampf(sb * 1.5, 0.0, 1.0))
			bc.a = 0.32 * pow(1.0 - sb, 0.6)
			draw_circle(bp, 6.0 + 18.0 * sb, bc)
		# 불혀: 앞이 뾰족하고 뒤가 둥근 불꽃 (바깥 → 안쪽 순서로 겹쳐 그림)
		for layer in 3:
			for i in 26:
				var h: float = fmod(float(i) * 0.6180339 + 0.13 + layer * 0.21, 1.0)
				var s2: float = fmod(T * (2.4 + layer * 0.5) + float(i) * 0.137 + layer * 0.3, 1.0)
				var spread: float = (h - 0.5) * 2.0 * hf * pow(s2, 0.4) * (1.0 - layer * 0.28)
				var wig: float = sin(T * 14.0 + float(i) * 2.3) * 0.08 * s2
				var ang: float = fa + spread + wig
				var dv: Vector2 = Vector2.from_angle(ang)
				var pp: Vector2 = org + dv * (R * s2 * (1.0 - layer * 0.18))
				var w: float = (4.5 + 14.0 * s2) * (1.0 - layer * 0.3)
				var L: float = w * (2.2 - s2 * 0.8)
				var c2: Color
				match layer:
					0: c2 = mid.lerp(out, clampf(s2 * 1.6, 0.0, 1.0))
					1: c2 = hot.lerp(mid, clampf(s2 * 2.0, 0.0, 1.0))
					_: c2 = hot
				c2.a = (0.85 if layer == 0 else 0.9) * pow(1.0 - s2, 0.6 if layer == 0 else 1.2)
				if c2.a < 0.03:
					continue
				var o: Vector2 = dv.orthogonal() * w
				var fl = PackedVector2Array([pp + dv * L, pp + dv * L * 0.35 + o * 0.75])
				for j3 in 7:
					var aa: float = PI / 2.0 + j3 * PI / 6.0
					fl.append(pp - dv * w * 0.15 + (dv * cos(aa) + dv.orthogonal() * sin(aa)) * w)
				fl.append(pp + dv * L * 0.35 - o * 0.75)
				draw_colored_polygon(fl, c2)
		# 노즐 바로 앞 하얀 심지
		var cl: float = 26.0 + 8.0 * sin(T * 30.0)
		draw_colored_polygon(PackedVector2Array([org + fd.orthogonal() * 3.5, org + fd * cl, org - fd.orthogonal() * 3.5]), Color(hot, 0.9))
		draw_circle(org, 6.0, Color(mid, 0.6))
		# 불티: 앞으로 튀어 나가는 작은 꼬리 점
		for i in 14:
			var se: float = fmod(T * 1.7 + float(i) * 0.0714, 1.0)
			var he: float = fmod(float(i) * 0.419 + 0.33, 1.0) - 0.5
			var ea: float = fa + he * 2.4 * hf + sin(float(i) + T * 3.0) * 0.1
			var ep: Vector2 = org + Vector2.from_angle(ea) * R * (0.2 + 1.0 * se) + Vector2(0, -10.0 * se * se)
			var ev: Vector2 = Vector2.from_angle(ea) * 7.0
			draw_line(ep - ev, ep, Color(mid, 0.8 * (1.0 - se)), 1.6)
			draw_circle(ep, 1.4, Color(hot, 1.0 - se))
		if alch:
			for k in 3:
				var ph2: float = fmod(T * 1.3 + k * 0.33, 1.0)
				var q2: Vector2 = org + Vector2.from_angle(fa + (k - 1) * hf * 0.4) * R * (0.15 + ph2 * 0.6)
				var rr: float = 6.0 + ph2 * 6.0
				var rc: Color = Color(1.0, 0.95, 0.8, 0.8 * (1.0 - ph2))
				draw_arc(q2, rr, 0, TAU, 16, rc, 1.4, true)
				var tri = PackedVector2Array()
				for j2 in 4:
					tri.append(q2 + Vector2.from_angle(T * 2.0 + j2 * TAU / 3.0) * rr)
				draw_polyline(tri, rc, 1.2)
	elif oh > 0.0:
		# 과열: 노즐에서 김 · 몸 주위 아지랑이
		for i in 8:
			var s4: float = fmod(T * 1.2 + float(i) * 0.125, 1.0)
			var p4: Vector2 = P.p + fd * 16.0 + Vector2(sin(float(i) * 2.1 + T) * 10.0, -8.0 - s4 * 46.0)
			draw_circle(p4, 5.0 + 11.0 * s4, Color(0.85, 0.88, 0.92, 0.3 * (1.0 - s4)))
		for i in 6:
			var s5: float = fmod(T * 2.0 + float(i) * 0.166, 1.0)
			draw_circle(P.p + Vector2.from_angle(float(i) * 1.05 + T) * (14.0 + s5 * 10.0), 1.6, Color(out, 0.8 * (1.0 - s5)))

# 편대 미사일: 계산은 한 발, 화면에는 n발이 따로 흔들리며 날아가요
func _missile_pack(b: Dictionary, SKp: Dictionary, col: Color) -> void:
	var nn: int = clampi(int(round(float(b.n))), 2, 24)
	var vd: Vector2 = (b.v as Vector2).normalized()
	var od: Vector2 = vd.orthogonal()
	var spread: float = 10.0 + 4.5 * sqrt(float(nn))
	var sd: int = int(b.get("sd", 0))
	var tm: float = Time.get_ticks_msec() * 0.001
	for k in nn:
		var h1: float = fmod(float(sd * 13 + k * 37) * 0.61803, 1.0) * 2.0 - 1.0
		var h2: float = fmod(float(sd * 7 + k * 53) * 0.41421, 1.0) * 2.0 - 1.0
		var wob: float = sin(T * 9.0 + float(k) * 1.7 + float(sd)) * 3.0
		var pp: Vector2 = (b.p as Vector2) + vd * h1 * spread + od * (h2 * spread + wob)
		if not SKp.is_empty() and not b.get("sq", false):
			draw_pr(pp, vd, SKp, col, false, true, tm)
		else:
			draw_line(pp - vd * 3.0, pp - vd * 13.0, Color(1.0, 0.45, 0.15, 0.35), 2.0)
			draw_colored_polygon(PackedVector2Array([pp + vd * 6.0, pp + od * 2.6 - vd * 3.0, pp - od * 2.6 - vd * 3.0]), Color("#3a2410"))
			draw_colored_polygon(PackedVector2Array([pp + vd * 4.6, pp + od * 1.6 - vd * 2.0, pp - od * 1.6 - vd * 2.0]), col.lightened(0.25))

# 커튼콜 저격: 한 줄 관통 · 마지막 발 2배
func _curtain_shot(last: bool) -> void:
	var tg = nearest(P.p, 1500.0)
	var dir: Vector2 = face if tg == null else ((tg.p as Vector2) - P.p).normalized()
	face_goal = dir
	P.aim_t = 0.6
	var b: Vector2 = P.p + dir * 1600.0
	FX.append({"k": "laser", "a": P.p, "b": b, "t": 0.35, "w": 22.0 if last else 14.0})
	var keep_src = cur_src
	cur_src = "cc"
	var dmg: float = D.CHARS.snipe.atk.dmg * (1.0 + lvl * 0.12) * dmg_ad() * (6.0 if last else 3.0)
	for e in E:
		if e.hp > 0 and Geometry2D.get_closest_point_to_segment(e.p, P.p, b).distance_to(e.p) < 30.0 + float(e.r):
			hurt(e, dmg, "atk")
	cur_src = keep_src
	shake = maxf(shake, 0.35 if last else 0.15)
	_sfx("hit", -2.0, 0.5)

func _whirl() -> void:
	var r = 150.0 * area() * (1.35 if CA.has("g_area") else 1.0) * (1.3 if awk(1) else 1.0)
	FX.append({"k": "whirl", "p": P.p, "t": 0.45, "r": r})
	if awk(2):
		P.inv = 1.0
	if awk(3) and P.dbl < 0.0 and not P.get("whd", false):
		P.whd = true
		P.dbl = 0.35
		FX.append({"k": "ring", "p": P.p, "t": 0.5, "r": r * 1.8, "c": Color("#bfe0ff")})
	else:
		P.whd = false
	var keep_src = cur_src
	cur_src = "whirl"
	_whirl_hit(r)
	cur_src = keep_src
	if uq("u_g_echo"):
		heal(P.mh * 0.06)
		P.gecho_t = T + 1.0
		P.echo_r = r

func _whirl_hit(r: float, mul: float = 1.0) -> void:
	var dm: float = mul * (34.0 + 6.0 * lvl + (ST.armor * 8.0 if CA.has("g_armor") else 0.0)) * (kmul(1.0, 0.0) + P.mh / 400.0) * (2.0 if CA.has("X_g") else 1.0) * (1.3 if uq("u_g_whirl") else 1.0)
	var sn = false
	for q in near(P.p, r):
		hurt(q, dm, "p")
		q.kb = ((q.p as Vector2) - P.p).normalized() * 420.0
		q.stun = maxf(float(q.get("stun", 0.0)), 0.25 if q.t == "boss" else 0.9)
		sn = true
		q.slow = maxf(q.slow, 2.0)
		if CA.has("g_stun"):
			q.frz = maxf(q.frz, 1.0)
			_sfx("freeze", -8.0, 0.25)
	if sn:
		_sfx("stun", -6.0, 0.2)
	if CA.has("g_heal"):
		heal(P.mh * 0.08)

# ═════════ 적 (느리고 단단하게) ═════════
func _mk_enemy(t: String, p: Vector2) -> Dictionary:
	uid += 1
	var h = hscale()
	var base = {"grunt": [10.0, 62.0, 13.0, 6.0, 1.0, "#c24b68"], "runner": [6.0, 100.0, 10.0, 5.0, 1.0, "#e0703a"], "tank": [46.0, 44.0, 22.0, 12.0, 3.0, "#8a3a5a"],
		"spit": [14.0, 56.0, 13.0, 6.0, 2.0, "#c98a46"], "elite": [140.0, 68.0, 20.0, 14.0, 12.0, "#9a5ad0"], "boss": [1100.0, 56.0, 46.0, 24.0, 40.0, "#ff3a5a"],
		"charge": [20.0, 66.0, 14.0, 10.0, 2.0, "#e04a3a"], "bomber": [16.0, 52.0, 14.0, 8.0, 2.0, "#d0a030"], "shield": [64.0, 48.0, 19.0, 9.0, 4.0, "#4a8ad0"], "boomer": [12.0, 128.0, 12.0, 7.0, 2.0, "#ff5a2a"]}[t]
	var hp: float = base[0] * h * (1.0 + 0.6 * bosses_done if t == "boss" else 1.0)
	var dm: float = base[3] * dscale()
	var sp: float = base[1] * (1.0 + te() / 2400.0)
	if ovl > 0:
		hp *= pow(1.22, ovl)
		dm *= pow(1.15, ovl)
		sp *= (1.05 + 0.03 * ovl) * (1.2 if CU.has("C_fast") else 1.0)
	var pct: float = {"grunt": 0.005, "runner": 0.005, "tank": 0.01, "spit": 0.005, "elite": 0.015, "boss": 0.03, "charge": 0.01, "bomber": 0.005, "shield": 0.008, "boomer": 0.0}[t]
	return {"id": uid, "t": t, "p": p, "hp": hp, "mh": hp, "sp": sp, "r": base[2], "dmg": dm, "xp": base[4], "col": Color(base[5]), "pct": pct, "agg": ovl > 0,
		"cd": 0.0, "scd": rng.randf_range(1.0, 2.5), "kb": Vector2.ZERO, "slow": 0.0, "frz": 0.0, "burn": 0.0, "bdmg": 0.0, "flash": 0.0, "hl": {}}

func _spawn_r() -> float:
	var vs = get_viewport_rect().size / cam.zoom
	return vs.length() * 0.55 + 40.0

func _spawn_pos() -> Vector2:
	return P.p + Vector2.from_angle(rng.randf() * TAU) * _spawn_r()

func _director(dt: float) -> void:
	if fin_on or tut:
		return
	var cap = (200 if touch_ui else 260) + (40 if ovl > 0 else 0)
	var x = te()
	var rate = minf(7.5, 0.8 + x * 0.0068) * (1.0 + 0.15 * ovl) * (1.4 if CU.has("C_swarm") else 1.0)
	spawn_acc += rate * dt
	while spawn_acc >= 1.0:
		spawn_acc -= 1.0
		if E.size() >= cap:
			continue
		var r = rng.randf()
		var t = "grunt"
		if x > 60.0 and r < 0.22:
			t = "runner"
		elif x > 180.0 and r < 0.34:
			t = "tank"
		elif x > 300.0 and r < 0.46:
			t = "spit"
		var r2 = rng.randf()
		if x > 840.0 and r2 < 0.05:
			t = "boomer"
		elif x > 600.0 and r2 < 0.09:
			t = "shield"
		elif x > 360.0 and r2 < 0.15:
			t = "bomber"
		elif x > 180.0 and r2 < 0.21:
			t = "charge"
		var ne = _mk_enemy(t, _spawn_pos())
		# 적이 많으면 3마리를 한 마리로 뭉쳐서 (개수 줄이기 · 위협과 보상은 같게)
		if E.size() > cap * 0.55 and (t == "grunt" or t == "runner"):
			ne.hp *= 3.0
			ne.mh = ne.hp
			ne.xp *= 3.0
			ne.r *= 1.45
			ne.dmg *= 1.8
			ne.mg = true
			spawn_acc -= 2.0
		E.append(ne)
	# 습격: 2분 30초 · 7분 30초에 사방에서 몰려와요 (버티면 보급품)
	var evt: Array = [150.0, 450.0]
	if ev_n < evt.size() and x >= evt[ev_n]:
		ev_n += 1
		var nn: int = 14 + 6 * ev_n
		for i in nn:
			var et: String = "charge" if (ev_n >= 2 and i % 3 == 0) else ("runner" if i % 2 == 0 else "grunt")
			E.append(_mk_enemy(et, P.p + Vector2.from_angle(i * TAU / nn) * 560.0))
		PK.append({"k": "pack", "p": P.p + Vector2.from_angle(rng.randf() * TAU) * 120.0, "t": 0.0})
		gold += 20 * ev_n
		msg("몰려온다! 버티면 보급 +" + str(20 * ev_n) + "G")
		_sfx("boss", -8.0)
		_vib(200)
	if x >= next_elite:
		next_elite += 25.0 if CU.has("C_elite") else 50.0
		E.append(_mk_enemy("elite", _spawn_pos()))
	var bt = [300.0, 600.0, 900.0]
	var nb: float = (bosses_done + 1) * 300.0 if mode_min <= 0 else (bt[bosses_done] if bosses_done < bt.size() else INF)
	if x >= nb:
		var be: Dictionary = _mk_enemy("boss", _spawn_pos())
		var bk: String = BOSS_KINDS[bosses_done % 3]
		be.bk = bk
		be.bn = BOSS_NAME[bk]
		be.pcd = 3.0
		if bosses_done == 0:
			be.dmg = float(be.dmg) * 0.7   # 첫 보스(5분)는 살살
		be.col = {"crusher": Color("#ff6a2a"), "gunner": Color("#ffb83a"), "splitter": Color("#c07aff")}[bk]
		E.append(be)
		bosses_done += 1
		_vib(300)
		_sfx("boss", -2.0)
		msg(BOSS_NAME[bk] + " 등장!")

# ═════════ 보스 패턴 ═════════
const BOSS_KINDS := ["crusher", "gunner", "splitter"]
const BOSS_NAME := {"crusher": "파쇄자", "gunner": "포격수", "splitter": "분열체"}
var HZ: Array = []   # 보스 장판 (균열)
var WARN: Array = [] # 경고 표시 {k: line/circle, p, q, r, t, t0}

func _boss_ai(e: Dictionary, dt: float, d: float) -> bool:
	var bk: String = str(e.get("bk", ""))
	var fin: bool = e.get("fin", false)
	var hpf: float = float(e.hp) / float(e.mh)
	var spd: float = 1.35 if (fin and hpf < 0.2) else 1.0
	# 돌진 중 (파쇄자 · 최종)
	if float(e.get("bdash", 0.0)) > 0.0:
		e.bdash = float(e.bdash) - dt
		e.p += (e.bdv as Vector2) * dt
		e.hzt = float(e.get("hzt", 0.0)) - dt
		if e.hzt <= 0.0:
			e.hzt = 0.07
			HZ.append({"p": e.p, "t": 3.0, "r": 38.0, "dmg": e.dmg * 0.6})
		if e.bdash <= 0.0 and int(e.get("dn", 0)) > 0:
			e.dn = int(e.dn) - 1
			e.bwu = 0.55
			e.bdir = (P.p - (e.p as Vector2)).normalized()
			WARN.append({"k": "line", "p": e.p, "q": (e.p as Vector2) + (e.bdir as Vector2) * 400.0, "t": 0.55, "t0": 0.55})
		return true
	if float(e.get("bwu", 0.0)) > 0.0:
		e.bwu = float(e.bwu) - dt
		if e.bwu <= 0.0:
			e.bdash = 0.5
			e.bdv = (e.bdir as Vector2) * 800.0 * spd
		return true
	# 순간이동 대기 (분열체)
	if float(e.get("tpw", 0.0)) > 0.0:
		e.tpw = float(e.tpw) - dt
		if e.tpw <= 0.0:
			FX.append({"k": "ring", "p": e.p, "t": 0.35, "r": 80.0, "c": Color("#c07aff")})
			e.p = e.tpp
			FX.append({"k": "ring", "p": e.p, "t": 0.45, "r": 110.0, "c": Color("#c07aff")})
			for i in 4:
				SPQ.append((e.p as Vector2) + Vector2.from_angle(i * TAU / 4.0 + 0.4) * 90.0)
		return true
	# 나선 탄막 진행 중
	if float(e.get("spi", 0.0)) > 0.0:
		e.spi = float(e.spi) - dt
		e.spt = float(e.get("spt", 0.0)) - dt
		while e.spt <= 0.0:
			e.spt = float(e.spt) + 0.06
			e.spa = float(e.get("spa", 0.0)) + 0.42
			for k in 2:
				EB.append({"p": e.p, "v": Vector2.from_angle(float(e.spa) + k * PI) * 200.0, "dmg": e.dmg * 0.35, "t": 5.0, "pct": 0.004})
	e.pcd = float(e.get("pcd", 3.0)) - dt * spd
	if e.pcd > 0.0:
		return false
	var kind: String = bk
	if fin:
		var opts: Array = ["crusher"]
		if hpf < 0.75:
			opts.append("gunner")
		if hpf < 0.5:
			opts.append("spiral")
		kind = opts[int(e.get("fcy", 0)) % opts.size()]
		e.fcy = int(e.get("fcy", 0)) + 1
	match kind:
		"crusher":
			e.pcd = 5.0
			e.dn = 2
			e.bwu = 1.0
			e.bdir = (P.p - (e.p as Vector2)).normalized()
			WARN.append({"k": "line", "p": e.p, "q": (e.p as Vector2) + (e.bdir as Vector2) * 420.0, "t": 1.0, "t0": 1.0})
			_sfx("stun", -8.0, 0.5)
			return true
		"gunner":
			e.pcd = 4.5
			if int(e.get("gcy", 0)) % 2 == 0 or fin:
				for i in 8:
					var tp: Vector2 = P.p + mv * 40.0 + (Vector2.from_angle(rng.randf() * TAU) * rng.randf_range(0.0, 200.0) if i > 0 else Vector2.ZERO)
					EBM.append({"p": tp, "o": e.p, "t": 1.1, "dmg": e.dmg * 1.2, "r": 64.0})
			else:
				e.spi = 2.2
			e.gcy = int(e.get("gcy", 0)) + 1
		"spiral":
			e.pcd = 4.0
			e.spi = 2.0
		"splitter":
			e.pcd = 4.0
			e.tpw = 0.6
			e.tpp = P.p + Vector2.from_angle(rng.randf() * TAU) * 200.0
			WARN.append({"k": "circle", "p": e.tpp, "r": 60.0, "t": 0.6, "t0": 0.6})
			return true
	return false

func _boss_tick(dt: float) -> void:
	for w in WARN:
		w.t = float(w.t) - dt
	WARN = WARN.filter(func(w): return w.t > 0.0)
	for h in HZ:
		h.t = float(h.t) - dt
	HZ = HZ.filter(func(h): return h.t > 0.0)
	P.hzcd = float(P.get("hzcd", 0.0)) - dt
	if P.hzcd <= 0.0:
		for h in HZ:
			if (h.p as Vector2).distance_to(P.p) < float(h.r) + 10.0:
				P.hzcd = 0.5
				hit_tag = "c_boss"
				hurt_player(float(h.dmg), 0.01)
				break
	# 분열체: 체력 절반에서 한 번 갈라져요
	for e in E:
		if e.t == "boss" and str(e.get("bk", "")) == "splitter" and not e.get("split", false) and e.hp > 0 and e.hp < e.mh * 0.5:
			e.split = true
			FX.append({"k": "ring", "p": e.p, "t": 0.5, "r": 160.0, "c": Color("#c07aff")})
			msg("분열!")
			for i in 4:
				var m2: Dictionary = _mk_enemy("elite", (e.p as Vector2) + Vector2.from_angle(i * TAU / 4.0) * 70.0)
				m2.mh = e.mh * 0.1
				m2.hp = m2.mh
				m2.col = Color("#c07aff")
				E.append(m2)

func _boss_draw() -> void:
	for h in HZ:
		var a: float = clampf(float(h.t) / 3.0, 0.0, 1.0)
		draw_circle(h.p, float(h.r), Color(0.35, 0.08, 0.05, 0.35 * a))
		var hp2: Vector2 = h.p
		for k in 3:
			var ang: float = float(hp2.x * 0.13 + hp2.y * 0.07) + k * 2.1
			draw_line(hp2, hp2 + Vector2.from_angle(ang) * float(h.r) * 0.9, Color(1.0, 0.45, 0.15, 0.7 * a), 2.0)
	for w in WARN:
		var q: float = 1.0 - float(w.t) / float(w.t0)
		var bl: float = 0.5 + 0.5 * sin(Time.get_ticks_msec() * 0.03)
		if w.k == "line":
			var dd: Vector2 = ((w.q as Vector2) - (w.p as Vector2)).normalized()
			var o: Vector2 = dd.orthogonal() * 34.0
			draw_colored_polygon(PackedVector2Array([w.p + o, w.q + o, w.q - o, w.p - o]), Color(1.0, 0.15, 0.15, 0.12 + 0.12 * q))
			draw_line((w.p as Vector2) + o, (w.q as Vector2) + o, Color(1.0, 0.3, 0.3, 0.5 + 0.4 * bl), 2.0)
			draw_line((w.p as Vector2) - o, (w.q as Vector2) - o, Color(1.0, 0.3, 0.3, 0.5 + 0.4 * bl), 2.0)
			draw_colored_polygon(PackedVector2Array([w.p + o * q, (w.p as Vector2).lerp(w.q, q) + o * q, (w.p as Vector2).lerp(w.q, q) - o * q, w.p - o * q]), Color(1.0, 0.25, 0.2, 0.18))
		else:
			draw_circle(w.p, float(w.r), Color(0.75, 0.3, 1.0, 0.12 + 0.15 * q))
			draw_arc(w.p, float(w.r), 0, TAU, 32, Color(0.85, 0.5, 1.0, 0.6 + 0.4 * bl), 2.0, true)
			draw_circle(w.p, float(w.r) * q, Color(0.75, 0.3, 1.0, 0.2))

func _enemies(dt: float) -> void:
	var tslow: float = 0.8 if CA.has("L_time") else 1.0
	for e in E:
		if e.hp <= 0:
			continue
		e.flash = maxf(0.0, e.flash - dt)
		if e.burn > 0.0:
			e.burn -= dt
			var bd: float = maxf(e.bdmg, 4.0 * dmg_ap() * (1.0 + lvl * 0.08)) * (1.5 if uq("u_mgrail") else 1.0)
			hurt(e, bd * dt, "burn")
			if e.hp <= 0:
				continue
		if e.frz > 0.0:
			e.frz -= dt
			continue
		if float(e.get("shk", 0.0)) > 0.0:
			e.shk = float(e.shk) - dt
		if float(e.get("stun", 0.0)) > 0.0:
			e.stun = float(e.stun) - dt
			if e.kb.length() > 5.0:
				e.p += e.kb * dt
				e.kb *= pow(0.02, dt)
			continue
		e.slow = maxf(0.0, e.slow - dt)
		if float(e.get("shred", 0.0)) > 0.0:
			e.shred = float(e.shred) - dt
		var sp: float = e.sp * (0.6 if e.slow > 0.0 else 1.0) * tslow * (0.5 if tslow_t > 0.0 else 1.0)
		var spec = false
		if e.get("fin", false):
			var rage: bool = e.hp < e.mh * 0.5
			e.bz = 1.0 + maxf(0.0, T - win_t()) / 6.0
			sp *= minf(2.5, float(e.bz)) * (1.2 if rage else 1.0)
			e.dcd -= dt
			e.smn -= dt
			if e.dst > 0.0:
				e.dst -= dt
				e.p += e.dv * dt
				spec = true
			elif e.dwu > 0.0:
				e.dwu -= dt
				spec = true
				if e.dwu <= 0.0:
					e.dst = 0.55
					e.dv = (P.p - (e.p as Vector2)).normalized() * 950.0
			elif e.dcd <= 0.0 and false:
				e.dcd = 3.5 if rage else 5.5
				e.dwu = 0.7
				spec = true
			if e.smn <= 0.0:
				e.smn = 6.0 if rage else 9.0
				for i in 5:
					SPQ.append((e.p as Vector2) + Vector2.from_angle(i * TAU / 5.0) * 110.0)
		var dv: Vector2 = P.p - (e.p as Vector2)
		var d = dv.length()
		if (e.t == "boss" and str(e.get("bk", "")) != "") or e.get("fin", false):
			if _boss_ai(e, dt, d):
				spec = true
		if (e.t == "spit" and d < 260.0) or (e.t == "bomber" and d < 300.0) or (e.t == "boss" and str(e.get("bk", "")) == "gunner" and d < 320.0):
			dv = -dv
		match e.t:
			"charge":
				# 돌격병: 멈춰서 0.6초 겨눈 뒤 직선 돌진
				e.ccd = float(e.get("ccd", rng.randf_range(1.5, 3.5))) - dt
				if float(e.get("cst", 0.0)) > 0.0:
					e.cst = float(e.cst) - dt
					e.p += (e.cv as Vector2) * dt
					spec = true
				elif float(e.get("cwu", 0.0)) > 0.0:
					e.cwu = float(e.cwu) - dt
					spec = true
					if e.cwu <= 0.0:
						e.cst = 0.42
						e.cv = dv.normalized() * 560.0
				elif e.ccd <= 0.0 and d < 430.0:
					e.ccd = 4.0
					e.cwu = 0.6
					spec = true
			"bomber":
				# 폭탄병: 거리를 두고 내 자리에 폭탄을 던져요 (1.1초 뒤 터짐)
				e.scd -= dt
				if e.scd <= 0.0 and d < 560.0:
					e.scd = 3.4
					EBM.append({"p": P.p + mv * 60.0, "o": e.p, "t": 1.1, "dmg": e.dmg * 2.0, "r": 72.0})
			"boomer":
				# 자폭병: 가까이 오면 0.8초 깜빡이다 터져요
				if float(e.get("fuse", 0.0)) > 0.0:
					e.fuse = float(e.fuse) - dt
					spec = true
					if e.fuse <= 0.0:
						FX.append({"k": "ring", "p": e.p, "t": 0.4, "r": 100.0, "c": Color("#ff5a2a")})
						FX.append({"k": "strike", "p": e.p, "t": 0.3})
						_sfx("mine", -6.0)
						if (e.p as Vector2).distance_to(P.p) < 100.0:
							hit_tag = "c_boomer"
							hurt_player(e.dmg * 3.0, 0.04)
						e.hp = 0.0
						continue
				elif d < 70.0:
					e.fuse = 0.8
					spec = true
		if spec:
			pass
		elif e.kb.length() > 5.0:
			e.p += e.kb * dt
			e.kb = e.kb.lerp(Vector2.ZERO, minf(1.0, dt * 6.0))
		elif d > 1.0:
			e.p += dv / maxf(d, 1.0) * sp * dt
		if d > maxf(1400.0, _spawn_r() + 300.0):
			e.p = _spawn_pos()
		e.cd -= dt
		if d < e.r + 16.0 and e.cd <= 0.0:
			e.cd = (0.8 if e.get("fin", false) else 0.6) / (1.4 if CU.has("C_frenzy") else 1.0)
			hit_tag = "c_" + e.t + ("F" if e.get("fin", false) else "")
			hurt_player(e.dmg * float(e.get("bz", 1.0)), float(e.get("pct", 0.0)))
			if e.t == "boss":
				P.hzcd = maxf(float(P.get("hzcd", 0.0)), 0.5)   # 박치기 직후엔 균열 장판이 겹쳐 안 들어와요
		if e.t == "spit" or e.t == "boss" or (e.t == "elite" and CU.has("C_bullet")):
			e.scd -= dt
			if e.scd <= 0.0:
				if e.t == "spit":
					e.scd = 2.6
					EB.append({"p": e.p, "v": (P.p - (e.p as Vector2)).normalized() * 210.0, "dmg": e.dmg * 1.3, "t": 4.0, "pct": 0.005})
				elif e.t == "elite":
					e.scd = 4.0
					for i in 8:
						EB.append({"p": e.p, "v": Vector2.from_angle(i * TAU / 8.0 + T) * 180.0, "dmg": e.dmg * 0.4, "t": 4.0, "pct": 0.01})
				elif e.get("fin", false):
					var rg: bool = e.hp < e.mh * 0.5
					e.scd = 1.8 if rg else 2.6
					var nb = 30 if rg else 24
					for i in nb:
						EB.append({"p": e.p, "v": Vector2.from_angle(i * TAU / nb + T * (1.0 if int(T) % 2 == 0 else -1.0)) * (220.0 if rg else 190.0), "dmg": e.dmg * 0.6 * float(e.get("bz", 1.0)), "t": 5.0, "pct": 0.006, "fin": true})
				else:
					e.scd = 3.5 if str(e.get("bk", "")) == "" else 6.0
					for i in 18:
						EB.append({"p": e.p, "v": Vector2.from_angle(i * TAU / 18.0 + T) * 190.0, "dmg": e.dmg * 0.35, "t": 5.0, "pct": 0.005})
	for b in EBM:
		b.t = float(b.t) - dt
		if b.t <= 0.0:
			FX.append({"k": "ring", "p": b.p, "t": 0.35, "r": b.r, "c": Color("#ffb040")})
			if (b.p as Vector2).distance_to(P.p) < float(b.r) + 10.0:
				hit_tag = "c_bomber"
				hurt_player(b.dmg, 0.01)
	EBM = EBM.filter(func(b): return b.t > 0.0)
	SHL.clear()
	for e in E:
		if e.t == "shield" and e.hp > 0:
			SHL.append(e.p)
	for sp2 in SPQ:
		E.append(_mk_enemy("grunt", sp2))
	SPQ.clear()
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
				var dl = dv.length()
				if dl < mn and dl > 0.01:
					var push = dv / dl * (mn - dl) * 0.5
					a.p -= push
					b.p += push

# ═════════ 평타 ═════════
func atk_range() -> float:
	var A: Dictionary = D.CHARS[P.ch].atk
	var r: float = A.rng * ST.rng
	if P.ch == "snipe":
		r *= (1.0 + 0.4 * P.focus) * (1.2 if CA.has("s_rng") else 1.0)
	return r

func _basic(dt: float) -> void:
	var A: Dictionary = D.CHARS[P.ch].atk
	if A.k == "none":
		return
	P.acd -= dt * aspd_mul()
	if P.acd > 0.0:
		return
	var rngv = atk_range()
	var tg = nearest(P.p, rngv + (10.0 if A.k == "melee" else 0.0))
	if tg == null:
		P.acd = 0.05
		return
	P.acd = A.cd
	P.acnt += 1
	_atk_sfx()
	var dir: Vector2 = ((tg.p as Vector2) - P.p).normalized()
	face_goal = dir
	P.aim_t = 0.3
	var dmg: float = A.dmg * (1.0 + lvl * 0.12) * (dmg_ap() if P.ch == "grav" else dmg_ad())
	if OH.has("o_triple") and P.acnt % 3 == 0:
		dmg *= 1.0 + [0.6, 1.0, 1.4][int(OH.o_triple) - 1]
	if LU.has("k_combo"):
		if tg.id == P.combo_id:
			P.combo = mini(5, P.combo + 1)
		else:
			P.combo_id = tg.id
			P.combo = 0
		dmg *= 1.0 + 0.1 * P.combo
	if A.k == "melee" and P.ch == "shadow":
		_sh_hit(dir, dmg, rngv, 1)
		var nh: int = 3 if CA.has("sh_three") else 2
		var hq: Array = P.get("sh_hq", [])
		for i in range(1, nh):
			hq.append([T + 0.09 * i, dir, dmg, rngv, -1 if i % 2 else 1])
		P.sh_hq = hq
	elif A.k == "melee":
		FX.append({"k": "swing", "p": P.p, "a": dir.angle(), "t": 0.2, "r": rngv})
		_onhit(tg, dmg)
		for e in near(P.p, rngv + 40.0):
			if is_same(e, tg):
				continue
			var dv: Vector2 = (e.p as Vector2) - P.p
			if dv.length() <= rngv + float(e.r) and absf(angle_difference(dv.angle(), dir.angle())) < 1.3:
				_onhit(e, dmg)
	elif P.ch == "grav":
		var no: int = 2 if CA.has("gv_twin") else 1
		var orr: float = 11.0 * (1.4 if uq("u_v_lens") else 1.0)
		for i in no:
			var sp2: float = (i - (no - 1) / 2.0) * 0.22
			_shoot(P.p, dir.rotated(sp2) * 360.0, dmg * (1.2 if uq("u_v_lens") else 1.0), {"k": "gorb", "atk": true, "r": orr, "pierce": 99, "slow": true, "life": rngv / 360.0 + 0.2, "col": Color(SKN().a) if skin_id != "" else Color("#8a5aff")})
	elif P.ch == "eng":
		_shoot(P.p, dir * 620.0, dmg, {"k": "wrench", "atk": true, "r": 8.0, "life": rngv / 620.0 + 0.15, "col": Color("#c8ccd6")})
	else:
		var full: bool = P.ch == "snipe" and P.focus >= 0.99
		var n = 1 + int(ST.extra_shot) + (1 if full and CA.has("s_multi") else 0)
		var pierce = (int(OH.get("o_pierce", 0))) + (99 if CA.has("X_s") else 0) + (3 if full and awk(2) else 0)
		var col: Color = Color(D.CHARS[P.ch].col).lightened(0.4)
		for i in n:
			var sp = (i - (n - 1) / 2.0) * 0.12
			_shoot(P.p, dir.rotated(sp) * 760.0, dmg, {"pierce": pierce, "col": col, "life": rngv / 760.0 + 0.1, "atk": true, "r": 7.0 if P.ch == "snipe" else 5.0})
	if LU.has("k_zap") and P.acnt % 4 == 0:
		var L = near(tg.p, 220.0)
		for i in mini(3, L.size()):
			FX.append({"k": "zap", "a": tg.p, "b": L[i].p, "t": 0.2})
			_shock(L[i])
			hurt(L[i], dmg * 0.6, "syn")
	if OH.has("o_home") and P.acnt % [4, 3, 2][int(OH.o_home) - 1] == 0:
		_shoot(P.p, Vector2.from_angle(rng.randf() * TAU) * 260.0, dmg * 0.7 * eff("onhit"), {"k": "missile", "life": 3.0, "col": Color("#ffb04a"), "boom": 40.0})

# 평타가 맞았을 때 (적중 효과)
func _onhit(e: Dictionary, dmg: float) -> void:
	hurt(e, dmg, "atk")
	_sfx("hit", -16.0, 0.07)
	var ef = eff("onhit")
	if OH.has("o_zap") and rng.randf() < [0.2, 0.3, 0.4][int(OH.o_zap) - 1] * ef:
		var n = 0
		for q in near(e.p, 160.0):
			if not is_same(q, e) and n < 2:
				FX.append({"k": "zap", "a": e.p, "b": q.p, "t": 0.2})
				_shock(q)
				hurt(q, dmg * 0.6, "syn")
				n += 1
	if OH.has("o_burn"):
		e.burn = 3.0
		e.bdmg = maxf(e.bdmg, dmg * [0.15, 0.25, 0.35][int(OH.o_burn) - 1] * ef)
	if OH.has("o_frost"):
		e.slow = maxf(e.slow, 1.5)
		if rng.randf() < [0.1, 0.15, 0.2][int(OH.o_frost) - 1] * ef:
			e.frz = 1.0

# ═════════ 무기 (마법) ═════════
func _wcd(id: String, base: float, dt: float) -> bool:
	var t: float = WS.get(id, 0.0) - dt
	WS[id] = t
	if t <= 0.0:
		WS[id] = base * cd_mul()
		return true
	return false

func _shoot(p: Vector2, v: Vector2, dmg: float, o: Dictionary = {}) -> void:
	var b = {"p": p, "v": v, "dmg": dmg, "t": o.get("life", 1.4), "r": o.get("r", 6.0), "pierce": o.get("pierce", 0), "k": o.get("k", "bullet"), "col": o.get("col", Color.WHITE), "hit": {}, "src": cur_src}
	b.merge(o)
	PR.append(b)

func _weapons(dt: float) -> void:
	var dm = dmg_ap()
	for id in W:
		var L: int = W[id]
		cur_src = id
		match id:
			"blade":
				var n = 1 + L
				var rad = 72.0 * area()
				for i in n:
					var a = T * 3.2 + i * TAU / n
					var bp = P.p + Vector2.from_angle(a) * rad
					for e in near(bp, 18.0 * area()):
						if T - float(e.hl.get("blade", -9.0)) > 0.35:
							e.hl.blade = T
							if P.ch == "guard":
								hurt(e, (8.0 + 4.0 * L) * kmul(0.7, 0.0), "p")
							else:
								hurt(e, (8.0 + 4.0 * L) * dm)
			"chain":
				if _wcd("chain", 1.6 - 0.15 * L, dt):
					var tg = nearest(P.p, 450.0)
					var hitn = {}
					var from = P.p
					for j in 3 + L:
						if tg == null:
							break
						FX.append({"k": "zap", "a": from, "b": tg.p, "t": 0.2})
						_shock(tg)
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
				var r = (70.0 + 12.0 * L) * area()
				for e in near(P.p, r):
					hurt(e, (10.0 + 5.0 * L) * dm * dt, "burn")
					if syn_n("fire") >= 3:
						e.burn = maxf(e.burn, 1.0)
			"rifle":
				var rngv: float = 420.0 * (1.0 + 0.4 * P.focus) * (1.2 if CA.has("s_rng") else 1.0)
				if _wcd("rifle", 0.5 * (1.0 - 0.06 * L), dt):
					var tg = nearest(P.p, rngv)
					if tg != null:
						var n = 1 + L / 4
						var dir: Vector2 = ((tg.p as Vector2) - P.p).normalized()
						for i in n:
							_shoot(P.p, dir.rotated((i - (n - 1) / 2.0) * 0.12) * 760.0, (9.0 + 3.0 * L) * dm, {"col": Color("#bff7fb"), "life": rngv / 760.0 + 0.1})
			"missile":
				var sig: bool = P.ch == "runner"
				# 렉 방지: 초당 미사일 수에 상한을 두고, 넘치는 만큼 한 발의 피해 · 폭발 범위를 키워요 (총 피해는 같음)
				var mcd: float = (1.2 - 0.1 * L) / (aspd_mul() * 2.3 if sig else 1.0)
				var cmul: float = 1.0
				if mcd < 0.22:
					cmul = 0.22 / mcd
					mcd = 0.22
				if _wcd("missile", mcd, dt):
					var mn: int = (2 if sig else 1) + L / 2 + (2 if CA.has("X_r") else 0)
					var shots: int = mini(mn, 4)
					var dmul: float = cmul * float(mn) / float(shots)
					if sig:
						P.mrate = float(mn) * cmul / mcd
					if sig:
						_atk_sfx()
					for i in shots:
						_shoot(P.p, Vector2.from_angle(rng.randf() * TAU) * 260.0, (14.0 + 5.0 * L) * (dmg_ad() if sig else dm) * dmul, {"k": "missile", "life": 3.0, "col": Color("#ffb04a"), "boom": (66.0 if sig else 50.0) * area() * minf(1.6, sqrt(dmul)), "atk": sig, "r": 6.0 * minf(1.8, sqrt(dmul)), "n": dmul, "sd": rng.randi() % 997})
			"shard", "pick":
				var cdv = (1.0 - 0.08 * L) if id == "shard" else (0.9 - 0.06 * L)
				if _wcd(id, cdv, dt):
					var n = (3 + L) if id == "shard" else (4 + L + (2 if CA.has("m_pick") else 0))
					var base = face
					var tg = nearest(P.p, 380.0)
					if tg != null:
						base = ((tg.p as Vector2) - P.p).normalized()
						if id == "pick" and P.ch == "miner":
							face_goal = base
							P.aim_t = 0.3
							_atk_sfx()
					for i in n:
						var a = rng.randf() * TAU if id == "shard" else base.angle() + rng.randf_range(-0.6, 0.6)
						var pm: float = mkmul() if id == "pick" else dm
						_shoot(P.p, Vector2.from_angle(a) * (520.0 if id == "shard" else 480.0), (7.0 + 3.0 * L) * pm,
							{"k": id, "life": 0.9 if id == "shard" else 0.6, "col": Color(D.WEAPONS[id].col), "slow": id == "shard", "pierce": 1 if id == "pick" else 0, "mf": mmagf() if id == "pick" else 1.0, "atk": id == "pick" and P.ch == "miner"})
			"laser":
				if _wcd("laser", 2.2 - 0.2 * L, dt):
					var tg = nearest(P.p, 600.0)
					var dir = face if tg == null else ((tg.p as Vector2) - P.p).normalized()
					var w = 14.0 * area()
					var a = P.p
					var b = P.p + dir * 560.0
					FX.append({"k": "laser", "a": a, "b": b, "t": 0.3, "w": w})
					for e in near((a + b) / 2.0, 290.0):
						var q = Geometry2D.get_closest_point_to_segment(e.p, a, b)
						if q.distance_to(e.p) < w + e.r:
							hurt(e, (22.0 + 10.0 * L) * dm)
			"sat":
				var n = 1 + L / 2
				var rad = 150.0 * area()
				for i in n:
					var a = -T * 1.6 + i * TAU / n
					var sp = P.p + Vector2.from_angle(a) * rad
					for e in near(sp, 24.0 * area()):
						if T - float(e.hl.get("sat", -9.0)) > 0.6:
							e.hl.sat = T
							hurt(e, (15.0 + 6.0 * L) * dm)
							e.kb = ((e.p as Vector2) - P.p).normalized() * 260.0
			"boom":
				if _wcd("boom", 1.4 - 0.1 * L, dt):
					var n = 1 + L / 3
					var tg = nearest(P.p, 400.0)
					var dir = face if tg == null else ((tg.p as Vector2) - P.p).normalized()
					for i in n:
						_shoot(P.p, dir.rotated((i - (n - 1) / 2.0) * 0.35) * 520.0, (12.0 + 5.0 * L) * dm, {"k": "boom", "life": 1.6, "pierce": 999, "col": Color("#c8ccd8"), "r": 12.0, "hcd": 0.4})
			"mine":
				if _wcd("mine", 1.6 - 0.15 * L, dt) and MN.size() < 12:
					MN.append({"p": P.p, "t": 0.0, "L": L})
			"pulse":
				if _wcd("pulse", 1.3 - 0.1 * L, dt):
					var r = (140.0 + 15.0 * L) * area() * (1.3 if CA.has("d_pulse") else 1.0) * (1.4 if CA.has("X_d") else 1.0) * (1.15 if uq("u_d_area") else 1.0)
					var beat: bool = false
					if uq("u_d_beat"):
						P.beat = int(P.get("beat", 0)) + 1
						beat = int(P.beat) % 3 == 0
					if beat:
						r *= 1.5
						heal(P.mh * 0.04)
						FX.append({"k": "ring", "p": P.p, "t": 0.5, "r": r * 1.05, "c": Color("#d8ffd0")})
					var pc1: Color = Color(SKN().pc[1]) if skin_id != "" else Color("#b0ffb8")
					if P.ch == "medic":
						_atk_sfx()
					if skin_id == "lg_rain":
						FX.append({"k": "ripple", "p": P.p, "t": 0.6, "r": r})
						if _evo_on():
							FX.append({"k": "ripple", "p": P.p, "t": 0.45, "r": r * 0.65})
					elif skin_id == "lg_petal":
						FX.append({"k": "petring", "p": P.p, "t": 0.55, "r": r})
					else:
						FX.append({"k": "ring", "p": P.p, "t": 0.4, "r": r, "c": pc1})
						FX.append({"k": "ring", "p": P.p, "t": 0.25, "r": r * 0.6, "c": pc1.lightened(0.6)})
					for e in near(P.p, r):
						var bm: float = 0.125 if (e.t == "boss" or e.get("fin", false)) else (0.25 if e.t == "elite" else 1.0)
						var pmh: float = float(e.mh) * medic_pct(L) * bm
						if P.ch == "medic":
							_onhit(e, (35.0 + 11.0 * L) * dm * (1.4 if awk(2) else 1.0) * (2.0 if beat else 1.0))
							if float(e.hp) > 0.0:
								hurt(e, pmh * (2.0 if beat else 1.0))
						else:
							hurt(e, (35.0 + 11.0 * L) * dm * (1.4 if awk(2) else 1.0) + pmh)
						if awk(2):
							e.slow = maxf(e.slow, 1.0)
					heal(2.0 + L)
	for m in MN:
		m.t += dt
		if m.t < 0.5:
			continue
		if not near(m.p, 26.0).is_empty() or m.t > 12.0:
			m.done = true
			var r = 70.0 * area()
			FX.append({"k": "ring", "p": m.p, "t": 0.35, "r": r, "c": Color("#7ad8ff")})
			cur_src = "mine"
			for e in near(m.p, r):
				hurt(e, (25.0 + 10.0 * m.L) * dm)
				e.frz = maxf(e.frz, 1.0)
	MN = MN.filter(func(m): return not m.has("done"))
	if LU.has("k_dash"):
		dash_t -= dt
		if dash_t <= 0.0 and mv.length() > 0.1:
			dash_t = 8.0
			P.p += mv.normalized() * 120.0
			FX.append({"k": "ring", "p": P.p, "t": 0.4, "r": 140.0, "c": Color("#5ad8ff")})
			for e in near(P.p, 140.0):
				hurt(e, (20.0 + 4.0 * lvl) * maxf(dmg_ad(), dmg_ap()), "syn")
				e.kb = ((e.p as Vector2) - P.p).normalized() * 300.0

var pr_add: Array = []
func _projectiles(dt: float) -> void:
	if not pr_add.is_empty():
		for a in pr_add:
			_shoot(a[0], a[1], a[2], a[3])
		pr_add.clear()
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
		cur_src = "squad" if b.get("sq", false) else str(b.get("src", ""))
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
				if float(b.get("n", 1.0)) >= 3.0 and FX.size() < 220:
					for k in mini(4, int(float(b.n) / 3.0)):
						FX.append({"k": "ring", "p": (b.p as Vector2) + Vector2.from_angle(rng.randf() * TAU) * rng.randf_range(10.0, b.boom * 0.6), "t": 0.22, "r": b.boom * 0.4, "c": Color("#ffd27a")})
				if b.get("atk", false):
					_onhit(e, b.dmg)
				for q in near(b.p, b.boom):
					if not (b.get("atk", false) and is_same(q, e)):
						hurt(q, b.dmg * (0.6 if b.get("atk", false) else 1.0))
				b.t = 0.0
				break
			if b.get("atk", false):
				magf = float(b.get("mf", 1.0))
				_onhit(e, b.dmg)
				magf = 1.0
				if b.k == "wrench" and CA.has("e_wrench") and not b.get("bnc", false):
					for q2 in near(e.p, 220.0):
						if not is_same(q2, e):
							pr_add.append([e.p, ((q2.p as Vector2) - (e.p as Vector2)).normalized() * 620.0, b.dmg * 0.8, {"k": "wrench", "atk": true, "r": 8.0, "life": 0.45, "bnc": true, "col": b.col, "hit": {e.id: T}}])
							break
			else:
				magf = float(b.get("mf", 1.0))
				hurt(e, b.dmg, "sq" if b.get("sq", false) else "w")
				magf = 1.0
			if b.get("slow", false):
				e.slow = maxf(e.slow, 2.5 if (b.k == "gorb" and CA.has("gv_slow")) else 1.5)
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
			hit_tag = "b_fin" if b.get("fin", false) else "b"
			hurt_player(b.dmg, float(b.get("pct", 0.0)))
			b.t = 0.0
	EB = EB.filter(func(b): return b.t > 0.0)

# ═════════ 동료 로봇 ═════════
func add_bot(k: String) -> void:
	if SQ.size() >= int(ST.sqcap):
		return
	SQ.append({"k": k, "star": 1, "p": P.p + Vector2.from_angle(rng.randf() * TAU) * 40.0, "cd": rng.randf(), "tg": null, "home": Vector2.ZERO, "rt": 0.0, "fa": 0.0})
	FX.append({"k": "ring", "p": P.p, "t": 0.5, "r": 80.0, "c": Color(D.BOTS[k].col)})
	_merge()
	_calc_syn()

func _merge() -> void:
	var again = true
	while again:
		again = false
		for k in D.BOTS:
			for s in [1, 2]:
				var L: Array = SQ.filter(func(b): return b.k == k and b.star == s)
				if L.size() >= 3:
					for i in 3:
						SQ.erase(L[i])
					SQ.append({"k": k, "star": s + 1, "p": L[0].p, "cd": 0.0, "tg": null, "home": Vector2.ZERO, "rt": 0.0, "fa": 0.0})
					FX.append({"k": "ring", "p": L[0].p, "t": 0.7, "r": 120.0, "c": Color("#ffe14a")})
					msg("합체! " + (D.BOTS[k].up if s + 1 == 2 else "★3 " + D.BOTS[k].up))
					if LU.has("q_heal"):
						heal(P.mh * 0.2)
					again = true

func _squad(dt: float) -> void:
	var n = SQ.size()
	var m = sq_mul()
	var cdk: float = 1.0 / ST.sqaspd
	for i in n:
		var b: Dictionary = SQ[i]
		var star_m: float = [1.0, 2.6, 6.0][int(b.star) - 1] * (1.5 if LU.has("k_fuse") and b.star > 1 else 1.0)
		var ring = 78.0 if i < 8 else 120.0
		var cnt = mini(n, 8) if i < 8 else n - 8
		var a = T * 0.7 + (i % 8) * TAU / maxf(cnt, 1)
		b.home = P.p + Vector2.from_angle(a) * ring
		if b.k == "shield":
			b.home = P.p + face * 58.0 + face.orthogonal() * (i % 2 * 2 - 1) * 16.0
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
								hurt(q, 35.0 * star_m * m, "sq")
							b.rt = 5.0
							b.tg = null
							continue
						elif b.cd <= 0.0:
							b.cd = 0.5 * cdk
							hurt(b.tg, 10.0 * star_m * m, "sq")
							FX.append({"k": "slash", "p": b.tg.p, "t": 0.15, "a": ((b.tg.p as Vector2) - (b.p as Vector2)).angle()})
				b.p = (b.p as Vector2).move_toward(go, (380.0 if b.tg != null else 300.0) * dt)
				continue
			"gun", "frost":
				if b.cd <= 0.0:
					var tg = nearest(b.p, 380.0)
					if tg != null:
						b.cd = (0.7 if b.k == "gun" else 1.0) * cdk
						var dv: Vector2 = ((tg.p as Vector2) - (b.p as Vector2)).normalized()
						b.fa = dv.angle()
						_shoot(b.p, dv * 640.0, (8.0 if b.k == "gun" else 6.0) * star_m * m, {"col": Color(D.BOTS[b.k].col), "frost": b.k == "frost", "life": 0.8, "sq": true})
			"heal":
				heal(1.2 * star_m * dt)
			"shield":
				for e in near(b.p, 40.0):
					e.kb = ((e.p as Vector2) - P.p).normalized() * 200.0
					if T - float(e.hl.get("shd", -9.0)) > 0.5:
						e.hl.shd = T
						hurt(e, 6.0 * star_m * m, "sq")
			"flame":
				var tg = nearest(b.p, 120.0)
				if tg != null:
					b.fa = ((tg.p as Vector2) - (b.p as Vector2)).angle()
					for e in near(b.p, 120.0):
						var dv: Vector2 = (e.p as Vector2) - (b.p as Vector2)
						if absf(angle_difference(dv.angle(), b.fa)) < 0.5:
							hurt(e, 14.0 * star_m * m * dt, "burn")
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
				_shoot(u.p, ((tg.p as Vector2) - (u.p as Vector2)).normalized() * 700.0, 7.0 * u.m, {"col": Color("#ffd76a"), "life": 0.6, "sq": true})
	TU = TU.filter(func(u): return u.t > 0.0)

# ═════════ 캐릭터 패시브 · 줍는 것 ═════════
func _passives(dt: float) -> void:
	var moving = mv.length() > 0.1
	P.rush = maxf(0.0, P.rush - dt)
	P.kbuf = maxf(0.0, P.kbuf - dt)
	P.hitspd = maxf(0.0, P.hitspd - dt)
	if LU.has("k_surge"):
		surge_t -= dt
		if surge_t <= 0.0:
			surge_t = 10.0
	if LU.has("k_regen"):
		heal(P.mh * 0.01 * dt)
	if LU.has("s_mrg") and moving:
		heal(1.0 * dt)
	if uq("u_mfort"):
		var pool: float = float(P.get("fort_pool", 0.0))
		if pool > 0.0:
			var dd: float = minf(pool, maxf(pool / 3.0, P.mh * 0.01) * dt)
			P.fort_pool = pool - dd
			P.hp -= dd
			if P.hp <= 0.0:
				P.hp = 1.0
		P.fort_t = float(P.get("fort_t", 5.0)) - dt
		if P.fort_t <= 0.0:
			P.fort_t = 5.0
			heal(P.mh * 0.03)
	if P.ch == "guard" and float(P.get("gecho_t", -9.0)) > 0.0 and T >= float(P.gecho_t):
		P.gecho_t = -9.0
		FX.append({"k": "whirl", "p": P.p, "t": 0.4, "r": float(P.echo_r) * 0.85})
		var keep_e = cur_src
		cur_src = "whirl"
		_whirl_hit(float(P.echo_r) * 0.85, 1.0)
		cur_src = keep_e
	if P.ch == "miner":
		_miner_kit(dt, moving)
	elif P.ch == "pyro":
		_pyro_kit(dt, moving)
	elif P.ch == "shadow":
		_shadow_kit(dt)
	elif P.ch == "eng":
		_eng_kit(dt)
	elif P.ch == "grav":
		_grav_kit(dt)
	match P.ch:
		"snipe":
			# 집중: 맞힐수록 쌓이고, 1.5초 못 맞히면 줄어요 (멈춰 있으면 조금씩 더 쌓임)
			if T - float(P.get("fhit", -9.0)) > 1.5:
				P.focus = maxf(0.5 if CA.has("s_keep") else 0.0, P.focus - dt * 0.4 * (0.5 if uq("u_s_steady") else 1.0))
			if not moving:
				P.focus = minf(1.0, P.focus + dt * 0.08 * (1.5 if awk(1) else 1.0))
			if P.focus >= 0.99:
				P.fsh_t = float(P.get("fsh_t", 0.0)) - dt
				if P.fsh_t <= 0.0:
					var aug: bool = CA.has("s_pierce")
					P.fsh_t = 6.0 if aug else 8.0
					P.shd = maxf(float(P.get("shd", 0.0)), P.mh * (0.15 if aug else 0.10))
					cdreg("s_pierce", float(P.fsh_t))
					FX.append({"k": "ring", "p": P.p, "t": 0.35, "r": 50.0, "c": Color("#9ae8ff")})
			if awk(3) and P.focus >= 0.99:
				P.flash_cd = float(P.get("flash_cd", 0.0)) - dt
				if P.flash_cd <= 0.0:
					var tg = nearest(P.p, 900.0)
					if tg != null:
						P.flash_cd = 2.0
						var dir: Vector2 = ((tg.p as Vector2) - P.p).normalized()
						var b: Vector2 = P.p + dir * 1000.0
						FX.append({"k": "laser", "a": P.p, "b": b, "t": 0.3, "w": 14.0})
						var keep_src = cur_src
						cur_src = "atk"
						var dmg: float = D.CHARS.snipe.atk.dmg * (1.0 + lvl * 0.12) * dmg_ad() * 4.0
						for e in E:
							if e.hp > 0 and Geometry2D.get_closest_point_to_segment(e.p, P.p, b).distance_to(e.p) < 26.0 + float(e.r):
								hurt(e, dmg, "atk")
						cur_src = keep_src
		"runner":
			var smx = float(run_max())
			P.ign_cd = maxf(0.0, P.ign_cd - dt)
			P.burst = maxf(0.0, P.burst - dt)
			P.burst_cd = maxf(0.0, P.burst_cd - dt)
			if moving:
				if not P.was_mv and CA.has("r_ign") and P.ign_cd <= 0.0:
					P.stk = maxf(P.stk, 10.0)
					P.ign_cd = 4.0
				P.stk = minf(smx, P.stk + dt * 3.0 * ST.spd)
				P.keep = 3.0 if CA.has("r_keep") else 0.0
				P.trail_t -= dt
				if P.trail_t <= 0.0:
					P.trail_t = 0.07
					TR.append({"p": P.p, "t": 2.2 if CA.has("r_long") else 1.2})
				if CA.has("r_regen"):
					heal(1.5 * dt)
			elif P.keep > 0.0:
				P.keep = maxf(0.0, P.keep - dt)
			else:
				P.stk = maxf(0.0, P.stk - dt * 3.0 * (0.5 if uq("u_n_static") else 1.0))
			P.was_mv = moving
			if uq("u_n_static") and P.stk >= smx:
				P.stz = float(P.get("stz", 1.0)) - dt
				if P.stz <= 0.0:
					P.stz = 1.0
					var ns = 0
					var keep_z = cur_src
					cur_src = "static"
					for q in near(P.p, 220.0):
						if ns < 3:
							ns += 1
							FX.append({"k": "zap", "a": P.p, "b": q.p, "t": 0.18})
							hurt(q, D.CHARS.runner.atk.dmg * dmg_ad() * 0.8, "p")
					cur_src = keep_z
			if awk(3) and P.stk >= smx:
				P.brg = float(P.get("brg", 3.0)) - dt
				if P.brg <= 0.0:
					P.brg = 3.0
					var keep_src = cur_src
					cur_src = "missile"
					var L: int = int(W.get("missile", 1))
					for i in 8:
						_shoot(P.p, Vector2.from_angle(i * TAU / 8.0) * 320.0, (14.0 + 5.0 * L) * dmg_ad(), {"k": "missile", "life": 3.0, "col": Color("#ffb04a"), "boom": 56.0})
					cur_src = keep_src
			if CA.has("r_burst") and P.stk >= smx and P.burst_cd <= 0.0:
				P.burst = 5.0
				P.burst_cd = 20.0
				msg("출력 과부하! 유도탄 두 배")
		"miner":
			mine_t -= dt
			if mine_t <= 0.0:
				mine_t = (30.0 if CA.has("m_more") else 44.0) * (0.7 if awk(1) else 1.0)
				if PK.filter(func(q): return q.k == "mine").size() < (5 if awk(3) else 3):
					PK.append({"k": "mine", "p": P.p + Vector2.from_angle(rng.randf() * TAU) * rng.randf_range(300, 600), "t": 0.0, "prog": 0.0, "jack": rng.randf() < (0.35 if awk(3) else 0.12)})
					msg("광산이 솟았다")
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
	for tr in TR:
		tr.t -= dt
	TR = TR.filter(func(q): return q.t > 0.0)
	if P.ch == "runner" and TR.size() > 0:
		cur_src = "trail"
		var dps = (6.0 + lvl * 0.8) * (1.6 if CA.has("r_trail") else 1.0) * kmul(1.0, 0.0) * (1.4 if uq("u_r_trail") else 1.0)
		for i in range(0, TR.size(), 3):
			for e in near(TR[i].p, 22.0):
				if T - float(e.hl.get("tr", -9.0)) > 0.3:
					e.hl.tr = T
					hurt(e, dps * 0.3, "p")
	P.on_mine = null
	for q in PK:
		q.t += dt
		var d = (q.p as Vector2).distance_to(P.p)
		match q.k:
			"mine":
				if d < 46.0:
					P.on_mine = q
					q.prog += dt / (4.5 if CA.has("m_quick") else 6.0) * (1.25 if uq("u_m_quick") else 1.0)
					if q.prog >= 1.0:
						q.done = true
						_mine_reward(q)
				else:
					q.prog = maxf(0.0, q.prog - dt * 0.15)
			"pack":
				if d < (160.0 if CA.has("d_mag") else 30.0):
					q.p = (q.p as Vector2).move_toward(P.p, 500.0 * dt)
				if d < 26.0:
					q.done = true
					var k = (1.6 if CA.has("d_big") else 1.0) * (2.0 if uq("u_d_spring") else 1.0)
					add_stat("hp", 8.0 * k)
					heal(P.mh * 0.25 * k)
					if CA.has("d_wave"):
						FX.append({"k": "ring", "p": P.p, "t": 0.4, "r": 200.0, "c": Color("#8be28b")})
						for e in near(P.p, 200.0):
							hurt(e, 40.0 * dmg_ap())
					FX.append({"k": "ring", "p": P.p, "t": 0.4, "r": 60.0, "c": Color("#8be28b")})
					TXT.append({"p": P.p + Vector2(0, -30), "s": "+최대 체력 · 피해 ↑", "t": 0.9, "c": Color("#8be28b")})
			"orb":
				if d < 120.0:
					q.p = (q.p as Vector2).move_toward(P.p, 420.0 * dt)
				if d < 20.0:
					q.done = true
					heal(8.0)
			"chest":
				if d < 30.0:
					q.done = true
					_open_cards("보물 상자", int(q.min))
	PK = PK.filter(func(q): return not q.has("done"))

func _mine_reward(q: Dictionary) -> void:
	cur_src = "mineb"
	_sfx("mine", -4.0)
	ST.ap += 0.10
	P.mined = int(P.get("mined", 0)) + 1
	if uq("u_m_gold"):
		add_gold(40)
	TXT.append({"p": P.p + Vector2(0, -60), "s": "마법력 +10", "t": 1.4, "c": Color("#c08cff"), "z": 16})
	if awk(2):
		FX.append({"k": "ring", "p": q.p, "t": 0.6, "r": 320.0, "c": Color("#c08cff")})
		for e in near(q.p, 320.0):
			magf = mmagf()
			hurt(e, (80.0 + 12.0 * lvl) * mkmul())
			magf = 1.0
	if CA.has("m_blast") or CA.has("X_m"):
		var br: float = 260.0 if CA.has("X_m") else 180.0
		FX.append({"k": "ring", "p": q.p, "t": 0.5, "r": br, "c": Color("#f2a64e")})
		for e in near(q.p, br):
			magf = mmagf()
			hurt(e, (50.0 + 8.0 * lvl) * mkmul() * (2.0 if CA.has("X_m") else 1.0))
			magf = 1.0
	if CA.has("m_ap"):
		add_stat("ap", 0.05 / eff("ap"))
	for i in (2 if CA.has("m_two") else 1):
		if rng.randf() < 0.55:
			heal(P.mh * 0.4)
			TXT.append({"p": P.p + Vector2(0, -30), "s": "+체력", "t": 1.0, "c": Color("#8be28b")})
		else:
			var mn = 2 if q.jack else 0
			if CA.has("m_jack") and rng.randf() < 0.25:
				mn += 1
			_open_cards("광산 보상", mini(mn, 2))

# ═════════ 증강 카드 ═════════
func _roll_rar(mn: int = 0) -> int:
	var tot = 0.0
	for r in D.RAR:
		tot += r.w
	var x = rng.randf() * tot
	var i = 0
	for r in D.RAR:
		x -= r.w
		if x <= 0.0:
			break
		i += 1
	i = mini(i, 3)
	if CA.has("L_gold") and i < 3 and rng.randf() < 0.2:
		i += 1
	return maxi(i, mn)

# 효율 좋은 증강은 나올 확률 0.7배
func _wt(base: float, k: String) -> float:
	return base * (0.7 if eff(k) > 1.0 else 1.0)

func _pool() -> Array:
	var o: Array = []
	var wn = W.size()
	var wm = 1.4 if LU.has("m_more") else 1.0
	for id in D.WEAPONS:
		var w: Dictionary = D.WEAPONS[id]
		if not (D.WPN[P.ch] as Array).has(id):
			continue
		if W.has(id):
			if W[id] < 5:
				o.append({"ty": "w", "id": id, "w": _wt(3.0, "weapon") * wm})
		elif wn < 6:
			o.append({"ty": "w", "id": id, "w": _wt(2.2, "weapon") * wm})
	var sn = SL.size()
	for id in D.STATS:
		if (D.NOSTAT[P.ch] as Array).has(D.STATS[id].k):
			continue
		if SL.has(id):
			if SL[id] < 5:
				o.append({"ty": "s", "id": id, "w": _wt(2.0, D.STATS[id].k)})
		elif sn < 8:
			o.append({"ty": "s", "id": id, "w": _wt(1.6, D.STATS[id].k)})
	for id in D.ONHIT:
		if int(OH.get(id, 0)) < 3 and (P.ch == "snipe" or (P.ch == "runner" and id != "o_home" and id != "o_triple")):
			o.append({"ty": "o", "id": id, "w": _wt(1.6, "onhit")})
	if SQ.size() < int(ST.sqcap):
		var bm = 1.4 if LU.has("q_more") else 1.0
		for id in D.BOTS:
			o.append({"ty": "b", "id": id, "w": 1.8 * bm})
	for a in D.CHAR_AUG[P.ch]:
		if int(CA.get(a[0], 0)) < int(a[3]):
			o.append({"ty": "c", "id": a[0], "n": a[1], "d": a[2], "w": 2.0, "fr": (int(a[4]) if a.size() > 4 else -1)})
	return o

func _open_cards(title: String, mn: int = 0) -> void:
	cards = []
	if ovl > 0:
		for k in 3:
			cards.append(_ovl_xcard() if rng.randf() < 0.15 else _ovl_ocard())
		card_title = title
		card_t = 0.0
		return
	var pool = _pool()
	if P.get("gold1", false):
		P.gold1 = false
		mn = maxi(mn, 1)
	for k in 3:
		cards.append(_one_card(pool, mn))
	card_title = title
	card_t = 0.0

func _one_card(pool: Array, mn: int = 0) -> Dictionary:
	var r = _roll_rar(mn)
	if r == 3:
		var L: Array = D.LEGEND.filter(func(a): return not CA.has(a[0]) and not cards.any(func(c): return c.get("id", "") == a[0]))
		if not L.is_empty():
			var a: Array = L[rng.randi() % L.size()]
			return {"ty": "L", "id": a[0], "n": a[1], "d": a[2], "r": 3}
		r = 2
	var avail: Array = pool.filter(func(q): return not cards.any(func(c): return c.ty == q.ty and c.id == q.id))
	if avail.is_empty():
		return {"ty": "heal", "id": "heal", "n": "응급 수리", "d": "체력 50% 회복", "r": 0}
	var tot = 0.0
	for q in avail:
		tot += q.w
	var x = rng.randf() * tot
	var pick: Dictionary = avail[0]
	for q in avail:
		x -= q.w
		if x <= 0.0:
			pick = q
			break
	var c = pick.duplicate()
	c.r = r if pick.ty != "c" else (int(pick.fr) if int(pick.get("fr", -1)) >= 0 else maxi(1, r))
	return c

func reroll(i: int) -> void:
	if rerolls <= 0 or i < 0 or i >= cards.size():
		return
	rerolls -= 1
	var pool = _pool()
	var old: Dictionary = cards[i]
	var nc = old
	for t in 10:
		nc = (_ovl_xcard() if old.ty == "X" else _ovl_ocard()) if old.ty in ["O", "X"] else _one_card(pool)
		if not (nc.ty == old.ty and nc.get("id", "") == old.get("id", "")):
			break
	cards[i] = nc
	card_t = 0.34

func card_text(c: Dictionary) -> Array:
	var r: int = c.r
	var add: int = [1, 2, 3, 3, 1][r]
	var star = " ★" if c.ty in ["s", "o", "w"] and eff(_ck(c)) > 1.0 else ""
	match c.ty:
		"w":
			var w: Dictionary = D.WEAPONS[c.id]
			var cur: int = W.get(c.id, 0)
			var nl: int = mini(5, cur + add)
			return ["무기 · 마법", w.n + star, (w.d if cur == 0 else "레벨 " + str(cur) + " → " + str(nl)) + (" (Lv " + str(nl) + "로 시작)" if cur == 0 and nl > 1 else ""), w.tag]
		"s":
			var s: Dictionary = D.STATS[c.id]
			var cur: int = SL.get(c.id, 0)
			var e = "  (효율 ×1.5)" if eff(s.k) > 1.0 else ""
			return ["능력", s.n + star, s.d + (" ×" + str(add) if add > 1 else "") + e + " · Lv " + str(mini(5, cur + add)), ""]
		"o":
			var o: Dictionary = D.ONHIT[c.id]
			var cur: int = OH.get(c.id, 0)
			var nl: int = mini(3, cur + mini(add, 2))
			return ["평타 강화", o.n + star, o.d + " · Lv " + str(nl) + "/3" + ("  (효율 ×1.5)" if eff("onhit") > 1.0 else ""), o.tag]
		"b":
			var b: Dictionary = D.BOTS[c.id]
			return ["로봇 동료", b.n + (" ×" + str(add) if add > 1 else ""), b.d + " · 3대 모이면 " + b.up, b.tag]
		"c":
			return [D.CHARS[P.ch].n + " 전용", c.n, c.d, ""]
		"L":
			return ["전설", c.n, c.d, ""]
		"O":
			var hv: int = int(CA.get(c.id, 0))
			return ["과부하 강화", c.n, c.d + ("  (보유 " + str(hv) + ")" if hv > 0 else ""), ""]
		"X":
			return ["과부하 변신", c.n, c.d, ""]
	return ["", c.n, c.d, ""]

func _ck(c: Dictionary) -> String:
	match c.ty:
		"w": return "weapon"
		"s": return D.STATS[c.id].k
		"o": return "onhit"
	return ""

func pick_card(i: int) -> void:
	if i < 0 or i >= cards.size():
		return
	var c: Dictionary = cards[i]
	var add: int = [1, 2, 3, 3, 1][int(c.r)]
	var info = card_text(c)
	taken.append([info[1].replace(" ★", ""), int(c.r), c.ty, c.get("id", ""), info[2], info[0]])
	var ap = 0
	if c.ty == "w":
		ap = 1
	if c.ty in ["s", "o"] and eff(_ck(c)) > 1.0:
		ap = 1
	elif c.ty == "c":
		ap = 2
	if ap > 0:
		_awake_add(ap)
	add_gold(int(D.RAR[int(c.r)].gold))
	_sfx("pick", -4.0)
	match c.ty:
		"w":
			W[c.id] = mini(5, int(W.get(c.id, 0)) + add)
		"s":
			var old: int = SL.get(c.id, 0)
			var nl: int = mini(5, old + add)
			SL[c.id] = nl
			var s: Dictionary = D.STATS[c.id]
			if c.id == "sqcap":
				ST.sqcap = int(ST.sqcap) + 2 * (nl - old)
			else:
				add_stat(s.k, s.v * (nl - old))
		"o":
			OH[c.id] = mini(3, int(OH.get(c.id, 0)) + mini(add, 2))
		"b":
			for k in add:
				add_bot(c.id)
		"c":
			CA[c.id] = int(CA.get(c.id, 0)) + 1
			match c.id:
				"g_fast": add_stat("rage", 1.0)
				"s_crit": add_stat("crit", 0.12 / eff("crit"))
				"s_critd": add_stat("critd", 0.6 / eff("critd"))
				"r_spd": add_stat("spd", 0.12 / eff("spd"))
				"r_hp": add_stat("hp", 30.0 / eff("hp"))
				"d_hp": add_stat("hp", 35.0 / eff("hp"))
				"p_hp":
					add_stat("hp", 40.0 / eff("hp"))
					add_stat("armor", 3.0 / eff("armor"))
				"d_regen": add_stat("regen", 1.0 / eff("regen"))
				"sh_dodge": add_stat("dodge", 0.08 / eff("dodge"))
				"sh_hp": add_stat("hp", 35.0 / eff("hp"))
				"gv_hp": add_stat("hp", 40.0 / eff("hp"))
				"e_hp":
					add_stat("hp", 40.0 / eff("hp"))
					add_stat("armor", 3.0 / eff("armor"))
		"L":
			CA[c.id] = 1
			match c.id:
				"L_army":
					var ks = D.BOTS.keys()
					for k in 3:
						ST.sqcap = maxi(int(ST.sqcap), SQ.size() + 1)
						add_bot(ks[rng.randi() % ks.size()])
				"L_wlv":
					for w in W:
						W[w] = mini(5, int(W[w]) + 1)
				"L_gamble":
					ST.extra_shot = int(ST.extra_shot) + 2
					ST.spd *= 0.8
				"L_giant":
					P.mh += 100.0
					P.hp += 100.0
					ST.area += 0.3
				"L_star":
					for b in SQ:
						b.star = mini(3, int(b.star) + 1)
				"L_gold":
					ST.goldm += 0.3
		"O":
			CA[c.id] = int(CA.get(c.id, 0)) + 1
			_apply_ovl(c)
		"X":
			CA[c.id] = 1
			_apply_ovl(c)
		"heal":
			heal(P.mh * 0.5)
	_calc_syn()
	cards = []
	FX.append({"k": "ring", "p": P.p, "t": 0.5, "r": 90.0, "c": Color(D.RAR[int(c.r)].c)})

# ═════════ 상점 (재료 → 하위 → 코어 조합 · 12칸 + 사용 2칸) ═════════
const SLOT_N = 12
func _is_act(id: String) -> bool:
	return str(D.ITEMS[id].k) == "act"

func item_vis(id: String) -> bool:
	var it: Dictionary = D.ITEMS[id]
	if it.has("only") and it.only != P.ch:
		return false
	var ks: Array = (it.s as Dictionary).keys()
	if not ks.is_empty() and (D.NOSTAT[P.ch] as Array).has(ks[0]):
		return false
	return true

# 이 아이템을 만들 때 쓰일 내가 가진 아이템들 (롤처럼 하위 재료가 있으면 그만큼 싸져요)
func _plan(id: String) -> Array:
	var used: Array = []
	_plan_rec(id, used)
	return used

func _plan_rec(id: String, used: Array) -> void:
	for c in D.ITEMS[id].from:
		if INV.has(c) and not used.has(c):
			used.append(c)
		else:
			_plan_rec(c, used)

func item_cost(id: String) -> int:
	var c: int = int(D.ITEMS[id].p)
	for u in _plan(id):
		c -= int(D.ITEMS[u].p)
	return maxi(0, c)

func item_ok(id: String) -> bool:
	if not item_vis(id) or INV.has(id):
		return false
	if D.ITEMS[id].t == "myth" and INV.keys().any(func(k): return D.ITEMS.has(k) and D.ITEMS[k].t == "myth"):
		return false
	var pl: Array = _plan(id)
	var act: bool = _is_act(id)
	var n: int = INV.keys().filter(func(k): return _is_act(k) == act).size()
	var freed: int = pl.filter(func(k): return _is_act(k) == act).size()
	return n - freed + 1 <= (2 if act else SLOT_N)

func item_price(id: String) -> int:
	return item_cost(id)

func item_spent(id: String) -> int:
	return int(D.ITEMS[id].p)

func sell_price(id: String) -> int:
	return int(item_spent(id) * 0.7)

func _item_apply(it: Dictionary, sg: float) -> void:
	for k in it.s:
		var v: float = float(it.s[k])
		if sg > 0.0:
			add_stat(k, v)
			continue
		var x: float = v * eff(k)
		match str(k):
			"rage": ST.rage_need = int(ST.rage_need) + 1
			"exec": ST.exec = 0.0
			"dodge": ST.dodge = maxf(0.0, ST.dodge - x)
			"cd": ST.cdm = minf(1.0, ST.cdm + x)
			"apen": ST.apen = maxf(0.0, ST.apen - x)
			"movedr": ST.movedr = maxf(0.0, ST.movedr - x)
			_: add_stat(k, -v)
	if sg < 0.0:
		P.hp = clampf(P.hp, 1.0, P.mh)

func _item_remove(id: String) -> void:
	if not INV.has(id):
		return
	_item_apply(D.ITEMS[id], -1.0)
	INV.erase(id)
	ACT_T.erase(id)

func sell(id: String) -> void:
	if not INV.has(id):
		return
	gold += sell_price(id)
	_item_remove(id)
	shop_sel = ""
	_sfx("coin", -2.0)

# 같은 종류(부속 · 사용) 안에서 자리 옮기기
func item_move(id: String, d: int) -> void:
	if not INV.has(id):
		return
	var act: bool = _is_act(id)
	var grp: Array = INV.keys().filter(func(k): return _is_act(k) == act)
	var i = grp.find(id)
	var j = i + d
	if j < 0 or j >= grp.size():
		return
	grp[i] = grp[j]
	grp[j] = id
	var other: Array = INV.keys().filter(func(k): return _is_act(k) != act)
	var nv = {}
	for k in (other + grp if act else grp + other):
		nv[k] = INV[k]
	INV = nv

func buy(id: String) -> void:
	if not D.ITEMS.has(id) or not item_ok(id):
		return
	var cost: int = item_cost(id)
	if gold < cost and not inf_gold:
		return
	if not inf_gold:
		gold -= cost
	# 하위템을 써서 만들면 그 자리를 이어받아요
	var pl: Array = _plan(id)
	var keep_slot = ""
	for u in pl:
		if _is_act(u) == _is_act(id) and keep_slot == "":
			keep_slot = u
	if keep_slot != "":
		var nv = {}
		for k in INV:
			nv[id if k == keep_slot else k] = 1 if k == keep_slot else INV[k]
		_item_apply(D.ITEMS[keep_slot], -1.0)
		ACT_T.erase(keep_slot)
		INV = nv
		for u in pl:
			if u != keep_slot:
				_item_remove(u)
	else:
		for u in pl:
			_item_remove(u)
		INV[id] = 1
	_item_apply(D.ITEMS[id], 1.0)
	_sfx("coin", -4.0)
	buy_fx_id = id
	buy_fx_t = Time.get_ticks_msec() * 0.001
	var it: Dictionary = D.ITEMS[id]
	FX.append({"k": "ring", "p": P.p, "t": 0.4, "r": 70.0 if it.t in ["mat", "comp"] else 120.0, "c": Color(it.col)})
	shop_sel = id

const BONUS_N = {"ad": ["공격력", "%"], "ap": ["마법력", "%"], "aspd": ["공격 속도", "%"], "crit": ["치명타", "%"], "critd": ["치명 피해", "%"], "spd": ["이동 속도", "%"],
	"hp": ["체력", ""], "armor": ["방어", ""], "dodge": ["회피", "%"], "regen": ["초당 회복", ""], "cd": ["쿨타임", "%"], "ls": ["흡혈", "%"], "reflect": ["반사", "%"], "goldm": ["골드", "%"]}
# ═════════ 진행 ═════════
func _physics_process(dt: float) -> void:
	if ext:
		return
	if scene != "game" or paused or shop_open or won or P.hp <= 0 or not cards.is_empty():
		if not cards.is_empty():
			card_t += dt
		return
	if ovl_cine > 0.0:
		ovl_cine -= dt
		shake = maxf(shake, 0.35 * ovl_cine / ovl_cine_max + 0.1)
		if ovl_cine <= 0.0:
			_open_ovl_x()
		return
	if pend > 0:
		pend -= 1
		_sfx("levelup", -4.0)
		_open_cards("레벨 업!  Lv " + str(lvl - pend))
		return
	step(dt)

func step(dt: float) -> void:
	T += dt
	if T >= EVO_T and not P.get("evo", false) and SKN().get("g", "") == "leg":
		P.evo = true
		var es: Dictionary = SKN()
		banner = {"s": "진화", "sub": str(es.n), "t0": T, "c": es.a}
		FX.append({"k": "ring", "p": P.p, "t": 0.8, "r": 260.0, "c": Color(es.a)})
		FX.append({"k": "pillar", "p": P.p, "t": 1.2, "c": Color(es.a)})
		shake = maxf(shake, 0.4)
		_sfx("awaken", 0.0)
		_vib(200)
	if tut:
		_tut_tick(dt)
	if mode_min <= 0:
		var want: int = 0 if T < 1200.0 else 1 + int((T - 1200.0) / 300.0)
		if want > ovl:
			_ovl_up(want)
	save_acc += dt
	if save_acc >= 15.0:
		save_acc = 0.0
		_run_save()
	_grid_build()
	_input_move()
	_uq_calc()
	_uq_tick(dt)
	# 스나이퍼: 집중이 쌓일수록 시야가 넓어져요 (진 궁처럼)
	var zt: float = cam_base / (1.0 + 0.35 * float(P.focus)) if P.ch == "snipe" else cam_base
	if absf(cam.zoom.x - zt) > 0.001:
		var zn: float = move_toward(cam.zoom.x, zt, dt * 0.35)
		cam.zoom = Vector2(zn, zn)

	var stz: bool = float(P.get("stasis", 0.0)) > 0.0
	if stz:
		P.stasis = float(P.stasis) - dt
		mv = Vector2.ZERO
	var sp = max_speed()
	P.spd_now = sp if mv.length() > 0.1 else 0.0
	P.p += mv * sp * dt
	# 평소엔 이동 방향을 보고, 공격하는 순간에만 적 쪽으로 몸을 돌려요
	P.aim_t = float(P.get("aim_t", 0.0)) - dt
	if mv.length() > 0.1 and P.aim_t <= 0.0:
		face_goal = mv.normalized()
	face = face.slerp(face_goal, minf(1.0, dt * 16.0)).normalized() if face.dot(face_goal) > -0.99 else face_goal
	heal((ST.regen + (1.5 if syn_n("light") >= 3 else 0.0)) * dt)
	P.hurt_t = maxf(0.0, P.hurt_t - dt)
	if ST.shield > 0.0:
		P.shd_t = float(P.get("shd_t", 0.0)) - dt
		if P.shd_t <= 0.0:
			P.shd_t = 12.0
			P.shd = P.mh * ST.shield
			cdreg("shield", 12.0)
	for k in ACT_T.keys():
		ACT_T[k] = maxf(0.0, float(ACT_T[k]) - dt)
	if tslow_t > 0.0:
		tslow_t -= dt
	if float(P.get("inv", 0.0)) > 0.0:
		P.inv = float(P.inv) - dt
	_director(dt)
	for k in DMG:
		DMG[k].r *= exp(-dt / 4.0)
	cur_src = "passive"
	_passives(dt)
	cur_src = "atk"
	if not stz:
		_basic(dt)
		_weapons(dt)
	cur_src = "squad"
	_squad(dt)
	cur_src = ""
	_enemies(dt)
	_boss_tick(dt)
	_projectiles(dt)
	if syn_n("bolt") >= 5:
		bolt_t -= dt
		if bolt_t <= 0.0:
			bolt_t = 8.0
			var L = near(P.p, 600.0)
			L.shuffle()
			for i in mini(10, L.size()):
				FX.append({"k": "strike", "p": L[i].p, "t": 0.35})
				_shock(L[i])
				hurt(L[i], 40.0 * dmg_ap() * (1.0 + T / 300.0), "syn")
	if CA.has("L_nova"):
		nova_t -= dt
		if nova_t <= 0.0:
			nova_t = 15.0
			FX.append({"k": "ring", "p": P.p, "t": 0.6, "r": 700.0, "c": Color("#ffcc33")})
			for e in near(P.p, 700.0):
				hurt(e, 60.0 * maxf(dmg_ad(), dmg_ap()) * (1.0 + T / 300.0), "syn")
	_ovl_powers(dt)
	E = E.filter(func(e): return e.hp > 0)
	for f in FX:
		f.t -= dt
	FX = FX.filter(func(f): return f.t > 0.0)
	if FX.size() > 160:
		FX = FX.slice(FX.size() - 160)
	for q in TXT:
		q.t -= dt
		q.p += Vector2(0, -30) * dt
	TXT = TXT.filter(func(q): return q.t > 0.0)
	msg_t = maxf(0.0, msg_t - dt)
	cam.position = cam.position.lerp(P.p, minf(1.0, dt * 8.0))
	if mode_min > 0 and not fin_on and not tut and T >= win_t() - 60.0:
		_final_start()
	if fin_on and not won and P.hp > 0 and not E.any(func(q): return q.get("fin", false)):
		_end(true)

func _end(win: bool) -> void:
	if tut:
		return
	won = win
	res = "win" if win else ("endless" if mode_min <= 0 else ("survive" if fin_on else "lose"))
	fin_left = 0.0
	for q in E:
		if q.get("fin", false):
			fin_left = clampf(q.hp / q.mh, 0.0, 1.0)
	_vib(400 if win else 250)
	_sfx("win" if win else "lose", -2.0)
	_run_clear()
	if not win:
		P.hp = 0.0
	end_t = 0.0
	scene = "end"
	shop_open = false
	var R: Dictionary = REC.get(P.ch, {}).duplicate() if P.get("skip", false) else REC.get(P.ch, {})
	R.runs = int(R.get("runs", 0)) + 1
	R.best = maxf(float(R.get("best", 0.0)), T)
	R["best_" + str(mode_min)] = maxf(float(R.get("best_" + str(mode_min), 0.0)), T)
	R.kills = maxi(int(R.get("kills", 0)), kills)
	if win:
		R.wins = int(R.get("wins", 0)) + 1
	if res == "survive":
		R.surv = int(R.get("surv", 0)) + 1
	if not P.get("skip", false):
		REC[P.ch] = R
	_meta_end()
	_save_rec()

# 전체 초기화 (한 번만 · 버전 표시 파일이 없으면 모든 기록을 지워요)
const WIPE_FLAG = "user://kroma_wipe2.flag"
func _wipe_once() -> void:
	if OS.get_cmdline_user_args().has("--selftest") or FileAccess.file_exists(WIPE_FLAG):
		return
	for pth in [SAVE_P, RUN_P, "user://kroma_fb.dat"]:
		if FileAccess.file_exists(pth):
			DirAccess.remove_absolute(ProjectSettings.globalize_path(pth))
	var f = FileAccess.open(WIPE_FLAG, FileAccess.WRITE)
	if f != null:
		f.store_string("1")

# ═════════ 계정 (로그인 · 클라우드 저장) ═════════
var acc = null
var acc_toast = ""
var acc_toast_t = -99.0
var LE = {}
var le_used = {}

func acc_note(t: String) -> void:
	acc_toast = t
	acc_toast_t = Time.get_ticks_msec() * 0.001

func acc_done(t: String) -> void:
	acc_note(t)
	if scene == "lobby" and lpage == "login":
		lpage = "main"
		if not REC.get("tut_done", false) and not selftest:
			_tut_start()

func acc_open() -> void:
	if scene == "lobby":
		lpage = "login"

# 서버 기록으로 바꾸기
func cloud_apply(v: Dictionary) -> void:
	if int(v.get("wv", 0)) < REC_WV:
		# 초기화 전 서버 기록: 지우고 새로 시작 (설정만 유지) → 서버에도 새 기록을 올려요
		v = _rec_fresh(REC)
		run_info = {}
		if acc != null:
			acc.mark()
	REC = v
	_rec_apply()
	for k in ["own_skin", "own_theme"]:
		if not (REC.get(k) is Array):
			REC[k] = []
	if not (REC.get("skin_of") is Dictionary):
		REC.skin_of = {}
	var f = FileAccess.open(SAVE_P, FileAccess.WRITE)
	if f != null:
		f.store_var(REC)

func _le(key: String, r: Rect2, ph: String, secret: bool = false) -> LineEdit:
	if not LE.has(key):
		var cl = CanvasLayer.new()
		cl.layer = 6
		add_child(cl)
		var e = LineEdit.new()
		e.placeholder_text = ph
		e.secret = secret
		e.add_theme_font_override("font", F())
		e.add_theme_font_size_override("font_size", 18)
		var sb = StyleBoxFlat.new()
		sb.bg_color = Color("#0e161e")
		sb.border_color = Color("#5af0ff", 0.5)
		sb.set_border_width_all(2)
		sb.set_corner_radius_all(10)
		sb.content_margin_left = 14
		e.add_theme_stylebox_override("normal", sb)
		e.add_theme_stylebox_override("focus", sb)
		if key == "em":
			e.virtual_keyboard_type = LineEdit.KEYBOARD_TYPE_EMAIL_ADDRESS
		elif secret:
			e.virtual_keyboard_type = LineEdit.KEYBOARD_TYPE_PASSWORD
		if touch_ui:
			e.mouse_filter = Control.MOUSE_FILTER_IGNORE
		cl.add_child(e)
		LE[key] = e
	var le: LineEdit = LE[key]
	le.position = r.position
	le.size = r.size
	le.visible = true
	le_used[key] = true
	return le

func _le_hide() -> void:
	for k in LE:
		if not le_used.has(k) and LE[k].visible:
			LE[k].visible = false
			LE[k].release_focus()
	le_used = {}

func _lev(k: String) -> String:
	return (LE[k] as LineEdit).text.strip_edges() if LE.has(k) else ""

func _acc_press(k: String) -> void:
	if acc == null or (acc.msg.ends_with("…") and k in ["go", "vchk", "nick"]):
		return
	match k:
		"tab_login":
			acc.mode = "login"
			acc.msg = ""
		"tab_create":
			acc.mode = "create"
			acc.msg = ""
		"go":
			if acc.mode == "create":
				acc.do_create(_lev("em"), (LE.pw as LineEdit).text, (LE.pw2 as LineEdit).text if LE.has("pw2") else "")
			else:
				acc.do_login(_lev("em"), (LE.pw as LineEdit).text if LE.has("pw") else "")
		"reset":
			acc.do_reset(_lev("em"))
		"vchk":
			acc.do_vchk()
		"vsend":
			acc.do_vsend()
		"nick":
			acc.do_nick(_lev("nick"))
		"out":
			await acc.logout()
			REC = {"own_skin": [], "own_theme": []}
			_rec_apply()
			_save_rec()
			lpage = "login"
		"guest":
			REC.guest = true
			_save_rec()
			acc.mode = ""
			acc.msg = ""
			lpage = "main"
			if not REC.get("tut_done", false):
				_tut_start()
		"panel":
			acc.mode = "panel" if acc.logged_in() else "login"
			acc.msg = ""
			lpage = "login"
		"close":
			acc.mode = ""
			acc.msg = ""
			lpage = "main"
		"save":
			acc.msg = "저장 중…"
			await acc.push(true)
			acc.msg = "저장 완료" if acc.state == "ok" else "저장 실패 · 잠시 후 다시 시도"
		"preset":
			acc.do_reset(str(acc.ses.get("email", "")))

func _lobby_login(vs: Vector2, t: float) -> void:
	var typing: bool = touch_ui and LE.values().any(func(e): return e.visible and e.has_focus())
	var pr = Rect2(vs.x / 2.0 - 260, 8.0 if typing else maxf(20.0, vs.y / 2.0 - 260.0), 520, minf(vs.y - 40.0, 520))
	box(pr, Color("#0c131b", 0.96), Color("#5af0ff", 0.35), 1.5, 18.0)
	txc("KROMA", pr.get_center().x, pr.position.y + 62, 46, Color("#e6f6ff"), FT())
	var cx = pr.get_center().x
	var y = pr.position.y + 100
	var m: String = acc.mode if acc.mode != "" else ("panel" if acc.logged_in() else "login")
	var fw = Rect2(cx - 200, 0, 400, 48)
	match m:
		"login", "create":
			for i in 2:
				var tr = Rect2(cx - 200 + i * 204, y, 196, 42)
				var on: bool = (m == "login") == (i == 0)
				btns.append([tr, "acc_tab_" + ["login", "create"][i]])
				box(tr, Color("#16202c") if on else Color("#0e141c"), Color("#5af0ff") if on else Color(1, 1, 1, 0.12), 2.0 if on else 1.0, 10.0)
				txc(["로그인", "회원가입"][i], tr.get_center().x, tr.get_center().y + 7, 17, Color.WHITE if on else Color(1, 1, 1, 0.55), F())
			y += 62
			_le("em", Rect2(cx - 200, y, 400, 48), "이메일")
			y += 58
			_le("pw", Rect2(cx - 200, y, 400, 48), "비밀번호 (6자 이상)", true)
			y += 58
			if m == "create":
				_le("pw2", Rect2(cx - 200, y, 400, 48), "비밀번호 확인", true)
				y += 58
			button(Rect2(cx - 200, y + 6, 400, 54), "acc_go", "로그인" if m == "login" else "가입하고 인증 메일 받기", true, 20)
			y += 74
			if m == "login":
				btns.append([Rect2(cx - 200, y, 400, 26), "acc_reset"])
				txc("비밀번호 찾기", cx, y + 18, 14, Color("#9ae8ff"), F())
				y += 34
				txc("SOROK 계정으로도 로그인 가능", cx, y + 14, 12, Color(1, 1, 1, 0.45), FM())
				y += 28
		"verify":
			txc("인증 메일 발송", cx, y + 20, 22, Color("#ffe9a0"), FT())
			txc(str(acc.ses.get("email", "")) if acc.ses != null else "", cx, y + 50, 15, Color(1, 1, 1, 0.7), F())
			txc("메일의 링크를 누른 뒤 아래 버튼 (스팸함 확인)", cx, y + 78, 13, Color(1, 1, 1, 0.55), FM())
			y += 100
			button(Rect2(cx - 200, y, 400, 54), "acc_vchk", "인증 완료", true, 20)
			y += 64
			button(Rect2(cx - 200, y, 196, 46), "acc_vsend", "메일 다시 받기", false, 16)
			button(Rect2(cx + 4, y, 196, 46), "acc_out", "다른 계정", false, 16)
			y += 60
		"nick":
			txc("닉네임 설정", cx, y + 20, 22, Color("#ffe9a0"), FT())
			txc("2~12자 · 다른 플레이어에게 표시", cx, y + 46, 13, Color(1, 1, 1, 0.55), FM())
			y += 66
			_le("nick", Rect2(cx - 200, y, 400, 48), "닉네임")
			y += 60
			button(Rect2(cx - 200, y, 400, 54), "acc_nick", "시작하기", true, 20)
			y += 70
		"panel":
			txc(str(acc.ses.get("nick", "")), cx, y + 26, 28, Color("#ffe9a0"), FT())
			txc(str(acc.ses.get("email", "")), cx, y + 54, 14, Color(1, 1, 1, 0.6), F())
			var stt: String = {"ok": "서버에 저장됨", "sync": "저장 중…", "off": "오프라인 · 연결 시 저장", "err": "저장 실패"}.get(acc.state, "연결 중…")
			txc(stt, cx, y + 80, 14, Color("#8be28b") if acc.state == "ok" else Color("#ffb07a"), F())
			y += 104
			button(Rect2(cx - 200, y, 400, 52), "acc_save", "지금 저장", true, 18)
			y += 62
			button(Rect2(cx - 200, y, 400, 48), "acc_preset", "비밀번호 재설정 메일 받기", false, 16)
			y += 58
			button(Rect2(cx - 200, y, 400, 48), "acc_out", "로그아웃", false, 16)
			y += 58
	if acc.msg != "":
		wtxt(FM(), cx - 220, y + 14, acc.msg, 440, 14, 3, Color("#ffd0a0"))
		y += 40
	if m == "panel" or (acc.logged_in() and m != "verify"):
		button(Rect2(cx - 100, pr.end.y - 62, 200, 44), "acc_close", "닫기", false, 16)
	elif m != "nick":
		btns.append([Rect2(cx - 160, pr.end.y - 52, 320, 34), "acc_guest"])
		txc("로그인 없이 하기", cx, pr.end.y - 30, 15, Color(1, 1, 1, 0.55), F())

# 진행도 초기화 회차: 이 숫자보다 낮은 기록(폰 · 서버)은 설정만 남기고 처음부터
const REC_WV := 2
const REC_KEEP := ["dmg_nums", "vib", "shake", "gfx", "vol_m", "vol_s", "tut_done", "mode"]

func _rec_fresh(old: Dictionary) -> Dictionary:
	var n := {"wv": REC_WV}
	for k in REC_KEEP:
		if old.has(k):
			n[k] = old[k]
	if FileAccess.file_exists(RUN_P):
		DirAccess.remove_absolute(ProjectSettings.globalize_path(RUN_P))
	return n

func _load_rec() -> void:
	if FileAccess.file_exists(SAVE_P):
		var f = FileAccess.open(SAVE_P, FileAccess.READ)
		var v = f.get_var()
		if v is Dictionary:
			if int(v.get("wv", 0)) < REC_WV:
				v = _rec_fresh(v)
			REC = v
			_rec_apply()
	if int(REC.get("wv", 0)) < REC_WV:
		REC = _rec_fresh(REC)
		_rec_apply()
	for k in ["own_skin", "own_theme"]:
		if not (REC.get(k) is Array):
			REC[k] = []
	if not (REC.get("skin_of") is Dictionary):
		REC.skin_of = {}
	_lumi_for_char()

func _rec_apply() -> void:
	if true:
		if true:
			inf_gold = false
			if int(REC.get("box_tok", 0)) > 0:
				REC.cry = int(REC.get("cry", 0)) + int(REC.box_tok) * 500
				REC.box_tok = 0
			dmg_nums = bool(REC.get("dmg_nums", true))
			vib_on = bool(REC.get("vib", true))
			shake_on = bool(REC.get("shake", true))
			gfx = int(REC.get("gfx", 1 if touch_ui else 2))
			vol_m = float(REC.get("vol_m", 0.8))
			vol_s = float(REC.get("vol_s", 0.8))
			skin_id = str(REC.get("skin", ""))
			theme_id = str(REC.get("theme", ""))
			mode_min = int(REC.get("mode", 20))
			if mode_min != 0:
				mode_min = 20
			if not D.THEMES.has(theme_id):
				theme_id = ""
			if _skin_of(skin_id).is_empty():
				skin_id = ""
			if not REC.has("own_skin"):
				REC.own_skin = [skin_id] if skin_id != "" else []
				REC.own_theme = [theme_id] if theme_id != "" else []
				REC.cry = int(REC.get("cry", 0)) + 500
			# 로봇별 스킨으로 옮기기: 예전에 가진 스킨은 모든 로봇에게
			var os2: Array = []
			for e in REC.own_skin:
				if str(e).contains("@"):
					os2.append(e)
				else:
					for ch in D.CHAR_ORDER:
						os2.append(str(e) + "@" + ch)
			REC.own_skin = os2
			if not (REC.get("skin_of") is Dictionary):
				REC.skin_of = {}
				if skin_id != "":
					for ch in D.CHAR_ORDER:
						REC.skin_of[ch] = skin_id
			if REC.get("lumi") is Dictionary and _lumi_valid(REC.lumi):
				LS = REC.lumi.duplicate()
			if REC.get("char") is String and D.CHARS.has(REC.char):
				sel_char = REC.char
			skin_id = _skin_for(sel_char)
	_lumi_for_char()

# 로봇 루미: 추천을 쓰면 추천 조합 · 해제하면 그 로봇의 내 조합
func lumi_rec_on(ch: String) -> bool:
	var d = REC.get("lumi_rec", {})
	return bool(d.get(ch, true)) if d is Dictionary else true

func _lumi_for_char() -> void:
	if lumi_rec_on(sel_char):
		LS = (D.REC_LUMI[sel_char] as Dictionary).duplicate()
		return
	var c = REC.get("lumi_c", {})
	if c is Dictionary and c.get(sel_char) is Dictionary and _lumi_valid(c[sel_char]):
		LS = (c[sel_char] as Dictionary).duplicate()

func _lumi_set_rec(ch: String, on: bool) -> void:
	if not (REC.get("lumi_rec") is Dictionary):
		REC.lumi_rec = {}
	REC.lumi_rec[ch] = on

func _lumi_keep_custom() -> void:
	if not (REC.get("lumi_c") is Dictionary):
		REC.lumi_c = {}
	REC.lumi_c[sel_char] = LS.duplicate()
	_save_rec()

func _lumi_valid(L: Dictionary) -> bool:
	for k in ["main", "key", "a", "b", "sub", "s"]:
		if not L.has(k):
			return false
	return not lumi_find(L.key).is_empty() and not lumi_find(L.s).is_empty()

func _save_rec() -> void:
	if selftest:
		return
	REC.lumi = LS.duplicate()
	REC.skin = skin_id
	REC.theme = theme_id
	REC.mode = mode_min
	REC.char = sel_char
	var f = FileAccess.open(SAVE_P, FileAccess.WRITE)
	if f != null:
		f.store_var(REC)
	if acc != null:
		acc.mark()

# ═════════ 입력 ═════════
func _input_move() -> void:
	if demo:
		mv = demo_mv
		return
	if auto:
		mv = _auto_dir()
		return
	var v = Vector2.ZERO
	if Input.is_key_pressed(KEY_W) or Input.is_key_pressed(KEY_UP):
		v.y -= 1
	if Input.is_key_pressed(KEY_S) or Input.is_key_pressed(KEY_DOWN):
		v.y += 1
	if Input.is_key_pressed(KEY_A) or Input.is_key_pressed(KEY_LEFT):
		v.x -= 1
	if Input.is_key_pressed(KEY_D) or Input.is_key_pressed(KEY_RIGHT):
		v.x += 1
	if joy_on:
		var dv = joy_p - joy_o
		if dv.length() > 8.0:
			v = dv / maxf(dv.length(), 60.0)
	elif mouse_hold and v == Vector2.ZERO:
		var w = get_global_mouse_position() - P.p
		if w.length() > 12.0:
			v = w.normalized()
	mv = v.limit_length(1.0)

func _auto_dir() -> Vector2:
	var rep = Vector2.ZERO
	for e in near(P.p, 300.0):
		var dv: Vector2 = P.p - (e.p as Vector2)
		var d = maxf(dv.length() - (float(e.r) - 20.0 if e.t == "boss" else 0.0), 8.0)
		rep += dv / maxf(dv.length(), 1.0) * (1.0 / d) * (3.0 if e.t == "boss" else 1.0)
	for b in EB:
		var dv: Vector2 = P.p - (b.p as Vector2)
		var d = maxf(dv.length(), 8.0)
		if d < 120.0:
			rep += dv / d * (1.5 / d)
	var tgt = null
	var bd = 1e9
	for q in PK:
		if q.k == "orb":
			continue
		var d = (q.p as Vector2).distance_to(P.p)
		if d < bd:
			bd = d
			tgt = q
	var att = Vector2.ZERO
	if tgt != null:
		var dv: Vector2 = (tgt.p as Vector2) - P.p
		att = Vector2.ZERO if (tgt.k == "mine" and dv.length() < 30.0) else dv.normalized() * 0.03
	var drift = Vector2.from_angle(T * 0.35) * 0.012
	if (P.ch == "guard" or P.ch == "shadow") and P.hp > P.mh * (0.4 if P.ch == "guard" else 0.5):
		var ne = nearest(P.p, 320.0)
		if ne != null and (ne.p as Vector2).distance_to(P.p) > 50.0:
			return (((ne.p as Vector2) - P.p).normalized() * 0.05 + rep * 0.6).normalized()
	if P.ch == "snipe" and rep.length() < 0.008:
		return Vector2.ZERO
	if tgt != null and tgt.k == "mine" and (tgt.p as Vector2).distance_to(P.p) < 30.0 and rep.length() < 0.02:
		return Vector2.ZERO
	var v = rep * 2.2 + att + drift
	return v.normalized() if v.length() > 0.001 else Vector2.ZERO

# 자동 조종용 상점 쇼핑 (효율 좋은 것 먼저)
func auto_shop() -> void:
	var L: Array = D.ITEMS.keys().filter(func(k): return item_ok(k) and D.ITEMS[k].t in ["core", "rcore", "comp", "mat"])
	L.shuffle()
	L.sort_custom(func(a, b): return int(D.ITEMS[a].p) > int(D.ITEMS[b].p))
	for id in L:
		if gold >= item_cost(id):
			buy(id)
			return

# 글자 칸 터치는 화면 UI보다 먼저 받아요 (UI가 터치를 먹어 버려서)
func _input(ev: InputEvent) -> void:
	if ev is InputEventKey and ev.pressed and not ev.echo and scene == "game" and not cards.is_empty():
		var kc: int = ev.physical_keycode if ev.physical_keycode != 0 else ev.keycode
		var ci: int = -1
		if kc >= KEY_1 and kc <= KEY_3:
			ci = kc - KEY_1
		elif kc >= KEY_KP_1 and kc <= KEY_KP_3:
			ci = kc - KEY_KP_1
		if ci >= 0 and ci < cards.size():
			pick_card(ci)
			get_viewport().set_input_as_handled()
			return
	if touch_ui and ev is InputEventScreenTouch and ev.pressed:
		if _le_touch(ev.position):
			get_viewport().set_input_as_handled()

func _unhandled_input(ev: InputEvent) -> void:
	if ev is InputEventKey and ev.pressed and not ev.echo and (ev.keycode == KEY_F11 or (ev.keycode == KEY_ENTER and ev.alt_pressed)):
		var fm = DisplayServer.window_get_mode()
		DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_MAXIMIZED if fm == DisplayServer.WINDOW_MODE_FULLSCREEN or fm == DisplayServer.WINDOW_MODE_EXCLUSIVE_FULLSCREEN else DisplayServer.WINDOW_MODE_FULLSCREEN)
		return
	if ev is InputEventKey and ev.pressed and not ev.echo and scene == "lobby" and lpage == "intro":
		_press("intro_next")
		return
	if ev is InputEventKey and ev.pressed and not ev.echo:
		var k: int = ev.keycode
		if scene == "game" and not cards.is_empty() and k >= KEY_1 and k <= KEY_3:
			pick_card(k - KEY_1)
			return
		if scene == "game" and cards.is_empty() and not shop_open and not paused and (k == KEY_Q or k == KEY_E):
			use_act(0 if k == KEY_Q else 1)
			return
		if scene == "game" and cards.is_empty() and (k == KEY_B or k == KEY_TAB or k == KEY_Y):
			shop_open = not shop_open
			return
		if scene == "game" and (k == KEY_ESCAPE or k == KEY_P):
			if shop_open:
				shop_open = false
			else:
				paused = not paused
			return
		if scene == "lobby" and (k == KEY_ENTER or k == KEY_SPACE):
			var kp: String = {"main": "play", "char": "to_lumi", "lumi": "go", "intro": "intro_next"}.get(lpage, "")
			if kp != "":
				_press(kp)
			return
		if scene == "end" and (k == KEY_ENTER or k == KEY_SPACE):
			start(P.ch)
			return
	# 상점: 아이템 우클릭 = 바로 구매
	if ev is InputEventMouseButton and ev.button_index == MOUSE_BUTTON_RIGHT and ev.pressed and scene == "game" and shop_open:
		var rid: String = _hit_btn(ev.position)
		if rid.begins_with("ssel_"):
			var iid: String = rid.substr(5)
			shop_sel = iid
			if not INV.has(iid):
				buy(iid)
			else:
				sell(iid)
		return
	var ui_p = null
	if ev is InputEventMouseButton and ev.button_index == MOUSE_BUTTON_LEFT:
		if ev.pressed:
			ui_p = ev.position
		else:
			mouse_hold = false
			detail_hold = false
	if ev is InputEventScreenTouch:
		if not ev.pressed:
			tip_p = null
		if ev.pressed and scene == "game" and cards.is_empty() and not shop_open and tipz.any(func(r): return r.has_point(ev.position)) and _hit_btn(ev.position) == "":
			tip_p = ev.position
			tip_t0 = Time.get_ticks_msec() * 0.001
		elif ev.pressed:
			if _hit_btn(ev.position) != "":
				ui_p = ev.position
			elif scene == "game" and not joy_on and cards.is_empty() and not shop_open:
				joy_on = true
				joy_id = ev.index
				joy_o = ev.position
				joy_p = joy_o
		else:
			detail_hold = false
			if ev.index == joy_id:
				joy_on = false
				joy_id = -1
	if ev is InputEventScreenDrag and joy_on and ev.index == joy_id:
		joy_p = ev.position
	if ui_p != null:
		var id = _hit_btn(ui_p)
		if id != "":
			_press(id)
		elif scene == "game" and cards.is_empty() and not paused and not shop_open and ev is InputEventMouseButton:
			mouse_hold = true

# 폰: 터치로 글자 칸을 눌러요 (터치→마우스 흉내가 꺼져 있어서 직접 열어 줘요)
func _le_touch(p: Vector2) -> bool:
	var all: Array = LE.values()
	if shop_le != null:
		all.append(shop_le)
	var hit = null
	for e in all:
		if e.visible and Rect2(e.position, e.size).has_point(p):
			hit = e
	for e in all:
		if e != hit and e.has_focus():
			e.release_focus()
	if hit == null:
		if touch_ui:
			DisplayServer.virtual_keyboard_hide()
		return false
	hit.grab_focus()
	hit.edit()
	hit.caret_column = hit.text.length()
	return true

func _hit_btn(p: Vector2) -> String:
	for i in range(btns.size() - 1, -1, -1):
		if (btns[i][0] as Rect2).has_point(p):
			return btns[i][1]
	return ""

func _press(id: String) -> void:
	if tpw_open and not (id in ["tpw_ok", "tpw_x"]):
		return
	if id == "gift_block":
		return
	if id.begins_with("gift_ch_"):
		_gift_open(id.substr(8))
		return
	if id == "gift_ok":
		if Time.get_ticks_msec() * 0.001 - gift_t > 2.0:
			gift_res = {}
		return
	if id == "gift_wear":
		if Time.get_ticks_msec() * 0.001 - gift_t > 2.0:
			sel_char = str(gift_res.ch)
			REC.skin_of[sel_char] = str(gift_res.id)
			skin_id = str(gift_res.id)
			_save_rec()
			gift_res = {}
		return
	if not id.begins_with("card_") and id != "intro_next":
		_sfx("click", -10.0, 0.05)
	if set_open and not (id in ["inf_gold", "tpw_ok", "tpw_x", "t_mast", "t_skin", "shk", "set_x", "dmg_nums", "einfo", "einfo_x", "vib", "gfx", "vol_m", "vol_s", "tut_again"] or id.begins_with("eit_") or id.begins_with("eim_")):
		return
	if id == "set_open":
		set_open = true
	elif id == "set_x":
		set_open = false
	elif id == "vol_m" or id == "vol_s":
		var lv = [1.0, 0.8, 0.6, 0.4, 0.2, 0.0]
		var cur: float = vol_m if id == "vol_m" else vol_s
		var i = 0
		for k in lv.size():
			if absf(lv[k] - cur) < 0.05:
				i = k
		var nv: float = lv[(i + 1) % lv.size()]
		if id == "vol_m":
			vol_m = nv
		else:
			vol_s = nv
			_sfx("pick", -4.0)
		REC.vol_m = vol_m
		REC.vol_s = vol_s
		_save_rec()
	elif id == "gfx":
		gfx = (gfx + 2) % 3
		REC.gfx = gfx
		_save_rec()
	elif id == "vib":
		vib_on = not vib_on
		REC.vib = vib_on
		_save_rec()
		_vib(60)
	elif id == "dmg_nums":
		dmg_nums = not dmg_nums
		REC.dmg_nums = dmg_nums
		_save_rec()
	elif id == "inf_gold":
		if inf_gold:
			inf_gold = false
			test_mast = false
			test_skin = false
		else:
			tpw_open = true
			tpw_err = false
			if LE.has("tpw"):
				(LE["tpw"] as LineEdit).text = ""
	elif id == "tpw_ok":
		if _lev("tpw").sha256_text() == TPW_HASH:
			inf_gold = true
			tpw_open = false
			(LE["tpw"] as LineEdit).text = ""
			msg("테스트 모드 켜짐")
		else:
			tpw_err = true
	elif id == "shk":
		shake_on = not shake_on
		REC.shake = shake_on
		_save_rec()
	elif id == "tpw_x":
		tpw_open = false
	elif id == "t_mast" and inf_gold:
		test_mast = not test_mast
	elif id == "t_skin" and inf_gold:
		test_skin = not test_skin
	elif id == "upd":
		if upd_st == "fail":
			OS.shell_open(REL_PAGE)
		else:
			_do_update()
	elif id.begins_with("ch_"):
		sel_char = id.substr(3)
		_prev_fix()
		skin_id = _skin_for(sel_char)
		_lumi_for_char()
		_save_rec()
	elif id == "play":
		lpage = "char"
	elif id.begins_with("htip_"):
		var hid = id.substr(5)
		hud_tip = "" if hud_tip == hid else hid
	elif id.begins_with("act_"):
		use_act(int(id.substr(4)))
	elif id == "skip5":
		_skip5()
	elif id == "save":
		_run_save()
		save_note = Time.get_ticks_msec() * 0.001
	elif id == "cont":
		_run_load()
	elif id == "cont_x":
		if Time.get_ticks_msec() * 0.001 - contx_t < 3.0:
			contx_t = -99.0
			_run_clear()
		else:
			contx_t = Time.get_ticks_msec() * 0.001
	elif id == "to_char":
		lpage = "char"
	elif id == "to_lumi":
		_lumi_for_char()
		lpage = "lumi"
	elif id == "to_skin":
		lpage = "skin"
	elif id == "to_theme":
		lpage = "theme"
		theme_tab = TH().g
	elif id.begins_with("thtab_"):
		theme_tab = id.substr(6)
	elif id.begins_with("theme_"):
		var tid = id.substr(6)
		if tid == "base":
			tid = ""
		if owns_theme(tid):
			theme_id = tid
			theme_prev = ""
			_save_rec()
		else:
			theme_prev = tid
	elif id == "evo_prev":
		evo_prev = not evo_prev
	elif id.begins_with("skin_"):
		var sid = id.substr(5)
		if sid == "base":
			sid = ""
		if owns_skin(sid):
			_equip_skin(sid)
			skin_prev = ""
			_save_rec()
		else:
			skin_prev = sid
	elif id.begins_with("skch_"):
		if id.substr(5) != sel_char and not sbox_set:
			sbox_res = {}
			sbox_multi = []
		sel_char = id.substr(5)
		_prev_fix()
		skin_id = _skin_for(sel_char)
		_lumi_for_char()
	elif id.begins_with("mode_"):
		mode_min = int(id.substr(5))
		_save_rec()
	elif id == "lumiv":
		lumi_view = not lumi_view
	elif id == "einfo":
		einfo_open = true
	elif id == "einfo_x":
		einfo_open = false
	elif id.begins_with("eim_"):
		einfo_m = int(id.substr(4))
		einfo_t = 10
	elif id.begins_with("eit_"):
		einfo_t = int(id.substr(4))
	elif id.begins_with("acc_"):
		_acc_press(id.substr(4))
	elif id == "intro_next":
		var it = Time.get_ticks_msec() * 0.001 - intro_t0
		if it >= INTRO_LOGO + 2.0:
			if acc != null and not acc.logged_in() and not REC.get("guest", false) and not selftest:
				acc.mode = "login" if acc.ses == null or acc.ses.get("ev", false) else "verify"
				lpage = "login"
			else:
				lpage = "main"
				if not REC.get("tut_done", false) and not selftest:
					_tut_start()
	elif id == "to_main":
		lpage = "main"
	elif id.begins_with("tab_"):
		lpage = id.substr(4)
		skin_prev = ""
		theme_prev = ""
		if lpage == "theme":
			theme_tab = TH().g
		if lpage == "pass":
			bp_page = mini(bp_lv(), int(D.PASS.lv) - 1) / 10
	elif id.begins_with("rsub_"):
		rob_sub = id.substr(5)
		rob_skin = ""
		rob_live = false
	elif id == "rsk_live":
		rob_live = not rob_live
	elif id.begins_with("rsk_"):
		rob_skin = id.substr(4)
		rob_live = false
	elif id.begins_with("rob_"):
		rob_sel = id.substr(4)
	elif id.begins_with("perm_"):
		var ps: PackedStringArray = id.substr(5).split("_")
		var lv = perm_lv(ps[0], ps[1])
		if lv < 5 and spend_cry(int(D.PERM_COST[lv])):
			if not (REC.get("perm") is Dictionary):
				REC.perm = {}
			if not REC.perm.has(ps[0]):
				REC.perm[ps[0]] = {}
			REC.perm[ps[0]][ps[1]] = lv + 1
			_sfx("coin", -2.0)
			_save_rec()
	elif id.begins_with("ws_draw_"):
		var W2 = _ws()
		W2.oslot = int(id.substr(8))
		W2.offer = _ws_roll()
		W2.rolls = 0
		_save_rec()
	elif id == "ws_reroll":
		var W2 = _ws()
		var cost: int = D.WS_ROLL[mini(int(W2.rolls), D.WS_ROLL.size() - 1)]
		if spend_cry(cost):
			W2.offer = _ws_roll()
			W2.rolls = int(W2.rolls) + 1
			_save_rec()
	elif id.begins_with("ws_pick_"):
		var W2 = _ws()
		var k = int(id.substr(8))
		var si = int(W2.oslot)
		while W2.slots.size() <= si:
			W2.slots.append({})
		W2.slots[si] = {"id": W2.offer[k], "end": _now() + 86400.0}
		W2.offer = []
		W2.oslot = -1
		_sfx("awaken", -4.0)
		_save_rec()
	elif id == "bp_buy":
		var B = _bp()
		if not B.prem and spend_cry(int(D.PASS.price)):
			B.prem = true
			_sfx("awaken", -2.0)
			_save_rec()
	elif id == "bp_prev":
		bp_page -= 1
	elif id == "bp_next":
		bp_page += 1
	elif id.begins_with("bp_c_") or id == "bp_all":
		var B = _bp()
		var L: Array = []
		if id == "bp_all":
			for i in bp_lv():
				L.append([0, i])
				if B.prem:
					L.append([1, i])
		else:
			var ps2: PackedStringArray = id.substr(5).split("_")
			L.append([int(ps2[0]), int(ps2[1])])
		for q in L:
			var arr: Array = B.cf if q[0] == 0 else B.cp
			if q[1] < bp_lv() and not arr.has(q[1]) and (q[0] == 0 or B.prem):
				arr.append(q[1])
				_bp_give((D.PASS_FREE if q[0] == 0 else D.PASS_PREM)[q[1]])
		_sfx("coin", -2.0)
		_ach_apply({})
		_save_rec()
	elif id == "box_open":
		if Time.get_ticks_msec() * 0.001 - sbox_t > 1.6:
			_box_open()
	elif id == "box10_open":
		if Time.get_ticks_msec() * 0.001 - sbox_t > 1.6:
			_box_multi()
	elif id == "box_all":
		box_all = not box_all
	elif id == "tbox_open" or id == "tbox_open10":
		if Time.get_ticks_msec() * 0.001 - tbox_t > _tbox_dur():
			_tbox_open(10 if id == "tbox_open10" else 1)
	elif id == "daily_go":
		_daily_start()
	elif id == "tut_skip":
		_tut_finish()
	elif id == "tut_again":
		set_open = false
		_tut_start()
	elif id.begins_with("buyskin_"):
		var sid = id.substr(8)
		var sk = _skin_of(sid)
		if not sk.is_empty() and _skin_buyable(sid) and not owns_skin(sid) and (not sk.has("only") or sk.only == sel_char) and D.SKIN_PRICE.has(sk.g) and spend_cry(int(D.SKIN_PRICE[sk.g])):
			give_skin(sid, sel_char)
			_equip_skin(sid)
			skin_prev = ""
			_ach_apply({})
			_sfx("coin", -2.0)
			_save_rec()
	elif id.begins_with("dbuy_"):
		var it: Array = _today_shop()[int(id.substr(5))]
		if not owns_skin(it[0], it[1]) and spend_cry(int(D.SKIN_PRICE[_skin_of(it[0]).g])):
			give_skin(it[0], it[1])
			_ach_apply({})
			_sfx("coin", -2.0)
			_save_rec()
	elif id.begins_with("gbox1_"):
		if not _gbox_busy():
			_gbox_open(id.substr(6), 1)
	elif id.begins_with("gbox10_"):
		if not _gbox_busy():
			_gbox_open(id.substr(7), 10)
	elif id.begins_with("buyth_"):
		var tid = id.substr(6)
		if false:
			REC.own_theme.append(tid)
			theme_id = tid
			theme_prev = ""
			_sfx("coin", -2.0)
			_save_rec()
	elif id == "go":
		_save_rec()
		start(sel_char)
	elif id.begins_with("lm_"):
		_lumi_press(id.substr(3))
	elif id.begins_with("card_"):
		pick_card(int(id.substr(5)))
	elif id.begins_with("reroll_"):
		reroll(int(id.substr(7)))
	elif id == "detail":
		detail_hold = true
	elif id == "shop":
		shop_open = true
	elif id == "shop_x":
		shop_open = false
	elif id.begins_with("stab_"):
		shop_tab = id.substr(5)
		shop_sel = ""
	elif id.begins_with("ssel_"):
		shop_sel = id.substr(5)
	elif id.begins_with("sjmp_"):
		# 조합 · 상위 아이콘 누르면 그 아이템으로 이동 (전체 탭에서 보이게)
		shop_sel = id.substr(5)
		shop_q = ""
		if shop_le != null:
			shop_le.text = ""
		shop_tab = "all"
	elif id == "isell":
		sell(shop_sel)
	elif id == "imv_l" or id == "imv_r":
		item_move(shop_sel, -1 if id == "imv_l" else 1)
	elif id.begins_with("buy_"):
		buy(id.substr(4))
	elif id == "pause":
		paused = true
	elif id == "resume":
		paused = false
		dmg_open = false
	elif id == "dmg_open":
		dmg_open = true
		aug_sel = -1
	elif id == "dmg_x":
		dmg_open = false
	elif id.begins_with("aug_"):
		var ai = int(id.substr(4))
		aug_sel = -1 if aug_sel == ai else ai
	elif id == "giveup" and Time.get_ticks_msec() * 0.001 - giveup_t >= 3.0:
		giveup_t = Time.get_ticks_msec() * 0.001
	elif id == "quit" or id == "lobby" or id == "giveup":
		if id == "quit":
			_run_save()
		if id == "giveup":
			giveup_t = -99.0
			_run_clear()
		_daily_restore()
		_run_peek()
		scene = "lobby"
		lpage = "main"
		paused = false
		shop_open = false
		cards = []
	elif id == "retry":
		_daily_restore()
		start(P.ch)

# 루미 고르기: main_<트리> · key_<id> · a_<id> · b_<id> · sub_<트리> · s_<id>
func _lumi_press(s: String) -> void:
	var i = s.find("_")
	var k = s.substr(0, i)
	var v = s.substr(i + 1)
	if k == "rec":
		var on = not lumi_rec_on(sel_char)
		if not on and not (REC.get("lumi_c", {}) is Dictionary and REC.get("lumi_c", {}).has(sel_char)):
			_lumi_set_rec(sel_char, false)
			_lumi_keep_custom()
		else:
			_lumi_set_rec(sel_char, on)
			_lumi_for_char()
			_save_rec()
		return
	lumi_info = v
	if lumi_rec_on(sel_char):
		_lumi_set_rec(sel_char, false)
	match k:
		"main":
			if v != LS.main:
				LS.main = v
				var L: Dictionary = D.LUMI[v]
				LS.key = L.key[0][0]
				LS.a = L.r1[0][0]
				LS.b = L.r2[0][0]
				if LS.sub == v:
					LS.sub = D.LUMI_ORDER[(D.LUMI_ORDER.find(v) + 1) % 5]
					LS.s = D.LUMI[LS.sub].r1[0][0]
		"key": LS.key = v
		"a": LS.a = v
		"b": LS.b = v
		"sub":
			if v != LS.main:
				LS.sub = v
				LS.s = D.LUMI[v].r1[0][0]
		"s": LS.s = v
	_lumi_keep_custom()

func _notification(what: int) -> void:
	if what == NOTIFICATION_WM_CLOSE_REQUEST or what == NOTIFICATION_APPLICATION_PAUSED or what == NOTIFICATION_APPLICATION_FOCUS_OUT:
		if scene == "game":
			_run_save()
		if acc != null and acc.logged_in():
			acc.push(true)

# ═════════ 판 저장 · 이어하기 (적 · 탄환은 저장 안 함 · 보스 · 엘리트는 다시 나타남) ═════════
const RUN_KEYS = ["T", "ST", "W", "WS", "SL", "OH", "CA", "LU", "INV", "lvl", "xp", "kills", "gold", "pend", "cards", "card_title", "rerolls", "taken",
	"spawn_acc", "next_elite", "bosses_done", "bolt_t", "nova_t", "surge_t", "dash_t", "syn", "revives", "mine_t", "pack_t", "DMG", "uid", "magf", "face", "mode_min", "ovl", "CU", "fin_on", "hole_t", "storm_t", "tstop_t", "AW", "daily", "theme_keep", "ACT_T"]

func _run_save() -> void:
	if scene != "game" or selftest or ext or auto or won or tut or P.is_empty() or float(P.get("hp", 0.0)) <= 0.0:
		return
	var d = {"v": 1, "ch": P.ch}
	for k in RUN_KEYS:
		d[k] = get(k)
	var pc: Dictionary = P.duplicate()
	pc.on_mine = null
	d["P"] = pc
	var sq: Array = []
	for b in SQ:
		var c: Dictionary = b.duplicate()
		c.tg = null
		sq.append(c)
	d["SQ"] = sq
	d["PK"] = PK.duplicate(true)
	d["MN"] = MN.duplicate(true)
	d["TU"] = TU.duplicate(true)
	d["boss"] = E.filter(func(q): return q.t == "boss" and q.hp > 0).size()
	d["elite"] = E.filter(func(q): return q.t == "elite" and q.hp > 0).size()
	var f = FileAccess.open(RUN_P, FileAccess.WRITE)
	if f:
		f.store_var(d)
		f.close()
	run_info = {"ch": P.ch, "T": T, "lvl": lvl, "mode": mode_min}

func _run_clear() -> void:
	run_info = {}
	if FileAccess.file_exists(RUN_P):
		DirAccess.remove_absolute(ProjectSettings.globalize_path(RUN_P))

func _run_read() -> Dictionary:
	if not FileAccess.file_exists(RUN_P):
		return {}
	var f = FileAccess.open(RUN_P, FileAccess.READ)
	if f == null:
		return {}
	var d = f.get_var()
	f.close()
	if not (d is Dictionary) or int(d.get("v", 0)) != 1 or not D.CHARS.has(str(d.get("ch", ""))):
		return {}
	return d

func _run_peek() -> void:
	var d = _run_read()
	run_info = {} if d.is_empty() else {"ch": d.ch, "T": float(d.T), "lvl": int(d.lvl), "mode": int(d.mode_min)}

func _run_load() -> void:
	var d = _run_read()
	if d.is_empty():
		run_info = {}
		return
	start(str(d.ch))
	var st0: Dictionary = ST.duplicate()
	var p0: Dictionary = P.duplicate()
	for k in RUN_KEYS:
		if d.has(k):
			set(k, d[k])
	# 옛 버전 저장에 없는 새 능력치는 기본값으로 채우기 (없으면 게임이 멈춰요)
	ST = st0.merged(ST, true) if ST is Dictionary else st0
	var inv2 = {}
	for k in INV:
		if D.ITEMS.has(k):
			inv2[k] = 1
	INV = inv2
	P = p0.merged(d.P, true)
	# 이어하기: 그 판 로봇에 끼워둔 스킨으로
	sel_char = str(P.ch)
	skin_id = str(REC.skin_of.get(P.ch, ""))
	for pair in [[SQ, "SQ"], [PK, "PK"], [MN, "MN"], [TU, "TU"]]:
		pair[0].clear()
		pair[0].append_array(d.get(pair[1], []))
	for a in [E, PR, EB, FX, TXT, TR]:
		a.clear()
	cam.position = P.p
	var bd: int = bosses_done
	for i in int(d.get("boss", 0)):
		bosses_done = maxi(0, bd - 1)
		E.append(_mk_enemy("boss", _spawn_pos()))
	bosses_done = bd
	for i in int(d.get("elite", 0)):
		E.append(_mk_enemy("elite", _spawn_pos()))
	if fin_on:
		fin_on = false
		T = minf(T, win_t() - 61.0)
		E = E.filter(func(q): return q.t != "boss")
	_calc_syn()
	paused = true
	_run_save()
	msg("이어하기")

# ═════════ 과부하 · 최종 보스 ═════════
func _ovl_up(n: int) -> void:
	ovl = n
	var cn = ""
	if ovl >= 2:
		var L: Array = D.CURSES.filter(func(a): return not CU.has(a[0]))
		if not L.is_empty():
			var a: Array = L[rng.randi() % L.size()]
			CU[a[0]] = true
			cn = a[1]
			if a[0] == "C_heal":
				ST.heal *= 0.5
	for e in E:
		e.kb = ((e.p as Vector2) - P.p).normalized() * (700.0 if ovl == 1 else 400.0)
		e.agg = true
	EB.clear()
	FX.append({"k": "ring", "p": P.p, "t": 0.9, "r": 900.0, "c": Color("#ff4a5a")})
	shake = 1.0 if ovl == 1 else 0.6
	_vib(600 if ovl == 1 else 300)
	_sfx("ovl", 0.0)
	ovl_cine = 3.0 if ovl == 1 else 1.8
	ovl_cine_max = ovl_cine
	banner = {"s": "과부하" if ovl == 1 else "과부하 " + ["", "I", "II", "III", "IV", "V", "VI", "VII", "VIII", "IX", "X"][mini(ovl, 10)], "sub": ("적 강화 · 과부하 증강 등장" if ovl == 1 else "저주 · " + cn), "t0": T, "c": "#ff4a5a"}
	if ext:
		ovl_cine = 0.0
		_open_ovl_x()

func _ovl_xcard() -> Dictionary:
	var xs: Array = D.OVL_X.filter(func(a): return not CA.has(a[0]) and (a[3] == "" or a[3] == P.ch) and not cards.any(func(c): return c.get("id", "") == a[0]))
	if xs.is_empty():
		return _ovl_ocard()
	var a: Array = xs[rng.randi() % xs.size()]
	return {"ty": "X", "id": a[0], "n": a[1], "d": a[2], "r": 4}

func _ovl_ocard() -> Dictionary:
	var os: Array = D.OVL_UP.filter(func(a): return not cards.any(func(c): return c.get("id", "") == a[0]))
	var a: Array = os[rng.randi() % os.size()]
	return {"ty": "O", "id": a[0], "n": a[1], "d": a[2], "r": 4, "k": a[3]}

func _open_ovl_x() -> void:
	cards = []
	for k in 3:
		cards.append(_ovl_xcard())
	card_title = "과부하 " + str(ovl) + "단계 · 변신 증강"
	card_t = 0.0

func _apply_ovl(c: Dictionary) -> void:
	var id: String = c.id
	match id:
		"O_ad": ST.ad += 0.3
		"O_ap": ST.ap += 0.3
		"O_as": ST.aspd += 0.25
		"O_cd": ST.cdm = maxf(0.25, ST.cdm * 0.88)
		"O_hp":
			P.mh += 150.0
			P.hp = P.mh
		"O_ar":
			ST.armor += 6.0
			ST.dmg_in *= 0.95
		"O_area": ST.area += 0.2
		"O_sq":
			ST.sqatk += 0.4
			ST.sqcap = int(ST.sqcap) + 2
		"O_crit":
			ST.crit += 0.1
			ST.critd += 0.4
		"O_ls":
			ST.ls += 0.02
			ST.regen += 3.0
		"O_spd":
			ST.spd += 0.12
			ST.dodge = minf(0.6, ST.dodge + 0.04)
		"X_clock":
			ST.aspd *= 2.0
			P.mh *= 0.8
			P.hp = minf(P.hp, P.mh)
		"X_legion":
			for b in SQ:
				b.star = mini(3, int(b.star) + 1)
			ST.sqcap = int(ST.sqcap) + 6
		"X_fusion":
			ST.ap += 1.0
			ST.cdm *= 1.3
		"X_blood": ST.heal *= 0.5
		"X_titan":
			P.mh *= 1.5
			P.hp = minf(P.mh, P.hp * 1.5)
			ST.dmg_in *= 0.85
			ST.spd *= 0.85
		"X_mirror":
			ST.reflect += 0.7
			ST.dmg_in *= 0.9
		"X_g": ST.rage_need = maxi(2, int(ST.rage_need) - 2)
		"X_s": ST.rng += 0.3
		"X_m":
			for i in 3:
				PK.append({"k": "mine", "p": P.p + Vector2.from_angle(i * TAU / 3.0 + rng.randf()) * rng.randf_range(250, 450), "t": 0.0, "prog": 0.0, "jack": rng.randf() < 0.3})
		"X_d": ST.heal *= 2.0

# 변신형 증강의 주기 효과
func _ovl_powers(dt: float) -> void:
	var pw: float = maxf(dmg_ad(), dmg_ap()) * (1.0 + T / 300.0)
	if CA.has("X_hole"):
		hole_t -= dt
		if hole_t <= 0.0:
			hole_t = 8.0
			var c: Vector2 = P.p + face * 160.0
			var L = near(P.p, 520.0)
			for q in L:
				if q.t != "boss":
					q.p = (q.p as Vector2).lerp(c, 0.85)
			FX.append({"k": "ring", "p": c, "t": 0.7, "r": 260.0, "c": Color("#8a3aff")})
			FX.append({"k": "ring", "p": c, "t": 0.4, "r": 120.0, "c": Color("#f0e0ff")})
			for q in near(c, 260.0):
				hurt(q, 90.0 * pw, "syn")
	if CA.has("X_storm"):
		storm_t -= dt
		if storm_t <= 0.0:
			storm_t = 1.0
			var L = near(P.p, 480.0)
			L.shuffle()
			for i in mini(4, L.size()):
				FX.append({"k": "strike", "p": L[i].p, "t": 0.35})
				_shock(L[i])
				hurt(L[i], 35.0 * pw, "syn")
	if CA.has("X_time"):
		tstop_t -= dt
		if tstop_t <= 0.0:
			tstop_t = 20.0
			for q in E:
				q.frz = maxf(q.frz, 3.0)
			FX.append({"k": "ring", "p": P.p, "t": 0.8, "r": 1200.0, "c": Color("#bfe8ff")})
	if not NQ.is_empty():
		var L: Array = NQ.duplicate()
		NQ.clear()
		for np in L:
			FX.append({"k": "ring", "p": np, "t": 0.35, "r": 120.0, "c": Color("#ff8a3a")})
			for q in near(np, 120.0):
				hurt(q, 40.0 * pw, "syn")

func _final_start() -> void:
	fin_on = true
	shake = 1.0
	FX.append({"k": "ring", "p": P.p, "t": 1.0, "r": 1400.0, "c": Color("#ffe9a0")})
	var n = 0
	for e in E:
		if n < 60:
			FX.append({"k": "ring", "p": e.p, "t": 0.4, "r": 26.0, "c": Color("#ffffff")})
		n += 1
	E.clear()
	EB.clear()
	var e = _mk_enemy("boss", P.p + Vector2.from_angle(rng.randf() * TAU) * 430.0)
	e.fin = true
	e.r = 72.0
	# 체력: 지금 내 화력으로 약 FIN_HP초 집중하면 잡히도록 (너무 약하거나 강하지 않게 범위 제한)
	var dps = 0.0
	for k in DMG:
		dps += float(DMG[k].r) / 4.0
	e.hp = clampf(dps * FIN_HP, 15000.0, 900000.0)
	e.mh = e.hp
	e.dmg *= 0.15
	e.pct = 0.04
	e.xp = 0.0
	e.dcd = 4.0
	e.dwu = 0.0
	e.dst = 0.0
	e.dv = Vector2.ZERO
	e.smn = 7.0
	e.bz = 1.0
	E.append(e)
	_vib(500)
	_sfx("boss", 0.0)
	banner = {"s": "최종 수호자", "sub": "처치 시 승리 · 60초 후 폭주", "t0": T, "c": "#ffcc55"}

# 과부하 화면 효과 (테두리 맥박 · 불티)
func _ovl_screen(vs: Vector2) -> void:
	var tm = Time.get_ticks_msec() * 0.001
	var col = Color(1.0, 0.1, 0.15) if ovl > 0 else Color(1.0, 0.75, 0.25)
	var pu = 0.5 + 0.5 * sin(tm * (3.0 + ovl * 0.4))
	var k = (0.10 + 0.02 * mini(ovl, 6)) * (0.6 + 0.4 * pu)
	for i in 6:
		var w = 14.0 + i * 14.0
		var a = k * (1.0 - i / 6.0)
		draw_rect(Rect2(0, 0, vs.x, w), Color(col, a * 0.5))
		draw_rect(Rect2(0, vs.y - w, vs.x, w), Color(col, a * 0.5))
		draw_rect(Rect2(0, 0, w, vs.y), Color(col, a * 0.5))
		draw_rect(Rect2(vs.x - w, 0, w, vs.y), Color(col, a * 0.5))
	if ovl > 0:
		for i in 46:
			var sx = fmod(i * 137.0 + cam.position.x * -0.2, vs.x + 40.0) - 20.0
			if sx < 0.0:
				sx += vs.x
			var sy = vs.y - fmod(tm * (40.0 + (i % 7) * 12.0) + i * 211.0, vs.y + 40.0)
			draw_circle(Vector2(sx + sin(tm * 2.0 + i) * 8.0, sy), 1.5 + (i % 3), Color(1.0, 0.45 + (i % 4) * 0.1, 0.2, 0.55))

# 과부하 진입 연출 (멈춤 · 균열 · 큰 글자)
func _ovl_cine_ui(vs: Vector2) -> void:
	var q = 1.0 - ovl_cine / ovl_cine_max
	var tm = Time.get_ticks_msec() * 0.001
	draw_rect(Rect2(Vector2.ZERO, vs), Color(0.15, 0.0, 0.02, 0.35 * minf(1.0, q * 3.0)))
	# 가장자리에서 번지는 균열
	var n = 14
	for i in n:
		var a = i * TAU / n + 0.3
		var o = vs / 2.0 + Vector2(cos(a) * vs.x * 0.62, sin(a) * vs.y * 0.62)
		var pts = PackedVector2Array([o])
		var cur = o
		var dir = (vs / 2.0 - o).normalized()
		var segs = int(clampf(q * 2.2, 0.0, 1.0) * 7.0)
		for j in segs:
			cur += dir.rotated((float((i * 7 + j * 3) % 5) - 2.0) * 0.35) * 46.0
			pts.append(cur)
		if pts.size() > 1:
			draw_polyline(pts, Color(1.0, 0.15, 0.1, 0.25), 10.0)
			draw_polyline(pts, Color(1.0, 0.5, 0.4, 0.95), 2.5)
	var st: String = banner.get("s", "과 부 하")
	var sc = 1.0 + maxf(0.0, 0.35 - q) * 2.0
	var ty = vs.y * 0.42
	var fs = int((96 if ovl == 1 else 64) * sc)
	for g in 3:
		txc(st, vs.x / 2.0 + randf_range(-4, 4) * (1.0 - q), ty + randf_range(-3, 3) * (1.0 - q), fs, Color(1.0, 0.2 + g * 0.25, 0.2 + g * 0.2, 0.35 if g < 2 else 1.0), FT())
	txc(banner.get("sub", ""), vs.x / 2.0, ty + 56, 20, Color(1.0, 0.85, 0.8, clampf(q * 3.0 - 0.6, 0.0, 1.0)), F())
	if ovl > 1:
		txc("적 체력 ×" + String.num(pow(1.22, ovl), 1) + "  ·  공격력 ×" + String.num(pow(1.15, ovl), 1), vs.x / 2.0, ty + 88, 15, Color(1, 1, 1, clampf(q * 3.0 - 0.8, 0.0, 0.7)), FM())

# ═════════ 로비 탭 · 페이지 ═════════
const TABS = [["main", "플레이"], ["robots", "로봇"], ["ws", "정비소"], ["pass", "패스"], ["today", "상점"], ["chal", "도전"]]

func _tabbar(vs: Vector2) -> void:
	var h = 62.0
	draw_rect(Rect2(0, vs.y - h, vs.x, h), Color(0.03, 0.045, 0.07, 0.96))
	draw_line(Vector2(0, vs.y - h), Vector2(vs.x, vs.y - h), Color("#c9a255", 0.35), 1.5)
	var w = minf(200.0, vs.x / TABS.size())
	var x0 = vs.x / 2.0 - w * TABS.size() / 2.0
	for i in TABS.size():
		var tb: Array = TABS[i]
		var on: bool = lpage == tb[0] or (tb[0] == "today" and lpage in ["skin", "today", "theme", "box", "tbox"])
		var r = Rect2(x0 + i * w, vs.y - h, w, h)
		btns.append([r, "tab_" + tb[0]])
		if on:
			draw_rect(Rect2(r.position.x + 14, r.position.y, r.size.x - 28, 3), Color("#ffd76a"))
			draw_rect(Rect2(r.position.x + 14, r.position.y + 3, r.size.x - 28, h - 3), Color(1.0, 0.85, 0.4, 0.06))
		var ic = r.position + Vector2(r.size.x / 2.0, 22)
		_tab_icon(ic, tb[0], Color("#ffd76a") if on else Color(1, 1, 1, 0.5))
		txc(tb[1], ic.x, r.end.y - 9, 13, Color("#ffe9a0") if on else Color(1, 1, 1, 0.55), F())
		if tb[0] == "ws" and ws_active().size() < ws_cap():
			draw_circle(ic + Vector2(14, -8), 4, Color("#ff5a4a"))
		if tb[0] == "pass" and _bp_claimable() > 0:
			draw_circle(ic + Vector2(14, -8), 4, Color("#ff5a4a"))
		if tb[0] == "chal" and str(REC.get("daily_done", "")) != Time.get_date_string_from_system():
			draw_circle(ic + Vector2(14, -8), 4, Color("#ff5a4a"))

func _tab_icon(c: Vector2, id: String, col: Color) -> void:
	match id:
		"main":
			draw_colored_polygon(PackedVector2Array([c + Vector2(-7, -9), c + Vector2(9, 0), c + Vector2(-7, 9)]), col)
		"robots":
			draw_circle(c + Vector2(0, -2), 7, col)
			draw_rect(Rect2(c.x - 9, c.y + 5, 18, 5), col)
			draw_circle(c + Vector2(0, -2), 3, Color(0.03, 0.045, 0.07))
		"ws":
			draw_arc(c, 7, 0, TAU, 16, col, 3.0)
			for k in 6:
				var d = Vector2.from_angle(k * TAU / 6.0)
				draw_line(c + d * 7.0, c + d * 11.0, col, 3.0)
		"skin", "today":
			draw_colored_polygon(PackedVector2Array([c + Vector2(-9, -4), c + Vector2(9, -4), c + Vector2(7, 9), c + Vector2(-7, 9)]), col)
			draw_arc(c + Vector2(0, -4), 5, PI, TAU, 10, col, 2.0)
		"pass":
			draw_rect(Rect2(c.x - 10, c.y - 7, 20, 14), col)
			draw_rect(Rect2(c.x - 2, c.y - 7, 4, 14), Color(0.03, 0.045, 0.07))
			draw_colored_polygon(PackedVector2Array([c + Vector2(-6, -7), c + Vector2(0, -12), c + Vector2(6, -7)]), col)
		"chal":
			draw_colored_polygon(PackedVector2Array([c + Vector2(-8, -9), c + Vector2(8, -9), c + Vector2(6, 0), c + Vector2(0, 4), c + Vector2(-6, 0)]), col)
			draw_rect(Rect2(c.x - 1.5, c.y + 3, 3, 4), col)
			draw_rect(Rect2(c.x - 6, c.y + 7, 12, 3), col)

func _cry_icon(c: Vector2, r: float) -> void:
	draw_colored_polygon(PackedVector2Array([c + Vector2(0, -r), c + Vector2(r * 0.75, -r * 0.2), c + Vector2(0, r), c + Vector2(-r * 0.75, -r * 0.2)]), Color("#5af0ff"))
	draw_colored_polygon(PackedVector2Array([c + Vector2(0, -r), c + Vector2(r * 0.75, -r * 0.2), c + Vector2(0, -r * 0.2)]), Color("#d8ffff"))
	draw_colored_polygon(PackedVector2Array([c + Vector2(0, r), c + Vector2(-r * 0.75, -r * 0.2), c + Vector2(0, -r * 0.2)]), Color("#2a9aaa"))

func _cry_badge(p: Vector2) -> void:
	var r = Rect2(p, Vector2(170, 40))
	box(r, Color(0.04, 0.06, 0.09, 0.9), Color("#5af0ff", 0.4), 1.5, 20.0)
	_cry_icon(r.position + Vector2(22, 20), 11.0)
	tx(("∞" if inf_gold else str(cry())), r.position + Vector2(42, 28), 19, Color("#bff7ff"))

# 전설 스킨 장식 (로컬 좌표 · 앞이 +x · 몸 반지름 약 12)
func _evo_on() -> bool:
	if scene == "lobby":
		return evo_prev
	return not P.is_empty() and bool(P.get("evo", false))

# 진화한 전설 스킨 추가 장식
func _leg_evo(id: String, t: float, front: bool, p: Vector2, s: float, M: Transform2D) -> void:
	var U = bx * Transform2D(0.0, Vector2(s, s), 0.0, p)
	match id:
		"lg_yone":
			if not front:
				draw_circle(Vector2.ZERO, 24.0 + 2.0 * sin(t * 3.0), Color(0.6, 0.45, 1.0, 0.14))
				for k in 3:
					draw_arc(Vector2(-3, 0), 21.0 + k * 4.0, PI * 0.55, PI * 1.45, 18, Color(0.75, 0.85, 1.0, 0.5 - k * 0.14), 2.5 - k * 0.6, true)
				for k in 6:
					draw_circle(Vector2(-16.0 - k * 7.0, sin(t * 4.0 + k * 0.9) * 4.0), 8.0 - k, Color(0.55, 0.4, 1.0, 0.22 - k * 0.03))
			else:
				for sd in [-1.0, 1.0]:
					draw_colored_polygon(PackedVector2Array([Vector2(2, 7 * sd), Vector2(10, 18 * sd), Vector2(22, 22 * sd), Vector2(13, 13 * sd), Vector2(5, 5 * sd)]), Color("#ffd25a"))
					draw_colored_polygon(PackedVector2Array([Vector2(10, 18 * sd), Vector2(22, 22 * sd), Vector2(15, 16 * sd)]), Color("#fff1a8"))
				draw_circle(Vector2(5, 3.5), 4.5 + sin(t * 6.0), Color(0.42, 0.72, 1.0, 0.35))
				draw_circle(Vector2(-2, -13), 3.0 + sin(t * 9.0), Color(1.0, 0.3, 0.35, 0.6))
				draw_circle(Vector2(-2, 13), 3.0 + cos(t * 9.0), Color(0.4, 0.7, 1.0, 0.6))
		"lg_blade":
			if not front:
				draw_circle(Vector2.ZERO, 22.0, Color(0.37, 0.88, 0.9, 0.1))
				for ang in [PI - 1.2, PI + 1.2]:
					var c: Vector2 = Vector2.from_angle(ang) * (19.0 + sin(t * 2.0 + ang))
					var dv: Vector2 = Vector2.from_angle(ang)
					draw_colored_polygon(PackedVector2Array([c + dv * 9.0, c + dv.orthogonal() * 2.0, c - dv * 3.0, c - dv.orthogonal() * 2.0]), Color("#ffffff"))
					draw_circle(c + dv * 4.0, 5.0, Color(0.37, 0.88, 0.9, 0.25))
		"lg_stealth":
			if not front:
				draw_colored_polygon(PackedVector2Array([Vector2(-10, -3), Vector2(-24 - 4.0 * sin(t * 30.0), 0), Vector2(-10, 3)]), Color(1.0, 0.65, 0.25, 0.85))
				draw_colored_polygon(PackedVector2Array([Vector2(-10, -1.5), Vector2(-17, 0), Vector2(-10, 1.5)]), Color(1, 1, 0.85))
			else:
				for sd in [-1.0, 1.0]:
					draw_rect(Rect2(-6, 8.5 * sd - 1.2, 10, 2.4), Color("#e8ecf0"))
					draw_colored_polygon(PackedVector2Array([Vector2(4, 8.5 * sd - 1.2), Vector2(7, 8.5 * sd), Vector2(4, 8.5 * sd + 1.2)]), Color("#ff5a4a"))
		"lg_mine":
			if not front:
				draw_circle(Vector2(-13, 0), 9.0 + sin(t * 8.0), Color(1.0, 0.75, 0.35, 0.22))
				draw_rect(Rect2(-17, -4, 7, 8), Color("#2a2a2e"))
				draw_circle(Vector2(-13.5, 0), 2.6, Color("#ffcf7a"))
			else:
				draw_colored_polygon(PackedVector2Array([Vector2(8, -6), Vector2(20, 0), Vector2(8, 6)]), Color("#ffcc33"))
				draw_colored_polygon(PackedVector2Array([Vector2(8, -6), Vector2(20, 0), Vector2(13, 0)]), Color("#fff1a8"))
				_star5(Vector2(-3, 0), 3.4, Color("#fff4c0"))
		"lg_rain":
			draw_set_transform_matrix(U)
			if not front:
				for k in 8:
					var la: float = k * TAU / 8.0 + t * 0.3
					draw_colored_polygon(_rot_ell(Vector2.from_angle(la) * 14.0, 6.0, 3.0, la), Color("#ffb0cc" if k % 2 else "#ffd8e6", 0.9))
			else:
				var rc = [Color("#ff6a6a"), Color("#ffb04a"), Color("#ffe14a"), Color("#6ae08a"), Color("#5ab0ff"), Color("#a07aff")]
				for k in rc.size():
					draw_arc(Vector2(0, -16), 17.0 - k * 1.4, PI * 1.05, PI * 1.95, 18, Color(rc[k], 0.7), 1.4, true)
		"lg_lava":
			if not front:
				for k in 7:
					var fa2: float = k * TAU / 7.0 + t
					var b0: Vector2 = Vector2.from_angle(fa2) * 13.0
					draw_colored_polygon(PackedVector2Array([b0 + Vector2.from_angle(fa2 + 1.4) * 3.0, Vector2.from_angle(fa2) * (22.0 + 4.0 * sin(t * 12.0 + k)), b0 - Vector2.from_angle(fa2 + 1.4) * 3.0]), Color(1.0, 0.5, 0.15, 0.7))
			else:
				for k in 5:
					var sa: float = PI * 0.65 + k * PI * 0.175
					draw_colored_polygon(PackedVector2Array([Vector2.from_angle(sa) * 9.0 + Vector2.from_angle(sa + 1.5) * 2.0, Vector2.from_angle(sa) * 15.0, Vector2.from_angle(sa) * 9.0 - Vector2.from_angle(sa + 1.5) * 2.0]), Color("#ffb03a"))
		"lg_moon":
			draw_set_transform_matrix(U)
			if not front:
				draw_circle(Vector2.ZERO, 22.0, Color(0.87, 0.9, 1.0, 0.1))
				draw_arc(Vector2.ZERO, 22.0, 0, TAU, 32, Color(0.9, 0.93, 1.0, 0.5), 1.2, true)
			else:
				for k in 4:
					_star5(Vector2.from_angle(t * 0.9 + k * TAU / 4.0) * 22.0, 2.6, Color("#fffbe0"))
		"lg_bolt":
			if not front:
				draw_circle(Vector2.ZERO, 20.0 + 2.0 * sin(t * 20.0), Color(1.0, 0.9, 0.3, 0.16))
			var sd3 = int(t * 18.0)
			for k in 3:
				var a0 = float((sd3 * 11 + k * 97) % 628) / 100.0
				var q0 = Vector2.from_angle(a0) * 16.0
				var zz = PackedVector2Array([q0])
				for j in 3:
					q0 += Vector2.from_angle(a0 + (float((sd3 + j * 5 + k) % 5) - 2.0) * 0.7) * 6.0
					zz.append(q0)
				draw_polyline(zz, Color(1.0, 1.0, 0.8, 0.85), 1.2)
		"lg_gem":
			if front:
				for k in 2:
					var c: Vector2 = Vector2.from_angle(-t * 1.2 + k * PI) * 26.0
					var gc = Color.from_hsv(fmod(t * 0.3 + k * 0.5, 1.0), 0.5, 1.0)
					draw_colored_polygon(PackedVector2Array([c + Vector2(0, -5), c + Vector2(3.5, 0), c + Vector2(0, 5), c + Vector2(-3.5, 0)]), gc)
				for k in 3:
					var y0: float = -6.0 + k * 6.0
					draw_colored_polygon(PackedVector2Array([Vector2(-10, y0 - 2.5), Vector2(-16, y0), Vector2(-10, y0 + 2.5)]), Color.from_hsv(k / 3.0, 0.5, 1.0))
		"lg_petal":
			draw_set_transform_matrix(U)
			if not front:
				draw_circle(Vector2.ZERO, 24.0, Color(1.0, 0.6, 0.75, 0.12))
				for k in 10:
					var ang: float = -t * 0.8 + k * TAU / 10.0
					draw_colored_polygon(_rot_ell(Vector2.from_angle(ang) * 25.0, 4.0, 2.0, ang + PI / 2.0), Color("#ffb0cc", 0.85))

func _leg_decor(id: String, sk: Dictionary, t: float, front: bool, p: Vector2, s: float) -> void:
	var a = Color(sk.a)
	match id:
		"lg_yone":
			if not front:
				for k in 4:
					draw_circle(Vector2(-13.0 - k * 6.0, sin(t * 3.0 + k) * 2.5), 7.0 - k * 1.2, Color(0.6, 0.48, 1.0, 0.2 - k * 0.04))
				draw_colored_polygon(_ell(Vector2(-1, -12), 5.0, 7.0), Color("#3a2e58"))
				draw_colored_polygon(_ell(Vector2(-1, 12), 5.0, 7.0), Color("#3a2e58"))
				draw_colored_polygon(_ell(Vector2(-1, -12), 3.4, 5.4), Color("#8a1a2a"))
				draw_colored_polygon(_ell(Vector2(-1, 12), 3.4, 5.4), Color("#1a3a7a"))
			else:
				var hp = PackedVector2Array([Vector2(0, 0)])
				for k in 9:
					hp.append(Vector2.from_angle(-PI / 2.0 + k * PI / 8.0) * 8.5)
				draw_colored_polygon(hp, Color("#f0ece4"))
				draw_colored_polygon(PackedVector2Array([Vector2(1, -6), Vector2(6, -3), Vector2(2, -2)]), Color("#c8102e"))
				draw_circle(Vector2(5, 3.5), 1.8, Color("#6ab8ff"))
				draw_circle(Vector2(5, 3.5), 3.2, Color(0.42, 0.72, 1.0, 0.35))
				for sd in [-1.0, 1.0]:
					draw_colored_polygon(PackedVector2Array([Vector2(1, 6 * sd), Vector2(9, 13 * sd), Vector2(15, 10 * sd), Vector2(8, 9 * sd), Vector2(4, 4 * sd)]), Color("#ffd25a"))
		"lg_lava":
			if not front:
				draw_circle(Vector2.ZERO, 18.0 + sin(t * 4.0), Color(1.0, 0.4, 0.1, 0.16))
			else:
				for ln in [[Vector2(-7, -5), Vector2(-2, 0), Vector2(-5, 6)], [Vector2(3, -8), Vector2(5, -1), Vector2(9, 2)]]:
					draw_polyline(PackedVector2Array(ln), Color(1.0, 0.45, 0.12, 0.7 + 0.3 * sin(t * 6.0)), 1.6)
		"lg_blade":
			if not front:
				for k in 3:
					var ang: float = PI + (k - 1) * 0.6
					var c: Vector2 = Vector2.from_angle(ang) * (18.0 + sin(t * 2.0 + k))
					var dv: Vector2 = Vector2.from_angle(ang)
					draw_colored_polygon(PackedVector2Array([c + dv * 9.0, c + dv.orthogonal() * 2.0, c - dv * 3.0, c - dv.orthogonal() * 2.0]), Color("#dffcff"))
					draw_line(c - dv * 3.0, c - dv * 7.0, Color("#264050"), 2.0)
					draw_circle(c + dv * 4.0, 4.0, Color(0.37, 0.88, 0.9, 0.18))
		"lg_moon":
			if front:
				draw_set_transform_matrix(bx * Transform2D(0.0, Vector2(s, s), 0.0, p))
				draw_arc(Vector2(0, -22), 6.0, PI * 0.35, PI * 1.65, 16, Color("#f4f0d8"), 2.6, true)
		"lg_stealth":
			if not front:
				draw_circle(Vector2(-12, 0), 3.0 + sin(t * 30.0), Color(0.48, 0.85, 1.0, 0.6))
			else:
				draw_colored_polygon(PackedVector2Array([Vector2(17, 0), Vector2(-2, -13), Vector2(-10, -13), Vector2(-7, -5), Vector2(-11, -2), Vector2(-11, 2), Vector2(-7, 5), Vector2(-10, 13), Vector2(-2, 13)]), Color("#1c2026"))
				draw_colored_polygon(PackedVector2Array([Vector2(17, 0), Vector2(-2, -13), Vector2(-5, -11.5), Vector2(1, -3)]), Color("#3a414c"))
				draw_colored_polygon(PackedVector2Array([Vector2(17, 0), Vector2(1, 3), Vector2(-5, 11.5), Vector2(-2, 13)]), Color("#2a3038"))
				draw_colored_polygon(PackedVector2Array([Vector2(17, 0), Vector2(1, -3), Vector2(-7, -5), Vector2(-7, 5), Vector2(1, 3)]), Color("#4a525e"))
				draw_colored_polygon(PackedVector2Array([Vector2(11, 0), Vector2(5, -2), Vector2(3, 0), Vector2(5, 2)]), a)
		"lg_bolt":
			var sd2 = int(t * 14.0)
			for k in 3:
				var a0 = float((sd2 * 7 + k * 53) % 628) / 100.0
				var q0 = Vector2.from_angle(a0) * 11.0
				var zz = PackedVector2Array([q0])
				for j in 3:
					q0 += Vector2.from_angle(a0 + (float((sd2 + j * 3 + k) % 5) - 2.0) * 0.7) * 5.0
					zz.append(q0)
				draw_polyline(zz, Color(1.0, 0.95, 0.5, 0.9 if front else 0.4), 1.4)
		"lg_mine":
			if not front:
				draw_colored_polygon(PackedVector2Array([Vector2(6, -2), Vector2(44, -16), Vector2(44, 16), Vector2(6, 2)]), Color(1.0, 0.95, 0.7, 0.09))
				draw_colored_polygon(PackedVector2Array([Vector2(6, -1), Vector2(28, -7), Vector2(28, 7), Vector2(6, 1)]), Color(1.0, 0.95, 0.7, 0.09))
			else:
				for k in 4:
					draw_circle(Vector2(-7 + (k * 5) % 11, -6 + (k * 7) % 12), 1.4, Color(0.78, 0.42, 0.16, 0.5))
				draw_colored_polygon(_ell(Vector2(-2, 0), 9.5, 9.0), Color("#e0b020"))
				draw_colored_polygon(_ell(Vector2(-3, 0), 7.0, 6.5), Color("#ffd040"))
				draw_rect(Rect2(-3.5, -9, 3, 18), Color("#e0b020"))
				draw_circle(Vector2(6, 0), 2.6, Color("#fff4c0"))
		"lg_gem":
			if front:
				for k in 3:
					var c: Vector2 = Vector2.from_angle(t * 1.6 + k * TAU / 3.0) * 20.0
					var gc = Color.from_hsv(fmod(t * 0.2 + k / 3.0, 1.0), 0.6, 1.0)
					draw_colored_polygon(PackedVector2Array([c + Vector2(0, -4), c + Vector2(3, 0), c + Vector2(0, 4), c + Vector2(-3, 0)]), gc)
				draw_colored_polygon(PackedVector2Array([Vector2(-6, -4), Vector2(-2, -7), Vector2(2, -4), Vector2(-2, 0)]), Color("#ff4a8a"))
		"lg_rain":
			if front:
				draw_set_transform_matrix(bx * Transform2D(0.0, Vector2(s, s), 0.0, p))
				for k in 7:
					var ry = -14.0 + fmod(t * 34.0 + k * 5.3, 12.0)
					draw_line(Vector2(-10 + k * 3.3, ry), Vector2(-11 + k * 3.3, ry + 3.0), Color(0.7, 0.9, 1.0, 0.8), 0.9)
				for c in [[-7.0, -20.0, 5.0], [0.0, -22.0, 6.5], [7.0, -20.0, 4.8], [-3.0, -17.5, 4.5], [4.0, -17.5, 4.5]]:
					draw_circle(Vector2(c[0], c[1]), c[2], Color("#c8d8e0"))
				for c in [[-6.0, -21.0, 3.5], [0.5, -23.5, 4.5], [6.0, -21.5, 3.0]]:
					draw_circle(Vector2(c[0], c[1]), c[2], Color("#eef6fa"))
		"lg_petal":
			if front:
				for k in 5:
					var ang: float = t * 1.4 + k * TAU / 5.0
					draw_colored_polygon(_rot_ell(Vector2.from_angle(ang) * 19.0, 3.2, 1.6, ang + t * 3.0), Color("#ff8ab0" if k % 2 else "#ffd0e0"))

# 천상의 자연: 회복 샘 (폭포 바위 · 물웅덩이 · 복숭아꽃)
# 벚꽃 무녀: 힐팩 대신 활짝 핀 벚꽃 (꽃잎이 흩날림)
func _blossom_draw(c: Vector2) -> void:
	var bob: float = sin(T * 3.0 + c.x) * 3.0
	var cc: Vector2 = c + Vector2(0, bob)
	draw_circle(cc, 26.0 + 2.0 * sin(T * 4.0), Color(1.0, 0.6, 0.75, 0.18))
	for k in 5:
		var a: float = -PI / 2.0 + k * TAU / 5.0 + sin(T * 1.5) * 0.08
		var pc: Vector2 = cc + Vector2.from_angle(a) * 10.0
		draw_colored_polygon(_rot_ell(pc, 9.5, 6.5, a), Color("#ffb3cb"))
		draw_colored_polygon(_rot_ell(pc + Vector2.from_angle(a) * 1.5, 6.0, 3.8, a), Color("#ffd6e3"))
		draw_line(pc + Vector2.from_angle(a) * 6.0, pc + Vector2.from_angle(a) * 9.5, Color("#ff7aa6"), 1.6)
	draw_circle(cc, 4.5, Color("#ff6f9a"))
	for k in 6:
		draw_circle(cc + Vector2.from_angle(k * TAU / 6.0 + T) * 3.0, 1.2, Color("#ffe27a"))
	for k in 4:
		var q: float = fmod(T * 0.5 + k * 0.25, 1.0)
		var fp: Vector2 = cc + Vector2(-16.0 + k * 11.0 + sin(T * 2.0 + k) * 6.0, -18.0 + q * 40.0)
		draw_colored_polygon(_rot_ell(fp, 3.0, 1.6, T * 3.0 + k), Color(1.0, 0.7, 0.8, 0.8 * (1.0 - q)))

func _spring_draw(c: Vector2) -> void:
	draw_colored_polygon(_ell(c + Vector2(0, 16), 26, 8), Color("#4ab0c8"))
	draw_colored_polygon(_ell(c + Vector2(0, 16), 20, 5.5), Color("#7ad8ea"))
	var q = fmod(T * 0.8, 1.0)
	draw_arc(c + Vector2(0, 16), 6.0 + q * 18.0, 0, TAU, 20, Color(1, 1, 1, 0.6 * (1.0 - q)), 1.2)
	draw_colored_polygon(PackedVector2Array([c + Vector2(-20, 14), c + Vector2(-16, -14), c + Vector2(-4, -26), c + Vector2(12, -22), c + Vector2(20, -8), c + Vector2(18, 12)]), Color("#3a4a48"))
	draw_colored_polygon(PackedVector2Array([c + Vector2(-16, -14), c + Vector2(-4, -26), c + Vector2(0, -18), c + Vector2(-10, -6)]), Color("#5a6e6a"))
	for k in 3:
		draw_rect(Rect2(c.x - 3 + k * 2.0, c.y - 20, 2.0, 34), Color(0.75, 0.94, 1.0, 0.55 + 0.1 * k))
	for k in 3:
		var y = fmod(T * 40.0 + k * 11.0, 34.0)
		draw_rect(Rect2(c.x - 4 + k * 3.0, c.y - 20 + y, 1.4, 5), Color(1, 1, 1, 0.8))
	for d in [Vector2(10, -26), Vector2(16, -30), Vector2(20, -24), Vector2(13, -20)]:
		draw_circle(c + d, 3.2, Color("#ffb0cc"))
		draw_circle(c + d, 1.2, Color("#fff0f4"))
	draw_colored_polygon(PackedVector2Array([c + Vector2(-12, -2), c + Vector2(-9, -8), c + Vector2(-6, -2), c + Vector2(-9, 3)]), Color("#7affd4"))

func _mas_decor(sk: Dictionary, big: bool, t: float, front: bool) -> void:
	var a = Color(sk.a)
	if not front:
		for k in 2:
			var rr = 20.0 + k * 5.0
			draw_arc(Vector2.ZERO, rr, t * (1.5 - k * 3.0), t * (1.5 - k * 3.0) + TAU * 0.85, 40, Color(a, 0.45 - k * 0.15), 1.6, true)
		for k in 6:
			var d = Vector2.from_angle(t * 1.5 + k * TAU / 6.0) * 22.0
			draw_colored_polygon(PackedVector2Array([d + Vector2(0, -2.2), d + Vector2(1.6, 0), d + Vector2(0, 2.2), d + Vector2(-1.6, 0)]), a)
		if big:
			var fl = sin(t * 4.0) * 0.18
			for sd in [-1.0, 1.0]:
				for k in 4:
					var ang = PI + sd * (0.55 + k * 0.28 + fl)
					var tip = Vector2.from_angle(ang) * (30.0 - k * 3.0)
					draw_colored_polygon(PackedVector2Array([Vector2(-3, 3 * sd), tip, Vector2.from_angle(ang + sd * 0.22) * (22.0 - k * 2.0)]), Color(a, 0.75 - k * 0.12))
	else:
		if big:
			var cr = PackedVector2Array([Vector2(4, -6), Vector2(10, -8), Vector2(7, -3), Vector2(12, 0), Vector2(7, 3), Vector2(10, 8), Vector2(4, 6)])
			draw_colored_polygon(cr, Color("#ffd76a"))
			draw_circle(Vector2(11, 0), 1.6, Color("#ff4a6a"))

# 로봇 탭 · 스킨: 목록 → 누르면 큰 정지 화면 · 미리보기 누르면 움직임
func _rob_skins(pr: Rect2, ch: String, t: float) -> void:
	var ids: Array = ["base"] + D.LEG_SKIN.keys().filter(func(k): return D.LEG_SKIN[k].only == ch) + D.MAS_SKIN.keys().filter(func(k): return D.MAS_SKIN[k].only == ch) + D.SKIN_ORDER
	if rob_skin == "" or not (rob_skin in ids):
		rob_skin = "base"
	# 왼쪽: 큰 화면
	var vr = Rect2(pr.position.x + 16, pr.position.y + 16, pr.size.x * 0.46, pr.size.y - 32)
	var sk: Dictionary = _skin_of(rob_skin) if rob_skin != "base" else {}
	var tc: Color = Color(D.SKIN_TIER[sk.g][1]) if not sk.is_empty() else Color(D.CHARS[ch].col)
	box(vr, Color(tc.darkened(0.9), 0.9), Color(tc, 0.5), 1.5, 12.0)
	var c = vr.position + Vector2(vr.size.x / 2.0, vr.size.y * 0.42)
	if rob_live:
		_demo_show(Rect2(vr.position + Vector2(6, 6), vr.size - Vector2(12, 136)), ch, rob_skin)
	else:
		var fa: float = -PI / 2.0
		draw_circle(c, 120, Color(tc, 0.07))
		if not sk.is_empty():
			skin_decor(c, fa, 4.2, sk, rob_skin, 0.6, false)
		bot_art(c, ch, fa, 4.2, Color(D.CHARS[ch].col), 1, sk)
		if not sk.is_empty():
			skin_decor(c, fa, 4.2, sk, rob_skin, 0.6, true)
	txc(sk.n if not sk.is_empty() else "기본", c.x, vr.end.y - 118, 26, Color.WHITE, FT())
	txc((D.SKIN_TIER[sk.g][0] + " 스킨") if not sk.is_empty() else "기본 모습", c.x, vr.end.y - 94, 15, tc, F())
	var how: String = "보유 중" if owns_skin(rob_skin, ch) else (_skin_how(rob_skin) if _skin_how(rob_skin) != "" else ("숙련 " + str(D.MAS_SKIN[rob_skin].lv) + "단계에서 획득" if D.MAS_SKIN.has(rob_skin) else ("상점에서 " + str(D.SKIN_PRICE.get(sk.get("g", ""), 0)) + " 결정")))
	txc(how, c.x, vr.end.y - 70, 14, Color("#7affd4") if owns_skin(rob_skin, ch) else Color("#ffd76a"), F())
	var lb = Rect2(c.x - 150, vr.end.y - 56, 145, 42)
	btns.append([lb, "rsk_live"])
	box(lb, Color(tc, 0.85) if rob_live else Color("#16202c"), Color(tc), 2.0, 10.0)
	txc("미리보기 " + ("끄기" if rob_live else "보기"), lb.get_center().x, lb.get_center().y + 6, 15, Color("#0a0a10") if rob_live else Color.WHITE, F())
	var eb = Rect2(c.x + 5, vr.end.y - 56, 145, 42)
	if sk.get("g", "") == "leg":
		btns.append([eb, "evo_prev"])
		box(eb, Color("#3a1a08") if evo_prev else Color("#16202c"), Color("#ff7a3a"), 2.0, 10.0)
		txc("진화 전 모습" if evo_prev else "진화 모습", eb.get_center().x, eb.get_center().y + 6, 15, Color("#ffb07a"), F())
	# 오른쪽: 목록
	var gx0: float = vr.end.x + 16.0
	var gw: float = pr.end.x - 16.0 - gx0
	var cols: int = maxi(3, int(gw / 96.0))
	var tw: float = gw / cols - 8.0
	var th: float = minf(96.0, (pr.size.y - 32.0) / ceil(ids.size() / float(cols)) - 8.0)
	for i in ids.size():
		var id: String = ids[i]
		var s2: Dictionary = _skin_of(id) if id != "base" else {}
		var r = Rect2(gx0 + (i % cols) * (tw + 8.0), pr.position.y + 16 + int(i / cols) * (th + 8.0), tw, th)
		var fc: Color = Color(D.SKIN_TIER[s2.g][1]) if not s2.is_empty() else Color("#9fb0c0")
		var on: bool = id == rob_skin
		btns.append([r, "rsk_" + id])
		box(r, Color("#16202c") if on else Color("#0e141c"), fc if on else Color(fc, 0.35), 2.5 if on else 1.2, 8.0)
		var cc = r.position + Vector2(tw / 2.0, th * 0.42)
		var sc: float = minf(1.15, th / 80.0)
		if not s2.is_empty():
			skin_decor(cc, -PI / 2.0, sc, s2, id, 0.6, false)
		bot_art(cc, ch, -PI / 2.0, sc, Color(D.CHARS[ch].col), 1, s2)
		if not s2.is_empty():
			skin_decor(cc, -PI / 2.0, sc, s2, id, 0.6, true)
		txc(s2.n if not s2.is_empty() else "기본", r.get_center().x, r.end.y - 8, 11, Color.WHITE if on else Color(1, 1, 1, 0.7), F())
		if not owns_skin(id, ch):
			draw_rect(Rect2(r.position + Vector2(2, 2), r.size - Vector2(4, 22)), Color(0, 0, 0, 0.4))
			_lock_icon(r.position + Vector2(tw - 14, 14))

# 로봇 탭: 숙련도 · 영구 강화 · 각성
func _lobby_robots(vs: Vector2, t: float) -> void:
	if rob_sel == "":
		rob_sel = sel_char
	txc("로봇", vs.x / 2.0, 46, 32, Color("#ffe9a0"), FT())
	var n = D.CHAR_ORDER.size()
	for i in n:
		var id: String = D.CHAR_ORDER[i]
		var C: Dictionary = D.CHARS[id]
		var rsp: float = minf(104.0, (vs.y - 80.0 - 70.0) / float(n))
		var r = Rect2(40, 80 + i * rsp, 230, rsp - 6.0)
		var on: bool = id == rob_sel
		btns.append([r, "rob_" + id])
		box(r, Color("#16202c") if on else Color("#0e141c"), Color(C.col) if on else Color(1, 1, 1, 0.1), 2.5 if on else 1.0, 12.0)
		var ml = mast_lv(id)
		var cmp: bool = rsp < 96.0
		var ic: Vector2 = r.position + (Vector2(40, r.size.y / 2.0) if cmp else Vector2(48, 48))
		if ml >= 3:
			draw_arc(ic, (r.size.y / 2.0 - 4.0) if cmp else 38.0, 0, TAU, 40, Color("#7affd4", 0.6), 2.0, true)
		bot_art(ic, id, -PI / 2.0, minf(1.6, r.size.y / 60.0) if cmp else 1.6, Color(C.col), 1, SKN() if id == sel_char else {})
		if cmp:
			tx(C.n, r.position + Vector2(84, r.size.y / 2.0 - 2), 17, Color.WHITE)
			tx("숙련 " + str(ml) + "  · " + _fmtn(mast_pts(id)) + "점", r.position + Vector2(84, r.size.y / 2.0 + 17), 12, Color("#7affd4"))
		else:
			tx(C.n, r.position + Vector2(96, 36), 19, Color.WHITE)
			tx("숙련 " + str(ml) + ("  · " + str(D.MAST_TITLE[ml]) if str(D.MAST_TITLE[ml]) != "" else ""), r.position + Vector2(96, 60), 13, Color("#7affd4"))
			tx(_fmtn(mast_pts(id)) + "점", r.position + Vector2(96, 80), 12, Color(1, 1, 1, 0.5))
	var id2: String = rob_sel
	var C2: Dictionary = D.CHARS[id2]
	var col = Color(C2.col)
	var pr = Rect2(290, 80, vs.x - 330, minf(680.0, vs.y - 150.0))
	box(pr, Color(0.05, 0.07, 0.1, 0.92), Color(col, 0.4), 1.5, 14.0)
	# 숙련 · 스킨 탭
	for i in 2:
		var sr = Rect2(pr.end.x - 250 + i * 120, pr.position.y - 44, 112, 36)
		var on2: bool = rob_sub == ["mast", "skin"][i]
		btns.append([sr, "rsub_" + ["mast", "skin"][i]])
		box(sr, Color("#1a2430") if on2 else Color("#0e151c"), Color(col) if on2 else Color(1, 1, 1, 0.12), 2.0 if on2 else 1.0, 10.0)
		txc(["숙련 · 강화", "스킨"][i], sr.get_center().x, sr.get_center().y + 6, 15, Color.WHITE if on2 else Color(1, 1, 1, 0.55), F())
	if rob_sub == "skin":
		_rob_skins(pr, id2, t)
		return
	# 숙련도
	var ml2 = mast_lv(id2)
	var pts = mast_pts(id2)
	tx(C2.n + " 숙련도", pr.position + Vector2(24, 40), 24, Color.WHITE)
	var badge = pr.position + Vector2(pr.size.x - 70, 46)
	draw_circle(badge, 30, Color("#0b2a2a"))
	draw_arc(badge, 30, 0, TAU, 40, Color("#7affd4"), 3.0, true)
	txc(str(ml2), badge.x, badge.y + 12, 32, Color("#7affd4"), FT())
	var nx: int = _mast_nx(ml2, pts)
	var pv: int = _mast_pv(ml2, pts)
	var fr = clampf(float(pts - pv) / maxf(1.0, float(nx - pv)), 0.0, 1.0)
	var br = Rect2(pr.position.x + 24, pr.position.y + 60, pr.size.x - 140, 12)
	draw_rect(br, Color(1, 1, 1, 0.1))
	draw_rect(Rect2(br.position, Vector2(br.size.x * fr, br.size.y)), Color("#7affd4"))
	tx(_fmtn(pts) + " / " + _fmtn(nx) + "점" + ("   (" + str(D.MAST_NEED.size()) + "단계 이후 1만 점마다 결정 500)" if ml2 >= D.MAST_NEED.size() else ""), br.position + Vector2(0, 32), 13, Color(1, 1, 1, 0.65))
	# 단계 보상
	var ry = pr.position.y + 120.0
	var nlv: float = D.MAST_NEED.size() - 1.0
	for lv in range(2, D.MAST_NEED.size() + 1):
		var got = ml2 >= lv
		var cx = pr.position.x + 24 + (lv - 2) * ((pr.size.x - 48) / nlv)
		var rr = Rect2(cx, ry, (pr.size.x - 48) / nlv - 8, 86)
		box(rr, Color(0.1, 0.2, 0.18, 0.6) if got else Color(1, 1, 1, 0.03), Color("#7affd4") if got else Color(1, 1, 1, 0.1), 1.5, 8.0)
		txc("숙련 " + str(lv), rr.get_center().x, rr.position.y + 20, 14, Color("#7affd4") if got else Color(1, 1, 1, 0.5), F())
		wtxt(FM(), rr.position.x + 4, rr.position.y + 40, mast_reward(id2, lv), rr.size.x - 8, 11, 2, Color(1, 1, 1, 0.8 if got else 0.45))
	# 영구 강화
	var py = ry + 114.0
	tx("영구 강화  ·  모든 판 적용", Vector2(pr.position.x + 24, py), 16, Color("#ffd76a"))
	var pl_ids: Array = D.PERM_OF.get(id2, ["hp", "ad", "ap", "armor"])
	for i in pl_ids.size():
		var pdf: Array = D.PERM_DEF[pl_ids[i]]
		var pk: Array = [pl_ids[i], pdf[0], pdf[1], pdf[2], pdf[3]]
		var lv = perm_lv(id2, pk[0])
		var rr = Rect2(pr.position.x + 24 + (i % 2) * ((pr.size.x - 48) / 2.0), py + 14 + int(i / 2) * 62, (pr.size.x - 48) / 2.0 - 10, 54)
		box(rr, Color(1, 1, 1, 0.03), Color(1, 1, 1, 0.1), 1.0, 8.0)
		_stat_icon(rr.position + Vector2(20, 27), pk[0], Color("#ffd76a"))
		tx(pk[1] + "  " + str(lv) + "/5", rr.position + Vector2(40, 24), 15, Color.WHITE)
		var nowv: float = float(pk[3]) * lv
		tx(pk[2] + "  (지금 " + ("-" if pk[0] == "cd" else "+") + (str(int(nowv)) if absf(nowv - roundf(nowv)) < 0.01 else String.num(nowv, 1)) + str(pk[4]) + ")", rr.position + Vector2(40, 44), 12, Color(1, 1, 1, 0.55))
		if lv < 5:
			var cost: int = D.PERM_COST[lv]
			var b = Rect2(rr.end.x - 104, rr.position.y + 10, 94, 34)
			var can: bool = cry() >= cost
			btns.append([b, "perm_" + id2 + "_" + pk[0]])
			box(b, Color("#d9b04e") if can else Color(1, 1, 1, 0.06), Color(0, 0, 0, 0), 0.0, 8.0)
			_cry_icon(b.position + Vector2(18, 17), 8.0)
			txc(str(cost), b.get_center().x + 8, b.get_center().y + 6, 15, Color("#2a1a02") if can else Color(1, 1, 1, 0.4), F())
		else:
			txc("최대", rr.end.x - 50, rr.get_center().y + 6, 14, Color("#ffd76a"), F())
	# 각성
	var ay = py + 148.0
	tx("각성  ·  전용 무기랑 특화 증강으로 잠든 힘을 깨워", Vector2(pr.position.x + 24, ay), 16, col)
	for k in 3:
		var aw: Array = D.AWAKE[id2][k]
		tx(str(k + 1) + ". " + aw[0], Vector2(pr.position.x + 24, ay + 26 + k * 22), 14, Color.WHITE)
		tx(aw[1], Vector2(pr.position.x + 150, ay + 26 + k * 22), 13, Color(1, 1, 1, 0.65))
	# 전용 증강 (판에서 나오는 이 로봇만의 증강)
	var ey = ay + 106.0
	if ey + 40.0 < pr.end.y:
		tx("전용 증강  ·  이 로봇 전용", Vector2(pr.position.x + 24, ey), 16, Color("#c08cff"))
		var cal: Array = D.CHAR_AUG.get(id2, [])
		var nc: int = 2
		var nrow: int = int(ceil(cal.size() / float(nc)))
		var cw2: float = (pr.size.x - 48.0) / nc
		var rh2: float = minf(34.0, (pr.end.y - ey - 26.0) / maxf(1.0, nrow))
		for k in cal.size():
			var a2: Array = cal[k]
			var ex: float = pr.position.x + 24 + (k % nc) * cw2
			var eyy: float = ey + 20.0 + int(k / nc) * rh2
			tx(str(a2[1]), Vector2(ex, eyy + 14), 13, Color.WHITE)
			tx(str(a2[2]), Vector2(ex + 118, eyy + 14), 12, Color(1, 1, 1, 0.62), HORIZONTAL_ALIGNMENT_LEFT, cw2 - 126)

func _fmtn(v: int) -> String:
	var s = str(v)
	var o = ""
	for i in s.length():
		if i > 0 and (s.length() - i) % 3 == 0:
			o += ","
		o += s[i]
	return o

# 정비소: 24시간 효과 뽑기
func _lobby_ws(vs: Vector2, t: float) -> void:
	_nebula(vs, t, Color("#ffb04a"), Color("#5af0ff"))
	_gear(Vector2(vs.x / 2.0 - 100, 32), 18.0, t * 0.6, Color("#c9a255", 0.4))
	_gear(Vector2(vs.x / 2.0 - 74, 48), 10.0, -t * 1.08, Color("#c9a255", 0.3))
	_gear(Vector2(vs.x / 2.0 + 100, 32), 18.0, -t * 0.6, Color("#c9a255", 0.4))
	_gear(Vector2(vs.x / 2.0 + 74, 48), 10.0, t * 1.08, Color("#c9a255", 0.3))
	txc("정비소", vs.x / 2.0, 46, 32, Color("#ffe9a0"), FT())
	txc("정비 효과: 24시간 동안 모든 판 적용", vs.x / 2.0, 72, 14, Color(1, 1, 1, 0.55), FM())
	var W2 = _ws()
	var cap = ws_cap()
	var now = _now()
	for i in 3:
		var r = Rect2(vs.x / 2.0 - 450 + i * 305, 96, 290, 150)
		var locked = i >= cap
		box(r, Color(0.05, 0.07, 0.1, 0.9), Color(1, 1, 1, 0.12), 1.5, 12.0)
		for cn in [r.position + Vector2(10, 10), Vector2(r.end.x - 10, r.position.y + 10), Vector2(r.position.x + 10, r.end.y - 10), r.end - Vector2(10, 10)]:
			draw_circle(cn, 3.0, Color(1, 1, 1, 0.15))
		if locked:
			_lock_icon(Vector2(r.get_center().x - 46, r.position.y + 68))
		txc("정비 칸 " + str(i + 1), r.get_center().x, r.position.y + 24, 14, Color(1, 1, 1, 0.55), F())
		if locked:
			txc("잠김", r.get_center().x, r.position.y + 76, 22, Color(1, 1, 1, 0.35), FT())
			txc("아무 로봇이나 숙련 " + ("4" if i == 1 else "7") + "단계", r.get_center().x, r.position.y + 106, 13, Color(1, 1, 1, 0.45), F())
			continue
		var sl = W2.slots[i] if i < W2.slots.size() else null
		if sl is Dictionary and float(sl.get("end", 0.0)) > now:
			var fx = ws_fx(str(sl.id))
			var rc = Color(D.WS_RAR[int(fx[1])][1])
			_ws_icon(r.position + Vector2(44, 80), str(sl.id), rc)
			tx(fx[2], r.position + Vector2(84, 70), 18, rc)
			tx(fx[3], r.position + Vector2(84, 94), 13, Color.WHITE)
			var left = int(float(sl.end) - now)
			txc("남은 시간  %02d:%02d:%02d" % [left / 3600, (left / 60) % 60, left % 60], r.get_center().x, r.end.y - 16, 14, Color("#9ae8ff"), F())
		elif int(W2.get("oslot", -1)) != i:
			var b = Rect2(r.get_center().x - 80, r.position.y + 60, 160, 54)
			btns.append([b, "ws_draw_" + str(i)])
			box(b, Color("#d9b04e"), Color("#ffe9a0"), 2.0, 10.0)
			txc("정비 뽑기", b.get_center().x, b.get_center().y + 8, 20, Color("#2a1a02"), F())
			txc("비어 있음", r.get_center().x, r.end.y - 16, 13, Color(1, 1, 1, 0.45), F())
		else:
			txc("아래에서 하나 골라", r.get_center().x, r.position.y + 86, 15, Color("#ffd76a"), F())
	# 뽑은 카드 3장
	var offer: Array = W2.get("offer", [])
	if not offer.is_empty() and int(W2.get("oslot", -1)) >= 0:
		for k in offer.size():
			var fx = ws_fx(str(offer[k]))
			var rc = Color(D.WS_RAR[int(fx[1])][1])
			var r = Rect2(vs.x / 2.0 - 390 + k * 270, 270, 240, 230)
			btns.append([r, "ws_pick_" + str(k)])
			box(r, Color(rc.darkened(0.85), 0.95), rc, 2.5, 14.0)
			txc(D.WS_RAR[int(fx[1])][0], r.get_center().x, r.position.y + 28, 14, rc, F())
			_ws_icon(r.get_center() + Vector2(0, -16), str(offer[k]), rc, 1.8)
			txc(fx[2], r.get_center().x, r.position.y + 168, 20, Color.WHITE, FT())
			txc(fx[3], r.get_center().x, r.position.y + 196, 14, Color(1, 1, 1, 0.8), F())
		var rolls = int(W2.get("rolls", 0))
		var cost: int = D.WS_ROLL[mini(rolls, D.WS_ROLL.size() - 1)]
		var b = Rect2(vs.x / 2.0 - 120, 520, 240, 50)
		var can: bool = cry() >= cost
		btns.append([b, "ws_reroll"])
		box(b, Color("#16202c"), Color("#5af0ff") if can else Color(1, 1, 1, 0.15), 2.0, 10.0)
		if cost == 0:
			txc("다시 뽑기  (무료)", b.get_center().x, b.get_center().y + 7, 17, Color.WHITE, F())
		else:
			_cry_icon(b.position + Vector2(52, 25), 9.0)
			txc("다시 뽑기  " + str(cost), b.get_center().x + 10, b.get_center().y + 7, 17, Color.WHITE if can else Color(1, 1, 1, 0.4), F())
	else:
		# 나올 수 있는 정비 목록
		txc("나올 수 있는 정비", vs.x / 2.0, 284, 16, Color("#ffe9a0"), F())
		for g in 3:
			var rc = Color(D.WS_RAR[g][1])
			var L: Array = D.WS_FX.filter(func(f): return int(f[1]) == g)
			var r = Rect2(vs.x / 2.0 - 450 + g * 305, 298, 290, 44 + L.size() * 36)
			box(r, Color(rc.darkened(0.88), 0.9), Color(rc, 0.4), 1.5, 12.0)
			txc(D.WS_RAR[g][0] + "  " + str(int(D.WS_RAR[g][2])) + "%", r.get_center().x, r.position.y + 26, 15, rc, F())
			for j in L.size():
				var f: Array = L[j]
				var yy = r.position.y + 58 + j * 36
				_ws_icon(Vector2(r.position.x + 30, yy - 4), str(f[0]), rc, 0.55)
				tx(str(f[2]), Vector2(r.position.x + 54, yy - 7), 14, Color.WHITE)
				tx(str(f[3]), Vector2(r.position.x + 54, yy + 9), 11, Color(1, 1, 1, 0.6))
		txc("다시 뽑기: 첫 1회 무료 · 이후 결정 소모", vs.x / 2.0, 298 + 44 + 5 * 36 + 26, 13, Color(1, 1, 1, 0.45), FM())

func _ws_icon(c: Vector2, id: String, col: Color, sc: float = 1.0) -> void:
	draw_circle(c, 26 * sc, Color(col, 0.14))
	draw_arc(c, 26 * sc, 0, TAU, 32, col, 2.0, true)
	var k = {"w_as": "aspd", "w_hp": "hp", "w_spd": "spd", "w_xp": "crit", "w_gold": "crit", "w_regen": "regen", "w_ap": "ap", "w_ad": "ad", "w_cd": "cd", "w_rr": "crit", "w_bot": "hp", "w_gold1": "crit", "w_rev": "hp", "w_cry": "ap"}
	draw_set_transform_matrix(bx * Transform2D(0.0, Vector2.ONE * 2.0 * sc, 0.0, c))
	_stat_icon(Vector2.ZERO, str(k.get(id, "ad")), col)
	draw_set_transform_matrix(bx)

# 소로 상자
func _box_art(bc: Vector2, sc: float, lid: Color, body: Color, band: Color) -> void:
	draw_colored_polygon(PackedVector2Array([bc + Vector2(-80, -20) * sc, bc + Vector2(80, -20) * sc, bc + Vector2(70, 70) * sc, bc + Vector2(-70, 70) * sc]), body)
	draw_colored_polygon(PackedVector2Array([bc + Vector2(-90, -50) * sc, bc + Vector2(90, -50) * sc, bc + Vector2(80, -20) * sc, bc + Vector2(-80, -20) * sc]), lid)
	draw_rect(Rect2(bc.x - 14 * sc, bc.y - 50 * sc, 28 * sc, 120 * sc), band)

func _open_card(c: Vector2, R: Dictionary, t: float, chs: Array) -> void:
	var rc = Color(R.c)
	var r = Rect2(c.x - 240, c.y - 130, 480, 260)
	box(r, Color(rc.darkened(0.85), 0.95), rc, 3.0, 16.0)
	txc(R.tier, c.x, r.position.y + 34, 16, rc, F())
	if R.k == "skin":
		var sk = _skin_of(R.id)
		var n = chs.size()
		for i in n:
			var ch: String = chs[i] if D.CHARS.has(chs[i]) else sel_char
			var p = c + Vector2((i - (n - 1) / 2.0) * 86.0, -10)
			var sc = 3.0 if n == 1 else 1.7
			skin_decor(p, -PI / 2.0, sc, sk, R.id, t, false)
			bot_art(p, ch, -PI / 2.0, sc, Color(D.CHARS[ch].col), 1, sk)
			skin_decor(p, -PI / 2.0, sc, sk, R.id, t, true)
	else:
		_theme_scene(Rect2(c.x - 130, c.y - 96, 260, 140), _th_of(R.id), t, 0.6, 2)
	txc(R.n, c.x, r.end.y - 50, 24, Color.WHITE, FT())
	txc(R.sub, c.x, r.end.y - 22, 14, Color(1, 1, 1, 0.75), F())

# 스킨 상자: 고른 로봇 하나 · 또는 세트(모든 로봇)
# ═════════ 이벤트 (매년 돌아옴) ═════════
func _ev_active(eid: String) -> bool:
	if inf_gold:
		return true   # 테스트 모드: 이벤트 미리 보기
	var E: Dictionary = D.EVENTS[eid]
	var d = Time.get_date_dict_from_system()
	var v: int = int(d.month) * 100 + int(d.day)
	var a: int = int(E.from[0]) * 100 + int(E.from[1])
	var b: int = int(E.to[0]) * 100 + int(E.to[1])
	return (v >= a and v <= b) if a <= b else (v >= a or v <= b)

# 이번 이벤트 회차 (해를 넘기는 이벤트는 시작한 해)
func _ev_key(eid: String) -> String:
	var E: Dictionary = D.EVENTS[eid]
	var d = Time.get_date_dict_from_system()
	var y: int = int(d.year)
	if int(d.month) * 100 + int(d.day) < int(E.from[0]) * 100 + int(E.from[1]) and int(E.from[0]) > int(E.to[0]):
		y -= 1
	return eid + str(y)

func _ev_state(eid: String) -> Dictionary:
	if not (REC.get("ev") is Dictionary):
		REC.ev = {}
	var k: String = _ev_key(eid)
	if not (REC.ev.get(k) is Dictionary):
		REC.ev[k] = {"win": 0, "awk3": 0, "done": false}
	return REC.ev[k]

func _ev_progress(win: bool, awk3: bool) -> String:
	var out := ""
	for eid in D.EVENTS:
		if not _ev_active(eid):
			continue
		var st: Dictionary = _ev_state(eid)
		if bool(st.done):
			continue
		if win:
			st.win = int(st.win) + 1
		if awk3:
			st.awk3 = int(st.awk3) + 1
		var all_ok := true
		for g in D.EVENTS[eid].goals:
			if int(st.get(g[0], 0)) < int(g[1]):
				all_ok = false
		if all_ok:
			st.done = true
			for ch in D.CHAR_ORDER:
				give_skin(str(D.EVENTS[eid].skin), ch)
			out = D.EVENTS[eid].n + " 완료! 「" + _skin_of(str(D.EVENTS[eid].skin)).n + "」 획득"
		elif win or awk3:
			out = D.EVENTS[eid].n + " · " + ", ".join(D.EVENTS[eid].goals.map(func(g): return str(g[2]) + " " + str(mini(int(st.get(g[0], 0)), int(g[1]))) + "/" + str(g[1])))
	return out

# 도전 탭 · 이벤트 칸 (기간일 때만) · 그린 높이를 돌려줌
func _ev_panel(r: Rect2) -> float:
	for eid in D.EVENTS:
		if not _ev_active(eid):
			continue
		var E: Dictionary = D.EVENTS[eid]
		var st: Dictionary = _ev_state(eid)
		var sk: Dictionary = _skin_of(str(E.skin))
		var rr = Rect2(r.position, Vector2(r.size.x, 40))
		box(rr, Color(0.06, 0.16, 0.14, 0.85), Color("#5ae0c0", 0.6), 1.5, 8.0)
		tx(E.n + "  (" + str(E.from[0]) + "/" + str(E.from[1]) + " ~ " + str(E.to[0]) + "/" + str(E.to[1]) + ")", rr.position + Vector2(14, 26), 15, Color("#9affe0"))
		var x: float = rr.position.x + 330
		for g in E.goals:
			var cur: int = mini(int(st.get(g[0], 0)), int(g[1]))
			tx(str(g[2]) + " " + str(cur) + "/" + str(g[1]), Vector2(x, rr.position.y + 26), 14, Color("#8be28b") if cur >= int(g[1]) else Color.WHITE)
			x += 210
		tx(("획득 완료 · " if bool(st.done) else "보상 · ") + sk.n + " (모든 로봇)", Vector2(rr.end.x - 250, rr.position.y + 26), 13, Color("#ffd76a"))
		return 48.0
	return 0.0

# ═════════ 스킨 구매 규칙 ═════════
# 걸작: 상점 · 크로: 오늘의 상점 / 크로 상자 · 한정: 매년 그 기간만 · 전설 · 숙련: 숙련 단계
func _lim_open(id: String) -> bool:
	if not D.LIM_SEASON.has(id):
		return false
	var z: Array = D.LIM_SEASON[id]
	var d = Time.get_date_dict_from_system()
	var v: int = int(d.month) * 100 + int(d.day)
	var a: int = int(z[0]) * 100 + int(z[1])
	var b: int = int(z[2]) * 100 + int(z[3])
	return (v >= a and v <= b) if a <= b else (v >= a or v <= b)

func _skin_buyable(id: String) -> bool:
	var sk: Dictionary = _skin_of(id)
	if sk.is_empty() or sk.has("mlv") or D.MAS_SKIN.has(id):
		return false
	return str(sk.g) == "lim" and _lim_open(id)

func _skin_how(id: String) -> String:
	var sk: Dictionary = _skin_of(id)
	match str(sk.get("g", "")):
		"kro": return "오늘의 상점 · 크로 뽑기에서 획득"
		"star": return "오늘의 상점 · 걸작 뽑기에서 획득"
		"lim":
			# 판매 중일 때만 알려 줘요 (기간은 바뀔 수 있어서 날짜는 안 적어요)
			if _lim_open(id):
				return str(D.LIM_SEASON.get(id, [0, 0, 0, 0, ""])[4]) + " 한정 · 지금 판매 중"
			return "한정 스킨"
		"leg": return D.CHARS[sk.only].n + " 숙련 " + str(sk.get("mlv", 8)) + "단계에서 획득"
		"ev": return "크리스마스 이벤트 보상 · 도전 탭" if _ev_active("xmas") else "이벤트 스킨"
	return ""

func _skin_short(id: String) -> String:
	var sk: Dictionary = _skin_of(id)
	match str(sk.get("g", "")):
		"kro", "star": return "뽑기 · 상점"
		"lim": return "판매 중" if _lim_open(id) else "한정"
		"leg": return "숙련 " + str(sk.get("mlv", 8))
		"ev": return "이벤트"
	return ""

# ═════════ 오늘의 상점 (매일 자정 · 크로 4개 · 할인 없음) ═════════
func _today_shop() -> Array:
	var date: String = Time.get_date_string_from_system()
	var ts = REC.get("today", {})
	if ts is Dictionary and str(ts.get("date", "")) == date and int(ts.get("v", 1)) == 2 and (ts.get("items", []) as Array).size() == 4:
		return ts.items
	var r = RandomNumberGenerator.new()
	r.seed = hash(date + str(REC.get("uid", "")))
	var items: Array = []
	for tier in ["star", "star", "kro", "kro"]:
		var pool: Array = []
		for k in D.SKIN_ORDER:
			if D.SKINS[k].g == tier and not items.any(func(q): return q[0] == k):
				for ch in D.CHAR_ORDER:
					if not owns_skin(k, ch):
						pool.append([k, ch])
		if pool.is_empty():
			for k in D.SKIN_ORDER:
				if D.SKINS[k].g == tier:
					pool.append([k, D.CHAR_ORDER[r.randi() % D.CHAR_ORDER.size()]])
		items.append(pool[r.randi() % pool.size()])
	REC.today = {"date": date, "items": items, "v": 2}
	return items

func _lobby_today(vs: Vector2, t: float) -> void:
	_store_tabs(vs)
	txc("오늘의 상점", vs.x / 2.0, 104, 28, Color("#ffe9a0"), FT())
	txc("걸작 2 · 크로 2 · 할인 없음", vs.x / 2.0, 584, 13, Color(1, 1, 1, 0.45), F())
	var now = Time.get_time_dict_from_system()
	var left: int = 24 * 3600 - (int(now.hour) * 3600 + int(now.minute) * 60 + int(now.second))
	txc("다음 교체까지 " + str(left / 3600) + "시간 " + str((left % 3600) / 60) + "분", vs.x / 2.0, 132, 14, Color(1, 1, 1, 0.55), F())
	var items: Array = _today_shop()
	var cw: float = minf(260.0, (vs.x - 80.0) / 4.0 - 16.0)
	var x0: float = vs.x / 2.0 - (cw + 16.0) * 2.0 + 8.0
	for i in 4:
		var it: Array = items[i]
		var sk: Dictionary = _skin_of(it[0])
		var r = Rect2(x0 + i * (cw + 16.0), 160, cw, 400)
		var tc = Color(D.SKIN_TIER[sk.g][1])
		box(r, Color(tc.darkened(0.88), 0.9), Color(tc, 0.7), 2.0, 14.0)
		var c = r.position + Vector2(cw / 2.0, 150)
		draw_circle(c, 80, Color(tc, 0.08))
		var fa = -PI / 2.0 + sin(t * 1.2 + i) * 0.25
		skin_decor(c, fa, 3.0, sk, it[0], t, false)
		bot_art(c, it[1], fa, 3.0, Color(D.CHARS[it[1]].col), 1, sk)
		skin_decor(c, fa, 3.0, sk, it[0], t, true)
		txc(sk.n, c.x, r.position.y + 290, 22, Color.WHITE, FT())
		txc(D.CHARS[it[1]].n + " · " + D.SKIN_TIER[sk.g][0], c.x, r.position.y + 316, 14, tc, F())
		var b = Rect2(r.position.x + 20, r.end.y - 66, cw - 40, 48)
		if owns_skin(it[0], it[1]):
			box(b, Color(1, 1, 1, 0.05), Color(0, 0, 0, 0), 0.0, 10.0)
			txc("보유 중", b.get_center().x, b.get_center().y + 6, 16, Color(1, 1, 1, 0.5), F())
		else:
			var price: int = int(D.SKIN_PRICE[sk.g])
			var can: bool = cry() >= price
			btns.append([b, "dbuy_" + str(i)])
			box(b, Color("#d9b04e") if can else Color(1, 1, 1, 0.06), Color("#ffe9a0") if can else Color(0, 0, 0, 0), 2.0, 10.0)
			_price_tag(b.get_center(), str(price), Color("#2a1a02") if can else Color(1, 1, 1, 0.4), 18)

# 결정 아이콘 + 글자를 한 덩어리로 가운데 정렬
func _price_tag(c: Vector2, txt: String, col: Color, sz: int = 17) -> void:
	var w: float = F().get_string_size(txt, HORIZONTAL_ALIGNMENT_LEFT, -1, sz).x
	var x0: float = c.x - (w + 20.0) / 2.0
	_cry_icon(Vector2(x0 + 7, c.y), 7.0)
	tx(txt, Vector2(x0 + 20, c.y + sz * 0.36), sz, col)

# ═════════ 스킨 뽑기 (걸작 · 크로) ═════════
var gbox_msg = []   # [상자, 문구, 시각]
# 뽑기 연출: {"tier", "t0", "list": [[당첨?, 결정], ...], "snd": 소리 낸 칸 수}
var gbox_anim = {}

func _gbox_now() -> float:
	return Time.get_ticks_msec() * 0.001

func _gbox_dur() -> float:
	if gbox_anim.is_empty():
		return 0.0
	var n: int = (gbox_anim.list as Array).size()
	var won: bool = not (gbox_anim.get("wins", []) as Array).is_empty()
	if n == 1:
		return 1.9 if won else 1.7
	var st: Array = gbox_anim.st
	return float(st[n - 1]) + 0.18 + (0.5 if won else 0.4)

# 당첨 카드: 금빛 후광 + 회전 빛줄기 + 꽃가루 (여러 개면 차례로)
func _gbox_win_draw(r: Rect2, tc: Color, ct: float, wl: Array, t: float) -> void:
	var per: float = 2.6
	var idx: int = mini(int(ct / per), wl.size() - 1)
	var lt: float = ct - idx * per
	var c = Vector2(r.get_center().x, _gbox_stage_y(r) + 10.0)
	var gold := Color("#ffd23a")
	var q: float = clampf(lt / 0.35, 0.0, 1.0)
	var e: float = 1.0 - pow(1.0 - q, 3.0)
	if int(gbox_anim.get("wsnd", -1)) != idx:
		gbox_anim.wsnd = idx
		if idx > 0:
			_sfx("awaken", -4.0)
	# 번쩍
	draw_circle(c, 40.0 + 320.0 * e, Color(1, 0.95, 0.7, 0.35 * (1.0 - q)))
	# 회전 빛줄기
	for k in 14:
		var a: float = k * TAU / 14.0 + t * 0.35
		var p1: Vector2 = c + Vector2.from_angle(a - 0.07) * 260.0 * e
		var p2: Vector2 = c + Vector2.from_angle(a + 0.07) * 260.0 * e
		draw_colored_polygon(PackedVector2Array([c, p1, p2]), Color(gold, 0.10))
	draw_circle(c, 150.0 * e, Color(gold, 0.08))
	draw_circle(c, 110.0 * e, Color(gold, 0.08))
	# 꽃가루
	for k in 26:
		var h: float = fmod(k * 0.6180339 * 7.0, 1.0)
		var a3: float = -PI / 2.0 + (h - 0.5) * 2.6
		var sp: float = 180.0 + 160.0 * fmod(k * 0.37, 1.0)
		var tt: float = minf(lt, 2.4)
		var pp: Vector2 = c + Vector2.from_angle(a3) * sp * tt * 0.9 + Vector2(sin(tt * 4.0 + k) * 10.0, 260.0 * tt * tt * 0.5)
		if pp.y > r.end.y - 160.0 or pp.y < r.position.y + 10.0 or pp.x < r.position.x + 8.0 or pp.x > r.end.x - 8.0:
			continue
		var cc: Color = [Color("#ffd23a"), Color("#ff7ab8"), Color("#7ad8ff"), Color("#b6ff7a"), Color.WHITE][k % 5]
		var rot: float = tt * 6.0 + k
		var d := Vector2.from_angle(rot) * 5.0
		var d2 := Vector2.from_angle(rot + PI / 2.0) * 2.5
		draw_colored_polygon(PackedVector2Array([pp - d - d2, pp + d - d2, pp + d + d2, pp - d + d2]), Color(cc, 0.9 * clampf((2.6 - lt) / 0.5, 0.0, 1.0)))
	_open_card(c + Vector2(0, 40.0 * (1.0 - e)), wl[idx], t, [str((wl[idx] as Dictionary).get("ch", ""))])
	if wl.size() > 1:
		txc(str(idx + 1) + " / " + str(wl.size()), c.x, c.y + 150, 14, Color(1, 1, 1, 0.7), F())

# 10회 칸이 뒤집히는 시각 (당첨 칸은 앞에서 뜸을 들이고, 뒤에서 잠깐 쉼)
func _gbox_times(lst: Array) -> Array:
	var out: Array = []
	var tt: float = 0.95
	for i in lst.size():
		if bool(lst[i][0]):
			tt += 0.75
		out.append(tt)
		tt += 0.16 + (0.45 if bool(lst[i][0]) else 0.0)
	return out

# 연출이 끝난 뒤 결과를 보여 주는 시간
func _gbox_tail() -> float:
	if gbox_anim.is_empty():
		return 0.0
	var k: int = (gbox_anim.get("wins", []) as Array).size()
	return 1.6 if k == 0 else 2.6 * k + 1.4

func _gbox_busy() -> bool:
	return not gbox_anim.is_empty() and _gbox_now() - float(gbox_anim.t0) < _gbox_dur()

func _gbox_state(tier: String) -> Dictionary:
	if not (REC.get("gbox") is Dictionary):
		REC.gbox = {}
	var g = REC.gbox.get(tier, {})
	if not (g is Dictionary) or g.is_empty():
		g = {"id": "", "ch": "", "p": randi_range(1, D.GBOX_PMAX), "left": 10, "n": 0}
	if int(g.get("p", 1)) > D.GBOX_PMAX:
		g.p = randi_range(1, D.GBOX_PMAX)
		g.left = 10
	if str(g.id) == "" or owns_skin(str(g.id), str(g.ch)):
		var pool: Array = []
		for k in D.SKIN_ORDER:
			if D.SKINS[k].g == tier:
				for ch in D.CHAR_ORDER:
					if not owns_skin(k, ch):
						pool.append([k, ch])
		if pool.is_empty():
			g.id = ""
			g.ch = ""
		else:
			var pk: Array = pool[randi() % pool.size()]
			g.id = pk[0]
			g.ch = pk[1]
	REC.gbox[tier] = g
	return g

func _gbox_hist(tier: String, v: int) -> void:
	if not (REC.get("gbox_hist") is Dictionary):
		REC.gbox_hist = {}
	var h: Array = REC.gbox_hist.get(tier, [])
	h.append(v)
	while h.size() > 10:
		h.pop_front()
	REC.gbox_hist[tier] = h

func _gbox_open(tier: String, times: int) -> void:
	var cfg: Dictionary = D.GBOX[tier]
	var got_cry := 0
	var won := false
	var n_open := 0
	var lst: Array = []
	var wins: Array = []
	var prev: Dictionary = (_gbox_state(tier) as Dictionary).duplicate()
	for i in times:
		var g: Dictionary = _gbox_state(tier)
		if str(g.id) == "" or not spend_cry(int(cfg.p)):
			break
		n_open += 1
		g.n = int(g.n) + 1
		g.left = int(g.left) - 1
		var win: bool = randf() * 100.0 < float(g.p) or int(g.n) >= D.GBOX_PITY
		if win:
			give_skin(str(g.id), str(g.ch))
			var sk: Dictionary = _skin_of(str(g.id))
			sbox_res = {"ch": str(g.ch), "k": "skin", "id": str(g.id), "n": sk.n, "tier": D.CHARS[str(g.ch)].n + " · " + D.SKIN_TIER[tier][0] + " 스킨", "c": D.SKIN_TIER[tier][1], "sub": "보관함에서 장착", "dup": false}
			wins.append(sbox_res)
			sbox_t = Time.get_ticks_msec() * 0.001
			sbox_set = false
			g.n = 0
			g.id = ""
			g.p = randi_range(1, D.GBOX_PMAX)
			g.left = 10
			won = true
			lst.append([true, 0])
			_gbox_hist(tier, -1)
		else:
			var c: int = randi_range(int(cfg.lo), int(cfg.hi))
			add_cry(c)
			got_cry += c
			lst.append([false, c])
			_gbox_hist(tier, c)
		if int(g.left) <= 0:
			g.p = randi_range(1, D.GBOX_PMAX)
			g.left = 10
		REC.gbox[tier] = g
	if n_open == 0:
		return
	_gbox_state(tier)
	sbox_res = wins[0] if won else {}
	gbox_anim = {"tier": tier, "t0": _gbox_now(), "list": lst, "snd": 0, "pop": false, "end": false, "prev": prev, "wins": wins, "st": _gbox_times(lst)}
	var msg: String
	if not won:
		msg = ("미당첨 · " if n_open == 1 else str(n_open) + "회 미당첨 · ") + "결정 " + str(got_cry) + " 환급"
	elif n_open == 1:
		msg = "당첨!"
	else:
		msg = str(n_open) + "회 중 " + str(wins.size()) + "개 당첨!" + (" · 결정 " + str(got_cry) + " 환급" if got_cry > 0 else "")
	gbox_msg = [tier, msg, _gbox_now() + _gbox_dur()]
	_sfx("lg_tick", -10.0)
	var st = REC.get("st", {})
	if not (st is Dictionary):
		st = {}
	st.boxes = int(st.get("boxes", 0)) + n_open
	REC.st = st
	_ach_apply({})
	_save_rec()

func _lobby_box(vs: Vector2, t: float) -> void:
	_store_tabs(vs)
	var bt = Time.get_ticks_msec() * 0.001 - sbox_t
	var tiers = ["star", "kro"]
	for i in 2:
		var tier: String = tiers[i]
		var cfg: Dictionary = D.GBOX[tier]
		var g: Dictionary = _gbox_state(tier)
		var tc = Color(cfg.c)
		var r = Rect2(vs.x / 2.0 - 560 + i * 570, 76, 550, vs.y - 160)
		box(r, Color(tc.darkened(0.88), 0.9), Color(tc, 0.6), 2.0, 16.0)
		var bc = r.position + Vector2(92, 92)
		var BS := 0.55
		var an: bool = not gbox_anim.is_empty() and gbox_anim.tier == tier
		var at: float = _gbox_now() - float(gbox_anim.t0) if an else 99.0
		if an and at < _gbox_dur():
			g = gbox_anim.prev   # 연출 끝날 때까지는 연 상자의 구성 그대로 (다음 스킨 미리 안 보이게)
		for k in 3:
			draw_circle(bc, 50.0 - k * 10.0, Color(tc, 0.04 + 0.02 * sin(t * 2.0 + k) + (0.12 * clampf(at / 0.7, 0.0, 1.0) if at < 0.9 else 0.0)))
		if at < 0.7:
			# 흔들림 (점점 세게)
			var amp: float = 2.0 + 9.0 * (at / 0.7)
			var shk = Vector2(sin(at * 70.0), cos(at * 53.0)) * amp
			_box_art(bc + shk, BS + 0.04 * at, tc.darkened(0.45), tc.darkened(0.65), tc.lightened(0.3 + 0.4 * at))
		elif at < 1.6:
			# 뚜껑이 튀어 오르고 빛이 터짐
			if not bool(gbox_anim.pop):
				gbox_anim.pop = true
				_sfx("lg_whoosh", -8.0)
			var q: float = clampf((at - 0.7) / 0.9, 0.0, 1.0)
			var big_win: bool = (gbox_anim.list as Array).size() == 1 and bool(gbox_anim.list[0][0])
			var fc: Color = Color("#ffe9a0") if big_win else tc.lightened(0.5)
			for k in 12:
				var a: float = k * TAU / 12.0 + at
				draw_line(bc, bc + Vector2.from_angle(a) * (60.0 + 220.0 * q), Color(fc, 0.35 * (1.0 - q)), 6.0 if big_win else 3.0)
			draw_circle(bc, 30.0 + 90.0 * q, Color(fc, 0.5 * (1.0 - q)))
			draw_colored_polygon(PackedVector2Array([bc + Vector2(-80, -20) * BS, bc + Vector2(80, -20) * BS, bc + Vector2(70, 70) * BS, bc + Vector2(-70, 70) * BS]), tc.darkened(0.65))
			draw_rect(Rect2(bc.x - 8, bc.y - 11, 16, 50), tc.lightened(0.3))
			var lid_p: Vector2 = bc + Vector2(30.0 * q, -28.0 - 120.0 * q + 200.0 * q * q)
			draw_set_transform_matrix(bx * Transform2D(q * 2.4, Vector2(0.7, 0.7), 0.0, lid_p))
			draw_colored_polygon(PackedVector2Array([Vector2(-72, -24), Vector2(72, -24), Vector2(64, 0), Vector2(-64, 0)]), Color(tc.darkened(0.45), 1.0 - q * 0.6))
			draw_set_transform_matrix(bx)
		else:
			_box_art(bc, BS, tc.darkened(0.45), tc.darkened(0.65), tc.lightened(0.3))
		txc(str(cfg.n), bc.x, r.position.y + 170, 18, Color.WHITE, FT())
		# 구성 (오른쪽 위 요약)
		var lx: float = r.position.x + 190
		tx("이번 구성", Vector2(lx, r.position.y + 40), 14, Color(tc, 0.9))
		if str(g.id) == "":
			tx("모든 스킨 보유", Vector2(lx, r.position.y + 76), 15, Color(1, 1, 1, 0.6))
		else:
			tx("당첨 확률", Vector2(lx, r.position.y + 74), 13, Color(1, 1, 1, 0.55))
			tx(str(g.p) + "%", Vector2(lx + 80, r.position.y + 80), 30, Color("#ffd76a"))
			tx("미당첨 " + str(100 - int(g.p)) + "% · 결정 " + str(cfg.lo) + "~" + str(cfg.hi) + " 환급", Vector2(lx, r.position.y + 112), 13, Color("#bff7ff"))
			tx("확률 변경까지 " + str(g.left) + "회", Vector2(lx, r.position.y + 136), 13, Color(1, 1, 1, 0.55))
			# 가운데 무대: 당첨 스킨 크게
			var stc = Vector2(r.get_center().x, _gbox_stage_y(r))
			var ssc: float = clampf((r.end.y - 150.0 - r.position.y - 190.0) / 110.0, 2.6, 4.0)
			var dim: float = 0.25 if (an and at > 0.7 and at < _gbox_dur() + _gbox_tail()) else 1.0
			draw_colored_polygon(PackedVector2Array([stc + Vector2(-30, -150), stc + Vector2(30, -150), stc + Vector2(120, 18.0 * ssc), stc + Vector2(-120, 18.0 * ssc)]), Color(tc, 0.07 * dim))
			for k in 8:
				var a2: float = t * 0.25 + k * TAU / 8.0
				draw_line(stc, stc + Vector2.from_angle(a2) * 150.0, Color(tc, 0.05 * dim), 10.0)
			draw_colored_polygon(_ell(stc + Vector2(0, 18.0 * ssc), 110.0, 22.0), Color(tc, 0.18 * dim))
			var rim: PackedVector2Array = _ell(stc + Vector2(0, 18.0 * ssc), 110.0, 22.0, 32)
			rim.append(rim[0])
			draw_polyline(rim, Color(tc, 0.5 * dim), 1.5, true)
			var sk: Dictionary = _skin_of(str(g.id))
			var fa: float = -PI / 2.0 + sin(t * 0.7) * 0.6
			if dim >= 1.0:
				skin_decor(stc, fa, ssc, sk, str(g.id), t, false)
				bot_art(stc, str(g.ch), fa, ssc, Color(D.CHARS[str(g.ch)].col), 1, sk)
				skin_decor(stc, fa, ssc, sk, str(g.id), t, true)
				txc(sk.n, stc.x, stc.y + 30.0 * ssc + 26.0, 22, Color.WHITE, FT())
				txc(D.CHARS[str(g.ch)].n + " · " + D.SKIN_TIER[tier][0] + " 스킨", stc.x, stc.y + 30.0 * ssc + 48.0, 13, tc, F())
			# 확정 게이지
			var gy: float = r.end.y - 150.0
			var gw: float = r.size.x - 60.0
			var fr: float = clampf(float(g.n) / D.GBOX_PITY, 0.0, 1.0)
			draw_rect(Rect2(r.position.x + 30, gy, gw, 8), Color(1, 1, 1, 0.08))
			draw_rect(Rect2(r.position.x + 30, gy, gw * fr, 8), Color(tc, 0.6 + (0.4 * (0.5 + 0.5 * sin(t * 6.0)) if fr > 0.85 else 0.0)))
			tx("확정 당첨까지 " + str(D.GBOX_PITY - int(g.n)) + "회", Vector2(r.position.x + 30, gy - 6), 12, Color(1, 1, 1, 0.6))
			# 최근 기록
			var hist: Array = (REC.get("gbox_hist", {}) as Dictionary).get(tier, []) if REC.get("gbox_hist") is Dictionary else []
			var hw: float = (gw - 9 * 6.0) / 10.0
			for k in 10:
				var hr = Rect2(r.position.x + 30 + k * (hw + 6.0), gy + 18, hw, 26)
				if k < hist.size():
					var h = hist[hist.size() - 1 - k]
					if int(h) < 0:
						box(hr, Color(tc, 0.35), Color("#ffe9a0"), 1.5, 6.0)
						txc("당첨", hr.get_center().x, hr.get_center().y + 5, 12, Color("#ffe9a0"), F())
					else:
						box(hr, Color(1, 1, 1, 0.04), Color(1, 1, 1, 0.08), 1.0, 6.0)
						txc("+" + str(h), hr.get_center().x, hr.get_center().y + 5, 11, Color("#bff7ff", 0.8), F())
				else:
					box(hr, Color(1, 1, 1, 0.02), Color(1, 1, 1, 0.05), 1.0, 6.0)
		if an and at < _gbox_dur() + _gbox_tail():
			_gbox_anim_draw(r, bc, at, tc, t)
		# 결과
		var mt: float = _gbox_now() - float(gbox_msg[2]) if gbox_msg.size() == 3 else 99.0
		if gbox_msg.size() == 3 and gbox_msg[0] == tier and mt >= 0.0 and mt < maxf(4.0, _gbox_tail()):
			var won_msg: bool = str(gbox_msg[1]).find("당첨!") >= 0
			txc(str(gbox_msg[1]), r.get_center().x, r.position.y + 202 - (3.0 * sin(t * 5.0) if won_msg else 0.0), 22 if won_msg else 16, Color("#ffd23a") if won_msg else Color("#ffd76a"), FT() if won_msg else F())
		var wl: Array = gbox_anim.get("wins", []) if an else []
		if not wl.is_empty() and at >= _gbox_dur() - 0.3 and at < _gbox_dur() + _gbox_tail():
			_gbox_win_draw(r, tc, at - _gbox_dur() + 0.3, wl, t)
		# 버튼
		var ok: bool = str(g.id) != ""
		var b1 = Rect2(r.position.x + 30, r.end.y - 76, 235, 56)
		var b10 = Rect2(r.end.x - 265, r.end.y - 76, 235, 56)
		var can1: bool = ok and cry() >= int(cfg.p)
		var can10: bool = ok and cry() >= int(cfg.p)
		btns.append([b1, "gbox1_" + tier])
		box(b1, Color("#d9b04e") if can1 else Color(1, 1, 1, 0.06), Color("#ffe9a0") if can1 else Color(0, 0, 0, 0), 2.0, 12.0)
		txc("1회 열기", b1.get_center().x, b1.position.y + 22, 14, Color("#2a1a02") if can1 else Color(1, 1, 1, 0.4), F())
		_price_tag(Vector2(b1.get_center().x, b1.position.y + 42), str(cfg.p), Color("#2a1a02") if can1 else Color(1, 1, 1, 0.4))
		btns.append([b10, "gbox10_" + tier])
		box(b10, Color(tc, 0.85) if can10 else Color(1, 1, 1, 0.06), Color(tc.lightened(0.5)) if can10 else Color(0, 0, 0, 0), 2.0, 12.0)
		txc("10회 열기", b10.get_center().x, b10.position.y + 22, 14, Color("#1a1006") if can10 else Color(1, 1, 1, 0.4), F())
		_price_tag(Vector2(b10.get_center().x, b10.position.y + 42), str(int(cfg.p) * 10), Color("#1a1006") if can10 else Color(1, 1, 1, 0.4))


# 뽑기 결과 연출: 1회 = 결정 조각이 튀어나옴 · 10회 = 칸이 하나씩 열림
func _gbox_stage_y(r: Rect2) -> float:
	return (r.position.y + 190.0 + r.end.y - 150.0) / 2.0 - 20.0

func _gbox_anim_draw(r: Rect2, bc: Vector2, at: float, tc: Color, t: float) -> void:
	var lst: Array = gbox_anim.list
	var n: int = lst.size()
	if n == 1:
		if bool(lst[0][0]) or at < 0.75:
			return
		var q: float = clampf((at - 0.75) / 0.9, 0.0, 1.0)
		var amt: int = int(lst[0][1])
		for k in 10:
			var a: float = -PI / 2.0 + (k - 4.5) * 0.32
			var sp: float = 150.0 + (k % 3) * 40.0
			var pp: Vector2 = bc + Vector2.from_angle(a) * sp * q + Vector2(0, 260.0 * q * q)
			if pp.y < r.end.y - 160:
				_cry_icon(pp, 7.0 * (1.0 - q * 0.4))
		if not bool(gbox_anim.end) and at > 0.9:
			gbox_anim.end = true
			_sfx("coin", -6.0)
		var cnt: int = int(amt * clampf((at - 0.85) / 0.6, 0.0, 1.0))
		var pc = Vector2(r.get_center().x, _gbox_stage_y(r) - 10.0)
		var pop: float = 1.0 + 0.25 * maxf(0.0, 1.0 - absf(at - 1.5) * 4.0)
		txc("미당첨", pc.x, pc.y - 36, 18, Color(1, 1, 1, 0.6), F())
		_price_tag(pc, "+" + str(cnt) + " 환급", Color("#bff7ff"), int(26 * pop))
		return
	# 10회: 칸이 하나씩 뒤집힘 → 다 열린 뒤 당첨 카드
	var dur: float = _gbox_dur()
	var wins_n: int = (gbox_anim.get("wins", []) as Array).size()
	var fade: float = 1.0
	if wins_n > 0:
		fade = 1.0 - clampf((at - dur + 0.3) / 0.25, 0.0, 1.0)
	else:
		fade = 1.0 - clampf((at - dur - 1.2) / 0.4, 0.0, 1.0)
	if fade <= 0.0 or at < 0.7:
		return
	var sts: Array = gbox_anim.st
	var cols: int = 5
	var tw: float = (r.size.x - 60.0) / cols - 10.0
	var th: float = 74.0
	var gold := Color("#ffd23a")
	for i in n:
		var st: float = float(sts[i])
		var win: bool = bool(lst[i][0])
		var tr = Rect2(r.position.x + 30 + (i % cols) * (tw + 10.0), _gbox_stage_y(r) - 84.0 + int(i / cols) * (th + 10.0), tw, th)
		if win and at >= st - 0.75 and at < st:
			# 뜸 들이기: 뒷면이 떨리며 금빛이 차오름
			var w: float = (at - st + 0.75) / 0.75
			var sh := Vector2(sin(at * 60.0), cos(at * 47.0)) * (1.0 + 3.0 * w)
			draw_circle(tr.get_center(), 30.0 + 26.0 * w, Color(gold, 0.10 + 0.22 * w))
			box(Rect2(tr.position + sh, tr.size), Color(tc.darkened(0.5), 0.95), Color(gold, 0.4 + 0.6 * w), 2.0 + 2.0 * w, 8.0)
			txc("?", tr.get_center().x + sh.x, tr.get_center().y + 10 + sh.y, 26, Color(gold, 0.5 + 0.5 * w), FT())
			if int(gbox_anim.get("chg", -1)) != i:
				gbox_anim.chg = i
				_sfx("lg_whoosh", -10.0)
			continue
		if at < st:
			# 아직 안 열린 칸: 뒷면
			box(tr, Color(1, 1, 1, 0.03 * fade), Color(tc, 0.15 * fade), 1.0, 8.0)
			continue
		if int(gbox_anim.snd) <= i:
			gbox_anim.snd = i + 1
			_sfx("awaken" if win else "coin", -4.0 if win else -12.0)
		var q: float = clampf((at - st) / 0.18, 0.0, 1.0)
		var sx: float = absf(cos((1.0 - q) * PI / 2.0))
		var rr = Rect2(tr.get_center().x - tr.size.x * sx / 2.0, tr.position.y, tr.size.x * sx, tr.size.y)
		if win:
			var b: float = clampf((at - st) / 0.6, 0.0, 1.0)
			# 터짐: 빛줄기 + 반짝이
			for k in 10:
				var a: float = k * TAU / 10.0 + at * 0.8
				draw_line(tr.get_center(), tr.get_center() + Vector2.from_angle(a) * (40.0 + 70.0 * b), Color(gold, 0.45 * (1.0 - b) * fade), 4.0)
			for k in 12:
				var a2: float = k * TAU / 12.0 + 0.3
				var pp: Vector2 = tr.get_center() + Vector2.from_angle(a2) * (20.0 + 90.0 * b) + Vector2(0, 40.0 * b * b)
				draw_circle(pp, 3.0 * (1.0 - b), Color("#fff4c0", fade))
			draw_circle(tr.get_center(), 34.0 + 6.0 * sin(t * 6.0), Color(gold, 0.20 * fade))
			box(rr, Color(gold.darkened(0.15), 0.95 * fade), Color(1.0, 0.97, 0.8, fade), 3.0, 8.0)
			draw_rect(Rect2(rr.position + Vector2(4, 4), Vector2(rr.size.x - 8, rr.size.y * 0.35)), Color(1, 1, 1, 0.18 * fade))
			if q >= 1.0:
				var pop: float = 1.0 + 0.35 * maxf(0.0, 1.0 - (at - st) * 3.0)
				txc("당첨!", tr.get_center().x, tr.get_center().y + 9, int(22 * pop), Color("#3a2000", fade), FT())
		else:
			box(rr, Color(1, 1, 1, 0.05 * fade), Color(tc, 0.35 * fade), 1.2, 8.0)
			if q >= 1.0:
				_price_tag(Vector2(tr.get_center().x, tr.get_center().y), "+" + str(lst[i][1]), Color("#bff7ff", fade), 16)

# 테마 상자: 안 가진 테마만
func _tbox_dur() -> float:
	var n: int = tbox_list.size()
	return 1.6 if n <= 1 else 1.4 + n * 0.2 + 0.3

func _lobby_tbox(vs: Vector2, t: float) -> void:
	_store_tabs(vs)
	var c = Vector2(vs.x / 2.0, 290)
	var bt: float = Time.get_ticks_msec() * 0.001 - tbox_t
	var n: int = tbox_list.size()
	var dur: float = _tbox_dur()
	var opening: bool = bt < dur
	var purple := Color("#c08cff")
	var started: bool = n > 0 and bt < 1e5
	# 뒤 배경 빛
	for k in 4:
		draw_circle(c, 120.0 - k * 22.0, Color(0.75, 0.55, 1.0, 0.03 + 0.02 * sin(t * 2.0 + k)))
	var IN: float = 1.0
	if not started or (opening and bt < IN):
		# 대기 · 흔들림 (점점 세게)
		var w: float = clampf(bt / IN, 0.0, 1.0) if started else 0.0
		var sh: Vector2 = Vector2(sin(bt * 60.0), cos(bt * 47.0)) * (1.0 + 7.0 * w) * w
		if started:
			draw_circle(c, 70.0 + 50.0 * w, Color(purple, 0.12 + 0.2 * w))
			for k in 10:
				var a: float = k * TAU / 10.0 + bt * 2.0
				var rr: float = 170.0 * (1.0 - w) + 30.0
				draw_circle(c + Vector2.from_angle(a) * rr, 3.0, Color("#f0e0ff", w))
		_box_art(c + sh, 1.0, Color("#6a4a9a"), Color("#3a2a5a"), purple)
		if not started:
			txc("테마 뽑기", c.x, c.y + 120, 26, Color.WHITE, FT())
	elif bt < IN + 0.7 or n == 1:
		# 뚜껑이 튀어 오르고 빛이 쏟아져요
		var q: float = clampf((bt - IN) / 0.7, 0.0, 1.0)
		if int(tbox_snd) == 0:
			tbox_snd = 1
			_sfx("awaken", -4.0)
		for k in 14:
			var a2: float = k * TAU / 14.0 + t * 0.4
			var L: float = 300.0 * minf(1.0, q * 2.0)
			draw_colored_polygon(PackedVector2Array([c, c + Vector2.from_angle(a2 - 0.06) * L, c + Vector2.from_angle(a2 + 0.06) * L]), Color(purple, 0.12))
		draw_circle(c, 40.0 + 320.0 * q, Color(1, 1, 1, 0.45 * (1.0 - q) * (1.0 if n == 1 else maxf(0.0, 1.0 - q * 2.5))))
		if n > 1 or bt < IN + 0.5:
			var fade: float = 1.0 - clampf((bt - IN - 0.2) / 0.3, 0.0, 1.0) if n == 1 else 1.0 - q
			_box_art(c + Vector2(0, 20), 0.95, Color(0, 0, 0, 0), Color("#3a2a5a", fade), Color(purple, fade))
			var lp: Vector2 = c + Vector2(40.0 * q, -50.0 - 260.0 * q + 240.0 * q * q)
			draw_set_transform_matrix(bx * Transform2D(q * 3.0, lp))
			draw_colored_polygon(PackedVector2Array([Vector2(-90, -15), Vector2(90, -15), Vector2(80, 15), Vector2(-80, 15)]), Color("#6a4a9a", fade))
			draw_set_transform_matrix(bx)
		if n == 1 and bt >= IN + 0.2:
			var e: float = 1.0 - pow(1.0 - clampf((bt - IN - 0.2) / 0.4, 0.0, 1.0), 3.0)
			for k in 18:
				var a3: float = k * 2.4
				var pp: Vector2 = c + Vector2.from_angle(a3) * (40.0 + 200.0 * e) + Vector2(0, 80.0 * e * e)
				draw_circle(pp, 3.5 * (1.0 - e * 0.6), Color(["#f0e0ff", "#c08cff", "#ffd76a"][k % 3]))
			_open_card(c + Vector2(0, -24.0 + 60.0 * (1.0 - e)), tbox_list[0], t, [])
	if n > 1 and bt >= IN + 0.35:
		_tbox_grid(c, bt - IN - 0.4, t)
	var left: int = D.THEMES.keys().filter(func(k): return not owns_theme(k)).size()
	var n10: int = mini(10, left)
	var b1 = Rect2(c.x - 310, 470, 300, 64)
	var b10 = Rect2(c.x + 10, 470, 300, 64)
	for i in 2:
		var b: Rect2 = [b1, b10][i]
		var cnt: int = 1 if i == 0 else n10
		var can: bool = cry() >= D.TBOX_PRICE * cnt and not opening and left > 0 and (i == 0 or n10 > 1)
		btns.append([b, "tbox_open" if i == 0 else "tbox_open10"])
		box(b, Color(purple, 0.9) if can else Color(1, 1, 1, 0.06), Color("#f0e0ff") if can else Color(0, 0, 0, 0), 2.0, 12.0)
		txc(str(cnt) + "회 열기", b.get_center().x, b.position.y + 24, 15, Color("#1a0a2a") if can else Color(1, 1, 1, 0.4), F())
		_price_tag(Vector2(b.get_center().x, b.position.y + 50), str(D.TBOX_PRICE * cnt), Color("#1a0a2a") if can else Color(1, 1, 1, 0.4), 18)
	txc(("미보유 테마 중 무작위 · 겹치지 않아요 · 남은 테마 " + str(left) + "개") if left > 0 else "모든 테마 보유", c.x, 562, 13, Color(1, 1, 1, 0.55), FM())

# 10회: 카드가 하나씩 뒤집혀요
func _tbox_grid(c: Vector2, gt: float, t: float) -> void:
	var n: int = tbox_list.size()
	var cols: int = mini(5, n)
	var cw: float = 170.0
	var ch: float = 118.0
	var rows: int = int(ceil(float(n) / cols))
	var x0: float = c.x - (cols * cw + (cols - 1) * 10.0) / 2.0
	var y0: float = c.y - (rows * ch + (rows - 1) * 10.0) / 2.0 - 10.0
	for i in n:
		var r = Rect2(x0 + (i % cols) * (cw + 10.0), y0 + int(i / cols) * (ch + 10.0), cw, ch)
		var st: float = i * 0.2
		if gt < st:
			box(r, Color("#3a2a5a", 0.9), Color("#c08cff", 0.35), 1.5, 10.0)
			txc("?", r.get_center().x, r.get_center().y + 10, 28, Color("#c08cff", 0.6), FT())
			continue
		if int(tbox_snd) <= i + 1:
			tbox_snd = i + 2
			_sfx("coin", -10.0)
		var q: float = clampf((gt - st) / 0.18, 0.0, 1.0)
		var sx: float = absf(cos((1.0 - q) * PI / 2.0))
		var rr = Rect2(r.get_center().x - r.size.x * sx / 2.0, r.position.y, r.size.x * sx, r.size.y)
		var R: Dictionary = tbox_list[i]
		var tc: Color = Color(R.c)
		if q < 1.0:
			box(rr, Color(tc, 0.5), Color.WHITE, 2.0, 10.0)
			continue
		var b: float = clampf((gt - st) / 0.5, 0.0, 1.0)
		draw_circle(r.get_center(), 30.0 + 70.0 * b, Color(tc, 0.3 * (1.0 - b)))
		box(r, Color(0.05, 0.05, 0.1, 0.95), Color(tc), 2.0, 10.0)
		_theme_scene(Rect2(r.position + Vector2(8, 8), Vector2(r.size.x - 16, r.size.y - 40)), _th_of(str(R.id)), t, 0.35, 1)
		txc(str(R.n), r.get_center().x, r.end.y - 10, 15, Color.WHITE, FT())

# 여러 개 결과: 작은 카드 격자
func _multi_cards(area0: Rect2, t: float) -> void:
	box(area0, Color(0.03, 0.05, 0.08, 0.97), Color("#5af0ff", 0.4), 1.5, 14.0)
	var n: int = sbox_multi.size()
	var cols: int = mini(n, 5 if n <= 10 else 8)
	var rows: int = int(ceil(float(n) / cols))
	var cw: float = minf(150.0, (area0.size.x - 30.0) / cols)
	var chh: float = minf(160.0, (area0.size.y - 50.0) / rows)
	var x0: float = area0.get_center().x - cw * cols / 2.0
	var nn = 0
	var back = 0
	for i in n:
		var r: Dictionary = sbox_multi[i]
		var cr = Rect2(x0 + (i % cols) * cw + 4, area0.position.y + 12 + int(i / cols) * chh, cw - 8, chh - 8)
		var col = Color(r.c)
		box(cr, Color(col.darkened(0.85), 0.95), Color(col, 0.3 if r.get("dup", false) else 0.9), 2.0, 10.0)
		var sk = _skin_of(str(r.id))
		var chx: String = str(r.get("ch", sel_char))
		var bc = cr.position + Vector2(cr.size.x / 2.0, cr.size.y * 0.4)
		var sc = clampf(chh / 110.0, 0.6, 1.3)
		skin_decor(bc, -PI / 2.0, sc, sk, str(r.id), t, false)
		bot_art(bc, chx, -PI / 2.0, sc, Color(D.CHARS[chx].col), 1, sk)
		skin_decor(bc, -PI / 2.0, sc, sk, str(r.id), t, true)
		txc(str(r.n), bc.x, cr.end.y - 24, 13, Color.WHITE, F())
		txc(("중복 +" + str(int(r.get("back", 0)))) if r.get("dup", false) else "NEW", bc.x, cr.end.y - 8, 11, Color(1, 1, 1, 0.5) if r.get("dup", false) else col, F())
		if r.get("dup", false):
			back += int(r.get("back", 0))
		else:
			nn += 1
	txc("새 스킨 " + str(nn) + "개  ·  중복 보상 결정 +" + str(back), area0.get_center().x, area0.end.y - 14, 14, Color("#ffe9a0"), F())

func _box_tier() -> String:
	var y = randf() * 100.0
	for o in D.SKIN_BOX_ODDS:
		y -= float(o[1])
		if y <= 0.0:
			return o[0]
	return "lim"

func _box_count() -> void:
	var st = REC.get("st", {})
	if not (st is Dictionary):
		st = {}
	st.boxes = int(st.get("boxes", 0)) + 1
	REC.st = st

# 스킨 상자: 고른 로봇 스킨 하나
# 여러 번 뽑기: 상자가 있으면 상자로, 없으면 결정으로 (10회는 10% 할인)
var box_all = false
func _box_multi_n() -> int:
	var tok = int(REC.get("box_tok", 0))
	if tok <= 0:
		return 10
	return tok if box_all else mini(10, tok)

func _box_multi() -> void:
	var tok = int(REC.get("box_tok", 0))
	var n = _box_multi_n()
	if tok <= 0:
		if not spend_cry(D.BOX_PRICE * 9):
			return
		REC.box_tok = 10
		tok = 10
	var res: Array = []
	for i in mini(n, tok):
		_box_open()
		if not sbox_res.is_empty():
			res.append(sbox_res.duplicate())
	if res.size() > 1:
		sbox_res = {}
		sbox_multi = res

func _box_open() -> void:
	sbox_multi = []
	if int(REC.get("box_tok", 0)) > 0:
		REC.box_tok = int(REC.box_tok) - 1
	elif not spend_cry(D.BOX_PRICE):
		return
	_box_count()
	var tier = _box_tier()
	var L: Array = D.SKIN_ORDER.filter(func(k): return D.SKINS[k].g == tier)
	var id: String = L[randi() % L.size()]
	var dup = owns_skin(id, sel_char)
	var back = int(D.SKIN_PRICE[tier]) / 2
	if dup:
		add_cry(back)
	else:
		give_skin(id, sel_char)
	sbox_set = false
	sbox_res = {"ch": sel_char, "k": "skin", "id": id, "n": D.SKINS[id].n, "tier": D.CHARS[sel_char].n + " · " + D.SKIN_TIER[tier][0] + " 스킨", "c": D.SKIN_TIER[tier][1], "sub": ("보유 중 · 결정 +" + str(back)) if dup else "새 스킨 · 상점 · 스킨에서 장착", "dup": dup, "back": back}
	sbox_t = Time.get_ticks_msec() * 0.001
	_ach_apply({})
	_save_rec()
	_sfx("awaken", -4.0)

# 세트 상자: 스킨 하나가 모든 로봇에게
func _box5_open() -> void:
	if not spend_cry(D.BOX5_PRICE):
		return
	_box_count()
	var tier = _box_tier()
	var L: Array = D.SKIN_ORDER.filter(func(k): return D.SKINS[k].g == tier)
	var id: String = L[randi() % L.size()]
	var n = 0
	for ch in D.CHAR_ORDER:
		if not owns_skin(id, ch):
			give_skin(id, ch)
			n += 1
	var back = 0
	if n == 0:
		back = int(D.SKIN_PRICE[tier]) * 2
		add_cry(back)
	sbox_set = true
	sbox_res = {"k": "skin", "id": id, "n": D.SKINS[id].n + " 세트", "tier": "전체 로봇 세트 · " + D.SKIN_TIER[tier][0] + " 스킨", "c": D.SKIN_TIER[tier][1], "sub": ("전부 보유 · 결정 +" + str(back)) if n == 0 else ("로봇 " + str(n) + "종에게 새 스킨!" + ("" if n == D.CHAR_ORDER.size() else "  (이미 있던 " + str(D.CHAR_ORDER.size() - n) + "종 제외)"))}
	sbox_t = Time.get_ticks_msec() * 0.001
	_ach_apply({})
	_save_rec()
	_sfx("awaken", -2.0)

# 테마 상자: 안 가진 테마만
func _tbox_open(times: int = 1) -> void:
	var L: Array = D.THEMES.keys().filter(func(k): return not owns_theme(k))
	var n: int = mini(times, L.size())
	if n <= 0 or not spend_cry(D.TBOX_PRICE * n):
		return
	var st = REC.get("st", {})
	if not (st is Dictionary):
		st = {}
	st.boxes = int(st.get("boxes", 0)) + n
	REC.st = st
	L.shuffle()
	tbox_list = []
	for k in n:
		var id: String = L[k]
		REC.own_theme.append(id)
		tbox_list.append({"k": "theme", "id": id, "n": D.THEMES[id].n, "tier": "테마 상자", "c": D.THEMES[id].a, "sub": "새 테마! 보관함에서 골라봐"})
	tbox_res = tbox_list[0]
	tbox_t = Time.get_ticks_msec() * 0.001
	tbox_snd = 0
	_save_rec()
	_sfx("lg_whoosh", -8.0)

func _lock_icon(c: Vector2) -> void:
	draw_arc(c + Vector2(0, -4), 5, PI, TAU, 10, Color(1, 1, 1, 0.8), 2.0)
	draw_rect(Rect2(c.x - 7, c.y - 3, 14, 11), Color(1, 1, 1, 0.8))
	draw_circle(c + Vector2(0, 2), 1.6, Color(0, 0, 0, 0.8))

# 보관함: 스킨 · 테마 (보고 장착하는 곳 · 구매는 없음)
func _vault_tabs(vs: Vector2) -> void:
	for i in 2:
		var id: String = ["skin", "theme"][i]
		var r = Rect2(vs.x / 2.0 + 330 + i * 96, 22, 88, 32)
		var on: bool = lpage == id
		btns.append([r, "tab_" + id])
		box(r, Color("#1a2430") if on else Color("#0e151c"), Color("#5af0ff") if on else Color(1, 1, 1, 0.1), 1.5, 8.0)
		txc(["스킨", "테마"][i], r.get_center().x, r.get_center().y + 5, 14, Color.WHITE if on else Color(1, 1, 1, 0.55), F())

func _store_tabs(vs: Vector2) -> void:
	var tb = [["today", "오늘의 상점"], ["box", "스킨 뽑기"], ["tbox", "테마 뽑기"], ["skin", "보관함"]]
	for i in 4:
		var r = Rect2(vs.x / 2.0 - 300 + i * 152, 18, 144, 40)
		var on: bool = lpage == tb[i][0] or (tb[i][0] == "skin" and lpage == "theme")
		btns.append([r, "tab_" + tb[i][0]])
		box(r, Color("#1a2430") if on else Color("#0e151c"), Color("#c9a255") if on else Color(1, 1, 1, 0.1), 2.0 if on else 1.0, 10.0)
		txc(tb[i][1], r.get_center().x, r.get_center().y + 6, 16, Color("#ffe9a0") if on else Color(1, 1, 1, 0.6), F())

# 도전: 일일 도전 + 도전 과제
func _lobby_chal(vs: Vector2, t: float) -> void:
	txc("도전", vs.x / 2.0, 46, 32, Color("#ffe9a0"), FT())
	var dsp = daily_spec()
	var done: bool = str(REC.get("daily_done", "")) == dsp.date
	var r = Rect2(40, 80, vs.x - 80, 120)
	box(r, Color(0.06, 0.08, 0.12, 0.95), Color("#ffd76a") if not done else Color(1, 1, 1, 0.12), 2.0, 14.0)
	tx("오늘의 일일 도전", r.position + Vector2(24, 34), 20, Color("#ffd76a"))
	tx(dsp.date, r.position + Vector2(220, 34), 13, Color(1, 1, 1, 0.45))
	bot_art(r.position + Vector2(60, 78), dsp.ch, -PI / 2.0, 1.4, Color(D.CHARS[dsp.ch].col), 1, {})
	tx(D.CHARS[dsp.ch].n + "  ·  테마 " + _th_of(dsp.th).n + "  ·  20분", r.position + Vector2(100, 72), 15, Color.WHITE)
	tx("저주: " + _curse_name(dsp.cu) + "   ·   생존 이상이면 크로마 결정 +300 · 숙련 +20%", r.position + Vector2(100, 96), 13, Color(1, 0.6, 0.55))
	var b = Rect2(r.end.x - 200, r.position.y + 34, 176, 54)
	if done:
		txc("오늘 완료", b.get_center().x, b.get_center().y + 8, 18, Color("#8be28b"), F())
	else:
		btns.append([b, "daily_go"])
		box(b, Color("#d9b04e"), Color("#ffe9a0"), 2.0, 10.0)
		txc("도전하기", b.get_center().x, b.get_center().y + 8, 20, Color("#2a1a02"), F())
	# 도전 과제
	var y0 = 216.0
	y0 += _ev_panel(Rect2(40, 210, vs.x - 80, 40))
	var cols = 3
	var cw = (vs.x - 80 - 24) / cols
	var rh: float = minf(42.0, (vs.y - 74.0 - y0) / ceil(D.ACH.size() / float(cols)))
	var n = 0
	for a in D.ACH:
		var got = _ach_done(a[0])
		var rr = Rect2(40 + (n % cols) * (cw + 12), y0 + int(n / cols) * rh, cw, rh - 5)
		box(rr, Color(0.08, 0.16, 0.12, 0.7) if got else Color(1, 1, 1, 0.03), Color("#8be28b", 0.6) if got else Color(1, 1, 1, 0.08), 1.0, 8.0)
		tx(a[1] + ("  · 완료" if got else ""), rr.position + Vector2(12, rr.size.y * 0.45), 14, Color("#8be28b") if got else Color.WHITE)
		tx(a[2], rr.position + Vector2(12, rr.size.y * 0.45 + 15), 11, Color(1, 1, 1, 0.55))
		_cry_icon(rr.position + Vector2(rr.size.x - 64, 18), 7.0)
		tx(str(a[3]), rr.position + Vector2(rr.size.x - 52, 24), 13, Color("#bff7ff") if not got else Color(1, 1, 1, 0.35))
		n += 1

# ═════════ 배틀패스 ═════════
var bp_page = 0

func _bp() -> Dictionary:
	if not (REC.get("bp") is Dictionary) or int(REC.bp.get("s", 0)) != int(D.PASS.id):
		REC.bp = {"s": D.PASS.id, "xp": 0, "prem": false, "cf": [], "cp": []}
	return REC.bp

func bp_lv() -> int:
	return mini(int(D.PASS.lv), int(_bp().xp) / int(D.PASS.xp))

func _bp_claimable() -> int:
	var B = _bp()
	var n = 0
	for i in bp_lv():
		if not (B.cf as Array).has(i):
			n += 1
		if B.prem and not (B.cp as Array).has(i):
			n += 1
	return n

func _bp_give(rw: Array) -> void:
	match str(rw[0]):
		"cry": add_cry(int(rw[1]))
		"box": add_cry(500 * int(rw[1]))
		"theme":
			if not owns_theme(str(rw[1])):
				REC.own_theme.append(str(rw[1]))
			else:
				add_cry(300)
		"skin":
			for ch in D.CHAR_ORDER:
				give_skin(str(rw[1]), ch)

func _bp_name(rw: Array) -> String:
	match str(rw[0]):
		"cry": return "결정 " + str(rw[1])
		"box": return "결정 " + str(500 * int(rw[1]))
		"theme": return _th_of(str(rw[1])).n
		"skin": return _skin_of(str(rw[1])).n + " 세트"
	return ""

func _bp_icon(c: Vector2, rw: Array, t: float) -> void:
	match str(rw[0]):
		"cry":
			_cry_icon(c, 14.0)
		"box":
			draw_colored_polygon(PackedVector2Array([c + Vector2(-14, -2), c + Vector2(14, -2), c + Vector2(12, 14), c + Vector2(-12, 14)]), Color("#2a3a5a"))
			draw_colored_polygon(PackedVector2Array([c + Vector2(-16, -9), c + Vector2(16, -9), c + Vector2(14, -2), c + Vector2(-14, -2)]), Color("#3a5a8a"))
			draw_rect(Rect2(c.x - 3, c.y - 9, 6, 23), Color("#ffd76a"))
		"theme":
			_theme_scene(Rect2(c - Vector2(22, 15), Vector2(44, 30)), _th_of(str(rw[1])), t, 0.25, 1)
		"skin":
			var sk = _skin_of(str(rw[1]))
			bot_art(c, sel_char, -PI / 2.0, 1.0, Color(D.CHARS[sel_char].col), 1, sk)

func _bp_days() -> int:
	var e = Time.get_unix_time_from_datetime_string(str(D.PASS.end) + "T00:00:00")
	return maxi(0, int((e - _now()) / 86400.0))

# 로비 배경 성운 (패스 · 정비소)
func _nebula(vs: Vector2, t: float, c1: Color, c2: Color) -> void:
	for k in 40:
		var p = Vector2(fposmod(k * 137.0 + t * (4.0 + k % 5 * 3.0), vs.x), fposmod(k * 71.0, vs.y - 70.0))
		var tw = 0.5 + 0.5 * sin(t * (1.5 + k % 4) + k)
		draw_circle(p, 1.0 + (k % 3) * 0.6, Color(c1 if k % 2 == 0 else c2, 0.15 + 0.35 * tw))

func _star4(c: Vector2, r: float, col: Color) -> void:
	draw_colored_polygon(PackedVector2Array([c + Vector2(0, -r), c + Vector2(r * 0.25, -r * 0.25), c + Vector2(r, 0), c + Vector2(r * 0.25, r * 0.25), c + Vector2(0, r), c + Vector2(-r * 0.25, r * 0.25), c + Vector2(-r, 0), c + Vector2(-r * 0.25, -r * 0.25)]), col)

func _gear(c: Vector2, r: float, a: float, col: Color) -> void:
	var pts = PackedVector2Array()
	for k in 32:
		var ang = a + k * TAU / 32.0
		var rr = r * (1.0 if (k / 2) % 2 == 0 else 0.8)
		pts.append(c + Vector2.from_angle(ang) * rr)
	draw_colored_polygon(pts, col)
	draw_circle(c, r * 0.35, Color(0.03, 0.045, 0.07))

func _lobby_pass(vs: Vector2, t: float) -> void:
	var B = _bp()
	var lv = bp_lv()
	txc(D.PASS.n, vs.x / 2.0, 46, 30, Color("#ffe9a0"), FT())
	txc("남은 기간 " + str(_bp_days()) + "일  ·  플레이할수록 패스 경험치 획득", vs.x / 2.0, 72, 14, Color(1, 1, 1, 0.55), FM())
	# 레벨 · 경험치
	var lr = Rect2(60, 92, vs.x - 420, 44)
	txc(str(lv), lr.position.x + 22, lr.position.y + 32, 30, Color("#ffd76a"), FT())
	var xin: int = int(B.xp) - lv * int(D.PASS.xp)
	var fr = 1.0 if lv >= int(D.PASS.lv) else clampf(float(xin) / float(D.PASS.xp), 0.0, 1.0)
	var br = Rect2(lr.position.x + 56, lr.position.y + 14, lr.size.x - 70, 14)
	draw_rect(br, Color(1, 1, 1, 0.1))
	draw_rect(Rect2(br.position, Vector2(br.size.x * fr, br.size.y)), Color("#ffd76a"))
	tx(("최대 레벨" if lv >= int(D.PASS.lv) else (str(xin) + " / " + str(D.PASS.xp))), br.position + Vector2(0, 34), 12, Color(1, 1, 1, 0.6))
	# 프리미엄
	var pb = Rect2(vs.x - 340, 88, 290, 56)
	if B.prem:
		box(pb, Color("#2a2010"), Color("#ffd76a"), 2.0, 12.0)
		txc("프리미엄 패스 활성", pb.get_center().x, pb.get_center().y + 7, 18, Color("#ffd76a"), F())
	else:
		var can: bool = cry() >= int(D.PASS.price)
		btns.append([pb, "bp_buy"])
		box(pb, Color("#d9b04e") if can else Color(1, 1, 1, 0.06), Color("#ffe9a0") if can else Color(0, 0, 0, 0), 2.0, 12.0)
		txc("프리미엄 해금", pb.get_center().x + 10, pb.position.y + 24, 15, Color("#2a1a02") if can else Color(1, 1, 1, 0.4), F())
		_cry_icon(pb.position + Vector2(108, 40), 8.0)
		txc(str(D.PASS.price), pb.get_center().x + 14, pb.position.y + 46, 15, Color("#2a1a02") if can else Color(1, 1, 1, 0.4), F())
	# 보상 줄 (10칸씩)
	var per = 10
	var pages = int(ceil(float(D.PASS.lv) / per))
	bp_page = clampi(bp_page, 0, pages - 1)
	var x0 = 120.0
	var cw = (vs.x - 240.0) / per
	txc("무료", 60, 266, 16, Color(1, 1, 1, 0.75), F())
	txc("프리미엄", 60, 416, 16, Color("#ffd76a"), F())
	# 레벨 길 (노드 + 선) · 지금 레벨 칸 강조
	draw_rect(Rect2(x0, 160, cw * per, 2), Color(1, 1, 1, 0.1))
	var reach_n = clampi(lv - bp_page * per, 0, per)
	if reach_n > 0:
		draw_rect(Rect2(x0, 160, cw * (reach_n - 0.5), 2), Color("#ffd76a", 0.7))
	for k in per:
		var i = bp_page * per + k
		if i >= int(D.PASS.lv):
			break
		var cx = x0 + k * cw + cw / 2.0
		var reach = i < lv
		draw_circle(Vector2(cx, 161), 4.0, Color("#ffd76a") if reach else Color(0.2, 0.24, 0.3))
		if i == lv:
			draw_arc(Vector2(cx, 161), 7.0, 0, TAU, 20, Color("#ffd76a", 0.8), 1.5, true)
		txc(str(i + 1), cx, 184, 15, Color("#ffd76a") if reach else Color(1, 1, 1, 0.4), F())
		for row in 2:
			var rw: Array = (D.PASS_FREE if row == 0 else D.PASS_PREM)[i]
			var got: bool = ((B.cf if row == 0 else B.cp) as Array).has(i)
			var lock: bool = row == 1 and not B.prem
			var r = Rect2(cx - cw / 2.0 + 5, 194 + row * 148, cw - 10, 134)
			var big: bool = str(rw[0]) == "skin" or str(rw[0]) == "theme"
			var bc = Color("#ffd76a") if row == 1 else Color("#9fb0c0")
			box(r, Color(bc.darkened(0.85), 0.9 if reach else 0.5), Color(bc, 0.9 if (reach and not got and not lock) else 0.25), 2.5 if big else 1.5, 10.0)
			_bp_icon(r.get_center() + Vector2(0, -18), rw, t)
			wtxt(FM(), r.position.x + 4, r.end.y - 36, _bp_name(rw), r.size.x - 8, 11, 2, Color(1, 1, 1, 0.85 if reach else 0.5))
			if got:
				draw_rect(r, Color(0, 0, 0, 0.45))
				txc("받음", r.get_center().x, r.get_center().y + 6, 15, Color("#8be28b"), F())
			elif lock:
				_lock_icon(r.position + Vector2(r.size.x - 14, 14))
			elif reach:
				btns.append([r, "bp_c_" + str(row) + "_" + str(i)])
				var pu = 0.5 + 0.5 * sin(t * 4.0 + i)
				draw_rect(r.grow(2.0), Color(bc, 0.4 + 0.4 * pu), false, 2.0)
	# 페이지
	for k in 2:
		var on2: bool = bp_page > 0 if k == 0 else bp_page < pages - 1
		var pr2 = Rect2(vs.x / 2.0 + (-150.0 if k == 0 else 98.0), 494, 52, 36)
		if on2:
			btns.append([pr2, "bp_prev" if k == 0 else "bp_next"])
		box(pr2, Color(0.08, 0.11, 0.15, 0.95), Color(1, 1, 1, 0.2 if on2 else 0.06), 1.5, 8.0)
		txc("◀" if k == 0 else "▶", pr2.get_center().x, pr2.get_center().y + 6, 15, Color(1, 1, 1, 0.9 if on2 else 0.2), F())
	txc(str(bp_page * per + 1) + " ~ " + str(mini((bp_page + 1) * per, int(D.PASS.lv))) + " 레벨", vs.x / 2.0, 518, 15, Color(1, 1, 1, 0.7), F())
	if _bp_claimable() > 1:
		button(Rect2(vs.x - 280, 494, 200, 40), "bp_all", "모두 받기", true, 16)
	# 최종 보상 전시
	var sr = Rect2(x0, 546, cw * per, vs.y - 62.0 - 12.0 - 546.0)
	if sr.size.y >= 64.0:
		box(sr, Color(0.05, 0.06, 0.09, 0.92), Color("#ffd76a", 0.22), 1.0, 14.0)
		var hy = sr.position.y + sr.size.y / 2.0
		tx("최종 보상  ·  Lv 30", Vector2(sr.position.x + 28, hy - 16), 12, Color("#ffd76a", 0.8))
		tx("은하 사령관 세트", Vector2(sr.position.x + 28, hy + 10), 22, Color.WHITE)
		tx("프리미엄 패스  ·  모든 로봇", Vector2(sr.position.x + 28, hy + 32), 12, Color(1, 1, 1, 0.45))
		var bsz = clampf(sr.size.y / 70.0, 0.9, 2.1)
		var sk11 = _skin_of("k11")
		var bw2 = minf(96.0 * bsz, (sr.size.x - 300.0) / float(D.CHAR_ORDER.size()))
		bsz = minf(bsz, bw2 / 60.0)
		var bx2 = sr.end.x - 30.0 - bw2 * float(D.CHAR_ORDER.size())
		draw_line(Vector2(bx2 + 10, hy + 24 * bsz), Vector2(sr.end.x - 40, hy + 24 * bsz), Color("#c08cff", 0.18), 1.0)
		for k in D.CHAR_ORDER.size():
			var bc2 = Vector2(bx2 + bw2 * (k + 0.5), hy - 2.0 + sin(t * 1.6 + k * 0.8) * 2.0)
			draw_colored_polygon(_ell(Vector2(bc2.x, hy + 24 * bsz), 16 * bsz, 4 * bsz), Color(0, 0, 0, 0.4))
			skin_decor(bc2, -PI / 2.0, bsz, sk11, "k11", t, false)
			bot_art(bc2, D.CHAR_ORDER[k], -PI / 2.0, bsz, Color(D.CHARS[D.CHAR_ORDER[k]].col), 1, sk11)
			skin_decor(bc2, -PI / 2.0, bsz, sk11, "k11", t, true)

# ═════════ 메타: 크로마 결정 · 숙련도 · 영구 강화 · 정비소 · 도전 ═════════
func cry() -> int:
	return 999999 if inf_gold else int(REC.get("cry", 0))

func add_cry(n: int) -> void:
	REC.cry = int(REC.get("cry", 0)) + n

func spend_cry(n: int) -> bool:
	if inf_gold:
		return true
	if int(REC.get("cry", 0)) < n:
		return false
	REC.cry = int(REC.get("cry", 0)) - n
	return true

func owns_skin(id: String, ch: String = "") -> bool:
	if id == "" or id == "base":
		return true
	if test_skin and inf_gold:
		return true
	if D.MAS_SKIN.has(id):
		return mast_lv(D.MAS_SKIN[id].only) >= int(D.MAS_SKIN[id].lv)
	if D.LEG_SKIN.has(id) and D.LEG_SKIN[id].has("mlv") and mast_lv(D.LEG_SKIN[id].only) >= int(D.LEG_SKIN[id].mlv):
		return true
	if ch == "":
		ch = sel_char
	return (REC.get("own_skin", []) as Array).has(id + "@" + ch)

func give_skin(id: String, ch: String) -> void:
	if not owns_skin(id, ch):
		REC.own_skin.append(id + "@" + ch)

func _skin_for(ch: String) -> String:
	var so = REC.get("skin_of", {})
	var sid: String = str(so.get(ch, "")) if so is Dictionary else ""
	return sid if owns_skin(sid, ch) else ""

func _equip_skin(sid: String) -> void:
	if not (REC.get("skin_of") is Dictionary):
		REC.skin_of = {}
	REC.skin_of[sel_char] = sid
	skin_id = sid

# 세트 가격: 아직 없는 로봇 몫 × 할인
func set_price(id: String) -> int:
	var sk = _skin_of(id)
	var n = 0
	for ch in D.CHAR_ORDER:
		if not owns_skin(id, ch):
			n += 1
	return int(round(float(D.SKIN_PRICE.get(sk.get("g", "lim"), 900)) * n * D.SET_DISC / 10.0)) * 10

func owns_theme(id: String) -> bool:
	return id == "" or id == "base" or (REC.get("own_theme", []) as Array).has(id)

func mast_pts(ch: String) -> int:
	var m = REC.get("mast", {})
	return int(m.get(ch, 0)) if m is Dictionary else 0

func mast_lv_of(pts: int) -> int:
	var lv = 1
	for i in D.MAST_NEED.size():
		if pts >= int(D.MAST_NEED[i]):
			lv = i + 1
	return lv

func _mast_nx(ml: int, pts: int) -> int:
	var n: int = D.MAST_NEED.size()
	var top: int = int(D.MAST_NEED[-1])
	return int(D.MAST_NEED[mini(ml, n - 1)]) if ml < n else top + ((pts - top) / 10000 + 1) * 10000

func _mast_pv(ml: int, pts: int) -> int:
	var n: int = D.MAST_NEED.size()
	var top: int = int(D.MAST_NEED[-1])
	return int(D.MAST_NEED[ml - 1]) if ml < n else top + ((pts - top) / 10000) * 10000

# 숙련 단계 보상 글 (전설 스킨이 숙련 보상인 로봇은 그 스킨 이름도)
func mast_reward(ch: String, lv: int) -> String:
	var s: String = str(D.MAST_REWARD[mini(lv, D.MAST_REWARD.size()) - 1])
	for k in D.LEG_SKIN:
		if D.LEG_SKIN[k].only == ch and int(D.LEG_SKIN[k].get("mlv", 0)) == lv:
			s = "전설 「" + D.LEG_SKIN[k].n + "」 · " + s
	return s

func mast_lv(ch: String) -> int:
	if test_mast and inf_gold:
		return D.MAST_NEED.size()
	return mast_lv_of(mast_pts(ch))

func perm_lv(ch: String, k: String) -> int:
	var pm = REC.get("perm", {})
	if not (pm is Dictionary) or not pm.has(ch):
		return 0
	return int(pm[ch].get(k, 0))

func _now() -> float:
	return Time.get_unix_time_from_system()

func ws_cap() -> int:
	return 1 + (1 if REC.get("slot2", false) else 0) + (1 if REC.get("slot3", false) else 0)

func _ws() -> Dictionary:
	if not (REC.get("ws") is Dictionary):
		REC.ws = {"slots": [], "offer": [], "oslot": -1, "rolls": 0}
	return REC.ws

func ws_active() -> Array:
	var o: Array = []
	for sl in _ws().slots:
		if sl is Dictionary and float(sl.get("end", 0.0)) > _now():
			o.append(str(sl.id))
	return o

func ws_fx(id: String) -> Array:
	for a in D.WS_FX:
		if a[0] == id:
			return a
	return []

func _ws_roll() -> Array:
	var o: Array = []
	var pool: Array = D.WS_FX.duplicate()
	for k in 3:
		var tot = 0.0
		for a in pool:
			tot += float(D.WS_RAR[int(a[1])][2]) / float(pool.filter(func(q): return q[1] == a[1]).size())
		var x = randf() * tot
		var pick: Array = pool[0]
		for a in pool:
			x -= float(D.WS_RAR[int(a[1])][2]) / float(pool.filter(func(q): return q[1] == a[1]).size())
			if x <= 0.0:
				pick = a
				break
		o.append(pick[0])
		pool.erase(pick)
	return o

# 판 시작: 영구 강화 · 정비 효과
func _apply_meta() -> void:
	var ch: String = P.ch
	var hl = perm_lv(ch, "hp")
	if hl > 0:
		P.mh *= 1.0 + 0.03 * hl
		P.hp = P.mh
	for pk in D.PERM_DEF:
		if pk == "hp":
			continue
		var pl: int = perm_lv(ch, pk)
		if pl > 0:
			var pd: Array = D.PERM_DEF[pk]
			add_stat(pk, float(pd[2]) * pl / (100.0 if str(pd[3]) == "%" else 1.0))
	if tut or ext:
		return
	for id in ws_active():
		match id:
			"w_as": ST.aspd += 0.05
			"w_hp":
				P.mh *= 1.08
				P.hp = P.mh
			"w_spd": ST.spd += 0.05
			"w_xp": ST.xpm += 0.08
			"w_gold": gold += 100
			"w_regen": ST.regen += 1.5
			"w_ap": ST.ap += 0.08
			"w_ad": ST.ad += 0.08
			"w_cd": ST.cdm *= 0.94
			"w_rr": rerolls += 2
			"w_bot":
				var ks: Array = D.BOTS.keys()
				add_bot(ks[randi() % ks.size()])
			"w_gold1": P.gold1 = true
			"w_rev": P.wsrev = true

# 판 끝: 등급 · 숙련 · 결정 · 도전
func _meta_end() -> void:
	END = {}
	if tut or ext:
		return
	if P.get("skip", false):
		END = {"none": true, "skip": true}
		return
	if T < 1200.0:
		END = {"none": true}
		return
	var ch: String = P.ch
	var endless: bool = mode_min <= 0
	var tf: float = clampf(T / (2100.0 if endless else 1200.0), 0.0, 1.0)
	var kpm: float = kills / maxf(1.0, T / 60.0)
	var kf: float = clampf(kpm / 220.0, 0.0, 1.0)
	var rb: float = clampf(ovl / 4.0, 0.0, 1.0) if endless else (1.0 if res == "win" else (0.65 if res == "survive" else 0.0))
	var sc: float = 0.45 * tf + 0.2 * kf + 0.25 * rb + 0.1 * (int(AW.lv) / 3.0)
	var g: Array = D.GRADES[D.GRADES.size() - 1]
	for q in D.GRADES:
		if sc >= float(q[1]):
			g = q
			break
	var mp = int((100.0 + T / 60.0 * 25.0 + kills * 0.04 + (250.0 if res == "win" else (120.0 if res == "survive" else 0.0)) + ovl * 80.0) * float(g[2]) * (1.2 if daily else 1.0))
	var wsc: bool = ws_active().has("w_cry")
	var cg = int((T / 60.0 * 12.0 + kills / 40.0 + (200.0 if res == "win" else (100.0 if res == "survive" else 0.0)) + ovl * 60.0) * (1.3 if wsc else 1.0))
	var dbonus = 0
	var today = Time.get_date_string_from_system()
	if daily and res != "lose" and str(REC.get("daily_done", "")) != today:
		dbonus = 300
		REC.daily_done = today
		REC.daily_cnt = int(REC.get("daily_cnt", 0)) + 1
	var p0 = mast_pts(ch)
	var l0 = mast_lv_of(p0)
	var p1 = p0 + mp
	var l1 = mast_lv_of(p1)
	if not (REC.get("mast") is Dictionary):
		REC.mast = {}
	REC.mast[ch] = p1
	var rew: Array = []
	for lv in range(l0 + 1, l1 + 1):
		rew.append(ch + "|" + str(lv))
		match lv:
			2:
				cg += 300
			4:
				cg += 500
				REC.slot2 = true
			7:
				REC.slot3 = true
			8:
				cg += 1000
			9:
				cg += 1500
	var top: int = int(D.MAST_NEED[-1])
	if p1 >= top:
		var b0 = maxi(0, (p0 - top) / 10000)
		var b1 = (p1 - top) / 10000
		if b1 > b0:
			cg += 500 * (b1 - b0)
	add_cry(cg + dbonus)
	var bpx = int(T / 60.0 * 20.0 + kills / 25.0 + (300.0 if res == "win" else (150.0 if res == "survive" else 0.0)) + ovl * 50.0)
	var B = _bp()
	var bl0 = bp_lv()
	B.xp = int(B.xp) + bpx
	var st = REC.get("st", {})
	if not (st is Dictionary):
		st = {}
	st.runs = int(st.get("runs", 0)) + 1
	REC.st = st
	END = {"grade": g[0], "gcol": g[3], "mp": mp, "p0": p0, "p1": p1, "l0": l0, "l1": l1, "cry": cg + dbonus, "daily": dbonus, "rew": rew, "bpx": bpx, "bpl": bp_lv(), "bpl0": bl0}
	END.ach = _ach_check()
	END.ev = _ev_progress(res == "win" and mode_min == 20, int(AW.lv) >= 3)
	_save_rec()

func _ach_done(id: String) -> bool:
	var a = REC.get("ach", {})
	return a is Dictionary and a.has(id)

func _ach_check() -> Array:
	var got: Array = []
	if not (REC.get("ach") is Dictionary):
		REC.ach = {}
	var ok = {}
	ok["a_first"] = true
	ok["a_surv"] = mode_min > 0 and (res == "survive" or res == "win")
	ok["a_win"] = res == "win"
	ok["a_win_" + P.ch] = res == "win"
	ok["a_k1000"] = kills >= 1000
	ok["a_k3000"] = kills >= 3000
	ok["a_ovl1"] = ovl >= 1
	ok["a_ovl3"] = ovl >= 3
	ok["a_ovl5"] = ovl >= 5
	ok["a_awk3"] = int(AW.lv) >= 3
	ok["a_s"] = not END.is_empty() and str(END.get("grade", "D")).begins_with("S")
	ok["a_sh_c100"] = int(P.get("sh_cmax", 0)) >= 100
	ok["a_en_t4"] = int(P.get("tur_max", 0)) >= 4
	ok["a_gv_30"] = int(P.get("hole_max", 0)) >= 30
	return _ach_apply(ok)

func _ach_apply(ok: Dictionary) -> Array:
	var got: Array = []
	if not (REC.get("ach") is Dictionary):
		REC.ach = {}
	var mx = 1
	for ch in D.CHAR_ORDER:
		mx = maxi(mx, mast_lv(ch))
	ok["a_mast4"] = mx >= 4
	ok["a_mast7"] = mx >= 7
	ok["a_mast9"] = mx >= 9
	ok["a_daily3"] = int(REC.get("daily_cnt", 0)) >= 3
	ok["a_box5"] = int(REC.get("st", {}).get("boxes", 0)) >= 5 if REC.get("st") is Dictionary else false
	ok["a_skin3"] = (REC.get("own_skin", []) as Array).size() >= 3
	for a in D.ACH:
		if bool(ok.get(a[0], false)) and not REC.ach.has(a[0]):
			REC.ach[a[0]] = true
			add_cry(int(a[3]))
			got.append(a[1] + "  +" + str(a[3]))
	return got

# 일일 도전: 날짜로 정해지는 로봇 · 테마 · 저주
func daily_spec() -> Dictionary:
	var ds = Time.get_date_string_from_system()
	var h = absi(ds.hash())
	var ths: Array = [""] + D.THEMES.keys()
	return {"ch": D.CHAR_ORDER[h % D.CHAR_ORDER.size()], "th": ths[(h / 7) % ths.size()], "cu": D.DAILY_CURSE[(h / 131) % D.DAILY_CURSE.size()], "date": ds}

func _daily_start() -> void:
	var dsp = daily_spec()
	theme_keep = theme_id
	theme_id = dsp.th
	mode_min = 20
	sel_char = dsp.ch
	_lumi_for_char()
	start(dsp.ch)
	daily = true
	CU[dsp.cu] = true
	if dsp.cu == "C_heal":
		ST.heal *= 0.5
	msg("일일 도전 시작 · 저주 " + _curse_name(dsp.cu))

func _curse_name(id: String) -> String:
	for a in D.CURSES:
		if a[0] == id:
			return a[1] + " (" + a[2] + ")"
	return id

func _daily_restore() -> void:
	if daily:
		theme_id = theme_keep
		daily = false

# ═════════ 튜토리얼 (처음 켜면 한 번) ═════════
const TUT_TXT = ["움직여 봐!  " , "가까이 가면 알아서 공격해. 적을 다 쓸어버려", "레벨 업! 증강 카드 하나 골라", "오른쪽 위 상점에서 템 하나 사봐", "외계 기지 수호자 등장! 화살표 따라가서 잡아", "튜토리얼 완료!  크로마 결정 +200"]

func _tut_start() -> void:
	sel_char = "guard"
	mode_min = 20
	_lumi_for_char()
	start("guard")
	tut = true
	tut_step = 0
	tut_t = 0.0
	tut_d = 0.0
	E.clear()
	msg_t = 0.0

func _tut_tick(dt: float) -> void:
	tut_t += dt
	match tut_step:
		0:
			tut_d += mv.length() * max_speed() * dt
			if tut_d > 260.0:
				tut_step = 1
				for i in 6:
					var e = _mk_enemy("grunt", P.p + Vector2.from_angle(i * TAU / 6.0) * 330.0)
					e.sp *= 0.5
					e.dmg *= 0.3
					E.append(e)
		1:
			if E.is_empty():
				tut_step = 2
				pend = 1
		2:
			if taken.size() > 0 and cards.is_empty():
				tut_step = 3
				gold += 300
		3:
			if INV.size() > 0:
				tut_step = 4
				var b = _mk_enemy("boss", P.p + Vector2(700, -200))
				b.hp = 900.0
				b.mh = 900.0
				b.dmg *= 0.2
				b.sp *= 0.6
				b.scd = 99.0
				E.append(b)
				_sfx("boss", -2.0)
		4:
			if not E.any(func(q): return q.t == "boss"):
				tut_step = 5
				tut_t = 0.0
				banner = {"s": "튜토리얼 완료", "sub": "크로마 결정 +200", "t0": T, "c": "#ffd76a"}
				_sfx("win", -2.0)
		5:
			if tut_t > 3.2:
				_tut_finish()

func _tut_finish() -> void:
	tut = false
	if not REC.get("tut_done", false):
		REC.tut_done = true
		add_cry(200)
	_save_rec()
	scene = "lobby"
	lpage = "main"
	paused = false
	shop_open = false
	cards = []

func _tut_ui(vs: Vector2) -> void:
	var st: String = TUT_TXT[mini(tut_step, 5)]
	if tut_step == 0:
		st += ("화면을 끌어서 움직여" if touch_ui else "WASD나 방향키로 움직여")
	elif tut_step == 1:
		st += "  (" + str(6 - E.size()) + " / 6)"
	var r = Rect2(vs.x / 2.0 - 360, 118, 720, 56)
	var pu = 0.5 + 0.5 * sin(Time.get_ticks_msec() * 0.005)
	box(r, Color(0.04, 0.06, 0.1, 0.92), Color(Color("#ffd76a"), 0.5 + 0.5 * pu), 2.0, 12.0)
	txc("튜토리얼  " + str(mini(tut_step + 1, 5)) + " / 5", r.position.x + 70, r.position.y + 34, 13, Color("#ffd76a"), F())
	txc(st, r.get_center().x + 50, r.position.y + 35, 17, Color.WHITE, F())
	if tut_step == 3 and not shop_open:
		var sp = Vector2(vs.x - 132, 76 + 8.0 * sin(Time.get_ticks_msec() * 0.008))
		draw_colored_polygon(PackedVector2Array([sp, sp + Vector2(-12, 18), sp + Vector2(12, 18)]), Color("#ffd76a"))
	button(Rect2(20, vs.y - 150, 120, 38), "tut_skip", "건너뛰기", false, 15)

# ═════════ 각성 ═════════
func _awake_add(n: int) -> void:
	AW.pts = int(AW.pts) + n
	var need: Array = D.AWAKE_NEED
	while int(AW.lv) < 3 and int(AW.pts) >= int(need[int(AW.lv)]):
		AW.lv = int(AW.lv) + 1
		_awake_on(int(AW.lv))

func awk(n: int) -> bool:
	return int(AW.lv) >= n

func _awake_on(n: int) -> void:
	var a: Array = D.AWAKE[P.ch][n - 1]
	match P.ch + str(n):
		"runner1": pass
		"miner1": pass
		"medic1": ST.heal *= 1.3
	shake = maxf(shake, 0.5)
	FX.append({"k": "ring", "p": P.p, "t": 0.9, "r": 320.0, "c": Color(D.CHARS[P.ch].col)})
	FX.append({"k": "pillar", "p": P.p, "t": 1.2, "c": Color(D.CHARS[P.ch].col)})
	banner = {"s": "각성 " + ["I", "II", "III"][clampi(n - 1, 0, 2)], "sub": a[0], "t0": T, "c": D.CHARS[P.ch].col}
	_sfx("awaken", -2.0)
	_vib(180)

# ═════════ 사용 아이템 ═════════
var ACT_T = {}      # 남은 쿨타임
var tslow_t = 0.0

func act_list() -> Array:
	return INV.keys().filter(func(k): return _is_act(k))

func act_cd(id: String) -> float:
	return float(D.ITEMS[id].cd) * cd_mul()

# 사용형 아이템 피해: 공격력/마법력 중 높은 쪽 % + 적 최대 체력 % (엘리트 절반 · 수호자 1/4)
func act_dmg(e: Dictionary, mul: float, pct: float) -> float:
	var bm: float = 0.25 if (e.t == "boss" or e.get("fin", false)) else (0.5 if e.t == "elite" else 1.0)
	return 40.0 * maxf(dmg_ad(), dmg_ap()) * mul + float(e.mh) * pct * bm

func use_act(i: int) -> void:
	var L = act_list()
	if i >= L.size() or scene != "game" or P.hp <= 0:
		return
	var id: String = L[i]
	if float(ACT_T.get(id, 0.0)) > 0.0:
		return
	var it: Dictionary = D.ITEMS[id]
	if id == "acp_proc" and P.get("proc_used", false):
		return
	ACT_T[id] = act_cd(id)
	var col = Color(it.col)
	match id:
		"ac_heal", "acp_heal":
			heal(P.mh * (0.35 if id == "ac_heal" else 0.15))
			if id == "ac_heal":
				P.shd = float(P.get("shd", 0.0)) + P.mh * 0.15
			FX.append({"k": "ring", "p": P.p, "t": 0.6, "r": 120.0, "c": col})
			_sfx("levelup", -6.0)
		"ac_emp", "acp_emp":
			var big: bool = id == "ac_emp"
			var rr: float = 340.0 if big else 200.0
			FX.append({"k": "ring", "p": P.p, "t": 0.6, "r": rr, "c": col})
			for q in near(P.p, rr):
				q.stun = maxf(float(q.get("stun", 0.0)), (2.0 if big else 1.0) * (0.3 if q.t == "boss" else 1.0))
				_shock(q)
				hurt(q, act_dmg(q, 1.5 if big else 0.6, 0.05 if big else 0.0), "syn")
			_sfx("zap", -2.0)
			_sfx("stun", -4.0)
		"ac_blink", "acp_blink":
			var dir: Vector2 = mv.normalized() if mv.length() > 0.1 else face
			FX.append({"k": "ring", "p": P.p, "t": 0.35, "r": 50.0, "c": col})
			P.p += dir * (320.0 if id == "ac_blink" else 180.0)
			P.inv = maxf(float(P.get("inv", 0.0)), 0.6)
			FX.append({"k": "ring", "p": P.p, "t": 0.45, "r": 110.0 if id == "ac_blink" else 60.0, "c": col})
			if id == "ac_blink":
				for q in near(P.p, 110.0):
					hurt(q, act_dmg(q, 1.0, 0.03), "syn")
					q.kb = ((q.p as Vector2) - P.p).normalized() * 380.0
			_sfx("pick", -4.0)
		"ac_time":
			tslow_t = 6.0
			FX.append({"k": "ring", "p": P.p, "t": 0.9, "r": 1200.0, "c": col})
			_sfx("freeze", -2.0)
		"acp_time":
			FX.append({"k": "ring", "p": P.p, "t": 0.6, "r": 260.0, "c": col})
			for q in near(P.p, 260.0):
				q.slow = maxf(q.slow, 2.5)
			_sfx("freeze", -6.0)
		"ac_proc", "acp_proc":
			P.stasis = 2.5 if id == "ac_proc" else 1.5
			if id == "acp_proc":
				P.proc_used = true
				cdreg("acp_proc", 1e9)
			P.inv = maxf(float(P.get("inv", 0.0)), float(P.stasis))
			FX.append({"k": "ring", "p": P.p, "t": 0.5, "r": 90.0, "c": col})
			_sfx("freeze", -4.0, 0.7)
		"ac_bomb", "acp_bomb":
			var big2: bool = id == "ac_bomb"
			var L2 = near(P.p, 700.0)
			L2.shuffle()
			for k in mini(14 if big2 else 4, L2.size()):
				FX.append({"k": "ring", "p": L2[k].p, "t": 0.4, "r": 70.0 if big2 else 50.0, "c": col})
				FX.append({"k": "strike", "p": L2[k].p, "t": 0.35})
				hurt(L2[k], act_dmg(L2[k], 2.5 if big2 else 1.0, 0.10 if big2 else 0.04), "syn")
			shake = maxf(shake, 0.4 if big2 else 0.15)
			_sfx("boss", -10.0)
	_vib(40)

# HUD: 사용 아이템 버튼 (Q · E)
func _item_tip(id: String, r: Rect2, vs: Vector2) -> void:
	var it: Dictionary = D.ITEMS[id]
	var lv: int = int(INV.get(id, 1))
	var keep = shop_sel
	shop_sel = id
	var ds = _item_desc(id, lv)
	shop_sel = keep
	var w = 300.0
	var tr := Rect2(minf(r.position.x - 40.0, vs.x - w - 8.0), r.position.y - 182.0, w, 172)
	box(tr, Color("#0b1118", 0.97), Color(it.col), 2.0, 10.0)
	tx(it.n, tr.position + Vector2(12, 24), 15, Color(it.col))
	wtxt(FM(), tr.position.x + 12, tr.position.y + 48, ds, w - 24.0, 13, 7, Color(1, 1, 1, 0.9), HORIZONTAL_ALIGNMENT_LEFT)

func _act_ui(vs: Vector2) -> void:
	var L = act_list()
	var mp3 = get_viewport().get_mouse_position()
	for i in L.size():
		var id: String = L[i]
		var c = Vector2(vs.x - 60 - (L.size() - 1 - i) * 82, vs.y - 158)
		var rad = 34.0 if touch_ui else 28.0
		var it: Dictionary = D.ITEMS[id]
		var left: float = float(ACT_T.get(id, 0.0))
		btns.append([Rect2(c - Vector2(rad, rad), Vector2(rad, rad) * 2.0), "act_" + str(i)])
		draw_circle(c, rad + 3.0, Color(0, 0, 0, 0.55))
		draw_circle(c, rad, Color(Color(it.col).darkened(0.75), 0.95))
		item_icon(c, id, rad / 15.0)
		if left > 0.0:
			var fr = left / act_cd(id)
			var poly = PackedVector2Array([c])
			for k in 25:
				poly.append(c + Vector2.from_angle(-PI / 2.0 + TAU * fr * k / 24.0) * rad)
			if poly.size() >= 3:
				draw_colored_polygon(poly, Color(0, 0, 0, 0.6))
			txc(str(int(ceil(left))), c.x, c.y + 8, 20, Color.WHITE, FT())
		else:
			draw_arc(c, rad, 0, TAU, 32, Color(it.col), 2.5, true)
		if not touch_ui:
			var kb = Vector2(c.x, c.y + rad + 2)
			draw_circle(kb, 10.0, Color(0.03, 0.05, 0.08, 0.95))
			draw_arc(kb, 10.0, 0, TAU, 20, Color(it.col, 0.8), 1.5, true)
			txc(["Q", "E"][i], kb.x, kb.y + 5, 13, Color.WHITE, F())
			if c.distance_to(mp3) < rad:
				_item_tip(id, Rect2(c - Vector2(rad, rad), Vector2(rad, rad) * 2.0), vs)

# ═════════ 상태 이상: 감전 · 기절 · 얼음 · 화상 ═════════
func _shock(e) -> void:
	if e == null:
		return
	e.shk = 0.7
	_sfx("zap", -9.0, 0.09)

# 적이 많을 때 쓰는 공 모양 그림 (회색 · 색은 modulate로) · 원 여러 번 대신 그림 한 장
var lod_tex: ImageTexture = null
var eye_tex: ImageTexture = null
func _mk_lod_tex() -> void:
	var N := 64
	var im := Image.create(N, N, false, Image.FORMAT_RGBA8)
	var c := Vector2(N / 2.0, N / 2.0)
	for y in N:
		for x in N:
			var p := Vector2(x + 0.5, y + 0.5)
			var d: float = p.distance_to(c) / (N / 2.0)
			if d > 1.0:
				im.set_pixel(x, y, Color(0, 0, 0, 0))
				continue
			var a: float = clampf((1.0 - d) * N * 0.5, 0.0, 1.0)
			var hl: float = p.distance_to(c + Vector2(-0.15, -0.18) * N * 0.5) / (N * 0.5 * 0.7)
			var v: float = 0.75 if hl > 1.0 else 1.0
			if hl <= 1.0 and hl > 0.9:
				v = 0.75 + 0.25 * (1.0 - hl) / 0.1
			im.set_pixel(x, y, Color(v, v, v, a))
	lod_tex = ImageTexture.create_from_image(im)
	var M := 16
	var ie := Image.create(M, M, false, Image.FORMAT_RGBA8)
	for y in M:
		for x in M:
			var d2: float = Vector2(x + 0.5, y + 0.5).distance_to(Vector2(M / 2.0, M / 2.0)) / (M / 2.0)
			ie.set_pixel(x, y, Color(1, 1, 1, clampf((1.0 - d2) * M * 0.5, 0.0, 1.0)))
	eye_tex = ImageTexture.create_from_image(ie)

func _status_fx(e: Dictionary, p: Vector2, r: float, t: float, lod: bool) -> void:
	var sid: int = int(e.id)
	if float(e.get("shk", 0.0)) > 0.0:
		var k: float = minf(1.0, float(e.shk) / 0.7)
		if int(t * 20.0 + sid) % 3 == 0:
			draw_circle(p, r * 1.1, Color(1.0, 0.95, 0.45, 0.22 * k))
		var n = 2 if lod else 4
		for j in n:
			var a0 = float((int(t * 30.0) * 13 + sid * 7 + j * 41) % 628) / 100.0
			var q = p + Vector2.from_angle(a0) * r * 0.9
			var zz = PackedVector2Array([q])
			for m in 3:
				q += Vector2.from_angle(a0 + (float((sid + m * 5 + int(t * 30.0)) % 5) - 2.0) * 0.7) * r * 0.35
				zz.append(q)
			draw_polyline(zz, Color(1.0, 0.9, 0.3, 0.5 * k), 5.0 if not lod else 3.0)
			draw_polyline(zz, Color(1.0, 1.0, 0.85, k), 2.0 if not lod else 1.5)
	if float(e.get("stun", 0.0)) > 0.0:
		var hy = p + Vector2(0, -r - 20.0)
		if not lod:
			draw_arc(hy, maxf(14.0, r * 0.7), 0, TAU, 24, Color(1.0, 0.95, 0.6, 0.35), 1.5)
		for j in (2 if lod else 3):
			var a = t * 6.0 + j * TAU / 3.0
			var sp = hy + Vector2(cos(a) * maxf(14.0, r * 0.7), sin(a) * 5.0)
			var sz = 7.0 if not lod else 5.0
			draw_colored_polygon(PackedVector2Array([sp + Vector2(0, -sz), sp + Vector2(sz * 0.3, -sz * 0.3), sp + Vector2(sz, 0), sp + Vector2(sz * 0.3, sz * 0.3), sp + Vector2(0, sz), sp + Vector2(-sz * 0.3, sz * 0.3), sp + Vector2(-sz, 0), sp + Vector2(-sz * 0.3, -sz * 0.3)]), Color("#ffe14a"))
	if e.frz > 0.0 and not lod:
		for j in 4:
			var a = j * TAU / 4.0 + 0.4
			var c = p + Vector2.from_angle(a) * r * 0.85
			draw_colored_polygon(PackedVector2Array([c + Vector2.from_angle(a) * r * 0.45, c + Vector2.from_angle(a + 1.9) * r * 0.2, c + Vector2.from_angle(a - 1.9) * r * 0.2]), Color(0.85, 0.97, 1.0, 0.85))
	if e.burn > 0.0 and not lod:
		for j in 3:
			var fx = p + Vector2((j - 1) * r * 0.5, -r * 0.3)
			var fh = r * (0.8 + 0.35 * sin(t * 12.0 + j * 2.0 + sid))
			draw_colored_polygon(PackedVector2Array([fx + Vector2(-r * 0.25, 0), fx + Vector2(0, -fh), fx + Vector2(r * 0.25, 0)]), Color(1.0, 0.45, 0.1, 0.85))
			draw_colored_polygon(PackedVector2Array([fx + Vector2(-r * 0.12, 0), fx + Vector2(0, -fh * 0.55), fx + Vector2(r * 0.12, 0)]), Color(1.0, 0.9, 0.4, 0.9))

# 폭탄 돌 폭발: 섬광 → 충격파 → 돌 파편이 튀었다 떨어짐 → 흙먼지
func _rockboom_draw(f: Dictionary) -> void:
	var q: float = 1.0 - f.t / 0.6
	var p: Vector2 = f.p
	var r: float = f.r
	# 흙먼지 (천천히 퍼지며 옅어짐)
	for i in 7:
		var da: float = f.a + i * TAU / 7.0
		var dp: Vector2 = p + Vector2.from_angle(da) * r * (0.25 + 0.55 * sqrt(q)) + Vector2(0, -8.0 * q)
		draw_circle(dp, r * (0.18 + 0.22 * q), Color(0.5, 0.43, 0.36, 0.32 * minf(1.0, q * 4.0) * (1.0 - q)))
	# 불꽃 핵
	if q < 0.45:
		var k: float = q / 0.45
		draw_circle(p, r * (0.3 + 0.5 * k), Color(1.0, 0.42, 0.1, 0.55 * (1.0 - k)))
		draw_circle(p, r * (0.2 + 0.3 * k), Color(1.0, 0.72, 0.2, 0.8 * (1.0 - k)))
		draw_circle(p, r * (0.1 + 0.15 * k), Color(1.0, 0.97, 0.75, 0.95 * (1.0 - k)))
	# 충격파
	draw_arc(p, r * (0.3 + 0.75 * q), 0, TAU, 40, Color(1.0, 0.65, 0.25, 0.85 * (1.0 - q)), 4.0 * (1.0 - q) + 1.0, true)
	# 돌 파편 (포물선)
	for i in 8:
		var da2: float = f.a + i * TAU / 8.0 + 0.2 * sin(i * 3.1)
		var sp: float = r * (0.9 + 0.5 * fmod(i * 0.618, 1.0))
		var dp2: Vector2 = p + Vector2.from_angle(da2) * sp * q + Vector2(0, -50.0 * q + 90.0 * q * q)
		var rs: float = 5.5 + 3.5 * fmod(i * 0.37, 1.0)
		var rot: float = q * 9.0 + i
		var pts = PackedVector2Array()
		for k2 in 5:
			pts.append(dp2 + Vector2.from_angle(rot + k2 * TAU / 5.0) * rs * (1.0 if k2 % 2 == 0 else 0.7))
		var pts2 = PackedVector2Array()
		for pp2 in pts:
			pts2.append(dp2 + (pp2 - dp2) * 1.35)
		draw_colored_polygon(pts2, Color(0.08, 0.06, 0.05, 1.0 - q * 0.6))
		draw_colored_polygon(pts, Color(0.62, 0.5, 0.4, 1.0 - q * 0.6))
		if q < 0.5:
			draw_circle(dp2, rs * 0.45, Color(1.0, 0.6, 0.2, 0.8 * (1.0 - q * 2.0)))
	# 첫 순간 섬광
	if q < 0.12:
		draw_circle(p, r * 0.9, Color(1, 1, 0.92, 0.55 * (1.0 - q / 0.12)))

# 스킨 처치 효과: 스킨 탄환 모양에 맞춘 사라짐
func _skd_draw(f: Dictionary) -> void:
	var q: float = 1.0 - f.t / 0.5
	var p: Vector2 = f.p
	var r: float = f.r
	var c: Color = f.c
	var c2: Color = f.c2
	var al: float = 1.0 - q
	match f.s:
		"coin":
			for k in 7:
				var ang: float = f.a + k * TAU / 7.0
				var pp: Vector2 = p + Vector2.from_angle(ang) * r * 1.8 * q + Vector2(0, -24.0 * sin(q * PI))
				draw_set_transform_matrix(bx * Transform2D(0.0, Vector2(absf(cos(q * 9.0 + k)) * 0.8 + 0.2, 1.0), 0.0, pp))
				draw_circle(Vector2.ZERO, 3.6, Color(c, al))
				draw_arc(Vector2.ZERO, 3.6, 0, TAU, 10, Color(0.55, 0.4, 0.1, al), 1.0, true)
				draw_set_transform_matrix(bx)
		"pixel":
			for k in 12:
				var ang: float = f.a + k * 2.399
				var pp: Vector2 = p + Vector2(cos(ang) * r * (0.3 + 0.05 * k), sin(ang) * r * 0.6) * (1.0 + q * 1.6) + Vector2(0, -36.0 * q * (0.5 + 0.05 * k))
				var sz: float = 5.0 * al + 1.0
				draw_rect(Rect2(pp - Vector2(sz, sz) / 2.0, Vector2(sz, sz)), Color(c if k % 3 else c2, al))
			draw_rect(Rect2(p.x - r * (1.0 + q), p.y - 1.5, r * 2.0 * (1.0 + q), 3.0), Color(1, 1, 1, al * 0.8))
		"dust":
			_sh_dust(p, r * (1.0 + q * 1.2), al)
			for k in 4:
				draw_line(p, p + Vector2.from_angle(f.a + k * TAU / 4.0) * r * (0.6 + q), Color(c2, al * 0.7), 1.5)
		"star":
			var pts = PackedVector2Array()
			var rr: float = r * (0.6 + 1.2 * q)
			for i in 10:
				pts.append(p + Vector2.from_angle(f.a + q * 2.0 + i * PI / 5.0) * rr * (1.0 if i % 2 == 0 else 0.42))
			draw_colored_polygon(pts, Color(c2, al * 0.8))
			for i in 5:
				draw_circle(p + Vector2.from_angle(f.a + i * TAU / 5.0) * r * 2.2 * q, 2.0, Color(c, al))
		"petal", "seed":
			for i in 6:
				var ang: float = f.a + i * TAU / 6.0 + q * 1.5
				var pp: Vector2 = p + Vector2.from_angle(ang) * r * 2.0 * q + Vector2(0, q * q * 18.0)
				draw_set_transform_matrix(bx * Transform2D(ang + q * 4.0, Vector2(1.0, 0.55), 0.0, pp))
				draw_circle(Vector2.ZERO, 4.5, Color(c2 if i % 2 == 0 else c, al))
				draw_set_transform_matrix(bx)
		"bolt":
			for i in 3:
				var ang: float = f.a + i * TAU / 3.0
				var pts = PackedVector2Array([p])
				for k in 4:
					pts.append(p + Vector2.from_angle(ang + (0.4 if k % 2 == 0 else -0.4)) * r * (0.6 + 0.6 * k) * (0.5 + q))
				draw_polyline(pts, Color(c2, al), 2.0)
			draw_circle(p, r * 0.6 * al, Color(c, al * 0.8))
		"spirit":
			for k in 2:
				var sa2: float = f.a + k * PI / 2.0 + 0.4
				var d1: Vector2 = Vector2.from_angle(sa2) * r * (1.6 + q * 0.8)
				draw_line(p - d1, p + d1, Color("#ff4a5a" if k == 0 else "#7ac8ff", al), 4.0 * al + 1.0)
				draw_line(p - d1 * 0.8, p + d1 * 0.8, Color(1, 1, 1, al), 1.4)
			draw_circle(p + Vector2(0, -q * 30.0), r * 0.5 * al + 1.0, Color(0.6, 0.8, 1.0, al * 0.5))
		"moon":
			draw_arc(p, r * (0.8 + q), f.a, f.a + PI * 1.3, 18, Color(0.85, 0.9, 1.0, al), 3.0, true)
			for i in 5:
				draw_circle(p + Vector2.from_angle(f.a + i * TAU / 5.0) * r * 1.8 * q, 1.6, Color(1, 1, 1, al))
		"nugget", "gemshard":
			var cols: Array = [Color("#ffd040"), Color("#fff4c0")] if f.s == "nugget" else [Color("#ff3a7a"), Color("#3ad8ff"), Color("#5aff9a")]
			for i in 7:
				var ang: float = f.a + i * TAU / 7.0
				var sp: Vector2 = p + Vector2.from_angle(ang) * r * 1.8 * q + Vector2(0, q * q * 24.0)
				var d0: Vector2 = Vector2.from_angle(ang + q * 6.0)
				draw_colored_polygon(PackedVector2Array([sp + d0 * 4.0, sp + d0.orthogonal() * 3.0, sp - d0 * 3.0, sp - d0.orthogonal() * 3.0]), Color(cols[i % cols.size()], al))
			for i in 3:
				var sp2: Vector2 = p + Vector2.from_angle(f.a * 2.0 + i * 2.1) * r * (0.6 + q)
				draw_line(sp2 - Vector2(4, 0) * al, sp2 + Vector2(4, 0) * al, Color(1, 1, 1, al), 1.2)
				draw_line(sp2 - Vector2(0, 4) * al, sp2 + Vector2(0, 4) * al, Color(1, 1, 1, al), 1.2)
		"rain":
			for k in 3:
				draw_arc(p, r * (0.5 + q * 1.6) * (1.0 - k * 0.25), 0, TAU, 24, Color(0.6, 0.88, 1.0, al * (0.8 - k * 0.2)), 2.0, true)
			for i in 5:
				draw_colored_polygon(_rot_ell(p + Vector2.from_angle(f.a + i * TAU / 5.0) * r * 1.6 * q, 3.5, 1.6, f.a + i * TAU / 5.0), Color(0.4, 0.8, 0.5, al))
		"rune":
			var rr2: float = r * (1.0 + q * 0.8)
			draw_arc(p, rr2, 0, TAU, 28, Color(0.5, 0.8, 1.0, al), 2.0, true)
			var tri = PackedVector2Array()
			for j in 4:
				tri.append(p + Vector2.from_angle(f.a + q * 2.0 + j * TAU / 3.0) * rr2 * 0.9)
			draw_polyline(tri, Color(0.7, 0.9, 1.0, al), 1.6)
			draw_circle(p, r * 0.4 * al + 1.0, Color(0.4, 0.6, 1.0, al * 0.6))
		"rmis":
			draw_circle(p, r * (0.6 + 1.2 * q), Color(1.0, 0.6, 0.2, al * 0.5))
			draw_circle(p, r * (0.4 + 0.6 * q), Color(1.0, 0.95, 0.7, al * 0.7))
			for i in 6:
				draw_circle(p + Vector2.from_angle(f.a + i * TAU / 6.0) * r * 1.6 * q + Vector2(0, -q * 14.0), 3.0 + 4.0 * q, Color(0.5, 0.5, 0.55, al * 0.45))
		"holy":
			draw_rect(Rect2(p.x - r * 0.35 * al, p.y - 120.0 * q, r * 0.7 * al, 120.0 * q + 4.0), Color(c2, 0.45 * al))
			draw_line(p + Vector2(0, -r * 1.4), p + Vector2(0, r * 1.4), Color(c, al), 3.0)
			draw_line(p + Vector2(-r, -r * 0.4), p + Vector2(r, -r * 0.4), Color(c, al), 3.0)
		"ghost", "wisp":
			var gp: Vector2 = p + Vector2(sin(q * 9.0) * 5.0, -q * 46.0)
			draw_circle(gp, r * 0.7, Color(c, al * 0.75))
			draw_circle(gp + Vector2(-3, -2), 1.6, Color(0, 0, 0, al))
			draw_circle(gp + Vector2(3, -2), 1.6, Color(0, 0, 0, al))
			draw_circle(p, r * (1.0 + q), Color(c2, al * 0.25))
		"fire", "dragon":
			for i in 8:
				var h: float = fmod(float(i) * 0.618, 1.0)
				var ep: Vector2 = p + Vector2((h - 0.5) * r * 2.4, -q * (20.0 + 40.0 * h))
				draw_circle(ep, 3.5 * al + 1.0, Color(c2 if i % 2 else c, al))
			draw_circle(p, r * (0.8 + 0.8 * q), Color(c2, al * 0.3))
		"ice", "snowball":
			for i in 6:
				var ang: float = f.a + i * TAU / 6.0
				var d0: Vector2 = Vector2.from_angle(ang)
				var sp: Vector2 = p + d0 * r * 2.2 * q
				draw_colored_polygon(PackedVector2Array([sp + d0 * 7.0, sp + d0.orthogonal() * 2.5, sp - d0 * 3.0, sp - d0.orthogonal() * 2.5]), Color(c2 if i % 2 else c, al))
		"void":
			draw_circle(p, r * 1.6 * (1.0 - q * 0.8), Color(0.05, 0.0, 0.1, al * 0.6))
			draw_arc(p, r * 2.2 * (1.0 - q), 0, TAU, 24, Color(c2, al), 2.0, true)
		"gear":
			var gpts = PackedVector2Array()
			for i in 16:
				gpts.append(p + Vector2.from_angle(f.a + q * 5.0 + i * TAU / 16.0) * r * (1.0 + 0.6 * q) * (1.0 if i % 2 == 0 else 0.78))
			gpts.append(gpts[0])
			draw_polyline(gpts, Color(c2, al), 2.0)
		_:
			for i in 7:
				var ang: float = f.a + i * TAU / 7.0
				var d0: Vector2 = Vector2.from_angle(ang)
				var sp: Vector2 = p + d0 * r * 2.0 * q
				draw_colored_polygon(PackedVector2Array([sp + d0 * 5.0, sp + d0.orthogonal() * 3.0, sp - d0.orthogonal() * 3.0]), Color(c2 if i % 2 else c, al))
			draw_arc(p, r * (1.0 + 1.4 * q), 0, TAU, 20, Color(c, al * 0.7), 2.0, true)

# 전설 스킨: 평타마다 전용 소리
const LG_SFX := {"lg_yone": "lg_slash", "lg_mine": "lg_clink", "lg_rain": "lg_chime", "lg_moon": "lg_twang", "lg_blade": "lg_ting", "lg_stealth": "lg_pew", "lg_bolt": "lg_spark",
	"lg_lava": "lg_boom", "lg_gem": "lg_clink", "lg_petal": "lg_chime", "lg_dragon": "lg_boom", "lg_alch": "lg_chime", "lg_neon": "lg_neon", "lg_west": "lg_knife", "lg_mech": "lg_whirr", "lg_pirate": "lg_clang", "lg_star": "lg_twinkle", "lg_clock": "lg_tick"}
func _atk_sfx() -> void:
	lg_atk_ms = Time.get_ticks_msec()
	if LG_SFX.has(skin_id) and str(D.LEG_SKIN.get(skin_id, {}).get("only", "")) == P.ch:
		_sfx(LG_SFX[skin_id], -12.0 if P.ch == "runner" else -9.0, (0.32 if skin_id == "lg_stealth" else 0.22) if P.ch == "runner" else 0.09)
	elif P.ch in ["shadow", "eng", "grav"]:
		_sfx({"shadow": "sh_slash", "eng": "en_throw", "grav": "gv_orb"}[P.ch], -11.0, 0.12)

# ═════════ 진동 (폰) ═════════
func _vib(ms: int) -> void:
	if vib_on and touch_ui and not selftest:
		Input.vibrate_handheld(ms)

# 테스트: 시간 +5분
func _skip5() -> void:
	P.skip = true
	T += 300.0
	next_elite = maxf(next_elite, te())
	if mode_min > 0 and T >= win_t() - 60.0:
		T = win_t() - 60.5
	msg("테스트: 시간 +5분")

# ═════════ 소리 ═════════
func _audio_init() -> void:
	mus_a = AudioStreamPlayer.new()
	mus_b = AudioStreamPlayer.new()
	add_child(mus_a)
	add_child(mus_b)
	for i in 10:
		var sp = AudioStreamPlayer.new()
		add_child(sp)
		sfx_p.append(sp)
	for n in ["hit", "kill", "levelup", "pick", "click", "coin", "hurt", "boss", "awaken", "ovl", "win", "lose", "mine", "zap", "stun", "freeze", "burn", "lg_slash", "lg_whoosh", "lg_clink", "lg_chime", "lg_boom", "lg_zap", "lg_twang", "lg_ting", "lg_pew", "lg_spark", "lg_neon", "lg_glitch", "lg_knife", "lg_bang", "lg_whirr", "lg_clang", "lg_twinkle", "lg_tick", "sh_slash", "en_throw", "gv_orb"]:
		var st = load("res://sounds/" + n + ".wav")
		if st != null:
			SFX[n] = st

func _mus_stream(n: String):
	if MUS.has(n):
		return MUS[n]
	var st = load("res://music/" + n + ".ogg")
	if st != null:
		st.loop = n != "intro"
	MUS[n] = st
	return st

func _music_want() -> String:
	if scene == "lobby":
		if lpage == "theme":
			return str(D.BGM.get(theme_id, "kroma"))
		return "intro" if lpage == "intro" else "lobby"
	if scene == "end":
		return "lobby"
	if fin_on:
		return "final"
	if ovl > 0:
		return "overload"
	return str(D.BGM.get(theme_id, "kroma"))

func _music_tick(dt: float) -> void:
	if mus_a == null:
		return
	var want = _music_want()
	if want != mus_cur:
		var st = _mus_stream(want)
		var t = mus_a
		mus_a = mus_b
		mus_b = t
		mus_a.stream = st
		mus_a.volume_db = -40.0
		if st != null:
			mus_a.play()
		mus_cur = want
		mus_fade = 0.0
	mus_fade = minf(1.0, mus_fade + dt / (0.4 if mus_cur in ["final", "overload"] else 1.2))
	var base: float = float(D.BGM_DB.get(mus_cur, 0.0)) + linear_to_db(maxf(0.0001, vol_m)) - 4.0
	mus_a.volume_db = lerpf(-40.0, base, mus_fade) if vol_m > 0.001 else -80.0
	if mus_b.playing:
		mus_b.volume_db = lerpf(mus_b.volume_db, -60.0, minf(1.0, dt * 3.0))
		if mus_b.volume_db < -55.0:
			mus_b.stop()

func _sfx(n: String, db: float = 0.0, gap: float = 0.0) -> void:
	if vol_s <= 0.001 or not SFX.has(n) or ext:
		return
	var now = Time.get_ticks_msec() * 0.001
	if gap > 0.0 and now - float(sfx_t.get(n, -9.0)) < gap:
		return
	sfx_t[n] = now
	for sp in sfx_p:
		if not sp.playing:
			sp.stream = SFX[n]
			sp.volume_db = db + linear_to_db(vol_s) - 3.0
			sp.pitch_scale = randf_range(0.94, 1.06) if n in ["hit", "kill", "coin"] else 1.0
			sp.play()
			return

func _process(_dt: float) -> void:
	if demo:
		queue_redraw()
		return
	_demo_tick(_dt)
	_music_tick(_dt)
	if acc != null:
		acc.tick(_dt)
	_le_hide()
	_shop_search(get_viewport_rect().size, scene == "game" and shop_open)
	if shake > 0.0 and not shake_on:
		shake = 0.0
		if cam != null:
			cam.offset = Vector2.ZERO
	if shake > 0.0 and cam != null:
		shake = maxf(0.0, shake - _dt * 1.2)
		cam.offset = Vector2(randf_range(-1.0, 1.0), randf_range(-1.0, 1.0)) * 22.0 * shake
	elif cam != null and cam.offset != Vector2.ZERO:
		cam.offset = Vector2.ZERO
	queue_redraw()

# ═════════ 그리기 ═════════
var draw_us = 0
func _draw() -> void:
	var t0 = Time.get_ticks_usec()
	LA.cv = self
	_draw_all()
	draw_us = Time.get_ticks_usec() - t0

func _draw_all() -> void:
	btns.clear()
	var vs = get_viewport_rect().size
	if scene == "lobby":
		bx = get_canvas_transform().affine_inverse()
		draw_set_transform_matrix(bx)
		_lobby(vs)
		return
	bx = Transform2D.IDENTITY
	draw_set_transform_matrix(bx)
	_world(vs)
	if demo:
		return
	bx = get_canvas_transform().affine_inverse()
	draw_set_transform_matrix(bx)
	if gfx > 0:
		_amb_draw(TH(), Vector2.ZERO, vs.x, vs.y, cam.position.x, cam.position.y, 1.0, 55 if gfx >= 2 else 28)
	if ovl > 0 or fin_on:
		_ovl_screen(vs)
	if not cine and scene != "end":
		_hud(vs)
	if not cards.is_empty():
		_cards_ui(vs)
	elif shop_open:
		_shop_ui(vs)
	elif paused:
		_pause_ui(vs)
	if scene == "end":
		_end_ui(vs)
	elif ovl_cine > 0.0:
		_ovl_cine_ui(vs)

const FONT_B = preload("res://fonts/NotoSansKR-Bold.otf")
const FONT_K = preload("res://fonts/NotoSansKR-Black.otf")
const FONT_M = preload("res://fonts/NotoSansKR-Medium.otf")

func F() -> Font:
	return FONT_B

func FT() -> Font:
	return FONT_K

func FM() -> Font:
	return FONT_M

func tx(s: String, p: Vector2, sz: int, c: Color, al = HORIZONTAL_ALIGNMENT_LEFT, w = -1.0) -> void:
	draw_string(F(), p, s, al, w, sz, c)

func txc(s: String, cx: float, y: float, sz: int, c: Color, f: Font = null) -> void:
	draw_string(f if f != null else F(), Vector2(cx - 1000.0, y), s, HORIZONTAL_ALIGNMENT_CENTER, 2000.0, sz, c)

# 띄어쓰기에서만 줄을 바꿔요 (한글 단어가 중간에 잘리지 않게) · 가운데 정렬
func wtxt(f: Font, x: float, y: float, s: String, w: float, sz: int, maxl: int, c: Color, al = HORIZONTAL_ALIGNMENT_CENTER) -> float:
	var toks: Array = []
	for t in s.replace("\n", " \n ").split(" "):
		if (t == "·" or t == "/") and not toks.is_empty():
			toks[toks.size() - 1] += " " + t
		elif t != "":
			toks.append(t)
	var lines: Array = []
	var cur = ""
	for t in toks:
		if t == "\n":
			if cur != "":
				lines.append(cur)
			cur = ""
			continue
		var nx: String = t if cur == "" else cur + " " + t
		if cur != "" and f.get_string_size(nx, HORIZONTAL_ALIGNMENT_LEFT, -1, sz).x > w:
			lines.append(cur)
			cur = t
		else:
			cur = nx
	if cur != "":
		lines.append(cur)
	if lines.size() > maxl:
		lines = lines.slice(0, maxl)
		lines[maxl - 1] += "…"
	var lh = sz * 1.38
	for i in lines.size():
		draw_string(f, Vector2(x, y + i * lh), lines[i], al, w, sz, c)
	return lines.size() * lh

var SBC = {}   # 상자 모양 캐시 (매 프레임 새로 만들지 않기)
func box(r: Rect2, bg: Color, bd: Color = Color(0, 0, 0, 0), w = 2.0, rad = 12.0) -> void:
	var key = [bg, bd, int(w) if bd.a > 0.0 else 0, int(rad)]
	var sb = SBC.get(key)
	if sb == null:
		sb = StyleBoxFlat.new()
		sb.bg_color = bg
		sb.border_color = bd
		sb.set_border_width_all(int(w) if bd.a > 0.0 else 0)
		sb.set_corner_radius_all(int(rad))
		if SBC.size() > 600:
			SBC.clear()
		SBC[key] = sb
	sb.draw(get_canvas_item(), r)

func button(r: Rect2, id: String, label: String, main = false, sz = 20) -> void:
	btns.append([r, id])
	box(r, Color("#d9b04e") if main else Color(0.08, 0.11, 0.15, 0.95), Color("#ffd76a") if main else Color(1, 1, 1, 0.2), 2.0, 10.0)
	txc(label, r.get_center().x, r.get_center().y + sz * 0.36, sz, Color("#2a1a02") if main else Color.WHITE)

# ── 로봇 그림 (위에서 본 모습 · 앞쪽 +x) ──

func bot_art(p: Vector2, k: String, fa: float, s: float, col: Color, star: int = 1, sk: Dictionary = {}) -> void:
	draw_set_transform_matrix(bx * Transform2D(fa, Vector2(s, s), 0.0, p))
	var K = Color("#0e1420")
	var acc = Color(1, 1, 1, 0.9)
	if not sk.is_empty():
		K = Color(sk.a).darkened(0.25)
		acc = Color(sk.a)
		if col != Color.WHITE:
			col = Color(sk.c) if sk.get("n", "") != "프리즘 코어" else Color.from_hsv(fmod(T * 0.15 + Time.get_ticks_msec() * 0.0002, 1.0), 0.25, 1.0)
	if D.CHARS.has(k) and sk.get("g", "") == "leg" and LG_FN.has(str(sk.get("lid", ""))) and str(sk.get("only", k)) == k:
		_lg_body(p, k, fa, s, str(sk.lid), col == Color.WHITE)
		draw_set_transform_matrix(bx)
		return
	if D.CHARS.has(k):
		hero_art(k, col, K, acc, Time.get_ticks_msec() * 0.001)
		draw_set_transform_matrix(bx)
		return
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

# 전설 스킨: 몸 전체를 새로 그려요 (평타 · 스킬 · 진화 자세 포함)
func _lg_body(p: Vector2, k: String, fa: float, s: float, lid: String, flash: bool) -> void:
	draw_set_transform_matrix(bx * Transform2D(fa, Vector2(s, s) * (0.9 if k == "snipe" else 0.73), 0.0, p))
	var now = Time.get_ticks_msec()
	LA.t = now * 0.001
	var sw = 0
	var ingame = scene != "lobby" and not P.is_empty() and k == P.ch and p == P.p
	if ingame:
		var atk = now - lg_atk_ms < 240
		var skl = now - lg_sk_ms < 420
		match k:
			"guard":
				sw = 2 if skl else (1 if atk else 0)
			"snipe":
				sw = 2 if P.focus >= 0.99 else 0
			"runner":
				var full = P.stk >= float(run_max()) - 0.5
				sw = 2 if full else 0
				if lid == "lg_bolt" and mv.length() < 0.1:
					sw = 3
			"pyro":
				sw = 2 if float(P.get("oh", 0.0)) > 0.0 else (1 if bool(P.get("fl_on", false)) else 0)
			"medic":
				sw = 1 if atk else 0
			"grav":
				var ms3: int = now - lg_atk_ms
				sw = 1 if ms3 < 220 else 0
				LA.sl = 1.0 - ms3 / 220.0 if ms3 < 220 else -1.0
			"eng":
				var ms2: int = now - lg_atk_ms
				sw = 1 if ms2 < 220 else 0
				LA.sl = 1.0 - ms2 / 220.0 if ms2 < 220 else -1.0
			"shadow":
				var ms: int = now - lg_atk_ms
				sw = 1 if ms < 170 else 0
				LA.sl = clampf(ms / 170.0, 0.0, 1.0) if ms < 170 else -1.0
				LA.side = float(P.get("sh_side", 1))
			_:
				sw = 0
	if not ingame:
		LA.sl = -1.0
	LA.no_cone = ingame
	LA.call(LG_FN[lid], sw, _evo_on())
	if flash:
		draw_circle(Vector2.ZERO, 15.0, Color(1, 1, 1, 0.45))

func _ell(c: Vector2, rx: float, ry: float, n = 14) -> PackedVector2Array:
	var p = PackedVector2Array()
	for i in n:
		var a = TAU * i / n
		p.append(c + Vector2(cos(a) * rx, sin(a) * ry))
	return p

func _world(vs: Vector2) -> void:
	_ground(vs)
	if ovl > 0 and gfx > 0:
		_ovl_ground(vs)
	# 줍는 것
	for q in PK:
		match q.k:
			"mine":
				var col = Color("#c08cff") if q.jack else Color("#f2a64e")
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
			"pack" when skin_id == "lg_rain" and P.ch == "medic":
				_spring_draw(q.p)
			"pack" when skin_id == "lg_petal" and P.ch == "medic":
				_blossom_draw(q.p)
			"pack":
				var bob = sin(T * 3.0 + q.p.x) * 3.0
				draw_circle(q.p + Vector2(0, bob), 20, Color(0.55, 0.89, 0.55, 0.25))
				draw_rect(Rect2(q.p.x - 13, q.p.y - 13 + bob, 26, 26), Color("#f4fbff"))
				draw_rect(Rect2(q.p.x - 3.5, q.p.y - 10 + bob, 7, 20), Color("#e83a4a"))
				draw_rect(Rect2(q.p.x - 10, q.p.y - 3.5 + bob, 20, 7), Color("#e83a4a"))
			"orb":
				draw_circle(q.p, 7, Color(1, 0.95, 0.6, 0.4))
				draw_circle(q.p, 4, Color("#fff1a8"))
			"chest":
				var gc = Color("#ffcc33") if q.min >= 2 else Color("#c07aff")
				draw_circle(q.p, 30 + 4 * sin(T * 5.0), Color(gc, 0.25))
				draw_rect(Rect2(q.p.x - 16, q.p.y - 11, 32, 22), Color("#6a4a2a"))
				draw_rect(Rect2(q.p.x - 16, q.p.y - 11, 32, 7), gc)
				draw_rect(Rect2(q.p.x - 3, q.p.y - 4, 6, 7), gc)
	if P.ch == "pyro" and P.hp > 0:
		_draw_pyro()
	for r in MR:
		var rp: Vector2 = r.p
		var lift: float = sin(minf(1.0, float(r.t)) * PI) * 40.0 if r.st == "fly" else 0.0
		if r.st == "land":
			var blink: bool = float(r.life) < 1.0 and int(T * 10.0) % 2 == 0
			draw_arc(rp, 22.0, -PI / 2.0, -PI / 2.0 + TAU * clampf(float(r.life) / 3.0, 0.0, 1.0), 24, Color("#ffd25a", 0.8), 2.0, true)
			draw_colored_polygon(_ell(rp + Vector2(0, 6), 12.0, 4.0), Color(0, 0, 0, 0.35))
			if blink:
				draw_circle(rp, 14.0, Color(1.0, 0.6, 0.2, 0.5))
		else:
			draw_colored_polygon(_ell(rp + Vector2(0, 8), 10.0, 3.5), Color(0, 0, 0, 0.3))
		var c0: Vector2 = rp - Vector2(0, lift)
		if skin_id == "lg_mine" or skin_id == "lg_gem":
			draw_set_transform_matrix(bx * Transform2D(-0.4 if skin_id == "lg_mine" else 0.0, Vector2.ONE * 2.0, 0.0, c0))
			LA.t = T
			if skin_id == "lg_mine":
				LA.dynamite(Vector2(-3, 0), 0.5 + 0.5 * sin(T * 20.0))
			else:
				LA.gem_bomb(0.5 + 0.5 * sin(T * 20.0))
			draw_set_transform_matrix(bx)
			continue
		draw_colored_polygon(PackedVector2Array([c0 + Vector2(-10, -4), c0 + Vector2(-3, -11), c0 + Vector2(8, -8), c0 + Vector2(11, 2), c0 + Vector2(3, 10), c0 + Vector2(-8, 7)]), Color("#5a4a3e"))
		draw_colored_polygon(PackedVector2Array([c0 + Vector2(-10, -4), c0 + Vector2(-3, -11), c0 + Vector2(8, -8), c0 + Vector2(0, -3)]), Color("#7a6a5a"))
		draw_polyline(PackedVector2Array([c0 + Vector2(-6, -2), c0 + Vector2(-1, 1), c0 + Vector2(4, -3), c0 + Vector2(7, 3)]), Color(1.0, 0.55 + 0.3 * sin(T * 12.0), 0.15), 1.8)
	for m in MN:
		draw_circle(m.p, 9, Color("#1a3a5a"))
		draw_circle(m.p, 5, Color("#7ad8ff") if int(T * 4.0) % 2 == 0 else Color("#2a6aa8"))
	# 잔상
	var trs: String = skin_id if P.ch == "runner" else ""
	for ti in TR.size():
		var tr = TR[ti]
		var a: float = clampf(tr.t / 1.2, 0.0, 1.0)
		if trs == "lg_stealth":
			draw_circle(tr.p, 9.0 + (1.0 - a) * 8.0, Color(0.7, 0.72, 0.76, 0.28 * a))
		elif trs == "lg_bolt":
			if ti > 0:
				var p0: Vector2 = TR[ti - 1].p
				var mid: Vector2 = (p0 + tr.p) / 2.0 + (tr.p - p0).orthogonal().normalized() * (6.0 if (ti + int(T * 14.0)) % 2 == 0 else -6.0)
				draw_polyline(PackedVector2Array([p0, mid, tr.p]), Color(0.45, 0.8, 1.0, 0.8 * a), 3.0)
				draw_polyline(PackedVector2Array([p0, mid, tr.p]), Color(0.9, 0.97, 1.0, a), 1.2)
		else:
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
	var THd = TH()
	var tmn = Time.get_ticks_msec() * 0.001
	# 화면 밖은 안 그려요 · 많으면 간단한 모양 (최적화)
	var vh: Vector2 = get_viewport_rect().size / cam.zoom.x / 2.0 + Vector2(90, 90)
	var vr = Rect2(cam.position - vh, vh * 2.0)
	var lod: bool = gfx == 0 or E.size() > ((90 if touch_ui else 150) if gfx >= 2 else 60)
	var ecache = {}
	for e in E:
		var p: Vector2 = e.p
		if not vr.has_point(p):
			continue
		var r: float = e.r
		var col: Color
		var ck: String = e.t
		if ecache.has(ck):
			col = ecache[ck]
		else:
			col = _enemy_col(THd, e.t, e.col)
			ecache[ck] = col
		if e.flash > 0.0:
			col = Color.WHITE
		if e.frz > 0.0:
			col = Color("#bfe8ff")
		var ea: float = (P.p - p).angle()
		if lod and e.t != "elite" and e.t != "boss":
			if lod_tex == null:
				_mk_lod_tex()
			if e.get("agg", false):
				draw_texture_rect(lod_tex, Rect2(p - Vector2(r, r) * 1.35, Vector2(r, r) * 2.7), false, Color(1.0, 0.1, 0.15, 0.2))
			draw_texture_rect(lod_tex, Rect2(p - Vector2(r, r), Vector2(r, r) * 2.0), false, col)
			var fa = Vector2.from_angle(ea)
			var ec = Color(1.0, 0.2, 0.15) if e.get("agg", false) else Color("#f4f8ff")
			var er: float = r * 0.17
			draw_texture_rect(eye_tex, Rect2(p + fa * r * 0.42 + fa.orthogonal() * r * 0.3 - Vector2(er, er), Vector2(er, er) * 2.0), false, ec)
			draw_texture_rect(eye_tex, Rect2(p + fa * r * 0.42 - fa.orthogonal() * r * 0.3 - Vector2(er, er), Vector2(er, er) * 2.0), false, ec)
			if e.hp < e.mh:
				var lbw: float = maxf(20.0, r * 2.0)
				draw_rect(Rect2(p.x - lbw / 2.0, p.y - r - 8.0, lbw * clampf(e.hp / e.mh, 0.0, 1.0), 3.0), Color("#ff8a7a"))
			if float(e.get("shk", 0.0)) > 0.0 or float(e.get("stun", 0.0)) > 0.0 or e.frz > 0.0 or e.burn > 0.0:
				_status_fx(e, p, r, tmn, true)
			continue
		if gfx > 0:
			draw_colored_polygon(_ell(p + Vector2(0, r * 0.8), r, r * 0.35, 10), Color(0, 0, 0, 0.25))
		if e.get("agg", false):
			draw_circle(p, r * 1.45, Color(1.0, 0.1, 0.15, 0.12 + 0.06 * sin(tmn * 8.0 + e.id)))
			var bk = Vector2.from_angle(ea) * -r * 0.7
			draw_circle(p + bk, r * 0.85, Color(1.0, 0.2, 0.2, 0.12))
			draw_circle(p + bk * 1.8, r * 0.6, Color(1.0, 0.2, 0.2, 0.06))
		if e.get("fin", false):
			draw_circle(p, r * 1.6, Color(1.0, 0.8, 0.3, 0.10 + 0.05 * sin(tmn * 4.0)))
			draw_arc(p, r * 1.35, tmn, tmn + TAU * 0.8, 40, Color("#ffcc55"), 3.0)
			if e.get("dwu", 0.0) > 0.0:
				var dd: Vector2 = (P.p - p).normalized()
				draw_line(p, p + dd * 700.0, Color(1.0, 0.25, 0.2, 0.15 + 0.2 * (1.0 - e.dwu / 0.7)), r * 0.9)
				draw_line(p, p + dd * 700.0, Color(1.0, 0.4, 0.3, 0.6), 2.0)
		match e.t:
			"shield":
				draw_circle(p, 150.0, Color(0.35, 0.6, 1.0, 0.07))
				draw_arc(p, 150.0, tmn, tmn + TAU, 48, Color(0.5, 0.75, 1.0, 0.35), 2.0, true)
			"charge":
				if float(e.get("cwu", 0.0)) > 0.0:
					var cd2: Vector2 = (P.p - p).normalized()
					var q2: float = 1.0 - float(e.cwu) / 0.6
					draw_line(p, p + cd2 * 235.0, Color(1.0, 0.25, 0.2, 0.12 + 0.25 * q2), r * 1.6)
					draw_line(p, p + cd2 * 235.0 * q2, Color(1.0, 0.4, 0.3, 0.7), 2.0)
			"boomer":
				if float(e.get("fuse", 0.0)) > 0.0:
					draw_circle(p, 100.0, Color(1.0, 0.3, 0.1, 0.10 + 0.12 * (1.0 - float(e.fuse) / 0.8)))
					draw_arc(p, 100.0, 0, TAU, 40, Color(1.0, 0.4, 0.2, 0.7), 2.0, true)
		enemy_art(p, e.t, r, col, ea, THd, tmn, int(e.id))
		if e.t == "boomer" and float(e.get("fuse", 0.0)) > 0.0 and int(tmn * 14.0) % 2 == 0:
			draw_circle(p, r, Color(1, 1, 1, 0.7))
		_status_fx(e, p, r, tmn, false)
		if e.get("agg", false):
			for sd in [-1.0, 1.0]:
				var ep: Vector2 = p + Vector2.from_angle(ea) * r * 0.45 + Vector2.from_angle(ea + PI / 2.0) * r * 0.28 * sd
				draw_circle(ep, maxf(2.0, r * 0.13), Color(1.0, 0.15, 0.1, 0.9))
				draw_circle(ep, maxf(1.0, r * 0.06), Color(1.0, 0.85, 0.7))
		if e.burn > 0.0:
			draw_circle(p + Vector2(0, -r), 3.0, Color("#ff7a3a"))
		var big: bool = e.t == "elite" or e.t == "boss"
		var bw: float = maxf(20.0, r * 2.0)
		var bh: float = 5.0 if big else 3.0
		var by: float = p.y - r - (12.0 if big else 8.0)
		if big or e.hp < e.mh:
			draw_rect(Rect2(p.x - bw / 2.0 - 1, by - 1, bw + 2, bh + 2), Color(0, 0, 0, 0.55))
			draw_rect(Rect2(p.x - bw / 2.0, by, bw * clampf(e.hp / e.mh, 0.0, 1.0), bh), Color("#ff5a4a") if big else Color("#ff8a7a"))
	# 동료
	for b in SQ:
		if b.k == "bomb" and b.rt > 0.0:
			continue
		bot_art(b.p, b.k, b.fa if b.fa != 0.0 else ((b.p as Vector2) - P.p).angle() + PI / 2.0, 1.0 + 0.18 * (b.star - 1), Color(D.BOTS[b.k].col), b.star)
	# 칼날 · 위성
	if W.has("blade"):
		var n: int = 1 + W.blade
		for i in n:
			var a = T * 3.2 + i * TAU / n
			_blade_draw(P.p, a, 72.0 * area(), area(), skin_id if P.ch == "guard" else "", T, i)
	if W.has("sat"):
		var n: int = 1 + W.sat / 2
		for i in n:
			var a = -T * 1.6 + i * TAU / n
			var sp = P.p + Vector2.from_angle(a) * 150.0 * area()
			draw_circle(sp, 16 * area(), Color(0.78, 0.69, 1.0, 0.3))
			draw_circle(sp, 10 * area(), Color("#c8b0ff"))
			draw_arc(sp, 14 * area(), 0, TAU, 16, Color("#ffffff"), 1.5)
	if P.ch == "eng":
		_tur_draw()
	elif P.ch == "grav":
		_hole_draw()
	# 플레이어
	var C: Dictionary = D.CHARS[P.ch]
	var hc: Color = Color(SKN().a) if skin_id != "" else Color(C.col)
	draw_colored_polygon(_ell(P.p + Vector2(0, 22), 24, 7), Color(0, 0, 0, 0.35))
	draw_circle(P.p, 34, Color(hc, 0.13))
	draw_arc(P.p, 36, 0, TAU, 40, Color(hc, 0.45), 2.0, true)
	if P.ch == "snipe" and P.focus > 0.05:
		draw_arc(P.p, 40, -PI / 2.0, -PI / 2.0 + TAU * P.focus, 30, Color("#ffe14a") if P.focus >= 0.99 else Color("#bff7fb"), 3.0)
	if P.ch == "guard":
		var need_r: int = ST.rage_need
		for i in need_r:
			draw_circle(P.p + Vector2(-((need_r - 1) * 8) / 2.0 + i * 8, 42), 3.0, Color("#ff7a3a") if i < P.rage else Color(1, 1, 1, 0.2))
	var SKd = SKN()
	var tq = Time.get_ticks_msec() * 0.001
	if ovl > 0:
		for k in 3:
			draw_circle(P.p - face * (10.0 + k * 12.0) * (1.0 if mv.length() > 0.1 else 0.0), 30.0 - k * 6.0, Color(1.0, 0.15, 0.2, 0.10))
		draw_circle(P.p, 48.0 + 5.0 * sin(tq * 6.0), Color(1.0, 0.12, 0.18, 0.16))
		draw_arc(P.p, 46.0, tq * 3.0, tq * 3.0 + TAU * 0.7, 36, Color(1.0, 0.35, 0.3, 0.8), 2.5, true)
	if not SKd.is_empty():
		skin_decor(P.p, face.angle(), HERO_S, SKd, skin_id, Time.get_ticks_msec() * 0.001, false)
	bot_art(P.p, P.ch, face.angle(), HERO_S, Color("#ffffff") if P.hurt_t > 0.0 else Color(C.col), 1, SKd)
	if float(P.get("stasis", 0.0)) > 0.0:
		draw_circle(P.p, 38.0, Color(1.0, 0.82, 0.35, 0.45))
		draw_arc(P.p, 38.0, 0, TAU, 40, Color("#fff1a8"), 3.0, true)
		draw_arc(P.p, 44.0, tq * 2.0, tq * 2.0 + PI, 24, Color(1.0, 0.85, 0.4, 0.7), 2.0, true)
	if not SKd.is_empty():
		skin_decor(P.p, face.angle(), HERO_S, SKd, skin_id, Time.get_ticks_msec() * 0.001, true)
	for k in int(AW.lv):
		var oa = tq * 1.6 + k * TAU / 3.0
		var oc = P.p + Vector2(cos(oa) * 52.0, sin(oa) * 22.0 - 30.0)
		draw_colored_polygon(PackedVector2Array([oc + Vector2(0, -7), oc + Vector2(5, 0), oc + Vector2(0, 7), oc + Vector2(-5, 0)]), Color(C.col).lightened(0.3))
	if ovl > 0:
		draw_circle(P.p, 9.0, Color(1.0, 0.5, 0.4, 0.55 + 0.3 * sin(tq * 9.0)))
		for k in 3:
			var sd = int(tq * 12.0) * 7 + k * 31
			var a0 = float(sd % 628) / 100.0
			var q0 = P.p + Vector2.from_angle(a0) * 40.0
			var zz = PackedVector2Array([q0])
			for j in 3:
				q0 += Vector2.from_angle(a0 + (float((sd >> j) % 5) - 2.0) * 0.6) * 9.0
				zz.append(q0)
			draw_polyline(zz, Color(1.0, 0.75, 0.7, 0.9), 1.8)
	# 투사체
	var SKp = SKN()
	for b in PR:
		var col: Color = b.col
		if b.k == "missile" and float(b.get("n", 1.0)) >= 1.5:
			_missile_pack(b, SKp, col)
			continue
		if not SKp.is_empty() and not b.get("sq", false) and (b.k == "bullet" or b.k == "missile"):
			draw_pr(b.p, (b.v as Vector2).normalized(), SKp, col, false, true, Time.get_ticks_msec() * 0.001)
			continue
		if not SKp.is_empty() and not b.get("sq", false) and (b.k == "shard" or b.k == "pick"):
			col = Color(SKp.pc[1])
			if skin_id == "lg_mine" or skin_id == "lg_gem":
				var sa2: float = T * 9.0 + float(b.get("id", 0)) + b.p.x * 0.05
				var gc2: Color = Color("#3a342e") if skin_id == "lg_mine" else Color.from_hsv(fmod(b.p.x * 0.003 + b.p.y * 0.002, 1.0), 0.6, 1.0)
				draw_set_transform_matrix(bx * Transform2D(sa2, Vector2.ONE, 0.0, b.p))
				if skin_id == "lg_mine":
					draw_colored_polygon(PackedVector2Array([Vector2(-6, -4), Vector2(4, -6), Vector2(7, 3), Vector2(-2, 6)]), gc2)
					draw_circle(Vector2(1, 0), 2.0, Color("#ffd25a"))
				else:
					draw_colored_polygon(PackedVector2Array([Vector2(0, -7), Vector2(5, 0), Vector2(0, 7), Vector2(-5, 0)]), gc2)
					draw_colored_polygon(PackedVector2Array([Vector2(0, -7), Vector2(5, 0), Vector2(0, 0)]), Color(1, 1, 1, 0.55))
				draw_set_transform_matrix(bx)
				continue
		match b.k:
			"gorb" when _grav_var() == "star":
				var dv5: Vector2 = (b.v as Vector2).normalized()
				var rr5: float = float(b.r)
				for k in 4:
					_star5r((b.p as Vector2) - dv5 * (8.0 + k * 7.0) + dv5.orthogonal() * sin(T * 12.0 + k) * 4.0, 3.0 - k * 0.5, Color(1, 0.92, 0.65, 0.8 - k * 0.18), T * 3.0 + k)
				draw_circle(b.p, rr5 + 5.0, Color(0.6, 0.8, 1.0, 0.25))
				draw_circle(b.p, rr5, Color("#140a30"))
				draw_arc(b.p, rr5 * 0.7, T * 5.0, T * 5.0 + 3.0, 10, Color("#ff8ae0"), 1.6, true)
				draw_arc(b.p, rr5 * 0.45, -T * 6.0, -T * 6.0 + 3.0, 10, Color("#9ad0ff"), 1.4, true)
				draw_arc(b.p, rr5, 0, TAU, 16, Color("#ffd86a"), 1.4, true)
			"gorb" when _grav_var() == "clock":
				var rr6: float = float(b.r)
				draw_circle(b.p, rr6 + 4.0, Color(1, 0.85, 0.4, 0.22))
				for k in 8:
					var a6: float = k * PI / 4.0 + T * 4.0
					draw_line(b.p, (b.p as Vector2) + Vector2.from_angle(a6) * (rr6 + 3.0), Color("#c8913a"), 3.0)
				draw_circle(b.p, rr6, Color("#f4ecd8"))
				draw_arc(b.p, rr6, 0, TAU, 16, Color("#c8913a"), 1.6, true)
				draw_line(b.p, (b.p as Vector2) + Vector2.from_angle(T * 8.0) * rr6 * 0.8, Color("#2a1a0a"), 1.4)
				draw_line(b.p, (b.p as Vector2) + Vector2.from_angle(T * 1.5) * rr6 * 0.5, Color("#2a1a0a"), 2.0)
			"gorb":
				var dv4: Vector2 = (b.v as Vector2).normalized()
				var rr4: float = float(b.r)
				draw_line(b.p, (b.p as Vector2) - dv4 * rr4 * 2.2, Color(col, 0.3), rr4 * 1.2)
				draw_circle(b.p, rr4 + 4.0, Color(col, 0.25))
				draw_circle(b.p, rr4, Color("#0a0618"))
				draw_arc(b.p, rr4, T * 6.0, T * 6.0 + 4.2, 12, col.lightened(0.5), 2.0, true)
				draw_circle(b.p, rr4 * 0.35, Color(col.lightened(0.6), 0.9))
			"wrench" when _eng_var() == "mech":
				var dv3: Vector2 = (b.v as Vector2).normalized()
				draw_line(b.p, (b.p as Vector2) - dv3 * 22.0, Color(0.35, 0.8, 1.0, 0.35), 8.0)
				draw_circle(b.p, 8.0, Color(0.35, 0.8, 1.0, 0.3))
				draw_circle(b.p, 5.0, Color("#5ac8ff"))
				draw_circle(b.p, 2.6, Color.WHITE)
			"wrench":
				if _eng_var() == "pirate":
					col = Color("#e8c870")
				draw_set_transform_matrix(bx * Transform2D(T * 20.0 + float(b.p.x) * 0.01, Vector2(2.0, 2.0), 0.0, b.p))
				draw_line(Vector2(-6, 0), Vector2(6, 0), Color("#0c0a14"), 3.6)
				draw_line(Vector2(-6, 0), Vector2(6, 0), col, 2.2)
				draw_arc(Vector2(7, 0), 2.8, 0.9, TAU - 0.9, 8, col, 2.0)
				draw_arc(Vector2(-7, 0), 2.2, 0.9 + PI, TAU - 0.9 + PI, 8, col, 1.6)
				draw_set_transform_matrix(bx)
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
		_eb_draw(b, THd, tmn)
	_boss_draw()
	for b in EBM:
		var q5: float = clampf(1.0 - float(b.t) / 1.1, 0.0, 1.0)
		draw_circle(b.p, float(b.r), Color(1.0, 0.45, 0.1, 0.08 + 0.14 * q5))
		draw_circle(b.p, float(b.r) * q5, Color(1.0, 0.45, 0.1, 0.18))
		draw_arc(b.p, float(b.r), 0, TAU, 36, Color(1.0, 0.6, 0.2, 0.8), 2.0, true)
		var bp5: Vector2 = (b.o as Vector2).lerp(b.p, q5) + Vector2(0, -sin(q5 * PI) * 120.0)
		draw_circle(bp5, 8.0, Color("#2a2420"))
		draw_circle(bp5 + Vector2(-2, -2), 3.0, Color("#6a5a4a"))
		draw_line(bp5 + Vector2(3, -6), bp5 + Vector2(6, -11), Color("#ffd25a"), 2.0)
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
			"pillar":
				var q: float = clampf(1.0 - f.t / 1.2, 0.0, 1.0)
				var pw: float = 70.0 * (1.0 - q * 0.6)
				draw_rect(Rect2(f.p.x - pw / 2.0, f.p.y - 900.0, pw, 900.0), Color(f.c, 0.25 * (1.0 - q)))
				draw_rect(Rect2(f.p.x - pw / 6.0, f.p.y - 900.0, pw / 3.0, 900.0), Color(1, 1, 1, 0.45 * (1.0 - q)))
				draw_arc(f.p, 60.0 + q * 200.0, 0, TAU, 40, Color(f.c, 1.0 - q), 5.0)
			"zap":
				var mid: Vector2 = ((f.a as Vector2) + (f.b as Vector2)) / 2.0 + Vector2(rng.randf_range(-10, 10), rng.randf_range(-10, 10))
				draw_polyline(PackedVector2Array([f.a, mid, f.b]), Color(1.0, 0.88, 0.3, f.t / 0.2), 3.0)
			"laser":
				var a: float = f.t / 0.3
				draw_line(f.a, f.b, Color(1.0, 0.95, 0.66, 0.35 * a), f.w * 2.0)
				draw_line(f.a, f.b, Color(1, 1, 1, a), f.w * 0.6)
			"whirl":
				var q: float = 1.0 - f.t / 0.45
				var wc = Color(0.6, 0.8, 1.0)
				if skin_id != "" and P.ch == "guard":
					wc = Color(SKN().a)
				for i in 3:
					draw_arc(f.p, f.r * (0.4 + 0.6 * q) - i * 12.0, q * 8.0 + i, q * 8.0 + i + 4.0, 32, Color(wc, 0.8 * (1.0 - q)), 6.0)
				if skin_id == "lg_lava" and P.ch == "guard":
					for i in 8:
						var ca: float = i * TAU / 8.0 + 0.3
						var pts2 = PackedVector2Array([f.p])
						var cp: Vector2 = f.p
						for j in 4:
							cp += Vector2.from_angle(ca + (float((i * 7 + j * 3) % 5) - 2.0) * 0.25) * f.r * 0.22 * minf(1.0, q * 3.0)
							pts2.append(cp)
						draw_polyline(pts2, Color(1.0, 0.42, 0.12, 0.9 * (1.0 - q)), 4.0)
						draw_polyline(pts2, Color(1.0, 0.85, 0.4, 0.9 * (1.0 - q)), 1.5)
				if skin_id == "lg_yone" and P.ch == "guard":
					var xr: float = f.r * 0.6
					var xq: float = minf(1.0, q * 2.5)
					for d2 in [[Vector2(-1, -1), Color("#ff4a5a")], [Vector2(1, -1), Color("#6ab8ff")]]:
						var dv: Vector2 = (d2[0] as Vector2).normalized()
						draw_line(f.p - dv * xr, f.p - dv * xr + dv * xr * 2.0 * xq, Color(d2[1], 0.9 * (1.0 - q)), 7.0)
						draw_line(f.p - dv * xr, f.p - dv * xr + dv * xr * 2.0 * xq, Color(1, 1, 1, 0.9 * (1.0 - q)), 2.0)
				if skin_id != "" and P.ch == "guard":
					for i in 6:
						var ra: float = q * 8.0 + i * TAU / 6.0
						var bp: Vector2 = f.p + Vector2.from_angle(ra) * f.r * (0.4 + 0.6 * q)
						draw_set_transform_matrix(bx * Transform2D(ra + PI / 2.0, Vector2.ONE * (1.0 - q * 0.5), 0.0, bp))
						_blade_art(skin_id, T, 1.0 - q)
						draw_set_transform_matrix(bx)
			"slash":
				draw_arc(f.p, 16, f.a - 1.0, f.a + 1.0, 10, Color(1, 1, 1, f.t / 0.15), 3.0)
			"skd":
				_skd_draw(f)
			"rockboom":
				_rockboom_draw(f)
			"spark":
				var q: float = 1.0 - f.t / 0.18
				for i in 5:
					var d0: Vector2 = Vector2.from_angle(f.a + i * TAU / 5.0)
					draw_line(f.p + d0 * (4.0 + 14.0 * q), f.p + d0 * (10.0 + 22.0 * q), Color(f.c, 1.0 - q), 2.0)
			"quake":
				var q: float = 1.0 - f.t / 0.6
				for i in 10:
					var da: float = i * TAU / 10.0 + 0.3
					var p0: Vector2 = f.p + Vector2.from_angle(da) * f.r * (0.3 + 0.7 * q)
					var hh: float = 18.0 * sin(q * PI)
					draw_colored_polygon(PackedVector2Array([p0 + Vector2(-8, 0), p0 + Vector2(0, -hh - 6), p0 + Vector2(8, 0)]), Color(0.55, 0.45, 0.35, 1.0 - q * 0.6))
				draw_arc(f.p, f.r * q, 0, TAU, 48, Color(0.9, 0.6, 0.3, 0.6 * (1.0 - q)), 4.0, true)
			"ripple":
				var q: float = 1.0 - f.t / 0.6
				for i in 3:
					var qq: float = clampf(q - i * 0.15, 0.0, 1.0)
					if qq > 0.0:
						var rr: float = f.r * qq
						draw_colored_polygon(_ell(f.p, rr, rr * 0.92), Color(0.55, 0.85, 0.95, 0.06 * (1.0 - qq)))
						draw_arc(f.p, rr, 0, TAU, 48, Color(0.85, 0.97, 1.0, 0.75 * (1.0 - qq)), 3.0 - i * 0.8, true)
				for i in 12:
					var da: float = i * TAU / 12.0 + 0.3
					draw_circle(f.p + Vector2.from_angle(da) * f.r * q - Vector2(0, sin(q * PI) * 12.0), 2.4, Color(0.75, 0.95, 1.0, 0.8 * (1.0 - q)))
			"petring":
				var q: float = 1.0 - f.t / 0.55
				for i in 18:
					var da: float = i * TAU / 18.0 + q * 1.5
					var pp: Vector2 = f.p + Vector2.from_angle(da) * f.r * q
					draw_colored_polygon(_rot_ell(pp, 6.0, 3.0, da + q * 6.0), Color("#ffd0e0" if i % 2 else "#ff8ab0", 1.0 - q))
				draw_arc(f.p, f.r * q, 0, TAU, 48, Color(1.0, 0.7, 0.8, 0.35 * (1.0 - q)), 2.0, true)
			"ttr":
				var al: float = f.t / 0.1
				var ev: String = _eng_var()
				if ev == "pirate":
					var bp2: Vector2 = (f.a as Vector2).lerp(f.b, 1.0 - al)
					draw_line(f.a, bp2, Color(1.0, 0.7, 0.3, 0.35 * al), 3.0)
					draw_circle(bp2, 4.0, Color("#2a2a34"))
					draw_circle(f.a, 7.0 * al, Color(1.0, 0.75, 0.35, 0.7 * al))
					draw_circle(f.a, 10.0 * (1.0 - al) + 3.0, Color(0.75, 0.75, 0.8, 0.35 * al))
				elif ev == "mech":
					draw_line(f.a, f.b, Color(0.35, 0.8, 1.0, 0.35 * al), 6.0)
					draw_line(f.a, f.b, Color(0.8, 0.97, 1.0, al), 2.0)
					draw_circle(f.b, 5.0 * al, Color(0.6, 0.92, 1.0, al))
				else:
					draw_line(f.a, f.b, Color(1.0, 0.85, 0.4, al), 2.0)
					draw_circle(f.b, 4.0 * al, Color(1, 0.9, 0.6, al))
			"tlz":
				var al: float = f.t / (0.4 if float(f.w) > 2.0 else 0.14)
				var w: float = float(f.w)
				if _eng_var() == "pirate":
					draw_line(f.a, f.b, Color(1.0, 0.6, 0.2, 0.3 * al), 10.0 * w)
					draw_line(f.a, f.b, Color(1.0, 0.85, 0.4, 0.9 * al), 3.0 * w)
					var nb: int = 6 if w > 2.0 else 2
					for k in nb:
						var bq3: Vector2 = (f.a as Vector2).lerp(f.b, fmod(1.0 - al + k / float(nb), 1.0))
						draw_circle(bq3, 2.0 * w + 2.0, Color("#2a2a34"))
					draw_circle(f.a, (14.0 if w > 2.0 else 6.0) * (2.0 - al), Color(0.8, 0.8, 0.85, 0.35 * al))
				else:
					draw_line(f.a, f.b, Color(0.35, 0.88, 1.0, 0.3 * al), 10.0 * w)
					draw_line(f.a, f.b, Color(0.35, 0.88, 1.0, 0.9 * al), 3.0 * w)
					draw_line(f.a, f.b, Color(1, 1, 1, al), 1.2 * w)
			"hboom":
				var q: float = 1.0 - f.t / 0.45
				var cc2: Color = Color(SKN().a) if skin_id != "" else Color("#8a5aff")
				var gv2: String = _grav_var()
				if gv2 == "star":
					for k in 10:
						_star5r((f.p as Vector2) + Vector2.from_angle(k * TAU / 10.0) * f.r * q, 6.0 * (1.0 - q) + 1.0, Color(1, 0.92, 0.6, 1.0 - q), q * 4.0 + k)
				elif gv2 == "clock":
					draw_arc(f.p, f.r * q, 0, TAU, 48, Color(1, 0.85, 0.4, 1.0 - q), 5.0, true)
					for k in 12:
						var a5: float = k * TAU / 12.0
						draw_line((f.p as Vector2) + Vector2.from_angle(a5) * f.r * q * 0.8, (f.p as Vector2) + Vector2.from_angle(a5) * f.r * q, Color(1, 0.85, 0.4, 1.0 - q), 2.0)
				draw_circle(f.p, f.r * 1.1 * q, Color(cc2, 0.35 * (1.0 - q)))
				draw_arc(f.p, f.r * 1.15 * q, 0, TAU, 40, Color(cc2.lightened(0.5), 1.0 - q), 4.0, true)
				draw_arc(f.p, f.r * 0.75 * q, 0, TAU, 40, Color(1, 1, 1, 0.8 * (1.0 - q)), 2.0, true)
			"tdep":
				var q: float = 1.0 - f.t / 0.4
				draw_arc(f.p, 14.0 + 40.0 * q, 0, TAU, 24, Color(1.0, 0.63, 0.19, 1.0 - q), 3.0, true)
			"sswing", "sx", "sleap", "sghost", "sstorm", "smuz":
				var sv: String = _sh_var()
				if sv == "neon":
					_sh_fx_neon(f)
				elif sv == "west":
					_sh_fx_west(f)
				elif f.k != "smuz":
					_sh_fx(f)
			"swing":
				var q: float = f.t / 0.2
				var pr: float = 1.0 - q
				if skin_id == "lg_yone" and P.ch == "guard" and _evo_on():
					for k in 2:
						draw_arc(f.p, f.r * (1.05 + k * 0.12) * (0.7 + 0.3 * pr), f.a - 0.9, f.a + 0.9, 20, Color(0.85, 0.92, 1.0, 0.55 * q - k * 0.15), 9.0 - k * 4.0, true)
				var sk: Dictionary = SKN()
				var sc: Color = Color(sk.a) if not sk.is_empty() else Color(0.75, 0.88, 1.0)
				if skin_id == "lg_yone":
					sc = Color("#ff4a5a")
				var a0: float = f.a - 1.15
				var a1: float = a0 + 2.3 * minf(1.0, pr * 1.6)
				var rr: float = f.r * 0.78
				for k in 3:
					draw_arc(f.p, rr - k * 6.0, a0 + (a1 - a0) * k * 0.15, a1, 18, Color(sc, (0.55 - k * 0.15) * minf(1.0, q * 2.5)), (14.0 - k * 4.0), true)
				draw_arc(f.p, rr + 4.0, a0, a1, 18, Color(1, 1, 1, 0.6 * q), 2.0, true)
				var tip: Vector2 = f.p + Vector2.from_angle(a1) * rr
				draw_set_transform_matrix(bx * Transform2D(a1, Vector2.ONE * 1.7, 0.0, f.p + Vector2.from_angle(a1) * rr * 0.55))
				if skin_id == "lg_yone" or skin_id == "lg_lava":
					LA.t = T
					if skin_id == "lg_yone":
						LA.katana(Vector2(-14, 0), 0.0, 30.0, Color("#ff4a5a"))
					else:
						LA.axe(Vector2(-12, 0), 0.0, 26.0, 1.0)
				else:
					_blade_art(skin_id, T, minf(1.0, q * 3.0))
				draw_set_transform_matrix(bx)
				draw_circle(tip, 4.0 * q, Color(1, 1, 1, 0.7 * q))
			"flame":
				var q: float = 1.0 - f.t / 0.3
				draw_circle(f.p + Vector2.from_angle(f.a) * (20.0 + q * 90.0), 6.0 + q * 10.0, Color(1.0, 0.5 + 0.3 * (1.0 - q), 0.15, 0.6 * (1.0 - q)))
			"comet":
				var k: float = clampf(1.0 - f.t / 0.45, 0.0, 1.0)
				if k < 0.4:
					var q: float = k / 0.4
					var hd: Vector2 = f.p + Vector2(-160, -260) * (1.0 - q)
					draw_line(hd, hd + Vector2(-60, -100), Color(0.7, 0.75, 1.0, 0.5), 8.0)
					draw_line(hd, hd + Vector2(-36, -60), Color(1, 1, 1, 0.8), 4.0)
					draw_circle(hd, 9.0, Color("#e8ecff"))
				else:
					var q2: float = (k - 0.4) / 0.6
					draw_circle(f.p, 20.0 + 75.0 * q2, Color(0.6, 0.65, 1.0, 0.35 * (1.0 - q2)))
					draw_arc(f.p, 20.0 + 75.0 * q2, 0, TAU, 32, Color(0.85, 0.85, 1.0, 1.0 - q2), 3.0, true)
					for j in 6:
						var dd: Vector2 = Vector2.from_angle(j * TAU / 6.0 + 0.4)
						draw_circle(f.p + dd * 60.0 * q2, 3.5 * (1.0 - q2), Color("#d8c8ff"))
			"strike":
				var a: float = f.t / 0.35
				draw_line(f.p + Vector2(0, -500), f.p, Color(1.0, 0.95, 0.5, a), 5.0)
				draw_circle(f.p, 30.0 * (1.0 - a) + 10.0, Color(1.0, 0.9, 0.3, 0.5 * a))
	for q in TXT:
		txc(q.s, q.p.x, q.p.y, int(q.get("z", 16)), Color(q.c, minf(1.0, q.t * 2.0) * (q.c as Color).a))

func _cards_ui(vs: Vector2) -> void:
	var q = clampf(card_t * 3.0, 0.0, 1.0)
	draw_rect(Rect2(Vector2.ZERO, vs), Color(0.02, 0.03, 0.06, 0.86 * q))
	txc(card_title, vs.x / 2.0, vs.y * 0.14, 40, Color("#ffe9a0"), FT())
	txc("증강 하나 골라" + ("" if touch_ui else "  (1 · 2 · 3)") + ("  ·  카드 바꾸기 " + str(rerolls) + "회 남음" if rerolls > 0 else ""), vs.x / 2.0, vs.y * 0.14 + 34, 17, Color(1, 1, 1, 0.65), FM())
	var n = cards.size()
	var cw = minf(270.0, (vs.x - 60.0) / n - 22.0)
	var ch = minf(400.0, vs.y * 0.56)
	var gap = 22.0
	var x0 = vs.x / 2.0 - (cw * n + gap * (n - 1)) / 2.0
	var y0 = vs.y * 0.22
	var mp = get_viewport().get_mouse_position()
	for i in n:
		var c: Dictionary = cards[i]
		var info = card_text(c)
		var tier: int = int(c.r)
		var rc = Color(D.RAR[tier].c)
		var up = (1.0 - ease(clampf(card_t * 3.0 - i * 0.2, 0.0, 1.0), 0.4)) * 50.0
		var r = Rect2(x0 + i * (cw + gap), y0 + up, cw, ch)
		var hv = r.has_point(mp) and not touch_ui
		if hv:
			r = r.grow(6.0)
		btns.append([r, "card_" + str(i)])
		_card_frame(r, tier, hv)
		# 아이콘
		var ic = r.position + Vector2(r.size.x / 2.0, r.size.y * 0.27)
		draw_circle(ic, minf(64.0, cw * 0.24), Color(1, 1, 1, 0.045))
		var icol = rc
		if tier == 2:
			icol = Color.from_hsv(fmod(T * 0.08 + 0.75, 1.0), 0.35, 1.0)
		match c.ty:
			"b": bot_art(ic, c.id, -PI / 2.0, 2.6, Color(D.BOTS[c.id].col))
			"w": _wicon(ic, c.id, icol)
			"s": _sicon(ic, icol)
			"o":
				draw_arc(ic, 34, 0, TAU, 32, icol, 6.0)
				draw_arc(ic, 18, 0, TAU, 24, icol, 4.0)
				draw_circle(ic, 6, icol)
			"c": bot_art(ic, P.ch, -PI / 2.0, 2.3, Color(D.CHARS[P.ch].col))
			"O":
				draw_set_transform_matrix(bx * Transform2D(0.0, Vector2.ONE * 3.2, 0.0, ic))
				_stat_icon(Vector2.ZERO, str(c.get("k", "ad")), Color("#ff6a5a"))
				draw_set_transform_matrix(bx)
				draw_arc(ic, 50, 0, TAU, 40, Color(1.0, 0.3, 0.3, 0.5 + 0.3 * sin(T * 5.0)), 3.0)
			"X":
				_ovl_glyph(ic, 46.0)
			"L":
				var st = PackedVector2Array()
				for k in 10:
					st.append(ic + Vector2.from_angle(k * PI / 5.0 - PI / 2.0 + T * 0.6) * (40.0 if k % 2 == 0 else 17.0))
				draw_colored_polygon(st, icol)
			_:
				draw_rect(Rect2(ic - Vector2(6, 22), Vector2(12, 44)), Color("#e83a4a"))
				draw_rect(Rect2(ic - Vector2(22, 6), Vector2(44, 12)), Color("#e83a4a"))
		# 이름 · 칩 · 설명
		var ny = r.position.y + r.size.y * 0.53
		txc(info[1], r.get_center().x, ny, 25 if info[1].length() < 9 else 21, Color.WHITE, FT())
		var chips: Array = []
		if info[3] != "":
			chips.append([D.TAGS[info[3]].n, Color(D.TAGS[info[3]].c)])
		chips.append([info[0], rc])
		# 칩 너비를 글자에 맞춤 (로봇 전용 칩 글자가 삐져나오던 것)
		var cws: Array = []
		var totw = -8.0
		for chp in chips:
			var w0: float = maxf(74.0, F().get_string_size(str(chp[0]), HORIZONTAL_ALIGNMENT_LEFT, -1, 13).x + 22.0)
			cws.append(w0)
			totw += w0 + 8.0
		var cx = r.get_center().x - totw / 2.0
		for ci in chips.size():
			var chp: Array = chips[ci]
			var cr = Rect2(cx, ny + 14, cws[ci], 24)
			box(cr, Color(1, 1, 1, 0.07), Color(chp[1], 0.9), 1.5, 6.0)
			txc(chp[0], cr.get_center().x, cr.get_center().y + 5, 13, chp[1], F())
			cx += cws[ci] + 8.0
		wtxt(FM(), r.position.x + 30, ny + 70, info[2], r.size.x - 60, 15, 4, Color(0.88, 0.92, 0.95, 0.9))
		txc(D.RAR[tier].n, r.get_center().x, r.end.y - 30, 14, rc, F())
		# 카드 바꾸기
		if rerolls > 0:
			var rb = Rect2(r.get_center().x - 32, r.end.y + 14, 64, 40)
			btns.append([rb, "reroll_" + str(i)])
			box(rb, Color("#2a2010"), Color("#c9a255"), 2.0, 8.0)
			draw_arc(rb.get_center(), 10, 0.5, 5.6, 16, Color("#ffd76a"), 3.0)
			var tip = rb.get_center() + Vector2.from_angle(0.5) * 10.0
			draw_colored_polygon(PackedVector2Array([tip + Vector2(-6, -2), tip + Vector2(5, -6), tip + Vector2(2, 5)]), Color("#ffd76a"))
	if rerolls > 0:
		pass

# 롤 증강처럼 등급별 테두리 (실버 · 골드 · 프리즘 · 전설)

# 롤 증강처럼 등급별 테두리 (실버 · 골드 · 프리즘 · 전설)
const FRAME = [["#eef1f5", "#8a94a2", "#dfe4ea", "#6a7482"], ["#fff1b0", "#c9962e", "#ffe08a", "#8a5a14"], [], ["#7ff0ff", "#1a6aa8", "#ffcc66", "#ff5a3a"], ["#ffb0a0", "#d01a2a", "#ff5a3a", "#3a0a12"]]

func _fcol(tier: int, s: float) -> Color:
	if tier == 2:
		return Color.from_hsv(fmod(s * 0.9 + T * 0.12, 1.0), 0.32, 1.0)
	var st: Array = FRAME[tier]
	var x = clampf(s, 0.0, 1.0) * (st.size() - 1)
	var i = mini(int(x), st.size() - 2)
	return Color(st[i]).lerp(Color(st[i + 1]), x - i)

func _rrect(r: Rect2, rad: float) -> PackedVector2Array:
	var p = PackedVector2Array()
	var cs = [[r.end.x - rad, r.position.y + rad, -PI / 2.0], [r.end.x - rad, r.end.y - rad, 0.0], [r.position.x + rad, r.end.y - rad, PI / 2.0], [r.position.x + rad, r.position.y + rad, PI]]
	for c in cs:
		for k in 7:
			p.append(Vector2(c[0], c[1]) + Vector2.from_angle(c[2] + k * PI / 12.0) * rad)
	return p

func _card_frame(r: Rect2, tier: int, hv: bool) -> void:
	var fs = func(p: Vector2) -> float: return ((p.x - r.position.x) / r.size.x * 0.6 + (p.y - r.position.y) / r.size.y) / 1.6
	var gc: Color = Color(D.RAR[tier].c)
	# 바깥 빛
	for k in 4:
		var g = r.grow(4.0 + k * 5.0)
		draw_colored_polygon(_rrect(g, 22.0 + k * 5.0), Color(gc, (0.10 if tier >= 1 else 0.05) * (1.0 if not hv else 1.6) * (1.0 - k * 0.22)))
	# 테두리 (그라데이션)
	var op = _rrect(r, 20.0)
	var oc = PackedColorArray()
	for p in op:
		oc.append(_fcol(tier, fs.call(p)))
	draw_polygon(op, oc)
	# 안쪽 판
	var ir = r.grow(-9.0)
	var ip = _rrect(ir, 14.0)
	var icc = PackedColorArray()
	for p in ip:
		icc.append(Color("#17282c").lerp(Color("#0a1216"), (p.y - ir.position.y) / ir.size.y))
	draw_polygon(ip, icc)
	if tier == 2:
		for k in 9:
			var xt = ir.position.x + 30.0 + k * (ir.size.x - 20.0) / 8.0 + fmod(T * 30.0, 30.0)
			var a = Vector2(clampf(xt, ir.position.x + 4, ir.end.x - 4), ir.position.y + 6)
			var b = Vector2(clampf(xt - ir.size.y * 0.5, ir.position.x + 4, ir.end.x - 4), ir.end.y - 6)
			draw_line(a, b, Color.from_hsv(fmod(k * 0.11 + T * 0.1, 1.0), 0.5, 1.0, 0.07), 14.0)
	if tier == 4:
		for k in 6:
			var yy = ir.position.y + fmod(T * 60.0 + k * ir.size.y / 6.0, ir.size.y)
			draw_line(Vector2(ir.position.x + 6, yy), Vector2(ir.end.x - 6, yy - 30), Color(1.0, 0.2, 0.25, 0.08), 6.0)
	if tier == 3:
		for k in 5:
			draw_circle(r.position + Vector2(r.size.x / 2.0, r.size.y * 0.27), 40.0 + k * 22.0, Color(0.35, 0.85, 1.0, 0.05))
	# 안쪽 장식선 · 모서리 다이아
	var lr = r.grow(-19.0)
	var lp = _rrect(lr, 8.0)
	lp.append(lp[0])
	var lc = PackedColorArray()
	for p in lp:
		lc.append(Color(_fcol(tier, fs.call(p)), 0.8))
	draw_polyline_colors(lp, lc, 1.5)
	for cpt in [lr.position, Vector2(lr.end.x, lr.position.y), Vector2(lr.position.x, lr.end.y), lr.end]:
		var col = _fcol(tier, fs.call(cpt))
		draw_colored_polygon(PackedVector2Array([cpt + Vector2(0, -7), cpt + Vector2(7, 0), cpt + Vector2(0, 7), cpt + Vector2(-7, 0)]), col)

func _wicon(c: Vector2, id: String, col: Color) -> void:
	match id:
		"blade":
			for k in 3:
				var a = T * 2.0 + k * TAU / 3.0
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
				var a = k * TAU / 5.0 - PI / 2.0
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

# 결과 타이틀 (승리 · 패배 · 무제한 기록): 큰 글자 + 양옆 장식선 + 영문 부제
func _end_banner(vs: Vector2, t: String, en: String, col: Color, a: float) -> void:
	var cy = vs.y * 0.24
	var k = clampf(end_t * 1.6, 0.0, 1.0)
	var sc = 1.0 + (1.0 - k) * 0.25
	var tw = FT().get_string_size(t, HORIZONTAL_ALIGNMENT_LEFT, -1, int(74 * sc)).x
	# 뒤쪽 빛 띠
	for i in 3:
		draw_rect(Rect2(vs.x / 2.0 - 300 + i * 60, cy - 50 + i * 5, 600 - i * 120, 62 - i * 10), Color(col, 0.03 * a))
	# 장식선 + 마름모
	var half = tw / 2.0 + 30.0
	var ln = 190.0 * k
	for sd in [-1.0, 1.0]:
		var x0 = vs.x / 2.0 + sd * half
		draw_line(Vector2(x0, cy - 24), Vector2(x0 + sd * ln, cy - 24), Color(col, 0.75 * a), 2.0)
		draw_line(Vector2(x0 + sd * 12, cy - 16), Vector2(x0 + sd * ln * 0.7, cy - 16), Color(col, 0.35 * a), 1.0)
		var d = Vector2(x0 + sd * ln, cy - 24)
		draw_colored_polygon(PackedVector2Array([d + Vector2(0, -6), d + Vector2(6, 0), d + Vector2(0, 6), d + Vector2(-6, 0)]), Color(col, a))
	txc(t, vs.x / 2.0 + 3, cy + 4, int(74 * sc), Color(0, 0, 0, 0.5 * a), FT())
	txc(t, vs.x / 2.0, cy, int(74 * sc), Color(col, a), FT())
	txc(en, vs.x / 2.0, cy - 76, 15, Color(col, 0.7 * a * k), F())

func _end_ui(vs: Vector2) -> void:
	end_t += get_process_delta_time()
	var a = clampf(end_t * 2.0, 0.0, 1.0)
	draw_rect(Rect2(Vector2.ZERO, vs), Color(0.02, 0.03, 0.06, 0.95 * a))
	if won:
		_end_banner(vs, "승리", "VICTORY", Color(1.0, 0.86, 0.42), a)
	elif mode_min <= 0:
		_end_banner(vs, "기록 " + _mmss(T), "ENDLESS", Color(0.55, 0.85, 1.0), a)
	elif res == "survive":
		_end_banner(vs, "생존", "SURVIVED", Color(0.82, 0.88, 0.95), a)
		txc("최종 수호자 체력 " + str(int(round((1.0 - fin_left) * 100.0))) + "% 깎음  ·  처치하면 승리", vs.x / 2.0, vs.y * 0.24 + 30, 14, Color(0.82, 0.88, 0.95, 0.8 * a), F())
	else:
		_end_banner(vs, "패배", "DEFEAT", Color(1.0, 0.36, 0.32), a)
	var s = "생존 %d:%02d     레벨 %d     처치 %d     동료 %d대" % [int(T / 60.0), int(T) % 60, lvl, kills, SQ.size()]
	txc(s, vs.x / 2.0, vs.y * 0.24 + 62, 20, Color(1, 1, 1, a), F())
	# 보상: 등급 · 숙련 · 결정 · 도전
	var y0r: float = vs.y * 0.24 + 84
	if END.has("none"):
		var pr0 = Rect2(vs.x / 2.0 - 300, y0r, 600, 64)
		box(pr0, Color(0.05, 0.07, 0.1, 0.9 * a), Color(1, 1, 1, 0.1 * a), 1.0, 12.0)
		txc("보상 없음", pr0.get_center().x, pr0.position.y + 28, 18, Color(1.0, 0.6, 0.55, a), FT())
		txc("시간 건너뛰기 사용 시 기록 제외" if END.has("skip") else "20분 버텨야 숙련도 · 결정 · 패스 보상을 받아", pr0.get_center().x, pr0.position.y + 50, 13, Color(1, 1, 1, 0.6 * a), F())
		y0r += 72.0
	elif not END.is_empty():
		var pr = Rect2(vs.x / 2.0 - 400, y0r, 800, 132)
		box(pr, Color(0.05, 0.07, 0.1, 0.9 * a), Color(1, 1, 1, 0.1 * a), 1.0, 12.0)
		var gq = clampf((end_t - 0.5) * 3.0, 0.0, 1.0)
		var gc = Color(END.gcol)
		var gsz = int(64 * (1.0 + (1.0 - gq) * 0.6))
		txc("판 등급", pr.position.x + 80, pr.position.y + 28, 13, Color(1, 1, 1, 0.55 * a), F())
		txc(str(END.grade), pr.position.x + 80, pr.position.y + 100, gsz, Color(gc, gq * a), FT())
		# 숙련도 바 (차오르기)
		var mq = clampf((end_t - 1.0) / 1.5, 0.0, 1.0)
		var pts = int(lerpf(float(END.p0), float(END.p1), ease(mq, 0.4)))
		var ml = mast_lv_of(pts)
		var nx: int = _mast_nx(ml, pts)
		var pv: int = _mast_pv(ml, pts)
		var bx0 = pr.position.x + 170
		tx(D.CHARS[P.ch].n + " 숙련 " + str(ml) + "   +" + _fmtn(int(END.mp)) + "점" + ("  (일일 도전 +20%)" if daily else ""), Vector2(bx0, pr.position.y + 34), 16, Color(0.48, 1.0, 0.83, a))
		var br = Rect2(bx0, pr.position.y + 46, 330, 10)
		draw_rect(br, Color(1, 1, 1, 0.1 * a))
		draw_rect(Rect2(br.position, Vector2(br.size.x * clampf(float(pts - pv) / maxf(1.0, float(nx - pv)), 0.0, 1.0), br.size.y)), Color(0.48, 1.0, 0.83, a))
		tx(_fmtn(pts) + " / " + _fmtn(nx), Vector2(bx0, pr.position.y + 76), 12, Color(1, 1, 1, 0.5 * a))
		if int(END.l1) > int(END.l0) and mq >= 1.0:
			txc("숙련 " + str(END.l1) + "단계 달성!  " + mast_reward(P.ch, int(END.l1)), bx0 + 165, pr.position.y + 104, 13, Color("#ffd76a"), F())
		# 결정
		_cry_icon(Vector2(bx0 + 12, pr.end.y - 14), 8.0)
		tx("+" + str(int(lerpf(0.0, float(END.cry), mq))) + ("   (일일 도전 보너스 +" + str(END.daily) + ")" if int(END.daily) > 0 else ""), Vector2(bx0 + 26, pr.end.y - 8), 15, Color(0.75, 0.97, 1.0, a))
		if END.has("bpx"):
			tx("패스 +" + str(END.bpx) + ("   레벨 " + str(END.bpl) + " 달성" if int(END.bpl) > int(END.bpl0) else ""), Vector2(bx0 + 170, pr.end.y - 8), 14, Color(1.0, 0.85, 0.42, a))
		# 도전 과제
		var ax = pr.position.x + 530
		tx("도전 과제", Vector2(ax, pr.position.y + 28), 13, Color(1, 1, 1, 0.55 * a))
		var al: Array = END.get("ach", [])
		if al.is_empty():
			tx("새로 달성한 도전 없음", Vector2(ax, pr.position.y + 54), 13, Color(1, 1, 1, 0.35 * a))
		for i in mini(al.size(), 4):
			tx("달성! " + str(al[i]), Vector2(ax, pr.position.y + 54 + i * 20), 13, Color(0.55, 0.89, 0.55, a))
		if str(END.get("ev", "")) != "":
			tx(str(END.ev), Vector2(ax, pr.position.y + 54 + mini(al.size(), 4) * 20), 13, Color(0.6, 1.0, 0.88, a))
		y0r += 140.0
	# 고른 증강
	if not taken.is_empty():
		txc("이번 판 증강", vs.x / 2.0, y0r + 14, 13, Color(1.0, 0.84, 0.42, 0.8 * a), F())
	var y = y0r + 38
	var cnt = {}
	var order: Array = []
	for t in taken:
		if not cnt.has(t[0]):
			order.append(t[0])
		cnt[t[0]] = int(cnt.get(t[0], 0)) + 1
	var line = ""
	var n = 0
	for nm in order:
		line += nm + (" ×" + str(cnt[nm]) if cnt[nm] > 1 else "") + "   "
		n += 1
		if n % 6 == 0:
			txc(line, vs.x / 2.0, y, 14, Color(1, 1, 1, 0.7 * a))
			y += 20
			line = ""
			if y > vs.y * 0.68:
				break
	if line != "" and y <= vs.y * 0.68:
		txc(line, vs.x / 2.0, y, 14, Color(1, 1, 1, 0.7 * a))
	var R: Dictionary = REC.get(P.ch, {})
	txc(D.CHARS[P.ch].n + " · " + mode_name(mode_min) + " 최고 기록  " + _mmss(float(R.get("best_" + str(mode_min), 0.0))) + "     최다 처치  " + str(int(R.get("kills", 0))), vs.x / 2.0, vs.y * 0.72, 16, Color("#ffd76a"))
	button(Rect2(vs.x / 2.0 - 250, vs.y * 0.78, 240, 56), "retry", "다시 하기", true)
	button(Rect2(vs.x / 2.0 + 10, vs.y * 0.78, 240, 56), "lobby", "로비로")

func _shot(name: String) -> void:
	await get_tree().process_frame
	await get_tree().process_frame
	var dir = ProjectSettings.globalize_path("res://shots")
	DirAccess.make_dir_recursive_absolute(dir)
	get_viewport().get_texture().get_image().save_png(dir + "/" + name + ".png")


# ── 증강 작은 아이콘 (화면 정보 · 일시정지) ──
# 과부하 변신 문양: 붉은 육각 코어 + 번개
func _ovl_glyph(c: Vector2, r: float) -> void:
	var hx = PackedVector2Array()
	for k in 6:
		hx.append(c + Vector2.from_angle(k * TAU / 6.0 + T * 0.4) * r)
	draw_colored_polygon(hx, Color("#3a0a12"))
	hx.append(hx[0])
	draw_polyline(hx, Color("#ff4a5a"), 3.0)
	draw_circle(c, r * 0.42, Color(1.0, 0.3, 0.3, 0.35 + 0.2 * sin(T * 6.0)))
	var s = r / 46.0
	draw_colored_polygon(PackedVector2Array([c + Vector2(6, -30) * s, c + Vector2(-14, 4) * s, c + Vector2(0, 4) * s, c + Vector2(-6, 30) * s, c + Vector2(14, -6) * s, c + Vector2(0, -6) * s]), Color("#ffe0d0"))

# 쿨타임 표시 (증강 · 아이템 아이콘 위에 시계 방향으로 걷히는 어둠)
var CDV = {}
func cdreg(k: String, dur: float) -> void:
	CDV[k] = [T + dur, dur]

func cdfrac(k: String) -> float:
	if not CDV.has(k):
		return 0.0
	return clampf((float(CDV[k][0]) - T) / maxf(0.01, float(CDV[k][1])), 0.0, 1.0)

func _cd_sweep(r: Rect2, k: String) -> void:
	var f := cdfrac(k)
	if f <= 0.0:
		return
	var c := r.get_center()
	var rad := r.size.x * 0.75
	var pts := PackedVector2Array([c])
	var n := 24
	for i in n + 1:
		pts.append(c + Vector2.from_angle(-PI / 2.0 + TAU * (1.0 - f) + TAU * f * i / n) * rad)
	var cl := PackedVector2Array([r.position, Vector2(r.end.x, r.position.y), r.end, Vector2(r.position.x, r.end.y)])
	var res := Geometry2D.intersect_polygons(pts, cl)
	for poly in res:
		draw_colored_polygon(poly, Color(0, 0, 0, 0.6))
	if float(CDV[k][1]) < 1e8:
		txc(str(int(ceil(float(CDV[k][0]) - T))), c.x, c.y + 5, 13, Color.WHITE, FT())

func _aug_icon(p: Vector2, s: float, t: Array) -> void:
	var rc = Color(D.RAR[int(t[1])].c)
	var r = Rect2(p - Vector2(s, s) / 2.0, Vector2(s, s))
	box(r, Color("#101a20"), rc, 2.0, 6.0)
	var g: String = {"w": "W", "s": "▲", "o": "◎", "b": "◆", "c": "●", "L": "★", "heal": "+"}.get(t[2], "?")
	var col = rc
	var c = r.get_center()
	if t[2] == "w" and D.WEAPONS.has(t[3]):
		# 무기: 그 무기 그림
		draw_set_transform_matrix(bx * Transform2D(0.0, Vector2.ONE * (s / 130.0), 0.0, c))
		_wicon(Vector2.ZERO, t[3], Color(D.WEAPONS[t[3]].col))
		draw_set_transform_matrix(bx)
		return
	if t[2] == "b" and D.BOTS.has(t[3]):
		bot_art(c, t[3], -PI / 2.0, s / 34.0, Color(D.BOTS[t[3]].col))
		return
	if t[2] == "X":
		_ovl_glyph(c, s * 0.42)
		return
	if t[2] == "O":
		var ok: String = "ad"
		for a in D.OVL_UP:
			if a[0] == t[3]:
				ok = a[3]
		draw_set_transform_matrix(bx * Transform2D(0.0, Vector2.ONE * (s / 17.0), 0.0, c))
		_stat_icon(Vector2.ZERO, ok, rc)
		draw_set_transform_matrix(bx)
		return
	if t[2] == "s" and D.STATS.has(t[3]):
		draw_set_transform_matrix(bx * Transform2D(0.0, Vector2.ONE * (s / 17.0), 0.0, c))
		_stat_icon(Vector2.ZERO, str(D.STATS[t[3]].k), rc)
		draw_set_transform_matrix(bx)
		return
	txc(g, c.x, c.y + s * 0.2, int(s * 0.5), col, FT())

# 체력바 위: 지금 켜져 있는 것들 한 줄 (루미 · 각성 · 패시브 스택 · 버프)
var hud_pt = ""
func _probe():
	if not touch_ui:
		return get_viewport().get_mouse_position()
	if tip_p != null and Time.get_ticks_msec() * 0.001 - tip_t0 > 0.25:
		return tip_p
	return null

func _chip_desc(s0: String) -> String:
	var C: Dictionary = D.CHARS[P.ch]
	if s0.begins_with("각성"):
		var al: int = int(AW.lv)
		var o: String = "전용 무기 · 특화 증강을 모으면 단계가 올라가."
		for k in 3:
			var aw: Array = D.AWAKE[P.ch][k]
			o += "\n" + ["I", "II", "III"][k] + " " + str(aw[0]) + (" (켜짐)" if al > k else "") + " · " + str(aw[1])
		return o
	if s0 == hud_pt:
		for ab in D.ABIL[P.ch]:
			if ab[0] == "P" and s0.contains(str(ab[1]).substr(0, 2)):
				return str(ab[1]) + " · " + str(ab[2])
		return str(C.p)
	if s0.begins_with("돌 "):
		return "주운 폭탄 돌. 하나당 마법력 +1%, 최대 30개 (+30%). 판 끝나면 사라져."
	if s0.begins_with("보호막"):
		return "피해를 먼저 막아주는 보호막."
	if s0.begins_with("가열"):
		return "평타를 맞힐 때마다 공격 속도 +2% (최대 10번 · 2초)"
	if s0 == "가속":
		return "처치하면 잠깐 빨라져."
	if s0 == "치명 질주":
		return "치명타 확률이랑 공격 속도가 잠깐 올라가."
	if s0.begins_with("굳기"):
		return "굳어 있는 동안 무적, 대신 못 움직이고 공격도 못 해."
	if s0.begins_with("영혼"):
		return "처치할 때마다 쌓이는 영구 마법력."
	if LS.has("key"):
		for kk in D.LUMI[LS.main].key:
			if kk[0] == LS.key and kk[1] == s0:
				return "루미 핵심 · " + str(kk[2]) if kk.size() > 2 else "루미 핵심 능력"
	return ""

func _simple_tip(at: Vector2, title: String, ds: String, col: Color) -> void:
	var vs: Vector2 = get_viewport_rect().size
	var w = 340.0
	var lines: float = 0.0
	for ln in ds.split("\n"):
		lines += ceilf(FM().get_string_size(ln, HORIZONTAL_ALIGNMENT_LEFT, -1, 13).x / (w - 28.0) + 0.1)
	var h = 46.0 + lines * 18.0
	var r = Rect2(at - Vector2(w / 2.0, h + 10.0), Vector2(w, h))
	r.position.x = clampf(r.position.x, 8.0, vs.x - 8.0 - w)
	r.position.y = maxf(8.0, r.position.y)
	box(r, Color("#0b1118", 0.98), col, 2.0, 10.0)
	tx(title, r.position + Vector2(14, 26), 16, col)
	var yy = r.position.y + 44.0
	for ln in ds.split("\n"):
		yy += wtxt(FM(), r.position.x + 14, yy, ln, w - 28.0, 13, 4, Color(1, 1, 1, 0.88), HORIZONTAL_ALIGNMENT_LEFT)

func _buff_row(hr: Rect2) -> void:
	var C: Dictionary = D.CHARS[P.ch]
	var chips: Array = []   # [글, 색]
	if P.ch == "miner" and float(P.get("rk_ap", 0.0)) > 0.0:
		chips.append(["돌 " + str(int(round(float(P.rk_ap) * 100.0))) + "/30", Color("#d0a0ff")])
	if LS.has("key"):
		var lkn = "루미"
		for kk in D.LUMI[LS.main].key:
			if kk[0] == LS.key:
				lkn = kk[1]
		chips.append([lkn, Color(D.LUMI[LS.main].c)])
	chips.append(["각성 " + ["0", "I", "II", "III"][int(AW.lv)], Color(C.col) if int(AW.lv) > 0 else Color(1, 1, 1, 0.5)])
	if hud_pt != "":
		chips.append([hud_pt, Color(C.col)])
	if float(P.get("shd", 0.0)) > 0.0:
		chips.append(["보호막 " + str(int(P.shd)), Color("#7ad8ff")])
	if int(P.get("heat", 0)) > 0:
		chips.append(["가열 " + str(int(P.heat)), Color("#ffd76a")])
	if float(P.get("kspd", 0.0)) > 0.0:
		chips.append(["가속", Color("#5ad8ff")])
	if float(P.get("rush", 0.0)) > 0.0:
		chips.append(["치명 질주", Color("#ff5a6a")])
	if float(P.get("stasis", 0.0)) > 0.0:
		chips.append(["굳기 " + String.num(float(P.stasis), 1), Color("#ffd25a")])
	if uq("u_soul"):
		chips.append(["영혼 +" + String.num(float(P.get("soul", 0.0)) * 100.0, 1) + "%", Color("#c08cff")])
	var fs := 13
	var ws: Array = []
	var tot := 0.0
	for c in chips:
		var w: float = F().get_string_size(str(c[0]), HORIZONTAL_ALIGNMENT_LEFT, -1, fs).x + 18.0
		ws.append(w)
		tot += w + 6.0
	var x := hr.get_center().x - (tot - 6.0) / 2.0
	var y := hr.position.y - 32.0
	var pv = _probe()
	var hov := -1
	var hov_r := Rect2()
	for i in chips.size():
		var r := Rect2(x, y, ws[i], 24)
		box(r, Color(0.03, 0.05, 0.08, 0.78), Color(chips[i][1], 0.55), 1.0, 7.0)
		txc(str(chips[i][0]), r.get_center().x, r.get_center().y + 5, fs, chips[i][1], F())
		tipz.append(r.grow(4.0))
		if pv != null and r.grow(2.0).has_point(pv):
			hov = i
			hov_r = r
		x += ws[i] + 6.0
	if hov >= 0:
		var ds: String = _chip_desc(str(chips[hov][0]))
		if ds != "":
			_simple_tip(Vector2(hov_r.get_center().x, hov_r.position.y), str(chips[hov][0]), ds, chips[hov][1])

func _stat_lines() -> Array:
	var C: Dictionary = D.CHARS[P.ch]
	var L: Array = []
	L.append(["공격력", "+" + str(int(round((dmg_ad() - 1.0) * 100.0))) + "%", Color("#ff9a4a"), "ad"])
	L.append(["마법력", "+" + str(int(round((dmg_ap() - 1.0) * 100.0))) + "%", Color("#b07aff"), "ap"])
	L.append(["마법 관통", "+" + str(int(round(ST.apen * 100.0))) + "%", Color("#d07aff"), "apen"])
	L.append(["공격 속도", "+" + str(int(round((aspd_mul() - 1.0) * 100.0))) + "%", Color("#ffd76a"), "aspd"])
	L.append(["치명타", str(int(round(ST.crit * 100.0))) + "% · ×" + String.num(ST.critd, 2), Color("#ff5a6a"), "crit"])
	L.append(["이동 속도", "+" + str(int(round((max_speed() / float(C.sp) - 1.0) * 100.0))) + "%", Color("#5ad8ff"), "spd"])
	L.append(["최대 체력", str(int(P.mh)) + " (+" + str(int(round((P.mh / float(C.hp) - 1.0) * 100.0))) + "%)", Color("#4cd06a"), "hp"])
	L.append(["방어 · 회피", str(int(ST.armor)) + " · " + str(int(round(ST.dodge * 100.0))) + "%", Color("#c8ccd8"), "armor"])
	if ST.reflect > 0.0 or ST.ls > 0.0:
		L.append(["반사 · 흡혈", str(int(round(ST.reflect * 100.0))) + "% · " + str(int(round(ST.ls * 100.0))) + "%", Color("#a8d060"), ""])
	return L

# 상세창: 부가 능력치까지 전부
func _stat_full() -> Array:
	var L: Array = _stat_lines().filter(func(x): return x[0] != "반사 · 흡혈")
	var g := func(n: String, v: String, c: String, k: String = ""):
		L.append([n, v, Color(c), k])
	g.call("흡혈", str(int(round(ST.ls * 100.0))) + "%", "#ff7a8a", "ls")
	g.call("반사", str(int(round(ST.reflect * 100.0))) + "%", "#a8d060", "reflect")
	g.call("쿨타임 감소", str(int(round((1.0 - cd_mul()) * 100.0))) + "%", "#9ae8ff", "cd")
	g.call("범위", "+" + str(int(round((area() - 1.0) * 100.0))) + "%", "#7affd4", "area")
	g.call("초당 회복", String.num(ST.regen, 1), "#8be28b", "regen")
	g.call("받는 회복", "+" + str(int(round((float(ST.heal) - 1.0) * 100.0))) + "%", "#8be28b", "heal")
	g.call("받는 피해", str(int(round((float(ST.dmg_in) - 1.0) * 100.0))) + "%", "#c8ccd8", "")
	if ST.shield > 0.0:
		g.call("보호막", str(int(ST.shield)), "#7ad8ff", "shield")
	if ST.exec > 0.0:
		g.call("처형", str(int(round(ST.exec * 100.0))) + "% 이하", "#ff4a5a", "exec")
	g.call("경험치 · 골드", "+" + str(int(round((float(ST.xpm) - 1.0) * 100.0))) + "% · +" + str(int(round((float(ST.goldm) - 1.0) * 100.0))) + "%", "#ffd76a", "")
	return L

func _hud(vs: Vector2) -> void:
	var C: Dictionary = D.CHARS[P.ch]
	if tut and cards.is_empty():
		_tut_ui(vs)
	_offscreen_arrows(vs)
	if lumi_view and LS.has("key"):
		_lumi_list(Vector2(306, 88), 330)
	# 경험치 · 시간
	box(Rect2(vs.x / 2.0 - 80, 14, 160, 62), Color(0.03, 0.05, 0.08, 0.6), Color(0, 0, 0, 0), 0.0, 14.0)
	txc("%d:%02d" % [int(T / 60.0), int(T) % 60], vs.x / 2.0, 46, 30, Color.WHITE, FT())
	var sub_t: String = (mode_name(mode_min) + " 모드 · Lv " + str(lvl)) if mode_min > 0 else ("무제한 · 최고 " + _mmss(float(REC.get(P.ch, {}).get("best_0", 0.0))) + " · Lv " + str(lvl))
	if ovl > 0:
		sub_t = "과부하 " + str(ovl) + "단계 · Lv " + str(lvl)
	txc(sub_t, vs.x / 2.0, 68, 13, Color("#ff8a7a") if ovl > 0 else Color(1, 1, 1, 0.7))
	if ovl > 0 and not CU.is_empty():
		var cl: Array = []
		for a in D.CURSES:
			if CU.has(a[0]):
				cl.append(a[1])
		txc("저주  " + " · ".join(cl), vs.x / 2.0, 94, 12, Color(1.0, 0.55, 0.5, 0.85), F())
	if daily and ovl == 0 and not fin_on and float(msg_t) <= 0.0 and not E.any(func(q): return q.t == "boss" and q.hp > 0):
		var dsp0 = daily_spec()
		var dl: String = "일일 도전  ·  저주 " + _curse_name(str(dsp0.cu)) + "  ·  목표 " + mode_name(mode_min) + " 버티기"
		var dw: float = FM().get_string_size(dl, HORIZONTAL_ALIGNMENT_LEFT, -1, 13).x + 28.0
		box(Rect2(vs.x / 2.0 - dw / 2.0, 82, dw, 24), Color(0.2, 0.05, 0.05, 0.6), Color(1.0, 0.5, 0.45, 0.4), 1.0, 12.0)
		txc(dl, vs.x / 2.0, 99, 13, Color(1.0, 0.7, 0.62), FM())
	if fin_on:
		var fe = null
		for q in E:
			if q.get("fin", false):
				fe = q
		if fe != null:
			var bw = minf(560.0, vs.x * 0.5)
			var br = Rect2(vs.x / 2.0 - bw / 2.0, 104, bw, 16)
			var ot: float = T - win_t()
			txc("최종 수호자" + ("   폭주 +" + _mmss(ot) if ot > 0.0 else "   " + _mmss(maxf(0.0, -ot)) + " 안에 처치"), vs.x / 2.0, 98, 14, Color("#ff5a4a") if ot > 0.0 else Color("#ffcc55"), F())
			draw_rect(br.grow(2.0), Color(0, 0, 0, 0.7))
			draw_rect(Rect2(br.position, Vector2(bw * clampf(fe.hp / fe.mh, 0.0, 1.0), br.size.y)), Color("#ff3a4a") if ot > 0.0 else Color("#ffb03a"))
			draw_line(Vector2(br.position.x + bw * 0.5, br.position.y), Vector2(br.position.x + bw * 0.5, br.end.y), Color(0, 0, 0, 0.6), 2.0)
	if not fin_on:
		var bb = null
		for q in E:
			if q.t == "boss" and q.hp > 0 and str(q.get("bk", "")) != "":
				bb = q
		if bb != null:
			var bw2 = minf(480.0, vs.x * 0.42)
			var br2 = Rect2(vs.x / 2.0 - bw2 / 2.0, 104, bw2, 12)
			txc(str(bb.bn), vs.x / 2.0, 98, 15, Color("#ff7a6a"), F())
			draw_rect(br2.grow(2.0), Color(0, 0, 0, 0.7))
			draw_rect(Rect2(br2.position, Vector2(bw2 * clampf(bb.hp / bb.mh, 0.0, 1.0), br2.size.y)), Color("#ff4a5a"))
			if str(bb.bk) == "splitter" and not bb.get("split", false):
				draw_line(Vector2(br2.position.x + bw2 * 0.5, br2.position.y), Vector2(br2.position.x + bw2 * 0.5, br2.end.y), Color(1, 1, 1, 0.5), 2.0)
	if not banner.is_empty() and ovl_cine <= 0.0:
		var bt: float = T - float(banner.get("t0", -99.0))
		if bt >= 0.0 and bt < 3.0:
			var ba = clampf(minf(bt * 4.0, (3.0 - bt) * 2.0), 0.0, 1.0)
			var bc = Color(banner.c)
			draw_rect(Rect2(0, vs.y * 0.3 - 50, vs.x, 100), Color(0, 0, 0, 0.45 * ba))
			txc(banner.s, vs.x / 2.0, vs.y * 0.3 + 10, 54, Color(bc, ba), FT())
			txc(banner.sub, vs.x / 2.0, vs.y * 0.3 + 40, 16, Color(1, 1, 1, 0.85 * ba), F())
	# 오른쪽 위: 처치 · 돈 · 상점 · 일시정지
	button(Rect2(vs.x - 60, 20, 44, 40), "pause", "Ⅱ", false, 18)
	var sb = Rect2(vs.x - 196, 20, 128, 40)
	btns.append([sb, "shop"])
	box(sb, Color("#2a2010"), Color("#ffd76a"), 2.0, 10.0)
	txc("상점  " + str(gold), sb.get_center().x, sb.get_center().y + 7, 18, Color("#ffd76a"), FT())
	box(Rect2(vs.x - 340, 24, 132, 32), Color(0.03, 0.05, 0.08, 0.6), Color(0, 0, 0, 0), 0.0, 10.0)
	tx("처치 " + str(kills), Vector2(vs.x - 330, 46), 16, Color("#ffd0c0"))
	if inf_gold:
		tx("테스트 · 무한 골드", Vector2(vs.x - 330, 66), 12, Color("#ff8a6a"))
	# 왼쪽: 캐릭터 · 패시브 · 능력치 창
	var pt = ""
	match P.ch:
		"guard": pt = "분쇄 " + str(P.rage) + " / " + str(ST.rage_need)
		"snipe": pt = "집중 " + str(int(P.focus * 100.0)) + "%"
		"runner": pt = "질주 " + str(int(P.stk)) + "/" + str(run_max()) + " · 초당 " + str(int(round(float(P.get("mrate", 0.0))))) + "발" + ("  폭주" if P.burst > 0.0 else "")
		"miner":
			var mc = miner_c()
			pt = "광산 " + str(int(P.get("mined", 0))) + " · " + str(int(mc.x * 100)) + ":" + str(int(mc.y * 100))
		"medic": pt = "적 체력 " + String.num(medic_pct(int(W.get("pulse", 1))) * 100.0, 1) + "% 피해"
		"pyro": pt = ""
		"grav": pt = "블랙홀 " + ("준비" if float(P.get("hole_cd", 0.0)) <= 0.0 else str(int(ceil(float(P.get("hole_cd", 0.0))))) + "초")
		"eng": pt = "포탑 " + str((P.get("tur", []) as Array).size()) + "/" + str(_tur_max())
		"shadow": pt = "연속 " + str(int(P.get("sh_combo", 0))) + ("  도약" if float(P.get("sh_cd", 0.0)) <= 0.0 else "")
	hud_pt = pt
	var lines = _core_stats()
	var ph = 62.0 + lines.size() * 22.0 + 12.0
	box(Rect2(14, 22, 236, ph), Color(0.03, 0.05, 0.08, 0.78), Color(1, 1, 1, 0.1), 1.0, 10.0)
	var ttl: String = C.n + (" · " + pt if pt != "" else "")
	var tsz = 15
	while tsz > 10 and F().get_string_size(ttl, HORIZONTAL_ALIGNMENT_LEFT, -1, tsz).x > 182.0:
		tsz -= 1
	tx(ttl, Vector2(26, 46), tsz, Color(C.col))
	if LS.has("key"):
		lumi_glyph(Vector2(232, 40), LS.key, 11.0, Color(D.LUMI[LS.main].c))
		btns.append([Rect2(216, 24, 32, 32), "lumiv"])
	if P.ch == "runner":
		var fr: float = P.stk / float(run_max())
		draw_rect(Rect2(26, 52, 190, 4), Color(1, 1, 1, 0.12))
		draw_rect(Rect2(26, 52, 190 * fr, 4), Color("#ff6a3a") if P.burst > 0.0 else Color(C.col))
	var y = 76.0
	for L in lines:
		_stat_icon(Vector2(34, y - 5), L[3], L[2])
		tx(L[0], Vector2(48, y), 13, Color(1, 1, 1, 0.75))
		tx(L[1], Vector2(120, y), 15, L[2], HORIZONTAL_ALIGNMENT_RIGHT, 118)
		y += 22.0
	# 각성 게이지
	var alv: int = int(AW.lv)
	var need: Array = D.AWAKE_NEED
	var p0: int = 0 if alv == 0 else int(need[alv - 1])
	var p1: int = int(need[mini(alv, 2)])
	var afr: float = 1.0 if alv >= 3 else clampf(float(int(AW.pts) - p0) / float(p1 - p0), 0.0, 1.0)
	for k in 3:
		var dc = Vector2(32 + k * 14, y - 4)
		draw_colored_polygon(PackedVector2Array([dc + Vector2(0, -6), dc + Vector2(5, 0), dc + Vector2(0, 6), dc + Vector2(-5, 0)]), Color(C.col) if k < alv else Color(1, 1, 1, 0.15))
	tx("각성 " + str(alv) + ("  MAX" if alv >= 3 else ""), Vector2(78, y), 13, Color(C.col) if alv > 0 else Color(1, 1, 1, 0.6))
	draw_rect(Rect2(160, y - 9, 76, 6), Color(1, 1, 1, 0.12))
	draw_rect(Rect2(160, y - 9, 76 * afr, 6), Color(C.col))
	# 상세 (누르고 있는 동안)
	var db = Rect2(256, 22, 40, 40)
	btns.append([db, "detail"])
	box(db, Color("#16202c") if not detail_hold else Color("#2a3a4a"), Color(1, 1, 1, 0.25), 1.5, 8.0)
	txc("+%", db.get_center().x, db.get_center().y + 6, 15, Color("#ffd76a"), FT())
	if detail_hold:
		var dl = _stat_full()
		var dh = 40.0 + dl.size() * 21.0
		box(Rect2(256, 68, 250, dh), Color(0.03, 0.05, 0.08, 0.95), Color("#ffd76a", 0.5), 1.5, 10.0)
		tx("상세 · 기본 대비 +%", Vector2(268, 92), 13, Color("#ffd76a"))
		var yy = 114.0
		var ef: Array = C.eff
		for L in dl:
			tx(L[0] + (" ★" if ef.has(L[3]) else ""), Vector2(268, yy), 13, Color(1, 1, 1, 0.75))
			tx(L[1], Vector2(380, yy), 14, L[2], HORIZONTAL_ALIGNMENT_RIGHT, 114)
			yy += 21.0
	# 먹은 증강 아이콘 줄 (마우스를 올리면 설명)
	var ax = 16.0
	var ay = 22.0 + ph + 12.0
	tipz.clear()
	var pv = _probe()
	var mp: Vector2 = pv if pv != null else Vector2(-999, -999)
	hov_aug = -1
	var per_row = 8
	for i in taken.size():
		var p = Vector2(ax + 15 + (i % per_row) * 29, ay + 15 + int(i / per_row) * 29)
		_aug_icon(p, 26.0, taken[i])
		_cd_sweep(Rect2(p - Vector2(13, 13), Vector2(26, 26)), str(taken[i][3]))
		tipz.append(Rect2(p - Vector2(14, 14), Vector2(28, 28)))
		if Rect2(p - Vector2(13, 13), Vector2(26, 26)).has_point(mp):
			hov_aug = i
	if hov_aug >= 0:
		var t: Array = taken[hov_aug]
		var nn2: int = taken.filter(func(q): return q[0] == t[0]).size()
		_aug_tip(mp + Vector2(16, 12), t, nn2, vs)
	# 아래 가운데: 큰 체력 바 · 오른쪽 아래: 아이템 6칸
	var hw = minf(420.0, vs.x * 0.36)
	var hr = Rect2(vs.x / 2.0 - hw / 2.0, vs.y - 96, hw, 22)
	box(hr.grow(3.0), Color(0, 0, 0, 0.65), Color(1, 1, 1, 0.15), 1.0, 8.0)
	var hp_r = clampf(P.hp / P.mh, 0.0, 1.0)
	draw_rect(Rect2(hr.position, Vector2(hw * hp_r, 22)), Color("#e8504a") if hp_r < 0.3 else Color("#4cd06a"))
	txc(str(int(maxf(0.0, P.hp))) + " / " + str(int(P.mh)), hr.get_center().x, hr.get_center().y + 7, 16, Color.WHITE, FT())
	var xr = Rect2(hr.position.x, hr.end.y + 6, hw, 7)
	draw_rect(xr, Color(0, 0, 0, 0.6))
	draw_rect(Rect2(xr.position, Vector2(hw * clampf(xp / need(), 0.0, 1.0), 7)), Color("#5ad8ff"))
	if P.ch == "pyro":
		_pyro_gauge(Rect2(hr.position.x, xr.end.y + 5, hw, 9))
	_buff_row(hr)
	box(Rect2(hr.position.x - 66, hr.position.y - 3, 58, 28), Color(0.03, 0.05, 0.08, 0.75), Color(1, 1, 1, 0.15), 1.0, 8.0)
	txc("Lv " + str(lvl), hr.position.x - 37, hr.position.y + 17, 16, Color("#9ae8ff"), FT())
	var iw = 38.0
	var ix = vs.x - (6 * iw + 5 * 5) - 16.0
	var keys = INV.keys()
	_act_ui(vs)
	keys = keys.filter(func(k): return not _is_act(k))
	var mp2 = get_viewport().get_mouse_position()
	var tipid = ""
	var tipr = Rect2()
	for i in SLOT_N:
		var r = Rect2(ix + (i % 6) * (iw + 5), vs.y - 62 - (1 - int(i / 6)) * (iw + 5), iw, iw)
		if i < keys.size():
			btns.append([r, "htip_" + keys[i]])
			if (touch_ui and hud_tip == keys[i]) or (not touch_ui and r.has_point(mp2)):
				tipid = keys[i]
				tipr = r
		if i < keys.size():
			item_tile(r, keys[i], int(INV[keys[i]]), false, false)
			var itk: Dictionary = D.ITEMS[keys[i]]
			_cd_sweep(r, "shield" if itk.k == "shield" else (str(itk.u[0]) if itk.has("u") else ""))
		else:
			box(r, Color(0.05, 0.07, 0.1, 0.8), Color(1, 1, 1, 0.15), 1.0, 6.0)
	if tipid != "":
		_item_tip(tipid, tipr, vs)
	# 군단
	if not SQ.is_empty():
		var ntp = 0
		for k in D.BOTS:
			if SQ.any(func(b): return b.k == k):
				ntp += 1
		var bxr = Rect2(16, vs.y - 64, 16 + 62 * ntp, 48)
		box(bxr, Color(0.03, 0.05, 0.08, 0.7), Color(1, 1, 1, 0.12), 1.0, 10.0)
		box(Rect2(18, vs.y - 86, 96, 22), Color(0.03, 0.05, 0.08, 0.6), Color(0, 0, 0, 0), 0.0, 6.0)
		tx("군단 " + str(SQ.size()) + "/" + str(ST.sqcap), Vector2(26, vs.y - 70), 13, Color("#9fb0c0"))
		var x = 40.0
		for k in D.BOTS:
			var n = 0
			for b in SQ:
				if b.k == k:
					n += int(pow(3, int(b.star) - 1))
			if n == 0:
				continue
			bot_art(Vector2(x, vs.y - 40), k, -PI / 2.0, 0.9, Color(D.BOTS[k].col))
			tx("×" + str(n), Vector2(x + 17, vs.y - 34), 13, Color.WHITE)
			x += 62.0
	# 시너지
	var sy = 84.0
	var shown = false
	var on_n = syn.keys().filter(func(q): return syn[q] > 0).size()
	for k in D.TAGS:
		var n: int = syn_n(k) if syn.get(k, 0) > 0 else 0
		if n <= 0:
			continue
		if not shown:
			box(Rect2(vs.x - 266, 72, 250, 22 + 22 * on_n), Color(0.03, 0.05, 0.08, 0.7), Color(1, 1, 1, 0.12), 1.0, 10.0)
			shown = true
		var on = n >= 3
		tx(D.TAGS[k].n, Vector2(vs.x - 254, sy + 12), 14, Color(D.TAGS[k].c) if on else Color("#c8d0d8"))
		for i in 5:
			draw_circle(Vector2(vs.x - 120 + i * 16, sy + 7), 5, (Color(D.TAGS[k].c) if on else Color("#9fb0c0")) if i < n else Color(1, 1, 1, 0.15))
		sy += 22.0
	_dmg_panel(Rect2(vs.x - 266, (72.0 + 22.0 + 22.0 * on_n + 8.0) if shown else 76.0, 250, 0), 5, false)
	if msg_t > 0.0:
		txc(msg_s, vs.x / 2.0, 104, 19, Color(1.0, 0.9, 0.6, minf(1.0, msg_t * 2.0)))
	if joy_on:
		draw_circle(joy_o, 60, Color(1, 1, 1, 0.08))
		draw_arc(joy_o, 60, 0, TAU, 32, Color(1, 1, 1, 0.25), 2.0)
		draw_circle(joy_o + (joy_p - joy_o).limit_length(60.0), 24, Color(1, 1, 1, 0.3))

const SHOP_TAB = [["all", "전체"], ["rec", "추천"], ["myth", "신화"], ["mat", "재료"], ["comp", "하위"], ["atk", "물리"], ["mag", "마법"], ["def", "방어"], ["util", "유틸"], ["act", "사용"], ["rob", "전용"]]
const TIER_N = {"mat": "재료", "comp": "하위", "core": "코어", "acomp": "사용 · 하위", "act": "사용 · 코어", "rmat": "전용 재료", "rcore": "전용 코어", "myth": "신화"}
func _tab_has(id: String) -> bool:
	var it: Dictionary = D.ITEMS[id]
	match shop_tab:
		"all": return true
		"mat": return it.t == "mat"
		"comp": return it.t == "comp"
		"act": return it.t in ["acomp", "act"]
		"rob": return it.t in ["rmat", "rcore"]
		"myth": return it.t == "myth"
		"rec": return (D.REC_BUILD.get(P.ch, []) as Array).has(id)
	return it.t == "core" and it.cat == shop_tab

var shop_q = ""
var buy_fx_id := ""
var buy_fx_t := -99.0
var hud_tip = ""
var shop_le: LineEdit

func _item_desc(id: String, _lv: int = 1) -> String:
	var it0: Dictionary = D.ITEMS[id]
	var parts: Array = []
	for k in it0.s:
		if scene == "game" and (D.NOSTAT[P.ch] as Array).has(k) and parts.size() > 0:
			continue
		parts.append(_stat_txt(str(k), float(it0.s[k])))
	var o: String = " · ".join(parts)
	if str(it0.k) == "act":
		o += "\n사용 · " + str(it0.d) + (" (재사용 " + str(int(it0.cd)) + "초)" if float(it0.cd) < 900.0 else "")
	if it0.has("u"):
		o += "\n고유 · " + str(it0.u[1]) + ": " + str(it0.u[2])
	if it0.has("keep"):
		var kn: Array = []
		for f in it0.from:
			if D.ITEMS[f].has("u") and (it0.keep as Array).has(D.ITEMS[f].u[0]):
				kn.append(str(D.ITEMS[f].u[1]))
		o += "\n이어받음 · " + ", ".join(kn) + " (재료 고유 효과 유지)"
	if str(it0.get("t", "")) == "myth":
		o += "\n신화 · 한 판에 1개만"
	return o

func _stat_txt(k: String, v: float) -> String:
	var x: float = v * (eff(k) if scene == "game" else 1.0)
	var nm: Array = BONUS_N.get(k, [k, ""])
	match k:
		"rage": return "분쇄 피격 -1"
		"exec": return "처형 " + str(int(round(v * 100.0))) + "%"
		"shield": return "보호막 최대 체력 " + str(int(round(x * 100.0))) + "%"
		"sq": return "동료 공격력 +" + str(int(round(x * 100.0))) + "%"
		"xp": return "경험치 +" + str(int(round(x * 100.0))) + "%"
		"apen": return "마법 관통 +" + str(int(round(x * 100.0))) + "%"
		"area": return "범위 +" + str(int(round(x * 100.0))) + "%"
		"heal": return "받는 회복 +" + str(int(round(x * 100.0))) + "%"
	if nm[1] == "%":
		return nm[0] + ("  -" if k == "cd" else " +") + str(int(round(x * 100.0))) + "%"
	return nm[0] + " +" + (String.num(x, 1) if x < 10.0 and x != round(x) else str(int(round(x))))

func _shop_search(vs: Vector2, on: bool) -> void:
	if shop_le == null:
		if not on:
			return
		var cl = CanvasLayer.new()
		cl.layer = 5
		add_child(cl)
		shop_le = LineEdit.new()
		shop_le.placeholder_text = "아이템 검색  (예: 체력, 쿨타임, 보호막)"
		shop_le.add_theme_font_override("font", F())
		shop_le.add_theme_font_size_override("font_size", 16)
		shop_le.clear_button_enabled = true
		if touch_ui:
			shop_le.mouse_filter = Control.MOUSE_FILTER_IGNORE
		var sb = StyleBoxFlat.new()
		sb.bg_color = Color("#0e161e")
		sb.border_color = Color("#c9a255", 0.6)
		sb.set_border_width_all(2)
		sb.set_corner_radius_all(10)
		sb.content_margin_left = 14
		shop_le.add_theme_stylebox_override("normal", sb)
		shop_le.add_theme_stylebox_override("focus", sb)
		shop_le.text_changed.connect(func(t2): shop_q = t2; shop_sel = "")
		cl.add_child(shop_le)
	shop_le.visible = on
	if on:
		shop_le.position = Vector2(200, 42)
		shop_le.size = Vector2(minf(420.0, vs.x - 640.0), 40)
	elif shop_le.has_focus():
		shop_le.release_focus()

func _rec_star(c: Vector2, r: float, dim: bool = false) -> void:
	var pts = PackedVector2Array()
	for i in 10:
		var a: float = -PI / 2.0 + i * PI / 5.0
		pts.append(c + Vector2.from_angle(a) * (r if i % 2 == 0 else r * 0.45))
	draw_colored_polygon(pts, Color("#1a1206"))
	var pts2 = PackedVector2Array()
	for q in pts:
		pts2.append(c + (q - c) * 0.78)
	draw_colored_polygon(pts2, Color("#ffd76a", 0.4) if dim else Color("#ffd76a"))

func _shop_ui(vs: Vector2) -> void:
	draw_rect(Rect2(Vector2.ZERO, vs), Color(0.02, 0.03, 0.06, 0.95))
	var pr = Rect2(36, 30, vs.x - 72, vs.y - 120)
	box(pr, Color("#0a1016"), Color("#c9a255", 0.55), 2.0, 12.0)
	tx("상점", pr.position + Vector2(22, 40), 30, Color("#ffe9a0"))
	_draw_search_icon(Vector2(pr.position.x + 150, pr.position.y + 32))
	# 보유 돈
	var gc = Vector2(pr.end.x - 170, pr.position.y + 30)
	draw_circle(gc, 11, Color("#c9962e"))
	draw_circle(gc, 8, Color("#ffd76a"))
	tx(str(gold), gc + Vector2(18, 8), 22, Color("#ffd76a"))
	# 분류 탭 (왼쪽)
	var ty = pr.position.y + 70.0
	for tb in SHOP_TAB:
		var r = Rect2(pr.position.x + 14, ty, 120, 36)
		var on: bool = shop_tab == tb[0]
		btns.append([r, "stab_" + tb[0]])
		box(r, Color("#1a2430") if on else Color("#0e151c"), Color("#c9a255") if on else Color(1, 1, 1, 0.08), 2.0 if on else 1.0, 8.0)
		txc(tb[1], r.get_center().x, r.get_center().y + 6, 15, Color("#ffe9a0") if on else Color(1, 1, 1, 0.65), F())
		ty += 42.0
	# 아이콘 격자 (가운데) · 재료 → 하위 → 코어 순
	var q2 = shop_q.strip_edges()
	var TO = {"mat": 0, "comp": 1, "rmat": 2, "acomp": 3, "core": 4, "rcore": 5, "act": 6, "myth": 7}
	var ids: Array = D.ITEMS.keys().filter(func(k): return item_vis(k) and _tab_has(k) and (q2 == "" or str(D.ITEMS[k].n).contains(q2) or _item_desc(k).contains(q2)))
	var recb: Array = D.REC_BUILD.get(P.ch, [])
	if shop_tab == "rec":
		ids.sort_custom(func(x, y): return recb.find(x) < recb.find(y))
	else:
		ids.sort_custom(func(x, y): return [TO[D.ITEMS[x].t], int(D.ITEMS[x].p)] < [TO[D.ITEMS[y].t], int(D.ITEMS[y].p)])
	if ids.is_empty():
		txc("\"" + q2 + "\" 검색 결과 없음", pr.position.x + 160 + (pr.size.x - 520) / 2.0, pr.position.y + 140, 16, Color(1, 1, 1, 0.5), F())
	if shop_sel == "" or not D.ITEMS.has(shop_sel) or (not ids.has(shop_sel) and not INV.has(shop_sel)):
		shop_sel = ids[0] if not ids.is_empty() else ""
	var gx = pr.position.x + 160.0
	var gw = pr.size.x - 160.0 - 380.0
	var ts = 50.0
	var gap = 14.0
	var cols = maxi(1, int((gw + gap) / (ts + gap)))
	var gy0 = pr.position.y + 78.0
	var maxrows = int((pr.size.y - 200.0) / (ts + 30.0))
	for i in mini(ids.size(), cols * maxrows):
		var id: String = ids[i]
		var r = Rect2(gx + (i % cols) * (ts + gap), gy0 + int(i / cols) * (ts + 30.0), ts, ts)
		var own: bool = INV.has(id)
		var cost: int = item_cost(id)
		var can: bool = item_ok(id) and gold >= cost
		btns.append([r.grow(4.0), "ssel_" + id])
		# 하위 템을 다 가지고 있으면 (조합 비용만 남음) 금색으로 반짝여요
		var fr2: Array = D.ITEMS[id].from
		if not own and not fr2.is_empty() and fr2.all(func(c): return INV.has(c)):
			var gp: float = 0.5 + 0.5 * sin(Time.get_ticks_msec() * 0.006)
			box(r.grow(5.0), Color(1.0, 0.85, 0.3, 0.10 + 0.12 * gp), Color(1.0, 0.85, 0.35, 0.55 + 0.4 * gp), 2.5, 9.0)
		item_tile(r, id, 1 if own else 0, shop_sel == id, not can and not own)
		if recb.has(id):
			_rec_star(r.position + Vector2(r.size.x - 3, 3), 7.0, recb.find(id) >= 4)
		if own:
			txc("보유", r.get_center().x, r.end.y + 15, 12, Color("#9ae8ff"), F())
		else:
			txc(str(cost), r.get_center().x, r.end.y + 15, 12, Color("#ffd76a") if can else Color(1, 1, 1, 0.35), F())
	# 상세 (오른쪽)
	var dr = Rect2(pr.end.x - 364, pr.position.y + 66, 348, pr.size.y - 82)
	box(dr, Color("#0e161e"), Color(1, 1, 1, 0.1), 1.0, 10.0)
	if shop_sel != "":
		var it: Dictionary = D.ITEMS[shop_sel]
		var own: bool = INV.has(shop_sel)
		item_tile(Rect2(dr.position + Vector2(18, 18), Vector2(72, 72)), shop_sel, 1 if own else 0, false, false)
		tx(it.n, dr.position + Vector2(104, 46), 21, Color.WHITE)
		tx(("전용 · " if it.has("only") else "") + str(TIER_N.get(it.t, "")) + "  ·  " + str(it.p) + " G", dr.position + Vector2(104, 72), 13, Color(it.col))
		if (D.REC_BUILD.get(P.ch, []) as Array).has(shop_sel):
			var ri: int = (D.REC_BUILD[P.ch] as Array).find(shop_sel)
			var sp: Array = D.REC_SPLIT.get(P.ch, [12, 0, 0, 0])
			var gn: String = "공격" if ri < int(sp[0]) else ("방어" if ri < int(sp[0]) + int(sp[1]) else ("유틸" if ri < int(sp[0]) + int(sp[1]) + int(sp[2]) else "사용"))
			_rec_star(dr.position + Vector2(112, 90), 6.0, ri >= 4)
			tx(D.CHARS[P.ch].n + " 추천 · " + gn + (" 핵심" if ri < 4 else ""), dr.position + Vector2(122, 95), 12, Color("#ffd76a"))
		var yy = dr.position.y + 112.0
		yy += wtxt(FM(), dr.position.x + 18, yy, _item_desc(shop_sel), dr.size.x - 36, 14, 9, Color(1, 1, 1, 0.9), HORIZONTAL_ALIGNMENT_LEFT) + 8.0
		# 조합식
		if not (it.from as Array).is_empty():
			tx("조합", Vector2(dr.position.x + 18, yy + 4), 12, Color(1, 1, 1, 0.5))
			var x = dr.position.x + 60.0
			for c in it.from:
				var cr = Rect2(x, yy - 14, 36, 36)
				btns.append([cr, "sjmp_" + c])
				item_tile(cr, c, 1 if INV.has(c) else 0, false, false)
				if INV.has(c):
					draw_circle(cr.end - Vector2(4, 4), 6.0, Color("#4cd06a"))
				x += 44.0
			txc("+ " + str(int(it.p) - (it.from as Array).reduce(func(acc, c): return acc + int(D.ITEMS[c].p), 0)), x + 22, yy + 8, 13, Color("#ffd76a"), F())
			yy += 50.0
		# 이걸로 만들 수 있는 것
		var ups: Array = D.ITEMS.keys().filter(func(k): return (D.ITEMS[k].from as Array).has(shop_sel) and item_vis(k))
		if not ups.is_empty():
			tx("상위", Vector2(dr.position.x + 18, yy + 4), 12, Color(1, 1, 1, 0.5))
			var x2 = dr.position.x + 60.0
			for k in ups.slice(0, 6):
				var ur = Rect2(x2, yy - 14, 36, 36)
				btns.append([ur, "sjmp_" + k])
				item_tile(ur, k, 1 if INV.has(k) else 0, false, false)
				x2 += 44.0
			yy += 50.0
		if not own:
			var cost2: int = item_cost(shop_sel)
			var can2: bool = item_ok(shop_sel) and gold >= cost2
			var b = Rect2(dr.position.x + 18, dr.end.y - 70, dr.size.x - 36, 54)
			if can2:
				btns.append([b, "buy_" + shop_sel])
			box(b, Color("#d9b04e") if can2 else Color(1, 1, 1, 0.06), Color("#ffe9a0") if can2 else Color(0, 0, 0, 0), 2.0, 10.0)
			var bl: String = ("조합  " if not _plan(shop_sel).is_empty() else "구매  ") + str(cost2)
			if not item_ok(shop_sel):
				bl = "슬롯이 가득 참"
			elif gold < cost2:
				bl = "골드 부족  (" + str(cost2) + ")"
			txc(bl, b.get_center().x, b.get_center().y + 8, 19, Color("#2a1a02") if can2 else Color(1, 1, 1, 0.45), F())
			if not touch_ui:
				txc("우클릭으로 바로 구매", b.get_center().x, b.position.y - 8, 12, Color(1, 1, 1, 0.4), FM())
		else:
			var yb = dr.end.y - 70.0
			var ml = Rect2(dr.position.x + 18, yb, 60, 50)
			var mr = Rect2(dr.position.x + 86, yb, 60, 50)
			btns.append([ml, "imv_l"])
			btns.append([mr, "imv_r"])
			box(ml, Color("#16202c"), Color(1, 1, 1, 0.2), 1.5, 8.0)
			box(mr, Color("#16202c"), Color(1, 1, 1, 0.2), 1.5, 8.0)
			txc("◀", ml.get_center().x, ml.get_center().y + 7, 18, Color.WHITE, F())
			txc("▶", mr.get_center().x, mr.get_center().y + 7, 18, Color.WHITE, F())
			var sr = Rect2(dr.position.x + 156, yb, dr.size.x - 174, 50)
			btns.append([sr, "isell"])
			box(sr, Color("#3a1a1a"), Color("#ff8a7a", 0.7), 1.5, 8.0)
			txc("판매  +" + str(sell_price(shop_sel)) + " G", sr.get_center().x, sr.get_center().y + 7, 16, Color("#ffd0c8"), F())
	# 내 장비 12칸 + 사용 2칸 (아래)
	var iy = pr.end.y - 70.0
	tx("내 장비", Vector2(gx, iy - 8), 13, Color(1, 1, 1, 0.6))
	var keys: Array = INV.keys().filter(func(k): return not _is_act(k))
	var ak: Array = act_list()
	var tw = 46.0
	for k in SLOT_N + 2:
		var r = Rect2(gx + k * (tw + 6.0) + (14.0 if k >= SLOT_N else 0.0), iy, tw, tw)
		var L3: Array = keys if k < SLOT_N else ak
		var j = k if k < SLOT_N else k - SLOT_N
		if j < L3.size():
			btns.append([r, "ssel_" + L3[j]])
			item_tile(r, L3[j], 1, shop_sel == L3[j], false)
		else:
			box(r, Color("#0b1117"), Color("#5af0ff", 0.3) if k >= SLOT_N else Color(1, 1, 1, 0.08), 1.0, 6.0)
	tx("사용", Vector2(gx + SLOT_N * (tw + 6.0) + 14.0, iy - 8), 12, Color("#5af0ff", 0.8))
	button(Rect2(vs.x / 2.0 - 120, vs.y - 74, 240, 54), "shop_x", "닫기", true, 20)

func _pause_ui(vs: Vector2) -> void:
	draw_rect(Rect2(Vector2.ZERO, vs), Color(0.02, 0.03, 0.06, 0.92))
	if dmg_open:
		_dmg_detail(vs)
		return
	txc("일시정지", vs.x / 2.0, 90, 42, Color.WHITE, FT())
	if daily:
		var dsp0 = daily_spec()
		var dl: String = "일일 도전  ·  " + D.CHARS[str(dsp0.ch)].n + " · 테마 " + _th_of(str(dsp0.th)).n + "  ·  저주 " + _curse_name(str(dsp0.cu))
		var dl2: String = "목표: " + mode_name(mode_min) + " 모드에서 생존 이상  →  크로마 결정 +300 · 숙련 +20%"
		var dw: float = maxf(FM().get_string_size(dl, HORIZONTAL_ALIGNMENT_LEFT, -1, 14).x, FM().get_string_size(dl2, HORIZONTAL_ALIGNMENT_LEFT, -1, 14).x) + 40.0
		box(Rect2(vs.x / 2.0 - dw / 2.0, 6, dw, 42), Color(0.2, 0.05, 0.05, 0.7), Color(1.0, 0.5, 0.45, 0.5), 1.5, 10.0)
		txc(dl, vs.x / 2.0, 23, 13, Color(1.0, 0.72, 0.64), FM())
		txc(dl2, vs.x / 2.0, 41, 13, Color("#ffd76a"), FM())
	txc("획득한 증강 " + str(taken.size()) + "개", vs.x / 2.0, 126, 17, Color(1, 1, 1, 0.7), FM())
	var rh: float = 30.0
	var rows_max: int = maxi(4, int((vs.y - 120.0 - 150.0) / rh))
	var n_aug: int = 0
	var seen := {}
	for t0 in taken:
		if not seen.has(t0[0]):
			seen[t0[0]] = true
			n_aug += 1
	var cols: int = clampi(int(ceil(float(n_aug) / rows_max)), 2, 4)
	if n_aug > cols * rows_max:
		rh = maxf(22.0, (vs.y - 120.0 - 150.0) / ceil(float(n_aug) / cols))
		rows_max = int(ceil(float(n_aug) / cols))
	var cw = (vs.x * 0.5) / cols
	var x0 = vs.x * 0.05
	_dmg_panel(Rect2(vs.x * 0.56, 150, vs.x * 0.38, 0), 8, true)
	if not DMG.is_empty():
		btns.append([Rect2(vs.x * 0.56, 150, vs.x * 0.38, 40 + 8 * 24), "dmg_open"])
	_lumi_list(Vector2(vs.x * 0.56, 150 + 40 + 8 * 24 + 12), vs.x * 0.38)
	var cnt = {}
	var order: Array = []
	for t in taken:
		var k: String = t[0]
		if not cnt.has(k):
			order.append(t)
		cnt[k] = int(cnt.get(k, 0)) + 1
	var mp = get_viewport().get_mouse_position()
	var tip = -1
	for i in order.size():
		var t: Array = order[i]
		var p = Vector2(x0 + (i % cols) * cw, 150 + int(i / cols) * rh)
		var rr = Rect2(p + Vector2(-4, -5), Vector2(cw - 12, rh - 2.0))
		btns.append([rr, "aug_" + str(i)])
		var hv: bool = (aug_sel == i) if touch_ui else rr.has_point(mp)
		if hv:
			tip = i
			box(rr, Color(1, 1, 1, 0.07), Color(D.RAR[int(t[1])].c, 0.5), 1.0, 6.0)
		_aug_icon(p + Vector2(12, 10), minf(22.0, rh - 6.0), t)
		var nm: String = t[0] + (" ×" + str(cnt[t[0]]) if cnt[t[0]] > 1 else "")
		var fsz: int = 14 if cols <= 2 else 12
		while fsz > 10 and FM().get_string_size(nm, HORIZONTAL_ALIGNMENT_LEFT, -1, fsz).x > cw - 46.0:
			fsz -= 1
		tx(nm, p + Vector2(30, 16), fsz, Color(D.RAR[int(t[1])].c))
	if tip >= 0:
		var t: Array = order[tip]
		var p = Vector2(x0 + (tip % cols) * cw, 150 + int(tip / cols) * rh)
		_aug_tip(Vector2(p.x + 20, p.y + 26), t, int(cnt[t[0]]), vs)
	if inf_gold:
		button(Rect2(20, vs.y - 90, 150, 54), "skip5", "+5분 (테스트)", false, 16)
	button(Rect2(vs.x / 2.0 - 470, vs.y - 90, 220, 54), "resume", "계속하기", true)
	button(Rect2(vs.x / 2.0 - 230, vs.y - 90, 220, 54), "save", "저장하기")
	button(Rect2(vs.x / 2.0 + 10, vs.y - 90, 220, 54), "quit", "저장하고 나가기")
	var gq: bool = Time.get_ticks_msec() * 0.001 - giveup_t < 3.0
	var gr = Rect2(vs.x / 2.0 + 250, vs.y - 90, 220, 54)
	btns.append([gr, "giveup"])
	box(gr, Color("#3a1418") if gq else Color(0.08, 0.11, 0.15, 0.95), Color("#ff6a5a") if gq else Color(1, 0.4, 0.35, 0.4), 2.0, 10.0)
	txc("나가기", gr.get_center().x, gr.get_center().y + 7.2, 20, Color("#ffd0c8") if gq else Color("#ffb0a8"))
	if gq:
		txc("한 번 더 누르면 삭제 · 보상 없음", gr.get_center().x, gr.position.y - 12, 13, Color(1, 0.75, 0.7, 0.95), F())
	var sn = Time.get_ticks_msec() * 0.001 - save_note
	if sn < 2.5:
		txc("저장 완료  ·  " + _mmss(T) + "  ·  Lv " + str(lvl) + "   (로비에서 이어하기)", vs.x / 2.0, vs.y - 104, 15, Color(0.55, 1.0, 0.7, clampf(2.5 - sn, 0.0, 1.0)), F())

# ═════════ 로비: 메인 → 루미 → 로봇 → 출격 ═════════
func _lobby(vs: Vector2) -> void:
	if lpage == "intro":
		_intro(vs)
		return
	draw_rect(Rect2(Vector2.ZERO, vs), Color("#05070d"))
	var t = Time.get_ticks_msec() / 1000.0
	for i in 140:
		var x = fmod(i * 97.0 + t * (4.0 + i % 5), vs.x)
		var y = fmod(i * 211.0, vs.y)
		draw_circle(Vector2(x, y), 1.0 + (i % 3) * 0.5, Color(1, 1, 1, 0.25 + 0.45 * absf(sin(t * 1.5 + i))))
	if lpage == "login":
		_lobby_login(vs, t)
	if Time.get_ticks_msec() * 0.001 - acc_toast_t < 3.0 and lpage != "intro":
		var ta = clampf(3.0 - (Time.get_ticks_msec() * 0.001 - acc_toast_t), 0.0, 1.0)
		var tr = Rect2(vs.x / 2.0 - 240, 14, 480, 40)
		box(tr, Color(0.05, 0.1, 0.12, 0.92 * ta), Color(0.35, 0.94, 1.0, 0.5 * ta), 1.5, 12.0)
		txc(acc_toast, tr.get_center().x, tr.get_center().y + 6, 16, Color(0.75, 1.0, 1.0, ta), F())
	match lpage:
		"main": _lobby_main(vs, t)
		"lumi": _lobby_lumi(vs)
		"char": _lobby_char(vs, t)
		"skin": _lobby_skin(vs, t)
		"theme": _lobby_theme(vs, t)
		"robots": _lobby_robots(vs, t)
		"ws": _lobby_ws(vs, t)
		"box": _lobby_box(vs, t)
		"today": _lobby_today(vs, t)
		"chal": _lobby_chal(vs, t)
		"pass": _lobby_pass(vs, t)
		"tbox": _lobby_tbox(vs, t)
	if lpage in ["main", "robots", "ws", "skin", "today", "theme", "box", "tbox", "chal", "pass"] and not set_open:
		_tabbar(vs)
		_cry_badge(Vector2(20, 18))
		if not gift_res.is_empty() or (acc != null and acc.logged_in() and not bool(REC.get("gift", false)) and not selftest):
			_gift_draw(vs, t)

func _lobby_main(vs: Vector2, t: float) -> void:
	txc("Soroma Games", vs.x / 2.0, vs.y * 0.24, 18, Color("#9fb0c0"))
	txc("KROMA", vs.x / 2.0, vs.y * 0.24 + 96, 110, Color("#e6f6ff"), FT())
	var pts = PackedVector2Array()
	for k in 81:
		var x = vs.x / 2.0 - 320.0 + k * 8.0
		pts.append(Vector2(x, vs.y * 0.24 + 128 + sin(x * 0.03 + t * 3.0) * 7.0))
	draw_polyline(pts, Color("#5ab0ff"), 3.0)
	button(Rect2(vs.x / 2.0 - 160, vs.y * 0.66, 320, 70), "play", "새 게임" if not run_info.is_empty() else "플레이", true, 30)
	if not run_info.is_empty():
		var cr = Rect2(vs.x / 2.0 - 160, vs.y * 0.66 - 92, 320, 76)
		var CC: Dictionary = D.CHARS[run_info.ch]
		btns.append([cr, "cont"])
		var pu = 0.5 + 0.5 * sin(t * 3.0)
		box(cr, Color("#14202a"), Color(Color("#5af0ff"), 0.6 + 0.4 * pu), 2.5, 14.0)
		var rsk: Dictionary = _skin_of(str(REC.skin_of.get(run_info.ch, "")))
		if rsk.has("only") and rsk.only != run_info.ch:
			rsk = {}
		bot_art(cr.position + Vector2(44, 38), run_info.ch, -PI / 2.0, 1.4, Color(CC.col), 1, rsk)
		txc("이어하기", cr.get_center().x + 22, cr.position.y + 34, 24, Color("#bff7fb"), FT())
		txc(CC.n + "  ·  " + _mmss(float(run_info.T)) + "  ·  Lv " + str(run_info.lvl) + "  ·  " + mode_name(int(run_info.mode)), cr.get_center().x + 22, cr.position.y + 60, 13, Color(1, 1, 1, 0.65), F())
		var xq: bool = Time.get_ticks_msec() * 0.001 - contx_t < 3.0
		var xr = Rect2(cr.end.x + 12, cr.position.y + 14, 112, 48)
		btns.append([xr, "cont_x"])
		box(xr, Color("#3a1418") if xq else Color(0.08, 0.11, 0.15, 0.95), Color("#ff6a5a") if xq else Color(1, 0.4, 0.35, 0.35), 2.0, 10.0)
		txc("버리기", xr.get_center().x, xr.get_center().y + 6.5, 18, Color("#ffd0c8") if xq else Color("#ffb0a8"))
		if xq:
			txc("한 번 더 누르면 삭제", xr.get_center().x, xr.end.y + 20, 13, Color(1, 0.75, 0.7, 0.9), F())
	var M: Dictionary = D.LUMI[LS.main]
	lumi_glyph(Vector2(vs.x / 2.0 - 118, vs.y * 0.66 + 95), LS.key, 13.0, Color(M.c))
	txc(D.CHARS[sel_char].n + " · " + M.n + " · " + lumi_find(LS.key)[2][1], vs.x / 2.0 + 10, vs.y * 0.66 + 100, 15, Color(M.c))
	button(Rect2(vs.x / 2.0 - 230, vs.y * 0.66 + 118, 220, 48), "to_skin", "스킨" + ("  ·  " + SKN().n if skin_id != "" else ""), false, 16)
	button(Rect2(vs.x / 2.0 + 10, vs.y * 0.66 + 118, 220, 48), "to_theme", "테마  ·  " + TH().n, false, 16)
	button(Rect2(vs.x - 140, 20, 120, 44), "set_open", "설정")
	button(Rect2(vs.x - 270, 20, 120, 44), "acc_panel", str(acc.ses.get("nick", "계정")) if (acc != null and acc.logged_in()) else "로그인", false, 15)
	_upd_ui(vs)
	if inf_gold:
		txc("테스트 모드 켜짐", vs.x - 80, 82, 12, Color("#ff8a6a"), F())
	if set_open:
		draw_rect(Rect2(Vector2.ZERO, vs), Color(0.02, 0.03, 0.06, 0.85))
		var pr = Rect2(vs.x / 2.0 - 230, vs.y / 2.0 - 327, 460, 654)
		box(pr, Color("#101822"), Color(1, 1, 1, 0.18), 1.5, 16.0)
		txc("설정", pr.get_center().x, pr.position.y + 46, 28, Color("#ffe9a0"), FT())
		_toggle(Rect2(pr.position.x + 30, pr.position.y + 72, 400, 64), "dmg_nums", "피해 숫자 표시", "피해 숫자 표시", dmg_nums)
		_toggle(Rect2(pr.position.x + 30, pr.position.y + 146, 400, 64), "vib", "진동", "피격 · 보스 · 각성 · 결과 시 진동", vib_on)
		_toggle(Rect2(pr.position.x + 30, pr.position.y + 220, 400, 64), "shk", "화면 흔들림", "폭발 · 피격 · 각성 시 화면 흔들림", shake_on)
		_toggle(Rect2(pr.position.x + 30, pr.position.y + 294, 400, 64), "inf_gold", "테스트 모드", "비밀번호 필요 · 무한 골드 · 시간 +5분", inf_gold)
		button(Rect2(pr.position.x + 30, pr.position.y + 370, 195, 44), "vol_m", "음악  " + ("끔" if vol_m <= 0.001 else str(int(round(vol_m * 100.0))) + "%"), false, 16)
		button(Rect2(pr.position.x + 235, pr.position.y + 370, 195, 44), "vol_s", "효과음  " + ("끔" if vol_s <= 0.001 else str(int(round(vol_s * 100.0))) + "%"), false, 16)
		button(Rect2(pr.position.x + 30, pr.position.y + 424, 400, 44), "gfx", "그래픽  ·  " + ["낮음 (가장 빠름)", "보통", "높음"][gfx], false, 16)
		button(Rect2(pr.position.x + 30, pr.position.y + 478, 195, 44), "einfo", "적 정보 보기", false, 16)
		button(Rect2(pr.position.x + 235, pr.position.y + 478, 195, 44), "tut_again", "튜토리얼 다시", false, 16)
		if inf_gold:
			button(Rect2(pr.position.x + 30, pr.position.y + 530, 195, 40), "t_mast", "숙련 최대  " + ("켜짐" if test_mast else "꺼짐"), test_mast, 15)
			button(Rect2(pr.position.x + 235, pr.position.y + 530, 195, 40), "t_skin", "스킨 전부  " + ("켜짐" if test_skin else "꺼짐"), test_skin, 15)
		button(Rect2(pr.get_center().x - 90, pr.end.y - 70, 180, 50), "set_x", "닫기", true, 18)
		if tpw_open:
			draw_rect(Rect2(Vector2.ZERO, vs), Color(0, 0, 0, 0.6))
			var wr = Rect2(vs.x / 2.0 - 200, vs.y / 2.0 - 110, 400, 220)
			box(wr, Color("#101822"), Color("#ff8a6a", 0.6), 2.0, 14.0)
			txc("테스트 모드 비밀번호", wr.get_center().x, wr.position.y + 40, 20, Color("#ffd0b0"), FT())
			_le("tpw", Rect2(wr.position.x + 30, wr.position.y + 62, 340, 48), "비밀번호", true)
			if tpw_err:
				txc("비밀번호가 틀림", wr.get_center().x, wr.position.y + 132, 14, Color("#ff6a5a"), F())
			button(Rect2(wr.position.x + 30, wr.end.y - 66, 160, 48), "tpw_x", "취소", false, 16)
			button(Rect2(wr.end.x - 190, wr.end.y - 66, 160, 48), "tpw_ok", "확인", true, 16)
		if einfo_open:
			_einfo_ui(vs)

func _lumi_card(r: Rect2, e: Array, on: bool, col: Color, id: String, big = false) -> void:
	btns.append([r, id])
	box(r, Color("#16202c") if on else Color("#0e141c"), col if on else Color(1, 1, 1, 0.12), 2.5 if on else 1.0, 10.0)
	if big:
		lumi_glyph(r.position + Vector2(36, 40), e[0], 24.0, col if on else col.darkened(0.4))
		var tx0 = r.position.x + 66
		txc(e[1], tx0 + (r.size.x - 72) / 2.0, r.position.y + 30, 17, Color.WHITE if on else Color(1, 1, 1, 0.8), F())
		wtxt(FM(), tx0, r.position.y + 52, e[2], r.size.x - 74, 12, 3, Color(1, 1, 1, 0.75 if on else 0.55))
		if on:
			draw_arc(r.position + Vector2(36, 40), 28, 0, TAU, 40, Color(col, 0.5), 2.0, true)
		return
	if on:
		draw_circle(r.position + Vector2(14, 14), 5, col)
	txc(e[1], r.get_center().x, r.position.y + 24, 15, Color.WHITE if on else Color(1, 1, 1, 0.8), F())
	wtxt(FM(), r.position.x + 10, r.position.y + 46, e[2], r.size.x - 20, 12, 2, Color(1, 1, 1, 0.7 if on else 0.5))

func _lobby_lumi(vs: Vector2) -> void:
	var mp = get_viewport().get_mouse_position()
	lumi_hov = ""
	var M: Dictionary = D.LUMI[LS.main]
	var mc = Color(M.c)
	var t = Time.get_ticks_msec() * 0.001
	txc("루미 선택", vs.x / 2.0, 46, 32, Color("#ffe9a0"), FT())
	# 추천 루미 상태
	var CC: Dictionary = D.CHARS[sel_char]
	var ron = lumi_rec_on(sel_char)
	var rb = Rect2(vs.x - 250, 18, 232, 46)
	bot_art(Vector2(40, 42), sel_char, -PI / 2.0, 1.3, Color(CC.col), 1, SKN())
	tx(CC.n, Vector2(68, 38), 17, Color(CC.col))
	tx("추천 루미 적용 중" if ron else "내 조합 사용 중", Vector2(68, 58), 13, Color("#8be28b") if ron else Color("#ffd76a"))
	btns.append([rb, "lm_rec_x"])
	box(rb, Color("#16202c"), Color("#8be28b") if ron else Color("#ffd76a"), 2.0, 12.0)
	txc("추천 해제 · 내 조합으로" if ron else CC.n + " 추천 루미 쓰기", rb.get_center().x, rb.get_center().y + 6, 15, Color.WHITE, F())
	# ── 왼쪽: 메인 루미 ──
	var lx = vs.x * 0.27
	var pw = minf(520.0, vs.x * 0.46)
	var pr = Rect2(lx - pw / 2.0, 90, pw, 480)
	box(pr, Color(mc.darkened(0.88), 0.85), Color(mc, 0.35), 1.5, 18.0)
	# 메인 루미 5종 (위쪽 줄)
	for i in 5:
		var id: String = D.LUMI_ORDER[i]
		var c = Vector2(lx + (i - 2) * 86.0, 132)
		var on: bool = id == LS.main
		var col = Color(D.LUMI[id].c)
		if on:
			draw_circle(c, 33, Color(col, 0.18 + 0.08 * sin(t * 3.0)))
		lumi_glyph(c, id, 26.0 if on else 22.0, col if on else col.darkened(0.45))
		_lumi_hit(c, 26.0, "main_" + id, id, mp)
	txc(M.n, lx, 192, 22, mc, FT())
	txc(M.d, lx, 212, 13, Color(1, 1, 1, 0.55), FM())
	# 핵심 (큰 문양)
	for i in 3:
		var e: Array = M.key[i]
		var c = Vector2(lx + (i - 1) * 150.0, 272)
		var on: bool = LS.key == e[0]
		if on:
			draw_circle(c, 44, Color(mc, 0.16 + 0.06 * sin(t * 3.0)))
			draw_arc(c, 44, 0, TAU, 48, Color(mc, 0.7), 2.0, true)
		lumi_glyph(c, e[0], 36.0, mc if on else mc.darkened(0.5))
		if not on:
			draw_circle(c, 36.0, Color(0, 0, 0, 0.35))
		txc(e[1], c.x, c.y + 60, 15, Color.WHITE if on else Color(1, 1, 1, 0.5), F())
		_lumi_hit(c, 38.0, "key_" + e[0], e[0], mp)
	draw_line(Vector2(pr.position.x + 40, 352), Vector2(pr.end.x - 40, 352), Color(mc, 0.25), 1.0)
	# 줄 1 · 줄 2 (작은 문양)
	var rows = [["r1", "a", 400.0], ["r2", "b", 494.0]]
	for rw in rows:
		var key: String = rw[1]
		for i in 3:
			var e: Array = M[rw[0]][i]
			var c = Vector2(lx + (i - 1) * 130.0, rw[2])
			var on: bool = LS[key] == e[0]
			lumi_glyph(c, e[0], 24.0, mc if on else mc.darkened(0.55))
			if not on:
				draw_circle(c, 24.0, Color(0, 0, 0, 0.3))
			else:
				draw_arc(c, 29, 0, TAU, 40, Color(mc, 0.7), 2.0, true)
			txc(e[1], c.x, c.y + 44, 13, Color.WHITE if on else Color(1, 1, 1, 0.45), F())
			_lumi_hit(c, 26.0, key + "_" + e[0], e[0], mp)
	# ── 오른쪽: 보조 루미 ──
	var rx = vs.x * 0.73
	var sw = minf(400.0, vs.x * 0.36)
	var sr = Rect2(rx - sw / 2.0, 90, sw, 380)
	var S: Dictionary = D.LUMI[LS.sub]
	var sc = Color(S.c)
	box(sr, Color(sc.darkened(0.88), 0.85), Color(sc, 0.3), 1.5, 18.0)
	txc("보조 루미", rx, 122, 17, Color(1, 1, 1, 0.8), F())
	var others: Array = D.LUMI_ORDER.filter(func(k): return k != LS.main)
	for i in others.size():
		var id: String = others[i]
		var c = Vector2(rx + (i - 1.5) * 70.0, 166)
		var on: bool = id == LS.sub
		var col = Color(D.LUMI[id].c)
		lumi_glyph(c, id, 21.0 if on else 18.0, col if on else col.darkened(0.45))
		_lumi_hit(c, 22.0, "sub_" + id, id, mp)
	txc(S.n, rx, 216, 18, sc, FT())
	var subs: Array = S.r1 + S.r2
	for i in subs.size():
		var e: Array = subs[i]
		var c = Vector2(rx + (i % 3 - 1) * 110.0, 270 + int(i / 3) * 94)
		var on: bool = LS.s == e[0]
		lumi_glyph(c, e[0], 22.0, sc if on else sc.darkened(0.55))
		if not on:
			draw_circle(c, 22.0, Color(0, 0, 0, 0.3))
		else:
			draw_arc(c, 27, 0, TAU, 40, Color(sc, 0.7), 2.0, true)
		txc(e[1], c.x, c.y + 40, 13, Color.WHITE if on else Color(1, 1, 1, 0.45), F())
		_lumi_hit(c, 24.0, "s_" + e[0], e[0], mp)
	# ── 장착 4칸 ──
	var eq = [[LS.key, mc], [LS.a, mc], [LS.b, mc], [LS.s, sc]]
	var ex0 = rx - 1.5 * 86.0
	txc("장착한 루미", rx, 496, 14, Color(1, 1, 1, 0.6), FM())
	for i in 4:
		var c = Vector2(ex0 + i * 86.0, 530)
		lumi_glyph(c, eq[i][0], 20.0 if i > 0 else 24.0, eq[i][1])
		txc(lumi_find(eq[i][0])[2][1], c.x, c.y + 38, 12, Color(1, 1, 1, 0.75), F())
		_lumi_hit(c, 22.0, "", eq[i][0], mp)
	# ── 설명 (손 올린 문양 · 없으면 마지막으로 누른 것) ──
	var show: String = lumi_hov if (lumi_hov != "" and not touch_ui) else lumi_info
	if show != "":
		if lumi_find(show).is_empty() and not D.LUMI.has(show):
			show = ""
	if show != "":
		var f: Array = lumi_find(show)
		var nm: String
		var ds: String
		var col: Color
		if f.is_empty():
			nm = D.LUMI[show].n
			ds = D.LUMI[show].d
			col = Color(D.LUMI[show].c)
		else:
			nm = f[2][1]
			ds = f[2][2]
			col = Color(D.LUMI[f[0]].c)
			nm += "   " + D.LUMI[f[0]].n + " · " + {"key": "핵심 루미", "r1": "1단", "r2": "2단"}[f[1]]
		if lumi_hov != "" and not touch_ui:
			var tw = maxf(F().get_string_size(nm, HORIZONTAL_ALIGNMENT_LEFT, -1, 16).x, minf(300.0, FM().get_string_size(ds, HORIZONTAL_ALIGNMENT_LEFT, -1, 14).x)) + 28.0
			var lines = ceilf(FM().get_string_size(ds, HORIZONTAL_ALIGNMENT_LEFT, -1, 14).x / (tw - 28.0) + 0.2)
			var r = Rect2(mp + Vector2(18, 14), Vector2(tw, 44 + lines * 20.0))
			if r.end.x > vs.x - 8:
				r.position.x = mp.x - tw - 14
			if r.end.y > vs.y - 8:
				r.position.y = mp.y - r.size.y - 10
			box(r, Color("#0b1118", 0.97), col, 2.0, 10.0)
			tx(nm, r.position + Vector2(14, 25), 16, col)
			wtxt(FM(), r.position.x + 14, r.position.y + 48, ds, tw - 28.0, 14, 4, Color(1, 1, 1, 0.85))
		else:
			var r = Rect2(vs.x / 2.0 - 340, 584, 680, 80)
			box(r, Color("#0b1118", 0.94), Color(col, 0.7), 1.5, 10.0)
			txc(nm, vs.x / 2.0, r.position.y + 26, 16, col, F())
			var dw = FM().get_string_size(ds, HORIZONTAL_ALIGNMENT_LEFT, -1, 14).x
			if dw <= r.size.x - 40.0:
				txc(ds, vs.x / 2.0, r.position.y + 56, 14, Color(1, 1, 1, 0.88), FM())
			else:
				wtxt(FM(), r.position.x + 20, r.position.y + 50, ds, r.size.x - 40.0, 13, 2, Color(1, 1, 1, 0.88))
	var sumy = vs.y - 70
	button(Rect2(vs.x / 2.0 - 260, sumy, 200, 54), "to_char", "뒤로")
	button(Rect2(vs.x / 2.0 - 40, sumy, 300, 54), "go", "출격", true, 26)

# 문양 하나: 누르는 칸 + 손 올림 확인
func _lumi_hit(c: Vector2, r: float, press: String, info: String, mp: Vector2) -> void:
	var rr = Rect2(c - Vector2(r, r), Vector2(r * 2.0, r * 2.0))
	if press != "":
		btns.append([rr, "lm_" + press])
	if c.distance_to(mp) < r + 2.0:
		lumi_hov = info

func _lobby_char(vs: Vector2, t: float) -> void:
	txc("로봇 선택", vs.x / 2.0, 50, 32, Color("#ffe9a0"), FT())
	var n = D.CHAR_ORDER.size()
	var cw = minf(206.0, (vs.x - 80.0) / n - 12.0)
	var ch = 150.0
	var x0 = vs.x / 2.0 - (cw * n + 12.0 * (n - 1)) / 2.0
	for i in n:
		var id: String = D.CHAR_ORDER[i]
		var C: Dictionary = D.CHARS[id]
		var on = id == sel_char
		var r = Rect2(x0 + i * (cw + 12.0), 70, cw, ch)
		btns.append([r, "ch_" + id])
		box(r, Color("#16202c") if on else Color("#0e141c"), Color(C.col) if on else Color(1, 1, 1, 0.12), 3.0 if on else 1.0, 14.0)
		var csid: String = _skin_for(id)
		var csk: Dictionary = _skin_of(csid)
		var cfa: float = -PI / 2.0 + (sin(t * 2.0) * 0.2 if on else 0.0)
		var csc: float = 2.4 if on else 2.1
		var cbp: Vector2 = r.position + Vector2(cw / 2.0, 54)
		if not csk.is_empty():
			skin_decor(cbp, cfa, csc, csk, csid, t, false)
		bot_art(cbp, id, cfa, csc, Color(C.col), 1, csk)
		if not csk.is_empty():
			skin_decor(cbp, cfa, csc, csk, csid, t, true)
		txc(C.n, r.get_center().x, r.position.y + 114, 22, Color.WHITE if on else Color(1, 1, 1, 0.75), FT())
		txc(C.role, r.get_center().x, r.position.y + 136, 13, Color(C.col), F())
		var dv: int = int(D.DIFF.get(id, 1))
		for k in 3:
			_star5(r.position + Vector2(16 + k * 15, 16), 6.0, Color("#ffd76a") if k < dv else Color(1, 1, 1, 0.15))
	var dyy: float = clampf(vs.y - 742.0, 0.0, 68.0)
	_char_detail(Rect2(x0, 232, cw * n + 12.0 * (n - 1), 272 + dyy), sel_char, t)
	var C: Dictionary = D.CHARS[sel_char]
	pass
	var M: Dictionary = D.LUMI[LS.main]
	var ltxt: String = ("추천 루미" if lumi_rec_on(sel_char) else "내 루미") + "  ·  " + M.n + " — " + lumi_find(LS.key)[2][1] + ", " + lumi_find(LS.a)[2][1] + ", " + lumi_find(LS.b)[2][1] + "  ·  보조 " + lumi_find(LS.s)[2][1]
	var lw: float = F().get_string_size(ltxt, HORIZONTAL_ALIGNMENT_LEFT, -1, 14).x
	lumi_glyph(Vector2(vs.x / 2.0 - lw / 2.0 - 36, 519 + dyy), LS.main, 12.0, Color(M.c))
	lumi_glyph(Vector2(vs.x / 2.0 - lw / 2.0 - 10, 519 + dyy), LS.key, 12.0, Color(M.c))
	txc(ltxt, vs.x / 2.0 + 10, 524 + dyy, 14, Color(M.c))
	button(Rect2(vs.x / 2.0 - 260, 536 + dyy, 200, 46), "to_main", "뒤로")
	button(Rect2(vs.x / 2.0 - 40, 536 + dyy, 300, 46), "to_lumi", "다음", true, 20)
	tx("모드", Vector2(vs.x / 2.0 - 330, 618 + dyy), 16, Color(1, 1, 1, 0.7))
	var mds = [20, 0]
	for i in mds.size():
		var mr = Rect2(vs.x / 2.0 - 220 + i * 230, 594 + dyy, 210, 34)
		var on: bool = mode_min == mds[i]
		btns.append([mr, "mode_" + str(mds[i])])
		box(mr, Color("#16202c") if on else Color("#0e141c"), Color("#5ad8ff") if on else Color(1, 1, 1, 0.15), 2.0 if on else 1.0, 10.0)
		txc(mode_name(mds[i]), mr.get_center().x, mr.get_center().y + 6, 16, Color.WHITE if on else Color(1, 1, 1, 0.6), F())

# ═════════ 자동 점검 (--selftest) ═════════
func _selftest() -> void:
	await get_tree().process_frame
	await _shot("00_lobby")
	app_ver = "aec5e46"
	upd_new = "b1c2d3e"
	upd_url = "x"
	await _shot("00_lobby_upd")
	upd_st = "dl"
	await _shot("00_lobby_upd_dl")
	upd_url = ""
	upd_st = ""
	set_open = true
	await _shot("00a_settings")
	einfo_open = true
	await _shot("00a_einfo")
	einfo_open = false
	set_open = false
	REC.cry = 4200
	REC.mast = {"guard": 7200, "snipe": 1500}
	REC.perm = {"guard": {"hp": 2, "armor": 1}}
	REC.slot2 = true
	REC.ws = {"slots": [{"id": "w_regen", "end": _now() + 50000.0}], "offer": ["w_as", "w_bot", "w_cd"], "oslot": 1, "rolls": 1}
	REC.own_skin = ["m1@guard", "m1@snipe"]
	REC.bp = {"s": 1, "xp": 7300, "prem": false, "cf": [0, 1, 2], "cp": []}
	REC.own_theme = ["t1"]
	REC.ach = {"a_first": true, "a_k1000": true}
	for pg in ["main", "robots", "ws", "pass", "skin", "theme", "box", "tbox", "chal"]:
		lpage = pg
		rob_sel = "guard"
		if pg == "skin":
			skin_prev = "k8"
		if pg == "theme":
			theme_prev = "tk5"
			theme_tab = "kro"
		if pg == "box":
			sbox_t = Time.get_ticks_msec() * 0.001 - 2.0
			sbox_res = {"k": "skin", "id": "k4", "n": "번개 군단 세트", "tier": "전체 로봇 세트 · 크로 스킨", "c": "#ffcc33", "sub": "로봇 7종에게 새 스킨!"}
			sbox_set = true
		await _shot("00m_" + pg)
	set_open = true
	einfo_open = true
	einfo_m = 0
	einfo_t = 30
	lpage = "main"
	await _shot("00e_einfo_endless")
	einfo_open = false
	set_open = false
	skin_prev = ""
	theme_prev = ""
	lpage = "lumi"
	get_viewport().warp_mouse(Vector2(1280 * 0.27 + 150.0, 272))
	await _shot("00b_lumi")
	var keep_ls: Dictionary = LS.duplicate()
	for tid in D.LUMI_ORDER:
		LS.main = tid
		LS.key = D.LUMI[tid].key[1][0]
		LS.sub = "atk" if tid != "atk" else "hp"
		lumi_info = D.LUMI[tid].key[0][0] if tid == "spd" else LS.key
		await _shot("00b_lumi_" + tid)
	LS = keep_ls
	lpage = "theme"
	for tb in [["base", ""], ["ju", "t1"], ["kro", "tk5"], ["star", "tm4"], ["lim", "tx1"]]:
		theme_tab = tb[0]
		theme_id = tb[1]
		await _shot("00t_theme_" + tb[0])
	theme_id = ""
	skin_id = ""
	lpage = "char"
	await _shot("00c_char_base")
	for sc2 in ["runner", "miner", "medic"]:
		sel_char = sc2
		await _shot("00c_char_" + sc2)
	sel_char = "guard"
	for sc in D.CHAR_ORDER:
		sel_char = sc
		lpage = "skin"
		skin_id = "m1"
		await _shot("00s_hero_" + sc)
	lpage = "skin"
	sel_char = "guard"
	for sid in [""] + D.SKIN_ORDER:
		skin_id = sid
		await _shot("00s_skin_" + (sid if sid != "" else "base"))
	lpage = "char"
	await _shot("00c_char")
	var trees: Array = D.LUMI_ORDER
	var ci = 0
	for ch in D.CHAR_ORDER:
		# 루미를 돌려가며 모든 루미 효과를 써 봐요
		var mt: String = trees[ci % 5]
		var M: Dictionary = D.LUMI[mt]
		LS = {"main": mt, "key": M.key[ci % 3][0], "a": M.r1[ci % 3][0], "b": M.r2[(ci + 1) % 3][0], "sub": trees[(ci + 1) % 5], "s": D.LUMI[trees[(ci + 1) % 5]].r2[ci % 3][0]}
		ci += 1
		auto = true
		skin_id = {"guard": "m2", "snipe": "m6", "runner": "k8", "miner": "m9", "medic": "m1", "pyro": "m2", "shadow": "k11", "eng": "k9", "grav": "k10"}[ch]
		theme_id = {"guard": "tm2", "snipe": "tk3", "runner": "tk8", "miner": "", "medic": "tm10", "pyro": "t4", "shadow": "tx2", "eng": "t4", "grav": "tx2"}[ch]
		start(ch)
		rng.seed = 7
		for id in D.WPN[ch]:
			W[id] = 3
		for id in D.ONHIT:
			OH[id] = 2
		ST.sqcap = 30
		for id in D.BOTS:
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
		gold = 3000
		for id in D.ITEMS:
			buy(id)
		T = 280.0
		var steps = 0
		while T < 330.0 and P.hp > 0 and steps < 3000:
			if not cards.is_empty():
				pick_card(0)
			if pend > 0:
				pend -= 1
				_open_cards("레벨 업")
				pick_card(rng.randi() % 3)
			step(1.0 / 30.0)
			steps += 1
		print("SELFTEST ", ch, " T=", int(T), " E=", E.size(), " Lv=", lvl, " kills=", kills, " squad=", SQ.size(), " hp=", int(P.hp), " gold=", gold)
		E.append(_mk_enemy("boss", P.p + Vector2(1500, -380)))
		E.append(_mk_enemy("elite", P.p + Vector2(-900, 700)))
		await _shot("01_game_" + ch)
		detail_hold = true
		await _shot("01b_detail_" + ch)
		detail_hold = false
		lumi_view = true
		await _shot("01c_lumi_" + ch)
		lumi_view = false
		_open_cards("레벨 업")
		reroll(1)
		card_t = 2.0
		await _shot("02_cards_" + ch)
		cards = []
		shop_open = true
		await _shot("03_shop_" + ch)
		shop_open = false
		paused = true
		aug_sel = 1
		await _shot("04_pause_" + ch)
		aug_sel = -1
		dmg_open = true
		await _shot("04b_dmg_" + ch)
		dmg_open = false
		paused = false
	_end(true)
	END = {"grade": "S", "gcol": "#ffcc55", "mp": 1480, "p0": 5200, "p1": 6680, "l0": 3, "l1": 4, "cry": 640, "daily": 0, "rew": [], "ach": ["수호자 격파  +500", "학살자  +200"]}
	end_t = 3.0
	await _shot("05_end")
	scene = "lobby"
	print("SELFTEST_DONE")
	get_tree().quit()

# ═════════ 루미 문양 (원형 테두리 + 문양) ═════════
func _pg(c: Vector2, u: float, pts: Array, col: Color) -> void:
	var a = PackedVector2Array()
	for q in pts:
		a.append(c + (q as Vector2) * u)
	draw_colored_polygon(a, col)

func _ln(c: Vector2, u: float, a: Vector2, b: Vector2, col: Color, w: float) -> void:
	draw_line(c + a * u, c + b * u, col, w)

func _bolt(c: Vector2, u: float, col: Color) -> void:
	_pg(c, u, [Vector2(0.15, -1.0), Vector2(-0.55, 0.12), Vector2(-0.05, 0.12), Vector2(-0.2, 1.0), Vector2(0.55, -0.15), Vector2(0.05, -0.15)], col)

func _heart(c: Vector2, u: float, col: Color) -> void:
	draw_circle(c + Vector2(-0.32, -0.2) * u, 0.38 * u, col)
	draw_circle(c + Vector2(0.32, -0.2) * u, 0.38 * u, col)
	_pg(c, u, [Vector2(-0.68, -0.08), Vector2(0.68, -0.08), Vector2(0, 0.75)], col)

func _diamond(c: Vector2, u: float, col: Color) -> void:
	_pg(c, u, [Vector2(0, -0.9), Vector2(0.55, 0), Vector2(0, 0.9), Vector2(-0.55, 0)], col)

func _shield(c: Vector2, u: float, col: Color) -> void:
	_pg(c, u, [Vector2(-0.75, -0.8), Vector2(0.75, -0.8), Vector2(0.7, 0.1), Vector2(0, 0.95), Vector2(-0.7, 0.1)], col)

func _head(c: Vector2, u: float, col: Color, bg: Color) -> void:
	draw_rect(Rect2(c + Vector2(-0.42, -0.36) * u, Vector2(0.84, 0.72) * u), col)
	draw_rect(Rect2(c + Vector2(-0.26, -0.12) * u, Vector2(0.52, 0.18) * u), bg)
	_ln(c, u, Vector2(0, -0.36), Vector2(0, -0.6), col, maxf(1.5, u * 0.1))

func _g_sword(c: Vector2, u: float, col: Color, w: float) -> void:
	_pg(c, u, [Vector2(0.75, -0.85), Vector2(0.85, -0.75), Vector2(-0.25, 0.35), Vector2(-0.35, 0.25)], col)
	_ln(c, u, Vector2(-0.55, 0.05), Vector2(-0.05, 0.55), col, w * 1.3)
	_ln(c, u, Vector2(-0.35, 0.35), Vector2(-0.8, 0.8), col, w * 1.3)

func lumi_glyph(c: Vector2, id: String, r: float, col: Color, ring = true) -> void:
	var bg = col.darkened(0.78)
	if ring:
		draw_circle(c, r, bg)
		draw_arc(c, r, 0, TAU, 40, col, maxf(1.5, r * 0.09), true)
		draw_arc(c, r * 0.84, 0, TAU, 40, Color(col, 0.3), 1.0, true)
	var u = r * 0.58
	var w = maxf(1.5, r * 0.11)
	match id:
		"atk":
			_pg(c + Vector2(-0.35, 0) * u, u, [Vector2(-0.5, -0.75), Vector2(0.5, 0), Vector2(-0.5, 0.75), Vector2(-0.2, 0)], Color(col, 0.55))
			_pg(c + Vector2(0.25, 0) * u, u, [Vector2(-0.5, -0.75), Vector2(0.5, 0), Vector2(-0.5, 0.75), Vector2(-0.2, 0)], col)
		"mag":
			_diamond(c, u * 0.95, col)
			for k in 3:
				draw_circle(c + Vector2.from_angle(TAU * k / 3.0 - 0.5) * u * 1.05, u * 0.14, Color(col, 0.8))
		"hp":
			_shield(c, u, col)
			_heart(c + Vector2(0, -0.02) * u, u * 0.55, bg)
		"spd":
			_bolt(c + Vector2(0.15, 0) * u, u, col)
			for k in 3:
				_ln(c, u, Vector2(-1.05, -0.4 + k * 0.4), Vector2(-0.55, -0.4 + k * 0.4), Color(col, 0.5), w)
		"sq":
			_head(c + Vector2(-0.45, 0.25) * u, u * 0.75, Color(col, 0.6), bg)
			_head(c + Vector2(0.45, 0.25) * u, u * 0.75, Color(col, 0.6), bg)
			_head(c + Vector2(0, -0.15) * u, u * 0.9, col, bg)
		# ── 핵심 루미 ──
		"k_combo":
			for k in 3:
				_pg(c + Vector2(-0.55 + k * 0.5, 0) * u, u * 0.55, [Vector2(-0.6, -0.35), Vector2(0.6, 0), Vector2(-0.6, 0.35)], Color(col, 0.5 + k * 0.25))
		"k_critrush":
			var st = []
			for k in 16:
				st.append(Vector2.from_angle(TAU * k / 16.0 - PI / 2.0) * (0.95 if k % 2 == 0 else 0.4))
			_pg(c, u, st, col)
		"k_zap":
			draw_arc(c, u * 0.9, 0, TAU, 32, Color(col, 0.6), w, true)
			_bolt(c, u * 0.8, col)
		"k_surge":
			_diamond(c + Vector2(0, 0.15) * u, u * 0.8, col)
			_pg(c, u, [Vector2(0, -1.05), Vector2(0.35, -0.65), Vector2(-0.35, -0.65)], col)
		"k_reson":
			draw_arc(c + Vector2(-0.3, 0) * u, u * 0.55, 0, TAU, 28, col, w, true)
			draw_arc(c + Vector2(0.3, 0) * u, u * 0.55, 0, TAU, 28, Color(col, 0.65), w, true)
		"k_arsenal":
			_ln(c, u, Vector2(-0.75, 0.75), Vector2(0.75, -0.75), col, w * 1.3)
			_ln(c, u, Vector2(0.75, 0.75), Vector2(-0.75, -0.75), col, w * 1.3)
			_ln(c, u, Vector2(-0.6, 0.2), Vector2(-0.2, 0.6), col, w)
			_ln(c, u, Vector2(0.6, 0.2), Vector2(0.2, 0.6), col, w)
		"k_giant":
			_heart(c + Vector2(0, 0.05) * u, u * 1.25, col)
		"k_unyield":
			_shield(c, u, col)
			draw_rect(Rect2(c + Vector2(-0.09, -0.55) * u, Vector2(0.18, 0.6) * u), bg)
			draw_circle(c + Vector2(0, 0.35) * u, u * 0.11, bg)
		"k_regen":
			draw_arc(c, u * 0.92, -2.4, 2.2, 28, Color(col, 0.7), w, true)
			draw_rect(Rect2(c + Vector2(-0.14, -0.5) * u, Vector2(0.28, 1.0) * u), col)
			draw_rect(Rect2(c + Vector2(-0.5, -0.14) * u, Vector2(1.0, 0.28) * u), col)
		"k_gale":
			for k in 3:
				draw_arc(c + Vector2(-0.2, -0.55 + k * 0.55) * u, u * 0.45, -PI * 0.9, PI * 0.2, 16, Color(col, 1.0 - k * 0.25), w, true)
		"k_shadow":
			draw_circle(c + Vector2(-0.35, 0.1) * u, u * 0.5, Color(col, 0.35))
			draw_circle(c + Vector2(0.25, -0.05) * u, u * 0.55, col)
		"k_dash":
			draw_arc(c + Vector2(0.4, 0) * u, u * 0.6, -1.2, 1.2, 16, Color(col, 0.6), w, true)
			_pg(c, u, [Vector2(-0.9, -0.2), Vector2(0.1, -0.2), Vector2(0.1, -0.55), Vector2(0.75, 0), Vector2(0.1, 0.55), Vector2(0.1, 0.2), Vector2(-0.9, 0.2)], col)
		"k_cmd":
			_pg(c, u, [Vector2(-0.8, 0.5), Vector2(-0.8, -0.45), Vector2(-0.4, -0.05), Vector2(0, -0.7), Vector2(0.4, -0.05), Vector2(0.8, -0.45), Vector2(0.8, 0.5)], col)
		"k_bond":
			var pts = [Vector2(0, -0.7), Vector2(0.65, 0.45), Vector2(-0.65, 0.45)]
			for k in 3:
				_ln(c, u, pts[k], pts[(k + 1) % 3], Color(col, 0.6), w)
			for q in pts:
				draw_circle(c + (q as Vector2) * u, u * 0.26, col)
		"k_fuse":
			for k in 3:
				draw_circle(c + Vector2.from_angle(TAU * k / 3.0 - PI / 2.0) * u * 0.75, u * 0.2, Color(col, 0.55))
			var st2 = []
			for k in 10:
				st2.append(Vector2.from_angle(TAU * k / 10.0 - PI / 2.0) * (0.5 if k % 2 == 0 else 0.22))
			_pg(c, u, st2, col)
		# ── 줄 루미 (작은 문양) ──
		"a_ad", "q_atk":
			_g_sword(c, u, col, w)
			if id == "q_atk":
				_head(c + Vector2(0.5, 0.45) * u, u * 0.5, Color(col, 0.7), bg)
		"a_as":
			_pg(c + Vector2(-0.3, 0) * u, u * 0.8, [Vector2(-0.4, -0.7), Vector2(0.4, 0), Vector2(-0.4, 0.7)], Color(col, 0.55))
			_pg(c + Vector2(0.3, 0) * u, u * 0.8, [Vector2(-0.4, -0.7), Vector2(0.4, 0), Vector2(-0.4, 0.7)], col)
		"a_cr":
			draw_arc(c, u * 0.65, 0, TAU, 28, col, w, true)
			for k in 4:
				var d = Vector2.from_angle(k * PI / 2.0)
				_ln(c, u, d * 0.35, d * 1.0, col, w)
			draw_circle(c, u * 0.12, col)
		"a_rng":
			_ln(c, u, Vector2(-0.9, 0.6), Vector2(0.55, -0.4), col, w * 1.2)
			_pg(c, u, [Vector2(0.95, -0.7), Vector2(0.35, -0.65), Vector2(0.65, -0.15)], col)
			draw_arc(c + Vector2(-0.6, 0.4) * u, u * 0.3, 0, TAU, 16, Color(col, 0.6), w, true)
		"a_cd":
			var st = []
			for k in 12:
				st.append(Vector2.from_angle(TAU * k / 12.0) * (0.85 if k % 2 == 0 else 0.35))
			_pg(c, u, st, col)
			draw_circle(c, u * 0.2, bg)
		"a_kill":
			_pg(c, u, [Vector2(-0.8, -0.5), Vector2(0.8, -0.5), Vector2(0.55, 0.0), Vector2(0.3, -0.25), Vector2(0.05, 0.75), Vector2(-0.2, -0.25), Vector2(-0.45, 0.0)], col)
		"m_apL":
			_diamond(c, u * 0.95, col)
			_diamond(c, u * 0.45, Color(1, 1, 1, 0.35))
		"m_cdL":
			draw_arc(c, u * 0.8, 0, TAU, 28, col, w, true)
			_ln(c, u, Vector2.ZERO, Vector2(0, -0.55), col, w)
			_ln(c, u, Vector2.ZERO, Vector2(0.4, 0.15), col, w)
		"m_arL":
			draw_circle(c, u * 0.25, col)
			draw_arc(c, u * 0.55, 0, TAU, 24, Color(col, 0.8), w, true)
			draw_arc(c, u * 0.9, 0, TAU, 28, Color(col, 0.45), w, true)
		"m_lvL":
			_pg(c, u, [Vector2(0, -0.95), Vector2(0.6, -0.25), Vector2(0.22, -0.25), Vector2(0.22, 0.4), Vector2(-0.22, 0.4), Vector2(-0.22, -0.25), Vector2(-0.6, -0.25)], col)
			draw_rect(Rect2(c + Vector2(-0.55, 0.55) * u, Vector2(1.1, 0.22) * u), Color(col, 0.6))
		"m_stk":
			draw_circle(c, u * 0.3, col)
			for k in 4:
				var d = Vector2.from_angle(k * PI / 2.0 + PI / 4.0)
				_pg(c + d * u * 0.7, u * 0.3, [d * -0.6 + d.orthogonal() * 0.5, d * -0.6 - d.orthogonal() * 0.5, d * -1.6], Color(col, 0.7))
		"m_more", "q_more":
			draw_arc(c + Vector2(-0.15, -0.15) * u, u * 0.55, 0, TAU, 24, col, w * 1.2, true)
			_ln(c, u, Vector2(0.25, 0.25), Vector2(0.85, 0.85), col, w * 1.6)
		"h_hp":
			_heart(c, u, col)
		"h_ar":
			_shield(c, u, col)
			_shield(c, u * 0.55, Color(1, 1, 1, 0.25))
		"h_rg", "h_heal":
			draw_rect(Rect2(c + Vector2(-0.2, -0.75) * u, Vector2(0.4, 1.5) * u), col)
			draw_rect(Rect2(c + Vector2(-0.75, -0.2) * u, Vector2(1.5, 0.4) * u), col)
			if id == "h_heal":
				_pg(c, u, [Vector2(0.75, -1.0), Vector2(1.05, -0.6), Vector2(0.45, -0.6)], Color(col, 0.8))
		"h_ref":
			draw_circle(c, u * 0.45, col)
			for k in 8:
				var d = Vector2.from_angle(TAU * k / 8.0)
				_pg(c, u, [d * 0.95, d * 0.4 + d.orthogonal() * 0.18, d * 0.4 - d.orthogonal() * 0.18], col)
		"h_ls":
			_pg(c, u, [Vector2(0, -0.95), Vector2(0.5, 0.05), Vector2(0.35, 0.55), Vector2(0, 0.75), Vector2(-0.35, 0.55), Vector2(-0.5, 0.05)], Color("#e8504a") if col.r > 0.0 else col)
			draw_circle(c + Vector2(0, 0.25) * u, u * 0.5, Color("#e8504a"))
		"s_spdL":
			for k in 2:
				_pg(c + Vector2(0, (k - 0.5) * 0.6) * u, u * 0.8, [Vector2(-0.7, 0.35), Vector2(0, -0.35), Vector2(0.7, 0.35), Vector2(0.45, 0.35), Vector2(0, 0.0), Vector2(-0.45, 0.35)], Color(col, 0.55 + 0.45 * k))
		"s_dgL":
			draw_circle(c + Vector2(-0.3, 0.1) * u, u * 0.45, Color(col, 0.3))
			draw_circle(c + Vector2(0.25, -0.05) * u, u * 0.45, col)
			_ln(c, u, Vector2(-0.95, 0.6), Vector2(-0.5, 0.6), Color(col, 0.6), w)
		"s_xpL":
			_pg(c, u, [Vector2(0, -0.95), Vector2(0.25, -0.25), Vector2(0.95, 0), Vector2(0.25, 0.25), Vector2(0, 0.95), Vector2(-0.25, 0.25), Vector2(-0.95, 0), Vector2(-0.25, -0.25)], col)
		"s_mrg":
			_heart(c + Vector2(0.2, 0) * u, u * 0.8, col)
			for k in 2:
				_ln(c, u, Vector2(-1.0, -0.2 + k * 0.4), Vector2(-0.55, -0.2 + k * 0.4), Color(col, 0.5), w)
		"s_stop":
			_ln(c, u, Vector2(0, -0.8), Vector2(0, 0.7), col, w * 1.3)
			draw_arc(c + Vector2(0, -0.85) * u, u * 0.18, 0, TAU, 12, col, w, true)
			_ln(c, u, Vector2(-0.45, -0.35), Vector2(0.45, -0.35), col, w)
			draw_arc(c + Vector2(0, 0.1) * u, u * 0.65, 0.3, PI - 0.3, 16, col, w * 1.3, true)
		"s_hit":
			_bolt(c + Vector2(-0.2, 0) * u, u * 0.9, col)
			_pg(c, u, [Vector2(0.5, -0.4), Vector2(1.0, 0), Vector2(0.5, 0.4)], Color(col, 0.7))
		"q_cap":
			_head(c + Vector2(-0.25, 0.1) * u, u * 0.9, col, bg)
			draw_rect(Rect2(c + Vector2(0.45, -0.75) * u, Vector2(0.14, 0.5) * u), col)
			draw_rect(Rect2(c + Vector2(0.27, -0.57) * u, Vector2(0.5, 0.14) * u), col)
		"q_spd":
			draw_circle(c, u * 0.55, col)
			for k in 8:
				var d = Vector2.from_angle(TAU * k / 8.0)
				draw_rect(Rect2(c + d * u * 0.72 - Vector2(0.13, 0.13) * u, Vector2(0.26, 0.26) * u), col)
			draw_circle(c, u * 0.22, bg)
		"q_heal":
			_ln(c, u, Vector2(-0.6, 0.6), Vector2(0.35, -0.35), col, w * 1.6)
			draw_arc(c + Vector2(0.45, -0.45) * u, u * 0.3, -2.4, 2.0, 16, col, w * 1.4, true)
		"q_bomb":
			draw_circle(c + Vector2(-0.1, 0.15) * u, u * 0.62, col)
			_ln(c, u, Vector2(0.3, -0.3), Vector2(0.6, -0.65), col, w)
			draw_circle(c + Vector2(0.68, -0.75) * u, u * 0.14, Color("#ffd76a"))
		_:
			draw_circle(c, u * 0.4, col)

# ═════════ 새 버전 바로 업데이트 (GitHub 다운로드 페이지) ═════════
const REL_API = "https://api.github.com/repos/SOR0K/KROMA/releases/tags/app-latest"
const REL_PAGE = "https://github.com/SOR0K/KROMA/releases/tag/app-latest"
var app_ver = ""
var upd_url = ""
var upd_new = ""
var upd_st = ""   # "" · "dl" (받는 중) · "fail"
var upd_rq: HTTPRequest = null

func _check_update() -> void:
	if FileAccess.file_exists("res://version.txt"):
		app_ver = FileAccess.get_file_as_string("res://version.txt").strip_edges()
	# 지난번 업데이트에서 남은 옛 파일 정리
	if OS.get_name() == "Windows":
		var old = OS.get_executable_path() + ".old"
		if FileAccess.file_exists(old):
			DirAccess.remove_absolute(old)
	if app_ver == "" or OS.has_feature("editor"):
		return
	var rq = HTTPRequest.new()
	rq.timeout = 15.0
	add_child(rq)
	if rq.request(REL_API, PackedStringArray(["Accept: application/vnd.github+json", "User-Agent: KROMA"])) != OK:
		rq.queue_free()
		return
	var res: Array = await rq.request_completed
	rq.queue_free()
	if res[0] != HTTPRequest.RESULT_SUCCESS or int(res[1]) != 200:
		return
	var j = JSON.parse_string((res[3] as PackedByteArray).get_string_from_utf8())
	if not (j is Dictionary):
		return
	var nm: String = str(j.get("name", ""))
	if nm == "" or app_ver in nm:
		return
	var m = RegEx.create_from_string("\\(([0-9a-f]{7})\\)").search(nm)
	upd_new = m.get_string(1) if m != null else "새 버전"
	var want = "KROMA.apk" if OS.get_name() == "Android" else "KROMA.exe"
	for a in j.get("assets", []):
		if str(a.get("name", "")) == want:
			upd_url = str(a.get("browser_download_url", ""))
	if upd_url == "":
		upd_url = REL_PAGE

func _do_update() -> void:
	if upd_st == "dl":
		return
	# PC(윈도우): 게임 안에서 새 exe를 받아 바꿔 끼우고 다시 켜요
	if OS.get_name() == "Windows" and upd_url.ends_with(".exe"):
		var exe = OS.get_executable_path()
		var tmp = exe.get_base_dir().path_join("KROMA_new.exe")
		upd_rq = HTTPRequest.new()
		upd_rq.download_file = tmp
		upd_rq.max_redirects = 10
		upd_rq.use_threads = true
		add_child(upd_rq)
		if upd_rq.request(upd_url, PackedStringArray(["User-Agent: KROMA"])) != OK:
			upd_st = "fail"
			return
		upd_st = "dl"
		var res: Array = await upd_rq.request_completed
		upd_rq.queue_free()
		upd_rq = null
		var f = FileAccess.open(tmp, FileAccess.READ)
		var sz = f.get_length() if f != null else 0
		if f != null:
			f.close()
		if res[0] != HTTPRequest.RESULT_SUCCESS or int(res[1]) != 200 or sz < 1000000:
			DirAccess.remove_absolute(tmp)
			upd_st = "fail"
			return
		var old = exe + ".old"
		if FileAccess.file_exists(old):
			DirAccess.remove_absolute(old)
		if DirAccess.rename_absolute(exe, old) != OK or DirAccess.rename_absolute(tmp, exe) != OK:
			upd_st = "fail"
			return
		_save_rec()
		OS.create_process(exe, [])
		get_tree().quit()
		return
	# 안드로이드 · 그 밖: 다운로드 링크를 열어요 (받은 apk를 눌러 설치)
	OS.shell_open(upd_url)
	upd_st = "open"

func _upd_ui(vs: Vector2) -> void:
	if upd_url == "":
		if app_ver != "":
			tx("버전 " + app_ver, Vector2(16, vs.y - 14), 12, Color(1, 1, 1, 0.3))
		return
	var r = Rect2(vs.x / 2.0 - 250, 18, 500, 58)
	btns.append([r, "upd"])
	var pulse = 0.5 + 0.5 * sin(Time.get_ticks_msec() * 0.005)
	box(r, Color("#1c2a1a"), Color("#7be06a", 0.6 + 0.4 * pulse), 2.0, 12.0)
	var t1 = "새 버전 출시  ·  눌러서 업데이트"
	var t2 = "지금 " + (app_ver if app_ver != "" else "?") + " → 새 버전 " + upd_new
	match upd_st:
		"dl":
			var got = upd_rq.get_downloaded_bytes() if upd_rq != null else 0
			var tot = upd_rq.get_body_size() if upd_rq != null else -1
			var fr = clampf(float(got) / float(tot), 0.0, 1.0) if tot > 0 else 0.0
			t1 = "새 버전 받는 중…  " + (str(int(fr * 100.0)) + "%" if tot > 0 else str(got / 1048576) + "MB")
			t2 = "다운로드 후 자동 재시작"
			draw_rect(Rect2(r.position + Vector2(12, 48), Vector2((r.size.x - 24) * fr, 4)), Color("#7be06a"))
		"fail":
			t1 = "업데이트 실패 · 다시 누르면 다운로드 페이지로 이동"
		"open":
			t1 = "다운로드 시작 · 받은 파일을 눌러 설치"
			t2 = "설치해도 기록 유지"
	txc(t1, r.get_center().x, r.position.y + 26, 17, Color("#d8ffcc"), F())
	txc(t2, r.get_center().x, r.position.y + 45, 12, Color(1, 1, 1, 0.6), FM())


# ═════════ 스킨 ═════════
func SKN() -> Dictionary:
	var d: Dictionary = _skin_of(skin_id)
	if d.has("only"):
		var ch: String = P.ch if (scene != "lobby" and not P.is_empty()) else sel_char
		if d.only != ch:
			return {}
	return d

# 로봇을 바꾸면 다른 로봇 전용 스킨 미리보기는 지워요
func _prev_fix() -> void:
	var d = _skin_of(skin_prev)
	if d.has("only") and d.only != sel_char:
		skin_prev = ""

func _star5(c: Vector2, r: float, col: Color) -> void:
	var pts = PackedVector2Array()
	for k in 10:
		pts.append(c + Vector2.from_angle(-PI / 2.0 + k * PI / 5.0) * (r if k % 2 == 0 else r * 0.45))
	draw_colored_polygon(pts, col)

func _skin_of(id: String) -> Dictionary:
	if D.SKINS.has(id):
		return D.SKINS[id]
	if D.MAS_SKIN.has(id):
		return D.MAS_SKIN[id]
	if D.LEG_SKIN.has(id):
		return D.LEG_SKIN[id]
	return {}

# 스킨 장식 (뒤: 날개 · 후광 · 망토 · 톱니 / 앞: 뿔 · 모자 · 가면 · 공전하는 것들)
func skin_decor(p: Vector2, fa: float, s: float, sk: Dictionary, id: String, t: float, front: bool) -> void:
	var a = Color(sk.a)
	var b = Color(sk.pc[1])
	var M = bx * Transform2D(fa, Vector2(s, s), 0.0, p)
	draw_set_transform_matrix(M)
	if sk.get("g", "") == "mas":
		_mas_decor(sk, id.ends_with("2"), t, front)
		draw_set_transform_matrix(bx)
		return
	if sk.get("g", "") == "leg" and LG_FN.has(id):
		draw_set_transform_matrix(bx)
		return
	if sk.get("g", "") == "leg":
		_leg_decor(id, sk, t, front, p, s)
		if _evo_on():
			draw_set_transform_matrix(M)
			_leg_evo(id, t, front, p, s, M)
		draw_set_transform_matrix(bx)
		return
	match id:
		"m1", "m7":
			if not front:
				var fl = sin(t * 5.0) * 0.22
				for sd in [-1.0, 1.0]:
					var w = PackedVector2Array()
					var base = Vector2(-4, 6 * sd)
					for k in 5:
						var ang: float = (PI * 0.62 + k * 0.17 + fl) * sd
						w.append(base + Vector2.from_angle(PI + ang * sd * sd) .rotated(0) * 0.0)
					var pts = PackedVector2Array([Vector2(-2, 5 * sd)])
					for k in 5:
						var ang2: float = PI - (0.5 + k * 0.28 + fl) * sd
						pts.append(Vector2.from_angle(ang2) * (24.0 - k * 2.5))
					pts.append(Vector2(-8, 4 * sd))
					for q in range(1, pts.size() - 1):
						var tri = PackedVector2Array([pts[0], pts[q], pts[q + 1]])
						if absf((tri[1] - tri[0]).cross(tri[2] - tri[0])) > 0.5:
							draw_colored_polygon(tri, Color("#fffaf0", 0.92))
					for k in 4:
						var ang3: float = PI - (0.6 + k * 0.28 + fl) * sd
						draw_line(Vector2(-3, 5 * sd), Vector2.from_angle(ang3) * (19.0 - k * 2.0), Color(a, 0.8), 1.2)
				if id == "m7":
					for k in 8:
						var ra = t * 0.8 + k * TAU / 8.0
						draw_line(Vector2.from_angle(ra) * 16.0, Vector2.from_angle(ra) * 30.0, Color(a, 0.35), 2.0)
			else:
				draw_set_transform_matrix(bx * Transform2D(0.0, Vector2(s, s), 0.0, p))
				draw_arc(Vector2(0, -2), 15.0, 0, TAU, 32, Color(a, 0.35 + 0.2 * sin(t * 3.0)), 4.0, true)
				draw_arc(Vector2(0, -2), 15.0, 0, TAU, 32, Color("#fff6c8"), 1.5, true)
		"m2":
			if not front:
				for k in 6:
					var fa2 = t * 2.0 + k * TAU / 6.0
					draw_circle(Vector2.from_angle(fa2) * (13.0 + 3.0 * sin(t * 9.0 + k)), 6.0 + 2.0 * sin(t * 7.0 + k), Color(b, 0.28))
				var fl = sin(t * 6.0) * 0.18
				for sd in [-1.0, 1.0]:
					var pts = PackedVector2Array([Vector2(-2, 5 * sd), Vector2(-6, (24 + fl * 10) * sd), Vector2(-12, 17 * sd), Vector2(-17, (22 + fl * 8) * sd), Vector2(-19, 12 * sd), Vector2(-24, (14 + fl * 6) * sd), Vector2(-12, 4 * sd)])
					draw_colored_polygon(pts, Color("#3a0a08"))
					draw_polyline(PackedVector2Array([Vector2(-2, 5 * sd), Vector2(-6, (24 + fl * 10) * sd), Vector2(-17, (22 + fl * 8) * sd), Vector2(-24, (14 + fl * 6) * sd)]), Color(a, 0.9), 1.3)
			else:
				for sd in [-1.0, 1.0]:
					draw_colored_polygon(PackedVector2Array([Vector2(4, 5 * sd), Vector2(14, 11 * sd), Vector2(8, 3 * sd)]), Color("#ffe0b0"))
		"m3":
			if front:
				for k in 3:
					var oa = t * 1.8 + k * TAU / 3.0
					var c = Vector2.from_angle(oa) * 22.0
					var hc = Color.from_hsv(fmod(t * 0.3 + k / 3.0, 1.0), 0.55, 1.0)
					draw_colored_polygon(PackedVector2Array([c + Vector2(0, -6), c + Vector2(4, 0), c + Vector2(0, 6), c + Vector2(-4, 0)]), hc)
			else:
				draw_circle(Vector2.ZERO, 19.0, Color.from_hsv(fmod(t * 0.3, 1.0), 0.5, 1.0, 0.22))
		"m5":
			if front:
				for sd in [-1.0, 1.0]:
					draw_colored_polygon(PackedVector2Array([Vector2(2, 6 * sd), Vector2(10, 16 * sd), Vector2(13, 18 * sd), Vector2(8, 4 * sd)]), Color("#f0e0c0"))
				for k in 2:
					var oa = t * 2.4 + k * PI
					var c = Vector2.from_angle(oa) * 24.0
					var tail = Vector2.from_angle(oa - 0.9) * 24.0
					draw_line(c, tail.lerp(c, 0.3), Color(a, 0.4), 4.0)
					draw_circle(c, 5.0 + sin(t * 10.0 + k) * 0.8, Color(a, 0.55))
					draw_circle(c, 2.8, Color("#e8faff"))
		"m6":
			if not front:
				for k in 6:
					var oa = t * 0.6 + k * TAU / 6.0
					var d = Vector2.from_angle(oa)
					draw_colored_polygon(PackedVector2Array([d * 26.0, d * 14.0 + d.orthogonal() * 4.0, d * 14.0 - d.orthogonal() * 4.0]), Color("#dff4ff", 0.9))
					draw_line(d * 14.0, d * 25.0, Color(a, 0.8), 1.2)
			else:
				for k in 3:
					var d = Vector2.from_angle(k * PI / 3.0)
					draw_line(-d * 4.5, d * 4.5, Color.WHITE, 1.4)
		"m8":
			if not front:
				var wv = sin(t * 4.0) * 3.0
				draw_colored_polygon(PackedVector2Array([Vector2(-2, -10), Vector2(-26, -14 + wv), Vector2(-32, 0 + wv * 0.5), Vector2(-26, 14 - wv), Vector2(-2, 10)]), Color("#120820", 0.95))
				draw_polyline(PackedVector2Array([Vector2(-26, -14 + wv), Vector2(-32, wv * 0.5), Vector2(-26, 14 - wv)]), Color(a, 0.8), 1.5)
				for k in 3:
					var q = fmod(t * 0.8 + k * 0.33, 1.0)
					draw_circle(Vector2(-14 - q * 20.0, sin(k * 2.0 + t) * 10.0), 2.5 * (1.0 - q), Color(a, 0.6 * (1.0 - q)))
			else:
				draw_circle(Vector2(5, 0), 4.0, Color(a, 0.5 + 0.3 * sin(t * 5.0)))
				draw_circle(Vector2(5, 0), 2.0, Color("#f0e0ff"))
		"m9":
			if not front:
				draw_set_transform_matrix(bx * Transform2D(t * 1.5, Vector2(s, s), 0.0, p))
				for k in 10:
					var d = Vector2.from_angle(k * TAU / 10.0)
					draw_colored_polygon(PackedVector2Array([d * 17.0 + d.orthogonal() * 3.0, d * 22.0 + d.orthogonal() * 2.0, d * 22.0 - d.orthogonal() * 2.0, d * 17.0 - d.orthogonal() * 3.0]), a)
				draw_arc(Vector2.ZERO, 17.0, 0, TAU, 30, a, 4.0, true)
			else:
				draw_set_transform_matrix(bx * Transform2D(0.0, Vector2(s, s), 0.0, p))
				for k in 3:
					var q = fmod(t * 0.7 + k * 0.33, 1.0)
					draw_circle(Vector2(8 + k * 3, -10 - q * 24.0), 3.0 + q * 5.0, Color(1, 1, 1, 0.35 * (1.0 - q)))
		"m10":
			if not front:
				draw_arc(Vector2.ZERO, 17.0, t, t + 4.4, 24, Color(a, 0.75), 2.5, true)
				draw_arc(Vector2.ZERO, 21.0, -t * 0.8, -t * 0.8 + 3.2, 20, Color(a.darkened(0.3), 0.6), 2.0, true)
			else:
				for k in 3:
					var oa = t * 1.3 + k * TAU / 3.0
					var c = Vector2.from_angle(oa) * 22.0
					var d = Vector2.from_angle(oa + PI / 2.0)
					draw_colored_polygon(PackedVector2Array([c - d * 5.0, c + d.orthogonal() * 3.0, c + d * 5.0, c - d.orthogonal() * 3.0]), Color("#7ae06a"))
				draw_circle(Vector2.from_angle(-t * 2.0) * 14.0, 2.2, Color("#d8ffb0", 0.9))
		"m11":
			if front:
				var c = Vector2.from_angle(t * 1.1) * 26.0
				draw_circle(c, 5.5, Color("#e8a85a"))
				draw_arc(c, 8.5, 0, TAU, 20, Color("#ffd8a0"), 1.5, true)
				draw_circle(Vector2.from_angle(-t * 2.0 + 1.0) * 18.0, 2.5, Color("#c8d0e0"))
			else:
				for k in 5:
					draw_circle(Vector2.from_angle(k * 1.3 + t * 0.2) * (20.0 + k * 2.0), 0.9, Color(1, 1, 1, 0.7))
		"ev_xmas":
			# 눈꽃 산타: 산타 모자 · 루돌프 뿔 · 공전하는 선물 · 내리는 눈꽃
			draw_set_transform_matrix(bx * Transform2D(0.0, Vector2(s, s), 0.0, p))
			if not front:
				for k in 6:
					var q = fmod(t * 0.35 + k / 6.0, 1.0)
					var sp = Vector2(-22 + k * 9.0 + sin(t + k) * 3.0, -26 + q * 52.0)
					for j in 3:
						var d = Vector2.from_angle(j * PI / 3.0 + t) * 2.2
						draw_line(sp - d, sp + d, Color(0.85, 0.95, 1.0, 0.8 * (1.0 - q)), 0.8)
			else:
				for sd in [-1.0, 1.0]:
					var b0 = Vector2(5 * sd, -12)
					draw_line(b0, b0 + Vector2(5 * sd, -8), Color("#8a5a32"), 2.0)
					draw_line(b0 + Vector2(3 * sd, -5), b0 + Vector2(8 * sd, -6), Color("#8a5a32"), 1.6)
					draw_line(b0 + Vector2(5 * sd, -8), b0 + Vector2(3 * sd, -12), Color("#8a5a32"), 1.6)
				draw_colored_polygon(PackedVector2Array([Vector2(-7, -10), Vector2(7, -10), Vector2(10, -22 + sin(t * 3.0)), Vector2(2, -18)]), Color("#e0303a"))
				draw_rect(Rect2(-8, -11, 16, 4), Color("#f4f4f4"))
				draw_circle(Vector2(10, -22 + sin(t * 3.0)), 2.6, Color("#f4f4f4"))
				for k in 2:
					var gp = Vector2.from_angle(t * 1.4 + k * PI) * 24.0
					draw_rect(Rect2(gp - Vector2(4, 4), Vector2(8, 8)), Color("#3ac060") if k == 0 else Color("#3a8aff"))
					draw_line(gp + Vector2(0, -4), gp + Vector2(0, 4), Color("#ffd040"), 1.6)
					draw_line(gp + Vector2(-4, 0), gp + Vector2(4, 0), Color("#ffd040"), 1.6)
					draw_circle(gp + Vector2(0, -5), 1.4, Color("#ffd040"))
		"mx1":
			if front:
				draw_set_transform_matrix(bx * Transform2D(0.0, Vector2(s, s), 0.0, p))
				draw_rect(Rect2(-6, -17, 12, 11), Color("#1a1a2a"))
				draw_rect(Rect2(-7, -8, 14, 3), Color("#ffd76a"))
				draw_circle(Vector2(0, -18), 2.2, Color("#ffd76a"))
				var c = Vector2.from_angle(t * 1.6) * 24.0
				draw_colored_polygon(PackedVector2Array([c + Vector2(0, -7), c + Vector2(5, 4), c + Vector2(-5, 4)]), Color("#1f7a45"))
				draw_circle(c + Vector2(0, -8), 2.0, Color("#ffd76a"))
				for k in 4:
					var q = fmod(t * 0.4 + k * 0.25, 1.0)
					draw_circle(Vector2(-18 + k * 12, -24 + q * 44.0), 1.4, Color(1, 1, 1, 0.8 * (1.0 - q)))
		"mx2":
			if front:
				draw_set_transform_matrix(bx * Transform2D(0.0, Vector2(s, s), 0.0, p))
				draw_circle(Vector2(0, -1), 6.5, Color("#eef2f6"))
				draw_circle(Vector2(-2.4, -2), 1.6, Color("#1a1a24"))
				draw_circle(Vector2(2.4, -2), 1.6, Color("#1a1a24"))
				draw_rect(Rect2(-2.5, 3, 5, 2), Color("#1a1a24"))
				var c = Vector2.from_angle(t * 1.5) * 25.0 + Vector2(0, sin(t * 4.0) * 2.0)
				draw_circle(c, 5.0, Color("#f4f8ff", 0.85))
				draw_colored_polygon(PackedVector2Array([c + Vector2(-5, 0), c + Vector2(5, 0), c + Vector2(3, 8), c + Vector2(0, 6), c + Vector2(-3, 8)]), Color("#f4f8ff", 0.85))
				draw_circle(c + Vector2(-1.8, -1), 1.0, Color("#1a1a24"))
				draw_circle(c + Vector2(1.8, -1), 1.0, Color("#1a1a24"))
				var pk = Vector2.from_angle(t * 1.5 + PI) * 25.0
				draw_circle(pk, 5.0, Color("#ff8a1a"))
				draw_rect(Rect2(pk + Vector2(-1, -7), Vector2(2, 3)), Color("#3a6a2a"))
				draw_circle(pk, 2.0, Color(a, 0.8))
		"k11":
			# 은하 사령관: 뒤에 도는 은하 소용돌이 · 어깨 견장 · 공전하는 별
			if not front:
				for arm in 2:
					var pts = PackedVector2Array()
					for k in 14:
						var q = k / 13.0
						pts.append(Vector2.from_angle(t * 0.9 + arm * PI + q * 3.2) * (6.0 + q * 22.0))
					draw_polyline(pts, Color(a, 0.45), 3.0, true)
				for k in 6:
					draw_circle(Vector2.from_angle(k * 1.7 + t * 0.4) * (12.0 + k * 2.5), 0.9, Color(1, 1, 1, 0.8))
			else:
				for sd in [-1.0, 1.0]:
					draw_rect(Rect2(-6, 6 * sd - 2.0, 8, 4), Color("#ffd76a"))
					draw_line(Vector2(-6, 6 * sd + 2.0 * sd), Vector2(2, 6 * sd + 2.0 * sd), Color("#ffd76a", 0.7), 1.0)
				var c = Vector2.from_angle(t * 1.6) * 24.0
				var st = PackedVector2Array()
				for k in 10:
					st.append(c + Vector2.from_angle(t * 3.0 + k * TAU / 10.0) * (5.0 if k % 2 == 0 else 2.2))
				draw_colored_polygon(st, Color("#f4ecff"))
		"k9":
			# 혜성: 뒤로 길게 끌리는 꼬리 · 얼음빛 머리
			if not front:
				for k in 3:
					var sp = 1.0 - k * 0.28
					var wv = sin(t * 6.0 + k) * 2.0
					draw_colored_polygon(PackedVector2Array([Vector2(-2, -8 * sp), Vector2(-40 * sp - 8, wv), Vector2(-2, 8 * sp)]), Color(b if k == 0 else a, 0.22 + k * 0.12))
				for k in 4:
					var q = fmod(t * 1.5 + k * 0.25, 1.0)
					draw_circle(Vector2(-10 - q * 34.0, sin(k * 3.0) * 6.0 * q), 1.6 * (1.0 - q) + 0.4, Color(1, 1, 1, 0.8 * (1.0 - q)))
			else:
				draw_circle(Vector2(8, 0), 4.5, Color(a, 0.45 + 0.2 * sin(t * 8.0)))
				draw_circle(Vector2(8, 0), 2.2, Color.WHITE)
		"k10":
			# 장미 기사: 가시 덩굴 고리 · 공전하는 꽃잎 · 가슴의 장미
			if not front:
				draw_arc(Vector2.ZERO, 19.0, 0, TAU, 36, Color("#2a5a2a", 0.9), 2.2, true)
				for k in 10:
					var d = Vector2.from_angle(k * TAU / 10.0 + t * 0.3)
					draw_colored_polygon(PackedVector2Array([d * 19.0 + d.orthogonal() * 1.6, d * 23.0, d * 19.0 - d.orthogonal() * 1.6]), Color("#3a7a3a"))
			else:
				for k in 4:
					var oa = t * 1.4 + k * TAU / 4.0
					var c = Vector2.from_angle(oa) * (25.0 + sin(t * 3.0 + k) * 2.0)
					var d = Vector2.from_angle(oa * 2.0)
					draw_colored_polygon(PackedVector2Array([c - d * 4.0, c + d.orthogonal() * 2.4, c + d * 4.0, c - d.orthogonal() * 2.4]), Color(a, 0.85))
				for k in 5:
					draw_circle(Vector2(-2, 0) + Vector2.from_angle(k * TAU / 5.0 + t) * 2.4, 2.4, Color("#d81a3a"))
				draw_circle(Vector2(-2, 0), 1.6, Color("#ff8aa0"))
		"k1":
			# 오로라: 뒤에서 일렁이는 초록·보라 빛 띠
			if not front:
				for band in 3:
					var pts = PackedVector2Array()
					var bc: Color = Color("#7affd4") if band != 1 else Color("#c08cff")
					for k in 18:
						var ang = PI * 0.45 + k * (PI * 1.1 / 17.0)
						pts.append(Vector2.from_angle(ang) * (19.0 + band * 4.5 + sin(t * 2.5 + k * 0.7 + band * 1.3) * 2.5))
					draw_polyline(pts, Color(bc, 0.35), 5.0, true)
					draw_polyline(pts, Color(bc, 0.8), 1.5, true)
			else:
				for k in 3:
					var q = fmod(t * 0.6 + k * 0.33, 1.0)
					draw_circle(Vector2.from_angle(k * 2.1 + t * 0.5) * 22.0 + Vector2(0, -q * 8.0), 1.5, Color(1, 1, 1, 0.9 * (1.0 - q)))
		"k4":
			# 번개 군단: 몸을 감싸고 지직거리는 번개 줄기
			if front:
				var seed_t = int(t * 12.0)
				var rr = RandomNumberGenerator.new()
				for arc in 3:
					rr.seed = seed_t * 7 + arc
					var a0 = rr.randf() * TAU
					var pts = PackedVector2Array()
					for k in 6:
						pts.append(Vector2.from_angle(a0 + k * 0.32) * (17.0 + rr.randf_range(-4.0, 5.0)))
					draw_polyline(pts, Color(a, 0.5), 3.5)
					draw_polyline(pts, Color.WHITE, 1.2)
				draw_circle(Vector2(6, 0), 2.6, Color(a))
			else:
				draw_circle(Vector2.ZERO, 18.0, Color(a, 0.08 + 0.08 * absf(sin(t * 9.0))))
		"k7":
			# 황금 제국: 머리 위 왕관 · 공전하는 금화 · 금빛 광채
			if not front:
				for k in 8:
					var ra = -t * 0.5 + k * TAU / 8.0
					draw_colored_polygon(PackedVector2Array([Vector2.from_angle(ra - 0.08) * 14.0, Vector2.from_angle(ra) * 27.0, Vector2.from_angle(ra + 0.08) * 14.0]), Color(a, 0.3))
			else:
				for k in 3:
					var c = Vector2.from_angle(t * 1.8 + k * TAU / 3.0) * 23.0
					var sq = absf(cos(t * 4.0 + k))
					draw_set_transform_matrix(M * Transform2D(0.0, Vector2(maxf(0.25, sq), 1.0), 0.0, c))
					draw_circle(Vector2.ZERO, 4.0, Color("#ffcc33"))
					draw_circle(Vector2.ZERO, 2.4, Color("#fff1a8"))
				draw_set_transform_matrix(bx * Transform2D(0.0, Vector2(s, s), 0.0, p))
				draw_colored_polygon(PackedVector2Array([Vector2(-8, -9), Vector2(-8, -16), Vector2(-4, -12), Vector2(0, -18), Vector2(4, -12), Vector2(8, -16), Vector2(8, -9)]), Color("#ffcc33"))
				draw_circle(Vector2(0, -18), 1.4, Color("#ff4a6a"))
				draw_rect(Rect2(-8, -10, 16, 2), Color("#c9a23a"))
		"k8":
			# 네온 사이버: 도는 육각 그리드 · 네온 바이저 · 글리치 조각
			if not front:
				var hp = PackedVector2Array()
				for k in 7:
					hp.append(Vector2.from_angle(t * 0.7 + k * TAU / 6.0) * 21.0)
				draw_polyline(hp, Color(sk.pc[0], 0.7), 2.0, true)
				var hp2 = PackedVector2Array()
				for k in 7:
					hp2.append(Vector2.from_angle(-t * 1.1 + k * TAU / 6.0 + 0.5) * 16.0)
				draw_polyline(hp2, Color(a, 0.55), 1.5, true)
			else:
				draw_line(Vector2(5, -5), Vector2(5, 5), Color(sk.pc[0]), 2.5)
				var rr = RandomNumberGenerator.new()
				rr.seed = int(t * 8.0)
				for k in 3:
					var c = Vector2(rr.randf_range(-24, 24), rr.randf_range(-24, 24))
					if c.length() > 14.0:
						draw_rect(Rect2(c, Vector2(rr.randf_range(3, 8), 2)), Color(a if k % 2 == 0 else Color(sk.pc[0]), 0.8))
		_:
			# kro: 빛 고리 + 공전하는 빛 알갱이
			if front:
				for k in 2:
					var c = Vector2.from_angle(t * 2.2 + k * PI) * 21.0
					draw_circle(c, 3.0, Color(b, 0.5))
					draw_circle(c, 1.6, Color(sk.pc[0]))
			else:
				draw_arc(Vector2.ZERO, 18.0, 0, TAU, 32, Color(a, 0.25 + 0.12 * sin(t * 3.0)), 3.0, true)
	draw_set_transform_matrix(bx)

func _lobby_skin(vs: Vector2, t: float) -> void:
	var mp = get_viewport().get_mouse_position()
	_store_tabs(vs)
	_vault_tabs(vs)
	# 왼쪽: 미리보기
	var cx = vs.x * 0.27
	var pr = Rect2(cx - 230, 70, 460, 560)
	var sk = _skin_of(skin_prev) if skin_prev != "" else SKN()
	var tc: Color = Color(D.SKIN_TIER[sk.g][1]) if not sk.is_empty() else Color("#9fb0c0")
	box(pr, Color(tc.darkened(0.88), 0.85), Color(tc, 0.4), 1.5, 18.0)
	for i in D.CHAR_ORDER.size():
		var id: String = D.CHAR_ORDER[i]
		var gap: float = minf(66.0, (pr.size.x - 16.0) / D.CHAR_ORDER.size())
		var cr: float = minf(24.0, gap * 0.46)
		var c = Vector2(cx + (i - (D.CHAR_ORDER.size() - 1) / 2.0) * gap, 130)
		var on: bool = id == sel_char
		draw_circle(c, cr, Color(1, 1, 1, 0.12) if on else Color(0, 0, 0, 0.3))
		if on:
			draw_arc(c, cr, 0, TAU, 32, tc, 2.0, true)
		# 로봇마다 지금 낀 스킨 (고른 로봇은 미리보기 스킨)
		var isid: String = (skin_prev if skin_prev != "" else skin_id) if on else _skin_for(id)
		var isk: Dictionary = _skin_of(isid)
		if not isk.is_empty():
			skin_decor(c, -PI / 2.0, 1.15 * cr / 24.0, isk, isid, t, false)
		bot_art(c, id, -PI / 2.0, 1.15 * cr / 24.0, Color(D.CHARS[id].col), 1, isk)
		if not isk.is_empty():
			skin_decor(c, -PI / 2.0, 1.15 * cr / 24.0, isk, isid, t, true)
		btns.append([Rect2(c - Vector2(cr, cr), Vector2(cr * 2.0, cr * 2.0)), "skch_" + id])
	var bc = Vector2(cx, 300)
	draw_circle(bc, 110, Color(tc, 0.07))
	var fa = -PI / 2.0 + sin(t * 1.2) * 0.25
	# 탄환 미리보기 (근접 로봇 그림자는 없음)
	for k in (0 if sel_char == "shadow" else 3):
		var q = fmod(t * 0.9 + k / 3.0, 1.0)
		var dir = Vector2.from_angle(fa + (k - 1) * 0.35)
		var X = bc + dir * (48.0 + q * 92.0)
		if sk.is_empty():
			draw_line(X, X - dir * 12.0, Color(D.CHARS[sel_char].col), 3.0)
			draw_circle(X, 3.5, Color.WHITE)
		else:
			draw_set_transform_matrix(bx * Transform2D(0.0, Vector2(1.6, 1.6), 0.0, X))
			draw_pr(Vector2.ZERO, dir, sk, Color.WHITE, false, true, t)
			draw_set_transform_matrix(bx)
	var pid: String = skin_prev if skin_prev != "" else skin_id
	if not sk.is_empty():
		skin_decor(bc, fa, 4.0, sk, pid, t, false)
	bot_art(bc, sel_char, fa, 4.0, Color(D.CHARS[sel_char].col), 1, sk)
	if not sk.is_empty():
		skin_decor(bc, fa, 4.0, sk, pid, t, true)
	if sel_char == "guard":
		for i in 2:
			_blade_draw(bc, t * 2.4 + i * PI, 128.0, 2.0, pid, t)
	var nm: String = sk.n if not sk.is_empty() else "기본"
	txc(nm, cx, 486, 28, Color.WHITE, FT())
	if not sk.is_empty():
		txc(D.SKIN_TIER[sk.g][0] + " 스킨", cx, 512, 15, tc, F())
		wtxt(FM(), cx - 200, 540, sk.d + (" · 판에서 13분을 버티면 진화" if sk.g == "leg" else ""), 400, 14, 2, Color(1, 1, 1, 0.7))
		if sk.g == "leg":
			var er = Rect2(pr.end.x - 132, 168, 120, 34)
			btns.append([er, "evo_prev"])
			box(er, Color("#3a1a08") if evo_prev else Color(0.08, 0.11, 0.15, 0.95), Color("#ff7a3a") if evo_prev else Color(1, 0.5, 0.25, 0.4), 2.0, 10.0)
			txc("진화 모습" if not evo_prev else "진화 전 모습", er.get_center().x, er.get_center().y + 5, 13, Color("#ffb07a"), F())
	else:
		txc("기본 색 · 기본 탄환", cx, 512, 15, Color(1, 1, 1, 0.55), F())
	if skin_prev != "" and owns_skin(skin_prev) == false and not D.MAS_SKIN.has(skin_prev):
		var oc = 0
		for ch in D.CHAR_ORDER:
			if owns_skin(skin_prev, ch):
				oc += 1
		if oc > 0:
			txc("다른 로봇 " + str(oc) + "종 보유 중", cx, 562, 12, Color("#9ae8ff"), F())
	if skin_prev != "" and not owns_skin(skin_prev):
		var b = Rect2(cx - 130, 572, 260, 50)
		if D.MAS_SKIN.has(skin_prev):
			txc(D.CHARS[D.MAS_SKIN[skin_prev].only].n + " 숙련 " + str(D.MAS_SKIN[skin_prev].lv) + "단계에서 획득", cx, 600, 16, Color("#7affd4"), F())
		elif sk.has("mlv"):
			txc(D.CHARS[sk.only].n + " 숙련 " + str(sk.mlv) + "단계에서 획득", cx, 600, 16, Color("#7affd4"), F())
		elif not _skin_buyable(skin_prev):
			txc(_skin_how(skin_prev), cx, 600, 15, Color("#ffd76a"), F())
		else:
			var price: int = int(D.SKIN_PRICE.get(sk.g, 900))
			var can: bool = cry() >= price
			b = Rect2(cx - 100, 572, 200, 50)
			btns.append([b, "buyskin_" + skin_prev])
			box(b, Color("#d9b04e") if can else Color(1, 1, 1, 0.06), Color("#ffe9a0") if can else Color(0, 0, 0, 0), 2.0, 10.0)
			txc(D.CHARS[sel_char].n + " 구매", b.get_center().x, b.position.y + 20, 12, Color("#2a1a02") if can else Color(1, 1, 1, 0.4), F())
			_cry_icon(b.position + Vector2(62, 36), 7.0)
			txc(str(price), b.get_center().x + 8, b.position.y + 42, 16, Color("#2a1a02") if can else Color(1, 1, 1, 0.4), F())

	# 오른쪽: 스킨 목록 (기본 + 19 + 숙련 2)
	var ids: Array = ["base"] + D.LEG_SKIN.keys().filter(func(k): return D.LEG_SKIN[k].only == sel_char) + D.SKIN_ORDER + D.MAS_SKIN.keys().filter(func(k): return D.MAS_SKIN[k].only == sel_char)
	var cols = 5
	var tw = 92.0
	var th = 98.0
	var gx = vs.x * 0.75 - (cols * (tw + 8) - 8) / 2.0
	var hov = ""
	for i in ids.size():
		var id: String = ids[i]
		var r = Rect2(gx + (i % cols) * (tw + 8), 92 + int(i / cols) * (th + 8), tw, th)
		var s2: Dictionary = _skin_of(id)
		var fc: Color = Color(D.SKIN_TIER[s2.g][1]) if not s2.is_empty() else Color("#9fb0c0")
		var on: bool = (id == "base" and skin_id == "") or id == skin_id
		box(r, Color("#16202c") if on else Color("#0e141c"), fc if on else Color(fc, 0.35), 2.5 if on else 1.2, 10.0)
		if s2.get("g", "") == "leg":
			draw_rect(r.grow(1.5), Color(fc, 0.35 + 0.25 * sin(t * 3.0 + i)), false, 2.0)
		var c = r.position + Vector2(tw / 2.0, 40)
		if not s2.is_empty():
			skin_decor(c, -PI / 2.0, 1.25, s2, id, t, false)
		bot_art(c, sel_char, -PI / 2.0, 1.25, Color(D.CHARS[sel_char].col), 1, s2)
		if not s2.is_empty():
			skin_decor(c, -PI / 2.0, 1.25, s2, id, t, true)
		txc(s2.n if not s2.is_empty() else "기본", r.get_center().x, r.end.y - 14, 12, Color.WHITE if on else Color(1, 1, 1, 0.7), F())
		if not owns_skin(id):
			draw_rect(Rect2(r.position + Vector2(2, 2), r.size - Vector2(4, 26)), Color(0, 0, 0, 0.45))
			_lock_icon(r.position + Vector2(tw - 16, 16))
			if D.MAS_SKIN.has(id) or s2.has("mlv"):
				txc("숙련 " + str(D.MAS_SKIN[id].lv if D.MAS_SKIN.has(id) else s2.mlv), r.get_center().x, r.position.y + 70, 11, Color("#7affd4"), F())
			elif not _skin_buyable(id):
				txc(_skin_short(id), r.get_center().x, r.position.y + 70, 11, Color("#ffd76a"), F())
			else:
				txc(str(D.SKIN_PRICE.get(s2.g, 900)), r.get_center().x + 6, r.position.y + 70, 12, Color("#bff7ff"), F())
				_cry_icon(Vector2(r.get_center().x - 20, r.position.y + 65), 6.0)
		if id == skin_prev:
			draw_rect(r, Color("#5af0ff"), false, 3.0)
		btns.append([r, "skin_" + id])
		if r.has_point(mp):
			hov = id
	if hov != "" and hov != "base" and not touch_ui:
		var s3: Dictionary = _skin_of(hov)
		var r = Rect2(mp + Vector2(16, 14), Vector2(280, 66))
		if r.end.x > vs.x - 8:
			r.position.x = mp.x - 296
		box(r, Color("#0b1118", 0.97), Color(D.SKIN_TIER[s3.g][1]), 2.0, 10.0)
		tx(s3.n + "  ·  " + D.SKIN_TIER[s3.g][0], r.position + Vector2(12, 24), 15, Color(D.SKIN_TIER[s3.g][1]))
		wtxt(FM(), r.position.x + 12, r.position.y + 46, s3.d, 256, 12, 2, Color(1, 1, 1, 0.8))


func _rot_ell(c: Vector2, rx: float, ry: float, rot: float) -> PackedVector2Array:
	var p = PackedVector2Array()
	for i in 10:
		var a = TAU * i / 10.0
		p.append(c + Vector2(cos(a) * rx, sin(a) * ry).rotated(rot))
	return p

# 탄환 (스킨별 모양)
func draw_pr(X: Vector2, v: Vector2, s: Dictionary, col: Color, big: bool, mine: bool, tm: float) -> void:
	if big:
		draw_circle(X, 10, Color(Color("#3ab0ff") if mine else Color("#ff3a2a"), 0.35))
		draw_line(X - v * 18.0, X, Color("#7fd8ff") if mine else Color("#ff6a4a"), 4.0)
		draw_circle(X, 4.5, Color("#e0f6ff") if mine else Color("#ffe0d0"))
		return
	if s.is_empty():
		draw_line(X - v * 12.0, X, col, 3.0)
		draw_circle(X, 3.0, Color.WHITE)
		return
	var a = Color(s.pc[0])
	var b = Color(s.pc[1])
	var an = v.angle()
	var R = func(pts: Array) -> PackedVector2Array:
		var o = PackedVector2Array()
		for q in pts:
			o.append(X + (q as Vector2).rotated(an))
		return o
	match s.get("pj", ""):
		"tsword":
			for i in 4:
				draw_circle(X - v * (6.0 + i * 6.0), 2.6 - i * 0.5, Color(b, 0.35 - i * 0.07))
			var sa = tm * 22.0
			var Q = func(pts: Array) -> PackedVector2Array:
				var o = PackedVector2Array()
				for q in pts:
					o.append(X + (q as Vector2).rotated(sa))
				return o
			draw_circle(X, 9.0, Color(b, 0.18))
			draw_colored_polygon(Q.call([Vector2(17, 0), Vector2(12, -2.6), Vector2(-6, -2.2), Vector2(-6, 2.2), Vector2(12, 2.6)]), a)
			draw_line(X + Vector2(-5, 0).rotated(sa), X + Vector2(16, 0).rotated(sa), Color(1, 1, 1, 0.8), 0.8)
			draw_colored_polygon(Q.call([Vector2(-6, -4), Vector2(-4, -4), Vector2(-4, 4), Vector2(-6, 4)]), b)
			draw_line(X + Vector2(-6, 0).rotated(sa), X + Vector2(-12, 0).rotated(sa), Color("#1a3040"), 2.4)
		"rmis":
			for i in 7:
				var sp = X - v * (10.0 + i * 7.0) + v.orthogonal() * sin(tm * 6.0 + i * 1.3) * (1.0 + i * 0.5)
				draw_circle(sp, 2.5 + i * 0.8, Color(0.75, 0.77, 0.8, 0.42 - i * 0.055))
			draw_circle(X - v * 9.0, 3.2, Color("#ffb040"))
			draw_colored_polygon(R.call([Vector2(9, 0), Vector2(4, -2.4), Vector2(-8, -2.4), Vector2(-8, 2.4), Vector2(4, 2.4)]), a)
			draw_colored_polygon(R.call([Vector2(9, 0), Vector2(4, -2.4), Vector2(4, 2.4)]), b)
			draw_colored_polygon(R.call([Vector2(-8, -2.4), Vector2(-11, -5.5), Vector2(-5, -2.4)]), Color("#9aa0a8"))
			draw_colored_polygon(R.call([Vector2(-8, 2.4), Vector2(-11, 5.5), Vector2(-5, 2.4)]), Color("#9aa0a8"))
		"moon":
			for i in 5:
				draw_circle(X - v * (8.0 + i * 7.0), 3.4 - i * 0.55, Color(0.75, 0.85, 1.0, 0.4 - i * 0.07))
			draw_line(X - v * 22.0, X + v * 4.0, Color("#dfe8ff"), 2.2)
			draw_colored_polygon(R.call([Vector2(12, 0), Vector2(3, -4.5), Vector2(5, 0), Vector2(3, 4.5)]), Color.WHITE)
			draw_colored_polygon(R.call([Vector2(-16, 0), Vector2(-22, -5), Vector2(-19, 0), Vector2(-22, 5)]), Color("#9ab0ff"))
			draw_arc(X - v * 4.0, 7.0, an + 1.2, an + 5.1, 12, Color(0.85, 0.9, 1.0, 0.55), 2.0, true)
		"nugget":
			for i in 3:
				draw_circle(X - v * (6.0 + i * 5.0), 1.8 - i * 0.4, Color(1.0, 0.8, 0.3, 0.6 - i * 0.18))
			var gk = R.call([Vector2(5, -1), Vector2(1, -4.5), Vector2(-4, -3), Vector2(-5, 2), Vector2(0, 4.5), Vector2(4.5, 3)])
			draw_colored_polygon(gk, Color("#e8b020"))
			draw_polyline(gk + PackedVector2Array([gk[0]]), Color("#6a4a10"), 1.0)
			draw_circle(X + Vector2(-1, -1.5).rotated(an), 1.4, Color("#fff4c0"))
		"gemshard":
			var hue: Array = [Color("#ff3a7a"), Color("#3ad8ff"), Color("#5aff9a"), Color("#c87aff")]
			var gc: Color = hue[int(absf(X.x * 0.37 + X.y * 0.11)) % 4]
			draw_line(X - v * 16.0, X, Color(gc, 0.35), 3.0)
			var gs = R.call([Vector2(7, 0), Vector2(0, -3.5), Vector2(-5, 0), Vector2(0, 3.5)])
			draw_colored_polygon(gs, gc)
			draw_colored_polygon(R.call([Vector2(7, 0), Vector2(0, -3.5), Vector2(0, 0)]), Color(1, 1, 1, 0.55))
			draw_circle(X + Vector2(sin(tm * 30.0) * 4.0, cos(tm * 23.0) * 4.0), 1.0, Color.WHITE)
		"arrow":
			draw_line(X - v * 18.0, X + v * 4.0, Color(b, 0.9), 2.0)
			draw_colored_polygon(R.call([Vector2(10, 0), Vector2(3, -3.5), Vector2(3, 3.5)]), a)
			draw_colored_polygon(R.call([Vector2(-14, 0), Vector2(-19, -4), Vector2(-16, 0), Vector2(-19, 4)]), Color(b, 0.8))
			draw_circle(X - v * 26.0, 2.0, Color(b, 0.25))
		"holy":
			draw_colored_polygon(_rot_ell(X + Vector2(-8, 0).rotated(an), 16, 5, an), Color(b, 0.35))
			draw_colored_polygon(R.call([Vector2(11, 0), Vector2(-2, -3.2), Vector2(-15, 0), Vector2(-2, 3.2)]), a)
			draw_circle(X, 5, Color(b, 0.35))
			draw_circle(X, 2.6, b)
			for i in 3:
				draw_rect(Rect2(X + Vector2(-19 - i * 6, sin(tm * 20 + i) * 3).rotated(an), Vector2(1.6, 1.6)), Color.WHITE)
		"dragon":
			for i in range(4, 0, -1):
				draw_circle(X - v * i * 6.0 + Vector2(sin(tm * 25 + i), cos(tm * 25 + i)) * 1.5, 7 - i, Color(b if i % 2 else a, 0.18 + 0.1 * (5 - i)))
			draw_circle(X, 11, Color(b, 0.35))
			draw_circle(X, 8, Color(b, 0.3))
			draw_circle(X, 5.5, a)
		"rainbow":
			var h = fmod(tm * 240.0, 360.0)
			for k in 3:
				draw_line(X - v * (30 - k * 6), X, Color.from_hsv(fmod((h + k * 70) / 360.0, 1.0), 0.6, 1.0, 0.85 - k * 0.2), 6 - k * 1.6)
			draw_circle(X, 5, Color(1, 1, 1, 0.35))
			draw_circle(X, 3, Color.WHITE)
		"aurora":
			draw_line(X - v * 26.0, X, Color(b, 0.35), 7.0)
			draw_line(X - v * 16.0, X, Color(a, 0.9), 3.0)
			draw_circle(X, 2.5, Color.WHITE)
		"fire":
			for i in range(3, 0, -1):
				draw_circle(X - v * i * 6.0, 5 - i, Color(b, 0.15 + 0.12 * (4 - i)))
			draw_circle(X, 8, Color(b, 0.4))
			draw_circle(X, 4, a)
		"ice":
			draw_line(X + Vector2(-18, 0).rotated(an), X + Vector2(-4, 0).rotated(an), Color(b, 0.4), 2.0)
			var pts: PackedVector2Array = R.call([Vector2(9, 0), Vector2(0, -3.5), Vector2(-7, 0), Vector2(0, 3.5)])
			draw_colored_polygon(pts, a)
			pts.append(pts[0])
			draw_polyline(pts, b, 1.0)
		"bolt":
			# 푸른 에너지 탄: 길쭉한 빛줄기 + 밝은 머리
			draw_line(X - v * 26.0, X, Color(b, 0.22), 7.0)
			draw_line(X - v * 18.0, X, Color(b, 0.6), 3.5)
			draw_line(X - v * 10.0, X + v * 3.0, Color(a, 0.95), 1.8)
			draw_circle(X + v * 2.0, 4.0, Color(b, 0.45))
			draw_circle(X + v * 2.0, 2.2, a)
		"petal":
			draw_circle(X - v * 10.0 + Vector2(sin(tm * 9), cos(tm * 9)) * 3.0, 1.8, Color(a, 0.6))
			draw_circle(X - v * 18.0, 1.3, Color(a, 0.6))
			draw_colored_polygon(_rot_ell(X, 6, 3, tm * 12), b)
			draw_colored_polygon(_rot_ell(X + Vector2(1, 0).rotated(tm * 12), 3, 1.5, tm * 12), a)
		"snowball":
			for i in 3:
				draw_circle(X - v * (6.0 + i * 5.0), 1.6 - i * 0.4, Color(1, 1, 1, 0.5 - i * 0.15))
			draw_circle(X, 5, a)
			draw_arc(X, 5, 0, TAU, 12, b, 1.2)
		"ghost":
			var gp = PackedVector2Array()
			for i in 7:
				gp.append(X + Vector2(-9 - (i % 2) * 3 + sin(tm * 12 + i) * 1.0, -4 + i * 1.33).rotated(an))
			for i in 7:
				var qa = PI / 2.0 - i * PI / 6.0
				gp.append(X + Vector2(cos(qa) * 5.0, sin(qa) * 4.0).rotated(an))
			draw_colored_polygon(gp, Color(a, 0.85))
			draw_circle(X + Vector2(1.5, -1.4).rotated(an), 0.9, Color("#1a1a2a"))
			draw_circle(X + Vector2(1.5, 1.4).rotated(an), 0.9, Color("#1a1a2a"))
		"jelly":
			draw_circle(X, 9, Color(b, 0.25))
			for i in 3:
				draw_line(X - v * 3.0 + Vector2(0, -3 + i * 3).rotated(an), X - v * (14.0 + i * 2.0) + Vector2(0, -3 + i * 3 + sin(tm * 14 + i) * 1.5).rotated(an), Color(b, 0.6), 1.2)
			draw_colored_polygon(_rot_ell(X, 5, 4.5, an), Color(b, 0.7))
			draw_circle(X, 2.4, a)
		"wisp":
			for i in range(4, 0, -1):
				draw_circle(X - v * i * 5.0 + Vector2(0, sin(tm * 18 + i) * 1.6).rotated(an), 5.0 - i * 0.8, Color(b, 0.15 + 0.08 * (5 - i)))
			draw_circle(X, 7, Color(b, 0.35))
			draw_circle(X, 4, a)
		"void":
			draw_line(X - v * 22.0, X, Color(0.1, 0.05, 0.2, 0.7), 6.0)
			draw_line(X - v * 18.0, X, Color(b, 0.8), 2.0)
			var vp = PackedVector2Array()
			for i in 8:
				vp.append(X + Vector2.from_angle(i * PI / 4.0 + tm * 5.0) * (6.0 if i % 2 else 2.5))
			draw_colored_polygon(vp, b)
			draw_circle(X, 2, a)
		"gear":
			var gp = PackedVector2Array()
			for i in 24:
				gp.append(X + Vector2.from_angle(tm * 14.0 + i * TAU / 24.0) * (6.0 if (i % 4 == 1 or i % 4 == 2) else 4.5))
			draw_colored_polygon(gp, b)
			draw_circle(X, 1.8, Color("#4a3420"))
			draw_circle(X - v * 12.0, 3, Color(0.9, 0.9, 0.9, 0.3))
		"seed":
			draw_circle(X, 7, Color(a, 0.3))
			draw_colored_polygon(_rot_ell(X, 4.5, 2.6, an), Color("#c89a5a"))
			draw_colored_polygon(_rot_ell(X - v * 4.0, 3.5, 1.4, an + 0.8), b)
			for i in 2:
				draw_circle(X - v * (10.0 + i * 7.0), 1.4, Color(a, 0.6 - i * 0.2))
		"planet":
			draw_line(X - v * 18.0, X, Color(a, 0.3), 3.0)
			draw_circle(X, 5, b)
			draw_line(X + Vector2(-9, 2).rotated(0.3), X + Vector2(9, -2).rotated(0.3), a, 1.6)
			draw_circle(X + Vector2(-1.5, -1.5), 1.5, Color(1, 1, 1, 0.4))
		"bubble":
			var q = [[0.0, 5.0], [10.0, 2.5], [18.0, 1.6]]
			for i in 3:
				draw_arc(X - v * q[i][0] + Vector2(0, sin(tm * 8 + i) * 2.0 if i else 0.0), q[i][1], 0, TAU, 12, Color(b, 1.0 - i * 0.3), 1.5)
			draw_rect(Rect2(X - Vector2(2, 3), Vector2(2, 2)), a)
		_:
			draw_circle(X, 10, Color(b, 0.3))
			draw_line(X - v * 20.0, X, Color(b, 0.5), 2.0)
			var st = PackedVector2Array()
			for i in 10:
				var r = 2.6 if i % 2 else 6.5
				var qa = i * PI / 5.0 + tm * 6.0
				st.append(X + Vector2(cos(qa), sin(qa)) * r)
			draw_colored_polygon(st, a)


# ═════════ 꾸미기: 상자 · 파편 · 구매 · 장착 · 별 뽑기 · 배틀패스 (웹 로직 그대로) ═════════
const FN = {"r": 6, "b": 5, "t": 4}
const FREF = {"ju": 15, "b": 20, "kro": 60}
const SEASON = {"id": 1, "n": "시즌 1 · 은하 원정", "d": "별의 바다를 건너는 첫 원정 · 보상: 은하 세트"}
var box_res: Array = []
var box_t0 = 0.0
var box_star = false
var box_shown = 0

# ═════════ 가디언 칼날 (스킨마다 다른 무기 · 휘두른 자국) ═════════
func _blade_draw(c: Vector2, a: float, rad: float, sc: float, sid: String, t: float, bi: int = 0) -> void:
	var sk: Dictionary = _skin_of(sid)
	var tc: Color = Color(sk.a) if not sk.is_empty() else Color("#bfe0ff")
	# 휘두른 자국
	for k in 3:
		draw_arc(c, rad, a - 0.75 + k * 0.2, a, 12, Color(tc, 0.07 + k * 0.06), (10.0 - k * 2.5) * sc, true)
	var bp = c + Vector2.from_angle(a) * rad
	if sid == "lg_yone" or sid == "lg_lava":
		draw_set_transform_matrix(bx * Transform2D(0.0, Vector2.ONE * sc * 1.6, 0.0, bp))
		LA.t = Time.get_ticks_msec() * 0.001
		LA.blade1("l" if sid == "lg_lava" else "d", bi, a)
		draw_set_transform_matrix(bx)
		return
	var spin = a * 3.0
	if sid in ["m1", "m7", "m6", "k7", "k8", "k1", "mx2", "m10", "k10", "mx1", "m5", "k9", "lg_yone", "lg_lava"]:
		spin = a + PI / 2.0
	draw_set_transform_matrix(bx * Transform2D(spin, Vector2.ONE * sc, 0.0, bp))
	_blade_art(sid, t, 1.0)
	draw_set_transform_matrix(bx)

func _blade_art(sid: String, t: float, al: float) -> void:
	match sid:
		"lg_yone":
			# 카타나: 흰 칼날 · 붉은/푸른 기운 · 금빛 코등이
			var gc = Color("#ff4a5a") if sin(t * 1.3) > 0.0 else Color("#6ab8ff")
			draw_colored_polygon(PackedVector2Array([Vector2(-6, -4), Vector2(20, -3.5), Vector2(30, 0), Vector2(20, 3.5), Vector2(-6, 4)]), Color(gc, 0.3 * al))
			draw_colored_polygon(PackedVector2Array([Vector2(-4, -1.6), Vector2(20, -1.8), Vector2(28, 0.5), Vector2(20, 1.6), Vector2(-4, 1.6)]), Color(0.95, 0.97, 1.0, al))
			draw_line(Vector2(-4, 1.6), Vector2(22, 1.4), Color(gc, al), 1.0)
			draw_colored_polygon(_rot_ell(Vector2(-6, 0), 1.6, 5.0, 0.0), Color("#c9a23a", al))
			draw_rect(Rect2(-17, -1.6, 10, 3.2), Color("#1a1420", al))
		"lg_lava":
			# 불타는 도끼
			draw_rect(Rect2(-14, -1.6, 26, 3.2), Color("#3a2418", al))
			draw_colored_polygon(PackedVector2Array([Vector2(6, -2), Vector2(10, -12), Vector2(18, -10), Vector2(16, 0), Vector2(18, 10), Vector2(10, 12), Vector2(6, 2)]), Color("#ff8a3a", al))
			draw_colored_polygon(PackedVector2Array([Vector2(10, -8), Vector2(15, -7), Vector2(13, 0), Vector2(15, 7), Vector2(10, 8)]), Color("#ffd25a", al))
			for k in 3:
				draw_circle(Vector2(14 + sin(t * 10.0 + k) * 2.0, -12.0 + k * 12.0), 3.0, Color("#ff6a1f", 0.5 * al))
		"m1", "m7":
			# 빛의 검: 흰 칼날 · 금빛 가드 · 광채
			var g = Color("#ffd25a") if sid == "m1" else Color("#ffd76a")
			draw_colored_polygon(PackedVector2Array([Vector2(-20, -3), Vector2(16, -4), Vector2(24, 0), Vector2(16, 4), Vector2(-20, 3)]), Color(g, 0.3 * al))
			draw_colored_polygon(PackedVector2Array([Vector2(-6, -2.5), Vector2(16, -2.5), Vector2(22, 0), Vector2(16, 2.5), Vector2(-6, 2.5)]), Color(1, 1, 0.95, al))
			draw_rect(Rect2(-9, -7, 3, 14), Color(g, al))
			draw_rect(Rect2(-16, -1.5, 7, 3), Color(g.darkened(0.3), al))
			if sid == "m7":
				draw_circle(Vector2(22, 0), 4.0 + sin(t * 8.0), Color(1, 1, 0.8, 0.5 * al))
		"m2":
			# 용의 발톱: 붉은 갈고리 세 개 · 불꽃
			for k in 3:
				var o = (k - 1) * 5.0
				draw_colored_polygon(PackedVector2Array([Vector2(-10, o - 1.5), Vector2(8, o - 2), Vector2(16, o + 3), Vector2(6, o + 1.5), Vector2(-10, o + 1.5)]), Color("#ffe0b0", al))
			for k in 3:
				draw_circle(Vector2(-12 - k * 5.0, sin(t * 12.0 + k) * 2.0), 4.0 - k, Color("#ff6a1f", 0.6 * al))
		"m3":
			# 프리즘 조각: 무지갯빛 결정
			var hc = Color.from_hsv(fmod(t * 0.4, 1.0), 0.5, 1.0, al)
			draw_colored_polygon(PackedVector2Array([Vector2(18, 0), Vector2(0, -7), Vector2(-18, 0), Vector2(0, 7)]), hc)
			draw_colored_polygon(PackedVector2Array([Vector2(18, 0), Vector2(0, -7), Vector2(0, 0)]), Color(1, 1, 1, 0.55 * al))
		"m5":
			# 도깨비 방망이: 울퉁불퉁 가시 몽둥이
			draw_rect(Rect2(-18, -2.5, 14, 5), Color("#6a4a2a", al))
			draw_circle(Vector2(4, 0), 7.5, Color("#8a5a2a", al))
			draw_circle(Vector2(13, 0), 6.0, Color("#8a5a2a", al))
			for k in 6:
				var d = Vector2.from_angle(k * TAU / 6.0 + 0.3)
				draw_colored_polygon(PackedVector2Array([Vector2(8, 0) + d * 7.0 + d.orthogonal() * 2.0, Vector2(8, 0) + d * 12.0, Vector2(8, 0) + d * 7.0 - d.orthogonal() * 2.0]), Color("#f0e0c0", al))
			draw_circle(Vector2(8, 0), 2.5, Color("#4ac8ff", 0.8 * al))
		"m6":
			# 얼음 검: 투명한 푸른 칼날 · 서리
			draw_colored_polygon(PackedVector2Array([Vector2(-6, -3.5), Vector2(14, -4), Vector2(24, 0), Vector2(14, 4), Vector2(-6, 3.5)]), Color("#cdeeff", 0.9 * al))
			draw_line(Vector2(-6, 0), Vector2(22, 0), Color(1, 1, 1, al), 1.2)
			draw_rect(Rect2(-9, -6, 3, 12), Color("#6ac8ff", al))
			draw_rect(Rect2(-16, -1.5, 7, 3), Color("#3a7ab0", al))
			for k in 3:
				draw_circle(Vector2(-4 + k * 9.0, sin(t * 6.0 + k) * 6.0), 1.3, Color(1, 1, 1, 0.8 * al))
		"m8":
			# 공허의 초승달
			draw_colored_polygon(_crescent(14.0, 9.0, 4.0), Color("#8a3aff", al))
			draw_colored_polygon(_crescent(11.0, 7.0, 3.0), Color("#1a0e2a", al))
			draw_circle(Vector2(0, 0), 2.0, Color("#f0e0ff", al))
		"m9":
			# 회전 톱날
			for k in 12:
				var d = Vector2.from_angle(k * TAU / 12.0 + t * 10.0)
				draw_colored_polygon(PackedVector2Array([d * 9.0 + d.orthogonal() * 2.5, d * 14.0, d * 9.0 - d.orthogonal() * 1.0]), Color("#c9a23a", al))
			draw_circle(Vector2.ZERO, 10.0, Color("#b8733a", al))
			draw_circle(Vector2.ZERO, 3.5, Color("#3a2a1a", al))
		"m10":
			# 잎사귀 칼날
			draw_colored_polygon(PackedVector2Array([Vector2(-14, 0), Vector2(-4, -6), Vector2(10, -5), Vector2(20, 0), Vector2(10, 5), Vector2(-4, 6)]), Color("#5ac85a", al))
			draw_line(Vector2(-16, 0), Vector2(18, 0), Color("#2a7a2a", al), 1.3)
			for k in 3:
				draw_line(Vector2(-4 + k * 7.0, 0), Vector2(k * 7.0, -4), Color("#2a7a2a", al), 1.0)
				draw_line(Vector2(-4 + k * 7.0, 0), Vector2(k * 7.0, 4), Color("#2a7a2a", al), 1.0)
		"m11":
			# 고리 행성
			draw_circle(Vector2.ZERO, 8.0, Color("#e8a85a", al))
			draw_circle(Vector2(-2, -2), 3.0, Color("#ffd8a0", al))
			draw_arc(Vector2.ZERO, 13.0, 0, TAU, 24, Color("#ffd8a0", al), 2.0, true)
		"mx1":
			# 지팡이 사탕
			for k in 6:
				draw_line(Vector2(-16 + k * 4.0, 0), Vector2(-12 + k * 4.0, 0), Color("#d83a3a", al) if k % 2 == 0 else Color(1, 1, 1, al), 4.5)
			draw_arc(Vector2(12, -5), 5.0, -PI / 2.0, PI / 2.0, 10, Color("#d83a3a", al), 4.5)
			draw_circle(Vector2(12, -10), 2.2, Color(1, 1, 1, al))
		"mx2":
			# 사신의 낫
			draw_line(Vector2(-18, 0), Vector2(12, 0), Color("#4a3a2a", al), 3.0)
			draw_colored_polygon(PackedVector2Array([Vector2(12, 0), Vector2(8, -6), Vector2(-2, -14), Vector2(10, -10), Vector2(16, -2)]), Color("#d8e0e8", al))
			draw_circle(Vector2(-18, 0), 2.5, Color("#8affb0", 0.8 * al))
		"k11":
			# 별 수리검
			var st = PackedVector2Array()
			for k in 8:
				st.append(Vector2.from_angle(t * 9.0 + k * TAU / 8.0) * (13.0 if k % 2 == 0 else 4.0))
			draw_colored_polygon(st, Color("#c08cff", al))
			draw_circle(Vector2.ZERO, 2.5, Color(1, 1, 1, al))
		"k9":
			# 혜성: 빛나는 머리 + 꼬리
			draw_colored_polygon(PackedVector2Array([Vector2(8, -5), Vector2(-22, 0), Vector2(8, 5)]), Color("#5a9aff", 0.5 * al))
			draw_circle(Vector2(8, 0), 6.0, Color("#9ad8ff", al))
			draw_circle(Vector2(9, -1), 3.0, Color(1, 1, 1, al))
		"k10":
			# 장미 검: 가시 줄기 끝에 장미
			draw_line(Vector2(-16, 0), Vector2(10, 0), Color("#2a5a2a", al), 2.5)
			for k in 3:
				draw_colored_polygon(PackedVector2Array([Vector2(-10 + k * 8.0, -1), Vector2(-7 + k * 8.0, -5), Vector2(-5 + k * 8.0, -1)]), Color("#3a7a3a", al))
			for k in 5:
				draw_circle(Vector2(14, 0) + Vector2.from_angle(k * TAU / 5.0 + t * 2.0) * 3.2, 3.2, Color("#d81a3a", al))
			draw_circle(Vector2(14, 0), 2.0, Color("#ff8aa0", al))
		"k1":
			# 오로라 띠 검
			for k in 4:
				var y = -4.5 + k * 3.0
				draw_line(Vector2(-16, y), Vector2(18 - absf(y) * 2.0, y + sin(t * 6.0 + k) * 1.0), Color("#7affd4", al) if k % 2 == 0 else Color("#c08cff", al), 2.2)
		"k4":
			# 번개 칼날
			draw_colored_polygon(PackedVector2Array([Vector2(-16, 3), Vector2(-1, -3), Vector2(1, 1.5)]), Color("#ffe14a", al))
			draw_colored_polygon(PackedVector2Array([Vector2(-1, -1.5), Vector2(18, -4), Vector2(3, 3)]), Color("#ffe14a", al))
			draw_polyline(PackedVector2Array([Vector2(-16, 2), Vector2(-2, -3), Vector2(0, 1), Vector2(18, -4)]), Color(1, 1, 1, al), 1.2)
		"k7":
			# 황금 검: 보석 박힌 금빛 칼날
			draw_colored_polygon(PackedVector2Array([Vector2(-6, -3.5), Vector2(16, -3.5), Vector2(24, 0), Vector2(16, 3.5), Vector2(-6, 3.5)]), Color("#ffcc33", al))
			draw_line(Vector2(-6, 0), Vector2(22, 0), Color("#fff1a8", al), 1.2)
			draw_rect(Rect2(-10, -8, 4, 16), Color("#c9a23a", al))
			draw_circle(Vector2(-8, 0), 2.2, Color("#ff4a6a", al))
			draw_rect(Rect2(-18, -1.8, 8, 3.6), Color("#8a6a1a", al))
		"k8":
			# 네온 광선검
			draw_line(Vector2(-6, 0), Vector2(24, 0), Color("#ff3ad0", 0.4 * al), 9.0)
			draw_line(Vector2(-6, 0), Vector2(24, 0), Color("#3affe8", al), 3.0)
			draw_line(Vector2(-6, 0), Vector2(24, 0), Color(1, 1, 1, al), 1.0)
			draw_rect(Rect2(-16, -2.5, 10, 5), Color("#2a2a3a", al))
		_:
			draw_colored_polygon(PackedVector2Array([Vector2(16, 0), Vector2(0, -5), Vector2(-16, 0), Vector2(0, 5)]), Color(0.87, 0.94, 1.0, al))

func _crescent(r1: float, r2: float, off: float) -> PackedVector2Array:
	var pts = PackedVector2Array()
	for k in 13:
		pts.append(Vector2.from_angle(-PI / 2.0 + k * PI / 12.0) * r1)
	for k in 13:
		pts.append(Vector2(off, 0) + Vector2.from_angle(PI / 2.0 - k * PI / 12.0) * r2)
	return pts

func _toggle(r: Rect2, id: String, t1: String, t2: String, on: bool) -> void:
	btns.append([r, id])
	box(r, Color("#16202c"), Color("#ffd76a") if on else Color(1, 1, 1, 0.15), 2.0, 12.0)
	tx(t1, r.position + Vector2(20, 30), 18, Color.WHITE)
	tx(t2, r.position + Vector2(20, 50), 12, Color(1, 1, 1, 0.55))
	var sw = Rect2(r.end.x - 86, r.position.y + 17, 66, 30)
	box(sw, Color("#4a8a3a") if on else Color("#2a3440"), Color(0, 0, 0, 0), 0.0, 15.0)
	draw_circle(Vector2(sw.end.x - 15 if on else sw.position.x + 15, sw.get_center().y), 12, Color.WHITE)
	txc("켜짐" if on else "꺼짐", sw.position.x - 30, sw.get_center().y + 6, 14, Color("#ffd76a") if on else Color(1, 1, 1, 0.5))

# ═════════ 피해 기록 (무기마다 1타 · 초당 · 총합) ═════════
func src_name(k: String) -> String:
	match k:
		"atk": return (D.CHARS[P.ch].atk.n + " (평타)") if D.CHARS[P.ch].atk.n not in ["", "없음"] else "기본 공격"
		"whirl": return "분쇄 회오리"
		"cc": return "커튼콜"
		"rock": return "폭탄 돌"
		"static": return "방전"
		"mstorm": return "폭풍의 눈"
		"mstar": return "블랙홀"
		"flame": return "화염 방사"
		"ovh": return "과열 폭발"
		"leap": return "그림자 도약"
		"tur": return "포탑"
		"hole": return "블랙홀"
		"tvol": return "일제 사격"
		"tboom": return "자폭 장치"
		"secho": return "잔상 베기"
		"sstorm": return "그림자 난무"
		"quake": return "지진"
		"squad": return "로봇 군단"
		"burn": return "화상"
		"syn": return "연쇄 · 시너지"
		"trail": return "불꽃 잔상"
		"mineb": return "광산 폭발"
		"passive", "etc": return "기타 효과"
	if D.WEAPONS.has(k):
		return D.WEAPONS[k].n
	return k

func src_col(k: String) -> Color:
	if k == "atk" or k == "whirl" or k == "trail":
		return Color(D.CHARS[P.ch].col)
	if D.WEAPONS.has(k):
		return Color(D.WEAPONS[k].col)
	match k:
		"squad": return Color("#9ad8ff")
		"burn": return Color("#ff8a3a")
		"syn": return Color("#ffe14a")
	return Color(1, 1, 1, 0.7)

# 일시정지: 증강 효과 말풍선
func _aug_tip(at: Vector2, t: Array, n: int, vs: Vector2) -> void:
	var cat = {"w": "무기", "s": "능력", "o": "평타 강화", "b": "로봇 동료", "c": "전용 증강", "L": "전설", "O": "과부하 강화", "X": "과부하 변신"}
	var ty: String = t[2]
	var id: String = t[3]
	var ds = ""
	var lv = ""
	match ty:
		"w":
			if D.WEAPONS.has(id):
				ds = D.WEAPONS[id].d + "."
				lv = "현재 Lv " + str(W.get(id, 0)) + " / 5   ·   " + D.WEAPONS[id].lv
		"s":
			if D.STATS.has(id):
				ds = D.STATS[id].d + " (레벨마다)"
				lv = "현재 Lv " + str(SL.get(id, 0)) + " / 5"
		"o":
			if D.ONHIT.has(id):
				ds = D.ONHIT[id].d
				lv = "현재 Lv " + str(OH.get(id, 0)) + " / 3"
		"b":
			if D.BOTS.has(id):
				ds = D.BOTS[id].d + ". 같은 동료 3대가 모이면 " + D.BOTS[id].up + "."
				lv = str(n) + "번 획득"
	if ds == "" and t.size() > 4:
		ds = str(t[4])
	var w = 340.0
	var col = Color(D.RAR[int(t[1])].c)
	var lines = ceilf(FM().get_string_size(ds, HORIZONTAL_ALIGNMENT_LEFT, -1, 13).x / (w - 28.0) + 0.15)
	var h = 58.0 + lines * 18.0 + (22.0 if lv != "" else 0.0)
	var r = Rect2(at, Vector2(w, h))
	if r.end.x > vs.x - 8.0:
		r.position.x = vs.x - 8.0 - w
	if r.end.y > vs.y - 100.0:
		r.position.y = at.y - h - 34.0
	box(r, Color("#0b1118", 0.98), col, 2.0, 10.0)
	tx(t[0], r.position + Vector2(14, 26), 17, col)
	tx(str(cat.get(ty, t[5] if t.size() > 5 else "")), r.position + Vector2(w - 120, 26), 12, Color(1, 1, 1, 0.5), HORIZONTAL_ALIGNMENT_RIGHT, 106)
	var yy = r.position.y + 50.0
	yy += wtxt(FM(), r.position.x + 14, yy, ds, w - 28.0, 13, 4, Color(1, 1, 1, 0.88), HORIZONTAL_ALIGNMENT_LEFT)
	if lv != "":
		tx(lv, Vector2(r.position.x + 14, yy + 6), 12, Color("#ffe9a0"))

func _src_desc(k: String) -> String:
	match k:
		"atk": return D.CHARS[P.ch].n + " 기본 공격"
		"whirl": return "가디언 패시브 · 분쇄 스택을 모으면 회오리"
		"cc": return "스나이퍼 패시브 · 집중이 가득 차면 초장거리 저격 4발"
		"squad": return "동료 로봇 " + str(SQ.size()) + "대의 공격 합계"
		"burn": return "화염 시너지 · 불붙은 적이 받는 지속 피해"
		"syn": return "원소 시너지 · 번개 연쇄 · 폭발 등"
		"trail": return "이동 경로에 남는 불꽃"
		"mineb": return "마이너 패시브 · 광맥 폭발"
		"rock": return "마이너 패시브 · 폭탄 돌 폭발"
		"static": return "정전기 발전기 · 질주 최대일 때 번개"
		"mstorm": return "폭풍 군주 · 평타 8번마다 번개 폭풍"
		"mstar": return "심연의 별 · 무기 5번마다 블랙홀"
		"flame": return "파이롯 기본 공격 · 가까운 적에게 자동으로 뿜는 불길"
		"ovh": return "파이롯 패시브 · 압력이 가득 차면 폭발"
		"leap": return "그림자 패시브 · 잡으면 다음 적에게 도약해서 벰"
		"tur": return "엔지니어 패시브 · 6초마다 세우는 포탑"
		"hole": return "중력술사 패시브 · 끌어당기고 터지는 블랙홀"
		"tvol": return "엔지니어 각성 · 12초마다 포탑 일제 레이저"
		"tboom": return "엔지니어 증강 · 포탑이 사라질 때 폭발"
		"secho": return "그림자 각성 · 도약한 자리의 잔상이 한 번 더 벰"
		"sstorm": return "그림자 각성 · 연속 처치 10번마다 화면 전체 베기"
		"quake": return "마이너 패시브 · 지진 (둔화 · 방어 저하)"
	if D.WEAPONS.has(k):
		return "무기 Lv " + str(W.get(k, 0)) + " · " + D.WEAPONS[k].d
	return "그 밖의 피해"

func _src_type(k: String) -> Array:
	if k in ["atk", "whirl", "trail", "squad", "cc"] or (k == "missile" and P.ch == "runner"):
		return ["물리", Color("#ff9a4a")]
	if k == "pick" or k == "mineb" or k == "rock" or k == "quake":
		return ["혼합", Color("#e0a0ff")]
	return ["마법", Color("#b07aff")]

# 일시정지: 피해 상세 (모든 피해원 · 타격 · 최대 · 치명 · 처치 · 초당 · 저항)
func _dmg_detail(vs: Vector2) -> void:
	var ks: Array = DMG.keys().filter(func(k): return float(DMG[k].tot) > 0.0)
	ks.sort_custom(func(a, b): return float(DMG[a].tot) > float(DMG[b].tot))
	var sum = 0.0
	var kt = 0
	for k in DMG:
		sum += float(DMG[k].tot)
		kt += int(DMG[k].get("k", 0))
	var pw = minf(vs.x - 60.0, 1180.0)
	var x = vs.x / 2.0 - pw / 2.0
	txc("피해 상세", vs.x / 2.0, 60, 32, Color("#ffd0c0"), FT())
	txc("총 피해 " + _num(sum) + "   ·   초당 " + _num(sum / maxf(1.0, T)) + "   ·   처치 " + str(kills), vs.x / 2.0, 90, 15, Color(1, 1, 1, 0.7), F())
	var rh = 46.0
	var maxr = int((vs.y - 230.0) / rh)
	var pr = Rect2(x, 108, pw, 44 + mini(ks.size(), maxr) * rh)
	box(pr, Color(0.03, 0.05, 0.08, 0.95), Color(1, 1, 1, 0.12), 1.0, 12.0)
	var cols = [["타격", 0.43], ["평균", 0.50], ["최대", 0.57], ["치명", 0.635], ["처치", 0.70], ["초당", 0.775], ["총 피해", 0.865], ["비율", 0.955]]
	var hy = pr.position.y + 28.0
	tx("피해원", Vector2(x + 18, hy), 12, Color(1, 1, 1, 0.5))
	for c in cols:
		tx(c[0], Vector2(x + pw * c[1] - 70, hy), 12, Color(1, 1, 1, 0.5), HORIZONTAL_ALIGNMENT_RIGHT, 70)
	var y = hy + 14.0
	for i in mini(ks.size(), maxr):
		var k: String = ks[i]
		var d: Dictionary = DMG[k]
		var col = src_col(k)
		var fr = float(d.tot) / maxf(1.0, sum)
		draw_rect(Rect2(x + 10, y + 2, (pw - 20) * fr, rh - 6), Color(col, 0.10))
		if i % 2 == 1:
			draw_rect(Rect2(x + 10, y + 2, pw - 20, rh - 6), Color(1, 1, 1, 0.025))
		draw_circle(Vector2(x + 22, y + 18), 5.0, col)
		var nm = src_name(k)
		tx(nm, Vector2(x + 34, y + 23), 15, Color.WHITE)
		var tp = _src_type(k)
		var nw = F().get_string_size(nm, HORIZONTAL_ALIGNMENT_LEFT, -1, 15).x
		var tr = Rect2(x + 40 + nw, y + 9, 34, 18)
		box(tr, Color(tp[1], 0.15), Color(tp[1], 0.7), 1.0, 5.0)
		txc(tp[0], tr.get_center().x, tr.get_center().y + 5, 11, tp[1], F())
		var sub = _src_desc(k)
		if float(d.get("rs", 0.0)) > 0.0:
			sub += "   ·   저항에 막힘 " + _num(float(d.rs))
		tx(sub, Vector2(x + 34, y + 39), 11, Color(1, 1, 1, 0.5))
		var n = maxi(1, int(d.n))
		var dur = maxf(1.0, T - float(d.get("t0", 0.0)))
		var vals = [str(int(d.n)), _num(float(d.tot) / n), _num(float(d.get("mx", 0.0))), (str(int(d.get("c", 0))) if int(d.get("c", 0)) > 0 else "-"), str(int(d.get("k", 0))), _num(float(d.tot) / dur), _num(float(d.tot)), str(int(round(fr * 100.0))) + "%"]
		for j in cols.size():
			var vc = Color.WHITE if j != 6 else Color("#ffe9a0")
			tx(vals[j], Vector2(x + pw * cols[j][1] - 80, y + 26), 14, vc, HORIZONTAL_ALIGNMENT_RIGHT, 80)
		y += rh
	if ks.size() > maxr:
		txc("외 " + str(ks.size() - maxr) + "개", vs.x / 2.0, pr.end.y + 20, 12, Color(1, 1, 1, 0.5))
	txc("초당 = 그 피해원을 얻은 뒤부터의 평균   ·   처치 = 마지막 한 방을 넣은 횟수", vs.x / 2.0, vs.y - 112, 12, Color(1, 1, 1, 0.45), FM())
	button(Rect2(vs.x / 2.0 - 120, vs.y - 90, 240, 54), "dmg_x", "닫기", true)

func _dmg_panel(r: Rect2, maxn: int, total: bool) -> void:
	var ks: Array = DMG.keys().filter(func(k): return float(DMG[k].tot) > 0.0)
	if ks.is_empty():
		return
	if total:
		ks.sort_custom(func(a, b): return float(DMG[a].tot) > float(DMG[b].tot))
	else:
		ks.sort_custom(func(a, b): return float(DMG[a].r) > float(DMG[b].r))
	ks = ks.slice(0, maxn)
	var sum = 0.0
	for k in DMG:
		sum += float(DMG[k].tot)
	var rh = 24.0 if total else 21.0
	var h = 40.0 + ks.size() * rh
	var w = r.size.x
	box(Rect2(r.position, Vector2(w, h)), Color(0.03, 0.05, 0.08, 0.78 if not total else 0.9), Color(1, 1, 1, 0.1), 1.0, 10.0)
	var x = r.position.x
	var y = r.position.y + 22.0
	tx("피해 (총합)" if total else "피해", Vector2(x + 12, y), 14, Color("#ffd0c0"))
	if total:
		tx("눌러서 자세히", Vector2(x + 100, y), 11, Color(1, 1, 1, 0.4))
	var c1 = x + w * (0.58 if total else 0.62)
	var c2 = x + w * (0.78 if total else 0.85)
	tx("1타", Vector2(c1 - 40, y), 11, Color(1, 1, 1, 0.45), HORIZONTAL_ALIGNMENT_RIGHT, 40)
	tx("총 피해" if total else "초당", Vector2(c2 - 60, y), 11, Color(1, 1, 1, 0.45), HORIZONTAL_ALIGNMENT_RIGHT, 60)
	if total:
		tx("비율", Vector2(x + w - 56, y), 11, Color(1, 1, 1, 0.45), HORIZONTAL_ALIGNMENT_RIGHT, 44)
	y += rh - 2.0
	for k in ks:
		var d: Dictionary = DMG[k]
		var col = src_col(k)
		if total:
			draw_rect(Rect2(x + 10, y - 13, (w - 20) * float(d.tot) / maxf(1.0, sum), 17), Color(col, 0.14))
		draw_circle(Vector2(x + 16, y - 5), 4.0, col)
		tx(src_name(k), Vector2(x + 26, y), 13 if not total else 14, Color(1, 1, 1, 0.85))
		var avg: float = float(d.tot) / maxf(1.0, float(d.n))
		tx(_num(avg), Vector2(c1 - 60, y), 13 if not total else 14, Color("#ffe9a0"), HORIZONTAL_ALIGNMENT_RIGHT, 60)
		var v2: float = float(d.tot) if total else float(d.r) / 4.0
		tx(_num(v2), Vector2(c2 - 70, y), 13 if not total else 14, Color.WHITE, HORIZONTAL_ALIGNMENT_RIGHT, 70)
		if total:
			tx(str(int(round(float(d.tot) / maxf(1.0, sum) * 100.0))) + "%", Vector2(x + w - 56, y), 13, Color(1, 1, 1, 0.6), HORIZONTAL_ALIGNMENT_RIGHT, 44)
		y += rh

func _num(v: float) -> String:
	if v >= 100000.0:
		return String.num(v / 1000.0, 0) + "k"
	if v >= 10000.0:
		return String.num(v / 1000.0, 1) + "k"
	if v < 10.0:
		return String.num(v, 1)
	return str(int(round(v)))

# ═════════ 내 로봇 5종 (둥글고 층이 있는 몸체 · 빛나는 코어) ═════════
func _rnd(c: Vector2, rx: float, ry: float, n: int = 20) -> PackedVector2Array:
	var pts = PackedVector2Array()
	for k in n:
		var a = k * TAU / n
		pts.append(c + Vector2(cos(a) * rx, sin(a) * ry))
	return pts

func hero_art(k: String, col: Color, K: Color, acc: Color, t: float) -> void:
	var hi = col.lightened(0.35)
	var lo = col.darkened(0.3)
	var glow = 0.55 + 0.25 * sin(t * 4.0)
	match k:
		"grav":
			# 떠 있는 망토 몸 · 기울어진 궤도 고리 둘 · 외눈 · 앞에 뜬 블랙홀 핵
			var dflt: bool = acc == Color(1, 1, 1, 0.9)
			var GV: Color = col if col != Color.WHITE else Color(0.9, 0.9, 1.0)
			var GV2: Color = GV.lightened(0.55)
			var bd: Color = Color(0.85, 0.85, 0.92) if col == Color.WHITE else (Color("#22204a") if dflt else col.darkened(0.6))
			var hd: Color = bd.lightened(0.12)
			var bob: float = sin(t * 2.5) * 1.2
			draw_colored_polygon(_rnd(Vector2(-2, 8), 14.0, 5.0), Color(0, 0, 0, 0.3))
			for q in 2:
				var rot: float = t * (1.2 if q == 0 else -0.9) + q * 1.2
				var pts = PackedVector2Array()
				for i in 33:
					var a2: float = i * TAU / 32.0
					pts.append(Vector2(cos(a2) * 21.0, sin(a2) * 7.5).rotated(rot) + Vector2(0, bob))
				draw_polyline(pts, Color(GV, 0.55), 1.5, true)
				var bb: Vector2 = Vector2(cos(t * 3.0 + q * PI) * 21.0, sin(t * 3.0 + q * PI) * 7.5).rotated(rot) + Vector2(0, bob)
				draw_circle(bb, 2.1, GV2)
			var bp = PackedVector2Array([Vector2(8, 0), Vector2(2, -10), Vector2(-10, -14), Vector2(-6, -5), Vector2(-14, 0), Vector2(-6, 5), Vector2(-10, 14), Vector2(2, 10)])
			for i in bp.size():
				bp[i] += Vector2(0, bob)
			draw_colored_polygon(bp, bd)
			var bq = bp.duplicate()
			bq.append(bp[0])
			draw_polyline(bq, K, 1.6, true)
			draw_polyline(PackedVector2Array([bp[1], bp[2], bp[3]]), Color(GV, 0.8), 1.2, true)
			draw_polyline(PackedVector2Array([bp[7], bp[6], bp[5]]), Color(GV, 0.8), 1.2, true)
			var hp2 = PackedVector2Array([Vector2(9, 0), Vector2(4, -6), Vector2(-4, -6), Vector2(-7, -3), Vector2(-7, 3), Vector2(-4, 6), Vector2(4, 6)])
			for i in hp2.size():
				hp2[i] += Vector2(0, bob)
			draw_colored_polygon(hp2, hd)
			var hq2 = hp2.duplicate()
			hq2.append(hp2[0])
			draw_polyline(hq2, K, 1.4, true)
			for sd in [-1.0, 1.0]:
				draw_colored_polygon(PackedVector2Array([Vector2(-2, 5 * sd + bob), Vector2(-8, 9 * sd + bob), Vector2(-5, 4 * sd + bob)]), GV.darkened(0.3))
			var gl: float = 0.7 + 0.3 * sin(t * 5.0)
			draw_circle(Vector2(5, bob), 4.5, Color(GV, 0.2 * gl))
			draw_circle(Vector2(5, bob), 2.6, Color(GV2, gl))
			var cp = Vector2(16, bob * 0.5)
			draw_circle(cp, 6.5, Color(GV, 0.25))
			draw_circle(cp, 4.2, Color("#0a0618"))
			draw_arc(cp, 4.6, t * 4.0, t * 4.0 + 4.5, 12, GV2, 1.4)
		"eng":
			# 등짐 공구함 · 경고 줄무늬 몸 · 안전모 + 고글 · 오른손 렌치
			var dflt: bool = acc == Color(1, 1, 1, 0.9)
			var OR: Color = col
			var YL: Color = Color("#ffd040") if dflt else acc
			var bd: Color = Color(0.85, 0.85, 0.9) if col == Color.WHITE else (Color("#4a4a56") if dflt else col.darkened(0.5))
			draw_colored_polygon(_rnd(Vector2(-2, 0), 19.0, 16.0), Color(OR, 0.12))
			var tb = PackedVector2Array([Vector2(-8, -9), Vector2(-19, -9), Vector2(-19, 9), Vector2(-8, 9)])
			draw_colored_polygon(tb, Color("#3a3a44"))
			var tq = tb.duplicate()
			tq.append(tb[0])
			draw_polyline(tq, K, 1.5, true)
			draw_line(Vector2(-19, -3), Vector2(-8, -3), OR, 2.0)
			draw_line(Vector2(-19, 3), Vector2(-8, 3), OR, 2.0)
			var bp = PackedVector2Array([Vector2(8, -6), Vector2(4, -12), Vector2(-8, -12), Vector2(-11, -6), Vector2(-11, 6), Vector2(-8, 12), Vector2(4, 12), Vector2(8, 6)])
			draw_colored_polygon(bp, bd)
			var bq = bp.duplicate()
			bq.append(bp[0])
			draw_polyline(bq, K, 1.6, true)
			for q in 3:
				draw_line(Vector2(-8 + q * 5, -12), Vector2(-5 + q * 5, -8), YL, 2.0)
			var ms: int = Time.get_ticks_msec() - lg_atk_ms
			var sw: float = 1.0 - clampf(ms / 220.0, 0.0, 1.0) if (scene == "game" and not P.is_empty() and k == P.ch) else 0.0
			var wa = lerpf(1.2, -0.4, sw)
			var wb = Vector2(4, 12)
			var wd = Vector2.from_angle(wa)
			draw_line(wb, wb + wd * 14.0, K, 4.4)
			draw_line(wb, wb + wd * 14.0, Color("#c8ccd6"), 3.0)
			draw_arc(wb + wd * 15.0, 3.6, wa + 0.9, wa + TAU - 0.9, 10, Color("#c8ccd6"), 2.4)
			draw_colored_polygon(_rnd(Vector2(1, 0), 8.0, 8.0), OR)
			draw_arc(Vector2(1, 0), 8.0, 0, TAU, 20, K, 1.5, true)
			draw_line(Vector2(-6, 0), Vector2(8, 0), OR.lightened(0.4), 2.0)
			draw_colored_polygon(PackedVector2Array([Vector2(9, -4), Vector2(6, -5), Vector2(6, 5), Vector2(9, 4)]), Color("#1a2a34"))
			draw_line(Vector2(8, -3), Vector2(8, 3), Color("#5ae0ff", 0.9), 1.6)
		"shadow":
			# 각진 검은 갑주 · 두건 · 보라 눈 슬릿 · 역수 쌍검 · 뒤로 휘날리는 넓은 목도리
			var dflt: bool = acc == Color(1, 1, 1, 0.9)
			var VI: Color = col.lightened(0.1) if dflt else acc
			var VI2: Color = VI.lightened(0.5)
			var bd: Color = Color(0.85, 0.85, 0.92) if col == Color.WHITE else (Color("#1e1a2e") if dflt else col.darkened(0.55))
			var hd: Color = bd.lightened(0.08)
			var scf: Color = Color("#6a2aa0") if dflt else col
			draw_colored_polygon(_rnd(Vector2(-2, 0), 19.0, 16.0), Color(VI, 0.13))
			var up = PackedVector2Array()
			var dn = PackedVector2Array()
			for q in 6:
				var x = -6.0 - q * 5.0
				var cy = 3.0 + sin(t * 8.0 + q * 0.9) * (0.5 + q * 0.8)
				var w = 4.2 - q * 0.55
				up.append(Vector2(x, cy - w))
				dn.append(Vector2(x, cy + w))
			dn.reverse()
			var rib = up + dn
			draw_colored_polygon(rib, scf)
			var rq = rib.duplicate()
			rq.append(rib[0])
			draw_polyline(rq, K, 1.3, true)
			draw_polyline(up, Color(VI, 0.6), 1.0, true)
			var bp = PackedVector2Array([Vector2(8, 0), Vector2(4, -10), Vector2(-6, -11.5), Vector2(-11.5, -6), Vector2(-11.5, 6), Vector2(-6, 11.5), Vector2(4, 10)])
			draw_colored_polygon(bp, bd)
			var bq = bp.duplicate()
			bq.append(bp[0])
			draw_polyline(bq, K, 1.6, true)
			draw_polyline(PackedVector2Array([Vector2(4, -10), Vector2(-6, -11.5), Vector2(-11.5, -6)]), Color(VI, 0.7), 1.2, true)
			draw_polyline(PackedVector2Array([Vector2(4, 10), Vector2(-6, 11.5), Vector2(-11.5, 6)]), Color(VI, 0.7), 1.2, true)
			var ms: int = Time.get_ticks_msec() - lg_atk_ms
			var sl: float = clampf(ms / 170.0, 0.0, 1.0) if (scene == "game" and not P.is_empty() and k == P.ch and ms < 170) else -1.0
			var side: float = float(P.get("sh_side", 1)) if sl >= 0.0 else 1.0
			for sd in [-1.0, 1.0]:
				var base = Vector2(2, 10.5 * sd)
				var ang: float = 0.55 * sd
				if sl >= 0.0 and sd == side:
					ang = lerpf(-1.1 * sd, 1.0 * sd, sl)
				var dv = Vector2.from_angle(ang)
				var o = dv.orthogonal()
				var tip = base + dv * 16.0
				draw_colored_polygon(PackedVector2Array([base - o * 2.2, tip - o * 0.5 + dv * 1.0, tip, base + o * 1.6]), Color(VI, 0.25))
				var bl = PackedVector2Array([base - o * 1.5, base + dv * 11.0 - o * 1.7, tip, base + dv * 11.0 + o * 0.6, base + o * 1.1])
				draw_colored_polygon(bl, Color("#d8d0f0"))
				var blq = bl.duplicate()
				blq.append(bl[0])
				draw_polyline(blq, K, 1.0, true)
				draw_line(base + dv * 2.0, tip - dv * 2.0, Color(VI2, 0.9), 0.8)
				draw_line(base - o * 3.0, base + o * 3.0, Color("#3a2a5a"), 2.4)
			var hp2 = PackedVector2Array([Vector2(9, 0), Vector2(5, -6), Vector2(-3, -7), Vector2(-9, -3), Vector2(-10.5, 0), Vector2(-9, 3), Vector2(-3, 7), Vector2(5, 6)])
			draw_colored_polygon(hp2, hd)
			var hq2 = hp2.duplicate()
			hq2.append(hp2[0])
			draw_polyline(hq2, K, 1.4, true)
			draw_colored_polygon(PackedVector2Array([Vector2(8, -2.6), Vector2(4, -3.4), Vector2(4, 3.4), Vector2(8, 2.6)]), Color("#0a0812"))
			var gl = 0.7 + 0.3 * sin(t * 6.0)
			draw_line(Vector2(5, -2.2), Vector2(7.6, -1.2), Color(VI, gl), 1.6)
			draw_line(Vector2(5, 2.2), Vector2(7.6, 1.2), Color(VI, gl), 1.6)
			draw_colored_polygon(_rnd(Vector2(6.3, 0), 4.0, 3.0), Color(VI, 0.12 * gl))
		"pyro":
			# 등에 멘 연료통 두 개 · 둥근 몸 · 짧고 넓게 벌어진 화염 나팔 · 가로로 빛나는 바이저
			var tk: Color = Color("#7a848e") if acc == Color(1, 1, 1, 0.9) else lo
			for sd in [-1.0, 1.0]:
				draw_colored_polygon(_rnd(Vector2(-11, 6.5 * sd), 5.8, 5.0), K)
				draw_colored_polygon(_rnd(Vector2(-11, 6.5 * sd), 4.7, 3.9), tk)
				draw_rect(Rect2(-12.2, 6.5 * sd - 3.9, 2.4, 7.8), Color("#ff7a3a") if acc == Color(1, 1, 1, 0.9) else acc)
			draw_colored_polygon(_rnd(Vector2.ZERO, 11.5, 10.5), K)
			draw_colored_polygon(_rnd(Vector2.ZERO, 10.2, 9.2), col)
			draw_colored_polygon(_rnd(Vector2(-3, -3.5), 5.0, 3.2), Color(hi, 0.5))
			draw_line(Vector2(5.5, -5.5), Vector2(5.5, 5.5), K, 3.6)
			draw_line(Vector2(5.5, -4.6), Vector2(5.5, 4.6), Color(1.0, 0.72, 0.25, 0.65 + 0.35 * glow), 2.0)
			draw_colored_polygon(PackedVector2Array([Vector2(9, -3.2), Vector2(13, -3.2), Vector2(19, -8), Vector2(19, 8), Vector2(13, 3.2), Vector2(9, 3.2)]), K)
			draw_colored_polygon(PackedVector2Array([Vector2(10, -2.2), Vector2(13.4, -2.2), Vector2(18, -6.4), Vector2(18, 6.4), Vector2(13.4, 2.2), Vector2(10, 2.2)]), Color("#a8b0ba"))
			draw_line(Vector2(18, -6.4), Vector2(18, 6.4), Color(1.0, 0.6, 0.2, 0.7 + 0.3 * glow), 1.6)
		"guard":
			# 묵직한 둥근 갑옷 · 어깨 갑주 · 앞쪽 방패 · 빛나는 바이저
			for sd in [-1.0, 1.0]:
				draw_colored_polygon(_rnd(Vector2(-2, 10.5 * sd), 6.8, 5.6), K)
				draw_colored_polygon(_rnd(Vector2(-2, 10.5 * sd), 5.8, 4.6), lo)
				draw_colored_polygon(_rnd(Vector2(-3, 10.0 * sd), 3.4, 2.4), hi)
			draw_colored_polygon(_rnd(Vector2.ZERO, 12.5, 11.0), K)
			draw_colored_polygon(_rnd(Vector2.ZERO, 11.2, 9.8), col)
			draw_colored_polygon(_rnd(Vector2(-3, -3), 6.5, 4.5), Color(hi, 0.55))
			draw_arc(Vector2(1, 0), 13.5, -1.0, 1.0, 14, K, 5.0, true)
			draw_arc(Vector2(1, 0), 13.5, -0.95, 0.95, 14, lo.lightened(0.2), 3.0, true)
			draw_arc(Vector2(3, 0), 6.0, -0.9, 0.9, 10, Color(acc, glow), 3.0, true)
			draw_circle(Vector2(-4, 0), 2.2, Color(acc, 0.8))
		"snipe":
			# 길쭉한 유선형 드론 · 긴 총열 · 스코프 렌즈 · 꼬리 날개
			for sd in [-1.0, 1.0]:
				draw_colored_polygon(PackedVector2Array([Vector2(-6, 5 * sd), Vector2(-15, 12 * sd), Vector2(-12, 4 * sd)]), K)
				draw_colored_polygon(PackedVector2Array([Vector2(-7, 5 * sd), Vector2(-13.5, 10.5 * sd), Vector2(-11, 4 * sd)]), lo)
			draw_colored_polygon(_rrect(Rect2(4, -2.6, 20, 5.2), 2.0), K)
			draw_colored_polygon(_rrect(Rect2(5, -1.6, 18, 3.2), 1.4), lo.lightened(0.1))
			draw_rect(Rect2(20, -2.2, 3, 4.4), Color(acc, glow))
			draw_colored_polygon(_rnd(Vector2(-1, 0), 11.5, 8.0), K)
			draw_colored_polygon(_rnd(Vector2(-1, 0), 10.2, 6.8), col)
			draw_colored_polygon(_rnd(Vector2(-3, -2), 5.5, 2.8), Color(hi, 0.5))
			draw_circle(Vector2(3, -6.5), 3.6, K)
			draw_circle(Vector2(3, -6.5), 2.6, Color(acc, glow))
			draw_circle(Vector2(3.6, -7.1), 0.9, Color(1, 1, 1, 0.9))
		"runner":
			# 날렵한 다트 · 뒤로 젖힌 날개 · 쌍발 추진기 불꽃 · 조종석
			var fl = 0.7 + 0.3 * sin(t * 30.0)
			for sd in [-1.0, 1.0]:
				draw_colored_polygon(PackedVector2Array([Vector2(-10, 4 * sd), Vector2(-10 - 9.0 * fl, 4 * sd), Vector2(-10, 1.5 * sd)]), Color(acc, 0.7))
			draw_colored_polygon(PackedVector2Array([Vector2(16, 0), Vector2(2, -5), Vector2(-6, -14), Vector2(-11, -12), Vector2(-9, -4), Vector2(-11, 0), Vector2(-9, 4), Vector2(-11, 12), Vector2(-6, 14), Vector2(2, 5)]), K)
			draw_colored_polygon(PackedVector2Array([Vector2(14, 0), Vector2(1, -4), Vector2(-6, -12), Vector2(-9, -11), Vector2(-7.5, -3.5), Vector2(-9, 0), Vector2(-7.5, 3.5), Vector2(-9, 11), Vector2(-6, 12), Vector2(1, 4)]), col)
			draw_colored_polygon(PackedVector2Array([Vector2(12, 0), Vector2(1, -3), Vector2(-5, -10), Vector2(-3, -2)]), Color(hi, 0.5))
			draw_colored_polygon(_rnd(Vector2(3, 0), 4.5, 2.4), K)
			draw_colored_polygon(_rnd(Vector2(3, 0), 3.4, 1.6), Color(acc, glow))
		"miner":
			# 무한궤도 · 둥근 몸통 · 돌아가는 드릴 · 헤드램프
			for sd in [-1.0, 1.0]:
				draw_colored_polygon(_rrect(Rect2(-12, 8.5 * sd - 3.5, 20, 7), 3.0), K)
				for q in 5:
					var xx = -10.0 + fmod(q * 4.0 + t * 20.0, 18.0)
					draw_line(Vector2(xx, 8.5 * sd - 2.5), Vector2(xx, 8.5 * sd + 2.5), lo.lightened(0.15), 1.4)
			var dr = PackedVector2Array([Vector2(8, -7), Vector2(21, 0), Vector2(8, 7)])
			draw_colored_polygon(dr, K)
			draw_colored_polygon(PackedVector2Array([Vector2(8.5, -5.8), Vector2(19.5, 0), Vector2(8.5, 5.8)]), Color("#c8d0d8"))
			for q in 3:
				var xx = 9.0 + fmod(q * 3.6 + t * 26.0, 10.8)
				var hh = 5.8 * (1.0 - (xx - 8.5) / 11.0)
				draw_line(Vector2(xx, -hh), Vector2(xx + 1.8, hh), Color("#8a949e"), 1.2)
			draw_colored_polygon(_rnd(Vector2(-2, 0), 11.0, 9.5), K)
			draw_colored_polygon(_rnd(Vector2(-2, 0), 9.8, 8.3), col)
			draw_colored_polygon(_rnd(Vector2(-4, -2.5), 5.5, 3.2), Color(hi, 0.5))
			draw_circle(Vector2(3, -4), 2.4, K)
			draw_circle(Vector2(3, -4), 1.6, Color(acc, glow))
			draw_colored_polygon(PackedVector2Array([Vector2(4, -4), Vector2(14, -9), Vector2(14, 1)]), Color(acc, 0.12))
		"medic":
			# 떠 있는 구체 · 빛 고리 · 날개판 · 십자 코어
			for sd in [-1.0, 1.0]:
				draw_colored_polygon(PackedVector2Array([Vector2(-2, 8 * sd), Vector2(-9, 16 * sd), Vector2(-13, 13 * sd), Vector2(-7, 6 * sd)]), K)
				draw_colored_polygon(PackedVector2Array([Vector2(-3, 8 * sd), Vector2(-9, 14.5 * sd), Vector2(-11.5, 12.5 * sd), Vector2(-7, 6.5 * sd)]), lo)
			draw_arc(Vector2.ZERO, 14.0, t * 1.5, t * 1.5 + 4.6, 24, Color(acc, 0.45), 2.0, true)
			draw_colored_polygon(_rnd(Vector2.ZERO, 11.0, 11.0), K)
			draw_colored_polygon(_rnd(Vector2.ZERO, 9.8, 9.8), col)
			draw_colored_polygon(_rnd(Vector2(-3, -3), 5.0, 3.6), Color(hi, 0.55))
			draw_circle(Vector2.ZERO, 5.6, K)
			draw_rect(Rect2(-1.6, -4.4, 3.2, 8.8), Color(acc, 0.6 + 0.4 * glow))
			draw_rect(Rect2(-4.4, -1.6, 8.8, 3.2), Color(acc, 0.6 + 0.4 * glow))

# ═════════ 롤처럼 실제 능력치 ═════════
func main_atk() -> Array:
	# [이름, 1타 피해, 초당 공격 횟수]
	var A: Dictionary = D.CHARS[P.ch].atk
	if P.ch == "pyro":
		return [A.n, A.dmg * (1.0 + lvl * 0.12) * dmg_ap() * (1.0 + float(P.get("pr", 0.0))), 1.0 / 0.15]
	if P.ch == "shadow":
		return [A.n, A.dmg * (1.0 + lvl * 0.12) * dmg_ad(), aspd_mul() / A.cd * (3.0 if CA.has("sh_three") else 2.0)]
	if A.k != "none":
		return [A.n, A.dmg * (1.0 + lvl * 0.12) * (dmg_ap() if P.ch == "grav" else dmg_ad()), aspd_mul() / A.cd * (2.0 if CA.has("gv_twin") else 1.0)]
	var w: String = D.CHARS[P.ch].w
	var L: int = int(W.get(w, 1))
	match w:
		"missile": return ["유도탄", (14.0 + 5.0 * L) * dmg_ad(), (aspd_mul() * 2.3) / ((1.2 - 0.1 * L) * cd_mul()) * (2 + L / 2)]
		"pick": return ["곡괭이 파편", (7.0 + 3.0 * L) * mkmul(), 1.0 / ((0.9 - 0.06 * L) * cd_mul())]
		"pulse": return ["빛의 고동", (35.0 + 11.0 * L) * dmg_ap(), 1.0 / ((1.3 - 0.1 * L) * cd_mul())]
	return ["공격", 0.0, 0.0]

func _core_stats() -> Array:
	var C: Dictionary = D.CHARS[P.ch]
	var M = main_atk()
	var L: Array = []
	L.append([M[0], _num(M[1]), Color("#ff9a4a"), "ad"])
	L.append(["공격 속도", String.num(M[2], 2) + "회/초", Color("#ffd76a"), "aspd"])
	L.append(["마법력", str(int(round(dmg_ap() * 100.0))), Color("#b07aff"), "ap"])
	L.append(["체력", str(int(maxf(0.0, P.hp))) + " / " + str(int(P.mh)), Color("#4cd06a"), "hp"])
	L.append(["방어 · 회피", str(int(ST.armor)) + " · " + str(int(round(ST.dodge * 100.0))) + "%", Color("#c8ccd8"), "armor"])
	L.append(["치명타", str(int(round(ST.crit * 100.0))) + "%  ×" + String.num(ST.critd, 1), Color("#ff5a6a"), "crit"])
	L.append(["마법 관통", str(int(round(ST.apen * 100.0))) + "% / 저항 " + str(int(round(mres_at(te(), "grunt") * 100.0))), Color("#d07aff"), "apen"])
	L.append(["이동 속도", str(int(round(max_speed()))), Color("#5ad8ff"), "spd"])
	return L

func _stat_icon(c: Vector2, k: String, col: Color) -> void:
	match k:
		"ad":
			draw_line(c + Vector2(-5, 5), c + Vector2(5, -5), col, 2.5)
			draw_line(c + Vector2(-5, 1), c + Vector2(-1, 5), col, 2.0)
		"aspd":
			draw_colored_polygon(PackedVector2Array([c + Vector2(-6, -5), c + Vector2(0, 0), c + Vector2(-6, 5)]), col)
			draw_colored_polygon(PackedVector2Array([c + Vector2(0, -5), c + Vector2(6, 0), c + Vector2(0, 5)]), col)
		"ap":
			draw_colored_polygon(PackedVector2Array([c + Vector2(0, -6), c + Vector2(5, 0), c + Vector2(0, 6), c + Vector2(-5, 0)]), col)
		"hp":
			draw_circle(c + Vector2(-2.5, -1.5), 3.2, col)
			draw_circle(c + Vector2(2.5, -1.5), 3.2, col)
			draw_colored_polygon(PackedVector2Array([c + Vector2(-5.6, 0), c + Vector2(5.6, 0), c + Vector2(0, 6)]), col)
		"armor":
			draw_colored_polygon(PackedVector2Array([c + Vector2(-5, -5), c + Vector2(5, -5), c + Vector2(5, 1), c + Vector2(0, 6), c + Vector2(-5, 1)]), col)
		"crit":
			draw_arc(c, 5.0, 0, TAU, 16, col, 1.6, true)
			draw_circle(c, 1.8, col)
		"spd":
			draw_colored_polygon(PackedVector2Array([c + Vector2(1, -6), c + Vector2(-4, 1), c + Vector2(0, 1), c + Vector2(-1, 6), c + Vector2(4, -1), c + Vector2(0, -1)]), col)
		"critd":
			draw_arc(c, 5.0, 0, TAU, 16, col, 1.6, true)
			draw_line(c + Vector2(-2.5, 0), c + Vector2(2.5, 0), col, 1.6)
			draw_line(c + Vector2(0, -2.5), c + Vector2(0, 2.5), col, 1.6)
		"regen":
			draw_rect(Rect2(c + Vector2(-1.6, -5.5), Vector2(3.2, 11)), col)
			draw_rect(Rect2(c + Vector2(-5.5, -1.6), Vector2(11, 3.2)), col)
		"cd":
			draw_arc(c, 5.5, 0, TAU, 16, col, 1.6, true)
			draw_line(c, c + Vector2(0, -4), col, 1.5)
			draw_line(c, c + Vector2(3, 1), col, 1.5)
		"area":
			draw_circle(c, 2.0, col)
			draw_arc(c, 4.5, 0, TAU, 14, col, 1.3, true)
			draw_arc(c, 6.5, 0, TAU, 16, Color(col, 0.6), 1.0, true)
		"ls":
			draw_colored_polygon(PackedVector2Array([c + Vector2(0, -6), c + Vector2(3.6, 1), c + Vector2(0, 5), c + Vector2(-3.6, 1)]), col)
		"xp":
			var st = PackedVector2Array()
			for q in 10:
				st.append(c + Vector2.from_angle(-PI / 2.0 + q * TAU / 10.0) * (6.0 if q % 2 == 0 else 2.6))
			draw_colored_polygon(st, col)
		"sqatk", "sqcap":
			draw_rect(Rect2(c + Vector2(-5, -3.5), Vector2(10, 8)), col)
			draw_rect(Rect2(c + Vector2(-3, -1), Vector2(6, 2)), Color("#101a20"))
			draw_line(c + Vector2(0, -3.5), c + Vector2(0, -6.5), col, 1.5)
		"apen":
			draw_colored_polygon(PackedVector2Array([c + Vector2(0, -5), c + Vector2(4, 0), c + Vector2(0, 5), c + Vector2(-4, 0)]), col)
			draw_line(c + Vector2(-6, 4), c + Vector2(6, -4), Color.WHITE, 1.4)
		"dodge":
			draw_colored_polygon(PackedVector2Array([c + Vector2(-6, 3), c + Vector2(0, -5), c + Vector2(6, 3), c + Vector2(3, 3), c + Vector2(0, -1), c + Vector2(-3, 3)]), col)
		_:
			draw_circle(c, 4.0, col)

# ═════════ 테마 (바닥 · 장식 · 분위기 · 적 스킨) ═════════
func TH() -> Dictionary:
	if theme_id != "" and D.THEMES.has(theme_id):
		return D.THEMES[theme_id]
	return D.THEME_BASE

func _th_of(id: String) -> Dictionary:
	if id != "" and D.THEMES.has(id):
		return D.THEMES[id]
	return D.THEME_BASE

func _hh(i: int, j: int, k: int = 0) -> int:
	return absi((i * 73856093) ^ (j * 19349663) ^ (k * 83492791))

# 게임 바닥: 타일 색을 64×64 그림 한 장에 담아 늘려 그려요 (64칸마다 반복)
func _ground_tiles(n: Node2D) -> void:
	if scene != "game":
		return
	var th = TH()
	var key: String = str(th.get("n", "")) + str(th.tn)
	if gtex == null or gtex_key != key:
		gtex_key = key
		var tn: Array = th.tn
		var im := Image.create(GT_N, GT_N, false, Image.FORMAT_RGBA8)
		for i in GT_N:
			for j in GT_N:
				var c := Color(tn[_hh(i, j) % 4])
				if th.dc == "field" and i % 2 == 0:
					c = c.lerp(Color.WHITE, 0.04)
				im.set_pixel(i, j, c)
		gtex = ImageTexture.create_from_image(im)
	var vs = get_viewport_rect().size
	var z = cam.zoom.x
	var half = vs / z / 2.0
	var r = Rect2(cam.position - half - Vector2(100, 100), half * 2.0 + Vector2(200, 200))
	var s := 96.0
	var i0 = floori(r.position.x / s)
	var j0 = floori(r.position.y / s)
	var i1 = ceili(r.end.x / s)
	var j1 = ceili(r.end.y / s)
	var bi = floori(float(i0) / GT_N)
	while bi * GT_N < i1:
		var bj = floori(float(j0) / GT_N)
		while bj * GT_N < j1:
			var a0 = maxi(i0, bi * GT_N)
			var a1 = mini(i1, (bi + 1) * GT_N)
			var c0 = maxi(j0, bj * GT_N)
			var c1 = mini(j1, (bj + 1) * GT_N)
			n.draw_texture_rect_region(gtex, Rect2(a0 * s, c0 * s, (a1 - a0) * s, (c1 - c0) * s), Rect2(a0 - bi * GT_N, c0 - bj * GT_N, a1 - a0, c1 - c0))
			bj += 1
		bi += 1

# 바닥 한 구역 (월드 좌표 rect) · 미리보기에도 써요
func _ground_area(th: Dictionary, r: Rect2, tm: float, s: float = 96.0, off: Vector2 = Vector2.ZERO, fast: bool = false) -> void:
	var tn: Array = th.tn
	if not fast:
		draw_rect(r, Color(tn[0]))
	elif th.dc != "field" and th.dc != "stitch" and th.dc != "neon" and th.dc != "circuit" and th.dc != "kroma":
		return
	var i0 = floori((r.position.x - off.x) / s)
	var j0 = floori((r.position.y - off.y) / s)
	var i1 = ceili((r.end.x - off.x) / s)
	var j1 = ceili((r.end.y - off.y) / s)
	var dc: String = th.dc
	var o1 = Color(th.ob[1])
	var o2 = Color(th.ob[2])
	for i in range(i0, i1):
		for j in range(j0, j1):
			var h = _hh(i, j)
			var tr = Rect2(off + Vector2(i * s, j * s), Vector2(s, s)).intersection(r)
			if tr.size.x <= 0.0 or tr.size.y <= 0.0:
				continue
			if not fast:
				draw_rect(tr, Color(tn[h % 4]))
			match dc:
				"field":
					if i % 2 == 0 and not fast:
						draw_rect(tr, Color(1, 1, 1, 0.04))
					if i % 8 == 0 and tr.position.x <= off.x + i * s + 1.0:
						draw_rect(Rect2(tr.position.x, tr.position.y, 3, tr.size.y), Color(1, 1, 1, 0.55))
				"stitch":
					if tr.size.x >= s - 1.0 and tr.size.y >= s - 1.0 and (i + j) % 2 == 0:
						for k in 8:
							draw_line(tr.position + Vector2(k * 12 + 2, 0), tr.position + Vector2(k * 12 + 8, 0), Color(1, 1, 1, 0.28), 1.5)
				"neon":
					if tr.size.x >= s - 1.0 and tr.size.y >= s - 1.0:
						draw_line(tr.position, tr.position + Vector2(s, 0), Color(o2, 0.18 + 0.08 * sin(tm * 2.0 + i)), 1.5)
						draw_line(tr.position, tr.position + Vector2(0, s), Color(o2, 0.18 + 0.08 * sin(tm * 2.0 + j)), 1.5)
				"circuit":
					if h % 3 == 0 and tr.size.x >= s - 1.0 and tr.size.y >= s - 1.0:
						var a = tr.position + Vector2(10 + h % 30, 20)
						var b = a + Vector2(40, 0)
						draw_line(a, b, Color(o1, 0.8), 2.0)
						draw_line(b, b + Vector2(0, 40), Color(o1, 0.8), 2.0)
						draw_circle(b + Vector2(0, 40), 4.0, o1)
						draw_circle(a, 3.0, Color(o2, 0.5 + 0.5 * sin(tm * 3.0 + h)))
				"kroma":
					if h % 9 == 0 and tr.size.x >= s - 1.0 and tr.size.y >= s - 1.0:
						var a = tr.position + Vector2(h % 60 + 10, (h / 7) % 60 + 10)
						draw_line(a, a + Vector2(26, 10), Color(o2, 0.12 + 0.08 * sin(tm * 1.5 + h)), 2.0)
						draw_line(a + Vector2(26, 10), a + Vector2(40, 4), Color(o2, 0.12 + 0.08 * sin(tm * 1.5 + h)), 2.0)

func _ovl_ground(vs: Vector2) -> void:
	var z = cam.zoom.x
	var half = vs / z / 2.0
	var c = cam.position
	var tm = Time.get_ticks_msec() * 0.001
	var k = clampf(0.10 + ovl * 0.03, 0.0, 0.32)
	draw_rect(Rect2(c - half - Vector2(60, 60), half * 2.0 + Vector2(120, 120)), Color(0.35, 0.0, 0.04, k))
	var cs = 220.0
	var x0 = floorf((c.x - half.x) / cs) - 1
	var y0 = floorf((c.y - half.y) / cs) - 1
	for gx in range(int(x0), int(x0) + int(half.x * 2.0 / cs) + 3):
		for gy in range(int(y0), int(y0) + int(half.y * 2.0 / cs) + 3):
			var h = absi((gx * 73856093) ^ (gy * 19349663))
			if h % 3 != 0:
				continue
			var o = Vector2(gx * cs + float(h % 97) / 97.0 * cs, gy * cs + float(h % 89) / 89.0 * cs)
			var pts = PackedVector2Array([o])
			var a = float(h % 628) / 100.0
			var q = o
			for j in 4:
				a += (float((h >> (j * 3)) % 7) - 3.0) * 0.35
				q += Vector2.from_angle(a) * (26.0 + float((h >> j) % 20))
				pts.append(q)
			var gl = 0.45 + 0.35 * sin(tm * 2.5 + float(h % 50))
			draw_polyline(pts, Color(1.0, 0.15, 0.12, 0.18 * gl), 9.0)
			draw_polyline(pts, Color(1.0, 0.35, 0.25, 0.75 * gl), 2.0)

func _ground(vs: Vector2) -> void:
	var z = cam.zoom.x
	var half = vs / z / 2.0
	var c = cam.position
	var th = TH()
	var tm = Time.get_ticks_msec() * 0.001
	var r = Rect2(c - half - Vector2(100, 100), half * 2.0 + Vector2(200, 200))
	_ground_area(th, r, tm, 96.0, Vector2.ZERO, true)
	gnode.queue_redraw()
	var g = 190.0
	for i in range(floori(r.position.x / g) - 1, ceili(r.end.x / g) + 1):
		for j in range(floori(r.position.y / g) - 1, ceili(r.end.y / g) + 1):
			var h = _hh(i, j, 7)
			if h % 100 < 46:
				_deco(th, Vector2(i * g + 30.0 + h % 130, j * g + 30.0 + (h / 131) % 130), h, tm, 1.0)

func _deco(th: Dictionary, p: Vector2, h: int, tm: float, sc: float) -> void:
	var o0 = Color(th.ob[0])
	var o1 = Color(th.ob[1])
	var o2 = Color(th.ob[2])
	var v = h % 4
	match th.dc:
		"kroma":
			draw_colored_polygon(_ell(p + Vector2(0, 6) * sc, 22 * sc, 9 * sc), Color(0, 0, 0, 0.25))
			draw_colored_polygon(PackedVector2Array([p + Vector2(-18, 6) * sc, p + Vector2(-12, -6) * sc, p + Vector2(4, -10) * sc, p + Vector2(18, 0) * sc, p + Vector2(12, 8) * sc]), o1.darkened(0.3))
			var gl = 0.55 + 0.35 * sin(tm * 2.0 + h)
			var cc: Color = o2 if v != 0 else Color("#ff5ad8")
			for k in 3:
				var bp = p + Vector2(-8 + k * 8, -6) * sc
				var hh = (14.0 + (h >> k) % 10) * sc
				draw_colored_polygon(PackedVector2Array([bp + Vector2(-3.5, 0) * sc, bp + Vector2(0, -hh), bp + Vector2(3.5, 0) * sc]), Color(cc, gl))
				draw_line(bp, bp + Vector2(0, -hh * 0.8), Color(1, 1, 1, 0.5 * gl), 1.0)
			draw_circle(p + Vector2(0, -10) * sc, 18 * sc, Color(cc, 0.06 * gl))
		"snow", "ice":
			draw_colored_polygon(_ell(p, 26 * sc, 10 * sc), Color(1, 1, 1, 0.55))
			draw_colored_polygon(_ell(p + Vector2(-4, -2) * sc, 14 * sc, 5 * sc), Color(1, 1, 1, 0.7))
			if th.dc == "ice":
				for k in 3:
					var bp = p + Vector2(-10 + k * 10, 0) * sc
					draw_colored_polygon(PackedVector2Array([bp + Vector2(-4, 0) * sc, bp + Vector2(1, -(16 + k * 6)) * sc, bp + Vector2(5, 0) * sc]), Color(o2, 0.85))
			elif v == 0:
				for k in 3:
					var w = (16 - k * 4) * sc
					draw_colored_polygon(PackedVector2Array([p + Vector2(-w, -k * 12 * sc), p + Vector2(0, -(k * 12 + 18) * sc), p + Vector2(w, -k * 12 * sc)]), Color("#2a5a4a"))
					draw_colored_polygon(PackedVector2Array([p + Vector2(-w * 0.5, -(k * 12 + 9) * sc), p + Vector2(0, -(k * 12 + 18) * sc), p + Vector2(w * 0.5, -(k * 12 + 9) * sc)]), Color(1, 1, 1, 0.9))
		"sand", "crater", "storm":
			if th.dc == "crater" or v == 1:
				draw_colored_polygon(_ell(p, 26 * sc, 12 * sc), Color(0, 0, 0, 0.18))
				draw_arc(p, 24 * sc, PI, TAU, 16, Color(1, 1, 1, 0.12), 2.0)
			elif th.dc == "sand" and v == 0:
				draw_rect(Rect2(p + Vector2(-3, -26) * sc, Vector2(7, 26) * sc), Color("#4a8a4a"))
				draw_rect(Rect2(p + Vector2(-12, -18) * sc, Vector2(9, 4) * sc), Color("#4a8a4a"))
				draw_rect(Rect2(p + Vector2(-12, -24) * sc, Vector2(4, 8) * sc), Color("#4a8a4a"))
			elif th.dc == "storm":
				draw_colored_polygon(_ell(p, 24 * sc, 9 * sc), Color(0.6, 0.65, 0.9, 0.18))
				draw_arc(p, (8 + fmod(tm * 10.0 + h, 14.0)) * sc, 0, TAU, 16, Color(1, 1, 1, 0.15), 1.0)
			else:
				for k in 3:
					draw_colored_polygon(_ell(p + Vector2(-12 + k * 11, (k % 2) * 4) * sc, 5 * sc, 3.5 * sc), o1)
		"rock", "rubble":
			for k in 2 + v % 2:
				var bp = p + Vector2(-14 + k * 14, (k % 2) * 5) * sc
				var rr = (9.0 + (h >> k) % 6) * sc
				if th.dc == "rubble":
					draw_rect(Rect2(bp - Vector2(rr, rr * 0.7), Vector2(rr * 2.0, rr * 1.4)), o1)
					draw_rect(Rect2(bp - Vector2(rr, rr * 0.7), Vector2(rr * 2.0, 3)), o1.lightened(0.2))
				else:
					draw_colored_polygon(PackedVector2Array([bp + Vector2(-rr, 3 * sc), bp + Vector2(-rr * 0.6, -rr * 0.8), bp + Vector2(rr * 0.4, -rr), bp + Vector2(rr, 2 * sc)]), o1)
					draw_colored_polygon(PackedVector2Array([bp + Vector2(-rr * 0.6, -rr * 0.8), bp + Vector2(rr * 0.4, -rr), bp + Vector2(0, -rr * 0.3)]), o1.lightened(0.25))
			if th.dc == "rubble":
				draw_line(p + Vector2(-4, -12) * sc, p + Vector2(8, -22) * sc, Color("#8a6a5a"), 2.0)
		"grass", "field", "flower", "swamp", "orchard", "leaf":
			if th.dc == "orchard" and v == 0:
				draw_rect(Rect2(p + Vector2(-3, -20) * sc, Vector2(6, 22) * sc), Color("#6a4a2a"))
				for k in 4:
					draw_circle(p + Vector2(-10 + k * 7, -26 - (k % 2) * 8) * sc, 11 * sc, Color("#3a8a3a").lightened(k * 0.05))
				for k in 4:
					draw_circle(p + Vector2(-10 + k * 7, -22 - (k % 3) * 6) * sc, 3 * sc, o2)
			elif th.dc == "swamp":
				draw_colored_polygon(_ell(p, 26 * sc, 10 * sc), Color(o0, 0.75))
				for k in 4:
					draw_line(p + Vector2(-16 + k * 9, 0) * sc, p + Vector2(-18 + k * 9, -18 - (k % 2) * 6) * sc, Color("#5a7a30"), 2.0)
				draw_arc(p + Vector2(6, 2) * sc, (2 + fmod(tm * 3.0 + h, 4.0)) * sc, 0, TAU, 10, Color(1, 1, 1, 0.25), 1.0)
			elif th.dc == "leaf":
				for k in 4:
					var cc: Color = [Color("#e05a2a"), Color("#f0a030"), Color("#c84a20"), Color("#d8782a")][(h + k) % 4]
					draw_colored_polygon(_ell(p + Vector2(-16 + k * 10, (k % 2) * 6) * sc, 5 * sc, 2.5 * sc, 8), cc)
			else:
				var gc = o1 if th.dc != "flower" else Color("#5a8a4a")
				for k in 5:
					var bx0 = p + Vector2(-16 + k * 8, 0) * sc
					draw_line(bx0, bx0 + Vector2(-2 + (k % 3), -(8 + (h >> k) % 8)) * sc, gc, 2.0)
				if th.dc == "flower" or v == 0:
					for k in 3:
						draw_circle(p + Vector2(-10 + k * 10, -14 - (k % 2) * 4) * sc, 3 * sc, o2 if th.dc == "flower" else Color("#ffe27a"))
		"shell", "coral":
			if th.dc == "coral":
				var gl = 0.6 + 0.4 * sin(tm * 2.0 + h) if th.get("amb", "") == "plankton" else 1.0
				for k in 4:
					var a0 = -PI / 2.0 + (k - 1.5) * 0.45
					var e1 = p + Vector2.from_angle(a0) * 18 * sc
					draw_line(p, e1, Color(o2 if k % 2 else Color(th.en[0]), gl), 3.0)
					draw_line(e1, e1 + Vector2.from_angle(a0 - 0.5) * 8 * sc, Color(o2, gl), 2.0)
				var sw = sin(tm * 1.5 + h) * 4.0
				draw_polyline(PackedVector2Array([p + Vector2(14, 4) * sc, p + Vector2(16 + sw * 0.5, -10) * sc, p + Vector2(14 + sw, -24) * sc]), Color("#2a8a5a"), 2.5)
			else:
				draw_arc(p, 6 * sc, PI, TAU, 8, Color("#fff4e0"), 3.5)
				var st = PackedVector2Array()
				for k in 10:
					st.append(p + Vector2(16, 6) * sc + Vector2.from_angle(k * TAU / 10.0) * (7.0 if k % 2 == 0 else 3.0) * sc)
				draw_colored_polygon(st, Color("#ff8a6a"))
		"crystal":
			var rb: bool = th.get("amb", "") == "prism"
			for k in 3:
				var bp = p + Vector2(-10 + k * 10, 0) * sc
				var hh = (18.0 + (h >> k) % 14) * sc
				var cc: Color = Color.from_hsv(fmod(tm * 0.1 + k * 0.3 + h * 0.01, 1.0), 0.45, 1.0, 0.85) if rb else Color(o2, 0.85)
				draw_colored_polygon(PackedVector2Array([bp + Vector2(-5, 0) * sc, bp + Vector2(0, -hh), bp + Vector2(5, 0) * sc]), cc)
				draw_line(bp + Vector2(0, -2), bp + Vector2(0, -hh * 0.85), Color(1, 1, 1, 0.5), 1.0)
		"blossom", "rose":
			if th.dc == "blossom" and v == 0:
				draw_rect(Rect2(p + Vector2(-3, -18) * sc, Vector2(6, 20) * sc), Color("#5a3a2a"))
				for k in 5:
					draw_circle(p + Vector2(-12 + k * 6, -24 - (k % 2) * 8) * sc, 10 * sc, Color("#ffb0cc").darkened((k % 2) * 0.08))
			else:
				draw_colored_polygon(_ell(p, 20 * sc, 12 * sc), Color("#2a5a2a"))
				for k in 4:
					draw_circle(p + Vector2(-10 + k * 7, -3 + (k % 2) * 5) * sc, 3.5 * sc, o2)
		"lava":
			draw_colored_polygon(_ell(p, 26 * sc, 10 * sc), Color(o0, 0.9))
			var gl = 0.5 + 0.5 * sin(tm * 2.5 + h)
			draw_polyline(PackedVector2Array([p + Vector2(-20, 0) * sc, p + Vector2(-8, -3) * sc, p + Vector2(2, 2) * sc, p + Vector2(16, -2) * sc]), Color(o2, gl), 3.0)
			draw_colored_polygon(_ell(p + Vector2(4, 1) * sc, 8 * sc, 3 * sc), Color(o2.lightened(0.3), gl * 0.8))
			var q = fmod(tm * 0.8 + h * 0.13, 1.0)
			draw_rect(Rect2(p + Vector2(-4, -q * 30) * sc, Vector2(2, 2) * sc), Color(1.0, 0.7, 0.2, 1.0 - q))
		"space", "planet":
			if th.dc == "planet" and v == 0:
				draw_circle(p, 14 * sc, Color(th.en[1]).darkened(0.3))
				draw_circle(p + Vector2(-4, -4) * sc, 6 * sc, Color(1, 1, 1, 0.15))
				draw_arc(p, 22 * sc, 0.3, PI - 0.3, 16, Color(o2, 0.8), 2.0)
			else:
				draw_colored_polygon(_ell(p, 16 * sc, 7 * sc), Color(0, 0, 0, 0.3))
				draw_arc(p, 15 * sc, PI, TAU, 14, Color(1, 1, 1, 0.1), 1.5)
				for k in 3:
					draw_rect(Rect2(p + Vector2(20 + k * 9, -14 + k * 7) * sc, Vector2(2, 2)), Color(1, 1, 1, 0.3 + 0.7 * absf(sin(tm * 2.0 + h + k))))
		"neon":
			if v < 2:
				draw_rect(Rect2(p + Vector2(-18, -4) * sc, Vector2(36, 8) * sc), Color(o0, 0.9))
				draw_rect(Rect2(p + Vector2(-16, -2) * sc, Vector2(32, 4) * sc), Color(o2 if v == 0 else Color(th.en[1]), 0.6 + 0.4 * sin(tm * 6.0 + h)))
		"cloud":
			for k in 4:
				draw_circle(p + Vector2(-16 + k * 10, -(k % 2) * 6) * sc, (11 - (k % 2) * 2) * sc, Color(1, 1, 1, 0.55))
			if th.get("pj", "") == "holy" and v == 0:
				draw_circle(p + Vector2(0, -16) * sc, 3 * sc, Color(o2, 0.6 + 0.4 * sin(tm * 3.0 + h)))
		"bamboo":
			for k in 3:
				var bp = p + Vector2(-12 + k * 12, 0) * sc
				var hh = (40.0 + (h >> k) % 20) * sc
				var sw = sin(tm * 1.2 + h + k) * 3.0
				draw_line(bp, bp + Vector2(sw, -hh), Color("#3a7a3a"), 4.0 * sc)
				for q in 3:
					draw_line(bp + Vector2(sw * q / 3.0 - 3, -hh * q / 3.0), bp + Vector2(sw * q / 3.0 + 3, -hh * q / 3.0), Color("#2a5a2a"), 2.0)
				draw_colored_polygon(_ell(bp + Vector2(sw + 6, -hh) * 1.0, 7 * sc, 2 * sc), Color("#4a9a4a"))
		"void":
			var gl = 0.5 + 0.5 * sin(tm * 2.0 + h)
			draw_colored_polygon(PackedVector2Array([p + Vector2(-22, 0) * sc, p + Vector2(-6, -4) * sc, p + Vector2(2, -12) * sc, p + Vector2(8, -2) * sc, p + Vector2(22, 2) * sc, p + Vector2(4, 4) * sc]), Color("#0a0414"))
			draw_polyline(PackedVector2Array([p + Vector2(-22, 0) * sc, p + Vector2(-6, -4) * sc, p + Vector2(2, -12) * sc, p + Vector2(8, -2) * sc, p + Vector2(22, 2) * sc]), Color(o2, gl), 2.0)
			var q = fmod(tm * 0.6 + h * 0.1, 1.0)
			draw_rect(Rect2(p + Vector2(2, -10 - q * 26) * sc, Vector2(2, 2) * sc), Color(o2, 1.0 - q))
		"pipe":
			draw_rect(Rect2(p + Vector2(-26, -5) * sc, Vector2(52, 10) * sc), o1)
			draw_rect(Rect2(p + Vector2(-26, -5) * sc, Vector2(52, 3) * sc), o1.lightened(0.3))
			draw_rect(Rect2(p + Vector2(-8, -8) * sc, Vector2(6, 16) * sc), o1.darkened(0.3))
			if v == 0:
				for k in 8:
					var d = Vector2.from_angle(k * TAU / 8.0 + tm)
					draw_circle(p + Vector2(20, -16) * sc + d * 9 * sc, 2.5 * sc, o1)
				draw_circle(p + Vector2(20, -16) * sc, 8 * sc, o1)
				draw_circle(p + Vector2(20, -16) * sc, 3 * sc, o0)
			var q = fmod(tm * 0.5 + h * 0.1, 1.0)
			draw_circle(p + Vector2(-8, -12 - q * 24) * sc, (3 + q * 6) * sc, Color(1, 1, 1, 0.18 * (1.0 - q)))
		"mushroom":
			for k in 2:
				var bp = p + Vector2(-8 + k * 14, 0) * sc
				var hh = (10.0 + k * 6) * sc
				draw_rect(Rect2(bp + Vector2(-2.5, -hh), Vector2(5, hh)), Color("#e8e0c8"))
				var gl = 0.6 + 0.4 * sin(tm * 2.0 + h + k)
				draw_colored_polygon(_ell(bp + Vector2(0, -hh), 9 * sc, 5 * sc), Color(o2, gl))
				draw_circle(bp + Vector2(0, -hh), 12 * sc, Color(o2, 0.08 * gl))
		"xmas":
			if v == 0:
				for k in 3:
					var w = (16 - k * 4) * sc
					draw_colored_polygon(PackedVector2Array([p + Vector2(-w, -k * 11 * sc), p + Vector2(0, -(k * 11 + 18) * sc), p + Vector2(w, -k * 11 * sc)]), Color("#1f7a45"))
				for k in 4:
					draw_circle(p + Vector2(-6 + k * 4, -6 - k * 7) * sc, 2 * sc, [Color("#ff5a6a"), Color("#ffd76a"), Color("#5ab0ff"), Color("#ff5a6a")][k])
				draw_circle(p + Vector2(0, -36) * sc, 3 * sc, Color("#ffd76a"))
			else:
				draw_rect(Rect2(p + Vector2(-9, -12) * sc, Vector2(18, 14) * sc), [Color("#c8323a"), Color("#3a8aff"), Color("#1f7a45")][h % 3])
				draw_rect(Rect2(p + Vector2(-1.5, -12) * sc, Vector2(3, 14) * sc), Color("#ffd76a"))
				draw_rect(Rect2(p + Vector2(-9, -7) * sc, Vector2(18, 3) * sc), Color("#ffd76a"))
		"tomb":
			draw_colored_polygon(PackedVector2Array([p + Vector2(-9, 0) * sc, p + Vector2(-9, -16) * sc, p + Vector2(-5, -22) * sc, p + Vector2(5, -22) * sc, p + Vector2(9, -16) * sc, p + Vector2(9, 0) * sc]), Color("#7a7a88"))
			draw_rect(Rect2(p + Vector2(-1, -18) * sc, Vector2(2, 10) * sc), Color("#4a4a58"))
			draw_rect(Rect2(p + Vector2(-4, -15) * sc, Vector2(8, 2) * sc), Color("#4a4a58"))
			for k in 3:
				draw_line(p + Vector2(-12 + k * 4, 2) * sc, p + Vector2(-13 + k * 4, -4) * sc, Color("#4a6a40"), 1.5)
		"stitch":
			draw_circle(p, 7 * sc, o2)
			for k in 4:
				draw_circle(p + Vector2.from_angle(k * PI / 2.0 + 0.78) * 2.6 * sc, 1.1 * sc, o0)
			draw_line(p + Vector2(14, -6) * sc, p + Vector2(24, 4) * sc, Color(1, 1, 1, 0.5), 1.5)
			draw_line(p + Vector2(24, -6) * sc, p + Vector2(14, 4) * sc, Color(1, 1, 1, 0.5), 1.5)
		"circuit":
			draw_rect(Rect2(p + Vector2(-12, -10) * sc, Vector2(24, 20) * sc), Color("#1a1a1a"))
			for k in 4:
				draw_rect(Rect2(p + Vector2(-10 + k * 6, -13) * sc, Vector2(2, 3) * sc), o1)
				draw_rect(Rect2(p + Vector2(-10 + k * 6, 10) * sc, Vector2(2, 3) * sc), o1)
			draw_circle(p, 2 * sc, Color(o2, 0.5 + 0.5 * sin(tm * 4.0 + h)))
		_:
			pass

# 화면 위 분위기 효과 (눈 · 불씨 · 꽃잎 ...)
const AMB_V = {"snow": [8, 35], "ember": [0, -30], "petal": [25, 30], "star": [0, 0], "rain": [-60, 450], "bubble": [0, -25], "feather": [14, 26], "prism": [0, -14], "plankton": [4, -12], "wisp": [6, -10], "void": [0, -20], "steam": [10, -24], "spore": [5, -8], "fog": [14, 0], "dust": [18, 4], "mote_g": [3, -6], "leaf": [16, 22], "mote": [2, -10], "spark_s": [0, -8]}
func _amb_draw(th: Dictionary, o: Vector2, w: float, h: float, ox: float, oy: float, sc: float = 1.0, n: int = 55) -> void:
	var a: String = th.get("amb", "")
	if a == "":
		return
	var tm = Time.get_ticks_msec() * 0.001
	if a == "aurora":
		for b in 3:
			var pts = PackedVector2Array()
			for i in 25:
				pts.append(o + Vector2(w * i / 24.0, h * 0.12 + b * h * 0.06 + sin(i / 24.0 * 6.0 + tm * 0.6 + b) * h * 0.04))
			draw_polyline(pts, Color(Color(th.pc[b % 2]), 0.12), (18.0 - b * 4) * h / 540.0 + 3.0)
		return
	var v: Array = AMB_V.get(a, [0, 0])
	for i in n:
		var r = float((i * 9301 + 49297) % 233280) / 233280.0
		var r2 = float((i * 4447 + 1931) % 1000) / 1000.0
		var px = fposmod(r * w - ox * 0.3 + tm * v[0] + sin(tm * 0.8 + i) * 10.0, w)
		var py = fposmod(r2 * h - oy * 0.3 + tm * v[1] * (0.7 + r * 0.6), h)
		var P2 = o + Vector2(px, py)
		match a:
			"snow": draw_circle(P2, (1.0 + r * 1.6) * sc, Color(1, 1, 1, 0.8))
			"ember": draw_rect(Rect2(P2, Vector2(2, 2) * sc), Color("#ffb03a" if i % 2 else "#ff5a1a", 0.4 + 0.5 * absf(sin(tm * 5.0 + i))))
			"petal": draw_colored_polygon(_rot_ell(P2, 3 * sc, 1.6 * sc, tm * 2 + i), Color("#ffc0d6" if i % 2 else "#ff8fb8", 0.8))
			"leaf": draw_colored_polygon(_rot_ell(P2, 3.4 * sc, 1.6 * sc, tm * 2 + i), Color("#e07a2a" if i % 2 else "#f0b040", 0.75))
			"star":
				var z = (1.5 if i % 5 else 2.5) * sc
				draw_rect(Rect2(P2, Vector2(z, z)), Color("#ffffff" if i % 3 else "#ffe27a", 0.25 + 0.75 * absf(sin(tm * 1.5 + i * 1.7))))
			"feather": draw_colored_polygon(_rot_ell(P2, 3.4 * sc, 1.3 * sc, tm + i), Color("#fff6d6" if i % 3 else "#ffd25a", 0.75))
			"prism": draw_rect(Rect2(P2, Vector2(2.6, 2.6) * sc), Color.from_hsv(fmod((tm * 80.0 + i * 40.0) / 360.0, 1.0), 0.6, 1.0, 0.35 + 0.65 * absf(sin(tm * 2 + i))))
			"rain": draw_line(P2, P2 + Vector2(-2, 10) * sc, Color(0.72, 0.78, 1.0, 0.35), 1.0)
			"plankton": draw_circle(P2, (1.0 + r) * sc, Color(0.42, 1.0, 0.9, 0.25 + 0.6 * absf(sin(tm * 1.5 + i))))
			"wisp":
				if i % 4 == 0:
					draw_circle(P2, 5.0 * sc, Color(0.29, 0.78, 1.0, 0.18))
					draw_circle(P2, 2.4 * sc, Color(0.75, 0.94, 1.0, 0.7 + 0.3 * sin(tm * 4.0 + i)))
			"void": draw_rect(Rect2(P2, Vector2(2, 2) * sc), Color(0.6, 0.3, 1.0, 0.25 + 0.5 * absf(sin(tm * 2.0 + i))))
			"steam":
				if i % 3 == 0:
					draw_circle(P2, (4.0 + r * 6.0) * sc, Color(0.9, 0.9, 0.9, 0.08))
			"spore": draw_circle(P2, (1.2 + r) * sc, Color(0.7, 1.0, 0.75, 0.3 + 0.6 * absf(sin(tm * 1.8 + i))))
			"fog":
				if i % 5 == 0:
					draw_colored_polygon(_rot_ell(P2, 40.0 * sc, 9.0 * sc, 0.0), Color(0.8, 0.88, 0.82, 0.07))
			"dust":
				if i % 2 == 0:
					draw_circle(P2, (0.8 + r) * sc, Color(1, 0.95, 0.85, 0.18))
			"mote_g":
				if i % 2 == 0:
					draw_circle(P2, (0.9 + r) * sc, Color(1, 1, 0.8, 0.2 + 0.3 * absf(sin(tm + i))))
			"mote":
				var mc: Color = Color("#5af0ff") if i % 4 else Color("#ff5ad8")
				draw_circle(P2, (2.4 + r * 2.0) * sc, Color(mc, 0.06))
				draw_circle(P2, (0.9 + r * 0.8) * sc, Color(mc, 0.35 + 0.45 * absf(sin(tm * 1.3 + i))))
			"spark_s":
				if i % 3 == 0:
					draw_rect(Rect2(P2, Vector2(2, 2) * sc), Color(0.23, 1.0, 0.63, 0.3 + 0.5 * absf(sin(tm * 3.0 + i))))
			_: draw_arc(P2, (1.5 + r * 2.5) * sc, 0, TAU, 10, Color(0.75, 0.99, 1.0, 0.5), 1.0)


# ═════════ 적 그림 (기본 + 테마 스킨) ═════════
func _enemy_col(th: Dictionary, t: String, base: Color) -> Color:
	if th.g == "base":
		return base
	var en: Array = th.en
	match t:
		"tank", "elite": return Color(en[1])
		"boss": return Color(en[1]).darkened(0.15)
		"runner": return Color(en[0]).lightened(0.12)
	return Color(en[0])

func enemy_art(p: Vector2, t: String, r: float, col: Color, a: float, th: Dictionary, tm: float, seed_i: int) -> void:
	var K = col.darkened(0.65)
	var hi = col.lightened(0.35)
	var es: String = th.es
	var acc = Color(th.a)
	var fw = Vector2.from_angle(a)
	var sd = fw.orthogonal()
	var wob = 1.0 + 0.05 * sin(tm * 6.0 + seed_i)
	var body = PackedVector2Array()
	match t:
		"runner":
			for i in 12:
				var ang = a + i * TAU / 12.0
				var k = 1.0 + 0.45 * maxf(0.0, cos(i * TAU / 12.0))
				body.append(p + Vector2.from_angle(ang) * r * k * (0.85 if i % 2 else 1.0))
		"tank":
			for i in 8:
				body.append(p + Vector2.from_angle(a + PI / 8.0 + i * TAU / 8.0) * r)
		"charge":
			# 뾰족한 쐐기
			body.append(p + fw * r * 1.5)
			body.append(p + Vector2.from_angle(a + 2.3) * r)
			body.append(p - fw * r * 0.6)
			body.append(p + Vector2.from_angle(a - 2.3) * r)
		"shield":
			for i in 6:
				body.append(p + Vector2.from_angle(a + i * TAU / 6.0) * r)
		"boomer":
			for i in 16:
				body.append(p + Vector2.from_angle(i * TAU / 16.0) * r * (1.15 if i % 2 == 0 else 0.92))
		"elite", "boss":
			var n = 9 if t == "elite" else 12
			for i in n * 2:
				body.append(p + Vector2.from_angle(a + i * PI / n + tm * (0.4 if t == "boss" else 0.0)) * r * (1.12 if i % 2 == 0 else 0.86))
		_:
			for i in 14:
				var ang = i * TAU / 14.0
				body.append(p + Vector2(cos(ang) * r * wob, sin(ang) * r / wob))
	draw_colored_polygon(body, K)
	var inner = PackedVector2Array()
	for q in body:
		inner.append(p + (q - p) * ((r - 2.6) / r))
	draw_colored_polygon(inner, col)
	draw_colored_polygon(_ell(p + Vector2(-r * 0.3, -r * 0.35), r * 0.38, r * 0.22, 10), Color(hi, 0.45))
	if t == "tank":
		draw_arc(p, r * 0.62, 0, TAU, 16, Color(K, 0.6), 2.0)
	if t == "shield":
		draw_arc(p + fw * r * 0.2, r * 1.05, a - 1.0, a + 1.0, 12, Color("#9ad0ff"), 4.0, true)
	if t == "bomber":
		draw_circle(p - fw * r * 0.2, r * 0.45, K)
		draw_circle(p - fw * r * 0.2, r * 0.3, Color("#ffb040"))
	if t == "boomer":
		draw_circle(p, r * 0.42, Color(1.0, 0.85, 0.3, 0.6 + 0.4 * sin(tm * 10.0)))
	if t == "charge":
		draw_line(p, p + fw * r * 1.2, K, 2.0)
	if t == "spit":
		draw_line(p + fw * r * 0.6, p + fw * r * 1.25, K, r * 0.5)
		draw_line(p + fw * r * 0.6, p + fw * r * 1.15, col.lightened(0.1), r * 0.3)
	if t == "boss":
		draw_arc(p, r * 1.3, tm, tm + 4.5, 24, Color(acc, 0.5), 3.0)
	# 눈
	var glow = es in ["neon", "void", "ghost", "oni", "kroma", "spark"]
	var ec = acc if glow else Color.WHITE
	var er = r * (0.2 if t != "boss" else 0.14)
	for s2 in [-1.0, 1.0]:
		var ep = p + fw * r * 0.32 + sd * s2 * r * 0.3
		if glow:
			draw_circle(ep, er * 1.7, Color(ec, 0.25))
			draw_circle(ep, er, ec)
		else:
			draw_circle(ep, er, ec)
			draw_circle(ep + fw * er * 0.35, er * 0.55, K)
	# 테마 장식 (화면 위쪽)
	var top = p + Vector2(0, -r * 0.9)
	match es:
		"cap":
			draw_colored_polygon(_ell(top + Vector2(0, 1), r * 0.75, r * 0.32, 10), Color(1, 1, 1, 0.92))
		"santa":
			draw_colored_polygon(PackedVector2Array([top + Vector2(-r * 0.6, 2), top + Vector2(r * 0.6, 2), top + Vector2(r * 0.2, -r * 0.8)]), Color("#d8323a"))
			draw_rect(Rect2(top + Vector2(-r * 0.65, 0), Vector2(r * 1.3, 3)), Color.WHITE)
			draw_circle(top + Vector2(r * 0.2, -r * 0.8), 2.5, Color.WHITE)
		"horn", "oni":
			for s2 in [-1.0, 1.0]:
				draw_colored_polygon(PackedVector2Array([top + Vector2(s2 * r * 0.35, 3), top + Vector2(s2 * r * 0.6, -r * 0.55), top + Vector2(s2 * r * 0.15, 2)]), Color("#f0e0c0") if es == "oni" else K.lightened(0.25))
		"leaf":
			draw_colored_polygon(_rot_ell(top + Vector2(2, -2), r * 0.4, r * 0.16, -0.6), Color("#4ab04a"))
			draw_line(top + Vector2(0, 2), top + Vector2(0, -3), Color("#3a7a2a"), 1.5)
		"fin":
			draw_colored_polygon(PackedVector2Array([top + Vector2(-r * 0.3, 3), top + Vector2(0, -r * 0.6), top + Vector2(r * 0.4, 3)]), Color(acc, 0.9))
		"crystal":
			for k in 3:
				var bp = top + Vector2((k - 1) * r * 0.3, 2)
				draw_colored_polygon(PackedVector2Array([bp + Vector2(-2.5, 0), bp + Vector2(0, -r * (0.45 + (k % 2) * 0.2)), bp + Vector2(2.5, 0)]), Color.from_hsv(fmod(tm * 0.2 + k * 0.33, 1.0), 0.5, 1.0) if th.get("amb", "") == "prism" else acc)
		"petal":
			for k in 5:
				draw_circle(top + Vector2.from_angle(k * TAU / 5.0 + tm) * r * 0.18, r * 0.16, acc)
		"flame":
			var fl = 1.0 + 0.25 * sin(tm * 14.0 + seed_i)
			draw_colored_polygon(PackedVector2Array([top + Vector2(-r * 0.4, 3), top + Vector2(-r * 0.15, -r * 0.4 * fl), top + Vector2(0, -r * 0.15), top + Vector2(r * 0.18, -r * 0.6 * fl), top + Vector2(r * 0.4, 3)]), Color(acc, 0.9))
		"ring":
			draw_arc(p, r * 1.25, -0.4, PI + 0.4, 16, Color(acc, 0.7), 2.0)
		"neon", "spark":
			draw_arc(p, r + 2.0, 0, TAU, 18, Color(acc, 0.45 + 0.3 * sin(tm * 8.0 + seed_i)), 2.0)
		"halo":
			draw_arc(top + Vector2(0, -3), r * 0.5, 0, TAU, 14, Color(acc, 0.85), 2.0)
		"void":
			draw_circle(p, r * 1.15, Color(acc, 0.1 + 0.06 * sin(tm * 3.0 + seed_i)))
		"gear":
			for k in 6:
				var d = Vector2.from_angle(k * TAU / 6.0 + tm * 2.0)
				draw_circle(top + d * r * 0.28, r * 0.1, Color("#c9a23a"))
			draw_circle(top, r * 0.2, Color("#c9a23a"))
		"mush":
			draw_colored_polygon(_ell(top + Vector2(0, -1), r * 0.7, r * 0.35, 12), Color(acc, 0.9))
			draw_circle(top + Vector2(-r * 0.25, -2), 1.6, Color(1, 1, 1, 0.8))
		"ghost":
			draw_circle(p, r * 1.15, Color(1, 1, 1, 0.06))
		"band":
			draw_rect(Rect2(p + Vector2(-r * 0.9, -r * 0.1), Vector2(r * 1.8, r * 0.28)), Color(1, 1, 1, 0.7))
		"button":
			draw_line(p + Vector2(-r * 0.5, r * 0.45), p + Vector2(r * 0.5, r * 0.45), Color(1, 1, 1, 0.6), 1.2)
		"kroma":
			var gl = 0.5 + 0.5 * sin(tm * 3.0 + seed_i)
			draw_circle(p - fw * r * 0.2, r * 0.18, Color("#5af0ff", 0.35 + 0.4 * gl))

func _eb_draw(b: Dictionary, th: Dictionary, tm: float) -> void:
	if th.has("pj"):
		draw_pr(b.p, (b.v as Vector2).normalized(), th, Color(th.a), false, false, tm)
		return
	var c = Color(th.a) if th.g != "base" else Color("#ff8a6a")
	if eye_tex == null:
		_mk_lod_tex()
	draw_texture_rect(eye_tex, Rect2(b.p - Vector2(8, 8), Vector2(16, 16)), false, Color(c, 0.28))
	draw_texture_rect(eye_tex, Rect2(b.p - Vector2(4.5, 4.5), Vector2(9, 9)), false, c)
	draw_texture_rect(eye_tex, Rect2(b.p - Vector2(2, 2), Vector2(4, 4)), false, Color(1, 1, 1, 0.8))

# ═════════ 로비: 테마 고르기 ═════════
func _theme_scene(r: Rect2, th: Dictionary, tm: float, s: float, nen: int) -> void:
	var off = r.position
	_ground_area(th, r, tm, 64.0 * s, off)
	var cols = int(r.size.x / (120.0 * s)) + 1
	var rows = int(r.size.y / (120.0 * s)) + 1
	for i in cols:
		for j in rows:
			var h = _hh(i + 3, j + 5, 11)
			if h % 100 < 55:
				var dp = r.position + Vector2((i + 0.5) * 120.0 * s + (h % 30 - 15) * s, (j + 0.6) * 120.0 * s)
				if r.grow(-14.0 * s).has_point(dp):
					_deco(th, dp, h, tm, s)
	var types = ["grunt", "runner", "tank", "spit", "elite"]
	var bases = {"grunt": Color("#c24b68"), "runner": Color("#e0703a"), "tank": Color("#8a3a5a"), "spit": Color("#c98a46"), "elite": Color("#9a5ad0")}
	for k in nen:
		var t: String = types[k % types.size()]
		var rr: float = {"grunt": 13.0, "runner": 10.0, "tank": 20.0, "spit": 13.0, "elite": 20.0}[t] * s
		var ep = r.position + r.size * Vector2(0.18 + 0.64 * fposmod(k * 0.37 + 0.1, 1.0), 0.3 + 0.45 * fposmod(k * 0.61 + 0.2, 1.0)) + Vector2(sin(tm + k) * 6.0, cos(tm * 0.8 + k) * 4.0) * s
		enemy_art(ep, t, rr, _enemy_col(th, t, bases[t]), (r.get_center() - ep).angle(), th, tm, k * 7)
	_amb_draw(th, r.position, r.size.x, r.size.y, 0.0, 0.0, s, int(40 * s) + 10)

func _lobby_theme(vs: Vector2, t: float) -> void:
	var mp = get_viewport().get_mouse_position()
	_store_tabs(vs)
	_vault_tabs(vs)
	var th = _th_of(theme_prev) if theme_prev != "" else TH()
	var tc: Color = Color(th.a)
	# 왼쪽: 큰 미리보기
	var cx = vs.x * 0.27
	var pr = Rect2(cx - 250, 96, 500, 330)
	_theme_scene(pr, th, t, 1.0, 6)
	draw_rect(pr, Color(tc, 0.6), false, 2.0)
	txc(th.n, cx, 470, 28, Color.WHITE, FT())
	txc(({"base": "기본 테마", "ju": "일반 테마", "kro": "크로 테마", "star": "걸작 테마", "lim": "한정 테마"} as Dictionary).get(th.g, ""), cx, 496, 15, tc, F())
	wtxt(FM(), cx - 230, 516, th.d, 460, 14, 2, Color(1, 1, 1, 0.7))
	txc("음악: " + str(D.BGM_NAME.get(str(D.BGM.get(theme_prev if theme_prev != "" else theme_id, "kroma")), "")), cx, 566, 13, Color("#9ae8ff"), F())
	if theme_prev != "" and not owns_theme(theme_prev):
		txc("테마 뽑기에서 획득", cx, 604, 15, Color("#ffd76a"), F())
	# 오른쪽: 탭 + 목록
	var gx = vs.x * 0.53
	var tabs: Array = D.THEME_TABS
	for i in tabs.size():
		var tr = Rect2(gx + i * 108, 92, 100, 36)
		var on: bool = theme_tab == tabs[i][0]
		btns.append([tr, "thtab_" + tabs[i][0]])
		box(tr, Color("#16202c") if on else Color("#0e141c"), Color("#ffd76a") if on else Color(1, 1, 1, 0.15), 2.0 if on else 1.0, 10.0)
		txc(tabs[i][1], tr.get_center().x, tr.get_center().y + 6, 15, Color.WHITE if on else Color(1, 1, 1, 0.6), F())
	var ids: Array = [""] if theme_tab == "base" else D.THEME_ORDER.filter(func(k): return D.THEMES[k].g == theme_tab)
	var cols = 5
	var tw = 104.0
	var thh = 104.0
	var hov = ""
	for i in ids.size():
		var id: String = ids[i]
		var t2 = _th_of(id)
		var r = Rect2(gx + (i % cols) * (tw + 8), 140 + int(i / cols) * (thh + 8), tw, thh)
		var on: bool = id == theme_id
		var inner = r.grow(-4)
		_theme_scene(Rect2(inner.position, Vector2(inner.size.x, inner.size.y - 22)), t2, t, 0.45, 2)
		draw_rect(Rect2(inner.position.x, inner.end.y - 22, inner.size.x, 22), Color(0, 0, 0, 0.7))
		txc(t2.n, r.get_center().x, inner.end.y - 6, 11, Color.WHITE if on else Color(1, 1, 1, 0.8), F())
		if not owns_theme(id):
			draw_rect(Rect2(inner.position, Vector2(inner.size.x, inner.size.y - 22)), Color(0, 0, 0, 0.5))
			_lock_icon(inner.position + Vector2(inner.size.x / 2.0, 30))
			txc("뽑기", inner.position.x + inner.size.x / 2.0, inner.position.y + 63, 12, Color("#ffd76a"), F())
		if id == theme_prev:
			draw_rect(r, Color("#5af0ff"), false, 3.0)
		draw_rect(r, Color(t2.a) if on else Color(1, 1, 1, 0.15), false, 3.0 if on else 1.0)
		btns.append([r, "theme_" + (id if id != "" else "base")])
		if r.has_point(mp):
			hov = id
	if hov != "" and not touch_ui:
		var t3 = _th_of(hov)
		var r = Rect2(mp + Vector2(16, 14), Vector2(300, 66))
		if r.end.x > vs.x - 8:
			r.position.x = mp.x - 316
		box(r, Color("#0b1118", 0.97), Color(t3.a), 2.0, 10.0)
		tx(t3.n, r.position + Vector2(12, 24), 15, Color(t3.a))
		wtxt(FM(), r.position.x + 12, r.position.y + 46, t3.d, 276, 12, 2, Color(1, 1, 1, 0.8))

# 화면 밖 외계 기지 수호자(보스) · 엘리트 위치 화살표
func _offscreen_arrows(vs: Vector2) -> void:
	var z = cam.zoom.x
	var ctr = vs / 2.0
	var tm = Time.get_ticks_msec() * 0.001
	var els: Array = E.filter(func(q): return q.t == "elite")
	els.sort_custom(func(a, b): return (a.p as Vector2).distance_squared_to(P.p) < (b.p as Vector2).distance_squared_to(P.p))
	var show: Array = E.filter(func(q): return q.t == "boss") + els.slice(0, 2)
	for e in show:
		var sp: Vector2 = ((e.p as Vector2) - cam.position) * z + ctr
		if Rect2(Vector2(20, 20), vs - Vector2(40, 40)).has_point(sp):
			continue
		var d = (sp - ctr)
		var m = Vector2((vs.x / 2.0 - 70.0) / maxf(0.001, absf(d.x)), (vs.y / 2.0 - 90.0) / maxf(0.001, absf(d.y)))
		var ap = ctr + d * minf(m.x, m.y)
		var dir = d.normalized()
		var boss: bool = e.t == "boss"
		var col = Color("#ff4a5a") if boss else Color("#b07aff")
		var pu = 0.5 + 0.5 * sin(tm * (6.0 if boss else 4.0))
		var sz = 26.0 if boss else 17.0
		draw_circle(ap, sz + 6.0 * pu, Color(col, 0.18))
		draw_circle(ap, sz, Color(0.03, 0.05, 0.08, 0.85))
		draw_arc(ap, sz, 0, TAU, 28, col, 2.5, true)
		var tip = ap + dir * (sz + 16.0)
		draw_colored_polygon(PackedVector2Array([tip, ap + dir * (sz + 2.0) + dir.orthogonal() * 10.0, ap + dir * (sz + 2.0) - dir.orthogonal() * 10.0]), col)
		enemy_art(ap, e.t, sz * 0.62, _enemy_col(TH(), e.t, e.col), dir.angle(), TH(), tm, int(e.id))
		var dist = int((e.p as Vector2).distance_to(P.p) / 10.0)
		var lab = (("최종 수호자 " if e.get("fin", false) else "기지 수호자 ") if boss else "엘리트 ") + str(dist) + "m"
		txc(lab, ap.x, ap.y + sz + 18.0, 13 if boss else 11, col, F())

	# 마이너 광산 (화면 밖이면 화살표)
	for q in PK:
		if q.k != "mine":
			continue
		var sp: Vector2 = ((q.p as Vector2) - cam.position) * z + ctr
		if Rect2(Vector2(20, 20), vs - Vector2(40, 40)).has_point(sp):
			continue
		var d = (sp - ctr)
		var m = Vector2((vs.x / 2.0 - 70.0) / maxf(0.001, absf(d.x)), (vs.y / 2.0 - 90.0) / maxf(0.001, absf(d.y)))
		var ap = ctr + d * minf(m.x, m.y)
		var dir = d.normalized()
		var jk: bool = q.get("jack", false)
		var col = Color("#ffd24a") if jk else Color("#d8b878")
		var pu = 0.5 + 0.5 * sin(tm * 4.0)
		var sz = 19.0
		draw_circle(ap, sz + 5.0 * pu, Color(col, 0.18))
		draw_circle(ap, sz, Color(0.03, 0.05, 0.08, 0.85))
		draw_arc(ap, sz, 0, TAU, 28, col, 2.5, true)
		var tip = ap + dir * (sz + 15.0)
		draw_colored_polygon(PackedVector2Array([tip, ap + dir * (sz + 2.0) + dir.orthogonal() * 9.0, ap + dir * (sz + 2.0) - dir.orthogonal() * 9.0]), col)
		# 결정 문양
		var g = ap + Vector2(0, 1)
		draw_colored_polygon(PackedVector2Array([g + Vector2(0, -11), g + Vector2(8, -3), g + Vector2(5, 9), g + Vector2(-5, 9), g + Vector2(-8, -3)]), col)
		draw_colored_polygon(PackedVector2Array([g + Vector2(0, -11), g + Vector2(3, -3), g + Vector2(0, 9), g + Vector2(-3, -3)]), Color(1, 1, 1, 0.45))
		var dist = int((q.p as Vector2).distance_to(P.p) / 10.0)
		txc(("황금 광산 " if jk else "광산 ") + str(dist) + "m", ap.x, ap.y + sz + 17.0, 11, col, F())

func _mmss(t: float) -> String:
	return "%d:%02d" % [int(t / 60.0), int(t) % 60]

# 장착한 루미 4개 (일시정지 · HUD 루미 문양을 누르면)
func _lumi_list(o: Vector2, w: float) -> void:
	if not LS.has("key"):
		return
	var M: Dictionary = D.LUMI[LS.main]
	var Sb: Dictionary = D.LUMI[LS.sub]
	var items = [[LS.key, Color(M.c), "핵심"], [LS.a, Color(M.c), "1단"], [LS.b, Color(M.c), "2단"], [LS.s, Color(Sb.c), "보조"]]
	# 설명 줄 수에 맞춰 칸 높이를 정해요 (글자가 다음 칸을 덮지 않게)
	var hs: Array = []
	var tot = 40.0
	for i in 4:
		var f = lumi_find(items[i][0])
		var nl: int = 1 if f.is_empty() else _wrap_n(FM(), str(f[2][2]), w - 70.0, 12)
		hs.append(30.0 + nl * 16.6)
		tot += hs[i]
	box(Rect2(o, Vector2(w, tot)), Color(0.03, 0.05, 0.08, 0.92), Color(Color(M.c), 0.5), 1.5, 10.0)
	tx("장착 루미   " + M.n + " · 보조 " + Sb.n, o + Vector2(14, 24), 14, Color(M.c))
	var yy = o.y + 52.0
	for i in 4:
		var f = lumi_find(items[i][0])
		if f.is_empty():
			continue
		var c = Vector2(o.x + 32, yy + 6)
		lumi_glyph(c, items[i][0], 16.0, items[i][1])
		tx(f[2][1], c + Vector2(26, -4), 14, Color.WHITE)
		wtxt(FM(), c.x + 26, c.y + 15, f[2][2], w - 70.0, 12, 4, Color(1, 1, 1, 0.65), HORIZONTAL_ALIGNMENT_LEFT)
		yy += hs[i]

func _wrap_n(f: Font, s: String, w: float, sz: int) -> int:
	var n = 1
	var cur = ""
	for t in s.split(" "):
		var nx: String = t if cur == "" else cur + " " + t
		if cur != "" and f.get_string_size(nx, HORIZONTAL_ALIGNMENT_LEFT, -1, sz).x > w:
			n += 1
			cur = t
		else:
			cur = nx
	return mini(n, 4)

# 적 정보 (설정): 시간별 체력 · 공격력 · 속도
func _einfo_ui(vs: Vector2) -> void:
	draw_rect(Rect2(Vector2.ZERO, vs), Color(0.02, 0.03, 0.06, 0.94))
	var pr = Rect2(vs.x / 2.0 - 380, 40, 760, vs.y - 80)
	box(pr, Color("#101822"), Color(1, 1, 1, 0.18), 1.5, 16.0)
	txc("적 정보", pr.get_center().x, pr.position.y + 44, 28, Color("#ffe9a0"), FT())
	for i in 2:
		var mr = Rect2(pr.get_center().x - 170 + i * 175, pr.position.y + 62, 165, 34)
		var mon: bool = einfo_m == [20, 0][i]
		btns.append([mr, "eim_" + str([20, 0][i])])
		box(mr, Color("#2a2010") if mon else Color("#0e141c"), Color("#ffd76a") if mon else Color(1, 1, 1, 0.15), 2.0 if mon else 1.0, 10.0)
		txc(["20분 모드", "무제한 모드"][i], mr.get_center().x, mr.get_center().y + 6, 15, Color("#ffe9a0") if mon else Color(1, 1, 1, 0.6), F())
	var tms: Array = [0, 5, 10, 15, 19] if einfo_m > 0 else [0, 10, 20, 25, 30, 40, 50, 60]
	if not tms.has(einfo_t):
		einfo_t = 10
	var k0 = 0
	for i in tms.size():
		var r = Rect2(pr.get_center().x - tms.size() * 43 + k0 * 86, pr.position.y + 106, 78, 32)
		k0 += 1
		var on: bool = einfo_t == tms[i]
		btns.append([r, "eit_" + str(tms[i])])
		box(r, Color("#16202c") if on else Color("#0e141c"), Color("#5ad8ff") if on else Color(1, 1, 1, 0.15), 2.0 if on else 1.0, 8.0)
		txc(str(tms[i]) + "분", r.get_center().x, r.get_center().y + 6, 14, Color.WHITE if on else Color(1, 1, 1, 0.6), F())
	var x = float(einfo_t * 60)
	var hs = hscale_at(x)
	var ds = dscale_at(x)
	var spm = 1.0 + x / 2400.0
	var stg = 0 if (einfo_m > 0 or einfo_t < 20) else 1 + (einfo_t - 20) / 5
	if stg > 0:
		hs *= pow(1.22, stg)
		ds *= pow(1.15, stg)
		spm *= 1.05 + 0.03 * stg
	var note = "보스는 나올 때마다 체력 +60%"
	if einfo_m > 0 and einfo_t >= 19:
		note = "19분: 적이 싹 사라지고 최종 수호자만 나와 · 체력은 내 화력에 맞춰져"
	elif stg > 0:
		note = "과부하 " + str(stg) + "단계 · 체력 ×" + String.num(pow(1.22, stg), 2) + " · 공격력 ×" + String.num(pow(1.15, stg), 2) + " · 단계마다 저주가 하나씩 붙어"
	txc(note, pr.get_center().x, pr.position.y + 160, 13, Color("#ff8a7a") if stg > 0 else Color(1, 1, 1, 0.55), FM())
	var base = {"grunt": ["일반", 10.0, 62.0, 13.0, 6.0, "#c24b68", 1], "runner": ["돌격", 6.0, 100.0, 10.0, 5.0, "#e0703a", 1], "tank": ["탱커", 46.0, 44.0, 22.0, 12.0, "#8a3a5a", 3], "spit": ["원거리 (탄 ×1.3)", 14.0, 56.0, 13.0, 6.0, "#c98a46", 2], "elite": ["엘리트", 140.0, 68.0, 20.0, 14.0, "#9a5ad0", 12], "boss": ["기지 수호자", 1100.0, 56.0, 46.0, 24.0, "#ff3a5a", 40],
		"charge": ["돌격병 (겨눈 뒤 돌진)", 20.0, 66.0, 14.0, 10.0, "#e04a3a", 2], "bomber": ["폭탄병 (폭탄 ×2)", 16.0, 52.0, 14.0, 8.0, "#d0a030", 2], "shield": ["방패병 (주변 피해 -35%)", 64.0, 48.0, 19.0, 9.0, "#4a8ad0", 4], "boomer": ["자폭병 (폭발 ×3)", 12.0, 128.0, 12.0, 7.0, "#ff5a2a", 2]}
	var y = pr.position.y + 196
	var cx = [pr.position.x + 360, pr.position.x + 500, pr.position.x + 620, pr.position.x + 720]
	tx("체력", Vector2(cx[0] - 90, y), 13, Color(1, 1, 1, 0.5), HORIZONTAL_ALIGNMENT_RIGHT, 90)
	tx("공격력 (닿으면)", Vector2(cx[1] - 120, y), 13, Color(1, 1, 1, 0.5), HORIZONTAL_ALIGNMENT_RIGHT, 120)
	tx("이동 속도", Vector2(cx[2] - 80, y), 13, Color(1, 1, 1, 0.5), HORIZONTAL_ALIGNMENT_RIGHT, 80)
	tx("마법 저항", Vector2(cx[3] - 70, y), 13, Color(1, 1, 1, 0.5), HORIZONTAL_ALIGNMENT_RIGHT, 70)
	y += 10
	var th = TH()
	for k in ["grunt", "runner", "tank", "spit", "charge", "bomber", "shield", "boomer", "elite", "boss"]:
		var b: Array = base[k]
		y += 36
		var rr: float = minf(20.0, b[3])
		enemy_art(Vector2(pr.position.x + 60, y - 6), k, rr, _enemy_col(th, k, Color(b[5])), 0.0, th, Time.get_ticks_msec() * 0.001, 3)
		tx(b[0], Vector2(pr.position.x + 92, y), 14, Color.WHITE)
		tx(_num(b[1] * hs), Vector2(cx[0] - 90, y), 17, Color("#4cd06a"), HORIZONTAL_ALIGNMENT_RIGHT, 90)
		var pctv: float = {"grunt": 0.5, "runner": 0.5, "tank": 1.0, "spit": 0.5, "elite": 1.5, "boss": 3.0, "charge": 1.0, "bomber": 0.5, "shield": 0.8, "boomer": 4.0}[k]
		tx(_num(b[4] * ds) + " +" + String.num(pctv, 1) + "%", Vector2(cx[1] - 130, y), 17, Color("#ff8a6a"), HORIZONTAL_ALIGNMENT_RIGHT, 130)
		tx(str(int(b[2] * spm)), Vector2(cx[2] - 80, y), 17, Color("#5ad8ff"), HORIZONTAL_ALIGNMENT_RIGHT, 80)
		tx(str(int(round(mres_at(x, k) * 100.0))) + "%", Vector2(cx[3] - 70, y), 17, Color("#d07aff"), HORIZONTAL_ALIGNMENT_RIGHT, 70)
	txc("공격력 옆 %는 내 최대 체력 비례 피해 · 방어는 받는 피해를 %로 깎아 (방어 10 = 40%, 최대 70%)", pr.get_center().x, pr.end.y - 92, 12, Color(1, 1, 1, 0.5), FM())
	txc("회피하면 피해 0 · 마법 저항만큼 무기(마법) 피해가 줄고, 마법 관통으로 뚫어", pr.get_center().x, pr.end.y - 74, 12, Color(1, 1, 1, 0.5), FM())
	button(Rect2(pr.get_center().x - 90, pr.end.y - 62, 180, 46), "einfo_x", "닫기", true, 17)

# ═════════ 아이템 그림 ═════════
func _ipg(pts: Array, col: Color) -> void:
	draw_colored_polygon(PackedVector2Array(pts), col)

func item_icon(c: Vector2, id: String, sc: float) -> void:
	# 아이템마다 전용 그림 (tools/item_icons.py → assets/items.png)
	if item_tex == null:
		item_tex = load("res://assets/items.png")
	if item_tex != null and IA.IDX.has(id):
		var ii: int = int(IA.IDX[id])
		var src := Rect2((ii % IA.COLS) * IA.PX, (ii / IA.COLS) * IA.PX, IA.PX, IA.PX)
		draw_set_transform_matrix(bx * Transform2D(0.0, Vector2.ONE * sc, 0.0, c))
		draw_texture_rect_region(item_tex, Rect2(-14, -14, 28, 28), src)
		draw_set_transform_matrix(bx)
		return
	var it: Dictionary = D.ITEMS[id]
	var col = Color(it.col)
	var icid: String = str(it.get("ic", id))
	var K = col.darkened(0.65)
	var L = col.lightened(0.35)
	var W = Color(1, 1, 1, 0.75)
	draw_set_transform_matrix(bx * Transform2D(0.0, Vector2.ONE * sc, 0.0, c))
	var tm = Time.get_ticks_msec() * 0.001
	match icid:
		"it_ad":  # 탄두: 황동 탄피 + 구리 탄두
			_ipg([Vector2(-6, 12), Vector2(-6, 0), Vector2(6, 0), Vector2(6, 12)], Color("#6a4a14"))
			_ipg([Vector2(-5, 11), Vector2(-5, 1), Vector2(5, 1), Vector2(5, 11)], Color("#d8a83a"))
			draw_rect(Rect2(-6, 9, 12, 2), Color("#8a6a1a"))
			_ipg([Vector2(-5, 1), Vector2(-5, -4), Vector2(0, -13), Vector2(5, -4), Vector2(5, 1)], K)
			_ipg([Vector2(-4, 0), Vector2(-4, -4), Vector2(0, -11), Vector2(4, -4), Vector2(4, 0)], col)
			_ipg([Vector2(-2.5, -1), Vector2(-2.5, -4), Vector2(0, -9), Vector2(-0.5, -1)], L)
			draw_line(Vector2(-3, 3), Vector2(-3, 8), Color(1, 1, 1, 0.5), 1.0)
		"it_ap":  # 마력 코어: 금속 받침 위 빛나는 수정
			draw_circle(Vector2(0, -2), 11, Color(col, 0.16 + 0.1 * sin(tm * 3.0)))
			_ipg([Vector2(-9, 9), Vector2(9, 9), Vector2(6, 12), Vector2(-6, 12)], Color("#5a5a6a"))
			for sd in [-1.0, 1.0]:
				draw_line(Vector2(7 * sd, 9), Vector2(5 * sd, -2), Color("#8a8a9a"), 2.0)
			_ipg([Vector2(0, -12), Vector2(6, -3), Vector2(0, 7), Vector2(-6, -3)], K)
			_ipg([Vector2(0, -10), Vector2(4.6, -3), Vector2(0, 5), Vector2(-4.6, -3)], col)
			_ipg([Vector2(0, -10), Vector2(4.6, -3), Vector2(0, -3)], L)
			for k in 3:
				var sp = Vector2.from_angle(tm * 2.0 + k * TAU / 3.0) * 11.0 + Vector2(0, -2)
				draw_circle(sp, 1.1, W)
		"it_as":  # 가속 장치: 속도계
			draw_circle(Vector2.ZERO, 11, K)
			draw_circle(Vector2.ZERO, 9.5, Color("#1a1a22"))
			draw_arc(Vector2.ZERO, 8, PI * 0.8, PI * 1.6, 12, Color("#5ad8ff"), 2.2)
			draw_arc(Vector2.ZERO, 8, PI * 1.6, PI * 2.2, 10, col, 2.2)
			var na = PI * 1.9 + 0.12 * sin(tm * 9.0)
			draw_line(Vector2.ZERO, Vector2.from_angle(na) * 8.0, Color("#ff4a3a"), 2.0)
			draw_circle(Vector2.ZERO, 2, W)
			_ipg([Vector2(5, 7), Vector2(12, 7), Vector2(12, 4), Vector2(15, 8.5), Vector2(12, 13), Vector2(12, 10), Vector2(5, 10)], col)
		"it_cr":  # 조준경: 렌즈 + 십자선
			draw_circle(Vector2.ZERO, 11, K)
			draw_circle(Vector2.ZERO, 9, Color("#2a0a10"))
			draw_circle(Vector2(-2, -2), 6, Color(col, 0.35))
			draw_arc(Vector2.ZERO, 9, 0, TAU, 24, col, 2.0, true)
			draw_line(Vector2(-9, 0), Vector2(-3, 0), col, 1.5)
			draw_line(Vector2(3, 0), Vector2(9, 0), col, 1.5)
			draw_line(Vector2(0, -9), Vector2(0, -3), col, 1.5)
			draw_line(Vector2(0, 3), Vector2(0, 9), col, 1.5)
			draw_circle(Vector2.ZERO, 1.6, Color("#ff2a3a"))
			draw_arc(Vector2(-3, -3), 4, PI, PI * 1.5, 8, W, 1.5)
		"it_cd":  # 파괴 탄두: 폭탄 + 불꽃 심지
			draw_circle(Vector2(0, 2), 10, K)
			draw_circle(Vector2(0, 2), 8.5, Color("#3a1a22"))
			draw_circle(Vector2(-3, -1), 3, Color(1, 1, 1, 0.25))
			draw_rect(Rect2(-2.5, -9, 5, 4), Color("#6a6a72"))
			draw_line(Vector2(0, -9), Vector2(4, -13), Color("#c9a23a"), 1.5)
			var fl = 1.0 + 0.3 * sin(tm * 20.0)
			for k in 6:
				draw_line(Vector2(4, -13), Vector2(4, -13) + Vector2.from_angle(k * TAU / 6.0 + tm * 4.0) * 3.5 * fl, Color("#ffe14a"), 1.2)
			draw_circle(Vector2(4, -13), 1.5, col)
		"it_sp":  # 부스터: 분사구 + 화염
			var fl2 = 0.75 + 0.25 * sin(tm * 25.0)
			_ipg([Vector2(-6, 6), Vector2(0, 6 + 10 * fl2), Vector2(6, 6)], Color("#ff7a3a"))
			_ipg([Vector2(-3, 6), Vector2(0, 6 + 6 * fl2), Vector2(3, 6)], Color("#ffe14a"))
			_ipg([Vector2(-7, 6), Vector2(-5, -6), Vector2(0, -13), Vector2(5, -6), Vector2(7, 6)], K)
			_ipg([Vector2(-5.5, 5), Vector2(-4, -5), Vector2(0, -11), Vector2(4, -5), Vector2(5.5, 5)], col)
			draw_circle(Vector2(0, -3), 2.5, W)
			_ipg([Vector2(-7, 2), Vector2(-11, 7), Vector2(-7, 6)], L)
			_ipg([Vector2(7, 2), Vector2(11, 7), Vector2(7, 6)], L)
		"it_hp":  # 강화 장갑: 가슴 갑옷 + 하트
			_ipg([Vector2(-11, -8), Vector2(-5, -11), Vector2(5, -11), Vector2(11, -8), Vector2(9, 6), Vector2(0, 12), Vector2(-9, 6)], K)
			_ipg([Vector2(-9.5, -7), Vector2(-4.5, -9.5), Vector2(4.5, -9.5), Vector2(9.5, -7), Vector2(7.8, 5), Vector2(0, 10.5), Vector2(-7.8, 5)], col)
			draw_circle(Vector2(-2.6, -2), 3, Color.WHITE)
			draw_circle(Vector2(2.6, -2), 3, Color.WHITE)
			_ipg([Vector2(-5.4, -1), Vector2(5.4, -1), Vector2(0, 5)], Color.WHITE)
			draw_line(Vector2(-8, -6), Vector2(-4, -8), L, 1.5)
		"it_ar":  # 방탄판: 연 모양 방패 + 리벳
			_ipg([Vector2(-10, -11), Vector2(10, -11), Vector2(10, 1), Vector2(0, 13), Vector2(-10, 1)], K)
			_ipg([Vector2(-8.5, -9.5), Vector2(8.5, -9.5), Vector2(8.5, 0.5), Vector2(0, 11), Vector2(-8.5, 0.5)], col)
			_ipg([Vector2(-8.5, -9.5), Vector2(0, -9.5), Vector2(0, 11), Vector2(-8.5, 0.5)], L)
			for q in [Vector2(-6, -7), Vector2(6, -7), Vector2(-6, 0), Vector2(6, 0)]:
				draw_circle(q, 1.1, K)
			draw_line(Vector2(0, -9), Vector2(0, 10), K, 1.2)
		"it_rf":  # 가시 갑옷: 둥근 방패 + 가시
			for k in 10:
				var d = Vector2.from_angle(k * TAU / 10.0)
				_ipg([d * 7.0 + d.orthogonal() * 2.4, d * 13.5, d * 7.0 - d.orthogonal() * 2.4], col.lightened(0.15))
			draw_circle(Vector2.ZERO, 8, K)
			draw_circle(Vector2.ZERO, 6.5, col)
			draw_circle(Vector2(-2, -2), 2.5, L)
		"it_dg":  # 회피 모듈: 날개
			for sd in [-1.0, 1.0]:
				for k in 3:
					var a = sd * (0.4 + k * 0.38)
					_ipg([Vector2(0, 2), Vector2.from_angle(-PI / 2.0 + a) * (13.0 - k * 2.0) + Vector2(0, 2), Vector2.from_angle(-PI / 2.0 + a + sd * 0.3) * (9.0 - k) + Vector2(0, 2)], Color(col, 1.0 - k * 0.22))
			draw_circle(Vector2(0, 3), 3, W)
		"it_ls":  # 흡혈 칩: 칩 + 송곳니 + 피
			draw_rect(Rect2(-10, -8, 20, 16), K)
			draw_rect(Rect2(-8.5, -6.5, 17, 13), Color("#3a1420"))
			for k in 4:
				draw_rect(Rect2(-7.5 + k * 4.5, -11, 2, 3), Color("#c9a23a"))
				draw_rect(Rect2(-7.5 + k * 4.5, 8, 2, 3), Color("#c9a23a"))
			_ipg([Vector2(-5, -6.5), Vector2(-3, 1), Vector2(-1, -6.5)], Color.WHITE)
			_ipg([Vector2(1, -6.5), Vector2(3, 1), Vector2(5, -6.5)], Color.WHITE)
			_ipg([Vector2(0, 0), Vector2(2.4, 4), Vector2(0, 6.5), Vector2(-2.4, 4)], col)
		"it_cdr":  # 냉각기: 회전 팬 + 서리
			draw_circle(Vector2.ZERO, 11, K)
			draw_arc(Vector2.ZERO, 10, 0, TAU, 28, col, 1.5, true)
			for k in 4:
				var a = k * PI / 2.0 + tm * 3.0
				_ipg([Vector2.ZERO, Vector2.from_angle(a) * 9.0, Vector2.from_angle(a + 0.7) * 7.0], Color(col, 0.85))
			draw_circle(Vector2.ZERO, 2.5, W)
			for k in 6:
				var d = Vector2.from_angle(k * TAU / 6.0)
				draw_line(d * 11.5, d * 14.0, L, 1.3)
		"it_pen":  # 관통 코어: 수정을 꿰뚫는 창
			_ipg([Vector2(0, -9), Vector2(6, 0), Vector2(0, 9), Vector2(-6, 0)], K)
			_ipg([Vector2(0, -7.5), Vector2(4.6, 0), Vector2(0, 7.5), Vector2(-4.6, 0)], col)
			draw_line(Vector2(-13, 8), Vector2(9, -5), Color("#c8ccd8"), 2.2)
			_ipg([Vector2(13, -7.5), Vector2(6, -6.5), Vector2(10, -1)], Color.WHITE)
			for k in 3:
				draw_circle(Vector2(-13, 8) + Vector2(-2, 1) * k, 0.9, Color(col, 0.6))
		"it_rage":  # 분노 엔진: 피스톤 + 불꽃
			var f3 = 1.0 + 0.2 * sin(tm * 14.0)
			_ipg([Vector2(-8, 2), Vector2(-9, -6), Vector2(-5, -3 - 5 * f3), Vector2(-2, -4), Vector2(0, -13 * f3), Vector2(3, -4), Vector2(6, -3 - 6 * f3), Vector2(9, -6), Vector2(8, 2)], col)
			draw_rect(Rect2(-8, 1, 16, 10), K)
			draw_rect(Rect2(-6.5, 2.5, 13, 7), Color("#5a5a6a"))
			draw_rect(Rect2(-2, 3.5 + 1.5 * sin(tm * 14.0), 4, 4), Color("#c8ccd8"))
		"it_rg":  # 재생 코어: 톱니 + 하트 맥박
			for k in 8:
				var d = Vector2.from_angle(k * TAU / 8.0 + tm)
				_ipg([d * 9.0 + d.orthogonal() * 2.2, d * 12.5, d * 9.0 - d.orthogonal() * 2.2], K)
			draw_circle(Vector2.ZERO, 10, K)
			draw_circle(Vector2.ZERO, 8.5, col)
			var hb = 1.0 + 0.12 * sin(tm * 8.0)
			draw_circle(Vector2(-2.4, -1.5) * hb, 2.6 * hb, Color.WHITE)
			draw_circle(Vector2(2.4, -1.5) * hb, 2.6 * hb, Color.WHITE)
			_ipg([Vector2(-4.8, -0.5) * hb, Vector2(4.8, -0.5) * hb, Vector2(0, 5) * hb], Color.WHITE)
		"it_xp":  # 학습 모듈: 책 + 위 화살표
			_ipg([Vector2(-11, -7), Vector2(0, -4), Vector2(11, -7), Vector2(11, 9), Vector2(0, 12), Vector2(-11, 9)], K)
			_ipg([Vector2(-9.5, -5.5), Vector2(-0.8, -3), Vector2(-0.8, 10), Vector2(-9.5, 7.5)], col)
			_ipg([Vector2(9.5, -5.5), Vector2(0.8, -3), Vector2(0.8, 10), Vector2(9.5, 7.5)], L)
			_ipg([Vector2(0, -14), Vector2(5, -8), Vector2(2, -8), Vector2(2, -4), Vector2(-2, -4), Vector2(-2, -8), Vector2(-5, -8)], Color("#ffe14a"))
		"it_lens":  # 확장 렌즈: 돋보기
			draw_line(Vector2(5, 5), Vector2(12, 12), Color("#8a6a3a"), 4.0)
			draw_circle(Vector2(-2, -2), 9.5, K)
			draw_circle(Vector2(-2, -2), 7.5, Color(col, 0.55))
			draw_arc(Vector2(-4, -4), 4.5, PI, PI * 1.5, 8, Color.WHITE, 1.8)
			draw_arc(Vector2(-2, -2), 7.5, 0, TAU, 20, L, 1.5, true)
		"it_cmd":  # 지휘 칩: 안테나 + 신호
			draw_rect(Rect2(-9, -2, 18, 13), K)
			draw_rect(Rect2(-7.5, -0.5, 15, 10), col)
			draw_line(Vector2(0, -2), Vector2(0, -9), Color("#c8ccd8"), 2.0)
			draw_circle(Vector2(0, -10), 2, Color("#ffe14a"))
			for k in 2:
				draw_arc(Vector2(0, -10), 5.0 + k * 4.0, PI * 1.2, PI * 1.8, 8, Color(L, 0.8 - k * 0.3), 1.5)
			draw_circle(Vector2(-3.5, 4.5), 1.5, Color.WHITE)
			draw_circle(Vector2(3.5, 4.5), 1.5, Color.WHITE)
		"it_gold":  # 금고: 금화 더미
			for q in [Vector2(-6, 6), Vector2(6, 6), Vector2(0, 0), Vector2(-3, -6), Vector2(4, -7)]:
				draw_circle(q, 5.5, Color("#a8781e"))
				draw_circle(q, 4.3, col)
				draw_circle(q + Vector2(-1.2, -1.2), 1.4, Color(1, 1, 1, 0.6))
		"it_shd":  # 보호막 발생기: 육각 방패 거품
			draw_circle(Vector2.ZERO, 12, Color(col, 0.18 + 0.08 * sin(tm * 4.0)))
			var hx = PackedVector2Array()
			for k in 6:
				hx.append(Vector2.from_angle(k * TAU / 6.0 + PI / 6.0) * 11.0)
			hx.append(hx[0])
			draw_polyline(hx, col, 2.0)
			draw_circle(Vector2.ZERO, 4.5, K)
			draw_circle(Vector2.ZERO, 3, L)
		"it_exe":  # 처형 칩: 해골
			draw_circle(Vector2(0, -2), 9, K)
			draw_circle(Vector2(0, -2), 7.5, Color("#e8e0d8"))
			draw_rect(Rect2(-4.5, 4, 9, 6), Color("#e8e0d8"))
			draw_circle(Vector2(-3, -2), 2.4, col)
			draw_circle(Vector2(3, -2), 2.4, col)
			for k in 3:
				draw_line(Vector2(-3 + k * 3, 5), Vector2(-3 + k * 3, 9.5), K, 1.0)
		"it_brs":  # 광전사 칩: 불타는 주먹
			var f4 = 1.0 + 0.2 * sin(tm * 12.0)
			_ipg([Vector2(-8, 0), Vector2(-6, -9 * f4), Vector2(-2, -4), Vector2(1, -12 * f4), Vector2(4, -5), Vector2(8, -9 * f4), Vector2(8, 0)], Color("#ffb04a"))
			draw_rect(Rect2(-8, -2, 16, 12), K)
			draw_rect(Rect2(-6.5, -0.5, 13, 9), col)
			for k in 3:
				draw_line(Vector2(-3 + k * 3.2, -0.5), Vector2(-3 + k * 3.2, 4), K, 1.2)
		"it_nano":  # 나노 치유제: 주사기
			draw_set_transform_matrix(bx * Transform2D(-0.75, Vector2.ONE * sc, 0.0, c))
			draw_rect(Rect2(-4, -10, 8, 15), K)
			draw_rect(Rect2(-3, -9, 6, 13), Color(col, 0.85))
			draw_rect(Rect2(-6, -12, 12, 2.5), Color("#c8ccd8"))
			draw_rect(Rect2(-1, -16, 2, 4), Color("#c8ccd8"))
			draw_line(Vector2(0, 5), Vector2(0, 12), Color("#e8ecf2"), 1.5)
			draw_set_transform_matrix(bx * Transform2D(0.0, Vector2.ONE * sc, 0.0, c))
		"it_iner":  # 관성 엔진: 자이로
			draw_arc(Vector2.ZERO, 11, 0, TAU, 28, K, 3.5, true)
			draw_arc(Vector2.ZERO, 11, tm * 4.0, tm * 4.0 + PI * 1.3, 18, col, 2.5, true)
			draw_set_transform_matrix(bx * Transform2D(tm * 2.0, Vector2(sc, sc * 0.45), 0.0, c))
			draw_arc(Vector2.ZERO, 8, 0, TAU, 20, L, 2.0, true)
			draw_set_transform_matrix(bx * Transform2D(0.0, Vector2.ONE * sc, 0.0, c))
			draw_circle(Vector2.ZERO, 3, W)
		"ac_heal":  # 수리 키트: 렌치 + 십자
			draw_rect(Rect2(-11, -7, 22, 16), K)
			draw_rect(Rect2(-9.5, -5.5, 19, 13), Color("#e8ecf2"))
			draw_rect(Rect2(-5, -11, 10, 4), K)
			draw_rect(Rect2(-1.8, -3, 3.6, 9), col)
			draw_rect(Rect2(-4.5, -0.3, 9, 3.6), col)
		"ac_emp":  # EMP: 구체 + 파동
			for k in 2:
				var rr = fmod(tm * 14.0 + k * 6.0, 12.0) + 4.0
				draw_arc(Vector2.ZERO, rr, 0, TAU, 20, Color(col, 1.0 - rr / 16.0), 1.6)
			draw_circle(Vector2.ZERO, 6, K)
			draw_circle(Vector2.ZERO, 4.5, col)
			_ipg([Vector2(1, -4), Vector2(-2.5, 0.5), Vector2(0, 0.5), Vector2(-1, 4), Vector2(2.5, -0.8), Vector2(0, -0.8)], Color.WHITE)
		"ac_blink":  # 순간 이동기: 소용돌이 문
			for k in 3:
				draw_arc(Vector2.ZERO, 11.0 - k * 3.5, tm * (3.0 + k) + k, tm * (3.0 + k) + k + PI * 1.4, 16, Color(col, 1.0 - k * 0.2), 2.2)
			draw_circle(Vector2.ZERO, 2.5, W)
		"ac_time":  # 시간 감속기: 모래시계
			_ipg([Vector2(-8, -12), Vector2(8, -12), Vector2(1.5, 0), Vector2(8, 12), Vector2(-8, 12), Vector2(-1.5, 0)], K)
			_ipg([Vector2(-6, -10.5), Vector2(6, -10.5), Vector2(0, -1.5)], Color(col, 0.35))
			var sand = 0.5 + 0.5 * sin(tm * 1.5)
			_ipg([Vector2(-6 * sand, 10.5), Vector2(6 * sand, 10.5), Vector2(0, 10.5 - 8.0 * sand)], col)
			draw_rect(Rect2(-9, -13.5, 18, 2.5), Color("#c9a23a"))
			draw_rect(Rect2(-9, 11, 18, 2.5), Color("#c9a23a"))
		"ac_proc":  # 프로세서: 금빛 칩 + 핀
			for k in 4:
				draw_line(Vector2(-12, -6 + k * 4), Vector2(12, -6 + k * 4), Color("#8a6a1a"), 1.5)
				draw_line(Vector2(-6 + k * 4, -12), Vector2(-6 + k * 4, 12), Color("#8a6a1a"), 1.5)
			draw_rect(Rect2(-9, -9, 18, 18), K)
			draw_rect(Rect2(-7.5, -7.5, 15, 15), col)
			draw_rect(Rect2(-4, -4, 8, 8), Color(L, 0.6 + 0.4 * sin(tm * 4.0)))
		"ac_bomb":  # 궤도 폭격: 위성 + 빔
			draw_line(Vector2(0, -2), Vector2(0, 13), Color(col, 0.5 + 0.4 * sin(tm * 10.0)), 3.0)
			draw_rect(Rect2(-12, -9, 7, 5), Color("#5a8ad8"))
			draw_rect(Rect2(5, -9, 7, 5), Color("#5a8ad8"))
			draw_circle(Vector2(0, -6.5), 5, K)
			draw_circle(Vector2(0, -6.5), 3.5, Color("#c8ccd8"))
			draw_circle(Vector2(0, 13), 3, col)
		_:
			draw_circle(Vector2.ZERO, 10, col)
	draw_set_transform_matrix(bx)

func _draw_search_icon(c: Vector2) -> void:
	draw_arc(c + Vector2(-2, -2), 8, 0, TAU, 16, Color("#c9a255"), 2.5)
	draw_line(c + Vector2(4, 4), c + Vector2(10, 10), Color("#c9a255"), 3.0)

# 롤 상점 아이콘 칸 (네모 틀 + 단계 테두리)
func item_tile(r: Rect2, id: String, lv: int, sel: bool, dim: bool) -> void:
	var it: Dictionary = D.ITEMS[id]
	var col = Color(it.col)
	var tc: Color = {"mat": Color(1, 1, 1, 0.25), "comp": Color("#c8d0dc"), "core": Color("#ffcc55"), "acomp": Color("#9ae8ff"), "act": Color("#5af0ff"), "rmat": Color("#ff9a6a"), "rcore": Color("#ff7a3a")}.get(str(it.get("t", "")), Color(1, 1, 1, 0.2))
	lv = 0
	box(r.grow(2.0), Color("#05080c"), Color("#ffe9a0") if sel else tc, 3.0 if sel else (2.0 if lv > 0 else 1.0), 6.0)
	var tt: String = str(it.get("t", ""))
	var tm2: float = Time.get_ticks_msec() * 0.001
	if (tt == "core" or tt == "rcore") and not sel:
		# 코어: 빛 한 줄기가 테두리를 한 바퀴 훑어요 · 전용 코어는 로봇 색
		var sc2: Color = Color("#ffe9a0") if tt == "core" else (Color(D.CHARS[it.only].col) if it.has("only") and D.CHARS.has(it.only) else Color("#ff7a3a"))
		if tt == "rcore":
			box(r.grow(2.0), Color(0, 0, 0, 0), Color(sc2, 0.75), 1.6, 6.0)
		var rg2: Rect2 = r.grow(2.0)
		var per: float = (rg2.size.x + rg2.size.y) * 2.0
		var ph: float = fmod(tm2 * 0.45 + float(id.hash() % 100) * 0.01, 1.0) * per
		for k in 6:
			var d0: float = fmod(ph - k * 3.0 + per, per)
			var pt: Vector2
			if d0 < rg2.size.x:
				pt = rg2.position + Vector2(d0, 0)
			elif d0 < rg2.size.x + rg2.size.y:
				pt = rg2.position + Vector2(rg2.size.x, d0 - rg2.size.x)
			elif d0 < rg2.size.x * 2.0 + rg2.size.y:
				pt = rg2.end - Vector2(d0 - rg2.size.x - rg2.size.y, 0)
			else:
				pt = Vector2(rg2.position.x, rg2.end.y - (d0 - rg2.size.x * 2.0 - rg2.size.y))
			draw_circle(pt, 2.4 - k * 0.3, Color(sc2, 0.9 - k * 0.14))
	if tt == "myth" and not sel:
		var hh: float = fmod(Time.get_ticks_msec() * 0.0003, 1.0)
		var rg: Rect2 = r.grow(2.0)
		var pts = [rg.position, Vector2(rg.end.x, rg.position.y), rg.end, Vector2(rg.position.x, rg.end.y), rg.position]
		for k in 4:
			draw_line(pts[k], pts[k + 1], Color.from_hsv(fmod(hh + k * 0.25, 1.0), 0.6, 1.0), 2.2)
	box(r, Color(col.darkened(0.82), 1.0), Color(0, 0, 0, 0), 0.0, 5.0)
	draw_rect(Rect2(r.position + Vector2(3, 3), Vector2(r.size.x - 6, r.size.y * 0.45)), Color(col, 0.08))
	item_icon(r.get_center(), id, r.size.x / 30.0)
	if dim:
		box(r, Color(0, 0, 0, 0.5), Color(0, 0, 0, 0), 0.0, 5.0)
	# 방금 산 코어 이상: 칸에서 빛이 터져요
	var bq: float = Time.get_ticks_msec() * 0.001 - buy_fx_t
	if buy_fx_id == id and bq < 0.7 and tt in ["core", "rcore", "myth", "act"]:
		var e2: float = bq / 0.7
		var bc: Color = col.lightened(0.3)
		draw_circle(r.get_center(), r.size.x * (0.3 + 0.9 * e2), Color(bc, 0.45 * (1.0 - e2)))
		draw_arc(r.get_center(), r.size.x * (0.4 + 1.1 * e2), 0, TAU, 28, Color(1, 1, 1, 0.8 * (1.0 - e2)), 2.5, true)
		for k in 8:
			var ang: float = k * TAU / 8.0 + 0.3
			var sp: Vector2 = r.get_center() + Vector2.from_angle(ang) * r.size.x * (0.35 + 0.9 * e2)
			draw_line(sp, sp + Vector2.from_angle(ang) * 7.0 * (1.0 - e2), Color(bc.lightened(0.4), 1.0 - e2), 2.0)
	if lv > 0:
		for k in lv:
			var dc = Vector2(r.position.x + 9 + k * 9, r.end.y - 8)
			_ipg([dc + Vector2(0, -3.5), dc + Vector2(3.5, 0), dc + Vector2(0, 3.5), dc + Vector2(-3.5, 0)], tc)
# ═════════ 로봇 상세 (게임 스킬 툴팁처럼) ═════════
func _char_detail(r: Rect2, id: String, t: float) -> void:
	var C: Dictionary = D.CHARS[id]
	var col = Color(C.col)
	box(r, Color(0.05, 0.07, 0.1, 0.9), Color(col, 0.45), 1.5, 14.0)
	# 왼쪽: 기본 능력치 · 특화 · 팁
	var lx = r.position.x + 20.0
	var lw = 250.0
	var dt: Array = D.DMG_TYPE[id]
	tx(C.n, Vector2(lx, r.position.y + 36), 26, Color.WHITE)
	var nw: float = F().get_string_size(C.n, HORIZONTAL_ALIGNMENT_LEFT, -1, 26).x
	var chip = Rect2(lx + nw + 10, r.position.y + 16, 52, 24)
	box(chip, Color(Color(dt[1]), 0.18), Color(dt[1]), 1.5, 8.0)
	txc(dt[0], chip.get_center().x, chip.get_center().y + 5, 13, Color(dt[1]), F())
	tx(C.role, Vector2(lx, r.position.y + 58), 13, col)
	var A: Dictionary = C.atk
	var rows = [["체력", str(int(C.hp)), Color("#4cd06a"), "hp"], ["방어", str(int(C.armor)), Color("#c8ccd8"), "armor"], ["이동 속도", str(int(C.sp)), Color("#5ad8ff"), "spd"]]
	if A.k != "none":
		rows.append(["사거리", str(int(A.rng)), Color("#ffd76a"), "crit"])
	var y = r.position.y + 88.0
	for q in rows:
		_stat_icon(Vector2(lx + 7, y - 5), q[3], q[2])
		tx(q[0], Vector2(lx + 20, y), 13, Color(1, 1, 1, 0.65))
		tx(q[1], Vector2(lx + 120, y), 14, Color.WHITE)
		y += 20.0
	y += 8.0
	var effn = {"ad": "공격력", "ap": "마법력", "aspd": "공격 속도", "crit": "치명타", "critd": "치명 피해", "spd": "이동 속도", "hp": "체력", "armor": "방어", "dodge": "회피", "regen": "체력 재생", "cd": "쿨타임 감소", "area": "범위", "onhit": "적중 효과", "weapon": "무기", "rage": "분쇄", "apen": "마법 관통"}
	tx("★ 특화 능력", Vector2(lx, y), 13, Color("#ffd76a"))
	y += 4.0
	var el: Array = (C.eff as Array).map(func(k): return effn.get(k, k))
	_rich(lx, y + 14.0, lw, " · ".join(el), 12, Color("#ffe9a0"))
	var wy = y + 44.0
	tx("사용 무기", Vector2(lx, wy), 13, Color("#9ae8ff"))
	var wl: Array = D.WPN[id]
	for i in wl.size():
		var wc = Vector2(lx + 82 + i * 34, wy - 5)
		draw_circle(wc, 15, Color(1, 1, 1, 0.06))
		draw_set_transform_matrix(bx * Transform2D(0.0, Vector2.ONE * 0.22, 0.0, wc))
		_wicon(Vector2.ZERO, wl[i], Color(D.WEAPONS[wl[i]].col))
		draw_set_transform_matrix(bx)
	tx("TIP", Vector2(lx, r.end.y - 18), 12, col)
	_rich(lx + 32, r.end.y - 18, lw - 30, C.tip, 12, Color(1, 1, 1, 0.75))
	# 오른쪽: 스킬 목록
	var sx = r.position.x + 300.0
	draw_line(Vector2(sx - 18, r.position.y + 16), Vector2(sx - 18, r.end.y - 16), Color(1, 1, 1, 0.08), 1.0)
	var sw = r.end.x - sx - 20.0
	var ab: Array = D.ABIL[id]
	# 설명 길이에 맞춰 칸 높이를 정해요 (넘치면 글자를 줄여요)
	var dsz: int = 13
	var hs: Array = []
	var tot: float = 0.0
	while true:
		hs.clear()
		tot = 0.0
		for a0 in ab:
			var hh: float = 34.0 + _rich(0, 0, sw - 56, a0[2], dsz, Color.WHITE, true)
			hs.append(hh)
			tot += hh
		if tot <= r.size.y - 24.0 or dsz <= 10:
			break
		dsz -= 1
	var extra: float = maxf(0.0, (r.size.y - 24.0 - tot) / ab.size())
	var ay = r.position.y + 12.0
	for i in ab.size():
		var a: Array = ab[i]
		if i > 0:
			ay += hs[i - 1] + extra
		var tag: String = a[0]
		var tc: Color = {"P": Color("#ffd76a"), "A": Color("#ff9a4a"), "W": Color("#5ad8ff"), "U": Color("#c08cff")}[tag]
		var ic = Vector2(sx + 22, ay + 24)
		draw_circle(ic, 22, Color(tc, 0.14))
		draw_arc(ic, 22, 0, TAU, 32, tc, 2.0, true)
		_abil_icon(ic, id, i, tc, t)
		tx(a[1], Vector2(sx + 56, ay + 20), 17, Color.WHITE)
		var nw2: float = F().get_string_size(a[1], HORIZONTAL_ALIGNMENT_LEFT, -1, 17).x
		var tl: String = {"P": "패시브", "A": "평타", "W": "기본 무기", "U": "증강"}[tag]
		tx(tl, Vector2(sx + 64 + nw2, ay + 19), 12, tc)
		_rich(sx + 56, ay + 40, sw - 56, a[2], dsz, Color(1, 1, 1, 0.78))

# 스킬 아이콘 (로봇마다 · 순서대로)
func _abil_icon(c: Vector2, id: String, i: int, col: Color, t: float) -> void:
	var k: String = id + str(i)
	match k:
		"guard0":
			for q in 3:
				draw_arc(c, 6.0 + q * 4.0, t * 4.0 + q, t * 4.0 + q + 3.6, 12, col, 2.0, true)
		"guard1":
			draw_arc(c, 13, -1.0, 1.0, 14, col, 3.0, true)
			draw_line(c + Vector2(-8, 8), c + Vector2(10, -10), Color.WHITE, 2.0)
		"guard2", "snipe0":
			if k == "snipe0":
				draw_arc(c, 11, 0, TAU, 24, col, 2.0, true)
				draw_circle(c, 2.5, col)
				for q in 4:
					var d = Vector2.from_angle(q * PI / 2.0)
					draw_line(c + d * 7.0, c + d * 15.0, col, 1.5)
			else:
				for q in 3:
					var d = Vector2.from_angle(t * 3.0 + q * TAU / 3.0)
					draw_colored_polygon(PackedVector2Array([c + d * 14.0, c + d.rotated(0.4) * 6.0, c + d.rotated(-0.4) * 6.0]), col)
		"snipe1":
			draw_rect(Rect2(c + Vector2(-12, -3), Vector2(20, 6)), col)
			draw_rect(Rect2(c + Vector2(-4, 3), Vector2(5, 8)), col)
			draw_circle(c + Vector2(13, 0), 2.5, Color.WHITE)
		"runner0":
			for q in 3:
				draw_colored_polygon(PackedVector2Array([c + Vector2(-12 + q * 7, -8), c + Vector2(-4 + q * 7, 0), c + Vector2(-12 + q * 7, 8)]), Color(col, 0.4 + q * 0.3))
		"runner1":
			draw_circle(c + Vector2(4, -2), 5, col)
			draw_line(c + Vector2(4, -2), c + Vector2(-10, 8), Color(col, 0.5), 3.0)
			draw_arc(c + Vector2(4, -2), 9, 0, TAU, 16, Color(1, 1, 1, 0.5), 1.0, true)
		"runner2":
			for q in 3:
				draw_circle(c + Vector2(-10 + q * 8, 4 - q * 3), 3.0 + q, Color("#ff8a3a", 0.5 + q * 0.2))
		"miner0":
			draw_colored_polygon(PackedVector2Array([c + Vector2(-12, 8), c + Vector2(-4, -8), c + Vector2(4, 0), c + Vector2(12, 8)]), col)
			draw_colored_polygon(PackedVector2Array([c + Vector2(-4, -8), c + Vector2(0, -12), c + Vector2(4, -6)]), Color.WHITE)
		"miner1":
			for q in 5:
				var d = Vector2.from_angle(-0.6 + q * 0.3)
				draw_colored_polygon(PackedVector2Array([c + d * 14.0, c + d * 6.0 + d.orthogonal() * 2.0, c + d * 6.0 - d.orthogonal() * 2.0]), col)
		"miner2":
			draw_circle(c, 6, col)
			draw_arc(c, 12, 0, TAU, 20, Color(col, 0.6), 2.0, true)
		"medic0":
			draw_rect(Rect2(c + Vector2(-3, -10), Vector2(6, 20)), col)
			draw_rect(Rect2(c + Vector2(-10, -3), Vector2(20, 6)), col)
		"medic1":
			draw_circle(c, 4, col)
			draw_arc(c, 9, 0, TAU, 20, Color(col, 0.8), 2.0, true)
			draw_arc(c, 14, 0, TAU, 24, Color(col, 0.45), 1.5, true)
		_:
			draw_circle(c, 6, col)

# 색이 섞인 문장 (스킬 계수 · 피해 유형 · 숫자 강조) · 띄어쓰기에서 줄바꿈
func _rich(x: float, y: float, w: float, s: String, sz: int, base: Color, dry := false) -> float:
	var toks: Array = []
	var re = RegEx.create_from_string("\\{(ad|ap):(\\d+)\\}|\\{hp\\}|\\{ehp\\}|\\[(물리|마법|혼합)\\]|\\S+")
	for m in re.search_all(s):
		var g: String = m.get_string()
		if g.begins_with("{ad:"):
			toks.append(["(+" + m.get_string(2) + "% 공격력)", Color("#ff9a4a"), F()])
		elif g.begins_with("{ap:"):
			toks.append(["(+" + m.get_string(2) + "% 마법력)", Color("#c08cff"), F()])
		elif g == "{hp}":
			toks.append(["(+최대 체력 비례)", Color("#4cd06a"), F()])
		elif g == "{ehp}":
			toks.append(["(+적 최대 체력의 15%)", Color("#ff7a8a"), F()])
		elif g.begins_with("["):
			var tp = m.get_string(3)
			toks.append([tp, {"물리": Color("#ff9a4a"), "마법": Color("#c08cff"), "혼합": Color("#e0a0ff")}[tp], F()])
		elif g.length() > 0 and "0123456789".contains(g[0]):
			toks.append([g, Color.WHITE, F()])
		else:
			toks.append([g, base, FM()])
	var sp: float = FM().get_string_size(" ", HORIZONTAL_ALIGNMENT_LEFT, -1, sz).x
	var cx = x
	var cy = y
	var lh = sz * 1.45
	for tk in toks:
		var tw: float = (tk[2] as Font).get_string_size(tk[0], HORIZONTAL_ALIGNMENT_LEFT, -1, sz).x
		if cx > x and cx + tw > x + w:
			cx = x
			cy += lh
		if not dry:
			draw_string(tk[2], Vector2(cx, cy), tk[0], HORIZONTAL_ALIGNMENT_LEFT, -1, sz, tk[1])
		cx += tw + sp
	return cy - y + lh

# ═════════ 인트로 (소로마 게임즈 로고 → 크로마 타이틀) ═════════
const INTRO_LOGO = 2.4
func _intro(vs: Vector2) -> void:
	var t = Time.get_ticks_msec() * 0.001 - intro_t0
	if intro_fake >= 0.0:
		t = intro_fake
	btns.append([Rect2(Vector2.ZERO, vs), "intro_next"])
	draw_rect(Rect2(Vector2.ZERO, vs), Color("#030408"))
	if t < INTRO_LOGO:
		_intro_logo(vs, t)
		return
	_intro_title(vs, t - INTRO_LOGO, (t + 50.0) if intro_fake >= 0.0 else Time.get_ticks_msec() * 0.001)

func _intro_logo(vs: Vector2, t: float) -> void:
	var a = clampf(t / 0.5, 0.0, 1.0) * clampf((INTRO_LOGO - t) / 0.45, 0.0, 1.0)
	for L in 10:
		draw_circle(vs / 2.0 + Vector2(0, -40), 220.0 - L * 20.0, Color(0.35, 0.94, 1.0, 0.006 * a))
	draw_set_transform_matrix(bx * Transform2D(0.0, Vector2(1.9, 1.9), 0.0, vs / 2.0 + Vector2(0, -70)))
	var c = Vector2.ZERO
	# 산(kro) + 바다(ma) 문양
	var pr = clampf(t / 1.1, 0.0, 1.0)
	var mt = PackedVector2Array([c + Vector2(-46, 18), c + Vector2(-14, -34), c + Vector2(4, -10), c + Vector2(16, -24), c + Vector2(46, 18)])
	draw_colored_polygon(mt, Color(0.35, 0.94, 1.0, 0.16 * a))
	var n = int(1 + pr * 4.0)
	draw_polyline(mt.slice(0, mini(5, n + 1)), Color(0.35, 0.94, 1.0, a), 4.0, true)
	var wv = PackedVector2Array()
	for k in int(40 * pr) + 2:
		var x = -70.0 + k * 3.5
		wv.append(c + Vector2(x, 34 + sin(x * 0.12 + t * 4.0) * 5.0))
	draw_polyline(wv, Color(1.0, 0.35, 0.85, a), 4.0, true)
	draw_set_transform_matrix(bx)
	var g = Color(1, 1, 1, a)
	var sp = clampf((t - 0.5) / 0.6, 0.0, 1.0)
	txc("SOROMA GAMES", vs.x / 2.0, vs.y / 2.0 + 60, 40, Color(1, 1, 1, a * sp), FT())
	txc("소로마 게임즈", vs.x / 2.0, vs.y / 2.0 + 94, 16, Color(1, 1, 1, 0.55 * a * sp), F())

func _intro_title(vs: Vector2, t: float, tm: float) -> void:
	var fade = clampf(t / 0.6, 0.0, 1.0)
	# 별 · 성운
	for i in 180:
		var x = fposmod(i * 97.0 - tm * (3.0 + i % 4), vs.x)
		var y = fposmod(i * 211.0, vs.y)
		draw_circle(Vector2(x, y), 0.8 + (i % 3) * 0.5, Color(1, 1, 1, (0.2 + 0.5 * absf(sin(tm * 1.3 + i))) * fade))
	# 부드러운 성운 (겹겹이 옅은 원)
	for k in 4:
		var nc = Vector2(vs.x * (0.18 + 0.22 * k), vs.y * (0.28 + 0.12 * sin(k * 2.0 + tm * 0.1)))
		var ncol: Color = Color("#5af0ff") if k % 2 == 0 else Color("#ff5ad8")
		for L in 14:
			draw_circle(nc, (260.0 - L * 17.0) * (1.0 + 0.05 * sin(tm * 0.4 + k)), Color(ncol, 0.006 * fade))
	# 크로마 행성 (아래쪽 지평선)
	var pc = Vector2(vs.x / 2.0, vs.y + vs.x * 0.62)
	var pr = vs.x * 0.78
	draw_circle(pc, pr + 40.0, Color(0.35, 0.94, 1.0, 0.05 * fade))
	draw_circle(pc, pr + 14.0, Color(0.35, 0.94, 1.0, 0.1 * fade))
	draw_circle(pc, pr, Color(0.06, 0.12, 0.14, fade))
	draw_arc(pc, pr, PI * 1.25, PI * 1.75, 120, Color(0.35, 0.94, 1.0, 0.55 * fade), 3.0, true)
	for k in 26:
		var ang = PI * 1.28 + k * (PI * 0.44 / 25.0)
		var base = pc + Vector2.from_angle(ang) * pr
		var up = Vector2.from_angle(ang)
		var h = 14.0 + float((k * 37) % 23)
		var gl = 0.5 + 0.5 * sin(tm * 2.0 + k)
		var cc: Color = Color("#5af0ff") if k % 3 else Color("#ff5ad8")
		draw_colored_polygon(PackedVector2Array([base - up.orthogonal() * 5.0, base + up * h, base + up.orthogonal() * 5.0]), Color(cc, (0.35 + 0.4 * gl) * fade))
	# 타이틀 뒤 은은한 빛
	for L in 12:
		draw_circle(Vector2(vs.x / 2.0, vs.y * 0.33), 300.0 - L * 22.0, Color(0.35, 0.94, 1.0, 0.007 * clampf((t - 0.5) / 1.0, 0.0, 1.0)))
	# 로봇 편대가 날아들어요
	var order: Array = D.CHAR_ORDER
	for i in order.size():
		var q = clampf((t - 0.2 - i * 0.12) / 1.3, 0.0, 1.0)
		var e = 1.0 - pow(1.0 - q, 3.0)
		var mi: float = i - (order.size() - 1) / 2.0
		var tgt = Vector2(vs.x / 2.0 + mi * 120.0, vs.y * 0.68 + absf(mi) * 16.0)
		var st = Vector2(vs.x / 2.0 + mi * 420.0, vs.y + 120.0)
		var pp = st.lerp(tgt, e) + Vector2(0, sin(tm * 2.0 + i) * 5.0 * e)
		if q > 0.0:
			for k in 4:
				draw_line(pp + Vector2(0, 20 + k * 9), pp + Vector2(0, 30 + k * 9), Color(Color(D.CHARS[order[i]].col), 0.35 * (1.0 - k * 0.22)), 3.0)
			bot_art(pp, order[i], -PI / 2.0, 2.0, Color(D.CHARS[order[i]].col))
	# 타이틀 글자가 하나씩 떨어져요
	var word = "KROMA"
	var fs = 128
	var total = FT().get_string_size(word, HORIZONTAL_ALIGNMENT_LEFT, -1, fs).x
	var x0 = vs.x / 2.0 - total / 2.0
	var ty = vs.y * 0.36
	var glow = Color(0.35, 0.94, 1.0, 0.0)
	for i in word.length():
		var ch = word[i]
		var cw = FT().get_string_size(ch, HORIZONTAL_ALIGNMENT_LEFT, -1, fs).x
		var q = clampf((t - 0.5 - i * 0.12) / 0.45, 0.0, 1.0)
		if q <= 0.0:
			x0 += cw
			continue
		var bounce = 1.0 - pow(1.0 - q, 3.0)
		var yy = ty - (1.0 - bounce) * 120.0 + (sin(q * PI) * 8.0 if q < 1.0 else 0.0)
		for g in 3:
			draw_string(FT(), Vector2(x0, yy) + Vector2.from_angle(tm * 2.0 + g * 2.1) * 3.0, ch, HORIZONTAL_ALIGNMENT_LEFT, -1, fs, Color(Color("#5af0ff") if g != 1 else Color("#ff5ad8"), 0.22 * q))
		draw_string(FT(), Vector2(x0, yy), ch, HORIZONTAL_ALIGNMENT_LEFT, -1, fs, Color(0.92, 0.97, 1.0, q))
		x0 += cw
	# 물결 · 부제
	var wq = clampf((t - 1.2) / 0.8, 0.0, 1.0)
	if wq > 0.0:
		var pts = PackedVector2Array()
		var wl = 640.0 * wq
		for k in int(wl / 8.0) + 1:
			var x = vs.x / 2.0 - wl / 2.0 + k * 8.0
			pts.append(Vector2(x, ty + 34 + sin(x * 0.03 + tm * 3.0) * 7.0))
		if pts.size() > 1:
			draw_polyline(pts, Color("#5ab0ff"), 3.0, true)
	# 시작 안내
	if t > 2.0:
		var bl = 0.45 + 0.55 * absf(sin(tm * 2.4))
		txc("화면을 눌러 시작" if touch_ui else "아무 키나 눌러 시작", vs.x / 2.0, vs.y - 54, 22, Color(1, 1, 1, bl * clampf((t - 2.0) * 2.0, 0.0, 1.0)), F())
	txc("Soroma Games" + ("  ·  버전 " + app_ver if app_ver != "" else ""), vs.x / 2.0, vs.y - 20, 12, Color(1, 1, 1, 0.35 * fade))


# ═════════ 스킨 미리보기: 진짜 게임을 작게 돌려서 보여 줘요 (자동 조종 · 무적 · 저장 안 함) ═════════
func _demo_show(ar: Rect2, ch: String, skid: String) -> void:
	var key: String = ch + "|" + skid + "|" + str(evo_prev)
	var px: Vector2i = Vector2i(int(ar.size.x * 1.25), int(ar.size.y * 1.25))
	if demo_m == null or demo_key != key or demo_sv.size != px:
		_demo_make(ch, skid, px)
		demo_key = key
	demo_seen = Engine.get_process_frames()
	draw_texture_rect(demo_sv.get_texture(), ar, false)
	var fd: float = maxf(1.0 - demo_t / 0.35, (demo_t - DEMO_LEN + 0.35) / 0.35)
	if fd > 0.0:
		draw_rect(ar, Color(0, 0, 0, clampf(fd, 0.0, 1.0)))
	box(ar, Color(0, 0, 0, 0), Color(1, 1, 1, 0.08), 1.0, 10.0)

func _demo_make(ch: String, skid: String, px: Vector2i) -> void:
	_demo_free()
	demo_sv = SubViewport.new()
	demo_sv.size = px
	demo_sv.disable_3d = true
	demo_sv.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	add_child(demo_sv)
	var m = load("res://scenes/main.tscn").instantiate()
	m.demo = true
	m.REC = REC.duplicate(true)
	demo_sv.add_child(m)
	m.theme_id = theme_id
	m.LS = LS.duplicate(true)
	m.mode_min = 20
	m.gfx = gfx
	demo_m = m
	demo_ch = ch
	demo_sk = skid
	_demo_reset()

# 처음부터 다시 (영상처럼 매번 똑같이 흘러가요)
func _demo_reset() -> void:
	var m = demo_m
	m.rng.seed = 11
	seed(11)
	m.start(demo_ch)
	m.skin_id = "" if demo_sk == "base" else demo_sk
	m.T = 40.0
	if str(_skin_of(demo_sk).get("g", "")) == "leg" and not evo_prev:
		m.P.evo = true
	m.cam_base = float(demo_sv.size.x) / 520.0
	m.cam.zoom = Vector2(m.cam_base, m.cam_base)
	m.cam.position = Vector2.ZERO
	m.next_elite = 1e9
	m.msg_t = 0.0
	demo_t = 0.0
	demo_one = 0
	m.P.p = Vector2(-110, 0)
	m.mine_t = 1e9
	m.pack_t = 1e9

func _demo_free() -> void:
	if demo_sv != null:
		demo_sv.queue_free()
	demo_sv = null
	demo_m = null
	demo_key = ""

# 흐름: 걸어 들어옴 → 서서 한 마리씩 처치 → 패시브 보여 주기 → 걸어서 한 바퀴 → 반복
func _demo_tick(dt: float) -> void:
	if demo_m == null:
		return
	if Engine.get_process_frames() - demo_seen > 2:
		_demo_free()
		return
	var m = demo_m
	dt = minf(dt, 1.0 / 30.0)
	var t0: float = demo_t
	demo_t += dt
	if demo_t >= DEMO_LEN:
		_demo_reset()
		return
	var at := func(x: float) -> bool: return t0 < x and demo_t >= x
	var tg: Vector2 = Vector2.ZERO
	var walk := false
	# 패시브는 보여 줄 때까지 잠가 둬요
	if demo_t < 7.0:
		m.P.tur_cd = 99.0
		m.P.hole_cd = 99.0
		m.hole_t = 99.0
		m.P.rage = 0
	if demo_t < 1.6:
		tg = Vector2(-110, 0).lerp(Vector2.ZERO, demo_t / 1.6)
		walk = true
	elif demo_t < 7.0:
		# 한 마리씩: 지난 놈이 죽으면 다음 놈 (최대 3마리)
		if m.E.is_empty() and demo_one < 3 and demo_t > 1.8:
			var a: float = [-0.4, 2.6, 1.2][demo_one]
			demo_one += 1
			m.E.append(m._mk_enemy("grunt", Vector2.from_angle(a) * 210.0))
	elif demo_t < 11.6:
		if at.call(7.0):
			match demo_ch:
				"guard":
					_demo_cluster(5, 90.0)
					m.P.rage = int(m.ST.rage_need) - 1
				"shadow":
					_demo_cluster(5, 170.0)
				"medic":
					m.PK.append({"k": "pack", "p": Vector2(90, 0), "t": 0.0})
					_demo_cluster(4, 150.0)
				"eng":
					m.P.tur_cd = 0.0
					_demo_cluster(5, 200.0)
				"grav":
					m.P.hole_cd = 0.0
					m.hole_t = 0.0
					_demo_cluster(6, 190.0)
				"miner":
					m.PK.append({"k": "mine", "p": Vector2(0, 0), "t": 0.0, "prog": 0.0, "jack": false})
					_demo_cluster(5, 170.0)
				_:
					_demo_cluster(5, 180.0)
		if demo_ch == "guard" and (at.call(7.7) or at.call(9.6)):
			# 분쇄: 실제 게임과 같은 회오리
			m.P.rage = 0
			m.lg_sk_ms = Time.get_ticks_msec()
			m._whirl()
		if demo_ch == "eng" and at.call(9.0):
			m.P.tur_cd = 0.0
		if demo_ch == "eng":
			# 포탑이 발밑에 서니까, 세운 뒤 옆으로 비켜서 보이게
			tg = Vector2(80, -20) if demo_t < 9.0 else Vector2(-60, 40)
			walk = demo_t > 7.3
		if demo_ch == "medic" and demo_t < 9.0:
			tg = Vector2(90, 0)
			walk = demo_t > 7.4
		if demo_ch == "runner":
			tg = Vector2(sin((demo_t - 7.0) * 1.6) * 110.0, (1.0 - cos((demo_t - 7.0) * 1.6)) * 60.0 - 60.0)
			walk = true
	else:
		# 마무리: 한 바퀴 걸어요
		var q: float = (demo_t - 11.6) / 2.4
		tg = Vector2(sin(q * TAU) * 90.0, (1.0 - cos(q * TAU)) * 40.0 - 40.0)
		walk = true
	var dv: Vector2 = tg - (m.P.p as Vector2)
	demo_mv = dv / maxf(dv.length(), 1.0) * clampf(dv.length() / 24.0, 0.0, 1.0) if (walk or dv.length() > 20.0) and dv.length() > 3.0 else Vector2.ZERO
	m.demo_mv = demo_mv
	m.cards = []
	m.pend = 0
	m.paused = false
	m.shop_open = false
	m.spawn_acc = 0.0
	m.step(dt)
	m.P.hp = m.P.mh
	m.cam.position = Vector2.ZERO

func _demo_cluster(n: int, rad: float) -> void:
	var m = demo_m
	for k in n:
		var a: float = -0.6 + k * 0.5
		m.E.append(m._mk_enemy("grunt", Vector2.from_angle(a) * (rad + (k % 2) * 30.0)))


# ═════════ 가입 선물: 로봇을 고르면 그 로봇 스킨 하나 (걸작 80% · 크로 20%) · 계정당 한 번 ═════════
func _gift_pool(ch: String, tier: String) -> Array:
	var out: Array = []
	for k in D.SKIN_ORDER:
		if D.SKINS[k].g == tier and not owns_skin(k, ch) and str(D.SKINS[k].get("only", ch)) == ch:
			out.append(k)
	return out

func _gift_open(ch: String) -> void:
	if bool(REC.get("gift", false)) or not D.CHARS.has(ch):
		return
	var tier: String = "star" if randf() < 0.8 else "kro"
	var pool: Array = _gift_pool(ch, tier)
	if pool.is_empty():
		tier = "kro" if tier == "star" else "star"
		pool = _gift_pool(ch, tier)
	REC.gift = true
	if pool.is_empty():
		REC.cry = int(REC.get("cry", 0)) + 1500
		gift_res = {"k": "cry", "ch": ch, "id": "", "n": "크로마 결정 1500", "tier": "선물", "c": "#5af0ff", "sub": "스킨을 다 가지고 있어서 결정으로 줬어요"}
	else:
		var id: String = pool[randi() % pool.size()]
		REC.own_skin.append(id + "@" + ch)
		gift_res = {"ch": ch, "k": "skin", "id": id, "n": D.SKINS[id].n, "tier": D.CHARS[ch].n + " · " + D.SKIN_TIER[tier][0] + " 스킨", "c": D.SKIN_TIER[tier][1], "sub": "가입 선물!", "dup": false}
	gift_t = Time.get_ticks_msec() * 0.001
	_save_rec()
	if acc != null:
		acc.push(true)
	_sfx("lg_whoosh", -8.0)

func _gift_draw(vs: Vector2, t: float) -> void:
	btns.append([Rect2(Vector2.ZERO, vs), "gift_block"])
	draw_rect(Rect2(Vector2.ZERO, vs), Color(0.01, 0.02, 0.05, 0.88))
	var c = Vector2(vs.x / 2.0, vs.y / 2.0 - 40)
	var gold := Color("#ffd23a")
	if gift_res.is_empty():
		# 로봇 고르기
		txc("가입 선물!", c.x, 96, 40, gold, FT())
		txc("로봇을 하나 고르면 그 로봇의 스킨을 하나 줘요", c.x, 136, 17, Color.WHITE, F())
		txc("걸작 80% · 크로 20% · 무엇이 나올지는 열어 봐야 알아요", c.x, 162, 14, Color(1, 1, 1, 0.55), FM())
		var n: int = D.CHAR_ORDER.size()
		var cols: int = 5 if vs.x > 900 else 3
		var tw: float = 150.0
		var th: float = 168.0
		var rows: int = int(ceil(float(n) / cols))
		var x0: float = c.x - (cols * tw + (cols - 1) * 14.0) / 2.0
		var y0: float = 196.0
		for i in n:
			var ch: String = D.CHAR_ORDER[i]
			var cn: int = mini(cols, n - int(i / cols) * cols)
			var xr: float = c.x - (cn * tw + (cn - 1) * 14.0) / 2.0
			var r = Rect2(xr + (i % cols) * (tw + 14.0), y0 + int(i / cols) * (th + 14.0), tw, th)
			var hov: bool = r.has_point(get_viewport().get_mouse_position()) and not touch_ui
			var col := Color(D.CHARS[ch].col)
			box(r, Color(col, 0.16 if hov else 0.08), Color(col, 0.9 if hov else 0.4), 2.0, 12.0)
			bot_art(r.get_center() + Vector2(0, -14), ch, -PI / 2.0 + (sin(t * 2.0) * 0.3 if hov else 0.0), 2.6, col, 1, {})
			txc(D.CHARS[ch].n, r.get_center().x, r.end.y - 16, 16, Color.WHITE, FT())
			btns.append([r, "gift_ch_" + ch])
		return
	# 상자 열기 → 카드
	var bt: float = Time.get_ticks_msec() * 0.001 - gift_t
	var tc: Color = Color(gift_res.c)
	if bt < 1.0:
		var w: float = bt
		var sh: Vector2 = Vector2(sin(bt * 60.0), cos(bt * 47.0)) * (1.0 + 7.0 * w) * w
		draw_circle(c, 70.0 + 60.0 * w, Color(tc, 0.12 + 0.25 * w))
		for k in 12:
			var a: float = k * TAU / 12.0 + bt * 2.0
			draw_circle(c + Vector2.from_angle(a) * (200.0 * (1.0 - w) + 30.0), 3.0, Color(1, 1, 1, w))
		_box_art(c + sh, 1.0, Color("#3a5a8a"), Color("#20304a"), gold)
		txc(D.CHARS[str(gift_res.ch)].n + " 선물 상자", c.x, c.y + 130, 20, Color.WHITE, FT())
		return
	var q: float = clampf((bt - 1.0) / 0.6, 0.0, 1.0)
	if int(gift_res.get("snd", 0)) == 0:
		gift_res.snd = 1
		_sfx("awaken", -3.0)
	draw_circle(c, 40.0 + 360.0 * q, Color(1, 1, 1, 0.5 * (1.0 - q)))
	for k in 16:
		var a2: float = k * TAU / 16.0 + t * 0.35
		var L: float = 340.0 * minf(1.0, q * 2.0)
		draw_colored_polygon(PackedVector2Array([c, c + Vector2.from_angle(a2 - 0.06) * L, c + Vector2.from_angle(a2 + 0.06) * L]), Color(tc, 0.12))
	var e: float = 1.0 - pow(1.0 - clampf((bt - 1.1) / 0.45, 0.0, 1.0), 3.0)
	for k in 26:
		var a3: float = k * 2.39
		var pp: Vector2 = c + Vector2.from_angle(a3) * (40.0 + 260.0 * e) + Vector2(0, 120.0 * e * e)
		draw_circle(pp, 3.5 * (1.0 - e * 0.6), Color([gold, tc, Color.WHITE][k % 3], 1.0 - e * 0.5))
	if bt >= 1.1:
		_open_card(c + Vector2(0, 50.0 * (1.0 - e)), gift_res, t, [str(gift_res.ch)])
		txc("가입 선물!", c.x, c.y - 170 - 4.0 * sin(t * 4.0), 30, gold, FT())
	if bt >= 2.0:
		var a4: float = clampf((bt - 2.0) / 0.3, 0.0, 1.0)
		var by: float = c.y + 170
		if str(gift_res.get("k", "")) == "skin":
			var b1 = Rect2(c.x - 230, by, 220, 54)
			var b2 = Rect2(c.x + 10, by, 220, 54)
			box(b1, Color(gold, 0.9 * a4), Color(1, 1, 1, a4), 2.0, 12.0)
			txc("바로 장착", b1.get_center().x, b1.get_center().y + 7, 19, Color(0.1, 0.07, 0.0, a4), FT())
			box(b2, Color(1, 1, 1, 0.08 * a4), Color(1, 1, 1, 0.4 * a4), 1.5, 12.0)
			txc("확인", b2.get_center().x, b2.get_center().y + 7, 19, Color(1, 1, 1, a4), FT())
			btns.append([b1, "gift_wear"])
			btns.append([b2, "gift_ok"])
		else:
			var b3 = Rect2(c.x - 110, by, 220, 54)
			box(b3, Color(gold, 0.9 * a4), Color(1, 1, 1, a4), 2.0, 12.0)
			txc("확인", b3.get_center().x, b3.get_center().y + 7, 19, Color(0.1, 0.07, 0.0, a4), FT())
			btns.append([b3, "gift_ok"])
