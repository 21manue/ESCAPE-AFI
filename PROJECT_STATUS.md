# Escape AFI — Project Status (2026-12-13)

Godot 4.7 (Forward+, Jolt) · Blender 5.3 · controls unchanged (WASD, mouse, Space, Shift, LMB, hold RMB, Q, Tab, 1–4).
Backup of the pre-session project: `../EscapeAFI_backup_2026-12-13` (no `.godot` cache).

## Completed areas
- **Two-floor mall**: 53 stores, baked into `scenes/Mall.scn` from `scripts/mall.gd` + `scripts/stores.gd` (run `tests/build_room.gd` windowed to rebake).
- **Upper terrace "Terasa Verde"** (first floor, beside the spawn): glass-door gate store, paving, decking, lawn, flower beds, tree planters, parasol café sets, loungers, benches, railings, lamps, views of the mountains and old town.
- **Ground-floor entrance**: the far Panorama escalator and its collisions are gone; that end is now a 7.2 m glass entrance with canopy, columns, mats, an entrance hall, and the "Piațeta" plaza outside. The other stairs and escalators are unchanged.
- **Stores** (parody brands): CARUSEL hypermarket (large, ground floor, gondolas, produce, fridges, freezers, bakery, checkouts), CASA MOALE furniture showroom (living, bedroom, dining and office vignettes, movable furniture), burger, grill, taco, wok, pizza, salad, coffee, dessert and bakery spots; ZARVA, PUSH & BEAR, BERZE and STRADA VIVA fashion; PERA tech; VOLTEX electronics; MANDARIN, VORBAFON and DIGIT phones; NORIȘOR toys; TRIPLA sport; PAS REPEDE sneakers; books, beauty, jewelry, gifts, PIXEL arcade, home decor. Each store has its own floor pattern, wall finish, logo wall, lighting, staff spots and browse spots.
- **Exterior**: grass ground with collision, plaza with fountain, park with fountain, three streets with crosswalks, parked cars, bus stops, about 170 trees, 240 bushes, hedges, grass tufts, lamps, bins, bike racks, flags. Facades on both mall ends. Old-town houses, church, blocks and towers, mountains with snow, hills, clouds, and a "BRAȘOV" landmark sign.
- **NPCs** (`scripts/crowd.gd`, runtime): about 82 in total. Shoppers walk gallery loops and visit stores; there are store staff, cashiers, cleaners, outdoor visitors, seated diners and people carrying bags. They use distance culling and animation LOD, and steer around the player. They do not block the player, and props can bump them.
- **Rendering**: procedural sky, distance fog, a world-space floor shader (8 patterns), animated ad screens, a foliage wind shader, MultiMesh batching, visibility ranges.

## Created assets (all original, generated in Blender)
- `tools/retail.py` → `assets/Retail.glb` + `tools/Retail.blend`: 212 meshes (~287k tris). Retail fixtures, food, fashion, tech, furniture, toys, sport, outdoor items, vehicles, buildings, mountains.
- `assets/floor.gdshader`, `assets/screen.gdshader`, `assets/foliage.gdshader`.

## Imported third-party assets
- None. No external downloads; no licenses to track.

## Validation (latest run)
- `--verify --bench` playthrough: 30/30 PASS, 1080p median 10.5 ms, p95 11.9 ms, ~113 FPS (GTX 1660 Super).
- `tests/gallery.gd` (headless): all 53 store entrances clear; stairs, escalators, entrance walk, terrace walk and belt pass. 0 failures.
- Windowed gallery: ~580 draw calls, ~211k primitives, ~111 FPS. Logs have no errors or warnings.

## Known issues
- Store interiors use one modular shell, so the rooms are rectangular and differ mainly through fixtures and finishes.
- NPCs follow fixed loops and do not use a navmesh. They can briefly overlap one another.
- Exterior cars are static decoration.
- Branding is fictional parody; keep it that way for any public build.

## Next priorities
1. Give some anchor stores irregular layouts (L-shaped rooms, mezzanines).
2. Add moving traffic and pedestrians crossing the streets.
3. Add a day/night or weather option, and interior light probes for the large stores.
4. Add more interactive props: carts you can push, store doors, vending machines.
5. Sound: ambience, fountain, food-court chatter.
