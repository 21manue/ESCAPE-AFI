## Procedural mesh helpers for the toy / cartoon look: rounded boxes, swept tubes,
## lathe shapes and the glass barrel vault. All meshes get smooth normals + UVs.
extends RefCounted


static func _tri(idx: PackedInt32Array, v: PackedVector3Array, n: PackedVector3Array, a: int, b: int, c: int) -> void:
	# Godot treats clockwise triangles as front faces: orient each triangle against its normal.
	var cr := (v[b] - v[a]).cross(v[c] - v[a])
	if cr.dot(n[a] + n[b] + n[c]) > 0.0:
		idx.append_array([a, c, b])
	else:
		idx.append_array([a, b, c])


static func _build(v: PackedVector3Array, n: PackedVector3Array, uv: PackedVector2Array, idx: PackedInt32Array) -> ArrayMesh:
	var arr := []
	arr.resize(Mesh.ARRAY_MAX)
	arr[Mesh.ARRAY_VERTEX] = v
	arr[Mesh.ARRAY_NORMAL] = n
	arr[Mesh.ARRAY_TEX_UV] = uv
	arr[Mesh.ARRAY_INDEX] = idx
	var m := ArrayMesh.new()
	m.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arr)
	return m


static func _edge_coords(hh: float, r: float, seg: int) -> PackedFloat32Array:
	var out := PackedFloat32Array()
	for i in seg + 1:
		out.append(-hh + r - r * tan(deg_to_rad(45.0) * float(seg - i) / seg))
	for i in seg + 1:
		out.append(hh - r + r * tan(deg_to_rad(45.0) * float(i) / seg))
	return out


## Box with all edges/corners rounded by radius r (the "toy" look).
static func rounded_box(size: Vector3, r: float, seg: int = 3) -> ArrayMesh:
	var h := size * 0.5
	r = clampf(r, 0.001, minf(h.x, minf(h.y, h.z)))
	var v := PackedVector3Array()
	var n := PackedVector3Array()
	var uv := PackedVector2Array()
	var idx := PackedInt32Array()
	var lo := -h + Vector3.ONE * r
	var hi := h - Vector3.ONE * r
	for axis in 3:
		for s in [-1.0, 1.0]:
			var ua := (axis + 1) % 3
			var va := (axis + 2) % 3
			var ul := _edge_coords(h[ua], r, seg)
			var vl := _edge_coords(h[va], r, seg)
			var base := v.size()
			for j in vl.size():
				for i in ul.size():
					var p := Vector3()
					p[axis] = h[axis] * s
					p[ua] = ul[i]
					p[va] = vl[j]
					var inner := p.clamp(lo, hi)
					var nn := (p - inner).normalized()
					v.append(inner + nn * r)
					n.append(nn)
					uv.append(Vector2(ul[i], vl[j]))
			var nu := ul.size()
			for j in vl.size() - 1:
				for i in nu - 1:
					var a := base + j * nu + i
					_tri(idx, v, n, a, a + 1, a + nu + 1)
					_tri(idx, v, n, a, a + nu + 1, a + nu)
	return _build(v, n, uv, idx)


## Tube swept along a polyline (arches, rails, ribs). `ref` must not be parallel to the path.
static func tube(points: PackedVector3Array, radius: float, sides: int = 10, ref: Vector3 = Vector3.UP) -> ArrayMesh:
	var v := PackedVector3Array()
	var n := PackedVector3Array()
	var uv := PackedVector2Array()
	var idx := PackedInt32Array()
	var count := points.size()
	for k in count:
		var t: Vector3
		if k == 0:
			t = points[1] - points[0]
		elif k == count - 1:
			t = points[k] - points[k - 1]
		else:
			t = points[k + 1] - points[k - 1]
		t = t.normalized()
		var a := t.cross(ref).normalized()
		if a.length() < 0.5:
			a = t.cross(Vector3.RIGHT).normalized()
		var b := t.cross(a).normalized()
		for s in sides + 1:
			var ang := TAU * s / sides
			var nn := a * cos(ang) + b * sin(ang)
			v.append(points[k] + nn * radius)
			n.append(nn)
			uv.append(Vector2(float(s) / sides, float(k)))
	var row := sides + 1
	for k in count - 1:
		for s in sides:
			var p0 := k * row + s
			_tri(idx, v, n, p0, p0 + 1, p0 + row + 1)
			_tri(idx, v, n, p0, p0 + row + 1, p0 + row)
	return _build(v, n, uv, idx)


## Surface of revolution around Y. profile = (radius, height) pairs, bottom -> top.
static func lathe(profile: PackedVector2Array, segments: int = 32) -> ArrayMesh:
	var v := PackedVector3Array()
	var n := PackedVector3Array()
	var uv := PackedVector2Array()
	var idx := PackedInt32Array()
	var cnt := profile.size()
	for k in cnt:
		var t := profile[mini(k + 1, cnt - 1)] - profile[maxi(k - 1, 0)]
		var n2 := Vector2(t.y, -t.x).normalized()
		for s in segments + 1:
			var ang := TAU * s / segments
			var c := cos(ang)
			var si := sin(ang)
			v.append(Vector3(profile[k].x * c, profile[k].y, profile[k].x * si))
			n.append(Vector3(n2.x * c, n2.y, n2.x * si).normalized())
			uv.append(Vector2(float(s) / segments, float(k) / (cnt - 1)))
	var row := segments + 1
	for k in cnt - 1:
		for s in segments:
			var p0 := k * row + s
			_tri(idx, v, n, p0, p0 + 1, p0 + row + 1)
			_tri(idx, v, n, p0, p0 + row + 1, p0 + row)
	return _build(v, n, uv, idx)


## Half-cylinder shell along X (glass barrel vault). Spring line at y = 0, axis at z = 0.
static func vault(x0: float, x1: float, radius: float, seg_x: int = 8, seg_a: int = 32) -> ArrayMesh:
	var v := PackedVector3Array()
	var n := PackedVector3Array()
	var uv := PackedVector2Array()
	var idx := PackedInt32Array()
	for i in seg_x + 1:
		var x := lerpf(x0, x1, float(i) / seg_x)
		for j in seg_a + 1:
			var th := PI * j / seg_a
			var nn := Vector3(0, sin(th), cos(th))
			v.append(Vector3(x, 0, 0) + nn * radius)
			n.append(nn)
			uv.append(Vector2(float(i) / seg_x, float(j) / seg_a))
	var row := seg_a + 1
	for i in seg_x:
		for j in seg_a:
			var p0 := i * row + j
			_tri(idx, v, n, p0, p0 + 1, p0 + row + 1)
			_tri(idx, v, n, p0, p0 + row + 1, p0 + row)
	return _build(v, n, uv, idx)


## Flat half-disc in the YZ plane (closes the ends of the vault).
static func half_disc(radius: float, seg: int = 32) -> ArrayMesh:
	var v := PackedVector3Array([Vector3.ZERO])
	var n := PackedVector3Array([Vector3.RIGHT])
	var uv := PackedVector2Array([Vector2(0.5, 0)])
	var idx := PackedInt32Array()
	for j in seg + 1:
		var th := PI * j / seg
		v.append(Vector3(0, sin(th), cos(th)) * radius)
		n.append(Vector3.RIGHT)
		uv.append(Vector2(0.5 + 0.5 * cos(th), sin(th)))
	for j in seg:
		_tri(idx, v, n, 0, j + 1, j + 2)
	return _build(v, n, uv, idx)


## Arc points (semicircle in the YZ plane at a given x), for vault ribs.
static func arc_points(x: float, radius: float, y0: float, seg: int = 32) -> PackedVector3Array:
	var pts := PackedVector3Array()
	for j in seg + 1:
		var th := PI * j / seg
		pts.append(Vector3(x, y0 + sin(th) * radius, cos(th) * radius))
	return pts
