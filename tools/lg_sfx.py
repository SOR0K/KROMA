# 전설 스킨 공격 소리 4종 (짧고 부드럽게 · 자주 울려도 거슬리지 않게)
import numpy as np, wave, sys
SR = 22050
rng = np.random.default_rng(7)

def save(name, x):
    x = x / max(1e-6, np.max(np.abs(x))) * 0.6
    fade = np.linspace(1, 0, min(len(x), int(SR * 0.01)))
    x[-len(fade):] *= fade
    d = (x * 32767).astype(np.int16)
    with wave.open('sounds/' + name + '.wav', 'w') as w:
        w.setnchannels(1); w.setsampwidth(2); w.setframerate(SR); w.writeframes(d.tobytes())

def t(sec):
    return np.arange(int(SR * sec)) / SR

def lp(x, a):
    y = np.zeros_like(x); v = 0.0
    for i in range(len(x)):
        v += a * (x[i] - v); y[i] = v
    return y

# 달빛 사냥꾼: 활시위 "팅" (줄 튕김)
def twang():
    n = int(SR * 0.22); f = 196.0; p = int(SR / f)
    buf = rng.uniform(-1, 1, p); out = np.zeros(n)
    for i in range(n):
        out[i] = buf[i % p]
        buf[i % p] = 0.5 * (buf[i % p] + buf[(i + 1) % p]) * 0.994
    tt = t(0.22)
    click = rng.uniform(-1, 1, n) * np.exp(-tt * 300) * 0.4
    pitch = np.sin(2 * np.pi * 392 * tt) * np.exp(-tt * 25) * 0.25
    return out * np.exp(-tt * 9) + click + pitch

# 스나이퍼의 검술: 검이 날아가는 맑은 "칭"
def ting():
    tt = t(0.16)
    x = sum(np.sin(2 * np.pi * f * tt) * a * np.exp(-tt * d) for f, a, d in [(2200, 1.0, 30), (3310, 0.5, 40), (4870, 0.3, 55), (1480, 0.35, 25)])
    noise = lp(rng.uniform(-1, 1, len(tt)), 0.5) * np.exp(-tt * 120) * 0.5
    return x + noise

# 미사일 II: 낮고 짧은 발사음 "퓽"
def pew():
    tt = t(0.14)
    f = 520 * np.exp(-tt * 14) + 140
    ph = 2 * np.pi * np.cumsum(f) / SR
    tone = np.sin(ph) * np.exp(-tt * 18)
    air = lp(rng.uniform(-1, 1, len(tt)), 0.25) * np.exp(-tt * 30) * 0.6
    thump = np.sin(2 * np.pi * 70 * tt) * np.exp(-tt * 40) * 0.8
    return tone * 0.7 + air + thump

# 번개 질주자: 짧게 튀는 전기 "치직"
def spark():
    tt = t(0.12)
    x = np.zeros(len(tt))
    for k, st in enumerate([0.0, 0.025, 0.05]):
        i0 = int(st * SR); seg = len(tt) - i0
        e = np.exp(-np.arange(seg) / SR * (90 + k * 30))
        nz = rng.uniform(-1, 1, seg)
        hp = nz - lp(nz, 0.35)
        x[i0:] += hp * e * (1.0 - k * 0.25)
    buzz = np.sign(np.sin(2 * np.pi * 120 * tt)) * np.exp(-tt * 35) * 0.15
    ping = np.sin(2 * np.pi * 2600 * tt) * np.exp(-tt * 60) * 0.3
    return lp(x, 0.7) + buzz + ping

# 네온 섀도: 짧은 전자음 "칭" (사각파 + 음 내려감 + 비트 깎기)
def neon():
    tt = t(0.13)
    f = 1800 * np.exp(-tt * 6) + 900
    ph = np.cumsum(2 * np.pi * f / SR)
    sq = np.sign(np.sin(ph)) * 0.5 + np.sin(ph * 2.0) * 0.3
    x = sq * np.exp(-tt * 28)
    q = 10.0
    return np.round(x * q) / q

# 네온 섀도 도약: 글리치 "지직"
def glitch():
    tt = t(0.2)
    n = rng.uniform(-1, 1, len(tt))
    hold = np.repeat(n[::40], 40)[:len(tt)]
    gate = (np.sin(2 * np.pi * 38 * tt) > -0.2).astype(float)
    tone = np.sign(np.sin(2 * np.pi * 220 * tt)) * 0.3
    return (hold * 0.7 + tone) * gate * np.exp(-tt * 12)

# 황야의 무법자: 나이프 "샥"
def knife():
    tt = t(0.14)
    n = rng.uniform(-1, 1, len(tt))
    hi = n - lp(n, 0.35)
    env = np.sin(np.pi * np.clip(tt / 0.14, 0, 1)) ** 2
    ring = np.sin(2 * np.pi * 3400 * tt) * np.exp(-tt * 40) * 0.25
    return hi * env + ring

# 황야의 무법자 도약: 리볼버 "탕"
def bang():
    tt = t(0.35)
    n = rng.uniform(-1, 1, len(tt))
    crack = n * np.exp(-tt * 60)
    body = lp(n, 0.08) * np.exp(-tt * 9) * 2.5
    thump = np.sin(2 * np.pi * 70 * tt) * np.exp(-tt * 18) * 0.8
    return crack + body + thump

if 'eng' not in sys.argv and 'grav' not in sys.argv and 'base3' not in sys.argv:
    save('lg_twang', twang()); save('lg_ting', ting()); save('lg_pew', pew()); save('lg_spark', spark())
print('ok')
if 'eng' not in sys.argv and 'grav' not in sys.argv and 'base3' not in sys.argv:
    save('lg_neon', neon()); save('lg_glitch', glitch()); save('lg_knife', knife()); save('lg_bang', bang())

# 메카 정비병: 플라즈마 공구 "윙"
def whirr():
    tt = t(0.16)
    f = 400 + 900 * (tt / 0.16)
    ph = np.cumsum(2 * np.pi * f / SR)
    x = np.sin(ph) * 0.6 + np.sin(ph * 2.01) * 0.3 + np.sign(np.sin(ph * 0.5)) * 0.1
    env = np.minimum(1.0, tt * 60) * np.exp(-tt * 14)
    return x * env

# 우주 해적: 갈고리 렌치 "깡"
def clang():
    tt = t(0.22)
    x = sum(np.sin(2 * np.pi * f * tt) * a * np.exp(-tt * d) for f, a, d in [(820, 1.0, 22), (1310, 0.6, 30), (2070, 0.4, 38), (2950, 0.25, 50)])
    hit = rng.uniform(-1, 1, len(tt)) * np.exp(-tt * 200) * 0.6
    return x + hit

if __name__ == '__main__' and 'eng' in sys.argv and 'grav' not in sys.argv and 'base3' not in sys.argv:
    save('lg_whirr', whirr()); save('lg_clang', clang())

# 별자리 마법사: 맑은 별 "띠링"
def twinkle():
    tt = t(0.3)
    x = np.zeros(len(tt))
    for i, f in enumerate([1568, 2093, 2637]):
        st = int(SR * 0.045 * i)
        seg = tt[:len(tt) - st]
        x[st:] += np.sin(2 * np.pi * f * seg) * np.exp(-seg * 16) * (1.0 - i * 0.2)
    return x

# 시간의 시계공: 시계 "째깍"
def tick():
    tt = t(0.12)
    n = rng.uniform(-1, 1, len(tt))
    hi = (n - lp(n, 0.3)) * np.exp(-tt * 160)
    ring = np.sin(2 * np.pi * 2600 * tt) * np.exp(-tt * 60) * 0.5 + np.sin(2 * np.pi * 1300 * tt) * np.exp(-tt * 45) * 0.3
    return hi + ring

if __name__ == '__main__' and 'grav' in sys.argv and 'base3' not in sys.argv:
    save('lg_twinkle', twinkle()); save('lg_tick', tick())

# 새 로봇 기본 평타 소리
def sh_slash():
    # 쌍검 "샥" (짧고 가벼운 바람 + 쇳소리)
    tt = t(0.11)
    n = rng.uniform(-1, 1, len(tt))
    hi = n - lp(n, 0.5)
    env = np.sin(np.pi * np.clip(tt / 0.11, 0, 1)) ** 1.5
    ring = np.sin(2 * np.pi * 4200 * tt) * np.exp(-tt * 60) * 0.15
    return hi * env * 0.8 + ring

def en_throw():
    # 렌치 "휙" (낮게 도는 바람)
    tt = t(0.16)
    n = rng.uniform(-1, 1, len(tt))
    band = lp(n, 0.25) - lp(n, 0.05)
    am = 0.6 + 0.4 * np.sin(2 * np.pi * 28 * tt)
    env = np.sin(np.pi * np.clip(tt / 0.16, 0, 1))
    return band * am * env

def gv_orb():
    # 중력 구체 "웅" (낮은 울림)
    tt = t(0.22)
    f = 150 - 50 * (tt / 0.22)
    ph = np.cumsum(2 * np.pi * f / SR)
    x = np.sin(ph) + 0.35 * np.sin(ph * 2.0) + 0.15 * np.sin(ph * 3.0)
    env = np.minimum(1.0, tt * 40) * np.exp(-tt * 9)
    return x * env

if __name__ == '__main__' and 'base3' in sys.argv:
    save('sh_slash', sh_slash()); save('en_throw', en_throw()); save('gv_orb', gv_orb())
