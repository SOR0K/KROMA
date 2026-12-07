extends RefCounted
# 전설 스킨 몸 그림 (로컬 좌표 · 앞이 +x · 몸 반지름 약 16)
# sw: 0 기본 · 1 평타 · 2 스킬/최대 · 3 멈춤(러너)  evo: 진화
var cv: CanvasItem
var t := 0.0
var moving := true
var no_cone := false

func ell(c: Vector2, rx: float, ry: float, rot := 0.0, n := 24) -> PackedVector2Array:
	var p = PackedVector2Array()
	for i in n:
		var a = i * TAU / n
		p.append(c + Vector2(cos(a) * rx, sin(a) * ry).rotated(rot))
	return p

func outl(p: PackedVector2Array, col: Color, w := 1.6) -> void:
	var q = p.duplicate()
	q.append(p[0])
	cv.draw_polyline(q, col, w, true)

func poly(p: PackedVector2Array, fill: Color, K := Color("#0c0a14"), w := 1.6) -> void:
	cv.draw_colored_polygon(p, fill)
	outl(p, K, w)

func katana(base: Vector2, ang: float, L: float, glow: Color, sheath := false) -> void:
	var d = Vector2.from_angle(ang)
	var o = d.orthogonal()
	var tip = base + d * L
	if sheath:
		poly(PackedVector2Array([base - o * 2.2, tip - o * 1.8, tip + d * 2.0, tip + o * 1.8, base + o * 2.2]), Color("#1a1424"))
		cv.draw_line(base + d * 4.0, tip - d * 2.0, Color(glow, 0.8), 1.0)
		cv.draw_circle(base, 2.6, Color("#c9a23a"))
		poly(PackedVector2Array([base - d * 8.0 - o * 1.6, base - o * 1.6, base + o * 1.6, base - d * 8.0 + o * 1.6]), Color("#2a1e30"), Color("#0c0a14"), 1.0)
		return
	# 기운
	cv.draw_colored_polygon(PackedVector2Array([base - o * 2.6, tip - o * 1.2 - d * 4.0, tip + d * 3.0, tip + o * 1.2 - d * 4.0, base + o * 2.6]), Color(glow, 0.3))
	# 칼날 (살짝 휜)
	poly(PackedVector2Array([base - o * 0.9, base + d * L * 0.7 - o * 1.1, tip + o * 0.3, base + d * L * 0.7 + o * 0.7, base + o * 0.9]), Color("#f4f8ff"), Color("#0c0a14"), 0.8)
	cv.draw_line(base + o * 0.6, tip - d * 2.0, glow, 0.8)
	# 코등이 · 손잡이
	cv.draw_colored_polygon(ell(base, 1.2, 3.0, ang), Color("#c9a23a"))
	poly(PackedVector2Array([base - d * 8.0 - o * 1.1, base - o * 1.1, base + o * 1.1, base - d * 8.0 + o * 1.1]), Color("#2a1e30"), Color("#0c0a14"), 0.8)
	for k in 3:
		cv.draw_line(base - d * (1.8 + k * 2.4) - o * 1.1, base - d * (2.8 + k * 2.4) + o * 1.1, Color("#e8e0f0"), 0.6)

func draw_d(sw := 0, evo := false) -> void:
	var red = Color("#ff4a5a"); var blue = Color("#6ab8ff")
	# 영혼 (뒤에서 따라옴)
	var so = Vector2(-11, 13) + Vector2(sin(t * 2.0), cos(t * 2.0)) * 1.2
	if sw == 2:
		so = Vector2(-1, 14)
	var sa = 0.6 if not evo else 0.85
	for k in 5:
		cv.draw_circle(so + Vector2(-9 - k * 5.0, sin(t * 4.0 + k) * 3.0), 6.0 - k, Color(0.4, 0.65, 1.0, (0.2 - k * 0.035) * (1.4 if evo else 1.0)))
	cv.draw_colored_polygon(PackedVector2Array([so + Vector2(-9, -11), so + Vector2(4, -10), so + Vector2(8, -4), so + Vector2(8, 5), so + Vector2(4, 11), so + Vector2(-9, 12), so + Vector2(-12, 0)]), Color(0.35, 0.6, 1.0, 0.42 * sa / 0.6))
	outl(PackedVector2Array([so + Vector2(-9, -11), so + Vector2(4, -10), so + Vector2(8, -4), so + Vector2(8, 5), so + Vector2(4, 11), so + Vector2(-9, 12), so + Vector2(-12, 0)]), Color(0.65, 0.88, 1.0, sa + 0.2), 1.1)
	cv.draw_colored_polygon(ell(so + Vector2(1, 0), 5.5, 5.5), Color(0.7, 0.88, 1.0, sa))
	if sw == 2:
		for k in 3:
			cv.draw_arc(so, 30.0 - k * 2.0, -1.3, 1.1, 20, Color(0.6, 0.85, 1.0, 0.55 - k * 0.15), 5.0 - k * 1.4, true)
		katana(so + Vector2(9, 0), 1.0, 34.0, blue)
	else:
		katana(so + Vector2(8, 8), 0.55, 34.0, blue)
	# 끈 · 꽁지머리
	for sd in [-1.0, 1.0]:
		var pts = PackedVector2Array()
		for k in 7:
			pts.append(Vector2(-10 - k * 5.0, 4.0 * sd + sin(t * 5.0 + k * 0.8) * 3.0 * sd))
		cv.draw_polyline(pts, Color("#b8202e") if sd < 0 else Color("#2a5ab0"), 2.2, true)
	var hp = PackedVector2Array()
	for k in 6:
		hp.append(Vector2(-6 - k * 5.5, sin(t * 4.0 + k) * 2.5))
	cv.draw_polyline(hp, Color("#0c0a14"), 6.0, true)
	cv.draw_polyline(hp, Color("#eef0f8"), 3.6, true)
	# 하오리
	poly(PackedVector2Array([Vector2(-8, -16), Vector2(4, -15), Vector2(9, -8), Vector2(9, 8), Vector2(4, 15), Vector2(-8, 16), Vector2(-12, 9), Vector2(-12, -9)]), Color("#2a2140"))
	poly(PackedVector2Array([Vector2(-6, -13), Vector2(3, -12), Vector2(6, -6), Vector2(-8, -6)]), Color("#3a2e58"), Color(0, 0, 0, 0), 0.1)
	cv.draw_line(Vector2(-11, -2), Vector2(8, -2), Color("#b8202e"), 2.0)
	cv.draw_line(Vector2(-11, 2), Vector2(8, 2), Color("#2a5ab0"), 2.0)
	if evo:
		for sd in [-1.0, 1.0]:
			poly(PackedVector2Array([Vector2(2, 9 * sd), Vector2(8, 18 * sd), Vector2(16, 20 * sd), Vector2(10, 13 * sd)]), Color("#ffd25a"), Color("#0c0a14"), 1.0)
	# 팔 · 붉은 칼
	if sw == 1:
		for k in 3:
			cv.draw_arc(Vector2(2, 0), 34.0 - k * 2.0, -1.6, 0.6, 20, Color(1.0, 0.35, 0.4, 0.6 - k * 0.17), 5.0 - k * 1.4, true)
		poly(ell(Vector2(10, 4), 4.2, 3.2), Color("#3a2e58"))
		katana(Vector2(13, 5), 0.6, 38.0, red)
	else:
		poly(ell(Vector2(9, -9), 4.2, 3.2), Color("#3a2e58"))
		katana(Vector2(12, -9), -0.3, 38.0, red)
	if evo:
		for k in 4:
			cv.draw_circle(Vector2(12, -9) + Vector2.from_angle(-0.3) * (10.0 + k * 8.0) + Vector2(0, sin(t * 9.0 + k) * 2.0), 2.4, Color(1.0, 0.5, 0.3, 0.7))
	# 머리 · 반쪽 가면 (붉은 뿔)
	poly(ell(Vector2(1, 0), 7.0, 7.0), Color("#1a1424"))
	cv.draw_colored_polygon(PackedVector2Array([Vector2(1, -7), Vector2(8, -3), Vector2(8, 0), Vector2(1, 0)]), Color("#f0ece4"))
	cv.draw_line(Vector2(3, -4.5), Vector2(6.5, -3), red, 1.4)
	poly(PackedVector2Array([Vector2(2, -6.5), Vector2(-1, -12), Vector2(4.5, -7.5)]), Color("#b8202e"), Color("#0c0a14"), 1.0)
	cv.draw_circle(Vector2(6, 2.5), 1.0, Color(0.6, 0.85, 1.0, 0.9))

func axe(base: Vector2, ang: float, L: float, hot: float) -> void:
	var d = Vector2.from_angle(ang)
	var o = d.orthogonal()
	poly(PackedVector2Array([base - o * 2.0, base + d * (L + 3.0) - o * 2.0, base + d * (L + 3.0) + o * 2.0, base + o * 2.0]), Color("#4a2e1e"), Color("#0c0a14"), 1.0)
	for k in 3:
		cv.draw_line(base + d * (4.0 + k * 5.0) - o * 2.0, base + d * (5.5 + k * 5.0) + o * 2.0, Color("#2a1a12"), 1.0)
	# 한쪽으로 크게 벌어진 도끼날
	var h = base + d * L
	var blade = PackedVector2Array([h - d * 5.0 + o * 2.0, h - d * 10.0 + o * 10.0, h - d * 4.0 + o * 17.0, h + d * 6.0 + o * 15.0, h + d * 7.0 + o * 6.0, h + d * 4.0 + o * 2.0])
	poly(blade, Color("#3a2e2a"))
	cv.draw_colored_polygon(PackedVector2Array([h - d * 3.0 + o * 3.0, h - d * 6.0 + o * 9.0, h + d * 3.0 + o * 9.0, h + d * 3.0 + o * 3.0]), Color("#5a463c"))
	cv.draw_polyline(PackedVector2Array([h - d * 10.0 + o * 10.0, h - d * 4.0 + o * 17.0, h + d * 6.0 + o * 15.0, h + d * 7.0 + o * 6.0]), Color(1.0, 0.75, 0.3, 0.45), 4.5, true)
	cv.draw_polyline(PackedVector2Array([h - d * 10.0 + o * 10.0, h - d * 4.0 + o * 17.0, h + d * 6.0 + o * 15.0, h + d * 7.0 + o * 6.0]), Color(1.0, 0.5 + 0.3 * hot, 0.15), 2.0, true)
	cv.draw_line(h - d * 2.0 + o * 6.0, h + d * 2.0 + o * 11.0, Color(1.0, 0.5, 0.15, 0.9), 1.4)
	# 뒤쪽 뿔
	poly(PackedVector2Array([h - d * 2.0 - o * 2.0, h - d * 4.0 - o * 7.0, h + d * 2.0 - o * 2.0]), Color("#3a2e2a"), Color("#0c0a14"), 1.0)

func flame_d(p: Vector2, dir: Vector2, L: float) -> void:
	var o = dir.orthogonal()
	cv.draw_colored_polygon(PackedVector2Array([p + o * 2.2, p + dir * L, p - o * 2.2]), Color(1.0, 0.45, 0.1))
	cv.draw_colored_polygon(PackedVector2Array([p + o * 1.0, p + dir * L * 0.6, p - o * 1.0]), Color(1.0, 0.9, 0.4))

func draw_l(sw := 0, evo := false) -> void:
	var hot = 0.5 + 0.5 * sin(t * 3.0)
	var lava = Color(1.0, 0.42 + 0.2 * hot, 0.1)
	# 용암 발자국 (진화): 막 밟은 건 밝고, 오래된 건 식어서 검게
	if evo:
		for k in 5:
			var cool = k / 4.0
			var fp = Vector2(-16 - k * 10.0, (5 if k % 2 else -5))
			cv.draw_colored_polygon(ell(fp, 4.6, 3.4), Color(0.15, 0.08, 0.05, 0.8))
			cv.draw_colored_polygon(ell(fp, 3.4, 2.3), Color(1.0, 0.5 - 0.3 * cool, 0.1, 0.9 - 0.7 * cool))
	# 분쇄: 땅이 갈라지며 용암이 비쳐요
	if sw == 2:
		cv.draw_colored_polygon(ell(Vector2.ZERO, 14.0, 14.0), Color(1.0, 0.45, 0.1, 0.35))
		var seeds = [0.2, 1.3, 2.3, 3.4, 4.5, 5.5]
		for k in seeds.size():
			var a = seeds[k]
			var pts = PackedVector2Array([Vector2.ZERO])
			var cur = Vector2.ZERO
			for j in 5:
				cur += Vector2.from_angle(a + sin(k * 7.0 + j * 3.1) * 0.45) * (7.0 + j * 1.5)
				pts.append(cur)
			cv.draw_polyline(pts, Color(1.0, 0.4, 0.1, 0.35), 7.0, true)
			cv.draw_polyline(pts, Color(0.12, 0.05, 0.03), 3.6, true)
			cv.draw_polyline(pts, lava, 1.8, true)
			var br = pts[2]
			cv.draw_polyline(PackedVector2Array([br, br + Vector2.from_angle(a + 0.8) * 9.0]), lava, 1.2, true)
		for k in 8:
			cv.draw_circle(Vector2.from_angle(k * 0.8) * (16.0 + 10.0 * fmod(k * 0.37, 1.0)), 1.8, Color(1.0, 0.6, 0.2, 0.8))
	# 어깨 바위
	for sd in [-1.0, 1.0]:
		poly(PackedVector2Array([Vector2(-6, 12 * sd), Vector2(2, 10 * sd), Vector2(6, 16 * sd), Vector2(2, 21 * sd), Vector2(-7, 21 * sd), Vector2(-10, 16 * sd)]), Color("#4a3a34"))
		cv.draw_line(Vector2(-4, 14 * sd), Vector2(1, 18 * sd), lava, 1.4)
	# 몸통 (각진 바위)
	var body = PackedVector2Array([Vector2(-12, -10), Vector2(-3, -14), Vector2(8, -10), Vector2(11, 0), Vector2(8, 10), Vector2(-3, 14), Vector2(-12, 10), Vector2(-14, 0)])
	poly(body, Color("#3a2a24"))
	cv.draw_colored_polygon(PackedVector2Array([Vector2(-10, -8), Vector2(-3, -11), Vector2(5, -8), Vector2(-2, -3)]), Color("#5a463c"))
	# 용암 균열
	for c in [[Vector2(-10, -4), Vector2(-4, -1), Vector2(-6, 5), Vector2(0, 9)], [Vector2(2, -9), Vector2(4, -3), Vector2(9, -1)], [Vector2(-9, 7), Vector2(-4, 6)]]:
		cv.draw_polyline(PackedVector2Array(c), Color(1.0, 0.5, 0.15, 0.35), 4.0, true)
		cv.draw_polyline(PackedVector2Array(c), lava, 1.6, true)
	# 머리 · 눈
	poly(ell(Vector2(3, 0), 6.0, 6.5), Color("#2a1e1a"))
	cv.draw_circle(Vector2(6, -2.5), 1.4, lava)
	cv.draw_circle(Vector2(6, 2.5), 1.4, lava)
	if evo:
		# 머리에 불꽃 왕관 · 몸 균열이 더 밝게
		for k in 7:
			var a = k * TAU / 7.0 + t
			var b = Vector2(3, 0) + Vector2.from_angle(a) * 6.5
			flame_d(b, Vector2.from_angle(a), 3.5 + 1.5 * sin(t * 8.0 + k))
	# 팔 · 도끼
	if sw == 1:
		for k in 3:
			cv.draw_arc(Vector2.ZERO, 36.0 - k * 2.0, -1.4, 0.4, 20, Color(1.0, 0.45, 0.1, 0.6 - k * 0.17), 6.0 - k * 1.6, true)
		poly(ell(Vector2(8, 6), 4.5, 3.5), Color("#4a3a34"))
		axe(Vector2(8, 6), 0.45, 24.0, hot)
		for k in 5:
			cv.draw_circle(Vector2(30, 14) + Vector2.from_angle(k * 1.3) * (4.0 + k), 1.6, Color(1.0, 0.6, 0.2, 0.8))
	elif sw == 0 or sw == 2 or evo:
		poly(ell(Vector2(8, -10), 4.5, 3.5), Color("#4a3a34"))
		axe(Vector2(6, -10), -0.45, 24.0, hot)
	# 불씨
	for k in 6:
		var e = fmod(t * 0.7 + k * 0.17, 1.0)
		cv.draw_circle(Vector2(-6 - e * 18.0, (k - 3) * 4.0 + sin(t * 5.0 + k) * 2.0), 1.6 * (1.0 - e) + 0.4, Color(1.0, 0.55, 0.15, 0.8 * (1.0 - e)))
	if evo:
		cv.draw_colored_polygon(ell(Vector2.ZERO, 24.0, 24.0), Color(1.0, 0.4, 0.1, 0.06))

func orbit(kind: String, n := 3) -> void:
	var R = 34.0
	for i in n:
		var a = t * 2.2 + i * TAU / n
		var p = Vector2.from_angle(a) * R
		# 휘두른 자국
		for k in 3:
			cv.draw_arc(Vector2.ZERO, R, a - 0.25 - k * 0.22, a - k * 0.22, 8, (Color(1.0, 0.45, 0.15) if kind == "l" else Color(0.6, 0.8, 1.0)) * Color(1, 1, 1, 0.35 - k * 0.1), 7.0 - k * 2.0, true)
		var tang = a + PI / 2.0
		if kind == "l":
			# 흑요석 톱날: 가장자리가 달아오른 원반이 빙글빙글
			var spin = t * 9.0 + i
			var teeth = PackedVector2Array()
			for k in 16:
				teeth.append(p + Vector2.from_angle(spin + k * TAU / 16.0) * (8.5 if k % 2 == 0 else 6.5))
			cv.draw_colored_polygon(ell(p, 11.0, 11.0), Color(1.0, 0.45, 0.1, 0.18))
			poly(teeth, Color("#2a1e1a"), Color("#0c0a14"), 1.0)
			outl(teeth, Color(1.0, 0.55, 0.15), 1.4)
			cv.draw_circle(p, 3.0, Color(1.0, 0.5, 0.15))
			cv.draw_circle(p, 1.4, Color(1.0, 0.9, 0.5))
			for k in 3:
				cv.draw_circle(p - Vector2.from_angle(tang) * (7.0 + k * 5.0), 1.8 - k * 0.5, Color(1.0, 0.6, 0.2, 0.7 - k * 0.2))
		else:
			# 영혼 칼: 반투명하게 빛나는 칼이 날을 바깥으로 돌아요 (붉은 · 푸른 번갈아)
			var col = Color("#ff6a7a") if i % 2 == 0 else Color("#7ac8ff")
			var d = Vector2.from_angle(a)
			var o = d.orthogonal()
			var b = p - d * 9.0
			cv.draw_colored_polygon(PackedVector2Array([b - o * 3.4, b + d * 18.0 - o * 1.4, b + d * 23.0, b + d * 18.0 + o * 1.4, b + o * 3.4]), Color(col, 0.3))
			cv.draw_colored_polygon(PackedVector2Array([b - o * 1.4, b + d * 17.0 - o * 1.2, b + d * 21.0, b + d * 17.0 + o * 0.6, b + o * 1.4]), Color(1, 1, 1, 0.85))
			cv.draw_line(b - o * 3.0, b + o * 3.0, col, 2.0)

func jian(base: Vector2, ang: float, L: float, col: Color, glow := 0.0) -> void:
	var d = Vector2.from_angle(ang)
	var o = d.orthogonal()
	if glow > 0.0:
		cv.draw_colored_polygon(PackedVector2Array([base - o * 3.5, base + d * L - o * 2.0, base + d * (L + 5.0), base + d * L + o * 2.0, base + o * 3.5]), Color(col, 0.3 * glow))
	poly(PackedVector2Array([base - o * 1.4, base + d * (L - 4.0) - o * 1.4, base + d * L, base + d * (L - 4.0) + o * 1.4, base + o * 1.4]), Color("#eafcff"), Color("#0c0a14"), 0.9)
	cv.draw_line(base + d * 1.0, base + d * (L - 3.0), Color(col, 0.9), 0.8)
	poly(PackedVector2Array([base - o * 4.0 - d * 0.5, base - o * 4.0 + d * 1.5, base + o * 4.0 + d * 1.5, base + o * 4.0 - d * 0.5]), Color("#c9a23a"), Color("#0c0a14"), 0.8)
	cv.draw_line(base, base - d * 6.0, Color("#2a5a6a"), 2.0)
	cv.draw_circle(base - d * 7.0, 1.6, col)

func draw_s1(sw := 0, evo := false) -> void:
	var cy = Color("#5fe0e6")
	var focus = sw == 2
	# 뜬 검 (등 뒤 부채꼴) · 진화하면 6자루가 몸 주위를 돎
	if evo:
		for i in 6:
			var a = t * 1.6 + i * TAU / 6.0
			jian(Vector2.from_angle(a) * 16.0, a, 20.0, cy, 1.0)
	else:
		var n = 3
		for i in n:
			if sw == 1 and i == 1:
				continue
			var a = PI + (i - 1) * 1.05 + sin(t * 2.0 + i) * 0.05
			var b = Vector2.from_angle(a) * 9.0
			jian(b, a, 21.0, cy, 1.0 if focus else 0.55)
	# 망토
	poly(PackedVector2Array([Vector2(6, -9), Vector2(-4, -12), Vector2(-16, -10), Vector2(-20, 0), Vector2(-16, 10), Vector2(-4, 12), Vector2(6, 9)]), Color("#1f6a74"))
	cv.draw_colored_polygon(PackedVector2Array([Vector2(4, -7), Vector2(-4, -9), Vector2(-12, -7), Vector2(-6, -2)]), Color("#2f8a94"))
	# 목도리
	var sc = PackedVector2Array()
	for k in 5:
		sc.append(Vector2(-2 - k * 5.0, 5 + sin(t * 5.0 + k) * 2.0))
	cv.draw_polyline(sc, Color("#0c0a14"), 4.4, true)
	cv.draw_polyline(sc, Color("#e8fcff"), 2.6, true)
	# 두건 머리
	poly(ell(Vector2(2, 0), 6.5, 6.5), Color("#173f46"))
	cv.draw_colored_polygon(PackedVector2Array([Vector2(5, -4), Vector2(9, -1.5), Vector2(9, 1.5), Vector2(5, 4)]), Color("#0c1418"))
	cv.draw_circle(Vector2(7.5, -1.2), 0.9, cy)
	cv.draw_circle(Vector2(7.5, 1.2), 0.9, cy)
	# 던지는 팔 · 날아가는 검
	if sw == 1:
		poly(ell(Vector2(8, -6), 3.6, 2.8), Color("#1f6a74"))
		var fp = Vector2(34, -2)
		for k in 3:
			cv.draw_arc(fp, 7.0, t * 12.0 + k * 2.1, t * 12.0 + k * 2.1 + 1.2, 8, Color(cy, 0.5), 1.6, true)
		jian(fp - Vector2.from_angle(t * 12.0) * 8.0, t * 12.0, 16.0, cy, 1.0)
		for k in 4:
			cv.draw_circle(Vector2(12 + k * 5.0, -4 + k * 0.5), 1.2, Color(cy, 0.6 - k * 0.12))
	if focus:
		cv.draw_arc(Vector2.ZERO, 22.0, 0, TAU, 40, Color(0.5, 0.95, 1.0, 0.6), 2.0, true)
		cv.draw_colored_polygon(ell(Vector2.ZERO, 22.0, 22.0), Color(0.5, 0.95, 1.0, 0.08))

func moon_d(c: Vector2, r: float, full: float, col: Color) -> void:
	cv.draw_colored_polygon(ell(c, r, r), col)
	if full < 1.0:
		cv.draw_colored_polygon(ell(c + Vector2(r * (0.5 + 0.9 * (1.0 - full)), 0), r * 0.95, r * 0.95), Color("#0a0e16"))

func wolf(p: Vector2, ang: float, a: float) -> void:
	var d = Vector2.from_angle(ang)
	var o = d.orthogonal()
	var c = Color(0.75, 0.82, 1.0, a)
	cv.draw_colored_polygon(PackedVector2Array([p - d * 12.0, p - d * 6.0 - o * 4.0, p + d * 6.0 - o * 4.5, p + d * 10.0 - o * 3.0, p + d * 15.0, p + d * 10.0 + o * 3.0, p + d * 6.0 + o * 4.5, p - d * 6.0 + o * 4.0]), c)
	cv.draw_colored_polygon(PackedVector2Array([p + d * 9.0 - o * 3.0, p + d * 8.0 - o * 6.0, p + d * 11.0 - o * 3.0]), c)
	cv.draw_colored_polygon(PackedVector2Array([p + d * 9.0 + o * 3.0, p + d * 8.0 + o * 6.0, p + d * 11.0 + o * 3.0]), c)
	var tl = PackedVector2Array()
	for k in 4:
		tl.append(p - d * (12.0 + k * 3.0) + o * sin(t * 6.0 + k) * 2.0)
	cv.draw_polyline(tl, c, 2.4, true)
	cv.draw_circle(p + d * 12.0 - o * 1.6, 0.8, Color(0.4, 0.8, 1.0, a))
	cv.draw_circle(p + d * 12.0 + o * 1.6, 0.8, Color(0.4, 0.8, 1.0, a))

func draw_s2(sw := 0, evo := false) -> void:
	var sil = Color("#dfe8ff")
	var focus = sw == 2
	if evo:
		for k in 4:
			cv.draw_circle(Vector2(-6 - k * 5.0, -22 + sin(t * 4.0 + k) * 1.5), 4.0 - k * 0.7, Color(0.7, 0.8, 1.0, 0.15))
		wolf(Vector2(2, -22), 0.0, 0.85)
	# 화살통 (등)
	poly(PackedVector2Array([Vector2(-14, 4), Vector2(-4, 8), Vector2(-5, 11), Vector2(-15, 7)]), Color("#4a3a5a"), Color("#0c0a14"), 0.9)
	for k in 3:
		cv.draw_line(Vector2(-14 + k * 1.5, 5 + k), Vector2(-19 + k * 1.5, 3 + k), sil, 1.0)
	# 망토
	poly(PackedVector2Array([Vector2(5, -9), Vector2(-5, -12), Vector2(-15, -9), Vector2(-18, 0), Vector2(-15, 9), Vector2(-5, 12), Vector2(5, 9)]), Color("#5a6aa8"))
	cv.draw_colored_polygon(PackedVector2Array([Vector2(3, -7), Vector2(-5, -9), Vector2(-12, -6), Vector2(-5, -2)]), Color("#7a8ac8"))
	# 머리 뒤 달무리
	var full = 1.0 if (focus or evo) else 0.45
	cv.draw_colored_polygon(ell(Vector2(-13, 0), 10.0, 10.0), Color(0.85, 0.9, 1.0, 0.12 + 0.18 * full))
	moon_d(Vector2(-14, 0), 6.5, full, Color("#f4f6ff"))
	# 두건 머리
	poly(ell(Vector2(2, 0), 6.0, 6.0), Color("#3a4a88"))
	cv.draw_colored_polygon(PackedVector2Array([Vector2(5, -3.5), Vector2(8, -1), Vector2(8, 1), Vector2(5, 3.5)]), Color("#141a30"))
	# 장궁 (앞쪽, 가로로 큼)
	var bc = Vector2(10, 0)
	var pull = 5.0 if sw == 1 else 1.0
	cv.draw_arc(bc + Vector2(-6, 0), 17.0, -1.1, 1.1, 20, Color("#0c0a14"), 4.4, true)
	cv.draw_arc(bc + Vector2(-6, 0), 17.0, -1.1, 1.1, 20, Color("#c8d0f0"), 2.6, true)
	var e1 = bc + Vector2(-6, 0) + Vector2.from_angle(-1.1) * 17.0
	var e2 = bc + Vector2(-6, 0) + Vector2.from_angle(1.1) * 17.0
	cv.draw_polyline(PackedVector2Array([e1, Vector2(bc.x - pull, 0), e2]), Color(1, 1, 1, 0.8), 0.8, true)
	cv.draw_circle(e1, 1.6, sil)
	cv.draw_circle(e2, 1.6, sil)
	if focus:
		cv.draw_arc(bc + Vector2(-6, 0), 17.0, -1.1, 1.1, 20, Color(0.8, 0.9, 1.0, 0.45), 6.0, true)
	# 화살
	if sw == 1:
		var ap = Vector2(40, 0)
		for k in 6:
			cv.draw_circle(ap - Vector2(8 + k * 4.0, 0), 1.6 - k * 0.2, Color(0.85, 0.9, 1.0, 0.6 - k * 0.09))
		poly(PackedVector2Array([ap + Vector2(4, 0), ap + Vector2(-1, -2), ap + Vector2(-1, 2)]), sil, Color("#0c0a14"), 0.8)
		cv.draw_line(ap + Vector2(-1, 0), ap + Vector2(-12, 0), sil, 1.2)
	else:
		cv.draw_line(Vector2(bc.x - pull, 0), bc + Vector2(8, 0), sil, 1.2)
		poly(PackedVector2Array([bc + Vector2(11, 0), bc + Vector2(7, -2), bc + Vector2(7, 2)]), sil, Color("#0c0a14"), 0.8)
	if focus:
		for k in 5:
			var a = t * 2.0 + k * TAU / 5.0
			cv.draw_circle(Vector2.from_angle(a) * 18.0, 1.2, Color(1, 1, 1, 0.8))

func missile(p: Vector2, ang: float, col: Color, smoke := true) -> void:
	var d = Vector2.from_angle(ang)
	var o = d.orthogonal()
	if smoke:
		for k in 6:
			cv.draw_circle(p - d * (6.0 + k * 4.5) + o * sin(t * 7.0 + k) * 1.2, 1.6 + k * 0.5, Color(0.85, 0.85, 0.88, 0.45 - k * 0.07))
	poly(PackedVector2Array([p + d * 5.0, p + d * 2.0 - o * 1.4, p - d * 4.0 - o * 1.4, p - d * 5.0 - o * 3.0, p - d * 5.0 + o * 3.0, p - d * 4.0 + o * 1.4, p + d * 2.0 + o * 1.4]), Color("#e8ecf0"), Color("#0c0a14"), 0.8)
	cv.draw_line(p + d * 2.0, p + d * 4.5, col, 1.6)
	cv.draw_circle(p - d * 6.0, 1.4, Color(1.0, 0.7, 0.3))

func draw_r1(sw := 0, evo := false) -> void:
	var gold = Color("#ffd25a")
	var burst = sw == 2
	# 애프터버너
	for sd in [-1.0, 1.0]:
		var fl = (10.0 if burst else 5.0) + sin(t * 30.0 + sd) * 1.5
		cv.draw_colored_polygon(PackedVector2Array([Vector2(-9, 3 * sd - 1.5), Vector2(-9 - fl, 3 * sd), Vector2(-9, 3 * sd + 1.5)]), Color(1.0, 0.6, 0.2, 0.9))
		cv.draw_colored_polygon(PackedVector2Array([Vector2(-9, 3 * sd - 0.7), Vector2(-9 - fl * 0.6, 3 * sd), Vector2(-9, 3 * sd + 0.7)]), Color(1.0, 0.95, 0.7))
	if burst:
		for k in 5:
			cv.draw_circle(Vector2(-22 - k * 6.0, sin(t * 6.0 + k) * 3.0), 3.0 - k * 0.4, Color(1.0, 0.5, 0.2, 0.5 - k * 0.09))
	# B-2 날개 (W 꼬리)
	var wing = PackedVector2Array([Vector2(12, 0), Vector2(-4, -22), Vector2(-9, -19), Vector2(-6, -12), Vector2(-11, -6), Vector2(-8, 0), Vector2(-11, 6), Vector2(-6, 12), Vector2(-9, 19), Vector2(-4, 22)])
	poly(wing, Color("#3a414c"))
	cv.draw_colored_polygon(PackedVector2Array([Vector2(12, 0), Vector2(-4, -22), Vector2(-2, -12), Vector2(4, -3)]), Color("#4e5664"))
	cv.draw_polyline(PackedVector2Array([Vector2(-4, -22), Vector2(12, 0), Vector2(-4, 22)]), gold, 1.4, true)
	# 조종석
	poly(PackedVector2Array([Vector2(8, 0), Vector2(3, -3), Vector2(0, 0), Vector2(3, 3)]), Color("#1a2a3a"), Color("#0c0a14"), 0.8)
	cv.draw_line(Vector2(3.5, -1.5), Vector2(6.5, -0.5), Color(0.6, 0.9, 1.0, 0.8), 0.8)
	# 날개 밑 미사일
	if sw != 1:
		for sd in [-1.0, 1.0]:
			missile(Vector2(-2, 11 * sd), 0.0, Color("#ff5a4a"), false)
	else:
		for sd in [-1.0, 1.0]:
			missile(Vector2(26, 9 * sd + sin(t * 3.0) * 2.0), 0.15 * sd, Color("#ff5a4a"))
	if evo:
		for sd in [-1.0, 1.0]:
			var dp = Vector2(-8 + sin(t * 2.0) * 2.0, 30 * sd)
			poly(PackedVector2Array([dp + Vector2(6, 0), dp + Vector2(-3, -6), dp + Vector2(-1, 0), dp + Vector2(-3, 6)]), Color("#4e5664"))
			cv.draw_line(dp + Vector2(-3, -6), dp + Vector2(6, 0), gold, 0.9)
			cv.draw_colored_polygon(PackedVector2Array([dp + Vector2(-2, -1), dp + Vector2(-7, 0), dp + Vector2(-2, 1)]), Color(1.0, 0.6, 0.2))

func zig(a: Vector2, b: Vector2, n: int, amp: float, col: Color, w: float, seed := 0.0) -> void:
	var pts = PackedVector2Array([a])
	var d = b - a
	var o = d.orthogonal().normalized()
	for k in range(1, n):
		pts.append(a + d * (float(k) / n) + o * amp * sin(seed + k * 2.7 + t * 20.0))
	pts.append(b)
	cv.draw_polyline(pts, col, w, true)

func jet2(off: Vector2, a: float, core: Color) -> void:
	var body = PackedVector2Array([off + Vector2(20, 0), off + Vector2(6, -3), off + Vector2(-2, -15), off + Vector2(-6, -15), off + Vector2(-4, -5), off + Vector2(-12, -3), off + Vector2(-10, 0), off + Vector2(-12, 3), off + Vector2(-4, 5), off + Vector2(-6, 15), off + Vector2(-2, 15), off + Vector2(6, 3)])
	if a < 1.0:
		cv.draw_colored_polygon(body, Color(0.5, 0.75, 1.0, a))
		return
	poly(body, Color("#2a3448"))
	cv.draw_colored_polygon(PackedVector2Array([off + Vector2(18, 0), off + Vector2(6, -2.4), off + Vector2(-2, -13), off + Vector2(0, -2)]), Color("#3e4c66"))
	cv.draw_polyline(PackedVector2Array([off + Vector2(-2, -15), off + Vector2(6, -3), off + Vector2(20, 0), off + Vector2(6, 3), off + Vector2(-2, 15)]), Color("#ffe14a"), 1.4, true)
	poly(PackedVector2Array([off + Vector2(13, 0), off + Vector2(6, -2.2), off + Vector2(2, 0), off + Vector2(6, 2.2)]), Color("#9ae8ff"), Color("#0c0a14"), 0.8)
	cv.draw_colored_polygon(ell(off + Vector2(-10, 0), 4.0, 4.0), Color(core, 0.35))
	cv.draw_circle(off + Vector2(-10, 0), 2.4, core)
	cv.draw_circle(off + Vector2(-10, 0), 1.2, Color.WHITE)

func draw_r2b(sw := 0, evo := false) -> void:
	var core = Color("#7ad8ff")
	var burst = sw == 2
	if evo:
		# 번개새: 빛나는 깃털 날개를 크게 편 새
		cv.draw_colored_polygon(ell(Vector2.ZERO, 34.0, 34.0), Color(0.5, 0.8, 1.0, 0.07))
		for sd in [-1.0, 1.0]:
			var fl = sin(t * 6.0) * 2.5
			for f in 6:
				var b = Vector2(2 - f * 2.5, 4 * sd)
				var tip = Vector2(10 - f * 6.0, (30 + fl - f * 1.5) * sd)
				var w = Vector2(-6.5, 0)
				cv.draw_colored_polygon(PackedVector2Array([b, b + w, tip + w * 0.7, tip]), Color(0.45 + f * 0.08, 0.8 + f * 0.03, 1.0, 0.95))
				cv.draw_line(b, tip, Color(1, 1, 1, 0.5), 0.6)
			zig(Vector2(0, 6 * sd), Vector2(6, (28 + fl) * sd), 4, 1.5, Color.WHITE, 1.0, sd)
		for k in 3:
			var tl = Vector2(-26 - k * 2.0, (k - 1) * 7.0)
			cv.draw_colored_polygon(PackedVector2Array([Vector2(-8, (k - 1) * 2.0 - 2.0), tl, Vector2(-8, (k - 1) * 2.0 + 2.0)]), Color(0.6, 0.9, 1.0))
		poly(ell(Vector2(-2, 0), 10.0, 6.0), Color("#e8f8ff"))
		poly(ell(Vector2(10, 0), 4.6, 4.2), Color("#e8f8ff"))
		poly(PackedVector2Array([Vector2(19, 0), Vector2(14, -2), Vector2(14, 2)]), Color("#ffe14a"), Color("#0c0a14"), 0.8)
		cv.draw_circle(Vector2(11.5, -1.8), 1.0, Color("#0c0a14"))
		cv.draw_circle(Vector2(11.5, 1.8), 1.0, Color("#0c0a14"))
		zig(Vector2(-8, 0), Vector2(6, 0), 4, 1.5, Color("#7ad8ff"), 1.2, 3.0)
		return
	# 잔상 두 개
	for k in 2:
		jet2(Vector2(-14 - k * 13.0 - (8.0 if burst else 0.0) * (k + 1), 0), 0.22 - k * 0.08, core)
	jet2(Vector2.ZERO, 1.0, core)
	# 날개 끝 사이로 튀는 전기
	zig(Vector2(-4, -15), Vector2(-4, 15), 7, 3.0, Color(0.6, 0.9, 1.0, 0.6), 2.4, 0.0)
	zig(Vector2(-4, -15), Vector2(-4, 15), 7, 3.0, Color.WHITE, 1.0, 0.0)
	if burst:
		for k in 4:
			var a = t * 5.0 + k * TAU / 4.0
			zig(Vector2.from_angle(a) * 10.0, Vector2.from_angle(a + 0.4) * 24.0, 4, 2.0, Color(0.7, 0.95, 1.0, 0.9), 1.2, k)
	if sw == 1:
		# 연쇄 번개: 적 셋을 차례로
		var tg = [Vector2(36, -8), Vector2(46, 8), Vector2(58, -4)]
		var prev = Vector2(20, 0)
		for p in tg:
			zig(prev, p, 5, 3.0, Color(0.5, 0.85, 1.0, 0.5), 4.0, p.x)
			zig(prev, p, 5, 3.0, Color.WHITE, 1.2, p.x)
			cv.draw_circle(p, 3.0, Color(0.7, 0.95, 1.0))
			prev = p

func draw_r2c(sw := 0, evo := false) -> void:
	var mv = sw != 3
	var core = Color("#7ad8ff")
	if evo:
		draw_r2b(0, true)
		return
	if mv:
		for k in 2:
			jet2(Vector2(-14 - k * 13.0 - (8.0 if sw == 2 else 0.0) * (k + 1), 0), 0.22 - k * 0.08, core)
	jet2(Vector2.ZERO, 1.0, core)
	if sw == 2:
		for k in 4:
			var a = t * 5.0 + k * TAU / 4.0
			zig(Vector2.from_angle(a) * 10.0, Vector2.from_angle(a + 0.4) * 24.0, 4, 2.0, Color(0.7, 0.95, 1.0, 0.9), 1.2, k)
	if sw == 1:
		var tg = [Vector2(36, -8), Vector2(46, 8), Vector2(58, -4)]
		var prev = Vector2(20, 0)
		for p in tg:
			zig(prev, p, 5, 3.0, Color(0.5, 0.85, 1.0, 0.5), 4.0, p.x)
			zig(prev, p, 5, 3.0, Color.WHITE, 1.2, p.x)
			cv.draw_circle(p, 3.0, Color(0.7, 0.95, 1.0))
			prev = p

func sparkle(p: Vector2, r: float, a: float) -> void:
	var c = Color(1, 1, 1, a)
	cv.draw_colored_polygon(PackedVector2Array([p + Vector2(0, -r), p + Vector2(r * 0.18, -r * 0.18), p + Vector2(r, 0), p + Vector2(r * 0.18, r * 0.18), p + Vector2(0, r), p + Vector2(-r * 0.18, r * 0.18), p + Vector2(-r, 0), p + Vector2(-r * 0.18, -r * 0.18)]), c)

func gem_cut(p: Vector2, r: float, col: Color, rot := 0.0) -> void:
	# 면이 깎인 보석 (팔각 · 위쪽 밝게 · 아래 어둡게 · 반짝)
	var o = PackedVector2Array()
	for k in 8:
		o.append(p + Vector2.from_angle(rot + k * TAU / 8.0) * r)
	poly(o, col.darkened(0.25), Color("#0c0a14"), 0.8)
	var inner = PackedVector2Array()
	for k in 8:
		inner.append(p + Vector2.from_angle(rot + k * TAU / 8.0) * r * 0.55)
	cv.draw_colored_polygon(inner, col.lightened(0.15))
	for k in 8:
		cv.draw_line(o[k], inner[k], Color(1, 1, 1, 0.25), 0.5)
	cv.draw_colored_polygon(PackedVector2Array([inner[5], inner[6], inner[7], p]), Color(1, 1, 1, 0.45))

func pickaxe_g(base: Vector2, ang: float, L: float) -> void:
	var d = Vector2.from_angle(ang)
	var o = d.orthogonal()
	poly(PackedVector2Array([base - o * 1.3, base + d * L - o * 1.3, base + d * L + o * 1.3, base + o * 1.3]), Color("#3a2a1a"), Color("#0c0a14"), 0.9)
	var h = base + d * L
	poly(PackedVector2Array([h - o * 12.0 - d * 3.5, h - o * 4.0 + d * 1.5, h + o * 4.0 + d * 1.5, h + o * 12.0 - d * 3.5, h + o * 4.0 - d * 1.0, h - o * 4.0 - d * 1.0]), Color("#ffd040"), Color("#0c0a14"), 1.0)
	cv.draw_line(h - o * 10.0 - d * 2.6, h + o * 10.0 - d * 2.6, Color(1, 1, 0.85, 0.7), 0.8)
	gem_cut(h, 2.0, Color("#ff3a5a"))

func draw_m2c(sw := 0, evo := false) -> void:
	var gems = [Color("#3ad8ff"), Color("#ff3a7a"), Color("#ffc830"), Color("#3aff8a"), Color("#b07aff"), Color("#ff7a3a")]
	if evo:
		cv.draw_colored_polygon(ell(Vector2.ZERO, 30.0, 30.0), Color(0.9, 0.8, 1.0, 0.05))
		for k in 6:
			var a = t * 1.2 + k * TAU / 6.0
			gem_cut(Vector2.from_angle(a) * 25.0, 3.6, gems[k], a)
			if int(t * 3.0 + k) % 3 == 0:
				sparkle(Vector2.from_angle(a) * 25.0 + Vector2(2, -2), 3.0, 0.9)
	# 금 드릴 두 개
	for sd in [-1.0, 1.0]:
		var b = Vector2(9, 5.5 * sd)
		poly(PackedVector2Array([b + Vector2(0, -4), b + Vector2(15, 0), b + Vector2(0, 4)]), Color("#ffd040"), Color("#0c0a14"), 0.9)
		for k in 3:
			var x = 3.0 + k * 4.0 + fmod(t * 30.0, 4.0)
			var hh = 4.0 * (1.0 - x / 15.0)
			cv.draw_line(b + Vector2(x, -hh), b + Vector2(x + 1.5, hh), Color("#b8862a"), 0.9)
		gem_cut(b + Vector2(15, 0), 1.6, Color("#e8faff"))
	# 흑요석 몸
	var body = PackedVector2Array()
	for k in 10:
		body.append(Vector2.from_angle(k * TAU / 10.0 + 0.31) * (13.0 if k % 2 == 0 else 12.0))
	poly(body, Color("#1a1620"))
	cv.draw_colored_polygon(PackedVector2Array([body[6], body[7], body[8], Vector2.ZERO]), Color(1, 1, 1, 0.06))
	var gb = PackedVector2Array()
	for k in 10:
		gb.append(Vector2.from_angle(k * TAU / 10.0 + 0.31) * 10.5)
	gb.append(gb[0])
	cv.draw_polyline(gb, Color("#ffd040"), 1.0, true)
	# 둘레 보석 6개 (고르게)
	for k in 6:
		var a = k * TAU / 6.0
		gem_cut(Vector2.from_angle(a) * 8.0, 2.6, gems[k], a)
	# 가운데 대형 다이아
	gem_cut(Vector2.ZERO, 4.6, Color("#e8faff"), t * 0.5)
	# 반짝임
	for k in 3:
		var ph = fmod(t * 1.3 + k * 0.33, 1.0)
		var sp = Vector2.from_angle(k * 2.1 + floor(t * 1.3 + k * 0.33) * 1.7) * (6.0 + k * 3.0)
		sparkle(sp, 3.0 * sin(ph * PI), sin(ph * PI))
	if sw == 1:
		for k in 6:
			var sp2 = Vector2(30, 0) + Vector2.from_angle(-0.6 + k * 0.24) * (8.0 + k * 2.5)
			gem_cut(sp2, 2.0, gems[k], k)
	if sw == 2:
		var bp = Vector2(34, -6)
		cv.draw_colored_polygon(ell(bp, 10.0, 10.0), Color(1.0, 0.8, 0.95, 0.15))
		gem_cut(bp, 5.0, Color("#ff3a7a"), t)
		sparkle(bp, 6.0 * (0.6 + 0.4 * sin(t * 20.0)), 0.9)

func draw_d2c(sw := 0, evo := false) -> void:
	var pk = Color("#ffb0cc")
	if evo:
		# 뒤에 커다란 벚꽃나무 기운 (반투명)
		for k in 9:
			var a = PI + (k - 4) * 0.32
			var bp = Vector2.from_angle(a) * (20.0 + (k % 3) * 4.0)
			cv.draw_colored_polygon(ell(bp, 8.0, 8.0), Color(1.0, 0.75, 0.86, 0.22))
		cv.draw_polyline(PackedVector2Array([Vector2(-4, 0), Vector2(-14, -4), Vector2(-22, -10)]), Color(0.42, 0.25, 0.2, 0.5), 2.4, true)
		cv.draw_polyline(PackedVector2Array([Vector2(-14, -4), Vector2(-22, 6)]), Color(0.42, 0.25, 0.2, 0.5), 2.0, true)
		for k in 12:
			var a = -t * 0.9 + k * TAU / 12.0
			cv.draw_colored_polygon(ell(Vector2.from_angle(a) * 28.0, 2.6, 1.3, a + 1.2), pk)
	if sw == 1:
		for k in 20:
			var a = k * TAU / 20.0 + t * 1.5
			var r = 20.0 + (k % 4) * 4.0
			cv.draw_colored_polygon(ell(Vector2.from_angle(a) * r, 2.6, 1.3, a + 1.0), Color("#ff8ab0") if k % 2 else pk)
		cv.draw_arc(Vector2.ZERO, 24.0, 0, TAU, 40, Color(1.0, 0.75, 0.88, 0.4), 2.0, true)
	# 흩날리는 꽃잎
	for k in 6:
		var e = fmod(t * 0.5 + k * 0.17, 1.0)
		cv.draw_colored_polygon(ell(Vector2(-10 - e * 24.0, (k - 2.5) * 5.0 + sin(t * 3.0 + k) * 3.0), 1.8, 0.9, t * 3.0 + k), Color(1.0, 0.75, 0.85, 1.0 - e))
	# 넓은 소매: 뒤로 흘러내리는 천
	for sd in [-1.0, 1.0]:
		var sw2 = sin(t * 3.0 + sd) * 1.5
		var sl = PackedVector2Array([Vector2(3, 5 * sd), Vector2(4, 11 * sd), Vector2(-2, 16 * sd + sw2 * sd), Vector2(-12, 17 * sd + sw2 * sd), Vector2(-9, 12 * sd), Vector2(-4, 7 * sd)])
		poly(sl, Color("#f6f2f0"))
		cv.draw_polyline(PackedVector2Array([Vector2(-2, 16 * sd + sw2 * sd), Vector2(-12, 17 * sd + sw2 * sd)]), Color("#d8303a"), 1.8, true)
		cv.draw_line(Vector2(1, 7 * sd), Vector2(-6, 13 * sd), Color(0.85, 0.82, 0.8), 0.6)
	# 하카마 (붉은 치마)
	poly(PackedVector2Array([Vector2(-4, -7), Vector2(-16, -9), Vector2(-19, 0), Vector2(-16, 9), Vector2(-4, 7)]), Color("#c8283a"))
	# 몸통 (흰 저고리)
	poly(ell(Vector2(-1, 0), 6.5, 7.5), Color("#f6f2f0"))
	cv.draw_line(Vector2(3, -3), Vector2(-3, 3), Color("#d8303a"), 1.0)
	# 긴 흑발 (뒤로 흘러내림)
	var hp = PackedVector2Array()
	for k in 7:
		hp.append(Vector2(2 - k * 4.0, sin(t * 3.0 + k * 0.7) * 1.6))
	cv.draw_polyline(hp, Color("#0c0a14"), 7.0, true)
	cv.draw_polyline(hp, Color("#2a2030"), 5.0, true)
	# 머리 · 벚꽃 비녀
	poly(ell(Vector2(4, 0), 4.8, 4.8), Color("#2a2030"))
	cv.draw_colored_polygon(ell(Vector2(6.5, 0), 2.4, 3.2), Color("#ffe4d8"))
	for pt in 5:
		cv.draw_colored_polygon(ell(Vector2(2, -4) + Vector2.from_angle(pt * TAU / 5.0) * 1.4, 1.2, 1.2), pk)
	cv.draw_circle(Vector2(2, -4), 0.6, Color("#ffd040"))
	# 벚꽃 가지 지팡이
	var sb = Vector2(6, 9)
	var se = Vector2(26, 12)
	cv.draw_line(sb, se, Color("#0c0a14"), 2.6)
	cv.draw_line(sb, se, Color("#6a3a2a"), 1.4)
	for q in 4:
		var bp2 = sb.lerp(se, 0.45 + q * 0.18) + Vector2(0, (-2 if q % 2 else 2))
		for pt in 5:
			cv.draw_colored_polygon(ell(bp2 + Vector2.from_angle(pt * TAU / 5.0 + q) * 1.6, 1.4, 1.4), Color("#ffffff") if q % 2 else pk)
		cv.draw_circle(bp2, 0.6, Color("#ff6fa0"))
	if sw == 2:
		var fp2 = Vector2(34, -6)
		cv.draw_colored_polygon(ell(fp2, 9.0, 9.0), Color(1.0, 0.8, 0.9, 0.22))
		for pt in 5:
			cv.draw_colored_polygon(ell(fp2 + Vector2.from_angle(pt * TAU / 5.0 + t) * 3.6, 3.0, 3.0), pk)
		cv.draw_circle(fp2, 2.0, Color("#ffd040"))

func dynamite(p: Vector2, lit: float) -> void:
	for k in 3:
		poly(PackedVector2Array([p + Vector2(-5, -3.2 + k * 2.2), p + Vector2(5, -3.2 + k * 2.2), p + Vector2(5, -1.4 + k * 2.2), p + Vector2(-5, -1.4 + k * 2.2)]), Color("#d8302a"), Color("#0c0a14"), 0.7)
	cv.draw_line(p + Vector2(5, 0), p + Vector2(8, -3), Color("#3a2a1a"), 1.0)
	cv.draw_circle(p + Vector2(8, -3), 1.6 + lit, Color(1.0, 0.8, 0.3))

func cloud(c: Vector2, s: float, a: float) -> void:
	for q in [[-6, 1, 6], [0, -2, 7], [6, 1, 6], [2, 3, 5], [-3, 3, 5]]:
		cv.draw_colored_polygon(ell(c + Vector2(q[0], q[1]) * s, q[2] * s, q[2] * s), Color(0.95, 0.97, 1.0, a))

func draw_m1d(sw := 0, evo := false) -> void:
	var gold = Color("#ffd040")
	var rune = Color("#5af0ff")
	if evo:
		for k in 10:
			var e = fmod(t * 0.4 + k * 0.1, 1.0)
			cv.draw_circle(Vector2.from_angle(k * 2.3) * (10.0 + e * 20.0), 0.9 * (1.0 - e) + 0.3, Color(1.0, 0.85, 0.3, 1.0 - e))
		var cp = Vector2(-34, 0)
		for sd in [-1.0, 1.0]:
			cv.draw_line(cp + Vector2(-12, 8 * sd), Vector2(-6, 8 * sd), Color("#6a5a4a"), 1.2)
		poly(PackedVector2Array([cp + Vector2(-9, -8), cp + Vector2(9, -8), cp + Vector2(7, 8), cp + Vector2(-7, 8)]), Color("#5a3a22"))
		cv.draw_line(cp + Vector2(-9, -8), cp + Vector2(9, -8), gold, 1.0)
		for k in 6:
			var gp = cp + Vector2(-5 + (k % 3) * 5.0, -4 + int(k / 3) * 6.0)
			poly(PackedVector2Array([gp + Vector2(-2.5, -1), gp + Vector2(0, -2.6), gp + Vector2(2.5, -0.5), gp + Vector2(1, 2.4), gp + Vector2(-2, 2)]), gold, Color("#0c0a14"), 0.6)
		gem_cut(cp, 2.4, Color("#ff3a5a"))
		sparkle(cp + Vector2(3, -3), 3.5 * (0.6 + 0.4 * sin(t * 6.0)), 0.9)
		cv.draw_line(cp + Vector2(9, 0), Vector2(-16, 0), Color("#3a2a1a"), 1.2)
	# 헤드램프 빛
	cv.draw_colored_polygon(PackedVector2Array([Vector2(12, -1.5), Vector2(54, -15), Vector2(54, 15), Vector2(12, 1.5)]), Color(1.0, 0.85, 0.45, 0.13))
	cv.draw_colored_polygon(PackedVector2Array([Vector2(12, -1), Vector2(42, -6), Vector2(42, 6), Vector2(12, 1)]), Color(1.0, 0.95, 0.7, 0.15))
	# 붉은 망토 (금 테 · 휘날림)
	var cw = sin(t * 3.0) * 1.5
	var cape = PackedVector2Array([Vector2(-6, -13), Vector2(-14, -16 - cw), Vector2(-24, -13 + cw), Vector2(-27, 0), Vector2(-24, 13 - cw), Vector2(-14, 16 + cw), Vector2(-6, 13)])
	poly(cape, Color("#8a1a24"))
	cv.draw_polyline(PackedVector2Array([Vector2(-14, -16 - cw), Vector2(-24, -13 + cw), Vector2(-27, 0), Vector2(-24, 13 - cw), Vector2(-14, 16 + cw)]), gold, 1.2, true)
	cv.draw_colored_polygon(PackedVector2Array([Vector2(-8, -10), Vector2(-18, -11), Vector2(-21, -2), Vector2(-10, -3)]), Color(1, 1, 1, 0.08))
	# 갑옷 + 빛나는 룬
	poly(PackedVector2Array([Vector2(-8, -14), Vector2(4, -12), Vector2(8, -6), Vector2(8, 6), Vector2(4, 12), Vector2(-8, 14), Vector2(-11, 7), Vector2(-11, -7)]), Color("#3e3844"))
	var rg = 0.6 + 0.4 * sin(t * 3.0)
	for r in [[Vector2(-8, -8), Vector2(-5, -10), Vector2(-3, -7), Vector2(-6, -6)], [Vector2(-8, 8), Vector2(-5, 10), Vector2(-3, 7)], [Vector2(-2, -2), Vector2(0, 0), Vector2(-2, 2)]]:
		cv.draw_polyline(PackedVector2Array(r), Color(rune, 0.3 * rg), 3.0, true)
		cv.draw_polyline(PackedVector2Array(r), Color(rune, rg), 1.0, true)
	# 금 어깨받이 (보석 박힘)
	for sd in [-1.0, 1.0]:
		poly(ell(Vector2(-1, 12 * sd), 6.0, 3.8), Color("#d8a828"))
		cv.draw_colored_polygon(ell(Vector2(-2, 11 * sd), 3.0, 1.4), Color(1, 1, 0.8, 0.5))
		gem_cut(Vector2(-1, 12 * sd), 1.6, Color("#3ad8ff"))
	sparkle(Vector2(-3, -12), 2.6 * (0.5 + 0.5 * sin(t * 5.0)), 0.9)
	# 랜턴
	poly(PackedVector2Array([Vector2(-6, 13), Vector2(0, 13), Vector2(0, 19), Vector2(-6, 19)]), Color("#2a2a2a"), Color("#0c0a14"), 0.7)
	cv.draw_colored_polygon(ell(Vector2(-3, 16), 4.5, 4.5), Color(1.0, 0.6, 0.2, 0.25))
	flame_d(Vector2(-3, 17.5), Vector2(0, -1).rotated(sin(t * 9.0) * 0.2), 3.0)
	# 땋은 수염 (금 고리 두 개)
	poly(PackedVector2Array([Vector2(5, -5), Vector2(12, -4), Vector2(18, 0), Vector2(12, 4), Vector2(5, 5)]), Color("#c8602a"))
	for k in 3:
		cv.draw_line(Vector2(8 + k * 2.6, -2.8), Vector2(9 + k * 2.6, 2.8), Color("#8a3a1a"), 0.8)
	for x in [11.0, 15.0]:
		cv.draw_line(Vector2(x, -2.6 + (x - 11.0) * 0.4), Vector2(x, 2.6 - (x - 11.0) * 0.4), gold, 1.4)
	# 뿔 달린 금 투구 + 램프
	for sd in [-1.0, 1.0]:
		poly(PackedVector2Array([Vector2(0, 5 * sd), Vector2(-3, 10 * sd), Vector2(-8, 12 * sd), Vector2(-4, 8 * sd), Vector2(-3, 5 * sd)]), Color("#f0e8d8"), Color("#0c0a14"), 0.8)
	poly(ell(Vector2(1, 0), 6.8, 6.8), Color("#d8a828"))
	cv.draw_colored_polygon(ell(Vector2(-0.5, -2.5), 3.4, 2.0), Color(1, 1, 0.85, 0.5))
	cv.draw_line(Vector2(-5, 0), Vector2(7, 0), Color("#a87818"), 1.2)
	gem_cut(Vector2(1, 0), 1.8, Color("#ff3a5a") if evo else Color("#3ad8ff"))
	poly(ell(Vector2(8, 0), 2.6, 3.0), Color("#fff4c8"), Color("#0c0a14"), 0.8)
	# 곡괭이
	if sw == 1:
		for k in 3:
			cv.draw_arc(Vector2(2, 6), 24.0 - k * 2.0, -0.9, 1.0, 16, Color(1.0, 0.85, 0.4, 0.5 - k * 0.14), 4.0 - k, true)
		pickaxe_g(Vector2(9, 10), 0.4, 18.0)
		for k in 8:
			var sp = Vector2(30, 12) + Vector2.from_angle(-0.8 + k * 0.22) * (6.0 + k * 2.6)
			cv.draw_line(sp, sp + Vector2.from_angle(-0.8 + k * 0.22) * 3.0, Color(1.0, 0.8, 0.3), 1.2)
		for k in 4:
			var sp2 = Vector2(30, 12) + Vector2.from_angle(-0.5 + k * 0.35) * (14.0 + k * 3.0)
			poly(PackedVector2Array([sp2 + Vector2(-2, -1.5), sp2 + Vector2(1, -2.5), sp2 + Vector2(2.5, 1), sp2 + Vector2(-1, 2)]), gold if k % 2 else Color("#2a2420"), Color("#0c0a14"), 0.6)
	else:
		pickaxe_g(Vector2(-8, -14), 0.05, 18.0)
	if sw == 2:
		dynamite(Vector2(30, -10), sin(t * 20.0))

func water_dragon(a0: float) -> void:
	var pts: Array = []
	for k in 22:
		var a = a0 - k * 0.16
		var r = 24.0 + sin(a * 3.0 + t * 2.0) * 3.0
		pts.append(Vector2.from_angle(a) * r)
	for k in range(pts.size() - 1, 0, -1):
		var w = 3.6 * (1.0 - float(k) / pts.size()) + 0.8
		cv.draw_line(pts[k], pts[k - 1], Color(0.35, 0.7, 1.0, 0.55), w * 2.0)
		cv.draw_line(pts[k], pts[k - 1], Color(0.7, 0.92, 1.0, 0.8), w)
	var h = pts[0]
	var d = (pts[0] - pts[1]).normalized()
	var o = d.orthogonal()
	poly(PackedVector2Array([h + d * 5.0, h + o * 3.0, h - d * 2.0 + o * 2.5, h - d * 2.0 - o * 2.5, h - o * 3.0]), Color(0.75, 0.93, 1.0, 0.95), Color(0.2, 0.45, 0.8), 0.8)
	cv.draw_line(h + o * 2.0, h + o * 7.0 - d * 3.0, Color(0.8, 0.95, 1.0, 0.8), 0.7)
	cv.draw_line(h - o * 2.0, h - o * 7.0 - d * 3.0, Color(0.8, 0.95, 1.0, 0.8), 0.7)
	cv.draw_circle(h + d * 1.5 + o * 1.3, 0.6, Color("#0c2a4a"))
	cv.draw_circle(h + d * 1.5 - o * 1.3, 0.6, Color("#0c2a4a"))

func draw_d1d(sw := 0, evo := false) -> void:
	var leaf = Color("#5ac87a")
	var glow = Color("#9affc8")
	if sw == 1:
		for k in 3:
			cv.draw_arc(Vector2.ZERO, 18.0 + k * 9.0, 0, TAU, 44, Color(0.55, 0.9, 1.0, 0.5 - k * 0.14), 2.2 - k * 0.4, true)
		for k in 10:
			var a = k * TAU / 10.0 + t
			cv.draw_colored_polygon(ell(Vector2.from_angle(a) * 26.0, 2.4, 1.1, a), leaf)
	if evo:
		water_dragon(t * 1.6)
	# 잎 망토 (어깨에서 뒤로 흘러내림, 3겹)
	var cw = sin(t * 2.5) * 1.2
	poly(PackedVector2Array([Vector2(2, -9), Vector2(-8, -13 - cw), Vector2(-20, -11 + cw), Vector2(-25, 0), Vector2(-20, 11 - cw), Vector2(-8, 13 + cw), Vector2(2, 9)]), Color("#24502e"))
	for row in 3:
		for k in 5:
			var yy = (k - 2) * 5.0
			var lp = Vector2(-8 - row * 5.5, yy * (1.0 - row * 0.08))
			var a = PI + yy * 0.04
			cv.draw_colored_polygon(ell(lp, 4.4, 2.3, a), Color("#3a8a52") if (k + row) % 2 else leaf)
			cv.draw_line(lp - Vector2.from_angle(a) * 3.5, lp + Vector2.from_angle(a) * 3.5, Color(0.05, 0.15, 0.08, 0.5), 0.5)
	# 몸 (갈색 로브 · 허리끈)
	poly(ell(Vector2(-1, 0), 7.0, 8.5), Color("#5a4632"))
	cv.draw_line(Vector2(-1, -8), Vector2(-1, 8), Color("#c8a860"), 1.0)
	# 뾰족 두건 + 얼굴 (흰 수염)
	poly(PackedVector2Array([Vector2(-7, 0), Vector2(-1, -5.5), Vector2(4, -5), Vector2(6, 0), Vector2(4, 5), Vector2(-1, 5.5)]), Color("#2e5a36"))
	cv.draw_colored_polygon(ell(Vector2(4.5, 0), 2.6, 3.4), Color("#e0b890"))
	poly(PackedVector2Array([Vector2(5, -2.6), Vector2(11, -1), Vector2(13, 0), Vector2(11, 1), Vector2(5, 2.6)]), Color("#eeeeee"))
	cv.draw_line(Vector2(-6, 0), Vector2(2, 0), Color(1, 1, 1, 0.15), 1.0)
	# 지팡이 (덩굴 · 끝에 빛나는 씨앗)
	var sb = Vector2(-6, 10)
	var se = Vector2(24, 13)
	cv.draw_line(sb, se, Color("#0c0a14"), 3.0)
	cv.draw_line(sb, se, Color("#7a5a3a"), 1.8)
	for k in 4:
		var vp = sb.lerp(se, 0.3 + k * 0.18)
		cv.draw_colored_polygon(ell(vp + Vector2(0, (-1.8 if k % 2 else 1.8)), 2.0, 1.0, 0.6 * (1 if k % 2 else -1)), leaf)
	cv.draw_colored_polygon(ell(se, 5.0, 5.0), Color(glow, 0.25))
	poly(ell(se, 2.6, 2.6), glow, Color("#0c0a14"), 0.7)
	cv.draw_circle(se + Vector2(-0.8, -0.8), 0.8, Color.WHITE)
	# 머리 위 비구름
	var cc = Vector2(-4, -20) + Vector2(sin(t), 0) * 2.0
	cloud(cc, 0.85, 0.92)
	for k in 6:
		var dy = fmod(t * 30.0 + k * 7.0, 14.0)
		cv.draw_line(cc + Vector2(-7 + k * 2.8, 5 + dy), cc + Vector2(-8 + k * 2.8, 8 + dy), Color(0.6, 0.85, 1.0, 0.8), 0.9)
	if sw == 2:
		var fp = Vector2(32, -4)
		cv.draw_colored_polygon(ell(fp, 9.0, 9.0), Color("#7a8a9a"))
		cv.draw_colored_polygon(ell(fp, 7.0, 7.0), Color("#5ac8ff"))
		for k in 3:
			cv.draw_arc(fp, 2.0 + k * 2.0 + fmod(t * 3.0, 2.0), 0, TAU, 16, Color(0.8, 0.95, 1.0, 0.7 - k * 0.2), 0.9, true)
		for k in 4:
			cv.draw_colored_polygon(ell(fp + Vector2.from_angle(k * TAU / 4.0) * 10.0, 2.2, 1.2, k * TAU / 4.0), leaf)

# 가디언 회전 칼날 한 자루 (원점 · a 방향으로 날이 바깥)
func blade1(kind: String, i: int, a: float) -> void:
	var tang = a + PI / 2.0
	if kind == "l":
		var spin = t * 9.0 + i
		var teeth = PackedVector2Array()
		for k in 16:
			teeth.append(Vector2.from_angle(spin + k * TAU / 16.0) * (8.5 if k % 2 == 0 else 6.5))
		cv.draw_colored_polygon(ell(Vector2.ZERO, 11.0, 11.0), Color(1.0, 0.45, 0.1, 0.18))
		poly(teeth, Color("#2a1e1a"), Color("#0c0a14"), 1.0)
		outl(teeth, Color(1.0, 0.55, 0.15), 1.4)
		cv.draw_circle(Vector2.ZERO, 3.0, Color(1.0, 0.5, 0.15))
		cv.draw_circle(Vector2.ZERO, 1.4, Color(1.0, 0.9, 0.5))
		for k in 3:
			cv.draw_circle(-Vector2.from_angle(tang) * (7.0 + k * 5.0), 1.8 - k * 0.5, Color(1.0, 0.6, 0.2, 0.7 - k * 0.2))
	else:
		var col = Color("#ff6a7a") if i % 2 == 0 else Color("#7ac8ff")
		var d = Vector2.from_angle(a)
		var o = d.orthogonal()
		var b = -d * 9.0
		cv.draw_colored_polygon(PackedVector2Array([b - o * 3.4, b + d * 18.0 - o * 1.4, b + d * 23.0, b + d * 18.0 + o * 1.4, b + o * 3.4]), Color(col, 0.3))
		cv.draw_colored_polygon(PackedVector2Array([b - o * 1.4, b + d * 17.0 - o * 1.2, b + d * 21.0, b + d * 17.0 + o * 0.6, b + o * 1.4]), Color(1, 1, 1, 0.85))
		cv.draw_line(b - o * 3.0, b + o * 3.0, col, 2.0)

# 보석 폭탄 (보석 드릴러의 폭탄 돌)
func gem_bomb(lit: float) -> void:
	cv.draw_colored_polygon(ell(Vector2.ZERO, 10.0, 10.0), Color(1.0, 0.8, 0.95, 0.15))
	gem_cut(Vector2.ZERO, 5.0, Color("#ff3a7a"), t)
	sparkle(Vector2.ZERO, 6.0 * (0.6 + 0.4 * lit), 0.9)

# ── 파이롯 ──
func fcone(p: Vector2, L: float, half: float, blue: float, rune := false) -> void:
	if no_cone:
		return
	var c1 = Color(1.0, 0.45, 0.1).lerp(Color(0.25, 0.55, 1.0), blue)
	var c2 = Color(1.0, 0.8, 0.3).lerp(Color(0.7, 0.9, 1.0), blue)
	for k in 14:
		var ph = fmod(t * 2.2 + k * 0.071, 1.0)
		var a = (fmod(k * 0.618, 1.0) - 0.5) * 2.0 * half * ph
		var q = p + Vector2.from_angle(a) * L * ph
		var r = 3.0 + ph * 9.0
		cv.draw_circle(q, r, Color(c1, 0.55 * (1.0 - ph * 0.7)))
		cv.draw_circle(q, r * 0.5, Color(c2, 0.7 * (1.0 - ph)))
	cv.draw_colored_polygon(PackedVector2Array([p + Vector2(0, -2), p + Vector2(L * 0.45, -L * 0.45 * tan(half) * 0.6), p + Vector2(L * 0.55, 0), p + Vector2(L * 0.45, L * 0.45 * tan(half) * 0.6), p + Vector2(0, 2)]), Color(c2, 0.6))
	if rune:
		for k in 4:
			var ph2 = fmod(t * 1.3 + k * 0.25, 1.0)
			var q2 = p + Vector2.from_angle((k - 1.5) * half * 0.4) * L * (0.2 + ph2 * 0.7)
			var rr = 2.5 + ph2 * 2.0
			cv.draw_arc(q2, rr, 0, TAU, 12, Color(1.0, 0.95, 0.7, 0.9 * (1.0 - ph2)), 0.8, true)
			cv.draw_polyline(PackedVector2Array([q2 + Vector2(0, -rr), q2 + Vector2(rr * 0.87, rr * 0.5), q2 + Vector2(-rr * 0.87, rr * 0.5), q2 + Vector2(0, -rr)]), Color(1.0, 0.95, 0.7, 0.9 * (1.0 - ph2)), 0.7)

func draw_p1(sw := 0, evo := false) -> void:
	var steel = Color("#3a2a30")
	var crim = Color("#8a1a24")
	var gold = Color("#d8a828")
	var blue = 1.0 if sw == 2 else 0.0
	var eye = Color("#ff3a2a").lerp(Color("#5ac8ff"), blue)
	if evo:
		for sd in [-1.0, 1.0]:
			for k in 5:
				var fl = sin(t * 8.0 + k) * 1.5
				var a = PI - (0.35 + k * 0.28) * sd
				var b = Vector2(-4, 7 * sd)
				var tip = b + Vector2.from_angle(a) * (26.0 - k * 2.5 + fl)
				var o = Vector2.from_angle(a).orthogonal() * 3.2
				cv.draw_colored_polygon(PackedVector2Array([b + o, tip, b - o]), Color(1.0, 0.4 + k * 0.08, 0.1, 0.75))
				cv.draw_colored_polygon(PackedVector2Array([b + o * 0.4, b + Vector2.from_angle(a) * (16.0 - k * 1.5), b - o * 0.4]), Color(1.0, 0.85, 0.4, 0.8))
	if sw == 2:
		var q = fmod(t * 1.5, 1.0)
		for k in 18:
			var a = k * TAU / 18.0 + t
			var rr = 18.0 + q * 26.0
			cv.draw_circle(Vector2.from_angle(a) * rr, 4.0 + 3.0 * (1.0 - q), Color(0.35, 0.6, 1.0, 0.5 * (1.0 - q)))
			cv.draw_circle(Vector2.from_angle(a + 0.17) * rr * 0.8, 3.0, Color(1.0, 0.5, 0.15, 0.5 * (1.0 - q)))
		cv.draw_arc(Vector2.ZERO, 18.0 + q * 26.0, 0, TAU, 40, Color(0.8, 0.9, 1.0, 0.7 * (1.0 - q)), 2.0, true)
	# 등의 연료통 (비늘 무늬)
	poly(PackedVector2Array([Vector2(-8, -9), Vector2(-17, -8), Vector2(-20, 0), Vector2(-17, 8), Vector2(-8, 9)]), Color("#5a2020"))
	for k in 3:
		cv.draw_arc(Vector2(-12 - k * 3.0, 0), 4.0, -1.2, 1.2, 8, Color("#c84a2a"), 1.0, true)
	cv.draw_line(Vector2(-14, 4), Vector2(4, 11), Color("#2a1a1a"), 1.6)
	# 몸 · 망토 · 금테 갑옷
	poly(PackedVector2Array([Vector2(-9, -13), Vector2(4, -12), Vector2(8, -6), Vector2(8, 6), Vector2(4, 12), Vector2(-9, 13), Vector2(-12, 0)]), steel)
	cv.draw_polyline(PackedVector2Array([Vector2(-9, -13), Vector2(4, -12), Vector2(8, -6)]), gold, 1.0, true)
	for sd in [-1.0, 1.0]:
		poly(PackedVector2Array([Vector2(-6, 9 * sd), Vector2(2, 9 * sd), Vector2(4, 15 * sd), Vector2(-4, 17 * sd), Vector2(-8, 13 * sd)]), crim)
		poly(PackedVector2Array([Vector2(-2, 15 * sd), Vector2(-7, 19 * sd), Vector2(-4, 14 * sd)]), gold, Color("#0c0a14"), 0.7)
	# 투구 (뿔 두 개 · 눈구멍 빛)
	for sd in [-1.0, 1.0]:
		poly(PackedVector2Array([Vector2(-1, 4 * sd), Vector2(-9, 9 * sd), Vector2(-13, 7 * sd), Vector2(-4, 3 * sd)]), Color("#2a1a1a"), Color("#0c0a14"), 0.8)
	poly(ell(Vector2(1, 0), 6.0, 6.0), Color("#4a3038"))
	cv.draw_colored_polygon(PackedVector2Array([Vector2(4, -3.5), Vector2(7, -1), Vector2(7, 1), Vector2(4, 3.5)]), Color("#120a0c"))
	cv.draw_line(Vector2(5, -2), Vector2(6.5, -1), eye, 1.2)
	cv.draw_line(Vector2(5, 2), Vector2(6.5, 1), eye, 1.2)
	cv.draw_line(Vector2(-4, 0), Vector2(3, 0), gold, 1.0)
	# 용머리 화염방사기 (오른쪽 옆구리에 끼고)
	var g = Vector2(6, 8)
	poly(PackedVector2Array([g + Vector2(-6, -2), g + Vector2(8, -2.4), g + Vector2(8, 2.4), g + Vector2(-6, 2)]), Color("#3a3038"))
	var h = g + Vector2(8, 0)
	var jaw = 0.35 if sw == 1 else 0.12
	poly(PackedVector2Array([h + Vector2(0, -4), h + Vector2(7, -4.5), h + Vector2(14, -1.5 - jaw * 6.0), h + Vector2(8, -0.5), h + Vector2(0, 0)]), crim)
	poly(PackedVector2Array([h + Vector2(0, 0), h + Vector2(8, 0.5), h + Vector2(13, 1.5 + jaw * 6.0), h + Vector2(6, 4), h + Vector2(0, 4)]), Color("#6a1420"))
	for k in 3:
		poly(PackedVector2Array([h + Vector2(-1 - k * 2.5, -4), h + Vector2(-3 - k * 2.5, -7.5), h + Vector2(-4 - k * 2.5, -3.5)]), gold, Color("#0c0a14"), 0.6)
	cv.draw_circle(h + Vector2(6, -2.6), 1.1, eye)
	cv.draw_circle(h + Vector2(6, -2.6), 2.4, Color(eye, 0.3))
	if sw == 1 or sw == 2:
		fcone(h + Vector2(13, 0), 52.0 if sw == 1 else 60.0, 0.45, blue)
	else:
		for k in 3:
			var ph = fmod(t * 2.0 + k * 0.33, 1.0)
			cv.draw_circle(h + Vector2(14 + ph * 6.0, sin(t * 7.0 + k) * 1.5), 1.6 * (1.0 - ph) + 0.4, Color(1.0, 0.6, 0.2, 1.0 - ph))

func flask(p: Vector2, col: Color, s := 1.0) -> void:
	poly(PackedVector2Array([p + Vector2(-1.2, -5) * s, p + Vector2(1.2, -5) * s, p + Vector2(1.4, -2) * s, p + Vector2(3.6, 2) * s, p + Vector2(2.6, 4.2) * s, p + Vector2(-2.6, 4.2) * s, p + Vector2(-3.6, 2) * s, p + Vector2(-1.4, -2) * s]), Color(0.8, 0.9, 1.0, 0.35), Color("#0c0a14"), 0.8)
	cv.draw_colored_polygon(PackedVector2Array([p + Vector2(3.0, 1) * s, p + Vector2(3.6, 2) * s, p + Vector2(2.6, 4.2) * s, p + Vector2(-2.6, 4.2) * s, p + Vector2(-3.6, 2) * s, p + Vector2(-3.0, 1) * s]), col)
	cv.draw_rect(Rect2(p + Vector2(-1.4, -6.5) * s, Vector2(2.8, 1.6) * s), Color("#8a5a32"))
	cv.draw_circle(p + Vector2(-1.2, 2.4) * s, 0.7 * s, Color(1, 1, 1, 0.7))

func draw_p2(sw := 0, evo := false) -> void:
	var robe = Color("#24304a")
	var trim = Color("#d8a828")
	var cols = [Color("#3a8aff"), Color("#5aff9a"), Color("#ff8a3a")]
	var blue = 1.0 if sw == 2 else 0.3
	if sw == 2:
		var rot = t * 0.8
		var R = 34.0
		cv.draw_arc(Vector2.ZERO, R, 0, TAU, 48, Color(0.5, 0.8, 1.0, 0.8), 1.6, true)
		cv.draw_arc(Vector2.ZERO, R - 4.0, 0, TAU, 48, Color(0.5, 0.8, 1.0, 0.5), 1.0, true)
		for k in 2:
			var tri = PackedVector2Array()
			for j in 4:
				tri.append(Vector2.from_angle(rot * (1 if k == 0 else -1) + j * TAU / 3.0 + k * PI) * (R - 4.0))
			cv.draw_polyline(tri, Color(0.6, 0.85, 1.0, 0.7), 1.2, true)
		for k in 8:
			var a = -rot + k * TAU / 8.0
			cv.draw_circle(Vector2.from_angle(a) * (R + 4.0), 1.4, Color(0.8, 0.95, 1.0))
		var q = fmod(t * 1.2, 1.0)
		cv.draw_arc(Vector2.ZERO, 14.0 + q * 30.0, 0, TAU, 40, Color(0.4, 0.7, 1.0, 0.7 * (1.0 - q)), 3.0, true)
	if evo:
		for k in 3:
			var a = t * 1.4 + k * TAU / 3.0
			var fp = Vector2.from_angle(a) * 26.0
			cv.draw_circle(fp, 6.0, Color(cols[k], 0.2))
			flask(fp, cols[k], 1.1)
			for j in 3:
				var tr = Vector2.from_angle(a - 0.12 * (j + 1)) * 26.0
				cv.draw_circle(tr, 1.4 - j * 0.35, Color(cols[k], 0.6 - j * 0.18))
	# 등짐: 플라스크 셋 + 관
	for k in 3:
		var fp2 = Vector2(-15, (k - 1) * 7.0)
		flask(fp2, cols[k], 1.0)
		cv.draw_line(fp2 + Vector2(1, -4), Vector2(4, 9), Color(0.55, 0.45, 0.3), 1.0)
	# 망토 (두건 · 금테)
	var cw = sin(t * 2.5) * 1.0
	poly(PackedVector2Array([Vector2(3, -9), Vector2(-6, -13 - cw), Vector2(-11, -6), Vector2(-12, 0), Vector2(-11, 6), Vector2(-6, 13 + cw), Vector2(3, 9), Vector2(6, 0)]), robe)
	cv.draw_polyline(PackedVector2Array([Vector2(-6, -13 - cw), Vector2(-11, -6), Vector2(-12, 0), Vector2(-11, 6), Vector2(-6, 13 + cw)]), trim, 1.0, true)
	for k in 3:
		cv.draw_circle(Vector2(-4 - k * 2.5, 0), 0.9, Color(0.6, 0.85, 1.0, 0.6 + 0.4 * sin(t * 4.0 + k)))
	# 두건 머리 · 얼굴 그림자 · 빛나는 눈
	poly(PackedVector2Array([Vector2(-6, 0), Vector2(-1, -6), Vector2(4, -5), Vector2(6.5, 0), Vector2(4, 5), Vector2(-1, 6)]), Color("#1a2238"))
	cv.draw_colored_polygon(ell(Vector2(4, 0), 2.4, 3.2), Color("#0a0c14"))
	cv.draw_circle(Vector2(5, -1.2), 0.7, Color("#8ae0ff"))
	cv.draw_circle(Vector2(5, 1.2), 0.7, Color("#8ae0ff"))
	# 황동 분사 지팡이
	var sb = Vector2(0, 9)
	var se = Vector2(18, 8)
	cv.draw_line(sb, se, Color("#0c0a14"), 3.2)
	cv.draw_line(sb, se, Color("#c8963a"), 2.0)
	poly(PackedVector2Array([se + Vector2(-2, -2.6), se + Vector2(4, -3.4), se + Vector2(4, 3.4), se + Vector2(-2, 2.6)]), Color("#d8a848"))
	cv.draw_circle(se + Vector2(-5, 0), 2.2, Color(cols[0], 0.9))
	if sw == 1 or sw == 2:
		fcone(se + Vector2(4, 0), 52.0 if sw == 1 else 58.0, 0.42, blue, true)
	else:
		for k in 3:
			var ph = fmod(t * 1.8 + k * 0.33, 1.0)
			cv.draw_circle(se + Vector2(5 + ph * 7.0, sin(t * 6.0 + k) * 1.5), 1.5 * (1.0 - ph) + 0.4, Color(0.5, 0.8, 1.0, 1.0 - ph))

# ═════════ 그림자 전설 ═════════
var sl := -1.0      # 평타 휘두름 진행 (0~1 · -1 없음)
var side := 1.0     # 휘두르는 손

func _sh_ang(sd: float) -> float:
	if sl >= 0.0 and sd == side:
		return lerpf(-1.2 * sd, 1.0 * sd, sl)
	return 0.55 * sd

func glowl(pts: PackedVector2Array, c: Color, w: float) -> void:
	cv.draw_polyline(pts, Color(c, 0.18), w * 4.0, true)
	cv.draw_polyline(pts, Color(c, 0.45), w * 2.2, true)
	cv.draw_polyline(pts, c, w, true)
	cv.draw_polyline(pts, Color(1, 1, 1, 0.85), w * 0.4, true)

# 네온 섀도: 매끈한 장갑 · 가로 바이저 · 홀로 육각 고리 · 하드라이트 쌍검
func draw_sh1(sw := 0, evo := false) -> void:
	var CY = Color("#3af0ff"); var MG = Color("#ff3aa8"); var BD = Color("#222a3a"); var PL = Color("#3a4560")
	var gl = fmod(t, 1.3) < 0.09
	var sil = PackedVector2Array([Vector2(12, 0), Vector2(3, -12), Vector2(-11, -11), Vector2(-15, 0), Vector2(-11, 11), Vector2(3, 12)])
	if gl:
		for o in [[MG, Vector2(-3, -1)], [CY, Vector2(3, 1)]]:
			var s2 = sil.duplicate()
			for i in s2.size():
				s2[i] += o[1]
			cv.draw_colored_polygon(s2, Color(o[0], 0.55))
	# 진화: 홀로 날개 칼 두 장
	if evo:
		for sd in [-1.0, 1.0]:
			var fl = sin(t * 3.0) * 0.08
			var w = PackedVector2Array([Vector2(-4, 8 * sd), Vector2(-26, (26 + fl * 20) * sd), Vector2(-34, (20 + fl * 20) * sd), Vector2(-12, 6 * sd)])
			cv.draw_colored_polygon(w, Color(CY if sd < 0 else MG, 0.28))
			glowl(PackedVector2Array([Vector2(-4, 8 * sd), Vector2(-26, (26 + fl * 20) * sd), Vector2(-34, (20 + fl * 20) * sd)]), CY if sd < 0 else MG, 0.8)
	# 홀로 육각 고리
	for ring in ([21.0, 27.0] if evo else [21.0]):
		var hx = PackedVector2Array()
		for k in 7:
			hx.append(Vector2(-3, 0) + Vector2.from_angle(t * (0.8 if ring < 25.0 else -0.6) + k * TAU / 6.0) * ring)
		cv.draw_polyline(hx, Color(CY, 0.12), 6.0, true)
		cv.draw_polyline(hx, Color(CY, 0.55), 1.0, true)
		for k in 6:
			if (k + int(t * 4.0)) % 3 == 0:
				cv.draw_line(hx[k], hx[k].lerp(hx[k + 1], 0.45), Color(MG, 0.9), 1.6)
	cv.draw_colored_polygon(ell(Vector2(-2, 0), 18, 16), Color(CY, 0.07))
	# 홀로 리본 → 끝은 픽셀
	var up = PackedVector2Array()
	var dn = PackedVector2Array()
	for k in 4:
		var x = -8.0 - k * 4.5
		var cy = 3.0 + sin(t * 8.0 + k * 0.9) * (0.5 + k * 0.8)
		var w2 = 3.6 - k * 0.5
		up.append(Vector2(x, cy - w2))
		dn.append(Vector2(x, cy + w2))
	var dr = dn.duplicate()
	dr.reverse()
	cv.draw_colored_polygon(up + dr, Color(CY, 0.35))
	glowl(up, CY, 0.9)
	glowl(dn, MG, 0.9)
	for k in 6:
		var x = -26.0 - k * 4.0
		var y = 3.0 + sin(t * 8.0 + (k + 4) * 0.9) * (3.5 + k * 0.6) + (k % 2) * 2.0
		var sz = 3.4 - k * 0.45
		if fmod(t * 6.0 + k * 1.3, 1.0) < 0.85:
			cv.draw_rect(Rect2(x - sz / 2, y - sz / 2, sz, sz), Color(CY if k % 2 == 0 else MG, 0.95 - k * 0.12))
	# 몸통 · 어깨
	var bp = PackedVector2Array([Vector2(8, 0), Vector2(5, -10), Vector2(-5, -12), Vector2(-12, -7), Vector2(-12, 7), Vector2(-5, 12), Vector2(5, 10)])
	var bq = bp.duplicate()
	bq.append(bp[0])
	cv.draw_polyline(bq, Color(CY, 0.22), 6.0, true)
	poly(bp, BD)
	for sd in [-1.0, 1.0]:
		poly(PackedVector2Array([Vector2(5, 9.5 * sd), Vector2(-3, 14.5 * sd), Vector2(-10, 12 * sd), Vector2(-6, 7 * sd), Vector2(2, 6.5 * sd)]), PL, Color("#0c0a14"), 1.2)
		glowl(PackedVector2Array([Vector2(5, 9.5 * sd), Vector2(-3, 14.5 * sd), Vector2(-10, 12 * sd)]), CY if sd < 0 else MG, 0.8)
	var pu = 0.6 + 0.4 * sin(t * 5.0)
	glowl(PackedVector2Array([Vector2(-11, -3), Vector2(-7, -3), Vector2(-5, -5.5)]), Color(CY, pu), 0.7)
	glowl(PackedVector2Array([Vector2(-11, 3), Vector2(-7, 3), Vector2(-5, 5.5)]), Color(MG, pu), 0.7)
	# 하드라이트 쌍검
	for sd in [-1.0, 1.0]:
		var base = Vector2(3, 12 * sd)
		var d = Vector2.from_angle(_sh_ang(sd))
		var o = d.orthogonal()
		var tip = base + d * 21.0
		var bc = CY if sd < 0 else MG
		cv.draw_colored_polygon(PackedVector2Array([base + d * 2.0 - o * 4.5, tip + d * 3.0, base + d * 2.0 + o * 4.5]), Color(bc, 0.16))
		cv.draw_colored_polygon(PackedVector2Array([base + d * 2.0 - o * 1.8, base + d * 16.0 - o * 1.6, tip, base + d * 16.0 + o * 1.1, base + d * 2.0 + o * 1.3]), Color(bc, 0.9))
		cv.draw_line(base + d * 3.0, tip - d * 1.5, Color(1, 1, 1, 1.0), 1.1)
		cv.draw_line(base - d * 3.0, base, Color("#2a3040"), 2.6)
		cv.draw_line(base - o * 2.8, base + o * 2.8, Color("#2a3040"), 3.2)
		cv.draw_line(base - o * 2.8, base + o * 2.8, Color(bc, 0.9), 0.9)
	# 헬멧 · 바이저
	poly(PackedVector2Array([Vector2(9, 0), Vector2(6, -6), Vector2(-3, -7), Vector2(-9, -4), Vector2(-11, 0), Vector2(-9, 4), Vector2(-3, 7), Vector2(6, 6)]), PL)
	cv.draw_line(Vector2(6, -6), Vector2(-3, -7), Color(1, 1, 1, 0.4), 1.0)
	glowl(PackedVector2Array([Vector2(-9, -4), Vector2(-15, -8)]), MG, 0.8)
	glowl(PackedVector2Array([Vector2(-9, 4), Vector2(-15, 8)]), MG, 0.8)
	cv.draw_colored_polygon(ell(Vector2(7, 0), 7.0, 6.0), Color(CY, 0.18))
	cv.draw_colored_polygon(PackedVector2Array([Vector2(9, -3.6), Vector2(4.2, -4.8), Vector2(4.2, 4.8), Vector2(9, 3.6)]), Color(CY, 0.95))
	cv.draw_colored_polygon(PackedVector2Array([Vector2(8.4, -2.2), Vector2(5.2, -3.0), Vector2(5.2, 3.0), Vector2(8.4, 2.2)]), Color(1, 1, 1, 0.9))
	var sy = -4.2 + fmod(t * 3.0, 1.0) * 8.4
	cv.draw_line(Vector2(4.4, sy), Vector2(8.8, sy * 0.75), Color(MG, 0.9), 1.2)

# 황야의 무법자: 챙 넓은 모자 · 가죽 더스터 · 보위 나이프 둘 · 허리 리볼버
func draw_sh2(sw := 0, evo := false) -> void:
	var GD = Color("#f0c060"); var TN = Color("#e8c890"); var RB = Color("#c03a28"); var LB = Color("#8a5a32"); var LD = Color("#4e321e"); var ST = Color("#d8dce0")
	var K = Color("#0c0a14")
	# 진화: 공중에 뜬 금 리볼버 두 자루가 공전
	if evo:
		for k in 2:
			var a = t * 1.8 + k * PI
			var gp = Vector2(-2, 0) + Vector2(cos(a) * 24.0, sin(a) * 21.0)
			var d = Vector2.from_angle(a + PI / 2.0)
			var o = d.orthogonal()
			cv.draw_circle(gp, 6.0, Color(GD, 0.15))
			cv.draw_line(gp, gp + d * 8.0, Color("#c8a050"), 2.4)
			cv.draw_circle(gp, 2.6, GD)
			cv.draw_line(gp, gp - d * 2.0 + o * 4.5, Color("#6a3e1e"), 2.6)
	# 코트 자락
	for sd in [-1.0, 1.0]:
		var wob = sin(t * 7.0 + sd) * 2.0
		poly(PackedVector2Array([Vector2(-6, 10 * sd), Vector2(-24, (14 + wob) * sd), Vector2(-28, (6 + wob * 0.5) * sd), Vector2(-20, 1 * sd), Vector2(-8, 2 * sd)]), LD, K, 1.3)
		cv.draw_line(Vector2(-10, 5 * sd), Vector2(-24, (10 + wob) * sd), Color(LB, 0.8), 1.0)
		for k in 3:
			var fp = Vector2(-24 - k * 1.5, (14 + wob - k * 3.5) * sd)
			cv.draw_line(fp, fp + Vector2(-4, 0), Color(TN, 0.8), 1.0)
	# 몸통 · 탄띠
	poly(PackedVector2Array([Vector2(8, 0), Vector2(5, -10), Vector2(-5, -12), Vector2(-12, -7), Vector2(-12, 7), Vector2(-5, 12), Vector2(5, 10)]), LB)
	cv.draw_line(Vector2(5, -10), Vector2(5, 10), Color(TN, 0.6), 1.0)
	cv.draw_line(Vector2(4, -10), Vector2(-9, 9), Color("#2a1a10"), 3.2)
	for k in 5:
		var bp = Vector2(4, -10).lerp(Vector2(-9, 9), 0.15 + k * 0.17)
		cv.draw_rect(Rect2(bp.x - 1.1, bp.y - 1.6, 2.2, 3.2), GD)
	# 보위 나이프
	for sd in [-1.0, 1.0]:
		var base = Vector2(3, 12 * sd)
		var d = Vector2.from_angle(_sh_ang(sd))
		var o = d.orthogonal()
		var tip = base + d * 18.0
		poly(PackedVector2Array([base + d * 2.0 - o * 2.0, base + d * 12.0 - o * 2.6, tip + o * 0.4, base + d * 14.0 + o * 1.4, base + d * 2.0 + o * 1.4]), ST, K, 1.0)
		cv.draw_line(base + d * 3.0, base + d * 13.0 - o * 1.2, Color(1, 1, 1, 0.8), 0.8)
		cv.draw_line(base - o * 3.0, base + o * 3.0, GD, 2.4)
		cv.draw_line(base - d * 4.5, base, Color("#3a2414"), 3.0)
	# 허리 리볼버
	cv.draw_line(Vector2(-4, 12), Vector2(-14, 15), Color("#5a5e66"), 3.0)
	cv.draw_line(Vector2(-4, 12), Vector2(-14, 15), Color("#9aa0aa"), 1.0)
	cv.draw_line(Vector2(-3, 12), Vector2(1, 15.5), Color("#6a3e1e"), 3.4)
	# 반다나 끝
	cv.draw_colored_polygon(PackedVector2Array([Vector2(-2, -2), Vector2(-9, -1 + sin(t * 9.0)), Vector2(-9, 3 + sin(t * 9.0)), Vector2(-2, 2)]), RB)
	# 모자
	cv.draw_colored_polygon(ell(Vector2(-1.5, 1.5), 13.0, 11.0), Color(0, 0, 0, 0.28))
	poly(ell(Vector2.ZERO, 13.0, 10.5, 0.0, 28), Color("#b5824e"))
	cv.draw_arc(Vector2.ZERO, 11.5, -0.9 + PI / 2.0, 0.9 + PI / 2.0, 12, Color("#e0b07a"), 2.4, true)
	cv.draw_arc(Vector2.ZERO, 11.5, -0.9 - PI / 2.0, 0.9 - PI / 2.0, 12, Color("#e0b07a"), 2.4, true)
	poly(ell(Vector2(-0.5, 0), 7.0, 5.6), Color("#9a6a3e"), K, 1.3)
	cv.draw_arc(Vector2(-0.5, 0), 7.0, 0, TAU, 24, RB, 2.0, true)
	cv.draw_line(Vector2(-5.5, 0), Vector2(4.5, 0), Color("#6a4424"), 1.8)
	cv.draw_colored_polygon(PackedVector2Array([Vector2(-6, -4), Vector2(-17, -9 + sin(t * 6.0)), Vector2(-7, -6.5)]), Color("#f2ece0"))
	cv.draw_line(Vector2(-6, -4.5), Vector2(-16, -8.5 + sin(t * 6.0)), Color("#8a8070"), 0.8)
	if evo:
		cv.draw_circle(Vector2(2, -6), 2.2, GD)

# ═════════ 엔지니어 전설 ═════════
func _throw_ang() -> float:
	# sl: 렌치 던짐 진행 (1 → 0)
	return lerpf(1.2, -0.4, maxf(0.0, sl))

func shade(p: PackedVector2Array, fill: Color, hi: Color, K := Color("#0c0a14"), w := 1.6) -> void:
	# 칠 + 위쪽 밝은 테두리 (입체감)
	cv.draw_colored_polygon(p, fill)
	var n = p.size()
	var top = PackedVector2Array()
	for i in n:
		if p[i].y <= 0.5:
			top.append(p[i].lerp(Vector2.ZERO, 0.12))
	if top.size() >= 2:
		cv.draw_polyline(top, hi, 1.2, true)
	outl(p, K, w)

# 메카 정비병: 흰 강화복 · 노란 바이저 · 등 추진기 두 개 · 플라즈마 공구 팔
func draw_e1(sw := 0, evo := false) -> void:
	var WH = Color("#eef2f8"); var GR = Color("#9aa4b4"); var BL = Color("#3a7aff"); var CY = Color("#5ac8ff"); var YL = Color("#ffcc3a")
	var K = Color("#0c0a14")
	cv.draw_colored_polygon(ell(Vector2(-2, 0), 20, 17), Color(CY, 0.10))
	# 진화: 어깨 위로 떠 있는 보조 드론 둘
	if evo:
		for k in 2:
			var a = t * 2.2 + k * PI
			var dp = Vector2(-2, 0) + Vector2(cos(a) * 22.0, sin(a) * 20.0)
			cv.draw_circle(dp, 6.0, Color(CY, 0.15))
			poly(ell(dp, 3.6, 3.6), WH, K, 1.0)
			cv.draw_circle(dp, 1.6, CY)
			cv.draw_arc(dp, 5.0, t * 6.0, t * 6.0 + 2.0, 8, Color(CY, 0.9), 1.0, true)
	# 추진기 (빛 번짐 불꽃)
	for sd in [-1.0, 1.0]:
		var by = 5.5 * sd
		shade(PackedVector2Array([Vector2(-10, by - 3.4), Vector2(-19, by - 4.0), Vector2(-19, by + 4.0), Vector2(-10, by + 3.4)]), Color("#c8d0dc"), Color(1, 1, 1, 0.7), K, 1.2)
		cv.draw_line(Vector2(-19, by - 4.0), Vector2(-19, by + 4.0), Color("#5a6474"), 2.0)
		var fl = 7.0 + sin(t * 30.0 + sd * 2.0) * 1.8 + (3.0 if moving else 0.0)
		cv.draw_colored_polygon(PackedVector2Array([Vector2(-19, by - 3.4), Vector2(-19 - fl * 1.4, by), Vector2(-19, by + 3.4)]), Color(CY, 0.25))
		cv.draw_colored_polygon(PackedVector2Array([Vector2(-19, by - 2.6), Vector2(-19 - fl, by), Vector2(-19, by + 2.6)]), Color(CY, 0.9))
		cv.draw_colored_polygon(PackedVector2Array([Vector2(-19, by - 1.2), Vector2(-19 - fl * 0.55, by), Vector2(-19, by + 1.2)]), Color(1, 1, 1, 0.95))
	# 몸통 (판 이음선 + 파란 줄 + 가슴 코어)
	var bp = PackedVector2Array([Vector2(9, -5), Vector2(5, -13), Vector2(-8, -13), Vector2(-12, -6), Vector2(-12, 6), Vector2(-8, 13), Vector2(5, 13), Vector2(9, 5)])
	shade(bp, WH, Color(1, 1, 1, 0.9))
	cv.draw_line(Vector2(-12, -6), Vector2(-12, 6), GR, 1.0)
	cv.draw_line(Vector2(5, -13), Vector2(-8, -13), BL, 2.6)
	cv.draw_line(Vector2(5, 13), Vector2(-8, 13), BL, 2.6)
	cv.draw_line(Vector2(-6, -11), Vector2(-6, 11), Color(GR, 0.7), 0.8)
	cv.draw_line(Vector2(2, -11), Vector2(2, 11), Color(GR, 0.7), 0.8)
	cv.draw_circle(Vector2(-2, 0), 3.0, Color(CY, 0.3))
	cv.draw_circle(Vector2(-2, 0), 1.8, CY)
	cv.draw_line(Vector2(-8, -9), Vector2(-8, -4), Color("#ff4a4a"), 1.4)
	# 어깨 장갑
	for sd in [-1.0, 1.0]:
		shade(PackedVector2Array([Vector2(4, 9 * sd), Vector2(-1, 15 * sd), Vector2(-8, 15 * sd), Vector2(-9, 10 * sd)]) if sd > 0 else PackedVector2Array([Vector2(-9, -10), Vector2(-8, -15), Vector2(-1, -15), Vector2(4, -9)]), Color("#dfe6f0"), Color(1, 1, 1, 0.9), K, 1.2)
		cv.draw_line(Vector2(-1, 14 * sd), Vector2(-7, 14 * sd), YL, 1.4)
	# 플라즈마 공구 팔
	var wa = _throw_ang()
	var wb = Vector2(4, 13)
	var wd = Vector2.from_angle(wa)
	cv.draw_line(wb, wb + wd * 13.0, K, 5.4)
	cv.draw_line(wb, wb + wd * 13.0, GR, 3.6)
	cv.draw_line(wb + wd * 6.0, wb + wd * 8.0, Color("#5a6474"), 3.6)
	var tip = wb + wd * 15.0
	cv.draw_circle(tip, 5.5, Color(CY, 0.2))
	cv.draw_circle(tip, 3.6, CY)
	cv.draw_circle(tip, 1.8, Color.WHITE)
	# 헬멧 + 노란 바이저
	var hp = ell(Vector2(1, 0), 8.5, 8.0)
	shade(hp, WH, Color(1, 1, 1, 0.95))
	cv.draw_line(Vector2(-6, 0), Vector2(5, 0), BL, 1.8)
	cv.draw_line(Vector2(-4, -6.5), Vector2(-8, -9), K, 1.8)
	cv.draw_circle(Vector2(-8, -9), 1.2, Color("#ff4a4a"))
	poly(PackedVector2Array([Vector2(9.6, -4.6), Vector2(5.4, -6.2), Vector2(5.4, 6.2), Vector2(9.6, 4.6)]), YL, K, 1.0)
	cv.draw_line(Vector2(6.4, -4.8), Vector2(9.0, -3.2), Color(1, 1, 1, 0.85), 1.1)
	cv.draw_colored_polygon(ell(Vector2(8, 0), 5.0, 6.5), Color(YL, 0.15))

# 우주 해적 정비공: 보라 삼각 모자 · 기계 눈 · 남색 코트 · 기계 앵무새 · 홀로 깃발 · 갈고리 렌치
func draw_e2(sw := 0, evo := false) -> void:
	var NV = Color("#24325a"); var NV2 = Color("#1a2444"); var GD = Color("#e8b84a"); var RD = Color("#b8303a"); var HT = Color("#4a2a72"); var CY = Color("#5ae8ff"); var BN = Color("#f4f0e4")
	var K = Color("#0c0a14")
	cv.draw_colored_polygon(ell(Vector2(-2, 0), 20, 17), Color(0.55, 0.35, 0.95, 0.10))
	# 진화: 보물 금화가 몸 주위를 돎
	if evo:
		for k in 6:
			var a = t * 1.6 + k * TAU / 6.0
			var cp = Vector2(-2, 0) + Vector2(cos(a) * 23.0, sin(a) * 20.0)
			cv.draw_circle(cp, 2.8, GD)
			cv.draw_arc(cp, 2.8, 0, TAU, 10, Color("#8a6a1a"), 0.8, true)
			cv.draw_line(cp + Vector2(-1, -1.2), cp + Vector2(0.6, -1.6), Color(1, 1, 1, 0.8), 0.7)
	# 홀로 해적 깃발
	cv.draw_line(Vector2(-10, -6), Vector2(-24, -7), Color("#6a4a2a"), 1.8)
	var fw = sin(t * 6.0) * 1.6
	var fl = PackedVector2Array([Vector2(-24, -7), Vector2(-24, -17), Vector2(-35, -16 + fw), Vector2(-34, -8 + fw)])
	cv.draw_colored_polygon(fl, Color(CY, 0.3))
	outl(fl, CY, 1.0)
	for k in 3:
		var y = -14.5 + k * 2.6 + fw * 0.5
		cv.draw_line(Vector2(-25, y), Vector2(-33.5, y + fw * 0.3), Color(CY, 0.2), 0.6)
	var sk = Vector2(-29.5, -12 + fw * 0.5)
	cv.draw_circle(sk, 2.0, Color(1, 1, 1, 0.9))
	cv.draw_line(sk + Vector2(-3, 2.6), sk + Vector2(3, -2.6), Color(1, 1, 1, 0.8), 0.8)
	cv.draw_line(sk + Vector2(-3, -2.6), sk + Vector2(3, 2.6), Color(1, 1, 1, 0.8), 0.8)
	# 코트 자락 (금단)
	for sd in [-1.0, 1.0]:
		var w = sin(t * 7.0 + sd) * 1.5
		var cp2 = PackedVector2Array([Vector2(-6, 10 * sd), Vector2(-20, (13 + w) * sd), Vector2(-22, (5 + w) * sd), Vector2(-9, 3 * sd)])
		poly(cp2, NV2, K, 1.2)
		cv.draw_line(Vector2(-6, 10 * sd), Vector2(-20, (13 + w) * sd), GD, 1.3)
	# 몸통: 남색 코트 + 금 견장 + 빨간 띠
	var bp = PackedVector2Array([Vector2(8, -6), Vector2(4, -12), Vector2(-8, -12), Vector2(-11, -6), Vector2(-11, 6), Vector2(-8, 12), Vector2(4, 12), Vector2(8, 6)])
	shade(bp, NV, Color(0.6, 0.7, 1.0, 0.6))
	cv.draw_line(Vector2(4, -12), Vector2(4, 12), GD, 1.4)
	cv.draw_line(Vector2(-3, -12), Vector2(-3, 12), RD, 2.6)
	for k in 3:
		cv.draw_circle(Vector2(6.2, -6 + k * 6), 1.1, GD)
	for sd in [-1.0, 1.0]:
		var ep = Vector2(-2, 11.0 * sd)
		cv.draw_colored_polygon(ell(ep, 4.2, 2.4), GD)
		cv.draw_arc(ep, 4.2, 0, TAU, 14, Color("#8a6a1a"), 0.8, true)
		cv.draw_circle(ep + Vector2(0, 1.6 * sd), 0.9, Color("#fff0b0"))
	# 왼쪽 어깨 기계 앵무새
	var pp = Vector2(-1, -14)
	var bob = sin(t * 3.0) * 0.6
	cv.draw_colored_polygon(PackedVector2Array([pp + Vector2(-3, -1), pp + Vector2(-10, -2.5 + sin(t * 9.0)), pp + Vector2(-9, 0.5 + sin(t * 9.0)), pp + Vector2(-3, 2)]), Color("#e0403a"))
	shade(ell(pp + Vector2(0, bob), 4.4, 3.3), Color("#2ab88a"), Color(0.7, 1, 0.9, 0.8), K, 1.0)
	cv.draw_line(pp + Vector2(-1.5, -2.6 + bob), pp + Vector2(0.5, 2.6 + bob), Color("#9aa4b4"), 0.8)
	cv.draw_colored_polygon(PackedVector2Array([pp + Vector2(4, -1.2 + bob), pp + Vector2(7.5, 0.4 + bob), pp + Vector2(4, 1.6 + bob)]), GD)
	cv.draw_circle(pp + Vector2(2.2, -1.1 + bob), 1.0, Color("#ff4a4a"))
	# 갈고리 렌치
	var wa = _throw_ang()
	var wb = Vector2(4, 12)
	var wd = Vector2.from_angle(wa)
	cv.draw_line(wb - wd * 3.0, wb, Color("#6a4a2a"), 3.6)
	cv.draw_line(wb, wb + wd * 13.0, K, 4.6)
	cv.draw_line(wb, wb + wd * 13.0, Color("#d8dce4"), 3.0)
	var hc = wb + wd * 13.0 + wd.orthogonal() * 3.6
	cv.draw_arc(hc, 3.6, wa - PI, wa + 0.5, 12, K, 4.0, true)
	cv.draw_arc(hc, 3.6, wa - PI, wa + 0.5, 12, Color("#d8dce4"), 2.4, true)
	# 삼각 해적 모자 (둥근 세 귀퉁이 · 금 테 · 깃털 · 해골) + 기계 눈
	var hat = PackedVector2Array()
	for i in 30:
		var a = i * TAU / 30.0
		var r = 7.2 + 2.6 * pow(maxf(0.0, cos(3.0 * a)), 4.0)
		hat.append(Vector2(cos(a) * r, sin(a) * r * 0.95) + Vector2(0.5, 0))
	cv.draw_colored_polygon(ell(Vector2(0.5, 0), 11.5, 11.0), Color(0.6, 0.4, 1.0, 0.14))
	var feather = PackedVector2Array([Vector2(-3, -6), Vector2(-12, -10 + sin(t * 5.0)), Vector2(-14, -7.5 + sin(t * 5.0)), Vector2(-4, -3.5)])
	cv.draw_colored_polygon(feather, Color("#ff5a8a"))
	cv.draw_line(Vector2(-3.5, -5), Vector2(-13, -8.8 + sin(t * 5.0)), Color("#ffd0e0"), 0.7)
	shade(hat, HT, Color(0.8, 0.6, 1.0, 0.8), K, 1.4)
	var rim = hat.duplicate()
	for i in rim.size():
		rim[i] = rim[i].lerp(Vector2(0.5, 0), 0.12)
	rim.append(rim[0])
	cv.draw_polyline(rim, GD, 1.2, true)
	cv.draw_colored_polygon(ell(Vector2(0, 0), 4.8, 4.6), Color("#3a1e5e"))
	cv.draw_circle(Vector2(0.5, 0), 2.4, BN)
	cv.draw_circle(Vector2(-0.1, -0.9), 0.6, K)
	cv.draw_circle(Vector2(-0.1, 0.9), 0.6, K)
	cv.draw_line(Vector2(-2.6, -2.8), Vector2(3.6, 2.8), BN, 0.9)
	cv.draw_line(Vector2(-2.6, 2.8), Vector2(3.6, -2.8), BN, 0.9)
	cv.draw_circle(Vector2(8.4, -2.4), 3.8, Color(1, 0.2, 0.3, 0.22))
	cv.draw_circle(Vector2(8.4, -2.4), 2.0, Color("#ff3a4a"))
	cv.draw_circle(Vector2(8.4, -2.4), 0.8, Color(1, 1, 1, 0.95))
	cv.draw_line(Vector2(9.4, -5.5), Vector2(6.2, 5.2), K, 1.1)

# ═════════ 중력술사 전설 (후보) ═════════
func star5(c: Vector2, r: float, col: Color, rot := 0.0) -> void:
	var p = PackedVector2Array()
	for i in 10:
		p.append(c + Vector2.from_angle(rot + i * PI / 5.0 - PI / 2.0) * (r if i % 2 == 0 else r * 0.45))
	cv.draw_colored_polygon(p, col)

# A 별자리 마법사: 별이 박힌 남색 로브 · 별 모자 · 은하 구슬 지팡이 · 주위 별자리 선
func draw_g1(sw := 0, evo := false) -> void:
	var NV = Color("#1a1e4a"); var NV2 = Color("#2a3070"); var GD = Color("#ffd86a"); var SB = Color("#9ad0ff")
	var K = Color("#0c0a14")
	var bob = sin(t * 2.5) * 1.2
	cv.draw_colored_polygon(ell(Vector2(-2, 9), 14, 5), Color(0, 0, 0, 0.3))
	cv.draw_colored_polygon(ell(Vector2(-2, bob), 22, 19), Color(SB, 0.08))
	# 별자리 선 (몸 주위를 천천히 돎)
	var cs = PackedVector2Array()
	for i in 6:
		cs.append(Vector2.from_angle(t * 0.4 + i * 1.05) * (19.0 + (i % 2) * 5.0) + Vector2(-2, bob))
	cv.draw_polyline(cs, Color(SB, 0.45), 0.8, true)
	for q in cs:
		star5(q, 1.8, Color(1, 1, 1, 0.9), t)
	if evo:
		for i in 8:
			var a = t * 0.8 + i * TAU / 8.0
			star5(Vector2(-2, bob) + Vector2.from_angle(a) * 27.0, 2.4, GD, -t * 2.0)
	# 로브 (뒤로 펼쳐진 자락)
	var rb = PackedVector2Array([Vector2(8, 0), Vector2(2, -11), Vector2(-9, -15), Vector2(-16, -9), Vector2(-13, 0), Vector2(-16, 9), Vector2(-9, 15), Vector2(2, 11)])
	for i in rb.size():
		rb[i] += Vector2(0, bob)
	shade(rb, NV, Color(0.6, 0.7, 1.0, 0.7))
	for sp in [Vector2(-8, -9), Vector2(-12, 4), Vector2(-4, 9), Vector2(-3, -4), Vector2(-10, -2)]:
		star5(sp + Vector2(0, bob), 1.4, Color(GD, 0.9), t * 0.5)
	cv.draw_polyline(PackedVector2Array([rb[1], rb[2], rb[3]]), GD, 1.2, true)
	cv.draw_polyline(PackedVector2Array([rb[7], rb[6], rb[5]]), GD, 1.2, true)
	# 지팡이 + 은하 구슬
	var wa = lerpf(0.9, -0.2, maxf(0.0, sl))
	var wb = Vector2(3, 11 + bob)
	var wd = Vector2.from_angle(wa)
	cv.draw_line(wb - wd * 6.0, wb + wd * 14.0, K, 3.6)
	cv.draw_line(wb - wd * 6.0, wb + wd * 14.0, Color("#c8a070"), 2.2)
	var orb = wb + wd * 17.0
	cv.draw_circle(orb, 6.5, Color(SB, 0.25))
	cv.draw_circle(orb, 4.4, Color("#140a30"))
	for k in 3:
		cv.draw_arc(orb, 1.5 + k * 1.1, t * 4.0 + k, t * 4.0 + k + 2.6, 8, [Color("#ff8ae0"), SB, Color.WHITE][k], 0.9, true)
	cv.draw_arc(orb, 4.4, 0, TAU, 14, GD, 1.0, true)
	# 별 모자 (위에서 본 넓은 챙 + 뒤로 꺾인 끝)
	var tip = Vector2(-15, -4 + bob + sin(t * 3.0))
	var tp = PackedVector2Array([Vector2(-2, -5 + bob), tip, Vector2(-2, 5 + bob)])
	cv.draw_colored_polygon(tp, NV)
	outl(tp, K, 1.2)
	var hb = ell(Vector2(0, bob), 9.5, 9.0, 0.0, 24)
	shade(hb, NV2, Color(0.7, 0.8, 1.0, 0.8))
	cv.draw_arc(Vector2(0, bob), 7.5, 0, TAU, 20, GD, 1.1, true)
	cv.draw_colored_polygon(ell(Vector2(-1, bob), 5.0, 4.8), NV)
	cv.draw_arc(Vector2(-1, bob), 5.0, 0, TAU, 16, K, 1.0, true)
	star5(tip, 2.8, GD, t)
	star5(Vector2(-1, bob), 2.4, GD, t * 0.7)
	var gl = 0.7 + 0.3 * sin(t * 5.0)
	cv.draw_circle(Vector2(7, -2 + bob), 1.3, Color(SB, gl))
	cv.draw_circle(Vector2(7, 2 + bob), 1.3, Color(SB, gl))

# B 공허 사신: 찢어진 검은 두건 망토 · 해골 가면 · 큰 낫 · 발밑 공허 눈
func draw_g2(sw := 0, evo := false) -> void:
	var BK = Color("#141018"); var BK2 = Color("#221a2c"); var VR = Color("#c03aff"); var BN = Color("#e8e4f0")
	var K = Color("#0c0a14")
	var bob = sin(t * 2.0) * 1.4
	cv.draw_colored_polygon(ell(Vector2(-2, 9), 15, 5), Color(0, 0, 0, 0.35))
	cv.draw_colored_polygon(ell(Vector2(-2, bob), 22, 19), Color(VR, 0.10))
	if evo:
		for k in 3:
			var a = t * 1.4 + k * TAU / 3.0
			var sp = Vector2(-2, bob) + Vector2.from_angle(a) * 25.0
			cv.draw_circle(sp, 5.0, Color(VR, 0.2))
			poly(ell(sp, 3.2, 3.6), BN, K, 1.0)
			cv.draw_circle(sp + Vector2(1, -1), 0.8, VR)
			cv.draw_circle(sp + Vector2(1, 1), 0.8, VR)
	# 찢어진 망토 자락 (연기처럼 흩어짐)
	var cl = PackedVector2Array([Vector2(7, 0), Vector2(2, -11)])
	for i in 7:
		var y = -11.0 + i * 22.0 / 6.0
		var x = -14.0 - (5.0 if i % 2 == 0 else 0.0) - sin(t * 5.0 + i) * 2.0
		cl.append(Vector2(x, y * 1.15))
	cl.append(Vector2(2, 11))
	for i in cl.size():
		cl[i] += Vector2(0, bob)
	shade(cl, BK, Color(VR, 0.6))
	for k in 4:
		var q = fmod(t * 0.8 + k * 0.25, 1.0)
		cv.draw_circle(Vector2(-16 - q * 10.0, (k - 1.5) * 6.0 + bob), 2.5 * (1.0 - q) + 0.5, Color(BK2, 0.7 * (1.0 - q)))
	# 큰 낫 (평타 때 휘두름)
	var wa = lerpf(1.4, -0.6, maxf(0.0, sl))
	var wb = Vector2(2, 12 + bob)
	var wd = Vector2.from_angle(wa)
	cv.draw_line(wb - wd * 8.0, wb + wd * 16.0, K, 3.4)
	cv.draw_line(wb - wd * 8.0, wb + wd * 16.0, Color("#4a3a5a"), 2.0)
	var head = wb + wd * 16.0
	var bl = PackedVector2Array()
	for i in 9:
		var a = wa - PI / 2.0 - 0.2 + i * 0.22
		bl.append(head + Vector2.from_angle(a) * (12.0 - i * 0.3))
	for i in range(8, -1, -1):
		var a = wa - PI / 2.0 - 0.2 + i * 0.22
		bl.append(head + Vector2.from_angle(a) * (8.0 + i * 0.4) + wd * 1.5)
	cv.draw_colored_polygon(bl, Color("#d8d0e8"))
	outl(bl, K, 1.0)
	cv.draw_polyline(bl.slice(0, 9), Color(VR, 0.9), 1.0, true)
	# 두건 + 해골 가면 + 보라 눈
	var hd = PackedVector2Array([Vector2(9, 0), Vector2(5, -7), Vector2(-4, -8), Vector2(-9, -3), Vector2(-10, 0), Vector2(-9, 3), Vector2(-4, 8), Vector2(5, 7)])
	for i in hd.size():
		hd[i] += Vector2(0, bob)
	shade(hd, BK2, Color(VR, 0.5))
	poly(ell(Vector2(5.5, bob), 4.2, 4.6), BN, K, 1.0)
	var gl = 0.7 + 0.3 * sin(t * 6.0)
	cv.draw_circle(Vector2(6.5, -1.6 + bob), 1.2, Color(VR, gl))
	cv.draw_circle(Vector2(6.5, 1.6 + bob), 1.2, Color(VR, gl))
	cv.draw_circle(Vector2(6.5, bob), 5.5, Color(VR, 0.12 * gl))

# C 시간의 시계공: 금빛 시계 후광 · 톱니 망토 · 모래시계 · 시곗바늘 지팡이
func draw_g3(sw := 0, evo := false) -> void:
	var BR = Color("#c8913a"); var GD = Color("#ffd86a"); var TL = Color("#2a8a8a"); var CR = Color("#f4ecd8")
	var K = Color("#0c0a14")
	var bob = sin(t * 2.5) * 1.0
	cv.draw_colored_polygon(ell(Vector2(-2, 9), 14, 5), Color(0, 0, 0, 0.3))
	# 등 뒤 시계판 후광 (바늘이 돎)
	var hc = Vector2(-6, bob)
	cv.draw_circle(hc, 17.0, Color(GD, 0.12))
	cv.draw_arc(hc, 16.0, 0, TAU, 40, Color(GD, 0.8), 1.4, true)
	for i in 12:
		var a = i * TAU / 12.0
		cv.draw_line(hc + Vector2.from_angle(a) * 13.5, hc + Vector2.from_angle(a) * (15.5 if i % 3 else 12.0), Color(GD, 0.8), 1.0)
	cv.draw_line(hc, hc + Vector2.from_angle(t * 2.0) * 12.0, Color(GD, 0.9), 1.2)
	cv.draw_line(hc, hc + Vector2.from_angle(t * 0.25) * 8.0, Color(GD, 0.9), 1.8)
	if evo:
		cv.draw_arc(hc, 22.0, 0, TAU, 48, Color(TL, 0.8), 1.2, true)
		for i in 4:
			var gp = hc + Vector2.from_angle(-t * 0.8 + i * PI / 2.0) * 22.0
			for k in 8:
				cv.draw_line(gp, gp + Vector2.from_angle(k * PI / 4.0 + t * 3.0) * 3.6, BR, 1.6)
			cv.draw_circle(gp, 2.4, BR)
			cv.draw_circle(gp, 1.0, K)
	# 톱니 망토 (청록 + 금 톱니 테)
	var cl = PackedVector2Array([Vector2(8, 0), Vector2(2, -11), Vector2(-8, -13), Vector2(-13, -6), Vector2(-13, 6), Vector2(-8, 13), Vector2(2, 11)])
	for i in cl.size():
		cl[i] += Vector2(0, bob)
	shade(cl, TL, Color(0.6, 1.0, 0.95, 0.7))
	for i in 5:
		var gp = Vector2(-11 + i * 0.0, -8 + i * 4.0 + bob)
		cv.draw_circle(gp, 1.4, GD)
	# 모래시계 (허리)
	var hg = Vector2(-2, -9 + bob)
	cv.draw_colored_polygon(PackedVector2Array([hg + Vector2(-3, -3), hg + Vector2(3, -3), hg + Vector2(0, 0)]), Color("#e8d090"))
	cv.draw_colored_polygon(PackedVector2Array([hg + Vector2(-3, 3), hg + Vector2(3, 3), hg + Vector2(0, 0)]), Color("#e8d090", 0.5))
	outl(PackedVector2Array([hg + Vector2(-3, -3), hg + Vector2(3, -3), hg + Vector2(-3, 3), hg + Vector2(3, 3)]), BR, 1.0)
	# 시곗바늘 지팡이
	var wa = lerpf(0.9, -0.2, maxf(0.0, sl))
	var wb = Vector2(3, 11 + bob)
	var wd = Vector2.from_angle(wa)
	var wo = wd.orthogonal()
	cv.draw_line(wb - wd * 5.0, wb + wd * 12.0, K, 3.4)
	cv.draw_line(wb - wd * 5.0, wb + wd * 12.0, BR, 2.0)
	cv.draw_colored_polygon(PackedVector2Array([wb + wd * 12.0 - wo * 3.0, wb + wd * 20.0, wb + wd * 12.0 + wo * 3.0, wb + wd * 10.0]), GD)
	outl(PackedVector2Array([wb + wd * 12.0 - wo * 3.0, wb + wd * 20.0, wb + wd * 12.0 + wo * 3.0, wb + wd * 10.0]), K, 0.8)
	# 머리: 크림색 가면 + 외알 안경 + 금 관
	var hd = ell(Vector2(1, bob), 7.5, 7.0)
	shade(hd, CR, Color(1, 1, 1, 0.9))
	for i in 5:
		var a = PI * 0.6 + i * 0.2
		cv.draw_line(Vector2(1, bob) + Vector2.from_angle(a) * 7.0, Vector2(1, bob) + Vector2.from_angle(a) * 9.5, GD, 1.6)
		cv.draw_line(Vector2(1, bob) + Vector2.from_angle(-a) * 7.0, Vector2(1, bob) + Vector2.from_angle(-a) * 9.5, GD, 1.6)
	cv.draw_arc(Vector2(5.5, -2 + bob), 2.4, 0, TAU, 12, GD, 1.2, true)
	cv.draw_circle(Vector2(5.5, -2 + bob), 1.4, Color(TL, 0.9))
	cv.draw_circle(Vector2(5.5, 2.2 + bob), 1.0, K)
