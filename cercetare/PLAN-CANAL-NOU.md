# Dacă aș începe un canal nou — ce aș testa și cum

**Bazat pe tot ce am găsit în cercetare.** Fără „fii consistent". Doar ce se poate măsura.

---

# PARTEA 0 — 5 CONCLUZII DIN TOT CE AM CITIT

Înainte de plan, atât am învățat:

### 1. Aproape tot ce crede lumea e corelație, nu cauză
Tu ai văzut 3k → 10M cu bifa debifată. Tipul cu 90k a văzut la fel. **Dar tipul cu 50k a văzut 21 views cu bifa debifată.** Nimeni nu izolează variabila.

### 2. Eșantionul mic minte, și YouTube o spune
> „Video-urile cu **sub 100 views variază mult mai mult**." — YouTube, pagina de performanță

Subliniat de YouTube însuși. Un video nu e dovadă, e întâmplare.

### 3. YouTube **experimentează pe canalul tău**
Confirmat de Content Liaison. Impresiile care sar de la 5.000 la 500 **nu sunt pedeapsă, sunt experiment**. Asta înseamnă că **zgomotul e în sistem**, nu în tine.

### 4. Testul A/B oficial nu măsoară ce crezi
Asta e cel mai important și aproape nimeni nu știe (detalii în Partea 2.3).

### 5. Mare parte din „descoperiri" sunt efecte mici
Bifa de notificare mută **~2%** din views. Tags — zero în recomandări. Unghiul care mută acul e **thumbnail-ul și subiectul**.

---

# PARTEA 1 — CE AȘ TESTA (ordonat după mărimea efectului)

**Regula:** testezi întâi ce poate muta cifrele mult. Restul e pierdere de timp pe un canal mic.

## 🔴 EFECT MARE — testează astea primele

| # | Ipoteza | De ce |
|---|---|---|
**1** | **Conceptul de thumbnail** (față vs obiect vs text mare) | CTR-ul e poarta. Fără click, nimic nu contează |
**2** | **Subiectul / nișa** | Cel mai mare efect din toate. Un subiect cerut bate orice optimizare |
**3** | **Primul 30 secunde / hook-ul** | `55% din vieweri pleacă în primele 60 secunde` (raport 2025) |
**4** | **Titlul: promisiune concretă vs vagă** | „Am testat X" vs „X e bun?" |

## 🟡 EFECT MEDIU — testează după ce ai volum

| # | Ipoteza | Notă |
|---|---|---|
**5** | **Lungimea** (6 / 12 / 20 min) | Depinde de nișă. Vezi fișierul `LUNGIME-VIDEO.md` |
**6** | **Bifa de notificare** | Efect raportat mare de unii, zero de alții |
**7** | **Ora publicării** | Contează doar pentru primele 2–3 ore |
**8** | **Thumbnail: față umană vs fără** | Mr. Beast: gura închisă a bătut gura deschisă |

## ⚪ EFECT MIC SAU ZERO — nu pierde timp

| # | Ipoteza | Verdict |
|---|---|---|
**9** | Tags / hashtags | **Zero în recomandări.** Doar ortografie |
**10** | Descrierea | Doar pentru căutare |
**11** | Frecvența de upload | YouTube: „**zero corelație**" |
**12** | „Unlisted → public reset" | **Infirmat de toți** |
**13** | Setările de canal | Nu afectează distribuția |

---

# PARTEA 2 — CUM AȘ TESTA

## 2.1 Regula fundamentală: o singură variabilă

**Dacă schimbi 2 lucruri și cifrele urcă, nu știi care a fost.**

Exemplu real din cercetare: clientul din finance a tăiat 25→12 min **și** a scos explicațiile repetitive. A schimbat **două** lucruri. Rezultatul (retention 19%→38%) nu spune care a contat.

## 2.2 Mărimea eșantionului — de ce 90% din teste sunt false

**Regula minimă:** **1.000–5.000 impresii per variantă** (asta o spune YouTube pentru propriul tool).

**Ce înseamnă pentru un canal nou:**

| Impresii/video | Poți testa? |
|---|---|
**Sub 500** | ❌ **Nimic.** Doar calibrare |
**500–2.000** | ⚠️ Doar efecte **uriașe** (>100%) |
**2.000–10.000** | ✅ Efecte medii |
**10.000+** | ✅ Orice |

**Consecința dură:** pe un canal nou, **primele 10–15 video-uri nu sunt teste, sunt calibrare.** Nu trage concluzii din ele.

## 2.3 ⚠️ CUM DECIDE DE FAPT TESTUL A/B AL YOUTUBE

Asta e cea mai neînțeleasă parte și merită citită de două ori.

**Ce crede lumea:** testul compară CTR-ul.
**Ce face de fapt:** alege câștigătorul după **watch time share**, nu după CTR.

> „Opțiunea cu **cea mai mare cotă de watch time** e arătată tuturor după test." — documentația YouTube

**Consecința:** un thumbnail cu **mai puține clickuri** poate câștiga dacă aduce vizionare mai lungă. Deci clickbait-ul pierde.

**Alte detalii pe care lumea le ratează:**

| Detaliu | Ce înseamnă |
|---|---|
Max **3 variante** de titlu / thumbnail / ambele | |
Rulează **până la 2 săptămâni** | |
**Nu funcționează pe Shorts** | deloc |
Nu pe privat / pentru copii / cu restricție de vârstă | |
**Editarea titlului în timpul testului îl anulează** | |
**Dacă e neconcludent, rămâne PRIMA variantă** | ⇒ **pune-o pe cea mai bună prima** |
Un thumbnail **sub 720p** ⇒ **toate** sunt reduse la 480p | |
Există un **grup de control** care vede doar default-ul | exclus din calcule |
**Testul pe un upload proaspăt poate dăuna** | timp de 48h |

**Sursa:** https://www.ytkits.com/blog/youtube-ab-testing-thumbnails-no-winner/ , https://johnisaacson.co.uk/youtube-ab-testing-test-and-compare/

**Sfatul practic care iese de aici:**
> Nu testa pe video-uri noi. **Publică cu cea mai bună variantă a ta, lasă primele 3 zile neatinse, apoi testează pe arhivă.**

## 2.4 Ce NU poți testa (și trebuie să accepți)

| Nu poți testa | De ce |
|---|---|
**„Trust score"** | nu există ca variabilă |
**Shadowban** | nu poți provoca unul etic |
**Ponderile algoritmului** | nu sunt publice |
**Efectul pe termen lung** | ai nevoie de luni |
**Recomandările** | nu le controlezi |
**A/B pe Shorts** | YouTube nu oferă |

## 2.5 Design-urile pe care le-aș folosi

### Design A — „ABAB alternant" (pentru bifă, lungime, oră)
```
Video 1: A (cu bifa)
Video 2: B (fără bifă)
Video 3: A
Video 4: B
Video 5: A
Video 6: B
```
**De ce:** elimină trendul (canalul crește oricum) și sezonalitatea. **Minim 6 video-uri** — 3 per variantă.

### Design B — „blocked" (pentru thumbnail)
```
Săptămâna 1-2: toate cu thumbnail tip A
Săptămâna 3-4: toate cu thumbnail tip B
```
**Slăbiciune:** se confundă cu timpul. Folosește doar dacă ai volum mare.

### Design C — „același conținut, 2 unghiuri" (pentru titlu)
Iei un subiect, faci **2 video-uri separate** cu titluri diferite pe același conținut. Nu e perfect (YouTube poate marca duplicat), dar e singurul mod de a testa titlul fără tool.

### Design D — „test & compare pe arhivă"
Cel mai curat. Publici, lași 3 zile, apoi rulezi testul oficial pe un video vechi cu trafic stabil.

---

# PARTEA 3 — PLANUL PE 90 DE ZILE

## FAZA 1 — CALIBRARE (zilele 1–21) — **nu testezi nimic**

**Obiectiv: afli ce e „normal" pe canalul tău.**

| Ce faci | Detaliu |
|---|---|
**6 video-uri** | aceeași nișă, același format, aceeași lungime (±2 min) |
**Aceeași zi și oră** | elimină variabilele |
**Thumbnail în același stil** | nu experimenta |
**Notezi TOT** | vezi fișierul din Partea 5 |

**La final răspunzi la:**
- Care e media mea de impresii la 48h?
- Care e CTR-ul meu normal?
- Care e AVD-ul meu normal?
- **Am măcar 1.000 impresii/video?** (dacă nu, sari la Faza 4)

**Regula:** dacă n-ai 1.000 impresii/video, **nu ai putere statistică**. Nu testa — doar produci.

## FAZA 2 — TESTUL MARE: THUMBNAIL (zilele 22–49)

**De ce primul:** CTR-ul e poarta. Restul e irelevant dacă nimeni nu dă click.

| Săptămână | Ce faci |
|---|---|
**22–28** | 3 video-uri, thumbnail **tip A**: față umană + 3 cuvinte |
**29–35** | 3 video-uri, thumbnail **tip B**: obiect/concept, fără față |
**36–42** | 3 video-uri, thumbnail **tip C**: text mare, fără imagine complexă |
**43–49** | repetă A (verifici dacă e stabil) |

**Măsori:** CTR la 48h + impresii la 48h.
**Câștigă:** tipul cu CTR **și** impresii mai mari. Dacă unul are CTR mare dar impresii mici → nu a câștigat.

## FAZA 3 — TESTUL DOI: LUNGIME (zilele 50–77)

| Săptămână | Ce faci |
|---|---|
**50–56** | 3 video-uri la **6–8 min** |
**57–63** | 3 video-uri la **12–15 min** |
**64–70** | 3 video-uri la **20–25 min** |
**71–77** | repetă lungimea câștigătoare |

**Măsori:** **minute per viewer**, nu procent. (Vezi `LUNGIME-VIDEO.md`.)

## FAZA 4 — TESTUL TREI: BIFA (zilele 78–90)

Abia acum, când ai volum. Design ABAB, **6 video-uri**.

---

# PARTEA 4 — ORDINEA, PE SCURT

```
1. Calibrare (21 zile)     — 0 teste
2. Thumbnail (28 zile)     — efect MARE
3. Lungime (28 zile)       — efect MEDIU
4. Bifa (13 zile)          — efect MIC→MEDIU
5. Orice altceva           — doar dacă ai 10.000+ impresii/video
```

**Niciodată invers.** Dacă testezi bifa pe un canal de 200 impresii/video, măsori zgomot.

---

# PARTEA 5 — FIȘIERUL DE MĂSURARE

Copiază asta într-un Excel/Sheets. **O linie per video.**

```
Data | Titlu | Lungime | Thumb tip | Bifa | Ora | Impresii 2h | Impresii 24h | Impresii 48h | CTR% | AVD (mm:ss) | Views | Subs+ | Comentarii | Surse top
```

**Reguli de notare:**
- **48h** e momentul de referință (nu 2h, nu 2 săptămâni)
- **Impresii**, nu views — e singura cifră care arată dacă ai fost testat
- **CTR** doar dacă ai >500 impresii (sub, e zgomot)
- **Surse trafic** (Browse / Suggested / Search) — spune ce fel de video ai făcut de fapt

**Coloane de calcul adăugate:**
```
Impresii/video medie | CTR mediu | AVD mediu | Minute/viewer mediu
```

---

# PARTEA 6 — DE CE S-AR PUTEA SĂ NU MEARGĂ

Onest, înainte să începi:

| Risc | Realitate |
|---|---|
**Prea puțin volum** | sub 1.000 impresii/video, **niciun test nu e valid** |
**Zgomot prea mare** | YouTube experimentează pe tine, deci varianța e mare |
**Sezonalitate** | ianuarie ≠ august |
**Efecte mici** | o diferență de 10% CTR e imposibil de detectat pe 3 video-uri |
**Confundare** | dacă înveți să editezi mai bine pe parcurs, „testul" măsoară și asta |
**Noroc** | un video poate exploda din motiv complet aleator |

**Cel mai mare risc:** să crezi că ai găsit o regulă după 3 video-uri. **Așa apar toate teoriile din `TEORII-SI-PARERI.md`.**

---

# PARTEA 7 — GRUPURI UNDE SĂ TE UIȚI TU

Astea sunt **ușile**. Eu nu pot citi în ele (Discord nu e indexat, Telegram privat nu are preview, Reddit privat cere cont). Tu intri.

## 7.1 DISCORD — cel mai important

| # | Server | Membri | Link | Ce să cauți |
|---|---|---|---|---|
**1** | **YouTube Product Community (OFICIAL)** | **59.854** | **https://discord.gg/youtube** | ⭐ canal de **feedback** + anunțuri. Întreabă acolo cu cifre |
**2** | **YT Partnered** | mare | **https://discord.com/invite/PufpjEN** | ⭐ **doar monetizați**. Cel mai aproape de date reale |
**3** | YouTube Creator Café | **73.785** | https://discordbotlist.com/servers/youtubers/join | cel mai mare ne-oficial |
**4** | Content Creators | **43.739** | https://discordbotlist.com/servers/contentcreators/join | YouTube+Twitch+TikTok |
**5** | TubeBuddy (oficial) | ~35K | `discord.gg/tubebuddy` | discuții de titluri/thumbnails |
**6** | Content Creators Cabin | ~35–38K | `discord.gg/ccc` | comunitate parteneriat |
**7** | vidIQ (oficial) | ~20–21K | `discord.com/invite/vidiq` | keyword research, analiză |
**8** | YouTube Faceless | **23.285** | https://discordbotlist.com/servers/youtube-faceless-1071813078582308935/join | canal fără față |
**9** | KDCC (Kan Do) | mediu | caută „Kan Do Creator Community" | ⭐ recomandat ca „mai activ decât TubeBuddy" |
**10** | YouTube Hustlers | mic | `discord.gg/sAUsPykBSd` | ⚠️ „algorithm tricks" = reclame |

### ⚠️ Capcane — nu intra
| Server | Membri | De ce |
|---|---|---|
**Gaming the YouTube Algorithm** | 10.713 | **jocuri puzzle** (Aliensrock). Zero legătură |
**YouTube Promotion** | **65.135** | **sub4sub**. Îți omoară canalul |
**YouTube Community** | 41 | gol |
**What is Algorithm** | ~20 | poartă: 1K views + 100 subs |

## 7.2 TELEGRAM — verificat, aproape mort

| # | Canal | Stare | Ce e |
|---|---|---|---|
**1** | **t.me/wroxmedia9** | 🔒 **PRIVAT** | Promitea „algorithm secrets". **Nu are preview** — trebuie cont |
**2** | t.me/algrowww_official | **mort feb 2022** | doar video-uri hindi despre monetizare |
**3** | t.me/YouTubegrowthtips | **mort aug 2020** | doar keywords SEO |
**4** | t.me/TubeCrack8 | activ | indian, generalist |
**5** | t.me/technicalisrar | activ | indian, generalist |

**Caută în aplicația Telegram** (nu pe Google): `youtube algorithm`, `yt algo`, `innertube`, `yt reverse`.

## 7.3 REDDIT — ce e deschis și ce nu

| # | Subreddit | Membri | Acces | Ce să cauți |
|---|---|---|---|---|
**1** | **r/PartneredYoutube** | mare | ⚠️ **doar monetizați** | ⭐ caută userul **reneritchie** |
**2** | **r/NewTubers** | **708k** | liber | cel mai bun semnal/zgomot |
**3** | r/youtubers | 341k | liber | monetizare, producție |
**4** | r/youtube | 3.3M | liber | 90% plângeri |
**5** | r/SmallYoutubers | mare | liber | canale mici, teste |
**6** | r/YTuniversity | mediu | liber | |
**7** | r/VideoEditing | 520k | liber | tehnic |
**8** | r/videography | 450k | liber | tehnic |
**9** | r/YoutubeAlgorithm | **325** | 🔒 restricted | inactiv |
**10** | r/SEO | mare | liber | doar search |
**11** | r/juststart | mediu | liber | growth |

### Căutări exacte de pus în Reddit
```
site:reddit.com/r/PartneredYoutube "impressions" "dropped"
site:reddit.com/r/PartneredYoutube reneritchie
site:reddit.com/r/NewTubers "I tested"
site:reddit.com/r/NewTubers flowchart
site:reddit.com/r/SmallYoutubers "experiment"
```

## 7.4 SKOOL — comunități cu cerere

| # | Comunitate | Acces | Ce e |
|---|---|---|---|
**1** | **The Studio** (Nik Atanackovic) | **free, dar vetted** | ⭐ creatori cu experiență, apeluri mici, resurse |
**2** | **Educational Content Creators** (Hamza Ahmed) | **$247/lună** | YouTube growth, plătit |
**3** | Skool Platinum | free, privat, **100k+ followers** | doar creatori mari |
**4** | Acquisition (Hormozi) | invitație | business |
**5** | YouTube Academy | cerere | generalist |

**Atenție:** la cele plătite, ce vinzi e de obicei ce e gratis în PDF-ul Google din 2016. **Nu plăti ca să afli ce e în hârtie.**

## 7.5 ALTE LOCURI CU CONT

- **Google Scholar** — caută `YouTube recommender audit`, `algorithmic gossip`. Literatúra academică bate orice guru.
- **arXiv** — `export.arxiv.org/api/query?search_query=all:"youtube"`
- **HN Algolia** — `hn.algolia.com` — ingineri care au lucrat la sisteme similare

---

# PARTEA 8 — CE SĂ CAUȚI CONCRET ÎN FIECARE

Când intri, nu citi tot. Caută **semnalele astea**:

| Semnal | Ce înseamnă |
|---|---|
**„I tested" + cifre** | aur. Cere metodologia |
**„I posted the same video twice"** | cel mai bun design găsit (dar rar) |
**Mulți, aceeași zi, aceeași cădere** | schimbare de algoritm |
**Aceleași cifre la toți** (ex. toți -90%) | gating pe impresii |
**Cineva de la YouTube cere exemple** | confirmă că e real și nu știu cauza |
**„A mers din senin iar"** | test A/B pe cohortă |
**Unul zice „fă X", 20 zic „am făcut, nu merge"** | X e mit |

## Întrebările care scot cel mai mult (puse în ordinea asta)

1. **„A mai văzut cineva o schimbare în [interval]?"**
2. **„Ce ați încercat și NU a funcționat?"** ← **cea mai bună. Nimeni nu o pune.**
3. **„Cum arată cifrele voastre normale?"** ← îți dă baseline-ul
4. **„De când e așa?"** ← separă algoritm de sezonalitate
5. **„Ați vorbit cu cineva de la YouTube?"**

---

# PARTEA 9 — REZUMAT ÎN 10 LINII

1. **Primul lucru:** 6 video-uri de calibrare. Fără teste. Afli ce e „normal".
2. **Al doilea:** thumbnail. Efectul cel mai mare. 3 tipuri × 3 video-uri.
3. **Al treilea:** lungime. Măsori **minute per viewer**, nu procent.
4. **Al patrulea:** bifa. Abia când ai volum. ABAB, 6 video-uri.
5. **Nu testa niciodată** tags, frecvență, „unlisted→public", setări de canal.
6. **Testul A/B oficial decide după watch time, nu CTR.** Clickbait-ul pierde.
7. **Pune varianta cea mai bună prima** în test — dacă e neconcludent, rămâne aia.
8. **Nu testa pe upload proaspăt** — dăunează primelor 48h. Testează pe arhivă.
9. **Sub 1.000 impresii/video nu ai putere statistică.** Doar produci, nu testezi.
10. **Cel mai mare risc:** să crezi că ai găsit o regulă după 3 video-uri.

---

# PARTEA 10 — UNDE MĂ UIT EU ȘI TU NU (compensare)

Pentru că nu pot intra în Discord/Telegram privat, astea sunt locuri publice unde **eu ajung** și aproape nimeni nu se uită:

| Loc | Ce are |
|---|---|
**https://patents.google.com/patent/US10133809B1/en** | formula watch time în scor |
**https://research.google.com/pubs/archive/45530.pdf** | arhitectura reală |
**https://github.com/NebelNidas/yt-re** | reverse engineering pe APK |
**https://github.com/ErikSandvik/youtube_algorithm_data_scraper** | măsori singur algoritmul |
**https://hn.algolia.com** | ingineri |
**arXiv API** | 100+ lucrări |

**Adevărul:** raportul semnal/zgomot e **mai bun** în locurile publice greu de citit decât în Discord-urile mari. În 60.000 de oameni, 59.900 întreabă „de ce nu am views".
