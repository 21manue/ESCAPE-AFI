# Organizarea proiectului

## Scene și date

- scenes/Main.tscn pornește jocul și instanțiază sala. Deschide scenes/FoodCourt.scn pentru a edita obiectele, decorul, sursele de lumină și coliziunile direct în Godot. Reîncărcarea rundei instanțiază din nou această scenă. Nodurile Order_ sunt comenzile, Prop_ sunt obiectele mobile. Păstrează ordinea burger, pizza, suc în scenă pentru asocierea cu interfața. Delivery este centrul zonei de livrare.
- scripts/main.gd coordonează stările. controls.gd centralizează intrările, player.gd simulează deplasarea, orbit.gd testează drumul camerei cu o sferă. puppet.gd animă cele opt oase. flop.gd folosește șase corpuri și cinci articulații. hands.gd controlează prinderea. prop.gd gestionează fiecare corp, iar mission.gd confirmă livrările. interface.gd și audio.gd controlează interfața și mixajul. Nu există protocol de rețea sau salvarea progresului între sesiuni.
- Jolt la 60 Hz. Straturile fizice au valorile 1 pentru decor, 2 pentru obiecte, 4 pentru jucător și 8 pentru căderea temporară. Cărucioarele au frecare redusă și înclinare limitată. Prinderea urmărește o țintă de viteză limitată, cu răspuns în funcție de masă.
- Paleta folosește tonuri calde pe fundal crem. Turcoazul indică livrarea, galbenul indică obiectivele, bleumarinul separă interfața. Modelele GLB partajează un material cu culori pe vârfuri. Shaderul tiles.gdshader generează plăcile și marcajele. Iluminarea folosește o singură sursă direcțională cu umbre, lumini locale fără umbre și ocluzie ambientală pe profilurile Echilibrat și Ridicat.

## Regenerare opțională

Rulează aceste comenzi din rădăcina proiectului într-o copie de lucru. Înlocuiește godot, blender și python cu executabilele instalate. Generatoarele suprascriu fișierele produse anterior, inclusiv editările manuale din acestea.

1. `blender -b --factory-startup --python-exit-code 1 -P tools/models.py` produce assets/Market.glb, assets/Pufi.glb și tools/Pufi.blend. Blender 5.3.1 a fost folosit la producție. Modelele au coordonate UV și atributul Palette. Cele 26 de modele din Market sunt stocate la origine pentru instanțiere individuală.
2. `python tools/sound.py` generează cele 22 de fișiere WAV cu NumPy, inclus în Python din Blender. Muzica are 16 secunde și rulează în buclă.
3. `godot --headless --import` importă resursele.
4. Numai pentru reconstruirea sălii din scripts/market.gd rulează `godot --headless -s res://tests/build_room.gd`. Această operație înlocuiește integral scenes/FoodCourt.scn.
5. Rulează F5. Pentru export, presetul Windows Desktop folosește șabloanele locale de pe D:/godot_export_templates/4.7.stable. Pe alt PC instalează șabloanele Godot 4.7 și golește cele două căi Custom Template din preset. Creează un director Windows lângă EscapeAFI și exportă.

## Verificări

- `godot --headless --fixed-fps 60 -s res://tests/route.gd` parcurge traseul complet cu comenzile de joc. Continuă cu teste pentru cele două mâini și cele 45 de obiecte.
- `godot --headless --fixed-fps 60 -- --verify` verifică butoanele, contactul cu podeaua, saltul, ghemuirea, căderea și ridicarea, aruncarea, fiecare comandă, victoria, explorarea, restartul, camera la perete și alunecarea. Acest test repoziționează personajul înainte de fiecare preluare pentru a izola livrările. Pentru o comandă ratată înregistrează un eșec și continuă verificările.
- `godot -- --verify --bench` sau `EscapeAFI.exe -- --verify --bench` salvează capturi în user:// sau în directorul specificat de variabila AFI_TEST_DIR și măsoară o rotație de cameră. Rulează separat de o partidă normală. Testele folosesc setările curente și pot actualiza fișierul local de preferințe.

## Rezultate pe PC-ul de test

Windows, Godot 4.7 stable, Forward+, Vulkan, GTX 1660 SUPER, 1920 × 1080, profil Echilibrat, VSync dezactivat. Executabilul Windows a raportat 177,1 FPS în medie la o rotație completă de 480 de cadre, după încălzire. Timpul median a fost 5,42 ms, percentila 95 a fost 7,94 ms. Aceasta este o probă scurtă cu personajul pe loc. Nu garantează aceeași performanță în fiecare situație.

Testul din executabil și traseul continuu au încheiat cu zero verificări eșuate. Au fost inspectate capturi reale. Nu a fost făcută o sesiune lungă de testare manuală, o verificare auditivă pe mai multe dispozitive sau o probă pe alte configurații. În mediul izolat Godot a afișat un avertisment despre accesul la certificatele de sistem. Jocul rulează offline și nu utilizează servicii de rețea.
