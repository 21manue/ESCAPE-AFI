> Actualizarea galeriilor și a materialelor este descrisă în [GLASS.md](GLASS.md). Informațiile de mai jos descriu ediția anterioară.

# Tura de noapte

Proiectul folosește Godot 4.7, Forward+, Jolt și modele create în Blender. Versiunea Windows este x86-64, nesemnată, cu datele jocului incluse în executabil. Dacă exporți pe alt PC, înlocuiește căile locale D:/godot_export_templates din preset sau lasă câmpurile pentru șabloane personalizate goale și instalează șabloanele standard pentru Godot 4.7.

## Structură

- `main.gd` gestionează stările. `shift.gd` coordonează noaptea, recordul, stocul, energia și cele 21 de obiective. Primele șapte zile au câte trei obiective prestabilite, apoi combinațiile sunt aleatorii.
- `mall.gd`, `stores.gd`, `outdoor.gd`, `boulevard.gd` și `market.gd` generează structura, magazinele, piețele și mobilierul. `directory.gd` desenează harta din datele încăperilor. `workshop.gd` înlocuiește o parte din mobilier la încărcare.
- `crowd.gd` inițializează 110 personaje, inclusiv 9 paznici. Mochi este separat. `person.gd` comută între mersul pe traseu și corpurile fizice articulate. `paths.gd` construiește o rețea de deplasare la începutul rundei. `security.gd` comandă patrulele.
- `items.gd` conține echipamentul și hrana. `puppet.gd` gestionează scheletul și modelele purtate. `tests/icons.gd` generează pictogramele din modelele 3D.
- Nu sunt necesare descărcări de modele sau servicii online. Denumirile comerciale din joc sunt parodii. Fotografia utilizatorului și planul furnizat au servit drept referințe. Alte repere au fost lista de restaurante de pe https://afibrasov.ro/categorii_retaileri/food-drinks/ și documentația municipală pentru mobilitate pietonală din Brașov.

## Verificare

Comenzile pornesc din directorul cu project.godot. Înlocuiește godot cu calea executabilului local.

```
godot --headless --import
godot --headless --fixed-fps 60 --quit-after 1500 -- --verify
godot --headless --fixed-fps 60 --quit-after 11200 -s res://tests/gallery.gd
```

Testele --verify și --visual nu salvează modificările în profilul de joc. Setează AFI_TEST_DIR la un folder existent pentru a salva capturile la rularea cu placă grafică. Testul gallery izolează arhitectura de clienții în mișcare, verifică dimensiunea liberă a intrărilor și traversează trasee cu controlerul jucătorului.

Pentru a regenera Mall.scn după modificări în generator, salvează întâi separat editările făcute manual în scena generată. Comanda următoare rescrie scena și suprafața de navigație Pasaje.res și necesită randare grafică.

```
godot --minimized --audio-driver Dummy -s res://tests/build_room.gd
```

## Limite cunoscute

Arhitectura este o interpretare stilizată. Nu este un plan măsurat al mallului. Autobuzul și clădirile din fundal sunt decor. Produsele interactive coexistă cu stoc vizual fix. Personajele urmează trasee prestabilite pe timpul zilei, iar la închidere se retrag printr-o animație scurtă de dispariție. Pot apărea intersectări temporare în mulțime sau când se îngrămădesc multe corpuri fizice. Se salvează recordul și setările, nu poziția curentă din rundă.
