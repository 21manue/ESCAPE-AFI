# Escape AFI • Galeriile vitrate

În Godot 4.7 deschide `project.godot`, lasă importul să se termine și apasă F5. Pentru varianta Windows dezarhivează folderul complet și deschide `EscapeAFI.exe`. Jocul poate rula offline, fără Blender. Preferințele se păstrează în `user://prefs.cfg`. Oprește o eventuală rulare anterioară înainte să testezi.

Deschide [galeria](documentation/Glass/index.html) după dezarhivare pentru a compara imaginile. Pozițiile clienților variază în timpul testului.

## Harta și modelele

- Harta din `scenes/Mall.scn` păstrează cele două niveluri, scările și traseul spre stație. Are 53 de spații comerciale, inclusiv trecerea spre terasă. Forma e adaptată jocului, fără măsurători la scară ale străzii.
- `scripts/atrium.gd` controlează bolta, tâmplăria, stâlpii ramificați, corpurile de lumină circulare, jardinierele, sigla animată, bazinul și sondele de reflexie. Materialele din `assets/glaze` folosesc texturi de culoare și hărți compacte pentru normală și rugozitate. Sursele sunt în `tools/surfaces.gd` și `tools/velvet.py`.
- `scripts/stores.gd` plasează mobilierul și obiectele de pe rafturi. În librării spatele corpurilor a fost subțiat. Funcția `wardrobe` măsoară raftul real de haine, îl scalează proporțional la 2,12 sau 2,32 m și calculează câte piese încap pe perete. Numărul de piese și poziția coliziunilor se actualizează la reconstruirea hărții.
- `scripts/crowd.gd` verifică sprijinul la deplasare și recalculează traseul când clienții reapar în mall. `scripts/person.gd` gestionează retragerea după cădere. Modelul jucătorului rămâne cel modular, cu echipare din rucsac. Nu s-a generat un nou corp de bază.
- `scripts/shift.gd` conține sarcinile și punctele interactive. În ziua a doua folosește F lângă grupurile `smoke_spot` și `vandal_poster` de la capătul atriului. Ridică televizorul `stealable_tv` din Voltex cu clic dreapta.

## Editarea hărții

1. Editează limitele galeriilor și golurilor în `scripts/mall.gd`. În plan, axa X merge de la zona de mese spre intrare, Y este înălțimea și Z lățimea. Etajul se află la Y = 0, parterul la Y = −6,4. Nodul Mall rotește planul cu 90°.
2. Schimbă o temă în `THEMES` din `scripts/stores.gd`. În camera locală, Z = 0 este vitrina. Folosește `at(x, depth, y)` pentru pereții oblici. `put` plasează exponate, `mv` obiecte mobile și `merchandise` obiecte de inventar. Lasă acces liber la `staff` și `browse`.
3. Din directorul proiectului rulează `godot --path . -s res://tests/build_room.gd` cu placa video activă. Acest pas rescrie scena și resursa de navigație `scenes/Pasaje.res`. Salvează întâi o copie dacă ai editat manual scena. Generarea fără afișaj poate pierde informația instanțelor MultiMesh.
4. Redeschide scena după compilare și testează accesul. Pentru o schimbare doar în shader sau într-un script de joc este suficient să repornești jocul.

## Colecția existentă

`scripts/collection.gd` păstrează lista FILES, corecțiile de orientare ROT și corespondențele FIT. Sunt 52 de modele incluse în lume. 51 au textură recuperată din exportul original, unul este o figurină fără textură sursă. 18 obiecte folosesc două variante de detaliu pentru a păstra UV-urile de aproape. Catalogul de control este `documentation/Glass/Stock.png`.

Modelele instalate și texturile sunt în `assets/stock`. Pentru reprocesarea originalelor sunt necesare exporturile GLB proprii, păstrate separat. Scripturile Blender `tools/stock.py` și `tools/stock_uv.py` prelucrează fișierele din folderul indicat după `--`. Rulează-le numai pe o copie de lucru a setului de exporturi selectate. A doua etapă sare peste texturile deja existente. Verifică numele, orientarea, limitele și perechile de detaliu înainte să adaugi un export diferit. Păstrează indicii existenți în FILES. Nu am inclus personajele fantasy.

## Randare și verificare

| Profil | Scara 3D în fereastră | Netezire | Efecte |
| --- | --- | --- | --- |
| Economic | 72% | FXAA | umbre scurte și reflexii locale |
| Echilibrat | 87% | TAA | SSAO, glow, sonde de reflexie |
| Ridicat | 100% | TAA | SSAO, glow, SSR, SDFGI și ceață volumetrică |

Interfața rămâne la rezoluția ferestrei. La 1920 × 1080 doar Ridicat randează nativ toate cele 2,07 milioane de pixeli 3D. Produsele mici dispar progresiv, iar mobilierul folosește nivelurile de detaliu importate. Se mai poate observa schimbarea detaliilor fine pe modelele dense. Mărfurile desenate pe un singur model de frigider rămân parte din model.

Pentru a repeta testele din directorul proiectului cu Godot în PATH, folosește comenzile de mai jos. Închide celelalte rulări pentru măsurători comparabile. Parametrul `--high` selectează Ridicat, `--low` selectează Economic, iar fără acestea se folosește Echilibrat.

```powershell
godot --path . --headless --fixed-fps 60 -- --verify
godot --path . --headless --fixed-fps 60 -s res://tests/footing.gd
godot --path . --headless --fixed-fps 60 -s res://tests/gallery.gd
godot --path . --disable-vsync --resolution 1920x1080 -- --visual --high
godot --path . --write-movie Mall.avi --fixed-fps 60 --resolution 1920x1080 -- --visual --movie --high
```

`tests/visual.gd` folosește 20 de cadre pentru stabilizare și 97 de cadre pentru măsurarea unei perspective. Varianta rapidă `--quick` măsoară 22 de cadre. Capturile Movie Maker se salvează în `user://` sau în directorul indicat prin AFI_TEST_DIR. FPS-ul din modul de înregistrare nu măsoară performanța jocului.

În mediul de testare Windows, Godot a semnalat că nu poate citi certificatele sistemului. La închiderea unor rulări grafice a raportat și 7 resurse de textură neeliberate. Nu am izolat cauza acestui avertisment. Blender a salvat modelele, dar nu a putut scrie miniatura din profil.
