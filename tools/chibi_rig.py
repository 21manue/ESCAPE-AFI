"""Turn a Tripo-rigged chibi character into a Pufi-compatible avatar.

python tools/chibi_rig.py <decoded_rigged.glb> <Stem> [height]

The game animates every character procedurally (scripts/puppet.gd) on Pufi's toy
skeleton: Body, ArmL/HandL, ArmR/HandR, Head/Hat, LegL, LegR, Pack. This script
keeps Tripo's mesh, texture and skin weights, but folds its 78-bone humanoid rig onto
those ten bones (weights summed per group), turns the model to face +Z like Pufi,
scales it to `height` metres and puts the feet on y=0.

Each arm bone's rest points down the real arm, so puppet.gd's "aim the arm" rotation
lands the hand where it wants it. Output: assets/chibi/<Stem>.glb (texture embedded).
Input must be decoded first (gltf-transform dequantize) because Tripo uses meshopt.
"""
import json, struct, sys
from pathlib import Path
import numpy as np

root = Path(__file__).resolve().parents[1]
COMP = {5120: np.int8, 5121: np.uint8, 5122: np.int16, 5123: np.uint16, 5125: np.uint32, 5126: np.float32}
SIZE = {"SCALAR": 1, "VEC2": 2, "VEC3": 3, "VEC4": 4, "MAT4": 16}
BONES = ["Body", "ArmL", "HandL", "ArmR", "HandR", "Head", "Hat", "LegL", "LegR", "Pack"]
PARENT = {"ArmL": "Body", "HandL": "ArmL", "ArmR": "Body", "HandR": "ArmR", "Head": "Body", "Hat": "Head",
          "LegL": "Body", "LegR": "Body", "Pack": "Body"}


def read(path):
    data = Path(path).read_bytes()
    n = struct.unpack_from('<I', data, 12)[0]
    j = json.loads(data[20:20 + n])
    off = 20 + n
    bl = struct.unpack_from('<I', data, off)[0]
    return j, data[off + 8:off + 8 + bl]


def accessor(j, binary, i):
    a = j["accessors"][i]
    v = j["bufferViews"][a["bufferView"]]
    dt = np.dtype(COMP[a["componentType"]])
    k = SIZE[a["type"]]
    start = v.get("byteOffset", 0) + a.get("byteOffset", 0)
    item = k * dt.itemsize
    stride = v.get("byteStride", item)
    raw = np.frombuffer(binary[start:start + stride * (a["count"] - 1) + item], dtype=np.uint8)
    rows = np.lib.stride_tricks.as_strided(raw, (a["count"], item), (stride, 1)).copy()
    arr = rows.view(dt).reshape(-1, k)
    if a.get("normalized") and dt.kind in "iu":
        arr = arr.astype(np.float32) / np.iinfo(dt).max
    return arr if k > 1 else arr.ravel()


def group(name, x):
    """Pufi bone for a Tripo joint; x is the joint's side after turning (+x = Pufi R)."""
    side = "R" if x > 0 else "L"
    n = name.lower()
    if any(s in n for s in ["hand", "thumb", "index", "mid", "ring", "pinky"]):
        return "Hand" + side
    if any(s in n for s in ["upperarm", "forearm", "elbow"]):
        return "Arm" + side
    if any(s in n for s in ["thigh", "calf", "knee", "foot", "toe"]):
        return "Leg" + side
    if any(s in n for s in ["neck", "head", "facial", "eye", "jaw"]):
        return "Head"
    return "Body"


def quat_from_to(a, b):
    a = a / np.linalg.norm(a); b = b / np.linalg.norm(b)
    c = np.cross(a, b); d = float(np.dot(a, b))
    if d < -0.9999:
        return np.array([1.0, 0, 0, 0])
    q = np.array([c[0], c[1], c[2], 1.0 + d])
    return q / np.linalg.norm(q)


def quat_matrix(q):
    x, y, z, w = q
    return np.array([[1 - 2 * (y * y + z * z), 2 * (x * y - z * w), 2 * (x * z + y * w)],
                     [2 * (x * y + z * w), 1 - 2 * (x * x + z * z), 2 * (y * z - x * w)],
                     [2 * (x * z - y * w), 2 * (y * z + x * w), 1 - 2 * (x * x + y * y)]])


def main(src, stem, height=1.55):
    j, b = read(src)
    skin = j["skins"][0]
    ibm = accessor(j, b, skin["inverseBindMatrices"]).reshape(-1, 4, 4)
    world = [np.linalg.inv(m.T) for m in ibm]
    names = [j["nodes"][n]["name"] for n in skin["joints"]]
    prim = j["meshes"][0]["primitives"][0]
    at = prim["attributes"]
    pos = accessor(j, b, at["POSITION"]).astype(np.float64)
    nrm = accessor(j, b, at["NORMAL"]).astype(np.float64)
    uv = accessor(j, b, at["TEXCOORD_0"]).astype(np.float32)
    jo = accessor(j, b, at["JOINTS_0"]).astype(np.int64)
    we = accessor(j, b, at["WEIGHTS_0"]).astype(np.float64)
    idx = accessor(j, b, prim["indices"]).astype(np.uint32)

    joint = {nm: world[k][:3, 3] for k, nm in enumerate(names)}
    # Face +Z: the eyes tell which way the model looks.
    eyes = [p for nm, p in joint.items() if "eye" in nm.lower()]
    head = joint.get("Head", pos.mean(0))
    look = (np.mean(eyes, 0) if eyes else pos[pos[:, 1] > np.percentile(pos[:, 1], 80)].mean(0)) - head
    look[1] = 0
    ang = np.arctan2(look[0], look[2])  # rotate by -ang around Y so look -> +Z
    c, s = np.cos(-ang), np.sin(-ang)
    R = np.array([[c, 0, s], [0, 1, 0], [-s, 0, c]])
    pos = pos @ R.T; nrm = nrm @ R.T
    joint = {k: R @ v for k, v in joint.items()}
    scale = height / (pos[:, 1].max() - pos[:, 1].min())
    pelvis = joint.get("Pelvis", joint.get("Hip"))
    shift = np.array([-pelvis[0], -pos[:, 1].min(), -pelvis[2]])
    pos = (pos + shift) * scale
    joint = {k: (v + shift) * scale for k, v in joint.items()}

    # Fold weights onto the Pufi bones.
    gid = np.array([BONES.index(group(nm, joint[nm][0])) for nm in names])
    acc = np.zeros((len(pos), len(BONES)))
    for k in range(4):
        np.add.at(acc, (np.arange(len(pos)), gid[jo[:, k]]), we[:, k])

    # Rigid toy parts: every triangle follows exactly one bone, like Pufi's separate
    # pieces, so nothing smears between body, arms, legs and the two shoes.
    tris = idx.reshape(-1, 3)
    # Smooth the bone weights over the surface (welding UV seams by position) so the
    # cut between parts runs along clean lines instead of zig-zagging through the mesh.
    _, weld = np.unique(np.round(pos, 5), axis=0, return_inverse=True)
    weld = weld.ravel()
    wacc = np.zeros((weld.max() + 1, len(BONES)))
    np.add.at(wacc, weld, acc)
    e = np.concatenate([weld[tris[:, [0, 1]]], weld[tris[:, [1, 2]]], weld[tris[:, [2, 0]]]])
    e = np.concatenate([e, e[:, ::-1]])
    deg = np.bincount(e[:, 0], minlength=len(wacc)).astype(np.float64)[:, None]
    wacc /= np.maximum(wacc.sum(1, keepdims=True), 1e-9)
    for _ in range(12):
        nb = np.zeros_like(wacc)
        np.add.at(nb, e[:, 0], wacc[e[:, 1]])
        wacc = (wacc + nb) / (1 + deg)
    acc = wacc[weld]
    vbone = np.argmax(acc, axis=1)
    cen = pos[tris].mean(1)
    teximg = None
    try:
        from PIL import Image
        import io
        tx = j["materials"][prim.get("material", 0)]["pbrMetallicRoughness"]["baseColorTexture"]["index"]
        im = j["images"][j["textures"][tx]["source"]]
        v_ = j["bufferViews"][im["bufferView"]]
        teximg = np.asarray(Image.open(io.BytesIO(b[v_.get("byteOffset", 0):v_.get("byteOffset", 0) + v_["byteLength"]])).convert("RGB").resize((256, 256)), np.float32) / 255
    except Exception:
        pass
    tcol = None
    if teximg is not None:
        tuv = np.clip(uv[tris].mean(1), 0, .999)
        tcol = teximg[(tuv[:, 1] * 256).astype(int), (tuv[:, 0] * 256).astype(int)]
    tbone = np.empty(len(tris), np.int64)
    for t, tri in enumerate(tris):
        c = np.bincount(vbone[tri], minlength=len(BONES))
        tbone[t] = int(np.argmax(c)) if c.max() >= 2 else int(np.argmax(acc[tri].sum(0)))
    body_i = BONES.index("Body")
    legs = [BONES.index("LegL"), BONES.index("LegR")]
    arms = [BONES.index("ArmL"), BONES.index("ArmR"), BONES.index("HandL"), BONES.index("HandR")]
    thigh_y = np.mean([joint[nm][1] for nm in names if nm.endswith("_Thigh")])
    hip_y = joint.get("Pelvis", pelvis)[1]
    # The hoodie's colour, from the chest: leg triangles in that colour are its hem.
    chest = (tbone == body_i) & (cen[:, 1] > hip_y) & (cen[:, 1] < (hip_y + joint["Head"][1]) * .5)
    hoodie = np.median(tcol[chest], 0) if tcol is not None and chest.any() else None
    for t in range(len(tris)):
        b_ = tbone[t]; y = cen[t, 1]
        if b_ in legs:
            hem = y > thigh_y + .01
            if hoodie is not None and y > thigh_y - (thigh_y - pos[:, 1].min()) * .35:
                hem = hem or np.abs(tcol[t] - hoodie).sum() < .16
            if hem:
                tbone[t] = body_i
            else:
                tbone[t] = BONES.index("LegL" if cen[t, 0] < 0 else "LegR")
        elif b_ in arms:
            side = "L" if cen[t, 0] < 0 else "R"
            tbone[t] = BONES.index(("Hand" if BONES[b_].startswith("Hand") else "Arm") + side)
    # One closed skin: each vertex takes its parts' bones, then the weights are blended
    # over a narrow band around every seam so joints bend instead of tearing open.
    nv = len(pos)
    _, weld = np.unique(np.round(pos, 5), axis=0, return_inverse=True)
    weld = weld.ravel()
    nw_ = weld.max() + 1
    part = np.zeros((nw_, len(BONES)))
    np.add.at(part, (weld[tris].ravel(), np.repeat(tbone, 3)), 1.0)
    part /= np.maximum(part.sum(1, keepdims=True), 1e-9)
    e = np.concatenate([weld[tris[:, [0, 1]]], weld[tris[:, [1, 2]]], weld[tris[:, [2, 0]]]])
    e = np.concatenate([e, e[:, ::-1]])
    deg = np.bincount(e[:, 0], minlength=nw_).astype(np.float64)[:, None]
    # Hands and shoes stay hard (no blending into them); the rest gets a soft band.
    hard = np.zeros(len(BONES), bool)
    # The torso (hoodie and its hem) never follows a limb: only the limb side of a seam bends.
    for nm in ("HandL", "HandR", "Head", "Hat", "Body"):
        hard[BONES.index(nm)] = True
    keep = part[:, hard].sum(1) > .999
    w_ = part.copy()
    for _ in range(6):
        nb = np.zeros_like(w_)
        np.add.at(nb, e[:, 0], w_[e[:, 1]])
        w_ = np.where(keep[:, None], part, (w_ + nb) / (1 + deg))
    acc = w_[weld]
    tri_bone = tbone
    order = np.argsort(-acc, axis=1)[:, :4]
    nw = np.take_along_axis(acc, order, 1)
    nw[nw < .02] = 0
    nw /= np.maximum(nw.sum(1, keepdims=True), 1e-9)
    idx = idx.astype(np.uint32)

    def side_joint(base, side):
        best = [v for nm, v in joint.items() if nm.endswith(base) and (v[0] > 0) == (side == "R")]
        return best[0]

    rest = {}
    rest["Body"] = np.array([0.0, joint.get("Pelvis", pelvis)[1], 0.0])
    for sd in "LR":
        rest["Arm" + sd] = side_joint("_Upperarm", sd)
        rest["Hand" + sd] = side_joint("_Hand", sd)
        rest["Leg" + sd] = side_joint("_Thigh", sd)
    rest["Head"] = joint["Head"].copy(); rest["Head"][0] = 0
    head_mask = acc[:, BONES.index("Head")] > .5
    top = pos[head_mask][:, 1].max() if head_mask.any() else pos[:, 1].max()
    rest["Hat"] = np.array([0.0, top - (top - rest["Head"][1]) * .45, rest["Head"][2]])
    torso = acc[:, 0] > .5
    back = pos[torso][:, 2].min() if torso.any() else -.2
    rest["Pack"] = np.array([0.0, (rest["Body"][1] + rest["Head"][1]) * .5, back])

    # World rest rotations: arms point their -Y down the real arm, everything else upright.
    rot = {nm: np.eye(3) for nm in BONES}
    for sd in "LR":
        q = quat_from_to(np.array([0, -1.0, 0]), rest["Hand" + sd] - rest["Arm" + sd])
        rot["Arm" + sd] = quat_matrix(q)
        rot["Hand" + sd] = rot["Arm" + sd]

    nodes = []
    for nm in BONES:
        Wp = rest[nm]; Wr = rot[nm]
        if nm in PARENT:
            P = PARENT[nm]
            lt = rot[P].T @ (Wp - rest[P]); lr = rot[P].T @ Wr
        else:
            lt, lr = Wp, Wr
        node = {"name": nm, "translation": [float(v) for v in lt]}
        if not np.allclose(lr, np.eye(3), atol=1e-6):
            # matrix -> quaternion
            m = lr; t = np.trace(m)
            if t > 0:
                S = np.sqrt(t + 1) * 2; q = [(m[2, 1] - m[1, 2]) / S, (m[0, 2] - m[2, 0]) / S, (m[1, 0] - m[0, 1]) / S, .25 * S]
            else:
                i = int(np.argmax(np.diag(m)))
                jj, kk = (i + 1) % 3, (i + 2) % 3
                S = np.sqrt(1 + m[i, i] - m[jj, jj] - m[kk, kk]) * 2
                q = [0, 0, 0, 0]; q[i] = .25 * S
                q[jj] = (m[jj, i] + m[i, jj]) / S; q[kk] = (m[kk, i] + m[i, kk]) / S; q[3] = (m[kk, jj] - m[jj, kk]) / S
            node["rotation"] = [float(v) for v in q]
        nodes.append(node)
    for nm in BONES:
        kids = [BONES.index(c) for c, p in PARENT.items() if p == nm]
        if kids: nodes[BONES.index(nm)]["children"] = kids
    inv = []
    for nm in BONES:
        M = np.eye(4); M[:3, :3] = rot[nm]; M[:3, 3] = rest[nm]
        inv.append(np.linalg.inv(M).T.astype(np.float32).ravel())

    # Texture image bytes.
    tex = j["materials"][prim.get("material", 0)]["pbrMetallicRoughness"]["baseColorTexture"]["index"]
    img = j["images"][j["textures"][tex]["source"]]
    bv = j["bufferViews"][img["bufferView"]]
    image = b[bv.get("byteOffset", 0):bv.get("byteOffset", 0) + bv["byteLength"]]

    out = bytearray(); views = []; accs = []
    def add(arr, target=None):
        while len(out) % 4: out.append(0)
        views.append({"buffer": 0, "byteOffset": len(out), "byteLength": arr.nbytes, **({"target": target} if target else {})})
        out.extend(arr.tobytes())
        return len(views) - 1
    def acc_(arr, ctype, typ, target=None, mm=False):
        v = add(arr, target)
        a = {"bufferView": v, "componentType": ctype, "count": len(arr), "type": typ}
        if mm: a["min"] = [float(x) for x in arr.min(0)]; a["max"] = [float(x) for x in arr.max(0)]
        accs.append(a); return len(accs) - 1
    A_pos = acc_(pos.astype(np.float32), 5126, "VEC3", 34962, True)
    A_nrm = acc_((nrm / np.linalg.norm(nrm, axis=1, keepdims=True)).astype(np.float32), 5126, "VEC3", 34962)
    A_uv = acc_(uv, 5126, "VEC2", 34962)
    A_j = acc_(order.astype(np.uint8), 5121, "VEC4", 34962)
    A_w = acc_(nw.astype(np.float32), 5126, "VEC4", 34962)
    A_i = acc_(idx, 5125, "SCALAR", 34963)
    A_ibm = acc_(np.array(inv, np.float32), 5126, "MAT4")
    img_view = add(np.frombuffer(image, np.uint8))
    n_mesh = len(nodes)
    nodes.append({"name": "Avatar", "mesh": 0, "skin": 0})
    nodes.append({"name": "PufiRig", "children": [n_mesh, 0]})
    g = {
        "asset": {"version": "2.0", "generator": "EscapeAFI chibi_rig"},
        "scene": 0, "scenes": [{"nodes": [n_mesh + 1]}], "nodes": nodes,
        "skins": [{"name": "PufiRig", "joints": list(range(len(BONES))), "inverseBindMatrices": A_ibm}],
        "meshes": [{"name": "Avatar", "primitives": [{"attributes": {"POSITION": A_pos, "NORMAL": A_nrm, "TEXCOORD_0": A_uv,
                    "JOINTS_0": A_j, "WEIGHTS_0": A_w}, "indices": A_i, "material": 0}]}],
        "materials": [{"name": stem, "pbrMetallicRoughness": {"baseColorTexture": {"index": 0}, "metallicFactor": 0.0, "roughnessFactor": .72}}],
        "textures": [{"source": 0, "sampler": 0}], "samplers": [{"magFilter": 9729, "minFilter": 9987}],
        "images": [{"bufferView": img_view, "mimeType": img.get("mimeType", "image/png")}],
        "accessors": accs, "bufferViews": views, "buffers": [{"byteLength": 0}],
    }
    while len(out) % 4: out.append(0)
    g["buffers"][0]["byteLength"] = len(out)
    js = json.dumps(g, separators=(',', ':')).encode(); js += b' ' * ((4 - len(js) % 4) % 4)
    dst = root / "assets" / "chibi" / f"{stem}.glb"
    dst.parent.mkdir(exist_ok=True)
    dst.write_bytes(struct.pack('<III', 0x46546C67, 2, 28 + len(js) + len(out)) + struct.pack('<II', len(js), 0x4E4F534A) + js
                    + struct.pack('<II', len(out), 0x004E4942) + bytes(out))
    wardrobe_mask(stem, pos, uv, idx.reshape(-1, 3), acc, rest["Body"][1], image, tri_bone)
    print(stem, "tris", len(idx) // 3, "height", round(float(pos[:, 1].max()), 3),
          {nm: [round(float(x), 3) for x in rest[nm]] for nm in ["Body", "ArmR", "HandR", "Head", "LegR"]})


def wardrobe_mask(stem, pos, uv, tris, acc, hip, image, tri_bone=None):
    """Paint which texels are top (R), bottom (G) and shoes (B), from the skin groups:
    the game re-tints those areas with the colour of the equipped garment."""
    from PIL import Image, ImageDraw, ImageFilter
    import io
    size = 512
    tex = np.asarray(Image.open(io.BytesIO(image)).convert("RGB").resize((size, size)), np.float32) / 255
    sat = tex.max(2) - tex.min(2)
    layers = [Image.new("L", (size, size), 0) for _ in range(3)]
    draw = [ImageDraw.Draw(m) for m in layers]
    bone = np.argmax(acc, axis=1)
    height = pos[:, 1].max()
    tb = tri_bone if tri_bone is not None else np.array([np.bincount(bone[t], minlength=len(BONES)).argmax() for t in tris])
    ty = pos[tris, 1].mean(1)
    tuv = np.clip(uv[tris].mean(1), 0, .999)
    col = tex[(tuv[:, 1] * size).astype(int), (tuv[:, 0] * size).astype(int)]
    names = np.array([BONES[b] for b in tb])
    def med(m, fallback):
        return np.median(col[m], 0) if m.sum() > 8 else np.array(fallback, np.float32)
    leg = np.char.startswith(names, "Leg")
    body = names == "Body"
    def med(m, fallback):
        return np.median(col[m], 0) if m.sum() > 8 else np.array(fallback, np.float32)
    top = med(body & (ty > hip + .1) & (ty < hip + .22), (.5, .5, .5))
    pants = med(leg & (ty > hip - .14) & (ty < hip - .05), (.2, .2, .3))
    dist = lambda c, ref: float(np.abs(c - ref).sum())
    # Waist: walking down the torso, the first band that looks like the trousers.
    waist = hip + .02
    same = dist(top, pants) < .3
    for y in ([] if same else np.arange(hip + .07, hip - .12, -.01)):
        m = (body | leg) & (ty >= y) & (ty < y + .015)
        if m.sum() < 6:continue
        c = np.median(col[m], 0)
        if dist(c, pants) < dist(c, top):
            waist = y + .015
            break
    # Shoe line: walking up the legs, the first band that looks like the trousers.
    shoe = height * .14
    for y in np.arange(height * .1, hip - .05, .01):
        m = leg & (ty >= y) & (ty < y + .015)
        if m.sum() < 6:continue
        if dist(np.median(col[m], 0), pants) < .3:
            shoe = y
            break
    waist = min(waist, hip + .045)
    shoe = min(shoe, height * .15)
    print("waist %.3f (hip %.3f) shoe %.3f" % (waist, hip, shoe))
    for t in range(len(tris)):
        name = names[t]
        if name.startswith("Leg") or name == "Body":
            k = 0 if ty[t] >= waist else (2 if ty[t] < shoe and name != "Body" else 1)
        elif name.startswith("Arm"):
            k = 0
        else:
            continue
        pts = [(float(u) * size, float(v) * size) for u, v in uv[tris[t]]]
        draw[k].polygon(pts, fill=255)
    out = np.stack([np.asarray(m.filter(ImageFilter.MaxFilter(3)), np.float32) / 255 for m in layers], 2)
    Image.fromarray((out * 255).astype(np.uint8), "RGB").save(root / "assets" / "chibi" / f"{stem}_mask.png")


if __name__ == "__main__":
    main(sys.argv[1], sys.argv[2], float(sys.argv[3]) if len(sys.argv) > 3 else 1.55)
