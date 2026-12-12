# Escape AFI Plus

Godot 4.7 stable, Forward+, Jolt 3D. Scena principală este Main.tscn. FoodCourt.scn păstrează sala originală. La pornire, workshop.gd înlocuiește mesele și canapelele fixe în aceeași poziție și adaugă mobilierul, decorațiunile și coliziunile. Modificările se văd la F5.

## Module

- player.gd, orbit.gd și controls.gd gestionează mișcarea, salturile, camera și comenzile. actions.gd controlează momentele de impact, gesturile și apa. effects.gd generează particulele.
- hands.gd aplică forțe și cupluri. prop.gd expune masa prin RigidBody3D, dimensiunile, numărul de mâini, dificultatea, forța maximă și pragul pentru târâre. Straturile 1, 2, 4 și 8 sunt decorul fix, obiectele, Pufi și membrele articulate. Doar livrările înregistrate sunt imobilizate.
- puppet.gd animă același schelet modular pentru Pufi, Mochi și previzualizarea din rucsac. flop.gd folosește corpuri rigide temporare și articulații. mochi.gd gestionează mersul, impactul, căderea și alegerea unui loc de ridicare.
- items.gd păstrează o singură stare pentru inventar și bara rapidă. bag.gd și slot.gd redau previzualizarea și interacțiunile. Primul slot este rezervat.
- tools/makeover.py folosește geometria comună din models.py. Rulează cu Blender 5.3 în modul background pentru a regenera PufiPlus.blend, PufiPlus.glb și Workshop.glb. tools/sound.py generează sunetele. Jocul folosește direct resursele exportate.
- Presetul Windows folosește șabloanele 4.7 stable din D:/godot_export_templates/4.7.stable pe calculatorul de dezvoltare. Pe alt PC ajustează căile pentru reexportare. F5 nu depinde de aceste fișiere.

## Verificare

- Windows-test.log conține rezultatele celor 30 de verificări din executabil. Exemplele de intrare sunt simulate. Mutarea în rucsac și butonul X folosesc direct metodele de interfață. CapturiPlus conține capturi din acest test.
- Testul de 420 de cadre cu rotația camerei, 1920 × 1080, profil Echilibrat și VSync oprit, a dat o medie de 83,46 FPS pe GTX 1660 SUPER. Mediana a fost 11,82 ms și percentila 95 a fost 15,03 ms. Performanța poate varia cu numărul de corpuri active.
- Route-test.log verifică parcurgerea continuă a misiunii prin deplasare și prindere. În mediul de test Godot a raportat că nu a putut citi certificatele de sistem. Jocul este offline.
- Comenzi opționale de verificare din directorul proiectului, cu executabilul Godot în PATH

```
godot --headless --fixed-fps 60 -s res://tests/route.gd
godot -- --verify --bench
```

Versiunea inițială a personajului este păstrată în Pufi.blend. PufiPlus.blend este modelul curent.
