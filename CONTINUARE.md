# Prompt de continuare pentru agentul următor

Copiază textul de mai jos și dă-l agentului care preia proiectul.

---

Lucrezi la **Escape AFI**, un joc făcut în Godot 4.7. Ramura este `visual/afi-glasshouse`. Utilizatorul scrie în română, așa că răspunde-i în română. Nu crea ramuri noi. Fă commit doar când ți se cere.

## Reguli permanente ale utilizatorului

- Tot ce adaugi sau schimbi în joc trebuie să fie un asset. Ia-l de pe net dacă găsești ceva bun. Altfel generează-l în Tripo, **mereu pornind de la o imagine de referință generată**, nu din text.
- Asseturile nu au text pe ele. Culorile sunt saturate, iar stilul este cartoon și finisat.
- Personajele sunt **chibi masive**, ca jucăriile din pozele de referință, nu realiste. Rig-ul este o singură piele închisă: trunchiul, capul și mâinile sunt rigide, iar îmbinările se îndoaie doar pe partea membrului. Oasele nu se scalează. Codul este în `tools/chibi_rig.py` și `scripts/puppet.gd`.
- Fronturile magazinelor rămân cele originale, cu pilaștri și sticlă. Numele magazinului stă direct pe perete, fără bandă albastră.
- FPS-ul pe PC-uri slabe este prioritar. Utilizatorul vede mai puțin decât raportează testele. Măsoară în mișcare cu `--motion`.
- Distanța de vizibilitate e legată de presetul grafic: Economic, Echilibrat sau Ridicat, unde Ridicat vede cel mai departe. Codul este în `main.gd`, în `view_distance()`.
- Gresia este gălbuie, iar scaunele, mesele și obiectele mici sunt mari.

## Ce s-a făcut în ultima sesiune (commit 672941b)

Layout-ul nou e cerut de utilizator. Coordonatele de plan din `scripts/mall.gd`:

| Axă | Ce înseamnă |
| --- | --- |
| X | Merge de la vest (terasă și zona de odihnă) spre est (intrare). |
| Z | Lățimea mall-ului. |
| Y | Parterul e la −6,4, etajul la 0. |

- **`BLOCKS` în `mall.gd`.** Sunt blocuri de magazine în mijlocul culoarului. La parter au magazine în care intri. La etaj sunt un volum închis cu vitrine luminate (`closed_block`).
  - **A** (x 14–38) înlocuiește vechiul atrium.
  - **B** (x 72–92) umple golul de la intrare și continuă insula Galeria.
  - **E** (x −15–1) e doar la parter, în esplanadă, cu culoare laterale spre Carusel.
- **Scări rulante.** Merg pe lățimea mall-ului, prin mijlocul blocurilor A și B. Au panta mai mare (`RUN=9.2`) și o gaură în tavan doar cât scara, cu balustradă. Treptele sunt din aluminiu canelat, iar fustele din oțel periat. Texturile sunt în `assets/glaze/tread*.png` și `brushed.png`, iar materialele în `atrium.gd`. Scările vechi și tubul roz „AFI” au fost scoase.
- **Carusel (parodie Carrefour).** E o sală nouă sub Terasa Tâmpa, în `hyper_annex()`, în spatele zonei de odihnă. Are un portal lat în peretele de sticlă vestic, la parter.
- **Zarva (parodie Zara).** Ocupă două etaje la capătul de est al laturii de sud, cu o scară rulantă interioară. Vezi `flagship` și `clear_zone` în `room()`.
- **Numele magazinelor.** În `stores.gd`, `THEMES` conține parodii haioase după chiriașii reali de pe afibrasov.ro. Exemple: ALTCEVA, NAIBA, ADIDAȘI, MANGĂ, MĂC DONALD, KURCAN FRIT, GHICI, CE-CE-CE și SVARO-VIȘ.
- **Hartă și misiune.** Harta din `directory.gd` este actualizată. La fel și verificarea misiunii Carusel din `shift.gd`, fațadele din `outdoor.gd` și literele din `boulevard.gd`.
- **Obiecte și setări.**
  - Scaunele și mesele sunt mai mari (`GROW` în `collection.gd`).
  - Obiectele mici sunt mai mari (în `market.movable`).
  - Fiecare magazin are mai multe rafturi cu marfă care se poate lua (`stores.stock`).
  - Opțiunea separată de distanță vizuală a fost scoasă din meniu.
- **Mers chibi.** Pașii, brațele și răsucirea sunt mai mici (`puppet.gd`), pentru că personajul se deforma la mers.
- **Testul vizual.** `tests/visual.gd` are flagul `--layout`, care face capturi ale zonelor noi.

## Unde am rămas și ce mai e de făcut

1. **Reconstruiește și verifică.** Rulează `godot --path . -s res://tests/build_room.gd`, apoi `godot --path . --resolution 1920x1080 -- --visual --quick --layout` și apoi `-- --motion`. Ultima reconstrucție completă a fost oprită înainte de capturi. Coloanele atriumului au fost mutate la x 19,5 și 32,5, iar placarea blocurilor folosește acum `T_WallSlats`. Ambele schimbări nu au fost verificate vizual.
2. **Verifică mersul.** Uită-te din nou la personaj din spate și din lateral cu `tests/avatars.gd -- out.png run side shot=30`. Utilizatorul a spus că încă se deformează la mers.
3. **Mai multe obiecte interactive.** Utilizatorul vrea mai multe și mai mari. Generează cu Tripo, din referințe, asseturile care lipsesc.
4. **Scări frumoase.** Ia în calcul o scară rulantă generată în Tripo din referință, ca înlocuitor pentru geometria procedurală.
5. **Polish general.** Ecranul principal, lumini și umbre individuale, discuții cu NPC-ii, fără text pe asseturi.
6. **Verificări de joc.**
   - Navigarea mulțimii prin blocurile noi și spre Carusel. Navmesh-ul se regenerează la `build_room`.
   - Puncte de spawn sau camere de test care cad în interiorul blocurilor noi. Câteva vederi din `visual.gd`, de exemplu „Atrium”, privesc acum direct într-un perete.

## Comenzi utile

| Ce faci | Comanda |
| --- | --- |
| Import | `godot --headless --path . --import` |
| Verificare de sintaxă | `godot --headless --path . --check-only -s res://scripts/X.gd` |
| Pipeline-ul chibi | Tripo, apoi `npx @gltf-transform/cli@4 dequantize`, apoi `python tools/chibi_rig.py in.glb Stem 1.55` |
| Instalare obiect Tripo | `python tools/tripo_install.py raw.glb Stem 512`, apoi `python tools/tripo_map.py` |
