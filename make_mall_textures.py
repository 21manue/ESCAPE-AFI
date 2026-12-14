"""Seamless mall-interior textures (food-court look: light oak floor, grey stone floor,
white painted columns/trusses, white linear ceiling, white wall panels, dark wood slats).
Outputs into textures/mall/: *_albedo.png + *_normal.png (1024x1024), *_preview3x3.png, _overview.png."""
import os
import numpy as np
from PIL import Image
from make_textures import N, hexc, noise, smooth, lerp, normal_from_height

OUT = 'textures/mall'
os.makedirs(OUT, exist_ok=True)
y, x = np.mgrid[0:N, 0:N]


def noise_aniso(fx_freq, fy_freq, seed):
    """Periodic noise stretched differently along x and y (wood grain, brushed paint)."""
    r = np.random.default_rng(seed)
    white = r.standard_normal((N, N))
    fy = np.fft.fftfreq(N)[:, None] * N
    fx = np.fft.fftfreq(N)[None, :] * N
    amp = np.exp(-((fx / fx_freq) ** 2 + (fy / fy_freq) ** 2))
    amp[0, 0] = 0
    n = np.real(np.fft.ifft2(np.fft.fft2(white) * amp))
    return (n - n.mean()) / (n.std() + 1e-9)


def save(name, rgb, height, strength):
    Image.fromarray((np.clip(rgb, 0, 1) * 255 + 0.5).astype(np.uint8)).save(f'{OUT}/{name}_albedo.png')
    nrm = normal_from_height(height, strength)
    Image.fromarray((np.clip(nrm, 0, 1) * 255 + 0.5).astype(np.uint8)).save(f'{OUT}/{name}_normal.png')
    tile = Image.open(f'{OUT}/{name}_albedo.png')
    prev = Image.new('RGB', (N * 3, N * 3))
    for i in range(3):
        for j in range(3):
            prev.paste(tile, (i * N, j * N))
    prev.resize((1536, 1536), Image.LANCZOS).save(f'{OUT}/{name}_preview3x3.png')


def grain_lines(axis_coord, warp, freq, sharp):
    """Soft parallel grain lines; freq must be an integer (lines per tile) to stay seamless."""
    return smooth(sharp, 1.0, np.abs(np.sin(np.pi * freq * axis_coord / N + warp)))


# ======================= 1. LIGHT OAK PLANK FLOOR =======================
def floor_wood():
    rows = 8                              # plank rows per tile (planks run along X)
    ph = N // rows
    r = np.random.default_rng(101)
    dark, mid, lite = hexc('#b98450'), hexc('#d3a067'), hexc('#e6bb82')

    plank_id = np.zeros((N, N), dtype=np.int64)
    joint = np.zeros((N, N), dtype=bool)
    for row in range(rows):
        # 2 joints per row, staggered, positions wrap around the tile edge
        start = r.uniform(0, N)
        cuts = sorted([(start + k * N / 2 + r.uniform(-90, 90)) % N for k in range(2)])
        ys = slice(row * ph, (row + 1) * ph)
        xs = x[ys]
        seg = np.searchsorted(cuts, xs, side='right') % len(cuts)
        plank_id[ys] = row * 10 + seg
        for c in cuts:
            d = np.abs(((xs - c + N / 2) % N) - N / 2)
            joint[ys] |= d < 1.5

    ids = np.unique(plank_id)
    tone = {i: r.uniform(-0.06, 0.06) for i in ids}
    shift = {i: r.uniform(0, 2 * np.pi) for i in ids}
    t_map = np.vectorize(tone.get)(plank_id)
    s_map = np.vectorize(shift.get)(plank_id)

    warp = noise_aniso(3, 25, 102) * 0.9 + s_map
    g1 = grain_lines(y, warp, rows * 6, 0.55)            # fine grain along planks
    fib = noise_aniso(6, 140, 103)                       # long fibre streaks
    rgb = lerp(dark, mid, 0.55 + 0.45 * g1) + (t_map[..., None] * np.array([1, 0.85, 0.6]))
    rgb = lerp(rgb, lite, smooth(0.8, 2.2, fib) * 0.35)
    rgb *= (1 + 0.025 * noise(60, seed=104))[..., None]

    seam_y = (y % ph < 2) | (y % ph > ph - 2)
    gap = seam_y | joint
    rgb[gap] = hexc('#7a5433')
    edge = np.minimum(y % ph, ph - 1 - y % ph)
    bevel = smooth(0, 6, edge)
    rgb *= (0.93 + 0.07 * bevel)[..., None]
    height = np.where(gap, 0.0, 0.5 + 0.5 * bevel) + 0.02 * g1
    save('floor_wood', rgb, height, 3.0)


# ======================= 2. GREY STONE FLOOR (large tiles) =======================
def floor_stone():
    tw, th = N // 2, N // 4                # 2 x 4 rectangular tiles, every other row offset
    row = y // th
    xo = (x + (row % 2) * (tw // 2)) % N
    tid = row * 10 + xo // tw
    r = np.random.default_rng(201)
    tone = np.vectorize({i: r.uniform(-0.025, 0.025) for i in np.unique(tid)}.get)(tid)
    base = hexc('#b4b3ae')
    cloud = noise(14, seed=202)
    speck = noise(400, seed=203)
    rgb = base + tone[..., None] + 0.010 * cloud[..., None]
    rgb = lerp(rgb, hexc('#8c8a85'), smooth(1.6, 2.4, speck) * 0.6)
    rgb = lerp(rgb, hexc('#dcdbd6'), smooth(1.6, 2.4, -speck) * 0.5)
    lx, ly = xo % tw, y % th
    edge = np.minimum(np.minimum(lx, tw - 1 - lx), np.minimum(ly, th - 1 - ly))
    grout = edge < 1.5
    rgb[grout] = hexc('#8f8d88')
    height = np.where(grout, 0.0, 1.0) + 0.01 * cloud
    save('floor_stone', rgb, height, 3.0)


# ======================= 3. WHITE PAINTED COLUMN / TRUSS STEEL =======================
def column_white():
    base = hexc('#f0efeb')
    brushed = noise_aniso(60, 4, 301)       # faint vertical streaks of the paint
    cloud = noise(5, seed=302)
    orange = noise(220, seed=303)           # slight paint "orange peel"
    rgb = base + (0.004 * cloud + 0.003 * brushed + 0.004 * orange)[..., None] * np.array([1, 1, 0.97])
    height = 0.02 * orange + 0.01 * brushed
    save('column_white', rgb, height, 6.0)


# ======================= 4. WHITE LINEAR SLAT CEILING =======================
def ceiling_slats():
    pitch = 64                              # 16 slats per tile (N / 64)
    gap = 10
    ly = y % pitch
    sid = y // pitch
    r = np.random.default_rng(401)
    tone = np.vectorize({i: r.uniform(-0.012, 0.012) for i in np.unique(sid)}.get)(sid)
    base = hexc('#f2f2ef')
    rgb = base * (0.95 + 0.05 * np.sin(np.pi * np.clip(ly / (pitch - gap), 0, 1)))[..., None]
    rgb = rgb + tone[..., None] + 0.006 * noise(4, seed=402)[..., None]
    in_gap = ly >= pitch - gap
    rgb[in_gap] = hexc('#5a5d62')
    height = np.where(in_gap, 0.0, 0.7 + 0.3 * np.sin(np.pi * np.clip(ly / (pitch - gap), 0, 1)))
    save('ceiling_slats', rgb, height, 4.0)


# ======================= 5. WHITE WALL PANELS =======================
def wall_panels():
    pw, ph = N // 2, N // 4                 # 2 x 4 panels, large composite cladding
    lx, ly = x % pw, y % ph
    pid = (y // ph) * 10 + x // pw
    r = np.random.default_rng(501)
    tone = np.vectorize({i: r.uniform(-0.015, 0.015) for i in np.unique(pid)}.get)(pid)
    base = hexc('#e9e8e4')
    rgb = base + tone[..., None] + 0.003 * noise(8, seed=502)[..., None]
    edge = np.minimum(np.minimum(lx, pw - 1 - lx), np.minimum(ly, ph - 1 - ly))
    joint = edge < 3
    rgb *= (0.96 + 0.04 * smooth(3, 10, edge))[..., None]
    rgb[joint] = hexc('#a9a8a4')
    height = np.where(joint, 0.0, 1.0)
    save('wall_panels', rgb, height, 3.0)


# ======================= 6. DARK WOOD VERTICAL SLATS (kiosk cladding) =======================
def wall_wood_slats():
    pitch, gap = 64, 12                     # 16 slats per tile
    lx = x % pitch
    sid = x // pitch
    r = np.random.default_rng(601)
    tone = np.vectorize({i: r.uniform(-0.05, 0.05) for i in np.unique(sid)}.get)(sid)
    shift = np.vectorize({i: r.uniform(0, 6.28) for i in np.unique(sid)}.get)(sid)
    dark, mid = hexc('#4d3423'), hexc('#7a553a')
    warp = noise_aniso(20, 3, 602) * 0.8 + shift
    g = grain_lines(x, warp, 16 * 5, 0.5)
    rgb = lerp(dark, mid, 0.5 + 0.5 * g) + tone[..., None]
    rgb = lerp(rgb, hexc('#9a7050'), smooth(1.2, 2.5, noise_aniso(120, 5, 603)) * 0.3)
    w = pitch - gap
    round_ = np.sin(np.pi * np.clip(lx / w, 0, 1))
    rgb *= (0.82 + 0.18 * round_)[..., None]
    in_gap = lx >= w
    rgb[in_gap] = hexc('#1c1410')
    height = np.where(in_gap, 0.0, 0.6 + 0.4 * round_) + 0.02 * g
    save('wall_wood_slats', rgb, height, 4.0)


if __name__ == '__main__':
    names = ['floor_wood', 'floor_stone', 'column_white', 'ceiling_slats', 'wall_panels', 'wall_wood_slats']
    for n in names:
        globals()[n]()
        print('ok', n)
    sheet = Image.new('RGB', (3 * 512 + 40, 2 * 512 + 30), (30, 30, 34))
    for k, n in enumerate(names):
        im = Image.open(f'{OUT}/{n}_preview3x3.png').resize((512, 512), Image.LANCZOS)
        sheet.paste(im, (10 + (k % 3) * 522, 10 + (k // 3) * 522))
    sheet.save(f'{OUT}/_overview.png')
