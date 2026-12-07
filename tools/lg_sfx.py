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

save('lg_twang', twang()); save('lg_ting', ting()); save('lg_pew', pew()); save('lg_spark', spark())
print('ok')
