import os
# 아이템 아이콘 아틀라스 만들기 (아이템마다 전용 그림) → assets/items.png + scripts/item_atlas.gd
# 좌표는 0~100 단위로 그리고, 4배 크기로 그린 뒤 줄여서 부드럽게 만들어요.
import math, sys
from PIL import Image, ImageDraw, ImageFilter

PX = 128          # 아이콘 한 칸 크기 (최종)
SS = 4            # 슈퍼샘플
C = PX * SS
K = (14, 16, 24, 255)   # 외곽선


def hx(s, a=255):
    s = s.lstrip('#')
    return (int(s[0:2], 16), int(s[2:4], 16), int(s[4:6], 16), a)


def mix(a, b, t):
    return tuple(int(a[i] + (b[i] - a[i]) * t) for i in range(4))


def lt(c, t=0.35):
    return mix(c, (255, 255, 255, c[3]), t)


def dk(c, t=0.35):
    return mix(c, (0, 0, 0, c[3]), t)


class P:
    """그리기 도우미 (0~100 좌표)"""
    def __init__(s):
        s.im = Image.new('RGBA', (C, C), (0, 0, 0, 0))
        s.d = ImageDraw.Draw(s.im)

    def q(s, pts):
        return [(x * C / 100.0, y * C / 100.0) for x, y in pts]

    def poly(s, pts, fill, ol=True, w=3.2):
        p = s.q(pts)
        if ol:
            s.d.polygon(p, fill=K, outline=K, width=int(w * SS * 1.3))
            s.d.line(p + [p[0]], fill=K, width=int(w * SS * 1.3), joint='curve')
        s.d.polygon(p, fill=fill)

    def circ(s, x, y, r, fill, ol=True, w=3.2):
        f = C / 100.0
        if ol:
            rr = r + w * 0.55
            s.d.ellipse([(x - rr) * f, (y - rr) * f, (x + rr) * f, (y + rr) * f], fill=K)
        s.d.ellipse([(x - r) * f, (y - r) * f, (x + r) * f, (y + r) * f], fill=fill)

    def ell(s, x, y, rx, ry, fill, ol=True, w=3.2):
        f = C / 100.0
        if ol:
            e = w * 0.55
            s.d.ellipse([(x - rx - e) * f, (y - ry - e) * f, (x + rx + e) * f, (y + ry + e) * f], fill=K)
        s.d.ellipse([(x - rx) * f, (y - ry) * f, (x + rx) * f, (y + ry) * f], fill=fill)

    def ring(s, x, y, r, col, w=4, ol=True):
        f = C / 100.0
        if ol:
            s.d.ellipse([(x - r) * f, (y - r) * f, (x + r) * f, (y + r) * f], outline=K, width=int((w + 2.4) * f))
        s.d.ellipse([(x - r) * f, (y - r) * f, (x + r) * f, (y + r) * f], outline=col, width=int(w * f))

    def arc(s, x, y, r, a0, a1, col, w=4, ol=True):
        f = C / 100.0
        bb = [(x - r) * f, (y - r) * f, (x + r) * f, (y + r) * f]
        if ol:
            s.d.arc(bb, a0, a1, fill=K, width=int((w + 2.4) * f))
        s.d.arc(bb, a0, a1, fill=col, width=int(w * f))

    def line(s, pts, col, w=4, ol=True):
        p = s.q(pts)
        f = C / 100.0
        if ol:
            s.d.line(p, fill=K, width=int((w + 2.6) * f), joint='curve')
            for (x, y) in p:
                r = (w + 2.6) * f / 2
                s.d.ellipse([x - r, y - r, x + r, y + r], fill=K)
        s.d.line(p, fill=col, width=int(w * f), joint='curve')
        for (x, y) in p:
            r = w * f / 2
            s.d.ellipse([x - r, y - r, x + r, y + r], fill=col)

    def rect(s, x0, y0, x1, y1, fill, ol=True, r=0):
        f = C / 100.0
        if ol:
            e = 1.8
            s.d.rounded_rectangle([(x0 - e) * f, (y0 - e) * f, (x1 + e) * f, (y1 + e) * f], radius=(r + e) * f, fill=K)
        s.d.rounded_rectangle([x0 * f, y0 * f, x1 * f, y1 * f], radius=r * f, fill=fill)

    def glow(s, x, y, r, col, a=110):
        g = Image.new('RGBA', (C, C), (0, 0, 0, 0))
        gd = ImageDraw.Draw(g)
        f = C / 100.0
        gd.ellipse([(x - r) * f, (y - r) * f, (x + r) * f, (y + r) * f], fill=(col[0], col[1], col[2], a))
        g = g.filter(ImageFilter.GaussianBlur(r * f * 0.45))
        s.im = Image.alpha_composite(g, s.im)
        s.d = ImageDraw.Draw(s.im)

    def spark(s, x, y, r, col=(255, 255, 255, 255)):
        s.poly([(x, y - r), (x + r * 0.28, y - r * 0.28), (x + r, y), (x + r * 0.28, y + r * 0.28), (x, y + r), (x - r * 0.28, y + r * 0.28), (x - r, y), (x - r * 0.28, y - r * 0.28)], col, ol=False)

    def star(s, x, y, r, col, n=5, inner=0.45, rot=-90, ol=True):
        pts = []
        for i in range(n * 2):
            a = math.radians(rot + i * 180 / n)
            rr = r if i % 2 == 0 else r * inner
            pts.append((x + math.cos(a) * rr, y + math.sin(a) * rr))
        s.poly(pts, col, ol=ol)

    def done(s):
        return s.im.resize((PX, PX), Image.LANCZOS)


def ngon(x, y, r, n, rot=-90):
    return [(x + math.cos(math.radians(rot + i * 360 / n)) * r, y + math.sin(math.radians(rot + i * 360 / n)) * r) for i in range(n)]


STEEL = hx('#c8d0dc'); STEEL_D = hx('#7a8494'); GOLD = hx('#ffcc44'); GOLD_D = hx('#b8862a')
PURP = hx('#a070ff'); RED = hx('#ff4a5a'); GRN = hx('#4cd06a'); CYAN = hx('#5ae0ff'); ORG = hx('#ff9a3a')
WHITE = (255, 255, 255, 255); WOOD = hx('#8a5a32')

# ── 공통 부품 ──
def blade(p, x0, y0, x1, y1, w, col=STEEL, edge=True):
    # 칼날: (x0,y0)=손잡이 쪽, (x1,y1)=끝
    dx, dy = x1 - x0, y1 - y0
    L = math.hypot(dx, dy); ux, uy = dx / L, dy / L; nx, ny = -uy, ux
    pts = [(x0 + nx * w, y0 + ny * w), (x1 - ux * w * 1.6 + nx * w * 0.8, y1 - uy * w * 1.6 + ny * w * 0.8), (x1, y1),
           (x1 - ux * w * 1.6 - nx * w * 0.8, y1 - uy * w * 1.6 - ny * w * 0.8), (x0 - nx * w, y0 - ny * w)]
    p.poly(pts, col)
    if edge:
        p.poly([(x0 + nx * w * 0.2, y0 + ny * w * 0.2), (x1 - ux * w * 1.6 + nx * w * 0.2, y1 - uy * w * 1.6 + ny * w * 0.2), (x1, y1),
                (x1 - ux * w * 1.6 - nx * w * 0.75, y1 - uy * w * 1.6 - ny * w * 0.75), (x0 - nx * w * 0.9, y0 - ny * w * 0.9)], lt(col, 0.45), ol=False)


def hilt(p, x, y, ang, col=GOLD, grip=WOOD, L=16, gw=12):
    ux, uy = math.cos(math.radians(ang)), math.sin(math.radians(ang)); nx, ny = -uy, ux
    p.line([(x - nx * gw, y - ny * gw), (x + nx * gw, y + ny * gw)], col, 5)
    p.line([(x, y), (x - ux * L, y - uy * L)], grip, 5.5)
    p.circ(x - ux * (L + 3), y - uy * (L + 3), 3.6, col)


def crystal(p, x, y, h, w, col):
    p.poly([(x, y - h), (x + w, y - h * 0.35), (x + w * 0.7, y + h * 0.6), (x, y + h), (x - w * 0.7, y + h * 0.6), (x - w, y - h * 0.35)], col)
    p.poly([(x, y - h), (x + w, y - h * 0.35), (x, y - h * 0.1)], lt(col, 0.5), ol=False)
    p.poly([(x, y - h * 0.1), (x - w * 0.7, y + h * 0.6), (x, y + h)], dk(col, 0.25), ol=False)


def heart(p, x, y, r, col):
    pts = []
    for i in range(48):
        t = i / 48 * 2 * math.pi
        hx_ = 16 * math.sin(t) ** 3
        hy_ = -(13 * math.cos(t) - 5 * math.cos(2 * t) - 2 * math.cos(3 * t) - math.cos(4 * t))
        pts.append((x + hx_ * r / 16, y + hy_ * r / 16))
    p.poly(pts, col)
    p.ell(x - r * 0.38, y - r * 0.35, r * 0.22, r * 0.15, lt(col, 0.55), ol=False)


def gear(p, x, y, r, col, n=8, hole=True):
    pts = []
    for i in range(n * 4):
        a = math.radians(i * 360 / (n * 4))
        rr = r if (i % 4) in (1, 2) else r * 0.78
        pts.append((x + math.cos(a) * rr, y + math.sin(a) * rr))
    p.poly(pts, col)
    if hole:
        p.circ(x, y, r * 0.32, dk(col, 0.5))


def bolt(p, x, y, s, col=hx('#ffe14a')):
    p.poly([(x + 2 * s, y - 10 * s), (x - 5 * s, y + 1 * s), (x, y + 1 * s), (x - 2 * s, y + 10 * s), (x + 5 * s, y - 1 * s), (x, y - 1 * s)], col)


def flame(p, x, y, s, c1=ORG, c2=hx('#ffe14a')):
    p.poly([(x, y - 14 * s), (x + 7 * s, y - 4 * s), (x + 8 * s, y + 5 * s), (x + 3 * s, y + 10 * s), (x - 3 * s, y + 10 * s), (x - 8 * s, y + 5 * s), (x - 6 * s, y - 3 * s), (x - 2 * s, y - 1 * s)], c1)
    p.poly([(x, y - 4 * s), (x + 4 * s, y + 3 * s), (x + 2 * s, y + 8 * s), (x - 2 * s, y + 8 * s), (x - 4 * s, y + 4 * s)], c2, ol=False)


def shield_shape(x, y, w, h):
    return [(x - w, y - h * 0.7), (x, y - h), (x + w, y - h * 0.7), (x + w * 0.85, y + h * 0.2), (x, y + h), (x - w * 0.85, y + h * 0.2)]


def wing(p, x, y, s, flip=1, col=WHITE):
    pts = [(x, y), (x + flip * 16 * s, y - 12 * s), (x + flip * 24 * s, y - 14 * s), (x + flip * 20 * s, y - 7 * s), (x + flip * 24 * s, y - 4 * s),
           (x + flip * 18 * s, y + 1 * s), (x + flip * 21 * s, y + 5 * s), (x + flip * 10 * s, y + 6 * s)]
    p.poly(pts, col)


def chip_base(p, x, y, r, body, pins=GOLD):
    for i in range(4):
        o = -r * 0.6 + i * r * 0.4
        p.rect(x + o - 2, y - r - 7, x + o + 2, y - r + 2, pins, r=1)
        p.rect(x + o - 2, y + r - 2, x + o + 2, y + r + 7, pins, r=1)
        p.rect(x - r - 7, y + o - 2, x - r + 2, y + o + 2, pins, r=1)
        p.rect(x + r - 2, y + o - 2, x + r + 7, y + o + 2, pins, r=1)
    p.rect(x - r, y - r, x + r, y + r, body, r=4)


def boot(p, x, y, s, col):
    p.poly([(x - 8 * s, y - 16 * s), (x + 4 * s, y - 16 * s), (x + 5 * s, y + 2 * s), (x + 16 * s, y + 6 * s), (x + 16 * s, y + 13 * s), (x - 9 * s, y + 13 * s)], col)
    p.poly([(x - 9 * s, y + 9 * s), (x + 16 * s, y + 9 * s), (x + 16 * s, y + 13 * s), (x - 9 * s, y + 13 * s)], dk(col, 0.4), ol=False)
    p.line([(x - 8 * s, y - 12 * s), (x + 4 * s, y - 12 * s)], lt(col, 0.4), 3, ol=False)


def vest(p, x, y, s, col):
    p.poly([(x - 16 * s, y - 14 * s), (x - 6 * s, y - 18 * s), (x, y - 10 * s), (x + 6 * s, y - 18 * s), (x + 16 * s, y - 14 * s), (x + 18 * s, y + 16 * s), (x - 18 * s, y + 16 * s)], col)
    p.line([(x, y - 9 * s), (x, y + 15 * s)], dk(col, 0.35), 2.5, ol=False)
    p.line([(x - 13 * s, y + 2 * s), (x - 3 * s, y + 2 * s)], dk(col, 0.25), 2.5, ol=False)
    p.line([(x + 3 * s, y + 2 * s), (x + 13 * s, y + 2 * s)], dk(col, 0.25), 2.5, ol=False)


def crown(p, x, y, s, col, gem=RED):
    p.poly([(x - 20 * s, y + 10 * s), (x - 22 * s, y - 12 * s), (x - 10 * s, y - 2 * s), (x, y - 16 * s), (x + 10 * s, y - 2 * s), (x + 22 * s, y - 12 * s), (x + 20 * s, y + 10 * s)], col)
    p.rect(x - 20 * s, y + 6 * s, x + 20 * s, y + 13 * s, dk(col, 0.2), r=1.5)
    p.circ(x, y + 9.5 * s, 3.2 * s, gem)
    for gx in (-22, 0, 22):
        p.circ(x + gx * s, y + (-16 if gx == 0 else -12) * s, 3 * s, lt(col, 0.4))


def robot_chip(p, col, emblem):
    chip_base(p, 50, 52, 24, dk(col, 0.55), pins=lt(col, 0.2))
    p.rect(30, 32, 70, 72, dk(col, 0.35), ol=False, r=3)
    for (a, b) in [((30, 44), (38, 44)), ((62, 60), (70, 60)), ((44, 32), (44, 38)), ((56, 66), (56, 72))]:
        p.line([a, b], lt(col, 0.1), 2, ol=False)
    emblem(p)


# ═════════ 아이템별 그림 ═════════
D = {}
def ic(name):
    def w(f):
        D[name] = f
        return f
    return w

# ── 재료 (단순한 물건 하나) ──
@ic('m_blade')
def _(p):
    blade(p, 34, 66, 72, 28, 7); hilt(p, 34, 66, -45, GOLD_D, WOOD, 12, 8)
@ic('m_crystal')
def _(p):
    crystal(p, 54, 50, 26, 15, PURP); crystal(p, 34, 62, 13, 8, lt(PURP, 0.15))
@ic('m_plate')
def _(p):
    p.rect(24, 28, 76, 74, STEEL, r=6); p.rect(28, 32, 72, 44, lt(STEEL, 0.3), ol=False, r=4)
    for (x, y) in [(31, 35), (69, 35), (31, 67), (69, 67)]: p.circ(x, y, 3, STEEL_D, w=2)
@ic('m_cell')
def _(p):
    p.rect(34, 26, 66, 78, hx('#2a3a30'), r=5); p.rect(43, 19, 57, 27, STEEL, r=2)
    p.rect(38, 50, 62, 74, GRN, ol=False, r=3); p.rect(38, 30, 62, 46, hx('#1a2a20'), ol=False, r=3)
    bolt(p, 50, 56, 0.9, hx('#e8ffe8'))
@ic('m_chip')
def _(p):
    chip_base(p, 50, 50, 20, hx('#3a3420')); p.rect(38, 38, 62, 62, GOLD, ol=False, r=3)
    p.poly([(42, 56), (52, 44), (52, 50), (60, 50), (50, 62), (50, 56)], hx('#3a3420'), ol=False)
@ic('m_lens')
def _(p):
    p.circ(50, 50, 24, STEEL_D); p.circ(50, 50, 18, RED); p.circ(50, 50, 10, dk(RED, 0.3), ol=False)
    p.ell(42, 41, 6, 4, (255, 255, 255, 200), ol=False)
@ic('m_fan')
def _(p):
    p.circ(50, 50, 26, hx('#24303c'))
    for i in range(5):
        a = math.radians(i * 72)
        p.poly([(50, 50), (50 + math.cos(a) * 22, 50 + math.sin(a) * 22), (50 + math.cos(a + 0.7) * 19, 50 + math.sin(a + 0.7) * 19)], hx('#9ae8ff'), w=2)
    p.circ(50, 50, 6, STEEL)
@ic('m_motor')
def _(p):
    p.rect(26, 36, 66, 66, hx('#3a7ab0'), r=6); p.rect(66, 44, 78, 58, STEEL, r=2)
    for x in (34, 42, 50, 58): p.line([(x, 38), (x, 64)], hx('#5ad8ff'), 2.5, ol=False)
    p.line([(78, 51), (84, 51)], STEEL, 4)

# ── 하위 (물건 + 장식 하나) ──
@ic('k_saw')
def _(p):
    blade(p, 30, 70, 74, 26, 8, hx('#e0e6ee'))
    for i in range(5):
        t = 0.2 + i * 0.14; x, y = 30 + 44 * t, 70 - 44 * t
        p.poly([(x + 5, y + 5), (x + 11, y + 1), (x + 9, y + 9)], hx('#ffb04a'), w=2)
    hilt(p, 30, 70, -45, hx('#ffb04a'), dk(WOOD, 0.2), 12, 9)
@ic('k_fang')
def _(p):
    for (x, fl) in [(38, 1), (62, -1)]:
        p.poly([(x - 9, 24), (x + 9, 24), (x + 7 * fl * 0.2 + 4, 52), (x + fl * 4, 74), (x - 6, 50)], hx('#f4f0e4'))
        p.poly([(x - 6, 26), (x + 2, 26), (x - 3, 48)], WHITE, ol=False)
    p.rect(24, 16, 76, 26, hx('#a83a4a'), r=4)
    p.poly([(60, 74), (66, 82), (62, 90), (56, 86), (56, 80)], hx('#ff3a4a'))
@ic('k_scope')
def _(p):
    p.poly([(20, 58), (66, 36), (72, 46), (26, 68)], hx('#3a4250'))
    p.circ(72, 40, 12, STEEL_D); p.circ(72, 40, 8, RED, w=2)
    p.line([(72, 33), (72, 47)], (255, 255, 255, 220), 1.5, ol=False); p.line([(65, 40), (79, 40)], (255, 255, 255, 220), 1.5, ol=False)
    p.rect(36, 60, 44, 72, STEEL_D, r=2)
@ic('k_amp')
def _(p):
    p.ring(50, 52, 24, STEEL, 6); crystal(p, 50, 50, 18, 11, PURP)
    for a in (210, 330, 90):
        r = math.radians(a); p.line([(50 + math.cos(r) * 28, 52 + math.sin(r) * 28), (50 + math.cos(r) * 36, 52 + math.sin(r) * 36)], hx('#e0c0ff'), 3)
@ic('k_voidc')
def _(p):
    p.glow(50, 50, 30, hx('#7a4aff'), 120)
    p.circ(50, 50, 18, hx('#1a0a30')); p.arc(50, 50, 25, 200, 340, hx('#c08cff'), 4); p.arc(50, 50, 25, 20, 160, hx('#7a4aff'), 4)
    p.circ(44, 44, 4, (220, 200, 255, 230), ol=False)
@ic('k_vest')
def _(p):
    vest(p, 50, 52, 1.3, STEEL)
@ic('k_thorn')
def _(p):
    vest(p, 50, 54, 1.2, hx('#7a9a50'))
    for (x, y, a) in [(24, 30, 200), (76, 30, 340), (22, 56, 180), (78, 56, 0), (50, 24, 270)]:
        r = math.radians(a); p.poly([(x + math.cos(r + 1.4) * 4, y + math.sin(r + 1.4) * 4), (x + math.cos(r) * 12, y + math.sin(r) * 12), (x + math.cos(r - 1.4) * 4, y + math.sin(r - 1.4) * 4)], hx('#c8f080'), w=2)
@ic('k_belt')
def _(p):
    p.rect(14, 42, 86, 60, hx('#6a4a2a'), r=4); p.line([(14, 46), (86, 46)], hx('#8a6a4a'), 2, ol=False)
    p.rect(38, 36, 62, 66, GOLD, r=4); p.rect(44, 42, 56, 60, hx('#6a4a2a'), ol=False, r=2); p.line([(50, 44), (50, 58)], STEEL, 3)
@ic('k_boots')
def _(p):
    boot(p, 46, 52, 1.6, hx('#3a8ad0')); wing(p, 34, 36, 0.8, -1, hx('#dff6ff'))
@ic('k_lance')
def _(p):
    p.line([(20, 80), (60, 40)], WOOD, 6)
    p.poly([(56, 44), (60, 30), (82, 18), (70, 40)], hx('#e0e6ee')); p.poly([(60, 30), (82, 18), (66, 36)], WHITE, ol=False)
    p.line([(52, 40), (64, 52)], hx('#ff5a6a'), 4)
@ic('k_wingm')
def _(p):
    p.poly([(30, 80), (34, 60), (46, 36), (66, 18), (74, 22), (66, 44), (52, 64), (36, 76)], hx('#b88aff'))
    for i in range(4): p.line([(36 + i * 7, 70 - i * 11), (46 + i * 7, 66 - i * 11)], hx('#7a4aff'), 2, ol=False)
    p.line([(30, 82), (60, 34)], hx('#e8d8ff'), 2.5, ol=False)
    p.spark(70, 60, 7, hx('#e0c8ff'))
@ic('k_prism')
def _(p):
    p.glow(50, 50, 30, hx('#d08aff'), 110)
    p.ring(50, 50, 24, hx('#c8ccd8'), 6)
    p.circ(50, 50, 20, (208, 138, 255, 170))
    p.star(50, 50, 13, hx('#ff8ab0'), 4, 0.35, rot=-90)
    p.circ(43, 43, 4, (255, 255, 255, 220), ol=False)
@ic('c_nova')
def _(p):
    p.glow(50, 50, 38, hx('#e08aff'), 120)
    p.star(50, 50, 36, hx('#ffd0f0'), 8, 0.32)
    p.star(50, 50, 24, hx('#e08aff'), 4, 0.35, rot=-45)
    p.circ(50, 50, 9, WHITE)
    p.spark(24, 26, 5, hx('#ffe0f8')); p.spark(78, 74, 5, hx('#ffe0f8'))
@ic('c_comet')
def _(p):
    p.glow(58, 58, 34, hx('#8ab0ff'), 110)
    p.line([(18, 18), (56, 56)], (138, 176, 255, 160), 12, ol=False)
    p.line([(26, 26), (56, 56)], (230, 236, 255, 230), 5, ol=False)
    p.circ(60, 60, 15, hx('#6a7aff')); p.circ(60, 60, 9, hx('#e8ecff'), ol=False)
    p.spark(80, 34, 5, hx('#d8e0ff'))
@ic('k_regen')
def _(p):
    p.arc(50, 50, 27, 200, 340, GRN, 5); p.arc(50, 50, 27, 20, 160, GRN, 5)
    p.poly([(77, 40), (80, 52), (70, 48)], GRN, w=2); p.poly([(23, 60), (20, 48), (30, 52)], GRN, w=2)
    p.rect(44, 34, 56, 66, WHITE, r=2); p.rect(34, 44, 66, 56, WHITE, r=2); p.rect(46, 36, 54, 64, GRN, ol=False, r=1); p.rect(36, 46, 64, 54, GRN, ol=False, r=1)
@ic('k_cloak')
def _(p):
    p.poly([(50, 16), (68, 28), (74, 60), (82, 84), (60, 78), (50, 84), (40, 78), (18, 84), (26, 60), (32, 28)], hx('#3a4a6a'))
    p.poly([(50, 22), (62, 32), (58, 46), (42, 46), (38, 32)], hx('#141a28'), ol=False)
    p.circ(45, 38, 2.2, CYAN, ol=False); p.circ(55, 38, 2.2, CYAN, ol=False)
    p.line([(26, 64), (18, 70)], (200, 230, 255, 160), 2, ol=False); p.line([(76, 64), (84, 70)], (200, 230, 255, 160), 2, ol=False)
@ic('k_coil')
def _(p):
    for i in range(6):
        y = 30 + i * 8; p.ell(50, y, 18, 5, hx('#d88a3a'), w=2.4)
    p.rect(46, 20, 54, 80, STEEL_D, r=2)
    bolt(p, 76, 30, 0.8); bolt(p, 24, 64, 0.7)
@ic('k_magnet')
def _(p):
    p.arc(50, 46, 22, 180, 360, RED, 12)
    p.rect(22, 44, 34, 66, RED, r=1); p.rect(66, 44, 78, 66, RED, r=1)
    p.rect(22, 60, 34, 70, STEEL, r=1); p.rect(66, 60, 78, 70, STEEL, r=1)
    p.circ(50, 72, 8, GOLD); p.circ(50, 72, 4, GOLD_D, ol=False)

@ic('k_vamp')
def _(p):
    p.circ(50, 46, 24, STEEL_D); p.circ(50, 46, 18, hx('#c8102e')); p.circ(50, 46, 9, dk(RED, 0.4), ol=False)
    p.ell(42, 37, 6, 4, (255, 255, 255, 200), ol=False)
    p.poly([(50, 70), (57, 80), (50, 90), (43, 80)], hx('#ff3a4a'))
@ic('k_bloodc')
def _(p):
    chip_base(p, 50, 50, 20, hx('#3a1a22')); p.rect(38, 38, 62, 62, hx('#d83a5a'), ol=False, r=3)
    p.poly([(50, 40), (57, 50), (50, 60), (43, 50)], hx('#ffd0d8'), ol=False)

@ic('g_echo')
def _(p):
    p.glow(50, 50, 34, hx('#ff7a3a'), 100)
    for r in (34, 24): p.arc(50, 50, r, 200, 520, hx('#ffb07a') if r == 34 else hx('#ff7a3a'), 5)
    crystal(p, 50, 50, 14, 9, hx('#ff5a3a'))
@ic('s_steady')
def _(p):
    p.glow(50, 50, 34, hx('#5fe0e6'), 100)
    p.ring(50, 50, 26, hx('#5fe0e6'), 4); p.ring(50, 50, 14, hx('#dffcff'), 3)
    for (a, b, c, d) in [(50, 14, 50, 32), (50, 68, 50, 86), (14, 50, 32, 50), (68, 50, 86, 50)]: p.line([(a, b), (c, d)], WHITE, 3)
    p.circ(50, 50, 4, RED)
@ic('n_static')
def _(p):
    p.glow(50, 50, 34, hx('#ffd25a'), 100)
    p.rect(30, 30, 70, 74, hx('#3a3a48'), r=8); p.rect(40, 20, 60, 30, STEEL, r=3)
    bolt(p, 50, 52, 1.4); bolt(p, 80, 30, 0.6, hx('#9ad8ff')); bolt(p, 20, 70, 0.6, hx('#9ad8ff'))
@ic('m_chain')
def _(p):
    p.glow(50, 50, 34, hx('#ff9a4a'), 100)
    for (x, y, s) in [(36, 60, 1.0), (60, 42, 0.8), (70, 66, 0.6)]:
        p.circ(x, y, 12 * s, hx('#5a4a3e')); p.line([(x - 6 * s, y), (x + 5 * s, y - 3 * s)], ORG, 2.5, ol=False)
    p.line([(36, 48), (34, 34), (42, 26)], hx('#3a2a1a'), 2.5); p.circ(42, 25, 4, hx('#ffe14a'), ol=False)
@ic('d_beat')
def _(p):
    p.glow(50, 50, 34, GRN, 100)
    heart(p, 50, 48, 22, hx('#6ae08a'))
    p.line([(18, 54), (34, 54), (40, 40), (48, 66), (56, 46), (62, 54), (82, 54)], WHITE, 3, ol=False)
@ic('p_valve')
def _(p):
    p.glow(50, 50, 34, hx('#ff7a3a'), 100)
    p.rect(22, 42, 78, 58, STEEL_D, r=4); p.circ(50, 50, 16, hx('#c84a2a')); p.circ(50, 50, 8, STEEL, ol=False)
    for a in range(0, 360, 60):
        r = math.radians(a); p.line([(50, 50), (50 + math.cos(r) * 15, 50 + math.sin(r) * 15)], hx('#ffd0b0'), 2.5, ol=False)
    flame(p, 82, 34, 0.7)

@ic('y_judge')
def _(p):
    p.glow(50, 50, 42, hx('#ffe14a'), 130)
    blade(p, 50, 88, 50, 10, 11, hx('#fff6c8')); p.line([(50, 16), (50, 74)], hx('#ffb020'), 3, ol=False)
    p.poly([(24, 72), (50, 78), (76, 72), (70, 82), (30, 82)], GOLD)
    p.rect(46, 82, 54, 94, hx('#3a2a10'), r=2)
    p.spark(72, 26, 10); p.spark(28, 40, 7)
@ic('y_storm')
def _(p):
    p.glow(50, 50, 42, hx('#7ad8ff'), 130)
    for r in (34, 24, 14): p.arc(50, 50, r, 30 + r * 3, 300 + r * 3, hx('#bfeaff') if r != 24 else hx('#5ab0ff'), 4)
    bolt(p, 50, 52, 1.6); bolt(p, 22, 28, 0.6, hx('#ffffff')); bolt(p, 78, 74, 0.6, hx('#ffffff'))
@ic('y_crown')
def _(p):
    p.glow(50, 50, 42, hx('#e0102e'), 130)
    p.poly([(18, 70), (22, 32), (36, 52), (50, 24), (64, 52), (78, 32), (82, 70)], hx('#c8102e'))
    p.rect(18, 66, 82, 78, GOLD, r=3)
    for x in (30, 50, 70): p.poly([(x, 64), (x + 4, 70), (x, 76), (x - 4, 70)], hx('#ff4a5a'))
    p.poly([(50, 82), (56, 90), (50, 98), (44, 90)], hx('#ff2a3a'))
@ic('y_fort')
def _(p):
    p.glow(50, 50, 42, hx('#6ad07a'), 120)
    p.poly([(20, 30), (50, 18), (80, 30), (78, 62), (50, 88), (22, 62)], hx('#4a7a52'))
    p.poly([(30, 36), (50, 28), (70, 36), (68, 58), (50, 76), (32, 58)], hx('#8ae08a'))
    heart(p, 50, 50, 13, RED)
    for x in (24, 76): p.poly([(x - 4, 30), (x, 18), (x + 4, 30)], hx('#d0e8a0'))
@ic('y_star')
def _(p):
    p.glow(50, 50, 44, hx('#8a5aff'), 140)
    p.circ(50, 50, 22, hx('#120820')); p.ring(50, 50, 22, hx('#b08aff'), 3); p.ring(50, 50, 32, hx('#6a3ad0'), 2)
    pts = []
    for i in range(10):
        a = math.radians(i * 36 - 90); r = 16 if i % 2 == 0 else 7
        pts.append((50 + math.cos(a) * r, 50 + math.sin(a) * r))
    p.poly(pts, hx('#e0d0ff'))
@ic('y_grail')
def _(p):
    p.glow(50, 50, 42, hx('#5ad88a'), 130)
    p.poly([(28, 22), (72, 22), (66, 46), (50, 56), (34, 46)], GOLD)
    p.poly([(32, 26), (68, 26), (64, 40), (36, 40)], hx('#5ad88a'), ol=False)
    p.rect(46, 56, 54, 76, GOLD, r=2); p.rect(34, 76, 66, 84, GOLD, r=3)
    flame(p, 50, 18, 0.6, hx('#ff6a3a'), ORG)

# ── 코어 (크고 화려하게 · 빛 후광) ──
@ic('c_blood')
def _(p):
    p.glow(50, 50, 38, hx('#c8102e'), 110)
    blade(p, 50, 72, 50, 10, 9, hx('#ffd0d8')); p.line([(50, 18), (50, 64)], hx('#c8102e'), 3, ol=False)
    p.poly([(28, 68), (50, 74), (72, 68), (68, 76), (32, 76)], hx('#8a1a24'))
    p.rect(46, 76, 54, 90, hx('#3a1018'), r=2); p.circ(50, 92, 4.5, RED)
    for (x, y) in [(62, 30), (66, 44), (36, 50)]: p.poly([(x, y - 5), (x + 4, y + 2), (x, y + 6), (x - 4, y + 2)], hx('#ff2a3a'))
@ic('c_lifebow')
def _(p):
    p.glow(50, 50, 36, hx('#ff6a5a'), 100)
    p.arc(56, 50, 32, 120, 240, hx('#8a3a2a'), 7)
    p.line([(40, 22), (40, 78)], (255, 240, 230, 255), 2, ol=False)
    p.line([(30, 50), (86, 50)], STEEL, 3); p.poly([(86, 44), (96, 50), (86, 56)], STEEL)
    heart(p, 70, 30, 11, RED)
@ic('c_crimson')
def _(p):
    p.glow(50, 50, 36, hx('#ff3a5a'), 110)
    blade(p, 26, 80, 76, 24, 8, hx('#ff8a9a')); hilt(p, 26, 80, -48, GOLD, hx('#3a1018'), 11, 9)
    p.spark(74, 28, 9)
    p.poly([(60, 64), (66, 74), (60, 82), (54, 74)], hx('#ff2a3a'))
@ic('c_berserk')
def _(p):
    p.glow(50, 50, 36, ORG, 100)
    for (x0, y0, x1, y1) in [(22, 80, 64, 24), (78, 80, 36, 24)]:
        blade(p, x0, y0, x1, y1, 7, hx('#ffc8a8'))
    flame(p, 50, 58, 1.1, hx('#ff3a2a'), ORG)
@ic('c_bork')
def _(p):
    p.glow(50, 50, 36, RED, 90)
    crown(p, 50, 44, 1.2, GOLD, RED)
    p.line([(30, 34), (46, 50), (40, 58), (58, 74)], hx('#1a1018'), 3, ol=False)
    blade(p, 24, 82, 70, 30, 6, hx('#ff6a7a')); hilt(p, 24, 82, -48, hx('#3a1a20'), hx('#3a1a20'), 10, 7)
@ic('c_ie')
def _(p):
    p.glow(50, 46, 36, GOLD, 100)
    blade(p, 50, 70, 50, 10, 9, hx('#fff4c8')); p.line([(50, 18), (50, 62)], GOLD, 2, ol=False)
    p.poly([(28, 66), (50, 72), (72, 66), (68, 74), (32, 74)], GOLD)
    p.rect(46, 74, 54, 90, hx('#5a2a1a'), r=2); p.circ(50, 92, 4.5, RED)
    p.spark(70, 26, 8)
@ic('c_storm')
def _(p):
    p.glow(50, 50, 36, hx('#9ad8ff'), 100)
    p.rect(20, 42, 70, 60, hx('#3a4a60'), r=4)
    for y in (45, 51, 57): p.rect(70, y - 2, 86, y + 2, STEEL, r=1)
    p.rect(30, 58, 42, 76, hx('#2a3444'), r=2)
    bolt(p, 46, 34, 1.3); bolt(p, 82, 26, 0.7, hx('#9ad8ff'))
@ic('c_kraken')
def _(p):
    p.glow(50, 50, 34, hx('#5affd4'), 90)
    p.rect(18, 40, 58, 68, hx('#2a5a54'), r=8)
    for (x, y) in [(70, 40), (76, 54), (70, 68)]:
        p.circ(x, y, 9, hx('#3a4a54')); p.circ(x, y, 5, hx('#0a1418'), ol=False)
    p.line([(58, 54), (64, 54)], STEEL, 6)
    for i in range(3): p.circ(28 + i * 10, 54, 3, hx('#5affd4'), ol=False)
@ic('c_hydra')
def _(p):
    p.glow(46, 52, 34, ORG, 100)
    p.poly([(14, 40), (40, 24), (66, 30), (76, 44), (52, 46), (40, 52)], hx('#a83a2a'))
    p.poly([(14, 60), (40, 58), (54, 56), (76, 62), (60, 76), (34, 76)], hx('#8a2a1a'))
    for x in (44, 52, 60, 68): p.poly([(x, 46), (x + 3, 53), (x + 6, 46)], WHITE, w=1.5)
    p.circ(54, 34, 3.5, hx('#ffe14a'))
    flame(p, 84, 52, 0.9)
@ic('c_reaper')
def _(p):
    p.glow(50, 50, 34, hx('#ff3a4a'), 90)
    p.line([(28, 88), (60, 20)], hx('#3a2a2a'), 6)
    p.poly([(58, 20), (60, 14), (86, 24), (90, 44), (78, 30), (60, 26)], hx('#dfe4ee'))
    p.poly([(62, 18), (86, 26), (88, 38), (78, 30)], WHITE, ol=False)
    p.circ(60, 22, 4, RED)
@ic('c_shock')
def _(p):
    p.glow(50, 50, 36, hx('#ff6a4a'), 110)
    p.star(50, 50, 34, hx('#ff8a4a'), 10, 0.55)
    p.poly([(50, 18), (62, 36), (62, 70), (38, 70), (38, 36)], hx('#e0e6ee'))
    p.poly([(50, 18), (62, 36), (38, 36)], RED)
    p.rect(36, 66, 64, 74, GOLD_D, r=2)
@ic('c_cap')
def _(p):
    p.glow(50, 50, 38, hx('#7a4aff'), 120)
    crown(p, 50, 52, 1.3, hx('#6a3ad0'), hx('#e0c0ff'))
    p.spark(50, 24, 7, hx('#e0c8ff')); p.spark(24, 30, 5, hx('#c8a8ff')); p.spark(78, 30, 5, hx('#c8a8ff'))
@ic('c_void')
def _(p):
    p.glow(50, 50, 38, hx('#a07aff'), 110)
    p.poly([(10, 50), (30, 30), (50, 24), (70, 30), (90, 50), (70, 70), (50, 76), (30, 70)], hx('#e8e0ff'))
    p.circ(50, 50, 18, hx('#6a3ad0')); p.circ(50, 50, 10, hx('#0a0418'), ol=False)
    p.circ(45, 45, 3.5, (255, 255, 255, 230), ol=False)
@ic('c_liandry')
def _(p):
    p.glow(50, 40, 34, ORG, 110)
    p.poly([(44, 50), (56, 50), (52, 88), (48, 88)], WOOD)
    p.rect(38, 46, 62, 54, STEEL_D, r=2)
    flame(p, 50, 34, 1.5, hx('#b04aff'), ORG)
@ic('c_luden')
def _(p):
    p.glow(50, 50, 36, CYAN, 110)
    for r, a in [(36, 120), (29, 170), (22, 220)]: p.ring(50, 50, r, (90, 224, 255, a), 2.5, ol=False)
    crystal(p, 50, 50, 20, 12, hx('#5af0ff'))
@ic('c_rylai')
def _(p):
    p.glow(62, 36, 30, hx('#9ae8ff'), 110)
    p.line([(22, 86), (58, 42)], hx('#5a7a9a'), 6)
    for a in range(0, 360, 60):
        r = math.radians(a); p.line([(64, 36), (64 + math.cos(r) * 20, 36 + math.sin(r) * 20)], hx('#dff6ff'), 4)
        p.line([(64 + math.cos(r) * 12, 36 + math.sin(r) * 12), (64 + math.cos(r + 0.5) * 17, 36 + math.sin(r + 0.5) * 17)], hx('#dff6ff'), 2.5)
    p.circ(64, 36, 6, hx('#9ae8ff'))
@ic('c_mejai')
def _(p):
    p.glow(50, 50, 38, hx('#d07aff'), 120)
    p.circ(50, 50, 24, hx('#3a1a5a'))
    pts = [(50 + math.cos(t / 10) * t * 0.55, 50 + math.sin(t / 10) * t * 0.55) for t in range(0, 40)]
    p.line(pts, hx('#f0b0ff'), 3.5, ol=False)
    for a in (0, 120, 240):
        r = math.radians(a); p.circ(50 + math.cos(r) * 32, 50 + math.sin(r) * 32, 4, hx('#e0a0ff'))
@ic('c_seraph')
def _(p):
    p.glow(50, 30, 30, GRN, 100)
    p.poly([(26, 24), (74, 24), (68, 46), (56, 54), (44, 54), (32, 46)], GOLD)
    p.ell(50, 26, 23, 5, hx('#3aa05a'))
    p.rect(46, 54, 54, 74, GOLD_D); p.poly([(32, 82), (68, 82), (60, 72), (40, 72)], GOLD)
    p.circ(50, 40, 4, GRN)
@ic('c_thorn')
def _(p):
    p.glow(50, 50, 34, hx('#a8d060'), 90)
    p.poly(shield_shape(50, 52, 26, 32), hx('#5a7a3a'))
    for (x, y, a) in [(24, 26, 225), (76, 26, 315), (20, 56, 180), (80, 56, 0), (50, 16, 270), (36, 80, 120), (64, 80, 60)]:
        r = math.radians(a); p.poly([(x + math.cos(r + 1.4) * 5, y + math.sin(r + 1.4) * 5), (x + math.cos(r) * 14, y + math.sin(r) * 14), (x + math.cos(r - 1.4) * 5, y + math.sin(r - 1.4) * 5)], hx('#d8ff90'), w=2)
    p.poly(shield_shape(50, 52, 14, 18), hx('#a8d060'), ol=False)
@ic('c_sun')
def _(p):
    p.glow(50, 50, 40, ORG, 130)
    p.star(50, 50, 40, hx('#ffb040'), 12, 0.62)
    p.circ(50, 50, 20, hx('#ffe14a')); p.circ(50, 50, 13, hx('#fff4c8'), ol=False)
@ic('c_warmog')
def _(p):
    p.glow(50, 52, 36, GRN, 110)
    heart(p, 50, 54, 32, hx('#3ac05a'))
    p.line([(26, 46), (74, 46)], STEEL, 4); p.line([(30, 62), (70, 62)], STEEL, 4)
    for x in (34, 50, 66): p.circ(x, 46, 2.4, STEEL_D, ol=False)
@ic('c_randuin')
def _(p):
    p.glow(50, 50, 34, STEEL, 80)
    p.poly(shield_shape(50, 50, 30, 36), hx('#9aa4b4'))
    p.poly(shield_shape(50, 50, 22, 28), hx('#5a6a8a'), ol=False)
    p.star(50, 46, 14, GOLD, 5, 0.45)
@ic('c_shd')
def _(p):
    p.glow(50, 50, 38, hx('#7ad8ff'), 110)
    p.poly(ngon(50, 50, 34, 6, 0), (122, 216, 255, 90))
    for i in range(6):
        a = math.radians(i * 60)
        p.poly(ngon(50 + math.cos(a) * 17, 50 + math.sin(a) * 17, 9, 6, 0), (180, 240, 255, 150), w=1.6)
    p.poly(ngon(50, 50, 9, 6, 0), hx('#dff6ff'), w=1.6)
@ic('c_ga')
def _(p):
    p.glow(50, 50, 38, hx('#fff1a8'), 130)
    wing(p, 40, 52, 1.2, -1, hx('#fff8e0')); wing(p, 60, 52, 1.2, 1, hx('#fff8e0'))
    p.circ(50, 50, 13, GOLD); p.circ(50, 50, 7, hx('#fffbe8'), ol=False)
    p.ring(50, 26, 9, GOLD, 3)
@ic('c_boots')
def _(p):
    p.glow(54, 50, 34, CYAN, 100)
    for i, y in enumerate((36, 48, 60)): p.line([(10 + i * 4, y), (30 + i * 4, y)], hx('#9ae8ff'), 3)
    boot(p, 56, 52, 1.7, hx('#1a6ab0')); bolt(p, 58, 46, 0.8)
@ic('c_cdr')
def _(p):
    p.glow(50, 50, 34, hx('#9ae8ff'), 100)
    chip_base(p, 50, 50, 22, hx('#1a3a4a'), pins=hx('#9ae8ff'))
    p.circ(50, 50, 14, hx('#dff6ff')); p.line([(50, 50), (50, 40)], K, 2.5, ol=False); p.line([(50, 50), (58, 54)], K, 2.5, ol=False)
@ic('c_area')
def _(p):
    p.glow(50, 50, 36, hx('#7affd4'), 100)
    p.circ(50, 50, 12, hx('#7affd4'))
    for a in range(0, 360, 90):
        r = math.radians(a); x, y = 50 + math.cos(r) * 32, 50 + math.sin(r) * 32
        p.poly([(x + math.cos(r) * 6, y + math.sin(r) * 6), (x + math.cos(r + 2.3) * 8, y + math.sin(r + 2.3) * 8), (x + math.cos(r - 2.3) * 8, y + math.sin(r - 2.3) * 8)], hx('#7affd4'), w=2)
    p.ring(50, 50, 22, (122, 255, 212, 200), 2.5)
@ic('c_cmd')
def _(p):
    p.glow(50, 56, 32, GOLD, 90)
    p.poly([(36, 14), (48, 14), (54, 40), (46, 44)], hx('#3a6ad0')); p.poly([(64, 14), (52, 14), (46, 40), (54, 44)], hx('#d03a4a'))
    p.circ(50, 60, 22, GOLD); p.star(50, 60, 15, hx('#fff4c8'), 5, 0.42)
@ic('c_gold')
def _(p):
    p.glow(50, 50, 36, GOLD, 110)
    gear(p, 44, 48, 26, GOLD, 10); gear(p, 72, 70, 13, GOLD_D, 8)
    p.circ(44, 48, 9, hx('#fff1a8')); p.d.text  # noop
    p.spark(76, 26, 7, hx('#fff4c8'))

# ── 사용 아이템: 맛보기(작고 투박) vs 완성(크고 빛남) ──
@ic('acp_proc')
def _(p):
    chip_base(p, 50, 50, 17, hx('#5a5a4a'), pins=hx('#9a9a7a'))
    p.line([(28, 34), (72, 66)], hx('#e8e0c0'), 5); p.line([(28, 66), (72, 34)], hx('#e8e0c0'), 5)
@ic('ac_proc')
def _(p):
    p.glow(50, 50, 38, hx('#ffd25a'), 130)
    p.poly(ngon(50, 50, 36, 6, -90), (255, 230, 150, 70), w=1.5)
    chip_base(p, 50, 50, 20, hx('#3a3018')); p.rect(38, 38, 62, 62, hx('#ffd25a'), ol=False, r=3)
    p.rect(44, 44, 56, 56, hx('#fff4c8'), ol=False, r=2)
@ic('acp_bomb')
def _(p):
    p.glow(50, 26, 20, RED, 120)
    p.rect(42, 34, 58, 82, hx('#d03a2a'), r=3); p.rect(42, 46, 58, 52, WHITE, ol=False)
    p.circ(50, 26, 8, hx('#ffb04a')); p.circ(46, 16, 6, (200, 200, 200, 160), ol=False); p.circ(56, 12, 5, (200, 200, 200, 120), ol=False)
@ic('ac_bomb')
def _(p):
    p.glow(50, 70, 30, ORG, 120)
    p.poly([(44, 36), (56, 36), (70, 86), (30, 86)], (255, 120, 60, 110), ol=False)
    p.rect(36, 18, 64, 38, STEEL, r=4); p.rect(14, 22, 34, 34, hx('#3a6ad0'), r=1); p.rect(66, 22, 86, 34, hx('#3a6ad0'), r=1)
    p.circ(50, 38, 5, RED); p.circ(50, 80, 10, hx('#ffe14a'), ol=False)
@ic('acp_heal')
def _(p):
    p.rect(20, 40, 80, 60, hx('#f0d8b0'), r=8); p.rect(40, 40, 60, 60, hx('#fff4e0'), ol=False, r=2)
    for (x, y) in [(28, 46), (28, 54), (72, 46), (72, 54)]: p.circ(x, y, 1.6, hx('#c0a080'), ol=False)
    p.rect(47, 43, 53, 57, hx('#e04a4a'), ol=False); p.rect(43, 47, 57, 53, hx('#e04a4a'), ol=False)
@ic('ac_heal')
def _(p):
    p.glow(50, 52, 36, GRN, 110)
    p.rect(18, 34, 82, 80, hx('#e8f0e8'), r=6); p.rect(38, 24, 62, 36, STEEL_D, r=3)
    p.rect(44, 42, 56, 72, hx('#3ac05a'), ol=False, r=2); p.rect(32, 51, 68, 63, hx('#3ac05a'), ol=False, r=2)
    p.line([(68, 74), (86, 90)], STEEL, 4)
@ic('acp_blink')
def _(p):
    p.poly([(36, 30), (64, 30), (70, 56), (30, 56)], STEEL_D); p.rect(40, 22, 60, 32, STEEL, r=2)
    flame(p, 50, 70, 0.8, hx('#5ad8ff'), WHITE)
@ic('ac_blink')
def _(p):
    p.glow(50, 50, 38, hx('#9ae8ff'), 120)
    for i, (r, c) in enumerate([(32, hx('#3a6ad0')), (24, hx('#5a9aff')), (16, hx('#9ae8ff')), (8, WHITE)]):
        p.ell(50, 50, r, r * 1.15, c, ol=(i == 0))
    p.arc(50, 50, 38, 300, 60, hx('#dff6ff'), 3, ol=False); p.arc(50, 50, 38, 120, 240, hx('#dff6ff'), 3, ol=False)
@ic('acp_emp')
def _(p):
    p.rect(34, 30, 66, 78, hx('#2a3a4a'), r=6); p.rect(40, 22, 60, 30, STEEL, r=2)
    p.line([(40, 44), (60, 44)], CYAN, 3, ol=False); p.line([(40, 54), (60, 54)], CYAN, 3, ol=False); p.line([(40, 64), (60, 64)], CYAN, 3, ol=False)
    bolt(p, 74, 24, 0.6, CYAN)
@ic('ac_emp')
def _(p):
    p.glow(50, 50, 40, hx('#7ad8ff'), 120)
    p.ring(50, 50, 34, (122, 216, 255, 170), 3, ol=False); p.ring(50, 50, 26, (122, 216, 255, 220), 3, ol=False)
    p.circ(50, 50, 17, hx('#1a2a3a')); bolt(p, 50, 50, 1.2, hx('#dff6ff'))
@ic('acp_time')
def _(p):
    p.circ(50, 54, 24, GOLD_D); p.circ(50, 54, 19, hx('#f8f0d8'), ol=False)
    p.rect(45, 22, 55, 30, GOLD_D, r=2)
    p.line([(50, 54), (50, 41)], K, 2.5, ol=False); p.line([(50, 54), (60, 58)], K, 2.5, ol=False)
@ic('ac_time')
def _(p):
    p.glow(50, 50, 38, hx('#c08cff'), 120)
    p.rect(24, 12, 76, 20, GOLD, r=2); p.rect(24, 80, 76, 88, GOLD, r=2)
    p.poly([(30, 20), (70, 20), (54, 50), (70, 80), (30, 80), (46, 50)], (220, 200, 255, 200))
    p.poly([(36, 24), (64, 24), (50, 44)], hx('#c08cff'), ol=False); p.poly([(50, 62), (64, 78), (36, 78)], hx('#c08cff'), ol=False)
    p.line([(26, 20), (26, 80)], GOLD_D, 3); p.line([(74, 20), (74, 80)], GOLD_D, 3)

# ── 로봇 전용 재료: 로봇 색 회로판 + 로봇 문양 ──
def em_guard(p): p.poly(shield_shape(50, 52, 12, 14), hx('#ffb080'))
def em_snipe(p): p.ring(50, 52, 11, hx('#9affe8'), 3); p.line([(50, 36), (50, 68)], hx('#9affe8'), 2.5, ol=False); p.line([(34, 52), (66, 52)], hx('#9affe8'), 2.5, ol=False)
def em_runner(p): p.poly([(50, 36), (62, 64), (50, 58), (38, 64)], hx('#fff1a8'))
def em_miner(p):
    p.line([(40, 66), (60, 40)], WOOD, 4); p.arc(56, 46, 14, 200, 340, STEEL, 4)
def em_medic(p): p.rect(46, 38, 54, 66, WHITE, r=1); p.rect(36, 48, 64, 56, WHITE, r=1)
def em_pyro(p): flame(p, 50, 54, 0.95)
def em_shadow(p):
    p.poly([(38, 40), (50, 36), (62, 40), (60, 58), (50, 66), (40, 58)], hx('#2a2440'))
    p.line([(42, 50), (48, 52)], hx('#d0a0ff'), 3, ol=False); p.line([(58, 50), (52, 52)], hx('#d0a0ff'), 3, ol=False)
def em_eng(p):
    p.line([(40, 64), (58, 42)], hx('#c8ccd6'), 5); p.arc(60, 40, 8, 200, 470, hx('#c8ccd6'), 4)
def em_grav(p):
    p.circ(50, 52, 9, hx('#0a0618')); p.ring(50, 52, 12, hx('#c8a8ff'), 2.5)
for ch, col, em in [('grav', '#8a5aff', em_grav), ('eng', '#f0a030', em_eng), ('shadow', '#b06aff', em_shadow), ('guard', '#ff7a3a', em_guard), ('snipe', '#5fe0e6', em_snipe), ('runner', '#ffd25a', em_runner), ('miner', '#ff9a4a', em_miner), ('medic', '#8be28b', em_medic), ('pyro', '#ff7a3a', em_pyro)]:
    D['r_' + ch] = (lambda c, e: (lambda p: robot_chip(p, hx(c), e)))(col, em)

# ── 로봇 전용 코어 ──
@ic('g_heart')
def _(p):
    p.glow(50, 52, 36, RED, 120)
    heart(p, 50, 56, 30, hx('#d82a3a')); flame(p, 50, 24, 0.9, ORG, hx('#ffe14a'))
@ic('g_bulw')
def _(p):
    p.glow(50, 50, 34, hx('#5aa0ff'), 90)
    p.rect(26, 34, 74, 84, hx('#7a8aa8'), r=2)
    for x in (26, 40, 54, 68): p.rect(x, 24, x + 8, 36, hx('#7a8aa8'), r=1)
    p.rect(42, 58, 58, 84, hx('#2a3448'), r=6); p.rect(30, 42, 38, 52, hx('#2a3448'), ol=False); p.rect(62, 42, 70, 52, hx('#2a3448'), ol=False)
@ic('s_rail')
def _(p):
    p.glow(60, 40, 32, hx('#5fe0e6'), 110)
    p.poly([(14, 70), (70, 26), (78, 36), (22, 80)], hx('#3a4a5a'))
    p.line([(20, 66), (74, 24)], hx('#9affe8'), 2, ol=False); p.line([(26, 76), (80, 34)], hx('#9affe8'), 2, ol=False)
    p.circ(82, 26, 6, hx('#dffcff')); p.rect(30, 66, 40, 84, hx('#2a3444'), r=2)
@ic('s_ghost')
def _(p):
    p.glow(50, 50, 34, hx('#9ab0ff'), 100)
    p.poly([(50, 16), (70, 28), (74, 72), (66, 84), (58, 74), (50, 86), (42, 74), (34, 84), (26, 72), (30, 28)], (200, 215, 255, 210))
    p.ell(42, 44, 4, 6, hx('#141a28'), ol=False); p.ell(58, 44, 4, 6, hx('#141a28'), ol=False)
@ic('n_burner')
def _(p):
    p.glow(30, 50, 30, ORG, 120)
    p.poly([(40, 30), (84, 38), (84, 62), (40, 70)], hx('#5a6474'))
    for x in (56, 66, 76): p.line([(x, 38), (x, 62)], hx('#3a4250'), 2.5, ol=False)
    p.ell(40, 50, 8, 20, hx('#2a3040'))
    p.poly([(36, 36), (8, 50), (36, 64)], ORG, w=2); p.poly([(36, 42), (18, 50), (36, 58)], hx('#ffe14a'), ol=False)
@ic('n_wing')
def _(p):
    p.glow(50, 50, 34, hx('#ffd25a'), 100)
    for i in range(3): p.line([(12 + i * 6, 64 - i * 4), (30 + i * 6, 64 - i * 4)], (255, 160, 60, 150 - i * 30), 4, ol=False)
    wing(p, 44, 56, 1.4, 1, hx('#ffe9a0')); wing(p, 40, 64, 1.0, 1, hx('#ffb04a'))
@ic('m_drill')
def _(p):
    p.glow(66, 34, 28, hx('#5af0ff'), 110)
    p.rect(14, 54, 42, 76, hx('#d88a3a'), r=4); p.rect(42, 58, 50, 72, STEEL_D, r=1)
    p.poly([(50, 54), (84, 30), (90, 38), (50, 76)], STEEL)
    for i in range(3): p.line([(56 + i * 9, 54 - i * 6), (60 + i * 9, 66 - i * 7)], STEEL_D, 2, ol=False)
    crystal(p, 86, 28, 8, 5, hx('#9affff'))
@ic('m_quake')
def _(p):
    p.glow(50, 70, 34, ORG, 100)
    p.rect(12, 70, 88, 86, hx('#6a4a2a'), r=2)
    p.line([(50, 70), (44, 78), (52, 82), (46, 88)], K, 2.5, ol=False); p.line([(30, 70), (26, 80)], K, 2, ol=False); p.line([(70, 70), (76, 80)], K, 2, ol=False)
    p.line([(50, 64), (50, 26)], WOOD, 6); p.rect(30, 14, 70, 32, STEEL_D, r=3)
    for x in (18, 82): p.poly([(x - 4, 66), (x, 52), (x + 4, 66)], hx('#a88a6a'), w=2)
@ic('d_lamp')
def _(p):
    p.glow(50, 54, 34, hx('#fff1a8'), 140)
    p.arc(50, 22, 10, 180, 360, GOLD_D, 3)
    p.rect(34, 24, 66, 30, GOLD, r=2); p.rect(36, 30, 64, 72, (255, 244, 200, 210), r=4)
    p.line([(36, 30), (36, 72)], GOLD, 3); p.line([(64, 30), (64, 72)], GOLD, 3)
    flame(p, 50, 54, 0.8, hx('#ffd25a'), WHITE); p.rect(32, 72, 68, 80, GOLD, r=2)
@ic('d_spring')
def _(p):
    p.glow(50, 50, 34, hx('#7ad8ff'), 100)
    p.ell(50, 74, 32, 10, hx('#8a9aa8')); p.ell(50, 72, 26, 6, hx('#5ac8ff'), ol=False)
    p.rect(44, 40, 56, 72, hx('#9aa8b8'), r=2)
    for (dx, h) in [(-14, 0.8), (0, 1.0), (14, 0.8)]:
        p.arc(50 + dx * 1.6, 40, 12, 200 if dx < 0 else (250 if dx == 0 else 290), 340 if dx < 0 else (290 if dx == 0 else 340) if False else 330, hx('#9ae8ff'), 3, ol=False)
    for (x, y) in [(30, 42), (70, 42), (50, 26)]: p.ell(x, y, 3.5, 5, hx('#9ae8ff'))
    p.circ(56, 58, 3, GRN, ol=False)
@ic('p_tank')
def _(p):
    p.glow(50, 50, 32, ORG, 90)
    p.rect(26, 26, 74, 84, hx('#c8503a'), r=14); p.rect(30, 30, 46, 80, hx('#e8705a'), ol=False, r=10)
    p.rect(42, 14, 58, 26, STEEL, r=2)
    p.circ(56, 52, 12, hx('#f0f0e8')); p.circ(56, 52, 9, hx('#ffffff'), ol=False)
    p.line([(56, 52), (62, 45)], RED, 2.5, ol=False)
@ic('p_nozzle')
def _(p):
    p.glow(70, 32, 30, hx('#4a9aff'), 140)
    p.poly([(18, 74), (52, 46), (60, 56), (26, 84)], STEEL_D); p.poly([(50, 44), (64, 34), (70, 44), (58, 58)], STEEL)
    p.poly([(66, 36), (90, 14), (84, 30), (94, 34), (72, 48)], hx('#4a9aff')); p.poly([(68, 40), (84, 26), (80, 36), (86, 38), (72, 44)], hx('#dff6ff'), ol=False)

# ── 그림자 전용 코어 ──
@ic('h_fang')
def _(p):
    p.glow(50, 50, 34, PURP, 110)
    blade(p, 32, 70, 76, 24, 6, hx('#e8e0ff')); hilt(p, 32, 70, -46, hx('#b06aff'), hx('#2a2040'), 12, 8)
    blade(p, 68, 70, 24, 24, 6, hx('#d8ccff')); hilt(p, 68, 70, -134, hx('#b06aff'), hx('#2a2040'), 12, 8)
    p.circ(50, 46, 4, hx('#e0c0ff'), ol=False)
@ic('h_veil')
def _(p):
    p.glow(50, 50, 36, hx('#6a2aa0'), 120)
    p.poly([(50, 14), (80, 30), (84, 64), (64, 88), (50, 80), (36, 88), (16, 64), (20, 30)], hx('#2a2040'))
    p.poly([(50, 22), (72, 34), (74, 60), (58, 78), (50, 72), (42, 78), (26, 60), (28, 34)], hx('#4a2a78'), ol=False)
    p.line([(36, 48), (46, 52)], hx('#e0c0ff'), 3.5, ol=False); p.line([(64, 48), (54, 52)], hx('#e0c0ff'), 3.5, ol=False)
    for (x, y) in [(22, 82), (78, 84), (50, 92)]: p.circ(x, y, 3, hx('#8a5aff'), ol=False)
@ic('h_mark')
def _(p):
    p.glow(50, 50, 34, PURP, 110)
    p.ring(50, 50, 26, hx('#b06aff'), 5)
    p.ring(50, 50, 13, hx('#e0c0ff'), 3)
    for a in (0, 90, 180, 270):
        r = math.radians(a)
        p.line([(50 + math.cos(r) * 18, 50 + math.sin(r) * 18), (50 + math.cos(r) * 36, 50 + math.sin(r) * 36)], hx('#e0c0ff'), 3.5)
    p.circ(50, 50, 4, RED, ol=False)


# ── 엔지니어 전용 코어 ──
@ic('j_ctrl')
def _(p):
    p.glow(50, 50, 34, hx('#f0a030'), 110)
    p.rect(26, 26, 74, 74, hx('#2a3038'), r=6)
    for i in range(4):
        x = 32 + i * 12
        p.line([(x, 18), (x, 26)], GOLD, 3, ol=False); p.line([(x, 74), (x, 82)], GOLD, 3, ol=False)
        p.line([(18, x), (26, x)], GOLD, 3, ol=False); p.line([(74, x), (82, x)], GOLD, 3, ol=False)
    p.ring(50, 50, 14, hx('#f0a030'), 3); p.line([(50, 30), (50, 70)], hx('#f0a030'), 2, ol=False); p.line([(30, 50), (70, 50)], hx('#f0a030'), 2, ol=False)
    p.circ(50, 50, 4, RED, ol=False)
@ic('j_plate')
def _(p):
    p.glow(50, 50, 36, hx('#f0a030'), 100)
    p.poly([(20, 24), (80, 24), (84, 50), (74, 80), (26, 80), (16, 50)], hx('#5a5e6a'))
    for i in range(4):
        p.line([(26 + i * 14, 30), (34 + i * 14, 42)], hx('#ffd040'), 5, ol=False)
    for (x, y) in [(26, 30), (74, 30), (30, 72), (70, 72)]: p.circ(x, y, 3, hx('#c8ccd6'))
@ic('j_ovl')
def _(p):
    p.glow(50, 50, 36, hx('#ffb04a'), 120)
    p.circ(50, 50, 26, hx('#3a3a44'))
    for k in range(8):
        r = math.radians(k * 45)
        p.line([(50 + math.cos(r) * 26, 50 + math.sin(r) * 26), (50 + math.cos(r) * 34, 50 + math.sin(r) * 34)], hx('#6a6a78'), 6)
    p.poly([(54, 28), (40, 54), (50, 54), (44, 74), (62, 44), (52, 44)], hx('#ffd040'))

# ── 중력술사 전용 코어 ──
@ic('v_core')
def _(p):
    p.glow(50, 50, 36, hx('#8a5aff'), 130)
    for k in range(3):
        p.ring(50, 50, 30 - k * 7, hx('#c8a8ff') if k % 2 == 0 else hx('#8a5aff'), 2.5)
    p.circ(50, 50, 12, hx('#05020c'))
    p.ring(50, 50, 13, hx('#ffffff'), 2)
@ic('v_lens')
def _(p):
    p.glow(50, 50, 34, hx('#8a5aff'), 110)
    p.circ(50, 50, 26, hx('#b8a0ff')); p.circ(50, 50, 20, hx('#e8e0ff'), ol=False)
    p.circ(44, 44, 6, WHITE, ol=False)
    p.line([(30, 74), (20, 86)], hx('#5a4aa0'), 6)
@ic('v_anchor')
def _(p):
    p.glow(50, 52, 34, hx('#8a5aff'), 100)
    p.ring(50, 22, 7, hx('#9aa4c8'), 4)
    p.line([(50, 29), (50, 80)], hx('#9aa4c8'), 6)
    p.line([(36, 40), (64, 40)], hx('#9aa4c8'), 5)
    p.arc(50, 62, 22, 20, 160, hx('#9aa4c8'), 6)
    p.circ(50, 80, 5, hx('#8a5aff'))

# 등급별 꾸밈: 뒤쪽 빛 · 윤곽 후광 · 반짝임 (신화는 자체 연출이 있어서 제외)
TIER = {}
def deco(p, iid):
    t, col = TIER.get(iid, ('', '#ffffff'))
    c = hx(col)
    if t in ('mat', 'rmat', 'acomp', 'myth', ''):
        return
    f = C / 100.0
    # 윤곽 후광: 그림 모양 그대로 번지는 빛
    a = p.im.split()[3]
    halo = Image.new('RGBA', (C, C), (c[0], c[1], c[2], 0))
    k = {'comp': 0.0, 'act': 2.2, 'core': 3.2, 'rcore': 3.2}[t]
    if k > 0:
        m = a.filter(ImageFilter.MaxFilter(int(k * f) | 1)).filter(ImageFilter.GaussianBlur(k * f * 0.9))
        m = m.point(lambda v: int(v * (0.85 if t != 'act' else 0.6)))
        halo.putalpha(m)
        p.im = Image.alpha_composite(halo, p.im)
        p.d = ImageDraw.Draw(p.im)
    # 뒤쪽 빛
    p.glow(50, 52, {'comp': 30, 'act': 34, 'core': 42, 'rcore': 42}[t], c, {'comp': 55, 'act': 70, 'core': 95, 'rcore': 95}[t])
    # 반짝임
    if t in ('core', 'rcore'):
        p.spark(80, 20, 7)
        p.spark(20, 78, 4.5)
        for (x, y) in [(86, 40), (14, 30), (70, 88)]:
            p.circ(x, y, 1.6, (255, 250, 220, 230), ol=False)
    elif t == 'comp':
        p.spark(82, 20, 4.5)
    elif t == 'act':
        p.spark(80, 22, 5, (200, 245, 255, 255))


def build(ids, out_png, out_gd):
    cols = 10
    rows = (len(ids) + cols - 1) // cols
    atlas = Image.new('RGBA', (cols * PX, rows * PX), (0, 0, 0, 0))
    idx = {}
    for i, iid in enumerate(ids):
        p = P()
        D[iid](p)
        if os.environ.get('NODECO', '') == '':
            deco(p, iid)
        atlas.paste(p.done(), ((i % cols) * PX, (i // cols) * PX))
        idx[iid] = i
    atlas.save(out_png)
    with open(out_gd, 'w', encoding='utf-8') as f:
        f.write('extends RefCounted\n# tools/item_icons.py 가 만든 파일 · 아이템 아이콘 아틀라스 위치\nconst PX := %d\nconst COLS := %d\nconst IDX := {\n' % (PX, cols))
        for k, v in idx.items():
            f.write('\t"%s": %d,\n' % (k, v))
        f.write('}\n')
    return atlas


if __name__ == '__main__':
    import re
    src = open(sys.argv[1], encoding='utf-8').read()
    i = src.index('const ITEMS'); j = src.index('\nconst ITEM_PRICE')
    ids = re.findall(r'^\t"(\w+)": \{"n"', src[i:j], re.M)
    for m in re.finditer(r'^\t"(\w+)": \{"n": "[^"]*", "t": "(\w+)".*?"col": "(#[0-9a-fA-F]+)"', src[i:j], re.M):
        TIER[m.group(1)] = (m.group(2), m.group(3))
    miss = [x for x in ids if x not in D]
    assert not miss, miss
    build(ids, sys.argv[2], sys.argv[3])
    print(len(ids), 'icons')
