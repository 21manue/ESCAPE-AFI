# Escape AFI! • Mall Mayhem

**Prima rundă | Brașov, ora 22:01**

Pufi a rămas în mall după închidere. Du burgerul gigant, cutia mare de pizza și sucul XXL la tejgheaua turcoaz din mijlocul sălii. Ajunge să apropii produsul de tejghea. Se acceptă și livrarea din zbor. După dansul de victorie poți explora sala sau relua runda.

## Pornire

- **Windows x64** — extrage arhiva Windows și pornește EscapeAFI.exe. Datele jocului sunt incluse în executabil. Prima pornire poate dura puțin pentru compilarea shaderelor.
- **Godot 4.7 stable** — extrage proiectul, importă project.godot, așteaptă importul modelelor și apasă F5, apoi JOACĂ. Scena de start este scenes/Main.tscn. Nu ai nevoie de Python, Blender sau pluginuri pentru a juca.
- **Blender 5.3** — în proiect, deschide tools/Pufi.blend pentru a modifica personajul. În modul Solid alege culoarea Vertex pentru paletă. Scheletul PufiRig este ascuns inițial în editor și poate fi afișat cu Alt+H.

## Comenzi

| Comandă | Acțiune |
| --- | --- |
| WASD, mouse | Mers față de cameră, privire la 360° |
| Shift, Spațiu, Ctrl sau C | Sprint, săritură, ghemuire |
| E | Ia obiectul indicat sau lasă ce ții |
| Clic stânga / dreapta | Ține apăsat pentru a prinde cu mâna respectivă, eliberează pentru a lăsa |
| Q | Aruncă în direcția camerei. Privește în sus pentru o aruncare înaltă |
| R | Cădere comică sau ridicare. Pufi se ridică singur după circa 2 secunde |
| T | Readuce la locul inițial produsele de misiune rămase |
| Rotiță, F3 | Distanța camerei, afișarea FPS |
| Esc | Pauză, setări, reluare sau ieșire |

Produsele cerute au numele scris cu galben. Burgerul este în fața ta, pizza în stânga lângă cafenea, iar sucul în dreapta lângă cărucior. Poți împinge cărucioarele mergând în ele. Obiectele grele se târăsc pe podea. Încearcă să treci în fugă prin balta de lângă mop.

## Reglaje

Jocul începe într-o fereastră de 1280 × 720, pe calitatea Echilibrat. Pentru 1080p alege din Setări rezoluția 1920 × 1080 și activează Ecran complet. În modul ecran complet, rezoluția controlează scara randării 3D în limita ecranului. Profilul Economic reduce rezoluția 3D și dezactivează ocluzia ambientală și MSAA. Setările se salvează la Înapoi. Dacă fereastra pierde focalizarea în timpul jocului se activează pauza.

## Conținut și limite

O singură sală fictivă de aproximativ 30 × 30 m, patru restaurante, o misiune, un singur jucător și 45 de obiecte mobile. Nu există multiplayer sau alte etaje în această fază. Pufi are animații procedurale și o cădere temporară simulată cu articulații. Prinderea este asistată și folosește distanța și orientarea camerei. Mâinile și obiectele se pot suprapune în spații strâmte. La lipirea camerei de perete personajul se ascunde temporar pentru vizibilitate. Pentru o comandă blocată folosește T. Pentru a restabili întreaga sală, Esc și Reîncepe.

Modelele, muzica și efectele sunt originale. Ambianța este sintetizată. Numele restaurantelor și dispunerea sunt fictive. Jocul folosește Godot Engine. Licențele motorului și ale componentelor sunt în Godot-Licenses.txt.
