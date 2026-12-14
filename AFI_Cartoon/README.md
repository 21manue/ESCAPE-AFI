# AFI Cartoon (Godot 4.7, Forward+)

Mall în stil cartoon: atrium cu boltă de sticlă, două niveluri de magazine, galerie cu
balustrade de sticlă, stâlp central cu ecran LED, food court cu bazin, terasă cu umbrele,
iarbă, copaci și munți.

## Deschidere
Godot → Project Manager → **Import** → alege `project.godot` din acest folder → Run (F5).

## Controale (camera de preview)
| Tastă | Acțiune |
|---|---|
| Click dreapta + mouse | privești în jur |
| W A S D | mers |
| Q / E | jos / sus |
| Shift | mai rapid |
| 1 – 4 | unghiuri presetate (atrium, galerie, terasă, food court) |

## Structură
- `scenes/mall.tscn` – scena generată (noduri normale, editabile în editor)
- `tools/build_mall.gd` – generatorul scenei (dimensiuni, magazine, culori, lumini)
- `tools/mesh_kit.gd` – mesh-uri procedurale: cutii rotunjite, tuburi, boltă, lathe
- `scripts/fly_camera.gd` – camera de preview
- `textures/` – texturi tileable (albedo + normal), aplicate triplanar în coordonate world
- `shots/` – capturi de referință

## Regenerare scenă
Rulează generatorul **fără** `--headless`, altfel datele MultiMesh se salvează goale:

```
godot --path . --script res://tools/build_mall.gd
```

Atenție: regenerarea suprascrie `scenes/mall.tscn`. Pune modificările tale în altă scenă
care o instanțiază pe aceasta, sau modifică direct generatorul.

Capturi: `sh tools/shots.sh 1 2 3 4`. Test FPS: `godot --path . -- --view=1 --bench`.

## Performanță (GTX 1660 SUPER, 1080p, toate efectele active)
Atrium ~56 FPS, terasă ~77 FPS. Frunzișul e grupat în MultiMesh (câte unul pe material),
magazinele nu calculează umbre de la soare (stau sub planșee).
Pentru mai mult FPS: oprește SDFGI din `WorldEnvironment` (cel mai scump efect), apoi SSR.
