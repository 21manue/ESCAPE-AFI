"""Stylized, seamlessly tiling ground textures (toy / cartoon look).
Outputs into textures/: grass, dirt, mall_floor -> *_albedo.png + *_normal.png (1024x1024),
plus *_preview3x3.png to check seams. Normal maps are OpenGL-style (Y+), as Godot expects."""
import os
import numpy as np
from PIL import Image, ImageDraw, ImageFilter

N = 1024
OUT = 'textures'
os.makedirs(OUT, exist_ok=True)
rng = np.random.default_rng(42)


def hexc(h):
    return np.array([int(h[i:i + 2], 16) for i in (1, 3, 5)]) / 255.0


def noise(freq, rough=1.0, seed=None):
    """Periodic band-limited noise via FFT -> tiles perfectly. freq ~ features per tile."""
    r = np.random.default_rng(seed)
    white = r.standard_normal((N, N))
    fy = np.fft.fftfreq(N)[:, None] * N
    fx = np.fft.fftfreq(N)[None, :] * N
    f = np.sqrt(fx ** 2 + fy ** 2)
    amp = np.exp(-(f / freq) ** 2) * (1 + f) ** (-rough * 0.5)
    amp[0, 0] = 0
    n = np.real(np.fft.ifft2(np.fft.fft2(white) * amp))
    n = (n - n.mean()) / (n.std() + 1e-9)
    return n


def smooth(e0, e1, x):
    t = np.clip((x - e0) / (e1 - e0), 0, 1)
    return t * t * (3 - 2 * t)


def lerp(a, b, t):
    return a * (1 - t[..., None]) + b * t[..., None]


def normal_from_height(h, strength):
    dx = (np.roll(h, -1, 1) - np.roll(h, 1, 1)) * 0.5 * strength
    dy = (np.roll(h, -1, 0) - np.roll(h, 1, 0)) * 0.5 * strength
    nrm = np.stack([-dx, dy, np.ones_like(h)], -1)          # OpenGL (Y+)
    nrm /= np.linalg.norm(nrm, axis=-1, keepdims=True)
    return nrm * 0.5 + 0.5


def wrap_draw(draw_fn, img_size=N):
    """Call draw_fn(offset_x, offset_y) for the 9 wrapped copies so shapes tile."""
    for ox in (-img_size, 0, img_size):
        for oy in (-img_size, 0, img_size):
            draw_fn(ox, oy)


def save(name, rgb, nrm):
    Image.fromarray((np.clip(rgb, 0, 1) * 255 + 0.5).astype(np.uint8)).save(f'{OUT}/{name}_albedo.png')
    Image.fromarray((np.clip(nrm, 0, 1) * 255 + 0.5).astype(np.uint8)).save(f'{OUT}/{name}_normal.png')
    tile = Image.open(f'{OUT}/{name}_albedo.png')
    prev = Image.new('RGB', (N * 3, N * 3))
    for i in range(3):
        for j in range(3):
            prev.paste(tile, (i * N, j * N))
    prev.resize((1536, 1536), Image.LANCZOS).save(f'{OUT}/{name}_preview3x3.png')


def stamp_layer(shapes_fn, blur=0):
    """Draw shapes into an 'L' mask (with wrap) and return float array 0..1."""
    m = Image.new('L', (N, N), 0)
    d = ImageDraw.Draw(m)
    shapes_fn(d)
    if blur:
        # blur with wrap: pad by tiling, blur, crop
        big = Image.new('L', (N * 3, N * 3))
        for i in range(3):
            for j in range(3):
                big.paste(m, (i * N, j * N))
        big = big.filter(ImageFilter.GaussianBlur(blur))
        m = big.crop((N, N, 2 * N, 2 * N))
    return np.asarray(m, dtype=np.float64) / 255.0


# =========================== GRASS ===========================
def grass():
    dark, mid, lite = hexc('#43a243'), hexc('#5fbf4a'), hexc('#93d963')
    big = noise(4, seed=1)
    med = noise(14, seed=2)
    fine = noise(90, seed=3)
    t = 0.5 + 0.11 * big + 0.12 * med + 0.05 * fine
    t = smooth(0.15, 0.85, t)
    rgb = lerp(dark, mid, smooth(0.0, 0.5, t))
    rgb = lerp(rgb, lite, smooth(0.55, 1.0, t) * 0.8)

    # stylized blade tufts (little 3-blade "V" strokes), wrapped
    blades = []
    for _ in range(1400):
        x, y = rng.uniform(0, N, 2)
        s = rng.uniform(9, 17)
        blades.append((x, y, s, rng.uniform(-0.35, 0.35)))

    def draw_blades(d, shade):
        def fn(ox, oy):
            for x, y, s, lean in blades:
                x += ox; y += oy
                for k, ang in enumerate((-0.45, 0.0, 0.45)):
                    a = ang + lean
                    tipx, tipy = x + np.sin(a) * s, y - np.cos(a) * s * 1.3
                    w = s * 0.18
                    if shade == 'body':
                        d.polygon([(x - w, y), (x + w, y), (tipx, tipy)], fill=255)
                    else:  # highlight on left edge
                        d.polygon([(x - w, y), (x - w * 0.2, y), (tipx, tipy)], fill=255)
        wrap_draw(fn)

    body = stamp_layer(lambda d: draw_blades(d, 'body'), blur=0.6)
    hi = stamp_layer(lambda d: draw_blades(d, 'hi'), blur=0.6)
    shadow = stamp_layer(lambda d: draw_blades(d, 'body'), blur=4)
    shadow = np.roll(np.roll(shadow, 3, 0), 2, 1)

    rgb = rgb * (1 - 0.22 * np.clip(shadow - body, 0, 1)[..., None])       # soft contact shadow
    rgb = lerp(rgb, rgb * 1.10 + 0.02, body * 0.9)
    rgb = lerp(rgb, lite * 1.05, hi * 0.55)
    # a few tiny flowers for charm
    flowers = [(rng.uniform(0, N), rng.uniform(0, N), c) for c in
               ['#fff6d8', '#ffd84d', '#fff6d8', '#ffb3c7', '#fff6d8', '#ffd84d'] * 2]
    img = Image.fromarray((np.clip(rgb, 0, 1) * 255).astype(np.uint8))
    d = ImageDraw.Draw(img)

    def fl(ox, oy):
        for x, y, c in flowers:
            x += ox; y += oy
            for a in range(5):
                px, py = x + 6 * np.cos(a * 1.2566), y + 6 * np.sin(a * 1.2566)
                d.ellipse([px - 4.5, py - 4.5, px + 4.5, py + 4.5], fill=c)
            d.ellipse([x - 3.5, y - 3.5, x + 3.5, y + 3.5], fill='#f2a93b')
    wrap_draw(fl)
    rgb = np.asarray(img, dtype=np.float64) / 255.0

    height = 0.6 * body + 0.15 * big + 0.1 * med
    save('grass', rgb, normal_from_height(height, 6.0))


# =========================== DIRT ===========================
def dirt():
    dark, mid, lite = hexc('#916443'), hexc('#a7774f'), hexc('#c39466')
    big = noise(5, seed=11)
    med = noise(20, seed=12)
    fine = noise(160, seed=13)
    t = 0.5 + 0.10 * big + 0.13 * med
    rgb = lerp(dark, mid, smooth(0.15, 0.55, t))
    rgb = lerp(rgb, lite, smooth(0.6, 0.95, t) * 0.7)
    rgb *= (1 + 0.035 * fine)[..., None]

    pebbles = []
    for _ in range(260):
        x, y = rng.uniform(0, N, 2)
        rx = rng.uniform(5, 15); ry = rx * rng.uniform(0.6, 0.9)
        pebbles.append((x, y, rx, ry, rng.uniform(0.85, 1.1)))

    def peb(d, kind):
        def fn(ox, oy):
            for x, y, rx, ry, v in pebbles:
                x += ox; y += oy
                if kind == 'body':
                    d.ellipse([x - rx, y - ry, x + rx, y + ry], fill=int(255 * min(v, 1)))
                elif kind == 'hi':
                    d.ellipse([x - rx * 0.6, y - ry * 0.75, x + rx * 0.15, y - ry * 0.05], fill=255)
        wrap_draw(fn)

    body = stamp_layer(lambda d: peb(d, 'body'), blur=0.8)
    hi = stamp_layer(lambda d: peb(d, 'hi'), blur=1.5)
    shad = np.roll(np.roll(stamp_layer(lambda d: peb(d, 'body'), blur=4), 4, 0), 3, 1)
    rgb = rgb * (1 - 0.3 * np.clip(shad - body, 0, 1)[..., None])
    peb_col = hexc('#b9a48c')
    rgb = lerp(rgb, peb_col * (0.95 + 0.1 * med[..., None] * 0.3), body)
    rgb = lerp(rgb, hexc('#e3d6c4'), hi * body * 0.6)

    height = 0.7 * body + 0.2 * big + 0.15 * med + 0.03 * fine
    save('dirt', rgb, normal_from_height(height, 5.0))


# =========================== MALL FLOOR ===========================
def mall_floor():
    tiles = 2                                # 2x2 large tiles per texture
    ts = N // tiles
    base = hexc('#ece8e2')
    y, x = np.mgrid[0:N, 0:N]
    tx, ty = x // ts, y // ts
    lx, ly = (x % ts) / ts, (y % ts) / ts

    # per-tile tone + marble veins (warped noise -> sharp lines)
    tone = np.zeros((N, N))
    tr = np.random.default_rng(5)
    for i in range(tiles):
        for j in range(tiles):
            tone[(ty == j) & (tx == i)] = tr.uniform(-0.018, 0.018)
    warp = noise(3, seed=21) * 0.5 + noise(9, seed=22) * 0.15
    veins = np.abs(np.sin(np.pi * (2 * x + 3 * y) / N + warp * 3.0))   # integer freqs -> tiles
    veins = 1 - smooth(0.0, 0.35, veins)
    veins2 = 1 - smooth(0.0, 0.03, np.abs(np.sin(np.pi * (5 * x - 2 * y) / N + noise(10, seed=23) * 2.5)))
    cloud = noise(8, seed=24)

    rgb = base + tone[..., None] + 0.02 * cloud[..., None]
    rgb = lerp(rgb, hexc('#cfc8bf'), veins * 0.22 + veins2 * 0.0)

    # grout lines with a soft bevel on the tile edges
    edge = np.minimum(np.minimum(lx, 1 - lx), np.minimum(ly, 1 - ly)) * ts   # px to nearest edge
    grout = edge < 2.2
    bevel = smooth(2.2, 8.0, edge)
    rgb = rgb * (0.94 + 0.06 * bevel)[..., None]
    rgb[grout] = hexc('#b9b2a8')

    height = np.where(grout, 0.0, 0.4 + 0.6 * bevel) + 0.01 * cloud
    save('mall_floor', rgb, normal_from_height(height, 4.0))


if __name__ == '__main__':
    grass()
    dirt()
    mall_floor()

    # contact sheet of all three
    sheet = Image.new('RGB', (3 * 512 + 40, 512 + 20), (30, 30, 34))
    for k, name in enumerate(['grass', 'dirt', 'mall_floor']):
        im = Image.open(f'{OUT}/{name}_preview3x3.png').resize((512, 512), Image.LANCZOS)
        sheet.paste(im, (10 + k * 522, 10))
    sheet.save(f'{OUT}/_overview.png')
    print('done')
