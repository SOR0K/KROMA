# KROMA 배경음악 · 효과음 만들기 (직접 합성)
# 실행: python3 tools/make_music.py  → music/*.ogg · sounds/*.wav
import numpy as np, os, subprocess, wave, sys
from scipy.signal import lfilter, butter
SR = 32000
ROOT = os.path.join(os.path.dirname(os.path.abspath(__file__)), '..')
MUS = os.path.join(ROOT, 'music'); SND = os.path.join(ROOT, 'sounds')
os.makedirs(MUS, exist_ok=True); os.makedirs(SND, exist_ok=True)

def mtof(m): return 440.0 * 2 ** ((m - 69) / 12.0)
def lp(x, f, o=2):
    b, a = butter(o, min(f, SR * 0.45) / (SR / 2), 'low'); return lfilter(b, a, x)
def hp(x, f, o=2):
    b, a = butter(o, min(f, SR * 0.45) / (SR / 2), 'high'); return lfilter(b, a, x)
def bp(x, lo, hi):
    b, a = butter(2, [lo / (SR / 2), min(hi, SR * 0.45) / (SR / 2)], 'band'); return lfilter(b, a, x)
def adsr(n, a=0.01, d=0.1, s=0.6, r=0.1):
    na, nd, nr = int(a * SR), int(d * SR), int(r * SR)
    ns = max(0, n - na - nd - nr)
    e = np.concatenate([np.linspace(0, 1, max(na, 1)), np.linspace(1, s, max(nd, 1)), np.full(ns, s), np.linspace(s, 0, max(nr, 1))])
    if len(e) >= n: return e[:n] * np.linspace(1, 0, n) ** 0.3 if len(e) > n else e
    return np.concatenate([e, np.zeros(n - len(e))])
def phase(f, n, vib=0.0, vr=5.5):
    t = np.arange(n) / SR
    fr = f * (1 + vib * np.sin(2 * np.pi * vr * t) * np.clip(t / 0.25, 0, 1))
    return np.cumsum(fr) / SR
def wav(ty, f, n, vib=0.0, det=0.0):
    ph = phase(f * (1 + det), n, vib)
    p = ph - np.floor(ph)
    if ty == 'sin': return np.sin(2 * np.pi * ph)
    if ty == 'tri': return 1 - 4 * np.abs(p - 0.5)
    if ty == 'saw':
        x = 2 * p - 1
        return x
    if ty == 'sq': return np.where(p < 0.5, 0.8, -0.8)
    if ty == 'pulse': return np.where(p < 0.25, 0.8, -0.8)
    return np.sin(2 * np.pi * ph)
rng = np.random.default_rng(3)
NZ = rng.uniform(-1, 1, SR * 4)
def noise(n): return np.tile(NZ, n // len(NZ) + 1)[:n]

# ── 악기 ──
def inst(name, f, dur, vel=1.0):
    n = int(dur * SR)
    if name == 'pad':
        x = sum(wav('saw', f, n + int(0.6 * SR), det=d) for d in (-0.006, 0.0, 0.007)) / 3
        x = lp(x, 1400) * adsr(len(x), 0.35, 0.3, 0.8, 0.6)
        return x * 0.22 * vel
    if name == 'airpad':
        x = sum(wav('tri', f, n + int(0.8 * SR), det=d) for d in (-0.004, 0.004)) / 2 + 0.3 * wav('sin', f * 2, n + int(0.8 * SR))
        return x * adsr(len(x), 0.5, 0.3, 0.8, 0.8) * 0.2 * vel
    if name == 'organ':
        m = n + int(0.3 * SR)
        x = wav('sin', f, m) + 0.5 * wav('sin', f * 2, m) + 0.3 * wav('sin', f * 3, m) + 0.2 * wav('sin', f * 4, m)
        return x * adsr(m, 0.05, 0.1, 0.9, 0.3) * 0.12 * vel
    if name == 'choir':
        m = n + int(0.7 * SR)
        x = sum(wav('saw', f, m, vib=0.006, det=d) for d in (-0.008, 0, 0.008)) / 3
        x = bp(x, 500, 1300) * 1.6 + bp(x, 2200, 3000) * 0.6
        return x * adsr(m, 0.4, 0.2, 0.85, 0.7) * 0.25 * vel
    if name == 'bass':
        m = n + int(0.05 * SR)
        x = wav('saw', f, m) * 0.7 + wav('sq', f * 0.5, m) * 0.4
        return lp(x, 520) * adsr(m, 0.005, 0.12, 0.7, 0.05) * 0.38 * vel
    if name == 'dbass':  # 거친 베이스 (불 · 과부하)
        m = n + int(0.05 * SR)
        x = np.tanh(3 * (wav('saw', f, m) + wav('saw', f, m, det=0.01)))
        return lp(x, 900) * adsr(m, 0.004, 0.1, 0.7, 0.05) * 0.26 * vel
    if name == 'subbass':
        m = n + int(0.05 * SR)
        return wav('sin', f, m) * adsr(m, 0.01, 0.1, 0.9, 0.08) * 0.5 * vel
    if name == 'lead':
        m = n + int(0.1 * SR)
        x = wav('sq', f, m, vib=0.008) * 0.6 + wav('saw', f, m, vib=0.008, det=0.004) * 0.4
        return lp(x, 3200) * adsr(m, 0.01, 0.12, 0.7, 0.1) * 0.16 * vel
    if name == 'brass':
        m = n + int(0.12 * SR)
        x = sum(wav('saw', f, m, det=d) for d in (-0.005, 0.005)) / 2
        env = adsr(m, 0.04, 0.15, 0.75, 0.12)
        x = lp(x, 900) * 0.6 + lp(x, 2600) * 0.4 * env
        return x * env * 0.2 * vel
    if name == 'pluck':  # Karplus-Strong
        m = n + int(0.4 * SR)
        L = max(2, int(SR / f)); buf = rng.uniform(-1, 1, L); out = np.zeros(m)
        for i in range(m):
            out[i] = buf[i % L]
            buf[i % L] = 0.5 * (buf[i % L] + buf[(i + 1) % L]) * 0.996
        return out * 0.3 * vel
    if name == 'bell':
        m = n + int(1.2 * SR); t = np.arange(m) / SR
        mod = np.sin(2 * np.pi * f * 3.5 * t) * 2.0 * np.exp(-t * 3)
        x = np.sin(2 * np.pi * f * t + mod) * np.exp(-t * 2.2)
        return x * 0.16 * vel
    if name == 'flute':
        m = n + int(0.1 * SR)
        x = wav('sin', f, m, vib=0.006) + 0.15 * wav('sin', f * 2, m) + 0.06 * lp(noise(m), 3000)
        return x * adsr(m, 0.06, 0.1, 0.8, 0.12) * 0.15 * vel
    if name == 'arp':
        m = n + int(0.08 * SR)
        x = wav('tri', f, m) * 0.7 + wav('pulse', f, m) * 0.3
        return lp(x, 4000) * adsr(m, 0.003, 0.08, 0.25, 0.06) * 0.13 * vel
    if name == 'sawarp':
        m = n + int(0.06 * SR)
        x = sum(wav('saw', f, m, det=d) for d in (-0.008, 0.008)) / 2
        return lp(x, 2600) * adsr(m, 0.002, 0.07, 0.2, 0.05) * 0.12 * vel
    if name == 'stab':
        m = n + int(0.1 * SR)
        x = sum(wav('saw', f, m, det=d) for d in (-0.01, 0, 0.01)) / 3
        return lp(x, 2200) * adsr(m, 0.003, 0.15, 0.0, 0.05) * 0.2 * vel
    raise ValueError(name)

def drum(name, vel=1.0):
    if name == 'kick':
        n = int(0.35 * SR); t = np.arange(n) / SR
        f = 45 + 110 * np.exp(-t * 28); ph = np.cumsum(f) / SR
        return np.sin(2 * np.pi * ph) * np.exp(-t * 9) * 0.75 * vel
    if name == 'kick2':
        n = int(0.4 * SR); t = np.arange(n) / SR
        f = 40 + 140 * np.exp(-t * 22); ph = np.cumsum(f) / SR
        return np.tanh(2.5 * np.sin(2 * np.pi * ph) * np.exp(-t * 7)) * 0.7 * vel
    if name == 'snare':
        n = int(0.22 * SR); t = np.arange(n) / SR
        return (bp(noise(n), 900, 6000) * 0.9 + np.sin(2 * np.pi * 190 * t) * 0.5) * np.exp(-t * 18) * 0.5 * vel
    if name == 'clap':
        n = int(0.25 * SR); t = np.arange(n) / SR
        e = np.exp(-t * 20) + 0.6 * np.exp(-np.maximum(t - 0.012, 0) * 30) * (t > 0.012)
        return bp(noise(n), 800, 3500) * e * 0.45 * vel
    if name == 'hat':
        n = int(0.05 * SR); t = np.arange(n) / SR
        return hp(noise(n), 7000) * np.exp(-t * 70) * 0.22 * vel
    if name == 'ohat':
        n = int(0.22 * SR); t = np.arange(n) / SR
        return hp(noise(n), 6500) * np.exp(-t * 14) * 0.16 * vel
    if name == 'tom':
        n = int(0.3 * SR); t = np.arange(n) / SR
        f = 90 + 80 * np.exp(-t * 15)
        return np.sin(2 * np.pi * np.cumsum(f) / SR) * np.exp(-t * 10) * 0.5 * vel
    if name == 'tabla':
        n = int(0.25 * SR); t = np.arange(n) / SR
        f = 260 * (1 + 0.3 * np.exp(-t * 30))
        return np.sin(2 * np.pi * np.cumsum(f) / SR) * np.exp(-t * 16) * 0.35 * vel + bp(noise(n), 2000, 5000) * np.exp(-t * 60) * 0.1
    if name == 'shaker':
        n = int(0.08 * SR); t = np.arange(n) / SR
        return bp(noise(n), 4000, 10000) * np.sin(np.pi * t / 0.08) * 0.12 * vel
    if name == 'crash':
        n = int(1.6 * SR); t = np.arange(n) / SR
        return hp(noise(n), 4500) * np.exp(-t * 2.5) * 0.18 * vel
    if name == 'boom':
        n = int(1.2 * SR); t = np.arange(n) / SR
        f = 30 + 60 * np.exp(-t * 6)
        return np.sin(2 * np.pi * np.cumsum(f) / SR) * np.exp(-t * 2.5) * 0.8 * vel + lp(noise(n), 300) * np.exp(-t * 4) * 0.2
    raise ValueError(name)

class Track:
    def __init__(s, sec):
        s.L = int(sec * SR); s.a = np.zeros((2, s.L + SR * 4))
    def add(s, t, x, pan=0.0, vol=1.0):
        i = int(t * SR)
        if i < 0: return
        if i + len(x) > s.a.shape[1]: x = x[:s.a.shape[1] - i]
        l = np.cos((pan + 1) * np.pi / 4) * 1.414; r = np.sin((pan + 1) * np.pi / 4) * 1.414
        s.a[0, i:i + len(x)] += x * l * vol; s.a[1, i:i + len(x)] += x * r * vol

def reverb(x, wet=0.25, size=1.0):
    out = np.zeros_like(x)
    for ch in range(2):
        y = np.zeros(x.shape[1])
        for i, d in enumerate([1557, 1617, 1491, 1422, 1277, 1356]):
            dd = int(d * size * (1 + 0.02 * ch)); g = 0.78
            b = np.zeros(dd + 1); b[0] = 1; a = np.zeros(dd + 1); a[0] = 1; a[dd] = -g
            y += lfilter([1], a, np.concatenate([np.zeros(dd), x[ch]])[:x.shape[1]])
        y = lp(y / 6, 5000)
        out[ch] = y
    return x * (1 - wet * 0.3) + out * wet

def delay(x, sec, fb=0.35, wet=0.3):
    d = int(sec * SR); y = x.copy()
    for k in range(1, 6):
        g = (fb ** k) * wet
        y[:, d * k:] += x[:, :-d * k] * g if d * k < x.shape[1] else 0
    return y

SCALES = {'dorian': [0, 2, 3, 5, 7, 9, 10], 'minor': [0, 2, 3, 5, 7, 8, 10], 'phryg': [0, 1, 3, 5, 7, 8, 10], 'hmin': [0, 2, 3, 5, 7, 8, 11],
          'major': [0, 2, 4, 5, 7, 9, 11], 'lyd': [0, 2, 4, 6, 7, 9, 11], 'mpent': [0, 3, 5, 7, 10], 'Mpent': [0, 2, 4, 7, 9], 'hijaz': [0, 1, 4, 5, 7, 8, 10]}

def deg(root, sc, d):
    s = SCALES[sc]; o, i = divmod(d, len(s)); return root + 12 * o + s[i]

def chord(root, sc, d, n=3):
    return [deg(root, sc, d + 2 * k) for k in range(n)]

def melody(r, bars, steps=8, density=0.6, rangelo=7, rangehi=14, seed=1):
    g = np.random.default_rng(seed)
    motif = []; cur = 9
    for i in range(steps * 2):
        if g.random() < density:
            cur = int(np.clip(cur + g.choice([-2, -1, -1, 0, 1, 1, 2, 3, -3]), rangelo, rangehi)); ln = g.choice([1, 1, 2, 2, 3])
            motif.append((i, cur, ln))
    return motif

def song(name, P):
    bpm = P['bpm']; beat = 60 / bpm; bars = P.get('bars', 16); bl = beat * 4
    sec = bars * bl; T = Track(sec)
    root = P['root']; sc = P['scale']; prog = P['prog']
    sw = P.get('swing', 0.0)
    def st(b, s16):  # 마디 b · 16분 위치
        off = (sw * beat / 4) if (s16 % 2 == 1) else 0
        return b * bl + s16 * beat / 4 + off
    mel = melody(root, bars, 8, P.get('mden', 0.55), seed=P.get('seed', 1))
    for b in range(bars):
        d = prog[b % len(prog)]
        sec_part = b // 4  # 4마디 단위 (빌드업)
        ch = chord(root, sc, d, 4 if P.get('pad7') else 3)
        # 패드
        if P.get('pad'):
            for k, m in enumerate(ch):
                T.add(st(b, 0), inst(P['pad'], mtof(m + 12 * P.get('padoct', 0)), bl * 0.98), pan=(k - 1) * 0.4, vol=P.get('padv', 1.0))
        # 베이스
        if P.get('bass'):
            pat = P.get('bpat', [0, 8])
            for s16 in pat:
                note = deg(root - 24, sc, d) + (12 if (s16 in P.get('boct', [])) else 0)
                T.add(st(b, s16), inst(P['bass'], mtof(note), beat * P.get('blen', 0.9)), vol=P.get('bv', 1.0))
        # 아르페지오
        if P.get('arp') and sec_part >= P.get('arp_from', 0):
            rate = P.get('arp_rate', 2)
            for i in range(0, 16, rate):
                m = ch[(i // rate) % len(ch)] + 12 * P.get('arpoct', 1)
                T.add(st(b, i), inst(P['arp'], mtof(m), beat * rate / 4 * 0.9), pan=0.3 * np.sin(i), vol=P.get('arpv', 1.0))
        # 드럼
        dr = P.get('drums', {})
        if sec_part >= P.get('drum_from', 0):
            for dn, pat in dr.items():
                for s16 in pat:
                    T.add(st(b, s16), drum(dn, 1.0), pan=0.2 if dn in ('hat', 'ohat', 'shaker') else 0.0, vol=P.get('dv', 1.0))
        if b % 8 == 0 and P.get('crash'):
            T.add(st(b, 0), drum('crash'), vol=0.8)
        # 멜로디 (2마디 동기 · 뒤 절반은 변주)
        if P.get('lead') and sec_part >= P.get('lead_from', 1):
            half = b % 2
            for (i, dg, ln) in mel:
                if i // 8 != half: continue
                s16 = (i % 8) * 2
                dd = dg + (2 if (b // 2) % 4 == 3 and i % 3 == 0 else 0)
                m = deg(root, sc, dd + d % 2)
                T.add(st(b, s16), inst(P['lead'], mtof(m + 12 * P.get('leadoct', 0)), beat / 2 * ln * 0.95), pan=-0.1, vol=P.get('leadv', 1.0))
        if P.get('stab') and b % 2 == 1:
            for k, m in enumerate(ch):
                T.add(st(b, 14), inst('stab', mtof(m + 12), beat * 0.4), vol=0.8)
        if P.get('bell') and b % 2 == 0:
            T.add(st(b, 0), inst('bell', mtof(ch[-1] + 24), bl), pan=0.4, vol=P.get('bellv', 1.0))
    x = T.a
    if P.get('delay'): x = delay(x, beat * 0.75, 0.4, P['delay'])
    x = reverb(x, P.get('rev', 0.25), P.get('rsize', 1.0))
    # 끝에서 넘친 소리를 앞으로 감아 자연스럽게 반복
    L = T.L; y = x[:, :L].copy(); tail = x[:, L:L * 2] if x.shape[1] >= L * 2 else x[:, L:]
    y[:, :tail.shape[1]] += tail
    pk = np.max(np.abs(y)) + 1e-9
    y = np.tanh(y / pk * 1.4) / np.tanh(1.4) * 0.85
    out(name, y, P.get('loop', True))

def out(name, y, loop=True):
    pcm = (np.clip(y.T, -1, 1) * 32767).astype('<i2')
    tmp = os.path.join(MUS, name + '.wav')
    with wave.open(tmp, 'wb') as w:
        w.setnchannels(2); w.setsampwidth(2); w.setframerate(SR); w.writeframes(pcm.tobytes())
    subprocess.run(['ffmpeg', '-y', '-loglevel', 'error', '-i', tmp, '-c:a', 'libvorbis', '-q:a', '2', os.path.join(MUS, name + '.ogg')], check=True)
    os.remove(tmp)
    print('music', name, round(y.shape[1] / SR, 1), 's')

FOUR = {'kick': [0, 4, 8, 12], 'clap': [4, 12], 'hat': [2, 6, 10, 14]}
SONGS = {
    'lobby': dict(bpm=84, root=50, scale='dorian', prog=[0, 3, 5, 4], pad='airpad', padoct=0, arp='arp', arp_rate=4, arpoct=1, arpv=0.7, lead='flute', leadoct=1, lead_from=1, mden=0.35, rev=0.45, rsize=1.3, delay=0.3, bars=16, seed=4, bell=True, bellv=0.5),
    'kroma': dict(bpm=112, root=50, scale='dorian', prog=[0, 5, 3, 4], pad='pad', bass='bass', bpat=[0, 6, 8, 14], arp='arp', arp_rate=2, lead='lead', leadoct=1, drums={'kick': [0, 8, 10], 'snare': [4, 12], 'hat': [2, 6, 10, 14]}, drum_from=1, rev=0.3, delay=0.25, seed=11, crash=True),
    'ice': dict(bpm=96, root=52, scale='mpent', prog=[0, 3, 2, 4], pad='airpad', bass='subbass', bpat=[0, 10], bell=True, arp='arp', arp_rate=4, arpoct=2, lead='bell', leadoct=1, mden=0.4, drums={'kick': [0, 10], 'shaker': [2, 6, 10, 14], 'snare': [8]}, drum_from=1, rev=0.5, rsize=1.4, delay=0.35, seed=21),
    'fire': dict(bpm=140, root=48, scale='phryg', prog=[0, 1, 0, 6], pad='pad', padv=0.7, bass='dbass', bpat=[0, 2, 4, 6, 8, 10, 12, 14], blen=0.45, lead='brass', leadoct=1, drums={'kick2': [0, 6, 8], 'snare': [4, 12], 'hat': [0, 2, 4, 6, 8, 10, 12, 14], 'tom': [14]}, rev=0.22, stab=True, seed=31, crash=True),
    'ocean': dict(bpm=100, root=53, scale='lyd', prog=[0, 1, 4, 3], pad='airpad', bass='bass', bpat=[0, 7, 10], arp='pluck', arp_rate=4, arpoct=1, lead='flute', leadoct=1, swing=0.25, drums={'kick': [0, 10], 'shaker': [2, 6, 10, 14], 'clap': [12]}, drum_from=1, rev=0.45, delay=0.3, seed=41),
    'forest': dict(bpm=118, root=55, scale='Mpent', prog=[0, 3, 4, 2], pad='airpad', padv=0.8, bass='bass', bpat=[0, 8, 12], arp='pluck', arp_rate=2, arpoct=1, arpv=0.8, lead='flute', leadoct=1, mden=0.6, drums={'kick': [0, 8], 'shaker': [2, 6, 10, 14], 'tabla': [5, 13], 'clap': [12]}, drum_from=1, rev=0.35, seed=51),
    'desert': dict(bpm=104, root=57, scale='hijaz', prog=[0, 1, 0, 6], pad='pad', padv=0.6, bass='bass', bpat=[0, 3, 8, 11], arp='pluck', arp_rate=4, lead='pluck', leadoct=1, mden=0.65, drums={'tabla': [0, 3, 6, 10, 12], 'kick': [0, 8], 'shaker': [2, 6, 10, 14]}, rev=0.35, delay=0.25, seed=61),
    'dark': dict(bpm=78, root=50, scale='minor', prog=[0, 5, 3, 4], pad='organ', bass='subbass', bpat=[0, 8], lead='choir', leadoct=0, mden=0.3, bell=True, drums={'kick': [0], 'tom': [12]}, drum_from=1, rev=0.6, rsize=1.5, seed=71),
    'neon': dict(bpm=126, root=54, scale='minor', prog=[0, 5, 3, 6], pad='pad', padv=0.8, bass='dbass', bpat=[2, 6, 10, 14], blen=0.4, arp='sawarp', arp_rate=1, arpoct=1, lead='lead', leadoct=1, drums={'kick': [0, 4, 8, 12], 'clap': [4, 12], 'hat': [2, 6, 10, 14], 'ohat': [14]}, rev=0.25, delay=0.3, seed=81, crash=True),
    'overload': dict(bpm=158, root=48, scale='phryg', prog=[0, 1, 0, 1, 5, 6, 5, 1], pad='pad', padv=0.6, bass='dbass', bpat=[0, 2, 3, 6, 8, 10, 11, 14], blen=0.4, arp='sawarp', arp_rate=1, arpoct=2, arpv=0.8, lead='brass', leadoct=1, lead_from=0, mden=0.7, drums={'kick2': [0, 4, 8, 10, 12], 'snare': [4, 12], 'hat': [0, 2, 4, 6, 8, 10, 12, 14], 'tom': [14, 15]}, rev=0.2, stab=True, seed=91, crash=True),
    'final': dict(bpm=148, root=50, scale='hmin', prog=[0, 5, 3, 4, 0, 5, 6, 4], pad='choir', padv=1.2, bass='dbass', bpat=[0, 3, 6, 8, 11, 14], blen=0.5, lead='brass', leadoct=1, lead_from=0, mden=0.6, drums={'kick2': [0, 3, 8, 11], 'snare': [4, 12], 'hat': [2, 6, 10, 14], 'tom': [13, 14, 15]}, rev=0.3, stab=True, seed=101, crash=True, bell=True),
}

def intro():
    # 소로마 로고 (반짝 화음 + 물결) → 크로마 타이틀 (웅장한 상승) · 반복 없음
    T = Track(12.0)
    for k, m in enumerate([62, 66, 69, 74, 78]):
        T.add(0.15 + k * 0.09, inst('bell', mtof(m + 12), 1.5), pan=(k - 2) * 0.3, vol=0.9)
    sw = hp(noise(int(2.0 * SR)), 2500) * np.concatenate([np.linspace(0, 1, int(1.2 * SR)), np.linspace(1, 0, int(0.8 * SR))]) * 0.08
    T.add(0.3, sw)
    T.add(2.4, drum('boom'), vol=1.0)
    for k, m in enumerate([50, 57, 62, 65, 69]):
        T.add(2.45, inst('choir' if k > 1 else 'pad', mtof(m), 4.5), pan=(k - 2) * 0.3, vol=1.1)
    for i, m in enumerate([62, 65, 69, 74, 77, 81]):
        T.add(2.9 + i * 0.12, inst('arp', mtof(m), 0.2), vol=1.2)
    for i, m in enumerate([74, 72, 74, 77, 76]):
        T.add(3.6 + [0, 0.4, 0.6, 1.0, 1.6][i], inst('brass', mtof(m), [0.4, 0.2, 0.4, 0.6, 1.8][i]), vol=1.1)
    T.add(5.2, drum('crash'))
    T.add(5.2, drum('kick2'))
    for k, m in enumerate([50, 57, 62, 66, 69]):
        T.add(5.2, inst('airpad', mtof(m), 5.0), pan=(k - 2) * 0.3, vol=0.9)
    x = reverb(T.a, 0.45, 1.3)[:, :int(11.5 * SR)]
    x[:, -int(1.5 * SR):] *= np.linspace(1, 0, int(1.5 * SR))
    x = np.tanh(x / (np.max(np.abs(x)) + 1e-9) * 1.3) / np.tanh(1.3) * 0.85
    out('intro', x, False)

# ── 효과음 ──
def sfx_save(name, x, g=0.9):
    x = x / (np.max(np.abs(x)) + 1e-9) * g
    pcm = (np.clip(x, -1, 1) * 32767).astype('<i2')
    with wave.open(os.path.join(SND, name + '.wav'), 'wb') as w:
        w.setnchannels(1); w.setsampwidth(2); w.setframerate(SR); w.writeframes(pcm.tobytes())
    print('sfx', name)

def sfx():
    def env(n, k): return np.exp(-np.arange(n) / SR * k)
    n = int(0.06 * SR); sfx_save('hit', bp(noise(n), 1500, 6000) * env(n, 60) + wav('sin', 900, n) * env(n, 80) * 0.4, 0.5)
    n = int(0.16 * SR); t = np.arange(n) / SR; sfx_save('kill', np.sin(2 * np.pi * np.cumsum(500 + 600 * np.exp(-t * 20)) / SR) * env(n, 22) + bp(noise(n), 2000, 8000) * env(n, 40) * 0.3, 0.55)
    x = np.zeros(int(0.7 * SR))
    for i, m in enumerate([72, 76, 79, 84]):
        y = inst('arp', mtof(m), 0.18) * 3; s = int(i * 0.07 * SR); x[s:s + len(y)] += y[:len(x) - s]
    sfx_save('levelup', x, 0.8)
    x = np.zeros(int(0.5 * SR))
    for i, m in enumerate([79, 86]):
        y = inst('bell', mtof(m), 0.2); s = int(i * 0.06 * SR); x[s:s + len(y)] += y[:len(x) - s]
    sfx_save('pick', x, 0.8)
    n = int(0.05 * SR); sfx_save('click', wav('sin', 1200, n) * env(n, 90) + bp(noise(n), 3000, 8000) * env(n, 120) * 0.3, 0.5)
    x = np.zeros(int(0.45 * SR))
    for i, m in enumerate([88, 93]):
        y = wav('sq', mtof(m), int(0.12 * SR)) * env(int(0.12 * SR), 25); s = int(i * 0.07 * SR); x[s:s + len(y)] += y
    sfx_save('coin', lp(x, 6000), 0.6)
    n = int(0.25 * SR); t = np.arange(n) / SR; sfx_save('hurt', np.sin(2 * np.pi * np.cumsum(180 - 100 * t / 0.25) / SR) * env(n, 14) + lp(noise(n), 800) * env(n, 20) * 0.5, 0.75)
    n = int(1.4 * SR); t = np.arange(n) / SR
    sfx_save('boss', np.tanh(3 * (wav('saw', 55, n, vib=0.03) + wav('saw', 58, n))) * np.concatenate([np.linspace(0, 1, int(0.3 * SR)), np.ones(n - int(0.3 * SR))]) * env(n, 2.2) + drum('boom')[:n] * 0.8 if len(drum('boom')) >= n else np.tanh(3 * (wav('saw', 55, n) + wav('saw', 58, n))) * env(n, 2.2), 0.85)
    n = int(1.6 * SR); t = np.arange(n) / SR
    x = sum(wav('saw', 110 * 2 ** (t * 2.2), n) for _ in [0]) if False else np.sin(2 * np.pi * np.cumsum(110 * 2 ** (t * 2.0)) / SR)
    x = x * np.linspace(0, 1, n) ** 2 + hp(noise(n), 3000) * np.linspace(0, 1, n) ** 3 * 0.5
    x[-int(0.2 * SR):] *= np.linspace(1, 0, int(0.2 * SR))
    sfx_save('awaken', x, 0.7)
    sfx_save('ovl', drum('boom') + np.concatenate([np.tanh(4 * wav('sq', 65, int(1.0 * SR))) * env(int(1.0 * SR), 3), np.zeros(len(drum('boom')) - int(1.0 * SR))]) * 0.4, 0.9)
    x = np.zeros(int(1.8 * SR))
    for i, m in enumerate([72, 76, 79, 84, 88]):
        y = inst('brass', mtof(m), 0.25 if i < 4 else 1.0) * 3; s = int(i * 0.13 * SR); x[s:s + len(y)] += y[:len(x) - s]
    sfx_save('win', x, 0.8)
    x = np.zeros(int(1.8 * SR))
    for i, m in enumerate([67, 63, 60, 55]):
        y = inst('brass', mtof(m), 0.35 if i < 3 else 1.0) * 3; s = int(i * 0.22 * SR); x[s:s + len(y)] += y[:len(x) - s]
    sfx_save('lose', x, 0.75)
    # 감전: 지직거리는 전기
    n = int(0.22 * SR); tt = np.arange(n) / SR
    buzz = np.sign(np.sin(2 * np.pi * 95 * tt)) * (rng.random(n) < 0.35)
    sfx_save('zap', (hp(noise(n), 2500) * 0.6 + buzz * 0.5) * env(n, 14) * (0.6 + 0.4 * np.sign(np.sin(2 * np.pi * 37 * tt))), 0.55)
    # 기절: 띠용 + 작은 종
    n = int(0.45 * SR); tt = np.arange(n) / SR
    x = np.sin(2 * np.pi * np.cumsum(300 + 120 * np.sin(2 * np.pi * 9 * tt) * np.exp(-tt * 3)) / SR) * env(n, 6)
    x[:len(inst('bell', mtof(96), 0.2))] += inst('bell', mtof(96), 0.2)[:n] * 2
    sfx_save('stun', x, 0.6)
    # 얼음: 쨍 하고 금 가는 소리
    n = int(0.35 * SR)
    sfx_save('freeze', hp(noise(n), 5000) * env(n, 25) * 0.6 + inst('bell', mtof(100), 0.2)[:n] * 1.5 + wav('sin', 2600, n) * env(n, 30) * 0.3, 0.55)
    # 화상: 화르륵
    n = int(0.4 * SR); tt = np.arange(n) / SR
    sfx_save('burn', bp(noise(n), 300, 2500) * np.sin(np.pi * tt / 0.4) * (0.7 + 0.3 * np.sin(2 * np.pi * 23 * tt)), 0.5)
    n = int(0.5 * SR); t = np.arange(n) / SR; sfx_save('mine', np.sin(2 * np.pi * np.cumsum(400 + 900 * t) / SR) * env(n, 6) * 0.6 + inst('bell', mtof(84), 0.3)[:n], 0.7)

if __name__ == '__main__':
    only = sys.argv[1:]
    if not only or 'sfx' in only: sfx()
    if not only or 'intro' in only: intro()
    for k, P in SONGS.items():
        if not only or k in only: song(k, P)
