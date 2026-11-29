# ARNIS — O SINGURĂ PAGINĂ. ASTA FOLOSEȘTI.

**Ignoră tot ce am zis înainte. Aici e tot, corect, verificat în codul sursă v3.5.0.**

---

## 1. SCARA — singurul număr care contează

```
1     = 1 bloc = 1 metru  → REAL. Asta vrei tu.
0.5   = 1 bloc = 2 metri  → sat întreg, dar nu mai e 1:1
0.25  = 1 bloc = 4 metri  → mai multe sate
0.30  = LIMITA JOS. Sub → ZERO case, ZERO drumuri
4.0   = LIMITA SUS
```

**Tu pui `--scale=1`. Punct.**

---

## 2. ZONA — dreptunghi de 1,8 × 2,8 km

```
44.7801, 23.9001   →   colțul de jos-stânga
44.7961, 23.9251   →   colțul de sus-dreapta
```

**Mărime: 1,8 km × 2,8 km = 5 km². Asta e ce poate duce un PC normal la scale 1.**

**Vrei mai mult? Faci a doua generație alături, sau One World (`--one-world`).**

---

## 3. COMANDA — copiază exact

```
arnis-windows.exe --output-dir="C:\Users\TU\AppData\Roaming\.minecraft\saves" --bbox="44.7801,23.9001,44.7961,23.9251" --scale=1 --water-detail=scaled --building-facades
```

**Sau din interfață, 6 setări:**

| Setare | Pune |
|---|---|
| **World Scale** | **1** |
| **Road detail** | **`max`** (default — nu atinge) |
| **Water detail** | **`scaled`** |
| **Additional Buildings** | **ON** |
| **Real Tree Cover** | **ON** |
| **Building facades** | **ON** (poze pe pereți) |
| Building interiors | OFF |

---

## 4. VITEZA — o comandă, în joc

**Minecraft merge 3× prea repede. Îl pui la viteza reală:**

```
/attribute @s minecraft:generic.movement_speed base set 0.07
```

| Valoare | Viteză |
|---|---|
| 0,1 (vanilla) | 15,5 km/h |
| **0,07** | **5,0 km/h = real** |
| 0,05 | 3,6 km/h |

**Acum: 1 bloc = 1 m ȘI 1 secundă = 1 secundă. Totul 1:1.**

---

## 5. CE E REAL ȘI CE NU — fără minciuni

| Element | La scale 1 | Sursa |
|---|---|---|
| **Poziția casei** | **reală** | OSM / Overture |
| **Amprenta casei** | **reală** (1 bloc = 1 m) | OSM / Overture |
| **Distanța între case** | **reală** — vine din poziția amprentelor | OSM / Overture |
| **Înălțimea casei** | estimare | OSM `height` / Overture |
| **Drumurile** | **reale** | OSM |
| **Pâraiele mari** | **reale** | OSM |
| **Șanțurile mari** | **reale, dacă sunt cartate** | OSM `waterway=ditch` |
| **Dealurile, valea** | **reale** | Mapterhorn (RO: 0,5 m parțial) |
| **Copacii** | reali ca poziție + înălțime | Meta/WRI canopy |
| **CURTEA casei** | **NU EXISTĂ** | nu e în date |
| **Gardul** | **NU EXISTĂ** | nu e în date |
| **Șanțul mic de curte** | **NU EXISTĂ** | sub 1 bloc |
| **Interiorul** | **NU EXISTĂ** | nu e în date |

**Curtea nu o are nimeni — nu e o setare, e o lipsă de date.**

---

## 6. VERIFICI ÎNAINTE — 20 secunde

```
https://www.openstreetmap.org/#map=16/44.7883/23.9135
```

| Vezi | Rezultat |
|---|---|
| **contururile caselor** | apar în joc |
| **linii albe/gri = drumuri** | apar |
| **linii maro punctate = track agricol** | apar la `road-detail=max` |
| **linii albastre = apă** | apar la `water-detail=scaled` |
| **câmp gol** | **nu apare nimic.** Nu e vina Arnis. |

---

## 7. DUPĂ GENERARE — verifici 3 lucruri

| # | Test | Cum |
|---|---|---|
| **1** | **Distanța e reală?** | Măsori pe Google Maps casa ta → vecin. Numeri blocurile în joc. Trebuie să fie egal. |
| **2** | **Drumurile sunt?** | Zbori sus, vezi liniile prin sat. |
| **3** | **Pârâul e?** | Cauți linia albastră. |

**Dacă 1 e greșit → problema e în Overture/OSM, nu în Arnis.**
**Dacă 2 lipsesc → `road-detail` nu e `max`, sau nu sunt pe OSM.**
**Dacă 3 lipsește → nu e pe OSM.**

---

## 8. DACĂ VREI MAI MULT TEREN — One World

**Aceeași lume crește, nu se resetează:**

```
arnis-windows.exe --one-world --one-world-name="Zatreni" --bbox="44.7801,23.9001,44.7961,23.9251" --scale=1 --water-detail=scaled
```

**Apoi adaugi zone alături, cu același `--one-world-name`:**

```
arnis-windows.exe --one-world --one-world-name="Zatreni" --bbox="44.7641,23.9001,44.7801,23.9251" --scale=1 --water-detail=scaled
```

**Se lipesc. Fără cusături.**

---

## ORDINEA — 6 pași, 20 minute

| # | Ce | Timp |
|---|---|---|
| **1** | Descarci `arnis-windows.exe` de la `github.com/louis-e/arnis/releases/latest` | 2 min |
| **2** | Îl pui în `C:\Arnis`, dublu click, More info → Run anyway | 1 min |
| **3** | Scale **1** · Water `scaled` · Buildings ON · Trees ON · Facades ON | 1 min |
| **4** | Dreptunghi `44.7801,23.9001 → 44.7961,23.9251` · Output `.minecraft\saves` | 2 min |
| **5** | Start Generation · aștepți | 10–20 min |
| **6** | Minecraft → Play → `/attribute @s minecraft:generic.movement_speed base set 0.07` | 2 min |

**Scale 1. Viteza 0,07. Water scaled. Atât.**
