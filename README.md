# Escape AFI! • Tura de noapte

Dezarhivează tot folderul, deschide EscapeAFI.exe și apasă JOACĂ. Jocul funcționează offline.
În editor folosește Godot 4.7 și deschide project.godot. Așteaptă importul și apasă F5.

## Atriu și galerii

Pe hartă găsești 53 de spații comerciale și două niveluri conectate. În ziua a doua, mergi la panourile de sub firma GALERIA, la capătul atriului dinspre magazinele mici. Apropie-te de afișele colorate și de semnul FĂRĂ FUM și apasă F la fiecare. Televizorul se află în interiorul magazinului VOLTEX de la parter, lângă vitrină. Ridică-l cu clic dreapta.

## PRIMA RUNDĂ

Pornești la etaj, în zona de mese. Încearcă întâi o băutură de pe mese. Apropie-te, orientează camera către produs și apasă E când îi vezi numele. Clic stânga consumă obiectul selectat. Ridică o tavă ținând apăsat clic dreapta, privește în sus și apasă Q ca să o lansezi. Pentru inventar, deschide Tab.
Ai 135 de secunde de pregătire. Noaptea începe automat sau poți apăsa N. După închidere rămân patrulele. Când semnul exclamării devine complet roșu, începe urmărirea. Rupe contactul vizual și schimbă direcția printre magazine. Ghemuirea te ajută să rămâi neobservat. Și ziua poți fi urmărit dacă paznicii observă că iei marfă sau provoci incidente.
Prima noapte durează 95 de secunde. Următoarele durează mai mult, până la 180 de secunde. Paznicii devin mai rapizi și mai puternici. La răsărit, clienții revin, iar produsele luate în inventar din stocul magazinelor sunt înlocuite. Îți păstrezi echipamentul și proviziile până la finalul rundei. La zero viață, runda se încheie. Recordul de nopți încheiate și preferințele se salvează local. Runda în curs nu se salvează la închiderea jocului.
Fiecare zi aduce trei obiective opționale. Fiecare obiectiv valorează 100 de puncte și 15 viață. O noapte trecută aduce 250 de puncte. Un paznic scos temporar din joc valorează 50.

## COMENZI

```
W A S D       Mers
Mouse         Cameră și direcția aruncării
Shift         Sprint, consumă energie
Ctrl          Ghemuire
Spațiu        Sari. Apasă încă o dată în aer pentru salt dublu
Clic dreapta  Ține apăsat pentru a ridica. Eliberează pentru a lăsa jos
Q             Aruncă în direcția privirii în timp ce ții clic dreapta
Rotiță        Zoom sau distanță față de obiectul ridicat
Clic mijloc   Ține apăsat și mișcă mouse-ul pentru a roti obiectul
F             Interacționează cu un afiș sau cu semnul FĂRĂ FUM
E             Pune în rucsac un produs compatibil și echipează-l
1–4           Alege din bara rapidă
Clic stânga   Folosește obiectul selectat
R             Reumple Stropici, jucăria cu apă
Tab           Rucsac. Clic dreapta echipează. Trage obiectele în bara rapidă
M             Hartă. 1 pentru parter, 2 pentru etaj. M sau Esc închide harta
N             Sari peste restul zilei
Esc           Pauză, setări, reîncepe sau ieși
F3            Afișează numărul de cadre pe secundă
```

## UNDE MERGI

• Scările rulante de la atriu leagă zona de mese de parter. Scara fixă se află în partea opusă a atriului. Ieși pe terasă prin magazinul TERASĂ.
• La parter găsești Carusel. Alege produse de pe rândurile din mijloc. Unele rafturi, vitrine și produse de pe rândurile extreme sunt decor. Mobilierul mobil, electronicele, jucăriile și personajele se pot ridica și arunca, chiar dacă nu intră în rucsac.
• Hainele se găsesc pe mesele magazinelor de modă, în magazinele de sport, de accesorii și pe băncile din exterior. La brutărie găsești bagheta, iar la jucării poți găsi ciocanul pufos.
• Ieșirea mare de la capătul parterului dă spre bulevard. Stația și pasajul sunt pe laturi opuse ale intrării. Autobuzul este staționar.

## ECHIPAMENT

Culorile marginilor din rucsac marchează raritățile. Albastru înseamnă rar, mov epic, iar auriu legendar. Poți purta simultan câte un obiect pe cap, pe corp, în spate și pe picioare. Când echipezi o piesă nouă, cea veche rămâne în rucsac.
• Urechi Turbo adaugă 42 de energie maximă. Broscoiul mărește ritmul de atac cu 25%.
• Geaca Matlasă adaugă 40 de viață maximă. Nor cu tunete adaugă 45% daune.
• Rucsacul orbital adaugă 45% forță la aruncare, în limita vitezei fizice.
• Colanții Fulger adaugă 18% viteză. Blugii de forță adaugă 22% daune.
Energia se reface când te oprești din sprint. Gustările cresc capacitatea de bază cu până la 80 de puncte pe rundă. Plasturele XXL reface 65 de viață.

Proiect original, stilizat, inspirat de AFI Brașov. Magazinele sunt fictive, iar clădirea și străzile folosesc proporții adaptate jocului. Modelarea nu reprezintă un releveu la scară. Fereastra de joc pornește implicit la 1920 × 1080. Jocul respectă setările salvate din versiuni anterioare. Profilul Echilibrat folosește antialiasing temporal și reflexii locale. Pentru rezoluție 3D nativă, alege Ridicat. Pe un sistem lent, încearcă Economic.

## Fișiere

- Scena de start este `scenes/Main.tscn`. Harta generată se află în `scenes/Mall.scn`. Godot nu are nevoie de Blender ca să ruleze jocul.
- Modelele Blender, scripturile care le generează și sursele de sunet sunt în `tools`. Scena folosește modelele GLB din `assets`.
- `documentation/Glass` conține capturi din Godot și rezultatele testelor. Detaliile tehnice sunt în `GLASS.md`.
