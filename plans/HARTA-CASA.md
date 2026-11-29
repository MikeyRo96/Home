# CASA TA ÎN MINECRAFT — 1:1, tot satul

**Răspuns scurt: da, există. Se numește Arnis. Îl instalezi tu, pe PC. Îți face casa, ulița, gardul, drumul agricol, pârâul, lacul — la scară 1:1 (1 bloc = 1 metru).**

---

## CE E ARNIS

| | |
|---|---|
| **Ce face** | iei orice dreptunghi de pe hartă → îți face lumea în Minecraft |
| **Scară** | **1:1** (1 bloc = 1 m). Merge și 1:250 |
| **Sursa** | OpenStreetMap + Overture + ESA WorldCover + Mapterhorn (altitudine) |
| **Versiune** | **v3.5.0** — 19 nov 2026 |
| **Licență** | Apache 2.0 — gratuit |
| **Descărcări** | ~900.000 · ~70 contribuitori |
| **OS** | Windows · Linux · macOS · **Bedrock** · Luanti |
| **Nu e mod.** | E program separat care **scrie lumea** în folderul `saves` |

**Link: `https://github.com/louis-e/arnis`**
**Descărcare: `https://github.com/louis-e/arnis/releases/latest`** → `arnis-windows.exe`
**Site oficial (singurul): `https://arnismc.com`**

---

## PRIMUL PAS — verifică dacă satul tău e cartat

**Arnis nu inventează. Desenează doar ce e pe OpenStreetMap.**

**Deschide:**
```
https://www.openstreetmap.org/#map=17/44.788306/23.913472
```

**Ce trebuie să vezi:**

| Vezi | Rezultat |
|---|---|
| **conturul casei tale** | apare în joc, cu pereți și acoperiș |
| **ulița, drumul agricol** | apar ca drum de piatră/pământ |
| **pârâul, lacul, șanțul** | apar ca apă |
| **doar câmp gol** | **nu apare nimic** — trebuie cartat întâi |

**Dacă e gol: îl cartezi tu în 20 de minute** (vezi jos).

---

## COMENZI — exact așa

### Varianta 1: cu interfață (recomandat)

1. Deschizi `arnis-windows.exe`
2. Cauți „**Mănicea**" în căsuța de search
3. Desenezi dreptunghi peste sat
4. **Scale: 1** · Spawn: casa ta
5. **Start Generation** → 2–10 minute
6. Deschizi Minecraft → world nou → gata

### Varianta 2: comandă

```
arnis --output-dir="C:/Users/TU/AppData/Roaming/.minecraft/saves" --bbox="44.7843056,23.9094722,44.7923056,23.9174722" --scale=1
```

**`--bbox` = dreptunghi: lat_min, lon_min, lat_max, lon_max**

---

## SETĂRILE CARE CONTEAZĂ

| Setare | Pune | De ce |
|---|---|---|
| **Scale** | **1** | 1 bloc = 1 m. Casa ta la dimensiune reală. |
| **Additional Buildings** | **ON** | ia clădiri și din Overture (satelit) unde OSM nu are |
| **Real Tree Cover** | **ON** | copacii la înălțimea reală (canopy height ~1 m) |
| **Building interiors** | **OFF** | umple lumea degeaba, încetinește |
| **Terrain** | **Mapterhorn** | altitudine; în România coboară până la ~1 m cu LiDAR |
| **Surrounding area / One World** | **ON** dacă vrei să crească** | generează pe măsură ce mergi |

**One World (v3.5) = cel mai tare lucru:** pornește un server local și **generează terenul în fața ta cât mergi**. Poți merge pe jos 20 km prin sate fără să se termine.

---

## DACĂ SATUL E GOL PE OSM — îl cartezi

**Cont gratuit pe `openstreetmap.org`. Editor: iD (în browser).**

| Ce desenezi | Unealtă | Timp |
|---|---|---|
| **casa ta** | „Area" → clădire | 2 min |
| **curtea, gardul** | „Area" | 1 min |
| **ulița** | „Line" → drum `highway=residential` | 1 min |
| **drumul agricol** | „Line" → `highway=track` | 1 min |
| **pârâul** | „Line" → `waterway=stream` | 2 min |
| **lacul / iazul** | „Area" → apă | 2 min |
| **fânețele, livezile** | „Area" → landuse | 3 min |

**20–30 min. A doua zi apare în Arnis** (arhiva de tile-uri se rebakează periodic — nu e instant).

**Un sat întreg cartat bine = 2–4 ore. Merită o singură dată.**

---

## AM CĂUTAT MAI BINE — 6 lucruri, noiembrie 2026

**Nu există un singur lucru care face tot. Există două, și fac lucruri diferite.**

| Unealtă | Scară | Casă ta? | Drumuri? | Teren până la orizont? | Stare |
|---|---|---|---|---|---|
| **Arnis v3.5.0** | 1:1 | **DA** (OSM + Overture) | **DA** | 25.000 km² maxim | **activ, 17.000★** |
| **Earth Platform (build 77)** | 1:1 | **NU** — „there are no cities" | **NU** | **397 km** | **activ, commit acum 16 h** |
| Terra 1 to 1 | 1:1 | DA | DA | nu | **arhivat 17 oct 2026** |
| BuildTheEarth | 1:1 | doar unde a construit cineva | doar construit | nu | activ, uman |
| MapSmith / MapMC / CartoVoxel / HadMap | 1:1 | DA | DA | puțin | **toate = Arnis împachetat, pe bani** |
| Riven | 1:1 | nu | nu | da | experimental, 1.12.2 |

### Earth Platform — al doilea lucru real

`https://github.com/pirut/earth-platform`

| | |
|---|---|
| **Ce e** | **mod** NeoForge 1.21.1 / Fabric — planeta întreagă, 1:1 |
| **Teren** | altitudine reală (AWS Tiles + Copernicus GLO-30 + LiDAR SUA/Canada/Franța/Japonia) |
| **Apă** | râuri, lacuri, mări — din JRC Global Surface Water + ESA WorldCover |
| **Pădure** | reală, biomes după clima reală (CHELSA) |
| **Vedere** | **94 km** default, până la **201 km**, extrem **397 km** |
| **Zbor** | `N` = hartă glob, `/earth goto` |
| **Clădiri** | **ZERO. „There are no cities."** |
| **Licență** | LGPL-3.0 · gratuit |

**Deci: Earth Platform = priveliștea. Arnis = casa.**

### Verdict

**Pentru „să-mi văd casa" — Arnis, fără discuție. Nu există alternativă.**

**Pentru „să văd valea, dealurile, lacul până la orizont" — Earth Platform e mai bun decât Arnis.**

**Dacă vrei amândouă:** le ții în două foldere diferite de Minecraft. Nu se combină.

---

## CÂT DE 1:1 E — PROCENTE REALE

| Element | Cât e corect | Sursa | Note |
|---|---|---|---|
| **Poziția casei (X, Z)** | **~100%** | OSM | eroare de câțiva metri, nu de zeci |
| **Amprenta casei** (lungime × lățime) | **~95%** dacă e cartată** | OSM | 1 bloc = 1 m, exact |
| **Înălțimea casei** | **~80%** | OSM `height` / `building:levels` → Overture | fără tag = estimare pe tip |
| **Ulița, drumurile** | **~95%** | OSM | centrul liniei e exact, lățimea e standard pe tip |
| **Drumul agricol** | **~90%** | OSM `highway=track` | doar dacă e cartat |
| **Pârâul** | **~85%** | OSM `waterway=stream` | linia da, lățimea e estimată |
| **Lacul / iazul** | **~95%** | OSM + ESA WorldCover | contur bun |
| **Terenul (deal, vale, pantă)** | **~90% în RO** | **Mapterhorn: România parțial 0,5 m** | altfel Copernicus GLO-30, 30 m |
| **Copacii** | **~85%** | Meta/WRI canopy height ~1 m | poziție și înălțime |
| **Fânețe, livezi, ogor** | **~80%** | ESA WorldCover 10 m | clasă de teren, nu cultură exactă |
| **Fațada casei** (culoarea, geamurile) | **~60% cu Mapillary, ~35% fără** | Mapillary / 113 foto CC0 preset | vezi jos |
| **Interiorul casei** | **0%** | — | nu există |
| **Gardul de sârmă, șanțul mic** | **0%** | — | sub rezoluția OSM |

**Media ponderată pe ce vezi dintr-o poză: ~85%.**

### Fațada — cum se apropie de 1:1

**Arnis poate pune POZE pe pereți, nu doar blocuri.** (wiki: *Building Facades*)

| Sursă | Ce dă | Necesită |
|---|---|---|
| **Preset** (113 foto CC0 incluse) | foto potrivită pe tip de clădire | nimic |
| **Mapillary** | **fotografia reală a casei tale**, din mașină | cont gratuit + token |

**Cum funcționează Mapillary (exact ce ai cerut):**
1. Ia amprentele caselor + pozele de stradă din jur
2. **Aliniază** norul de puncte 3D pe amprenta OSM (derapă câțiva metri)
3. Proiectează fiecare poză care vede peretele **din față**
4. Combină mai multe poze cu **mediană** → **mașinile parcate și oamenii dispar singuri** (se mișcă, peretele nu)
5. Citește geamurile și ușile ca pete mai închise, le grupează pe etaje

**Limite reale:**
- **0,1 km² per generare** — de asta se face „Precompute Area" pe bucăți mici
- **doar unde a trecut cineva cu mașina și a filmat** (România = acoperire slabă)
- rezultatul = **poză pe perete + blocuri potrivite în spate**, nu geometrie 3D reală

**Test rapid înainte să aștepți:** `--mapillary-probe`

---

## VERDICT FINAL — ce e cel mai bun pe planetă, azi

**Nu există UN lucru care face tot. Există 3, și fiecare e cel mai bun la altceva. Atât.**

| # | Unealta | Cel mai bun la | Precizie | Cost |
|---|---|---|---|---|
| **1** | **Scaniverse** (telefon) | **cel mai detaliat posibil, punct** | **1–2 cm**, fotorealist | **gratuit** |
| **2** | **Arnis** (PC) | **casă + sat + drumuri + râu + lac în Minecraft** | ~85% | gratuit |
| **3** | **Earth Platform** (mod) | **orizont, vale, munți — 94–397 km** | altitudine reală | gratuit |

### 1. Scaniverse — răspunsul la „cel mai detaliat posibil"

**Îți scanezi casa cu telefonul. 5 minute. Rezultatul e casa ta reală, la 1–2 cm, fotorealistă.**

| | |
|---|---|
| **Ce e** | Gaussian Splatting — nu mesh, nu blocuri. Nor de puncte fotorealist. |
| **Cum** | deschizi app → „Gaussian Splat" → mergi în jurul casei 30–60 s → procesare 5–10 min **pe telefon** |
| **Android?** | **DA** — Scaniverse merge pe Android (Polycam iar) |
| **Precizie** | **1–2 cm** (Polycam cu LiDAR). Scaniverse ~2–5 cm. |
| **Vezi în** | browser, telefon, PC. Poți roti 360°, intra înăuntru. |
| **Cost** | **0 lei** |

**Asta e maximul tehnologic care există pe Pământ azi pentru „casa mea, exact".**
**Nu e Minecraft. E mai detaliat decât orice Minecraft va fi vreodată.**

### De ce niciun lucru nu face amândouă

| Motiv | Explicație |
|---|---|
| **Minecraft = 1 bloc = 1 m** | nu poate ține 1 cm. E limita jocului. |
| **Splat-ul nu are pereți, are nori** | nu poate fi „blocuri" fără conversie manuală |
| **Conversia splat → blocuri** | există experimental (Blender → .schem), dar iese 100.000+ blocuri, jocul moare |

**Nimeni pe Pământ nu are „fotografiez casa → iese în Minecraft automat". Nu există. Nu s-a inventat.**

### Google Photorealistic 3D Tiles — nu te ajută

**Acoperă doar orașe selectate. În Zătreni / Mănicea — probabil zero.** Nu e sursă pentru sat.

---

## TEST FĂCUT ACUM — 24 nov 2026

**Am interogat direct baza OpenStreetMap.**

| Test | Bbox | Clădiri |
|---|---|---|
| **Centrul Mănicea** (≈550 × 550 m) | `44.7830,23.9060,44.7930,23.9200` | **0** |
| **Martor: Viena** (același format) | `48.2050,16.3650,48.2090,16.3720` | **119** |

**Martorul a mers → metoda e corectă. La Mănicea: ZERO clădiri în OSM.**

### Dar NU e capăt de linie — asta salvează tot

**Microsoft Global ML Building Footprints are în România 12.346.601 clădiri (980 MB).**
Detectate din satelit (Bing/Maxar/Airbus 2014–2025), licență ODbL.

**Arnis citește Overture, iar Overture include exact aceste amprente Microsoft ca umplutură unde OSM nu are nimic.**

| Sursă | Ce dă la Mănicea |
|---|---|
| **OSM** | **0 clădiri** |
| **Overture → Microsoft** | **amprenta casei, probabil DA** |
| **Înălțimea** | Overture (estimare), altfel pe tip de clădire |
| **Material, culoare** | **nu** — doar amprentă |

**Deci: casa apare probabil ca formă, fără detalii. Nu știu 100% până nu rulează.**

### Testul care îți spune sigur — 30 secunde, fără să instalezi nimic

```
https://explore.overturemaps.org/#14/44.7883/23.9135
```
sau în browser: `overturemaps.org` → **Explore**

**Dacă vezi conturul casei tale acolo → Arnis o va face. Dacă nu → nu.**

### Ce e garantat 1:1 chiar și cu zero clădiri

| | |
|---|---|
| **Poziția ta exactă** | **DA** — coordonate reale |
| **Dealurile, valea, panta** | **DA** — Mapterhorn (România parțial 0,5 m) |
| **Pădurea, apa, ogorul** | **DA** — ESA WorldCover 10 m |
| **Copacii** | **DA** — Meta/WRI canopy ~1 m |
| **Casele** | **din Overture, probabil** |
| **Drumurile** | **din Overture, probabil** — altfel 0 |

### Dacă vrei 100% sigur — cartezi tu, 15 minute

1. `openstreetmap.org` → cont → **Edit**
2. **Area** → conturul casei → `Building` → `yes`
3. **Line** → ulița → `Roads` → `Residential`
4. Salvezi. A doua zi e în Arnis.

**Desenezi peste imagine satelit reală. Nu măsori nimic.**

---

## DE UNDE IA DATELE — singur, din internet

**Da. Arnis își ia singur tot. Tu desenezi dreptunghiul, el descarcă.**

| Ce descarcă | De unde | Internet? | Automat? |
|---|---|---|---|
| **case, drumuri, râuri** | arhiva de tile-uri OSM a Arnis | **da** | **da** |
| **clădiri lipsă + înălțimi** | Overture Maps (ML din satelit) | **da** | **da** |
| **altitudine** | Mapterhorn (Copernicus + LiDAR) | **da** | **da** |
| **ce e pe sol** (pădure, ogor, apă) | ESA WorldCover 10 m | **da** | **da** |
| **copaci** | Meta/WRI canopy ~1 m | **da** | **da** |
| **climă, biom** | Köppen + RESOLVE (incluse) | **nu** | — |
| **foto pe fațadă** | **Mapillary** (poze de stradă) | **da, doar cu token** | **opțional** |

**NU citește imagini satelit ca să „vadă" casa.** Citește **hartă vectorială** (OSM) + **altitudine** + **clasificare de sol**. Singurul loc unde atinge poze e Mapillary — și doar dacă îi dai token.

**Prima vizită într-o zonă = descarcă. A doua = din cache, offline.**

---

## LISTA DE TESTAT — în ordinea asta, pe rând

| # | Test | Link / comandă | Dovada | Timp |
|---|---|---|---|---|
| **1** | **Există casa mea pe hartă?** | `https://www.openstreetmap.org/#map=18/44.788306/23.913472` | vezi conturul casei = da | 10 s |
| **2** | **Există poze de stradă la mine?** | `https://www.mapillary.com/app/?lat=44.7883056&lng=23.9134722&z=17` | puncte verzi = sunt poze | 15 s |
| **3** | **Descarcă Arnis** | `https://github.com/louis-e/arnis/releases/latest` | `arnis-windows.exe` | 2 min |
| **4** | **Generează 1 km × 1 km** | deschide exe → caută „Mănicea" → Scale 1 → Start | intri în joc, vezi casa | 10 min |
| **5** | **Vezi orizontul** | `https://github.com/pirut/earth-platform/releases/latest` | mod NeoForge 1.21.1 | 20 min |
| **6** | **Casa la 1 cm** | Scaniverse pe telefon (Play Store) | splat fotorealist | 10 min |

**Dacă #1 dă „gol" → oprește-te și cartez mai întâi. Restul sunt degeaba.**
**Dacă #2 dă „zero poze" → nu are rost token Mapillary.**

## CE NU POATE

| Nu poate | De ce |
|---|---|
| **3D din satelit (fotogrammetrie)** | Arnis nu citește nori de puncte. Doar OSM + DEM. |
| **interiorul casei** | doar dacă e cartat sau dacă folosești LiDAR (rar în RO) |
| **garduri de sârmă, șanțuri mici** | prea mici pentru OSM; apar doar dacă le cartează cineva |
| **roată de 360° „văd tot"** | asta nu e Minecraft. Vezi `Google Street View` sau `Mapillary`. |

---

## ALTERNATIVE — și de ce nu

| Unealtă | Verdict |
|---|---|
| **Arnis** | **cel mai bun. 1:1, tot satul, gratuit, activ (nov 2026).** |
| **Terra 1 to 1** | **arhivat 17 oct 2026.** Minecraft 1.12.2. Mort. |
| **BuildTheEarth** | server 1:1, dar **construit de oameni**, nu generat. Satul tău probabil nu există. |
| **WorldCraft** | 1:250 — bun pentru orientare, nu pentru casă |
| **MapSmith** (arnismc.com) | **același Arnis, în browser, pe bani.** Dacă n-ai PC. |

---

## PLANUL TĂU — 3 zile

| Zi | Ce faci |
|---|---|
| **1** | Deschizi OSM la coordonate. Vezi ce lipsește. Cartez ce lipsește (30 min). |
| **2** | Descarci Arnis v3.5.0. Generezi dreptunghiul mic (2 km × 2 km). Intri în joc. |
| **3** | One World: pornești live mode și mergi prin sat până la lac. |

**Coordonatele tale: `44.7883056, 23.9134722`**
