## Generates res://scenes/mall.tscn: a cartoon / toy-style mall atrium (glass barrel vault,
## two levels of shops, gallery with glass railings, central LED column, food court with a
## water feature) plus an outdoor terrace, grass, trees and mountains.
##
## Run:  godot --path <project> --script res://tools/build_mall.gd
## (NOT --headless: MultiMesh data only exists on a real rendering device.)
## Everything is plain nodes in the saved scene, so it can be edited by hand afterwards.
extends SceneTree

const MK := preload("res://tools/mesh_kit.gd")

const FL1 := 6.0          # level-1 floor height
const ROOF := 12.0        # underside of the roof
const VX0 := -20.0        # atrium void, x range
const VX1 := 32.0
const VZ := 7.0           # atrium void half-width (z)
const BX := 32.0          # building half-length (x)
const BZ := 23.0          # building half-width (z)
const SHOPZ := 18.0       # shop facade line
const SHOP_W := 9.0
const SHOP_XS := [-27.5, -18.5, -9.5, -0.5, 8.5, 17.5, 26.5]

var world: Node3D
var M := {}
var _box_cache := {}
var unit_sphere: SphereMesh
var font: SystemFont
var rng := RandomNumberGenerator.new()


func _init() -> void:
	rng.seed = 20261213
	world = Node3D.new()
	world.name = "AFIMall"
	_setup_shared()
	_environment()
	_shell()
	_vault()
	_east_facade()
	_shops()
	_center_column()
	_escalators()
	_interior_props()
	_lights()
	_outside()
	_camera()
	_batch_spheres()
	_own(world)
	var ps := PackedScene.new()
	var err := ps.pack(world)
	if err == OK:
		err = ResourceSaver.save(ps, "res://scenes/mall.tscn")
	print("build_mall: ", "OK" if err == OK else "ERROR %d" % err)
	world.free()
	quit()


# ------------------------------------------------------------------ helpers
func _own(n: Node) -> void:
	for c in n.get_children():
		c.owner = world
		_own(c)


func tex(n: String) -> Texture2D:
	return load("res://textures/%s.png" % n)


func mat(c: Color, rough := 0.6, metal := 0.0) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.albedo_color = c
	m.roughness = rough
	m.metallic = metal
	return m


func mat_tex(alb: String, nrm: String, tile_m: float, rough: float, tint := Color.WHITE, nrm_scale := 1.0) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.albedo_texture = tex(alb)
	m.albedo_color = tint
	if nrm != "":
		m.normal_enabled = true
		m.normal_texture = tex(nrm)
		m.normal_scale = nrm_scale
	m.uv1_triplanar = true
	m.uv1_world_triplanar = true
	m.uv1_triplanar_sharpness = 8.0
	m.uv1_scale = Vector3.ONE / tile_m
	m.roughness = rough
	m.texture_filter = BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS_ANISOTROPIC
	return m


func mat_emit(c: Color, energy := 2.0) -> StandardMaterial3D:
	var m := mat(c, 0.5)
	m.emission_enabled = true
	m.emission = c
	m.emission_energy_multiplier = energy
	return m


func mat_toon(c: Color, rough := 0.75) -> StandardMaterial3D:
	var m := mat(c, rough)
	m.diffuse_mode = BaseMaterial3D.DIFFUSE_TOON
	m.specular_mode = BaseMaterial3D.SPECULAR_TOON
	m.rim_enabled = true
	m.rim = 0.3
	m.rim_tint = 0.6
	return m


func mat_glass(c: Color) -> StandardMaterial3D:
	var m := mat(c, 0.03, 0.15)
	m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	m.cull_mode = BaseMaterial3D.CULL_DISABLED
	m.metallic_specular = 1.0
	return m


func group(parent: Node, nm: String, pos := Vector3.ZERO, rot_y := 0.0) -> Node3D:
	var g := Node3D.new()
	g.name = nm
	g.position = pos
	g.rotation_degrees.y = rot_y
	parent.add_child(g, true)
	return g


func add_mesh(parent: Node, nm: String, mesh: Mesh, pos: Vector3, mt: Material, rot := Vector3.ZERO, scl := Vector3.ONE, shadows := true) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	mi.name = nm
	mi.mesh = mesh
	mi.material_override = mt
	mi.position = pos
	mi.rotation_degrees = rot
	mi.scale = scl
	if not shadows:
		mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	parent.add_child(mi, true)
	return mi


func rbox(size: Vector3, r := 0.06) -> ArrayMesh:
	var key := "%.3f_%.3f_%.3f_%.3f" % [size.x, size.y, size.z, r]
	if not _box_cache.has(key):
		_box_cache[key] = MK.rounded_box(size, r, 3)
	return _box_cache[key]


func box(parent: Node, nm: String, size: Vector3, center: Vector3, mt: Material, r := 0.06, rot := Vector3.ZERO, shadows := true) -> MeshInstance3D:
	return add_mesh(parent, nm, rbox(size, r), center, mt, rot, Vector3.ONE, shadows)


func cyl(top_r: float, bot_r: float, h: float, segs := 32) -> CylinderMesh:
	var c := CylinderMesh.new()
	c.top_radius = top_r
	c.bottom_radius = bot_r
	c.height = h
	c.radial_segments = segs
	c.rings = 1
	return c


func sphere(parent: Node, nm: String, pos: Vector3, r: float, mt: Material, squash := 1.0) -> MeshInstance3D:
	return add_mesh(parent, nm, unit_sphere, pos, mt, Vector3.ZERO, Vector3(r, r * squash, r))


func label(parent: Node, text: String, pos: Vector3, px: int, color: Color, rot_y := 0.0, outline := 0, outline_color := Color.BLACK) -> Label3D:
	var l := Label3D.new()
	l.text = text
	l.font = font
	l.font_size = px
	l.pixel_size = 0.005
	l.modulate = color
	l.outline_size = outline
	l.outline_modulate = outline_color
	l.double_sided = false
	l.position = pos
	l.rotation_degrees.y = rot_y
	parent.add_child(l, true)
	return l


func omni(parent: Node, pos: Vector3, c: Color, energy: float, rng_m: float) -> OmniLight3D:
	var o := OmniLight3D.new()
	o.position = pos
	o.light_color = c
	o.light_energy = energy
	o.omni_range = rng_m
	o.omni_attenuation = 1.2
	o.shadow_enabled = false
	parent.add_child(o, true)
	return o


# ------------------------------------------------------------------ materials
func _setup_shared() -> void:
	unit_sphere = SphereMesh.new()
	unit_sphere.radius = 1.0
	unit_sphere.height = 2.0
	unit_sphere.radial_segments = 24
	unit_sphere.rings = 12

	font = SystemFont.new()
	font.font_names = PackedStringArray(["Arial Rounded MT Bold", "Segoe UI Black", "Segoe UI", "Arial"])
	font.font_weight = 800

	M.tile = mat_tex("mall_floor_albedo", "mall_floor_normal", 2.4, 0.12, Color(0.97, 0.94, 0.9), 0.6)
	M.tile.metallic_specular = 0.7
	M.wood = mat_tex("floor_wood_albedo", "floor_wood_normal", 1.8, 0.4)
	M.stone = mat_tex("floor_stone_albedo", "floor_stone_normal", 3.0, 0.35)
	M.white = mat_tex("column_white_albedo", "column_white_normal", 3.0, 0.32)
	M.panel = mat_tex("wall_panels_albedo", "wall_panels_normal", 3.0, 0.45)
	M.ceiling = mat_tex("ceiling_slats_albedo", "ceiling_slats_normal", 2.4, 0.5)
	M.slats = mat_tex("wall_wood_slats_albedo", "wall_wood_slats_normal", 1.6, 0.55)
	M.grass = mat_tex("grass_albedo", "grass_normal", 4.0, 0.95, Color(1, 1, 1), 0.5)
	M.dirt = mat_tex("dirt_albedo", "dirt_normal", 3.0, 0.95)
	M.steps = mat_tex("ceiling_slats_albedo", "ceiling_slats_normal", 0.8, 0.4, Color(0.32, 0.33, 0.36))

	M.glass = mat_glass(Color(0.78, 0.92, 1.0, 0.16))
	M.glass_rail = mat_glass(Color(0.80, 0.95, 0.95, 0.22))
	M.shop_glass = mat_glass(Color(0.85, 0.93, 1.0, 0.10))
	M.metal = mat(Color(0.78, 0.80, 0.83), 0.28, 0.7)
	M.dark_metal = mat(Color(0.12, 0.13, 0.15), 0.35, 0.5)
	M.facade = mat(Color(0.17, 0.18, 0.22), 0.45)
	M.led_strip = mat_emit(Color(0.85, 0.93, 1.0), 3.0)
	M.downlight = mat_emit(Color(1.0, 0.95, 0.85), 4.0)
	M.shop_ceiling_light = mat_emit(Color(1.0, 0.97, 0.9), 1.6)
	M.water = mat(Color(0.18, 0.62, 0.72), 0.02, 0.25)
	M.water.metallic_specular = 1.0
	M.pot_white = mat(Color(0.95, 0.95, 0.93), 0.25)
	M.pot_dark = mat(Color(0.22, 0.23, 0.26), 0.5)
	M.soil = mat(Color(0.30, 0.20, 0.13), 0.95)
	M.trunk = mat_toon(Color(0.48, 0.31, 0.2), 0.8)
	M.leaf = [mat_toon(Color("4fae45")), mat_toon(Color("62c24f")), mat_toon(Color("3d9a3f")), mat_toon(Color("7bcf55"))]
	M.leaf_flower = mat_toon(Color("ff8fb8"))
	M.fabric = {
		"yellow": mat(Color("f6b92b"), 0.85),
		"pink": mat(Color("f06fae"), 0.85),
		"teal": mat(Color("2fb5a8"), 0.85),
		"purple": mat(Color("8c6ff0"), 0.85),
		"red": mat(Color("e5484d"), 0.7),
		"cream": mat(Color("fff3dc"), 0.85),
	}
	M.hill = [mat_toon(Color("4c8f45"), 0.9), mat_toon(Color("5fa451"), 0.9), mat_toon(Color("3f7a44"), 0.9)]
	M.hill_far = [mat_toon(Color("6f9e8f"), 0.9), mat_toon(Color("7fae9c"), 0.9), mat_toon(Color("628f86"), 0.9)]
	M.cloud = mat_toon(Color(1, 1, 1), 0.9)
	M.cloud.emission_enabled = true
	M.cloud.emission = Color(0.85, 0.9, 1.0)
	M.cloud.emission_energy_multiplier = 0.25
	var led := mat(Color.WHITE, 0.25)
	led.albedo_texture = tex("led_screen")
	led.emission_enabled = true
	led.emission_texture = tex("led_screen")
	led.emission_energy_multiplier = 1.6
	led.uv1_scale = Vector3(-1, -1, 1)
	M.led_screen = led


# ------------------------------------------------------------------ environment
func _environment() -> void:
	var we := WorldEnvironment.new()
	we.name = "WorldEnvironment"
	var env := Environment.new()
	var sky := Sky.new()
	var sm := ProceduralSkyMaterial.new()
	sm.sky_top_color = Color("2e7fd9")
	sm.sky_horizon_color = Color("a9d6f5")
	sm.ground_horizon_color = Color("a9d6f5")
	sm.ground_bottom_color = Color("5d8a54")
	sm.sky_curve = 0.12
	sm.sun_angle_max = 25.0
	sky.sky_material = sm
	env.background_mode = Environment.BG_SKY
	env.sky = sky
	env.ambient_light_source = Environment.AMBIENT_SOURCE_SKY
	env.ambient_light_energy = 1.0
	env.reflected_light_source = Environment.REFLECTION_SOURCE_SKY
	env.tonemap_mode = Environment.TONE_MAPPER_ACES
	env.tonemap_exposure = 1.05
	env.tonemap_white = 6.0
	env.ssr_enabled = true
	env.ssr_max_steps = 40
	env.ssr_fade_in = 0.15
	env.ssr_fade_out = 2.0
	env.ssr_depth_tolerance = 0.2
	env.ssao_enabled = true
	env.ssao_radius = 1.2
	env.ssao_intensity = 1.6
	env.ssil_enabled = false
	env.glow_enabled = true
	env.glow_intensity = 0.6
	env.glow_bloom = 0.04
	env.glow_hdr_threshold = 1.1
	env.fog_enabled = true
	env.fog_light_color = Color("b9dcf5")
	env.fog_density = 0.0012
	env.fog_sky_affect = 0.0
	env.fog_aerial_perspective = 0.6
	env.adjustment_enabled = true
	env.adjustment_saturation = 1.12
	env.adjustment_contrast = 1.04
	# SDFGI: real-time GI so light bounces off floors/walls and emissive signs light the space.
	env.set("sdfgi_enabled", true)
	env.set("sdfgi_use_occlusion", true)
	env.set("sdfgi_bounce_feedback", 0.6)
	env.set("sdfgi_min_cell_size", 0.25)
	env.set("sdfgi_energy", 1.0)
	we.environment = env
	world.add_child(we, true)

	var sun := DirectionalLight3D.new()
	sun.name = "Sun"
	sun.transform = Transform3D(Basis.looking_at(Vector3(-0.45, -0.8, -0.35).normalized(), Vector3.UP), Vector3(0, 40, 0))
	sun.light_color = Color("fff0d8")
	sun.light_energy = 1.25
	sun.light_angular_distance = 0.6
	sun.shadow_enabled = true
	sun.directional_shadow_max_distance = 140.0
	sun.directional_shadow_mode = DirectionalLight3D.SHADOW_PARALLEL_4_SPLITS
	world.add_child(sun, true)


# ------------------------------------------------------------------ building shell
func _ring_strips(parent: Node, nm: String, y_top: float, thick: float, mt: Material) -> void:
	var yc := y_top - thick * 0.5
	box(parent, nm + "_N", Vector3(2 * BX, thick, BZ - VZ), Vector3(0, yc, -(BZ + VZ) * 0.5), mt, 0.08)
	box(parent, nm + "_S", Vector3(2 * BX, thick, BZ - VZ), Vector3(0, yc, (BZ + VZ) * 0.5), mt, 0.08)
	box(parent, nm + "_W", Vector3(VX0 + BX, thick, 2 * VZ + 0.2), Vector3((VX0 - BX) * 0.5, yc, 0), mt, 0.08)


func _void_edge(parent: Node, nm: String, y: float, length_extra := 0.0) -> void:
	# white fascia around the void with a glowing LED line underneath (like the mood photo)
	var lx := VX1 - VX0
	var cx := (VX0 + VX1) * 0.5
	for s in [-1.0, 1.0]:
		box(parent, nm + "_Fascia", Vector3(lx, 0.9, 0.3), Vector3(cx, y - 0.45, s * VZ), M.white, 0.12)
		box(parent, nm + "_LED", Vector3(lx, 0.05, 0.08), Vector3(cx, y - 0.93, s * (VZ - 0.12)), M.led_strip, 0.02, Vector3.ZERO, false)
	box(parent, nm + "_FasciaW", Vector3(0.3, 0.9, 2 * VZ), Vector3(VX0, y - 0.45, 0), M.white, 0.12)
	box(parent, nm + "_LEDW", Vector3(0.08, 0.05, 2 * VZ), Vector3(VX0 + 0.12, y - 0.93, 0), M.led_strip, 0.02, Vector3.ZERO, false)


func _railing(parent: Node, a: Vector3, b: Vector3) -> void:
	var mid := (a + b) * 0.5
	var along_x: bool = absf(b.x - a.x) > absf(b.z - a.z)
	var length: float = absf(b.x - a.x) if along_x else absf(b.z - a.z)
	var sz := func(l: float, h: float, t: float) -> Vector3:
		return Vector3(l, h, t) if along_x else Vector3(t, h, l)
	box(parent, "RailGlass", sz.call(length, 1.05, 0.03), mid + Vector3(0, 0.6, 0), M.glass_rail, 0.01, Vector3.ZERO, false)
	box(parent, "RailShoe", sz.call(length, 0.1, 0.1), mid + Vector3(0, 0.05, 0), M.metal, 0.03)
	box(parent, "Handrail", sz.call(length + 0.1, 0.07, 0.11), mid + Vector3(0, 1.14, 0), M.metal, 0.03)


func _shell() -> void:
	var g := group(world, "Building")
	# ground floor: glossy tile, food-court part in warm wood
	box(g, "GroundFloor", Vector3(2 * BX + 1, 0.4, 2 * BZ + 1), Vector3(0, -0.2, 0), M.tile, 0.05)
	box(g, "FoodCourtWood", Vector3(19.0, 0.04, 2 * VZ - 0.4), Vector3(22.0, 0.02, 0), M.wood, 0.02)

	# outer walls
	var wh := ROOF + 0.7
	box(g, "WallNorth", Vector3(2 * BX + 0.8, wh, 0.4), Vector3(0, wh * 0.5, -BZ - 0.2), M.panel, 0.05)
	box(g, "WallSouth", Vector3(2 * BX + 0.8, wh, 0.4), Vector3(0, wh * 0.5, BZ + 0.2), M.panel, 0.05)
	box(g, "WallWest", Vector3(0.4, wh, 2 * BZ), Vector3(-BX - 0.2, wh * 0.5, 0), M.panel, 0.05)
	for s in [-1.0, 1.0]:
		box(g, "WallEastCorner", Vector3(0.4, wh, BZ - SHOPZ), Vector3(BX + 0.2, wh * 0.5, s * (BZ + SHOPZ) * 0.5), M.panel, 0.05)

	# level-1 slab, its tiled floor and the slatted ceiling under it
	_ring_strips(g, "Level1Slab", FL1, 0.7, M.white)
	_ring_strips(g, "Level1Floor", FL1 + 0.03, 0.03, M.tile)
	_ring_strips(g, "Level0Ceiling", FL1 - 0.7, 0.03, M.ceiling)
	_void_edge(g, "Level1Edge", FL1)

	# roof ring (opaque), slatted ceiling under it
	_ring_strips(g, "RoofSlab", ROOF + 0.6, 0.6, M.white)
	_ring_strips(g, "Level1Ceiling", ROOF, 0.03, M.ceiling)
	_void_edge(g, "RoofEdge", ROOF + 0.6)

	# glass railings around the void on level 1 (gap on the west side for the escalators)
	var rails := group(g, "Railings")
	_railing(rails, Vector3(VX0, FL1, -VZ + 0.12), Vector3(BX - 0.3, FL1, -VZ + 0.12))
	_railing(rails, Vector3(VX0, FL1, VZ - 0.12), Vector3(BX - 0.3, FL1, VZ - 0.12))
	_railing(rails, Vector3(VX0 + 0.12, FL1, -VZ), Vector3(VX0 + 0.12, FL1, -5.3))
	_railing(rails, Vector3(VX0 + 0.12, FL1, -1.5), Vector3(VX0 + 0.12, FL1, VZ))

	# white columns along the void
	var cols := group(g, "Columns")
	var col_mesh := cyl(0.42, 0.42, ROOF, 28)
	var ring_mesh := cyl(0.55, 0.55, 0.18, 28)
	for x in [-20.0, -6.0, 8.0, 22.0]:
		for s in [-1.0, 1.0]:
			var p := Vector3(x, ROOF * 0.5, s * (VZ + 0.7))
			add_mesh(cols, "Column", col_mesh, p, M.white)
			add_mesh(cols, "ColumnFoot", ring_mesh, Vector3(p.x, 0.09, p.z), M.white)

	# west end: big hypermarket entrance
	var hm := group(g, "Hypermarket", Vector3(-BX + 0.05, 0, 0))
	box(hm, "Opening", Vector3(0.1, 4.2, 10.0), Vector3(0, 2.1, 0), mat_emit(Color("f3f7ff"), 0.6), 0.02)
	box(hm, "Frame", Vector3(0.4, 1.0, 11.0), Vector3(0.15, 4.7, 0), mat(Color("1f4fbf"), 0.4), 0.15)
	label(hm, "HIPERMARKET", Vector3(0.37, 4.7, 0), 120, Color(1.4, 1.4, 1.4), 90.0)
	box(hm, "SignUp", Vector3(0.3, 1.6, 9.0), Vector3(0.15, 9.2, 0), mat(Color("1f4fbf"), 0.4), 0.2)
	label(hm, "CINEMA  ·  FOOD COURT", Vector3(0.32, 9.2, 0), 100, Color(1.3, 1.3, 1.3), 90.0)


func _vault() -> void:
	var g := group(world, "GlassVault", Vector3(0, ROOF + 0.6, 0))
	add_mesh(g, "VaultGlass", MK.vault(VX0, VX1, VZ, 16, 36), Vector3.ZERO, M.glass, Vector3.ZERO, Vector3.ONE, false)
	var disc := MK.half_disc(VZ, 36)
	add_mesh(g, "EndGlassW", disc, Vector3(VX0, 0, 0), M.glass, Vector3.ZERO, Vector3.ONE, false)
	add_mesh(g, "EndGlassE", disc, Vector3(VX1, 0, 0), M.glass, Vector3.ZERO, Vector3.ONE, false)
	var x := VX0
	while x <= VX1 + 0.01:
		add_mesh(g, "Rib", MK.tube(MK.arc_points(x, VZ, 0.0, 36), 0.13, 10, Vector3.RIGHT), Vector3.ZERO, M.white)
		x += 4.0
	for j in range(1, 8):
		var th := PI * j / 8.0
		var p := Vector3(0, sin(th) * VZ, cos(th) * VZ)
		add_mesh(g, "Purlin", MK.tube(PackedVector3Array([Vector3(VX0, p.y, p.z), Vector3(VX1, p.y, p.z)]), 0.07, 8, Vector3.UP), Vector3.ZERO, M.white)


func _east_facade() -> void:
	var g := group(world, "EastFacade", Vector3(BX, 0, 0))
	var h := ROOF + 0.6
	box(g, "CurtainGlass", Vector3(0.04, h, 2 * SHOPZ), Vector3(0, h * 0.5, 0), M.glass, 0.01, Vector3.ZERO, false)
	var z := -SHOPZ
	while z <= SHOPZ + 0.01:
		box(g, "Mullion", Vector3(0.16, h, 0.16), Vector3(0, h * 0.5, z), M.white, 0.05)
		z += 3.0
	for y in [0.08, 3.0, FL1 + 0.05, 9.0, h - 0.08]:
		box(g, "Transom", Vector3(0.16, 0.14, 2 * SHOPZ), Vector3(0, y, 0), M.white, 0.05)
	# entrance doors (dark frames) in the middle
	for s in [-1.0, 1.0]:
		box(g, "DoorFrame", Vector3(0.2, 2.9, 0.14), Vector3(0, 1.45, s * 1.5), M.dark_metal, 0.04)
	box(g, "DoorHeader", Vector3(0.22, 0.16, 3.1), Vector3(0, 2.9, 0), M.dark_metal, 0.04)


# ------------------------------------------------------------------ shops
const SHOP_ROWS := [
	# ground floor, north
	[["TECH STORE", "1d1f26", "ffffff", "eef3f8", "tables"], ["MODA", "f4f1ea", "222222", "fbe9e0", "racks"],
	 ["BURGER", "e63946", "ffd23f", "ffe9c7", "counter"], ["PIZZA", "2a9d8f", "ffffff", "fff1d6", "counter"],
	 ["SPORT", "264653", "e9c46a", "e8f1f2", "shelves"], ["KIDS", "ffb703", "1d3557", "fff3c4", "shelves"],
	 ["BEAUTY", "f4a7c3", "ffffff", "ffeaf2", "tables"]],
	# ground floor, south
	[["CAFE", "6f4e37", "ffffff", "f3e3cf", "counter"], ["SHOES", "3a86ff", "ffffff", "e8f0ff", "shelves"],
	 ["HOME", "e9e3d5", "5a4632", "f6efe4", "tables"], ["BOOKS", "7b2cbf", "ffffff", "f0e6fa", "shelves"],
	 ["GADGET", "15161a", "4cc9f0", "e9f6fb", "tables"], ["FARMACIE", "2bb673", "ffffff", "eafaf1", "shelves"],
	 ["TOYS", "ff5d8f", "ffffff", "ffe5ee", "shelves"]],
	# level 1, north
	[["ARCADE", "3c096c", "ff4fd8", "2a1446", "arcade"], ["CINEMA", "9d0208", "ffd60a", "3a1010", "counter"],
	 ["SUSHI", "d62828", "ffffff", "fdf0d5", "counter"], ["DENIM", "1d3557", "ffffff", "e6eef7", "racks"],
	 ["MUSIC", "f77f00", "ffffff", "fff2e0", "shelves"], ["OPTIC", "00b4d8", "ffffff", "e9fbff", "tables"],
	 ["SALAD", "80b918", "ffffff", "f1fadf", "counter"]],
	# level 1, south
	[["GAMES", "5a189a", "9bf6ff", "efe6fb", "shelves"], ["JEWELS", "d4af37", "1b1b1b", "fffaf0", "tables"],
	 ["BAGS", "bc6c25", "ffffff", "fbefe3", "racks"], ["TEA", "588157", "ffffff", "eef5ea", "counter"],
	 ["STYLE", "111111", "ffffff", "f5f5f5", "racks"], ["PHONE", "ef476f", "ffffff", "ffeef3", "tables"],
	 ["SWEETS", "ff8fab", "ffffff", "fff0f4", "counter"]],
]

const PRODUCT_COLORS := ["ef476f", "ffd166", "06d6a0", "118ab2", "8338ec", "ff8fab", "f78c6b", "3a86ff"]


func _shops() -> void:
	var g := group(world, "Shops")
	var rows := [[0.0, -1.0], [0.0, 1.0], [FL1, -1.0], [FL1, 1.0]]
	for r in rows.size():
		var y0: float = rows[r][0]
		var s: float = rows[r][1]
		for i in SHOP_XS.size():
			var d: Array = SHOP_ROWS[r][i]
			var rot := 0.0 if s < 0.0 else 180.0
			var shop := group(g, "Shop_" + String(d[0]).replace(" ", "_"), Vector3(SHOP_XS[i], y0, s * SHOPZ), rot)
			_shop(shop, d, i == SHOP_XS.size() - 1)
	_no_shadows(g)   # shops sit under the slabs: the sun never reaches them


func _shop(g: Node3D, d: Array, last: bool) -> void:
	var w := SHOP_W
	var brand := Color(d[1])
	var text_c := Color(d[2])
	var interior := Color(d[3])
	var kind: String = d[4]
	var brand_m := mat(brand, 0.35)
	# pilasters
	box(g, "Pilaster", Vector3(0.5, 5.3, 0.6), Vector3(-w * 0.5, 2.65, 0.05), M.white, 0.1)
	if last:
		box(g, "PilasterEnd", Vector3(0.5, 5.3, 0.6), Vector3(w * 0.5, 2.65, 0.05), M.white, 0.1)
	box(g, "Bulkhead", Vector3(w, 0.7, 0.6), Vector3(0, 5.65, 0.0), M.white, 0.08)
	# storefront
	box(g, "Glass", Vector3(w - 0.6, 3.9, 0.04), Vector3(0, 1.98, 0), M.shop_glass, 0.01, Vector3.ZERO, false)
	box(g, "FrameTop", Vector3(w - 0.5, 0.22, 0.22), Vector3(0, 4.0, 0), M.facade, 0.05)
	for x in [-(w * 0.5 - 0.35), -1.3, 1.3, w * 0.5 - 0.35]:
		box(g, "Mullion", Vector3(0.12, 4.0, 0.16), Vector3(x, 2.0, 0), M.facade, 0.04)
	box(g, "Threshold", Vector3(2.5, 0.03, 0.6), Vector3(0, 0.015, 0.1), M.dark_metal, 0.01)
	# sign band
	box(g, "SignBand", Vector3(w - 0.6, 1.1, 0.35), Vector3(0, 4.72, 0.12), brand_m, 0.14)
	var hdr := Color(text_c.r * 1.6, text_c.g * 1.6, text_c.b * 1.6)
	label(g, String(d[0]), Vector3(0, 4.72, 0.305), 120, hdr)
	# interior box
	var int_floor: Material = M.wood if kind in ["counter", "racks"] else M.stone
	box(g, "InteriorFloor", Vector3(w - 0.5, 0.04, 5.0), Vector3(0, 0.02, -2.5), int_floor, 0.01)
	var back := mat(interior, 0.7)
	back.emission_enabled = true
	back.emission = interior
	back.emission_energy_multiplier = 0.35
	box(g, "BackWall", Vector3(w - 0.5, 5.3, 0.12), Vector3(0, 2.65, -4.95), back, 0.02)
	box(g, "SideWallL", Vector3(0.12, 5.3, 5.0), Vector3(-w * 0.5 + 0.3, 2.65, -2.5), M.panel, 0.02)
	box(g, "SideWallR", Vector3(0.12, 5.3, 5.0), Vector3(w * 0.5 - 0.3, 2.65, -2.5), M.panel, 0.02)
	box(g, "InteriorCeiling", Vector3(w - 0.5, 0.05, 5.0), Vector3(0, 5.28, -2.5), M.white, 0.01)
	box(g, "CeilingLight", Vector3(w - 2.2, 0.04, 2.6), Vector3(0, 5.24, -2.5), M.shop_ceiling_light, 0.02, Vector3.ZERO, false)
	omni(g, Vector3(0, 4.3, -2.2), Color("fff1e0"), 1.0, 7.0)
	match kind:
		"shelves": _p_shelves(g)
		"tables": _p_tables(g)
		"counter": _p_counter(g, brand_m)
		"racks": _p_racks(g)
		"arcade": _p_arcade(g)


var _prod_cache := {}


func _prod_mat() -> StandardMaterial3D:
	var c: String = PRODUCT_COLORS[rng.randi() % PRODUCT_COLORS.size()]
	if not _prod_cache.has(c):
		_prod_cache[c] = mat(Color(c), 0.5)
	return _prod_cache[c]


func _p_shelves(g: Node3D) -> void:
	for x in [-2.6, 0.0, 2.6]:
		box(g, "Shelf", Vector3(2.2, 2.4, 0.5), Vector3(x, 1.2, -4.55), M.pot_white, 0.06)
		for lvl in 3:
			for k in 4:
				box(g, "Product", Vector3(0.36, 0.42, 0.32), Vector3(x - 0.75 + k * 0.5, 0.55 + lvl * 0.75, -4.3), _prod_mat(), 0.08)
	box(g, "Gondola", Vector3(3.0, 1.2, 0.9), Vector3(0, 0.6, -1.9), M.pot_white, 0.1)
	for k in 5:
		box(g, "Product", Vector3(0.4, 0.35, 0.35), Vector3(-1.2 + k * 0.6, 1.38, -1.9), _prod_mat(), 0.08)


func _p_tables(g: Node3D) -> void:
	for x in [-2.0, 2.0]:
		box(g, "DisplayTable", Vector3(2.4, 0.9, 1.2), Vector3(x, 0.45, -2.2), mat(Color("d9b38c"), 0.45), 0.1)
		for k in 3:
			var dev := box(g, "Device", Vector3(0.5, 0.05, 0.35), Vector3(x - 0.7 + k * 0.7, 0.93, -2.2), M.dark_metal, 0.03)
			dev.rotation_degrees.x = -12.0
	box(g, "WallScreen", Vector3(3.5, 1.9, 0.06), Vector3(0, 2.8, -4.85), mat_emit(Color("7cc6ff"), 1.4), 0.04, Vector3.ZERO, false)


func _p_counter(g: Node3D, brand_m: Material) -> void:
	box(g, "Counter", Vector3(6.0, 1.1, 0.9), Vector3(0, 0.55, -3.2), brand_m, 0.12)
	box(g, "CounterTop", Vector3(6.2, 0.08, 1.0), Vector3(0, 1.14, -3.2), M.pot_white, 0.03)
	for x in [-2.2, 0.0, 2.2]:
		box(g, "MenuBoard", Vector3(1.9, 1.1, 0.06), Vector3(x, 3.4, -4.85), mat_emit(Color("fff2c9"), 1.2), 0.04, Vector3.ZERO, false)
	for x in [-1.8, 1.8]:
		box(g, "StoolSeat", Vector3(0.5, 0.1, 0.5), Vector3(x, 0.75, -1.6), M.fabric.yellow, 0.05)
		add_mesh(g, "StoolLeg", cyl(0.05, 0.05, 0.7, 10), Vector3(x, 0.35, -1.6), M.dark_metal)


func _p_racks(g: Node3D) -> void:
	for x in [-2.3, 2.3]:
		add_mesh(g, "RackBar", MK.tube(PackedVector3Array([Vector3(x - 1.0, 1.7, -2.4), Vector3(x + 1.0, 1.7, -2.4)]), 0.035, 8), Vector3.ZERO, M.metal)
		for px in [x - 1.0, x + 1.0]:
			add_mesh(g, "RackLeg", cyl(0.03, 0.03, 1.7, 8), Vector3(px, 0.85, -2.4), M.metal)
		for k in 6:
			box(g, "Cloth", Vector3(0.28, 0.9, 0.5), Vector3(x - 0.8 + k * 0.32, 1.18, -2.4), _prod_mat(), 0.1)
	box(g, "Mannequin", Vector3(0.5, 1.6, 0.35), Vector3(0, 0.8, -0.7), M.pot_white, 0.22)


func _p_arcade(g: Node3D) -> void:
	for x in [-3.0, -1.5, 0.0, 1.5, 3.0]:
		var c := Color(PRODUCT_COLORS[rng.randi() % PRODUCT_COLORS.size()])
		box(g, "Cabinet", Vector3(1.1, 2.1, 0.9), Vector3(x, 1.05, -3.9), mat(c, 0.4), 0.12)
		box(g, "Screen", Vector3(0.8, 0.6, 0.05), Vector3(x, 1.55, -3.43), mat_emit(Color("5ef2ff"), 2.5), 0.03, Vector3.ZERO, false)
		box(g, "Marquee", Vector3(1.0, 0.3, 0.05), Vector3(x, 2.0, -3.43), mat_emit(c.lightened(0.3), 2.5), 0.03, Vector3.ZERO, false)
	omni(g, Vector3(0, 2.5, -2.0), Color("ff5ee6"), 1.2, 6.0)


# ------------------------------------------------------------------ central column with LED screen
func _center_column() -> void:
	var g := group(world, "CenterColumn", Vector3(4.0, 0, 0))
	add_mesh(g, "Column", cyl(1.25, 1.25, 8.6, 48), Vector3(0, 4.3, 0), M.white)
	add_mesh(g, "LEDScreen", MK.lathe(PackedVector2Array([Vector2(1.33, 1.4), Vector2(1.33, 6.0)]), 64), Vector3.ZERO, M.led_screen, Vector3(0, 90, 0))
	add_mesh(g, "LEDRingTop", cyl(1.38, 1.38, 0.12, 64), Vector3(0, 6.06, 0), mat_emit(Color("b98cff"), 3.0))
	add_mesh(g, "LEDRingBottom", cyl(1.38, 1.38, 0.12, 64), Vector3(0, 1.34, 0), mat_emit(Color("b98cff"), 3.0))
	# round wooden bench around the base
	add_mesh(g, "Bench", cyl(2.3, 2.3, 0.46, 48), Vector3(0, 0.23, 0), M.wood)
	add_mesh(g, "BenchBase", cyl(2.15, 2.15, 0.1, 48), Vector3(0, 0.05, 0), M.dark_metal)
	# planter crown with greenery and hanging vines
	add_mesh(g, "Planter", cyl(2.5, 1.5, 1.1, 48), Vector3(0, 9.1, 0), M.white)
	add_mesh(g, "PlanterSoil", cyl(2.35, 2.35, 0.05, 48), Vector3(0, 9.62, 0), M.soil)
	for k in 16:
		var a := TAU * k / 16.0
		var rr := 1.9 + rng.randf_range(-0.2, 0.25)
		sphere(g, "Leaf", Vector3(cos(a) * rr, 9.9 + rng.randf_range(0.0, 0.35), sin(a) * rr), rng.randf_range(0.5, 0.75), M.leaf[k % 4])
	for k in 6:
		var a := TAU * (k + 0.5) / 6.0
		sphere(g, "LeafTop", Vector3(cos(a) * 0.9, 10.5, sin(a) * 0.9), 0.75, M.leaf[(k + 1) % 4])
	for k in 22:
		var a := TAU * k / 22.0 + 0.1
		var beads := rng.randi_range(4, 9)
		for b in beads:
			var r := lerpf(0.22, 0.12, float(b) / beads)
			var sway := sin(b * 0.9 + k) * 0.06
			sphere(g, "Vine", Vector3(cos(a) * (2.45 + sway), 9.35 - b * 0.24, sin(a) * (2.45 + sway)), r, M.leaf[(k + b) % 4])


# ------------------------------------------------------------------ escalators
func _escalators() -> void:
	var g := group(world, "Escalators")
	var bottom := Vector2(-9.6, 0.0)
	var top := Vector2(VX0, FL1)
	var length := bottom.distance_to(top)
	var ang := rad_to_deg(atan2(top.y - bottom.y, bottom.x - top.x))   # 30 degrees
	var mid := (bottom + top) * 0.5
	var nrm := Vector2(sin(deg_to_rad(ang)), cos(deg_to_rad(ang)))      # up-normal of the slope
	for z in [-4.4, -2.4]:
		var e := group(g, "Escalator", Vector3(0, 0, z))
		var rot := Vector3(0, 0, -ang)
		var c := mid - nrm * 0.45
		box(e, "Truss", Vector3(length + 1.2, 0.9, 1.4), Vector3(c.x, c.y, 0), M.metal, 0.2, rot)
		var st := mid + nrm * 0.02
		box(e, "Steps", Vector3(length, 0.05, 1.0), Vector3(st.x, st.y, 0), M.steps, 0.02, rot)
		for s in [-1.0, 1.0]:
			var gp := mid + nrm * 0.55
			box(e, "Balustrade", Vector3(length + 0.6, 0.95, 0.03), Vector3(gp.x, gp.y, s * 0.62), M.glass_rail, 0.01, rot, false)
			var hp := mid + nrm * 1.05
			box(e, "Handrail", Vector3(length + 0.9, 0.08, 0.12), Vector3(hp.x, hp.y, s * 0.62), M.dark_metal, 0.04, rot)
		box(e, "LandingBottom", Vector3(1.8, 0.05, 1.3), Vector3(bottom.x + 0.9, 0.025, 0), M.metal, 0.02)


# ------------------------------------------------------------------ plants & furniture
func tree(parent: Node, pos: Vector3, s := 1.0, nm := "Tree") -> Node3D:
	var t := group(parent, nm, pos)
	add_mesh(t, "Trunk", cyl(0.16 * s, 0.26 * s, 2.3 * s, 12), Vector3(0, 1.15 * s, 0), M.trunk)
	sphere(t, "RootFlare", Vector3(0, 0.05 * s, 0), 0.34 * s, M.trunk, 0.35)
	var cy := 3.0 * s
	sphere(t, "Crown", Vector3(0, cy, 0), 1.3 * s, M.leaf[rng.randi() % 4])
	for k in 7:
		var a := TAU * k / 7.0 + rng.randf() * 0.5
		var up := rng.randf_range(-0.35, 0.7)
		var dir := Vector3(cos(a), up, sin(a)).normalized()
		sphere(t, "Crown", Vector3(0, cy, 0) + dir * 1.05 * s, rng.randf_range(0.62, 0.85) * s, M.leaf[rng.randi() % 4])
	sphere(t, "CrownTop", Vector3(0, cy + 1.05 * s, 0), 0.8 * s, M.leaf[rng.randi() % 4])
	for k in 8:
		var dir := Vector3(rng.randf_range(-1, 1), rng.randf_range(-0.2, 1), rng.randf_range(-1, 1)).normalized()
		sphere(t, "Bump", Vector3(0, cy, 0) + dir * 1.45 * s, rng.randf_range(0.38, 0.5) * s, M.leaf[rng.randi() % 4])
	return t


func bush(parent: Node, pos: Vector3, s := 1.0, flowers := false) -> Node3D:
	var b := group(parent, "Bush", pos)
	var n := rng.randi_range(3, 5)
	for k in n:
		var a := TAU * k / n + rng.randf()
		sphere(b, "Leaf", Vector3(cos(a) * 0.35 * s, 0.35 * s + rng.randf() * 0.15 * s, sin(a) * 0.35 * s), rng.randf_range(0.38, 0.52) * s, M.leaf[rng.randi() % 4])
	if flowers:
		for k in 5:
			var a := rng.randf() * TAU
			sphere(b, "Flower", Vector3(cos(a) * 0.45 * s, 0.75 * s, sin(a) * 0.45 * s), 0.09 * s, M.leaf_flower)
	return b


func potted_tree(parent: Node, pos: Vector3, s := 1.0) -> void:
	var p := group(parent, "PottedTree", pos)
	add_mesh(p, "Pot", cyl(0.85 * s, 0.65 * s, 0.9 * s, 32), Vector3(0, 0.45 * s, 0), M.pot_white)
	add_mesh(p, "Soil", cyl(0.8 * s, 0.8 * s, 0.04, 32), Vector3(0, 0.9 * s, 0), M.soil)
	tree(p, Vector3(0, 0.88 * s, 0), 0.85 * s)


func planter_box(parent: Node, pos: Vector3, length: float, rot_y := 0.0, mt: Material = null) -> void:
	var p := group(parent, "PlanterBox", pos, rot_y)
	box(p, "Box", Vector3(length, 0.7, 0.8), Vector3(0, 0.35, 0), mt if mt else M.pot_dark, 0.12)
	var n := int(length / 0.8)
	for k in n:
		bush(p, Vector3(-length * 0.5 + 0.4 + k * (length - 0.8) / maxf(n - 1, 1), 0.5, 0), 0.68, k % 3 == 1)


func couch(parent: Node, pos: Vector3, rot_y: float, fabric: Material, width := 2.2) -> void:
	var c := group(parent, "Couch", pos, rot_y)
	box(c, "Base", Vector3(width, 0.35, 0.95), Vector3(0, 0.22, 0), fabric, 0.12)
	box(c, "Seat", Vector3(width - 0.5, 0.2, 0.8), Vector3(0, 0.48, 0.05), fabric, 0.1)
	box(c, "Back", Vector3(width, 0.65, 0.28), Vector3(0, 0.7, -0.36), fabric, 0.13)
	for s in [-1.0, 1.0]:
		box(c, "Arm", Vector3(0.28, 0.55, 0.95), Vector3(s * (width * 0.5 - 0.14), 0.5, 0), fabric, 0.13)
	for s in [-1.0, 1.0]:
		for t in [-1.0, 1.0]:
			add_mesh(c, "Foot", cyl(0.04, 0.03, 0.1, 8), Vector3(s * (width * 0.5 - 0.15), 0.03, t * 0.38), M.dark_metal)


func table_set(parent: Node, pos: Vector3, chair_m: Material, chairs := 4) -> void:
	var t := group(parent, "TableSet", pos, rng.randf_range(0, 90))
	add_mesh(t, "Top", cyl(0.55, 0.55, 0.06, 32), Vector3(0, 0.75, 0), M.pot_white)
	add_mesh(t, "Leg", cyl(0.05, 0.05, 0.72, 10), Vector3(0, 0.37, 0), M.dark_metal)
	add_mesh(t, "Foot", cyl(0.3, 0.32, 0.04, 24), Vector3(0, 0.02, 0), M.dark_metal)
	for k in chairs:
		var a := TAU * k / chairs
		var cp := Vector3(cos(a) * 0.85, 0, sin(a) * 0.85)
		var ch := group(t, "Chair", cp, -rad_to_deg(a) - 90.0)
		box(ch, "Seat", Vector3(0.45, 0.08, 0.45), Vector3(0, 0.46, 0), chair_m, 0.04)
		box(ch, "Back", Vector3(0.45, 0.45, 0.07), Vector3(0, 0.72, 0.2), chair_m, 0.04)
		for sx in [-1.0, 1.0]:
			for sz in [-1.0, 1.0]:
				add_mesh(ch, "Leg", cyl(0.02, 0.02, 0.44, 6), Vector3(sx * 0.18, 0.22, sz * 0.18), M.dark_metal)


func _interior_props() -> void:
	var g := group(world, "Props")
	# lounge in the foreground (yellow & pink sofas, like the mood photo)
	couch(g, Vector3(-11.0, 0, 5.4), 180.0, M.fabric.yellow, 2.6)
	couch(g, Vector3(-7.0, 0, 5.6), 200.0, M.fabric.pink)
	couch(g, Vector3(-9.2, 0, 2.6), 0.0, M.fabric.teal)
	add_mesh(g, "CoffeeTable", cyl(0.55, 0.55, 0.38, 32), Vector3(-9.2, 0.19, 4.1), M.pot_white)
	potted_tree(g, Vector3(-1.5, 0, 6.0), 1.0)
	potted_tree(g, Vector3(-4.6, 0, 5.6), 0.9)
	planter_box(g, Vector3(-9.0, 0, -5.9), 4.0)
	potted_tree(g, Vector3(-2.0, 0, -5.4), 1.1)
	potted_tree(g, Vector3(12.0, 0, 5.4), 1.1)
	couch(g, Vector3(9.5, 0, -5.4), 0.0, M.fabric.purple)

	# wayfinding totem
	var w := group(g, "Wayfinding", Vector3(-3.2, 0, -3.2), -60.0)
	box(w, "Base", Vector3(2.2, 0.15, 0.5), Vector3(0, 0.075, 0), M.dark_metal, 0.05)
	box(w, "Panel", Vector3(2.0, 3.4, 0.2), Vector3(0, 1.85, 0), mat(Color("1d2742"), 0.4), 0.12)
	var lines := [["Etaj 1   ↑", 3.25, 64], ["Food Court", 2.85, 50], ["Terasă", 2.55, 50], ["Cinema", 2.25, 62],
		["Parter   ↓", 1.75, 64], ["Hipermarket", 1.35, 50], ["Electro IT", 1.05, 50], ["Fashion", 0.75, 50]]
	for ln in lines:
		label(w, ln[0], Vector3(0, ln[1], 0.105), ln[2], Color(1.5, 1.5, 1.5))
	box(w, "Divider", Vector3(1.4, 0.02, 0.01), Vector3(0, 2.0, 0.105), M.led_strip, 0.005)

	# food court: reflecting pool with planters, tables on the wood floor
	var fc := group(g, "FoodCourt")
	box(fc, "PoolRim", Vector3(12.6, 0.42, 2.8), Vector3(21.5, 0.21, 0), M.stone, 0.12)
	box(fc, "Water", Vector3(12.0, 0.04, 2.2), Vector3(21.5, 0.41, 0), M.water, 0.02)
	for x in [16.5, 21.5, 26.5]:
		planter_box(fc, Vector3(x, 0, 1.9), 2.6, 0.0, M.pot_dark)
		planter_box(fc, Vector3(x, 0, -1.9), 2.6, 0.0, M.pot_dark)
	var chair_cols := [M.fabric.red, M.fabric.yellow, M.fabric.teal]
	for x in [14.5, 18.5, 22.5, 26.5, 30.0]:
		for z in [-4.6, 4.6]:
			table_set(fc, Vector3(x + rng.randf_range(-0.4, 0.4), 0.04, z), chair_cols[rng.randi() % 3])

	# level-1 gallery decoration
	var up := group(g, "Level1Props")
	for x in [-14.0, 0.0, 14.0, 26.0]:
		for s in [-1.0, 1.0]:
			planter_box(up, Vector3(x, FL1 + 0.04, s * 8.2), 3.2)
	couch(up, Vector3(-6.0, FL1 + 0.04, 10.5), 180.0, M.fabric.yellow)
	couch(up, Vector3(6.0, FL1 + 0.04, -10.5), 0.0, M.fabric.pink)


# ------------------------------------------------------------------ interior lighting
func _lights() -> void:
	var g := group(world, "InteriorLights")
	var warm := Color("fff2df")
	# downlights (emissive discs) under both ceilings, rendered as one MultiMesh
	var mm := MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	var xforms: Array[Transform3D] = []
	for y in [FL1 - 0.73, ROOF - 0.03]:
		var x := -30.0
		while x <= 30.0:
			for s in [-1.0, 1.0]:
				for z in [9.0, 12.5, 16.0]:
					xforms.append(Transform3D(Basis.IDENTITY, Vector3(x, y, s * z)))
			x += 4.0
	mm.mesh = cyl(0.2, 0.2, 0.03, 16)
	mm.instance_count = xforms.size()
	for i in xforms.size():
		mm.set_instance_transform(i, xforms[i])
	var mmi := MultiMeshInstance3D.new()
	mmi.name = "Downlights"
	mmi.multimesh = mm
	mmi.material_override = M.downlight
	mmi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	g.add_child(mmi, true)
	# soft fill lights in the corridors (no shadows -> cheap)
	for y in [FL1 - 1.2, ROOF - 0.6]:
		var x := -28.0
		while x <= 28.0:
			for s in [-1.0, 1.0]:
				omni(g, Vector3(x, y, s * 12.5), warm, 0.9, 10.0)
			x += 8.0
	# atrium fill + reflection probe so the glossy floor reflects the whole space
	for x in [-12.0, 4.0, 20.0]:
		omni(g, Vector3(x, 9.0, 0), Color("eef6ff"), 0.6, 16.0)
	var probe := ReflectionProbe.new()
	probe.name = "AtriumReflections"
	probe.position = Vector3(0, 6.5, 0)
	probe.size = Vector3(2 * BX + 2, 14.0, 2 * BZ + 2)
	probe.box_projection = true
	probe.update_mode = ReflectionProbe.UPDATE_ONCE
	probe.max_distance = 200.0
	probe.ambient_mode = ReflectionProbe.AMBIENT_DISABLED
	g.add_child(probe, true)


# ------------------------------------------------------------------ outside: terrace, grass, trees, mountains, clouds
func _outside() -> void:
	var g := group(world, "Outside")
	var ground := PlaneMesh.new()
	ground.size = Vector2(1400, 1400)
	add_mesh(g, "Grass", ground, Vector3(0, -0.03, 0), M.grass)
	box(g, "Path", Vector3(90.0, 0.04, 4.0), Vector3(BX + 20 + 45.0, 0.0, 0), M.dirt, 0.02)

	# terrace deck with canopy, umbrella tables and planters
	var t := group(g, "Terrace")
	box(t, "Deck", Vector3(20.0, 0.25, 32.0), Vector3(BX + 10.0, -0.1, 0), M.wood, 0.08)
	box(t, "Canopy", Vector3(4.5, 0.3, 37.0), Vector3(BX + 2.25, 5.4, 0), M.white, 0.12)
	for z in [-16.0, -8.0, 8.0, 16.0]:
		add_mesh(t, "CanopyPost", cyl(0.14, 0.14, 5.3, 16), Vector3(BX + 4.2, 2.65, z), M.white)
	var umb_cols := [mat(Color("fff4dc"), 0.8), mat(Color("2ec4b6"), 0.8), mat(Color("ff9f43"), 0.8)]
	for u in umb_cols:
		u.cull_mode = BaseMaterial3D.CULL_DISABLED
	var canopy := MK.lathe(PackedVector2Array([Vector2(0.0, 0.55), Vector2(0.5, 0.45), Vector2(1.0, 0.24), Vector2(1.55, 0.0), Vector2(1.58, -0.1)]), 24)
	var spots := [Vector3(38, 0, -11), Vector3(38, 0, -4), Vector3(38, 0, 4), Vector3(38, 0, 11),
		Vector3(44.5, 0, -7.5), Vector3(44.5, 0, 0.0), Vector3(44.5, 0, 7.5), Vector3(49.5, 0, -12), Vector3(49.5, 0, 12)]
	for i in spots.size():
		var p: Vector3 = spots[i] + Vector3(0, 0.03, 0)
		table_set(t, p, M.fabric.yellow if i % 2 == 0 else M.fabric.cream)
		add_mesh(t, "UmbrellaPole", cyl(0.04, 0.04, 2.6, 8), p + Vector3(0, 1.3, 0), M.pot_white)
		add_mesh(t, "Umbrella", canopy, p + Vector3(0, 2.35, 0), umb_cols[i % 3])
	for z in [-15.0, -10.5, 10.5, 15.0]:
		planter_box(t, Vector3(51.6, 0.03, z), 3.6, 90.0)
	for x in [36.0, 41.0, 46.0, 50.0]:
		planter_box(t, Vector3(x, 0.03, -15.6), 3.0)
		planter_box(t, Vector3(x, 0.03, 15.6), 3.0)

	# lamp posts along the path
	var lamp_m := mat_emit(Color("fff1c4"), 3.0)
	for x in [56.0, 68.0, 80.0, 92.0, 104.0]:
		for s in [-1.0, 1.0]:
			var lp := group(g, "Lamp", Vector3(x, 0, s * 3.2))
			add_mesh(lp, "Pole", cyl(0.07, 0.09, 3.4, 10), Vector3(0, 1.7, 0), M.dark_metal)
			sphere(lp, "Globe", Vector3(0, 3.55, 0), 0.25, lamp_m)

	# trees & bushes on the lawn (kept off the path)
	var trees := group(g, "Trees")
	var placed := 0
	while placed < 55:
		var p := Vector3(rng.randf_range(BX + 22, 190), 0, rng.randf_range(-90, 90))
		if absf(p.z) < 6.0:
			continue
		tree(trees, p, rng.randf_range(1.3, 2.4))
		placed += 1
	for k in 40:
		var p := Vector3(rng.randf_range(BX + 21, 130), 0, rng.randf_range(-60, 60))
		if absf(p.z) < 4.5:
			continue
		bush(trees, p, rng.randf_range(1.0, 1.8), k % 2 == 0)
	# trees around the other sides of the building
	for k in 30:
		var a := rng.randf_range(0, TAU)
		var dist := rng.randf_range(45, 110)
		var p := Vector3(cos(a) * dist, 0, sin(a) * dist * 0.9)
		if p.x > BX:
			continue
		tree(trees, p, rng.randf_range(1.6, 2.6))

	# mountains (Brasov-style forested hills), layered + fog for depth
	var mts := group(g, "Mountains")
	for k in 26:
		var a := TAU * k / 26.0 + rng.randf_range(-0.08, 0.08)
		var dist := rng.randf_range(330, 470)
		var w := rng.randf_range(70, 140)
		var h := rng.randf_range(55, 120)
		if absf(wrapf(a, -PI, PI)) < 0.7:     # taller range behind the terrace (east)
			h *= 1.4
		var p := Vector3(cos(a) * dist, -h * 0.25, sin(a) * dist)
		add_mesh(mts, "Hill", unit_sphere, p, M.hill_far[k % 3], Vector3(0, rng.randf_range(0, 180), 0), Vector3(w, h, w * 0.8), false)
	for k in 16:
		var a := TAU * k / 16.0 + 0.2
		var dist := rng.randf_range(210, 260)
		var w := rng.randf_range(45, 80)
		var h := rng.randf_range(22, 40)
		add_mesh(mts, "Foothill", unit_sphere, Vector3(cos(a) * dist, -h * 0.3, sin(a) * dist), M.hill[(k + 1) % 3], Vector3.ZERO, Vector3(w, h, w), false)

	# puffy cartoon clouds
	var clouds := group(g, "Clouds")
	for k in 10:
		var a := rng.randf_range(0, TAU)
		var dist := rng.randf_range(250, 420)
		var c := group(clouds, "Cloud", Vector3(cos(a) * dist, rng.randf_range(80, 130), sin(a) * dist), rng.randf_range(0, 360))
		for j in 5:
			sphere(c, "Puff", Vector3((j - 2) * 9.0, rng.randf_range(-2, 4), rng.randf_range(-4, 4)), rng.randf_range(8, 14) * (1.3 if j == 2 else 1.0), M.cloud, 0.7)


func _no_shadows(n: Node) -> void:
	for c in n.get_children():
		if c is GeometryInstance3D:
			(c as GeometryInstance3D).cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		_no_shadows(c)


# ------------------------------------------------------------------ batching
## Every sphere (foliage, vines, clouds, lamp globes) is merged into one MultiMesh per
## material: same look, a handful of draw calls instead of ~2000.
func _xform_to_world(n: Node3D) -> Transform3D:
	var t := n.transform
	var p := n.get_parent()
	while p is Node3D and p != world:
		t = (p as Node3D).transform * t
		p = p.get_parent()
	return t


func _batch_spheres() -> void:
	var groups := {}
	var stack: Array[Node] = [world]
	while not stack.is_empty():
		var n: Node = stack.pop_back()
		for c in n.get_children():
			stack.append(c)
		if n is MeshInstance3D and (n as MeshInstance3D).mesh == unit_sphere:
			var mi := n as MeshInstance3D
			var key := "%d_%d" % [mi.material_override.get_instance_id(), mi.cast_shadow]
			if not groups.has(key):
				groups[key] = {"mat": mi.material_override, "shadow": mi.cast_shadow, "nodes": []}
			groups[key].nodes.append(mi)
	var out := group(world, "BatchedSpheres")
	var i := 0
	for key in groups:
		var gdata: Dictionary = groups[key]
		var nodes: Array = gdata.nodes
		var mm := MultiMesh.new()
		mm.transform_format = MultiMesh.TRANSFORM_3D
		mm.mesh = unit_sphere
		mm.instance_count = nodes.size()
		for k in nodes.size():
			mm.set_instance_transform(k, _xform_to_world(nodes[k]))
		var mmi := MultiMeshInstance3D.new()
		mmi.name = "Spheres_%d" % i
		mmi.multimesh = mm
		mmi.material_override = gdata.mat
		mmi.cast_shadow = gdata.shadow
		out.add_child(mmi, true)
		for nd in nodes:
			nd.get_parent().remove_child(nd)
			nd.free()
		i += 1
	print("batched sphere groups: ", i)


# ------------------------------------------------------------------ camera
func _camera() -> void:
	var cam := Camera3D.new()
	cam.name = "Camera"
	cam.fov = 62.0
	cam.far = 2000.0
	cam.set_script(load("res://scripts/fly_camera.gd"))
	cam.transform = Transform3D(Basis.looking_at(Vector3(10.0, 4.2, -1.0) - Vector3(-17.0, 3.6, 3.8), Vector3.UP), Vector3(-17.0, 3.6, 3.8))
	cam.current = true
	world.add_child(cam, true)
