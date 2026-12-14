"""Install a Tripo Studio GLB export as a game asset.

python tools/tripo_install.py <raw_export.glb> <Stem> <texture_px>

- decodes EXT_meshopt_compression / KHR_mesh_quantization with glTF-Transform
  (set GLTF_TRANSFORM to its executable, otherwise npx is used)
- writes assets/tripo/<Stem>.glb without embedded images (geometry + UVs only)
- writes assets/tripo/<Stem>.png, the base color texture at <texture_px>
- writes Godot import settings: VRAM BPTC high quality with mipmaps
The game applies the toon material (assets/sorbet.gdshader) with that texture.
"""
import io, json, os, shutil, struct, subprocess, sys, tempfile
from pathlib import Path
from PIL import Image

root = Path(__file__).resolve().parents[1]
out_dir = root / 'assets' / 'tripo'
out_dir.mkdir(exist_ok=True)

IMPORT_PNG = """[remap]

importer="texture"
type="CompressedTexture2D"

[deps]

source_file="res://assets/tripo/{name}"

[params]

compress/mode=2
compress/high_quality=true
compress/lossy_quality=0.7
compress/uastc_level=0
compress/rdo_quality_loss=0.0
compress/hdr_compression=1
compress/normal_map=0
compress/channel_pack=0
mipmaps/generate=true
mipmaps/limit=-1
roughness/mode=0
roughness/src_normal=""
process/channel_remap/red=0
process/channel_remap/green=1
process/channel_remap/blue=2
process/channel_remap/alpha=3
process/fix_alpha_border=true
process/premult_alpha=false
process/normal_map_invert_y=false
process/hdr_as_srgb=false
process/hdr_clamp_exposure=false
process/size_limit=0
detect_3d/compress_to=1
"""


def read_glb(path):
    data = Path(path).read_bytes()
    n = struct.unpack_from('<I', data, 12)[0]
    j = json.loads(data[20:20 + n])
    p = 20 + n
    blen = struct.unpack_from('<I', data, p)[0]
    return j, data[p + 8:p + 8 + blen]


def write_glb(path, j, binary):
    js = json.dumps(j, separators=(',', ':')).encode()
    js += b' ' * (-len(js) % 4)
    binary = bytes(binary) + b'\0' * (-len(binary) % 4)
    total = 12 + 8 + len(js) + 8 + len(binary)
    with open(path, 'wb') as f:
        f.write(struct.pack('<III', 0x46546C67, 2, total))
        f.write(struct.pack('<II', len(js), 0x4E4F534A)); f.write(js)
        f.write(struct.pack('<II', len(binary), 0x004E4942)); f.write(binary)


def decode(src, dst):
    tool = os.environ.get('GLTF_TRANSFORM')
    cmd = [tool] if tool else ['npx', '--yes', '@gltf-transform/cli@4']
    subprocess.run(cmd + ['dequantize', str(src), str(dst)], check=True, capture_output=True, shell=os.name == 'nt' and not tool)


def gt(args):
    tool = os.environ.get('GLTF_TRANSFORM')
    cmd = [tool] if tool else ['npx', '--yes', '@gltf-transform/cli@4']
    subprocess.run(cmd + args, check=True, capture_output=True, shell=os.name == 'nt' and not tool)


def triangles(path):
    j, _ = read_glb(path)
    return sum(j['accessors'][p['indices']]['count'] // 3 for m in j['meshes'] for p in m['primitives'])


def main():
    # Optional 4th argument: triangle budget. The mesh is welded and simplified with
    # meshoptimizer down to it (silhouette error capped), the texture keeps the detail.
    raw, stem, px = sys.argv[1], sys.argv[2], int(sys.argv[3])
    budget = int(sys.argv[4]) if len(sys.argv) > 4 else 0
    with tempfile.TemporaryDirectory() as tmp:
        plain = Path(tmp) / 'plain.glb'
        decode(raw, plain)
        if budget:
            tris = triangles(plain)
            if tris > budget:
                welded = Path(tmp) / 'welded.glb'
                small = Path(tmp) / 'small.glb'
                gt(['weld', str(plain), str(welded)])
                gt(['simplify', str(welded), str(small), '--ratio', str(max(.01, budget / tris)), '--error', '0.006'])
                plain = small
        j, binary = read_glb(plain)
    assert not j.get('extensionsRequired'), j.get('extensionsRequired')
    # Base color texture.
    mat = j['materials'][0]
    tex = mat['pbrMetallicRoughness']['baseColorTexture']['index']
    view = j['bufferViews'][j['images'][j['textures'][tex]['source']]['bufferView']]
    off = view.get('byteOffset', 0)
    im = Image.open(io.BytesIO(binary[off:off + view['byteLength']])).convert('RGB')
    if im.size[0] > px:
        im = im.resize((px, px), Image.LANCZOS)
    im.save(out_dir / f'{stem}.png', optimize=True)
    (out_dir / f'{stem}.png.import').write_text(IMPORT_PNG.format(name=f'{stem}.png'))
    # Geometry only: drop images, textures and samplers. The texture bytes stay
    # in the buffer as an unused view, which costs disk space only, so remove it.
    for key in ('images', 'textures', 'samplers'):
        j.pop(key, None)
    for m in j['materials']:
        m.get('pbrMetallicRoughness', {}).pop('baseColorTexture', None)
        for k in ('normalTexture', 'occlusionTexture', 'emissiveTexture'):
            m.pop(k, None)
        m.get('pbrMetallicRoughness', {}).pop('metallicRoughnessTexture', None)
    used = set()
    for a in j['accessors']:
        if 'bufferView' in a:
            used.add(a['bufferView'])
    keep = sorted(used)
    remap = {}
    out = bytearray()
    views = []
    for old in keep:
        v = dict(j['bufferViews'][old])
        o = v.get('byteOffset', 0)
        chunk = binary[o:o + v['byteLength']]
        out += b'\0' * (-len(out) % 4)
        v['byteOffset'] = len(out)
        v['buffer'] = 0
        out += chunk
        remap[old] = len(views)
        views.append(v)
    for a in j['accessors']:
        if 'bufferView' in a:
            a['bufferView'] = remap[a['bufferView']]
    j['bufferViews'] = views
    j['buffers'] = [{'byteLength': len(out) + (-len(out) % 4)}]
    write_glb(out_dir / f'{stem}.glb', j, out)
    tris = sum(j['accessors'][p['indices']]['count'] // 3 for m in j['meshes'] for p in m['primitives'])
    print(f'installed {stem}: {tris} triangles, texture {im.size[0]}px')


if __name__ == '__main__':
    main()
