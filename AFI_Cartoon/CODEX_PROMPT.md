Lucrezi pe jocul meu Godot 4.7 „Escape AFI”. Am atașat mood photo-ul: un mall stilizat cartoon/toy (stil Roblox/Pixar), cu cupolă de sticlă, galerii pe două niveluri, magazine cu firme luminoase, food court, supermarket, terasă cu munți în fundal, HUD cu misiuni („Fumează în mall”, „Fură un televizor”, „Vandalizează un afiș”).

PROIECTE
- Jocul principal (aici lucrezi): C:/Users/boghi/Documents/Codex/2026-12-12/new-chat-5/EscapeAFI
- Proiect de referință (doar citești, nu modifici): <CALEA CĂTRE AFI_Cartoon>
  Godot: C:/Users/boghi/Desktop/Godot_v4.7-stable_win64.exe

OBIECTIV
Construiește harta jocului principal, adică mall-ul AFI în stil cartoon, la un nivel vizual MAI BUN decât proiectul de referință. Referința îți arată direcția și tehnicile care merg. Nu e un plafon și nu trebuie copiată 1:1. Vreau grafică cartoon la maximum: polish vizual foarte mare, contrast puternic, culori saturate, formă și lumină care „sar” din ecran, cât mai aproape de mood photo sau mai bine.

PASUL 1: ANALIZEAZĂ REFERINȚA (înainte să scrii cod)
Citește README.md, tools/build_mall.gd, tools/mesh_kit.gd, scripts/fly_camera.gd, project.godot, texturile din textures/ și capturile din shots/. Notează ce funcționează și ce e slab. Lucruri deja descoperite acolo:
- Mesh-uri procedurale cu muchii rotunjite (rounded_box). Muchiile rotunjite fac jumătate din look-ul „toy”.
- Texturi tileable aplicate triplanar în coordonate world (uv1_world_triplanar), deci fără UV-uri manuale. Importul lor: mipmaps on, VRAM compressed, normal_map=1 pentru *_normal.
- Environment: SDFGI, SSR, SSAO, glow, ceață ușoară, ACES, saturație 1.12. SSIL e oprit pentru că dubla SDFGI.
- Performanță: frunzișul e batch-uit în MultiMesh pe material. Obiectele din zonele unde nu bate soarele nu au cast_shadow.
- Capcane: MultiMesh generat procedural se salvează gol dacă rulezi Godot cu --headless. Godot folosește winding clockwise pentru fețele din față.
- Verificare vizuală: Movie Maker (--write-movie + --fixed-fps, apoi ultimul frame). FPS: argumentul --bench din fly_camera.gd.
Slăbiciuni pe care trebuie să le depășești: vegetație din sfere simple, magazine cu interioare goale, fără animații, fără oameni/NPC, contrast moderat, exteriorul clădirii plat, munții niște blob-uri, fără coliziuni și gameplay.

PASUL 2: ANALIZEAZĂ JOCUL PRINCIPAL
Înțelege structura: scena principală, harta actuală, playerul (controller, scară și înălțime, camera third-person), sistemul de misiuni/HUD, NPC-urile, inputul, autoload-urile. Stabilește ce are nevoie harta pentru gameplay:
- zone de fumat
- un magazin de electronice cu televizoare care pot fi furate
- afișe care pot fi vandalizate
- food court
- supermarket
- magazin de haine
- arcade
- terasă
- ruta de evadare
Prezintă-mi un plan scurt (ce construiești, ce reutilizezi din referință, ce schimbi în jocul existent) înainte de modificări mari.

PASUL 3: CONSTRUIEȘTE HARTA ÎN JOCUL PRINCIPAL
- Dacă proiectul e repo git, lucrează pe un branch nou. Altfel fă backup la harta actuală. Nu șterge conținut existent fără să mă întrebi.
- Scara trebuie să se potrivească playerului existent. Coliziuni (StaticBody3D) pe pardoseli, pereți, mobilier, scări rulante. NavigationRegion3D/navmesh pentru NPC-uri. Interioarele magazinelor trebuie să fie accesibile.
- Integrează punctele de gameplay ca noduri/grupuri clare (de ex. „stealable_tv”, „vandal_poster”, „smoke_spot”), ușor de legat de sistemul de misiuni.
- Folosește nume de magazine parodie/fictive, nu mărci reale (fără logo McDonald's, Apple, Zara, Carrefour etc.). Păstrează textele în română.

ȚINTA VIZUALĂ: mai mult decât referința
- Shader toon propriu pentru tot ce e cartoon: lumină în benzi moi (ramp), rim light, highlight-uri specular stilizate, umbre colorate (nu gri). Evaluează și outline-uri (inverted hull sau edge detection în post-process). Păstrează-le doar dacă arată mai bine față de mood photo.
- Contrast puternic și color grading: tonemap (AgX sau ACES), contrast, saturație, eventual un LUT. Umbre de contact puternice (SSAO) pentru look-ul „jucărie”.
- Lumină: raze de soare prin cupolă (volumetric fog local în atrium), firme și LED-uri cu glow, reflexii frumoase pe podeaua lucioasă (ReflectionProbe + SSR).
- Vegetație cartoon reală: coroane pufoase (mesh-uri cluster sau billboard-uri de frunze cu shader), legănare în vânt din vertex shader, flori, iarbă stilizată pe terasă și afară.
- Viață și mișcare: apă animată în bazin, ecran LED animat, trepte de scară rulantă care se mișcă, steaguri sau bannere, eventual NPC-uri simple stilizate care se plimbă.
- Detalii care contează: magazine cu interioare pline (rafturi, produse, manechine, televizoare), postere, decaluri pe podea (săgeți, logo-uri), bănci, coșuri de gunoi, ghivece, semnalistică, exterior de clădire cu fațadă, parcare/alee, munți stilizați (Tâmpa) cu păduri, cer cu nori cartoon.
- Totul cu muchii rotunjite și proporții „toy”, ca în mood photo.

PERFORMANȚĂ (obligatoriu)
Țintă: minimum 60 FPS la 1080p pe GTX 1660 SUPER, cu toate efectele active.
- Folosește MultiMesh pentru elementele repetate, OccluderInstance3D (occlusion culling) pentru interioare, LOD/visibility range pentru exterior și umbre doar unde contează.
- Adaugă o setare de calitate (Low/High) care oprește efectele scumpe (SDFGI, volumetric fog, SSR).
- Măsoară și raportează FPS-ul pe mai multe unghiuri.

VERIFICARE: nu te opri la primul rezultat acceptabil
- Fă capturi reale (Movie Maker) din cel puțin 5 unghiuri fixe: atrium ca în mood photo, food court, galeria de la etaj, un interior de magazin, terasa/exteriorul.
- Compară fiecare captură critic cu mood photo-ul și cu capturile din referință. Notează ce arată mai slab și iterează de mai multe ori până când e clar peste referință.
- Verifică log-ul să nu aibă erori sau warning-uri noi. Rulează jocul și testează că playerul se mișcă, coliziunile funcționează și misiunile pot fi completate pe harta nouă.

LIVRABIL
La final: ce ai construit și schimbat (fișiere, scene), capturile finale comparate cu referința, FPS-ul măsurat, cum editez sau extind harta și ce a rămas de făcut. Răspunde-mi în română.
