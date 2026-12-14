"""Stylized toy-style tree, rendered as union of spheres (orthographic),
soft toon shading + ambient occlusion, transparent background.
Output: tree.png (1024x1024 RGBA), meant as an image-to-3D (Tripo AI) input."""
import math
import numpy as np
from PIL import Image

SS = 2                      # supersampling
OUT = 1024
W = H = OUT * SS
rng = np.random.default_rng(7)

spheres = []                # (x, y, z, r, material, tint)  world: y up, z toward camera


def add(x, y, z, r, mat, tint=(0, 0, 0)):
    spheres.append((x * SS, y * SS, z * SS, r * SS, mat, tint))


def bezier(p0, p1, p2, t):
    return [(1 - t) ** 2 * a + 2 * (1 - t) * t * b + t ** 2 * c for a, b, c in zip(p0, p1, p2)]


def limb(p0, p1, p2, r0, r1, step=3.0):
    length = math.dist(p0, p1) + math.dist(p1, p2)
    n = max(2, int(length / step))
    for i in range(n + 1):
        t = i / n
        x, y, z = bezier(p0, p1, p2, t)
        add(x, y, z, r0 + (r1 - r0) * t, 0)


# ---------------- trunk + roots + branches (material 0) ----------------
base_y = 90
CUT_Y = base_y            # flat bottom so the asset sits on the ground
limb((512, base_y - 20, 0), (503, 230, 0), (515, 390, 0), 70, 44)       # main trunk
for dx, dz in [(-95, 0), (95, 0), (-62, 40), (64, 38), (-55, -50), (58, -50)]:  # root flares
    limb((512 + dx, base_y - 12, dz), (512 + dx * 0.55, base_y + 5, dz * 0.55),
         (512, base_y + 85, 0), 24, 52)
limb((514, 370, 0), (440, 430, 10), (370, 510, 15), 36, 20)               # left branch
limb((516, 375, 0), (595, 435, 0), (655, 515, 10), 34, 19)                # right branch
limb((515, 390, 0), (512, 480, -10), (508, 590, 0), 32, 18)               # center leader

# ---------------- foliage clusters (material 1) ----------------
clusters = [  # x, y, z, R   -> round, full dome
    (512, 650, 0, 210),
    (320, 600, 20, 152),
    (705, 605, 10, 152),
    (390, 770, 15, 150),
    (635, 775, 0, 150),
    (512, 520, 85, 140),
    (512, 800, -20, 150),
    (215, 545, -10, 108),
    (810, 550, -10, 106),
    (300, 470, 40, 100),
    (725, 475, 40, 100),
]
golden = math.pi * (3 - math.sqrt(5))
for ci, (cx, cy, cz, R) in enumerate(clusters):
    tint = rng.normal(0, 0.025, 3) * np.array([1.0, 0.7, 0.4])
    add(cx, cy, cz, R * 0.86, 1, tuple(tint))
    n = 20
    for i in range(n):
        yy = 1 - (i / (n - 1)) * 2
        rad = math.sqrt(max(0.0, 1 - yy * yy))
        th = golden * i + ci
        d = np.array([math.cos(th) * rad, yy, math.sin(th) * rad])
        d += rng.normal(0, 0.10, 3)
        d /= np.linalg.norm(d)
        if d[1] < -0.75:            # keep the underside smoother
            continue
        br = R * rng.uniform(0.42, 0.52)
        p = np.array([cx, cy, cz]) + d * R * 0.55
        add(*p, br, 1, tuple(tint))

S = np.array([s[:4] for s in spheres], dtype=np.float64)
MAT = np.array([s[4] for s in spheres])
TINT = np.array([s[5] for s in spheres], dtype=np.float64)

# ---------------- rasterize (orthographic z-buffer) ----------------
zbuf = np.full((H, W), -np.inf)
ids = np.full((H, W), -1, dtype=np.int32)
for i, (x, y, z, r) in enumerate(S):
    py = H - y                                   # image row of center
    x0, x1 = int(max(0, x - r - 1)), int(min(W, x + r + 2))
    y0, y1 = int(max(0, py - r - 1)), int(min(H, py + r + 2))
    if x0 >= x1 or y0 >= y1:
        continue
    gx, gy = np.meshgrid(np.arange(x0, x1) + 0.5, np.arange(y0, y1) + 0.5)
    d2 = (gx - x) ** 2 + (gy - py) ** 2
    inside = d2 < r * r
    hz = np.where(inside & ((H - gy) >= CUT_Y * SS), z + np.sqrt(np.maximum(r * r - d2, 0)), -np.inf)
    sub = zbuf[y0:y1, x0:x1]
    better = hz > sub
    sub[better] = hz[better]
    ids[y0:y1, x0:x1][better] = i

mask = ids >= 0
yy, xx = np.nonzero(mask)
sid = ids[yy, xx]
P = np.stack([xx + 0.5, H - (yy + 0.5), zbuf[yy, xx]], axis=1)
N = (P - S[sid, :3]) / S[sid, 3:4]
N /= np.linalg.norm(N, axis=1, keepdims=True)

# ---------------- ambient occlusion (analytic sphere occluders) ----------------
ao = np.ones(len(P))
CH = 200_000
for a in range(0, len(P), CH):
    p = P[a:a + CH]; n = N[a:a + CH]; s_self = sid[a:a + CH]
    acc = np.ones(len(p))
    for j, (x, y, z, r) in enumerate(S):
        v = np.array([x, y, z]) - p
        d = np.linalg.norm(v, axis=1)
        far = d > r * 3.2
        if far.all():
            continue
        cosv = np.einsum('ij,ij->i', n, v) / np.maximum(d, 1e-6)
        occ = np.clip(cosv, 0, 1) * (r * r) / np.maximum(d * d, r * r)
        occ[(s_self == j) | far] = 0
        acc *= 1 - 0.55 * occ
    ao[a:a + CH] = acc
ao = np.clip(ao, 0, 1) ** 0.85


# ---------------- shading ----------------
def smooth(e0, e1, x):
    t = np.clip((x - e0) / (e1 - e0), 0, 1)
    return t * t * (3 - 2 * t)


def hexc(h):
    return np.array([int(h[i:i + 2], 16) for i in (1, 3, 5)]) / 255.0


L = np.array([-0.45, 0.70, 0.55]); L /= np.linalg.norm(L)
ndl = N @ L
wrap = (ndl + 0.35) / 1.35
rim = (1 - np.clip(N[:, 2], 0, 1)) ** 3

palettes = {
    0: (hexc('#4a2c1d'), hexc('#7d5035'), hexc('#a8744c')),   # bark
    1: (hexc('#2e7d3b'), hexc('#58b947'), hexc('#a6e46b')),   # leaves
}
col = np.zeros((len(P), 3))
for m, (dark, mid, lite) in palettes.items():
    k = MAT[sid] == m
    w = wrap[k]
    b1 = smooth(0.30, 0.48, w)[:, None]
    b2 = smooth(0.72, 0.86, w)[:, None]
    c = dark * (1 - b1) + mid * b1
    c = c * (1 - b2 * 0.85) + lite * (b2 * 0.85)
    if m == 1:
        c = c + TINT[sid[k]]
        # warm/cool split: cooler shadows, sunnier tops
        c = c + (N[k, 1:2] > 0.55) * np.array([0.03, 0.02, -0.02]) * smooth(0.55, 0.9, N[k, 1])[:, None]
    else:
        # subtle vertical bark grain
        grain = 0.5 + 0.5 * np.sin(P[k, 0] / SS * 0.12 + np.sin(P[k, 1] / SS * 0.05) * 3)
        c = c * (0.96 + 0.04 * grain[:, None])
    col[k] = c

col = col * (0.45 + 0.55 * ao[:, None])                     # AO
col = col + rim[:, None] * 0.10 * np.array([0.9, 1.0, 0.85])  # soft rim
spec = np.clip(N @ ((L + np.array([0, 0, 1])) / np.linalg.norm(L + np.array([0, 0, 1]))), 0, 1) ** 40
col = col + spec[:, None] * 0.10
col = np.clip(col, 0, 1)

rgba = np.zeros((H, W, 4))
rgba[yy, xx, :3] = col
rgba[yy, xx, 3] = 1.0

# ---------------- downsample (premultiplied box filter) ----------------
pm = rgba.copy(); pm[..., :3] *= pm[..., 3:4]
pm = pm.reshape(OUT, SS, OUT, SS, 4).mean(axis=(1, 3))
a = pm[..., 3:4]
pm[..., :3] = np.where(a > 0, pm[..., :3] / np.maximum(a, 1e-6), 0)
img = Image.fromarray((np.clip(pm, 0, 1) * 255 + 0.5).astype(np.uint8))

# center & fit with margin on a square canvas
bbox = img.getbbox()
crop = img.crop(bbox)
scale = (OUT * 0.88) / max(crop.size)
crop = crop.resize((round(crop.width * scale), round(crop.height * scale)), Image.LANCZOS)
canvas = Image.new('RGBA', (OUT, OUT), (0, 0, 0, 0))
canvas.paste(crop, ((OUT - crop.width) // 2, (OUT - crop.height) // 2), crop)
canvas.save('tree.png')

prev = Image.new('RGBA', (OUT, OUT), (235, 235, 240, 255))
prev.alpha_composite(canvas)
prev.convert('RGB').save('preview_on_gray.png')
print('spheres:', len(S), 'bbox:', bbox)
