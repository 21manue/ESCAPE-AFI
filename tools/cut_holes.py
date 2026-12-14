"""Cut see-through openings (windows, doorways) into an installed Tripo GLB.

python tools/cut_holes.py <Stem>

Tripo often closes a window or doorway with a dark back panel. Every triangle whose
centre lies inside an opening (in the front plane: width along z, height along y,
both normalised to the model's bounds) is removed, at any depth, so the opening
really shows what is behind it. Openings per stem are in HOLES.
"""
import json, struct, sys
from pathlib import Path
import numpy as np

root = Path(__file__).resolve().parents[1]
# (z0, z1, y0, y1) as fractions of the bounds, y from the bottom.
HOLES = {
    "Shop_0_0T": [(.085, .295, .215, .515), (.705, .915, .215, .515), (.375, .625, .03, .505)],
}
DEEP = .55
DEEP_MARGIN = .07
COMP = {5120: np.int8, 5121: np.uint8, 5122: np.int16, 5123: np.uint16, 5125: np.uint32, 5126: np.float32}
SIZE = {"SCALAR": 1, "VEC2": 2, "VEC3": 3, "VEC4": 4}


def read(path):
    data = path.read_bytes()
    n = struct.unpack_from('<I', data, 12)[0]
    j = json.loads(data[20:20 + n])
    off = 20 + n
    bl = struct.unpack_from('<I', data, off)[0]
    return j, bytearray(data[off + 8:off + 8 + bl])


def accessor(j, binary, i):
    a = j["accessors"][i]
    v = j["bufferViews"][a["bufferView"]]
    dt = COMP[a["componentType"]]
    k = SIZE[a["type"]]
    start = v.get("byteOffset", 0) + a.get("byteOffset", 0)
    item = k * np.dtype(dt).itemsize
    stride = v.get("byteStride", item)
    raw = np.frombuffer(bytes(binary[start:start + stride * (a["count"] - 1) + item]), dtype=np.uint8)
    rows = np.lib.stride_tricks.as_strided(raw, (a["count"], item), (stride, 1)).copy()
    arr = rows.view(dt)
    return arr.reshape(-1, k) if k > 1 else arr.ravel()


def write(path, j, binary):
    while len(binary) % 4: binary.append(0)
    j["buffers"][0]["byteLength"] = len(binary)
    js = json.dumps(j, separators=(',', ':')).encode()
    js += b' ' * ((4 - len(js) % 4) % 4)
    out = struct.pack('<III', 0x46546C67, 2, 12 + 8 + len(js) + 8 + len(binary))
    out += struct.pack('<II', len(js), 0x4E4F534A) + js + struct.pack('<II', len(binary), 0x004E4942) + bytes(binary)
    path.write_bytes(out)


def cut(stem):
    path = root / 'assets' / 'tripo' / f'{stem}.glb'
    j, binary = read(path)
    removed = 0
    for mesh in j["meshes"]:
        for prim in mesh["primitives"]:
            pos = accessor(j, binary, prim["attributes"]["POSITION"])
            idx = accessor(j, binary, prim["indices"]).astype(np.uint32).reshape(-1, 3)
            lo, hi = pos.min(0), pos.max(0)
            c = pos[idx].mean(1)
            z = (c[:, 2] - lo[2]) / (hi[2] - lo[2])
            y = (c[:, 1] - lo[1]) / (hi[1] - lo[1])
            x = (c[:, 0] - lo[0]) / (hi[0] - lo[0])
            drop = np.zeros(len(idx), bool)
            # The front faces +x. Deeper geometry (reveals, a room behind) goes in a wider band.
            m = DEEP_MARGIN
            for z0, z1, y0, y1 in HOLES[stem]:
                drop |= (z > z0) & (z < z1) & (y > y0) & (y < y1)
                drop |= (x < DEEP) & (z > z0 - m) & (z < z1 + m) & (y > y0 - m) & (y < y1 + m * .5)
            keep = idx[~drop].astype(np.uint32).ravel()
            removed += int(drop.sum())
            # Append the new index list as its own buffer view.
            while len(binary) % 4: binary.append(0)
            view = {"buffer": 0, "byteOffset": len(binary), "byteLength": keep.nbytes, "target": 34963}
            binary += keep.tobytes()
            j["bufferViews"].append(view)
            j["accessors"].append({"bufferView": len(j["bufferViews"]) - 1, "componentType": 5125,
                                   "count": int(keep.size), "type": "SCALAR"})
            prim["indices"] = len(j["accessors"]) - 1
    write(path, j, binary)
    print(f"{stem}: removed {removed} triangles")


if __name__ == '__main__':
    for s in sys.argv[1:]: cut(s)
