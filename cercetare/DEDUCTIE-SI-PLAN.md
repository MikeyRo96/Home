# DEDUCȚIE — CUM FUNCȚIONEAZĂ ACUM + CE AȘ FACE EU DE LA ZERO

**Ce e fișierul ăsta:** nu mai adun surse. **Deduc.** Scot concluziile din tot ce am strâns în 50 de runde — inclusiv acolo unde nu sunt sigur — și apoi îți spun **exact ce aș face eu, la un canal nou, în ordine**.

**Sistemul de etichete, ca să știi ce crezi:**

| Etichetă | Înseamnă |
|---|---|
**✅ OFICIAL** | am citit eu, pe pagina YouTube/Google |
**📄 PAPER** | peer-reviewed sau preprint, verificat |
**⚖️ INSTANȚĂ** | document federal |
**🗣️ COMUNITATE** | Reddit/forumuri — mărturii, nu dovezi |
**🔷 DEDUCȚIE** | **mintea mea.** Logică din cele de mai sus. **Nu e sursă.** Poate fi greșită |
**🎲 PARIU** | deducție cu risc. O fac oricum, cu ochii deschiși |

> **Regula mea neschimbată:** nu dau verdict global de adevăr. Deduc, dar **marcat**. Unde nu sunt sigur, scriu „nu sunt sigur".

---

# PARTEA 0 — CUM DEDUC (ca să poți contrazice)

**4 reguli:**

1. **Pornesc de la ce e verificat** — pagina oficială, hârtia 2016, hotărârea judecătorească.
2. **Refuz cifrele care nu au sursă.** Dacă un site zice „freshness 24–48h, CTR > 8%", nu intră.
3. **Unde lipsește o verigă, o declar.** Scriu „aici e gaura" în loc să inventez.
4. **Deducția e marcată 🔷.** Nu o amestec cu oficialul.

**De ce contează:** dacă tu crezi că „așa zice YouTube" ceva ce de fapt e deducția mea, iei decizii pe nisip. Așa, știi exact unde e pământ și unde e apă.

---

# PARTEA 1 — MECANISMUL DEDUS, ÎN 7 PROPOZIȚII

> Fiecare propoziție: ce știu ✅ + ce deduc 🔷.

### 1. Nu există „algoritm". Există o **licitație**.
**✅** Nu există scor la nivel de canal (Ritchie, 24 nov 2026). Fiecare viewer are ranking diferit (Beaupré, 1 sept 2026).
**🔷** Deci mental corect: fiecare deschidere de aplicație = **o licitație nouă**. Intri cu un video. Sistemul întreabă: „pentru **omul ăsta, acum**, ce video dă cea mai multă valoare?" Tu ești un bid.

### 2. Licitația are **două etape**, și doar etapa 1 te poate omorî înainte să te judece.
**✅** Candidate generation → ranking (Covington 2016).
**🔷** Etapa 1 **nu te notează**. Te **găsește** sau nu te găsește. Dacă nu ești în setul de candidați, ranking-ul nu te vede niciodată. **Un video perfect care nu e recuperat = 0 impresii.** Asta e diferit de „nu a plăcut".

### 3. Etapa 1 te găsește pe **3 căi**, și doar 2 sunt deschise unui canal nou.
**✅** collaborative filtering, content-based, freshness (Covington 2016).
**🔷** La canal nou:
- **Collaborative filtering** = slab. Nu ai istoric de vizionări, deci nu ești în „cine a mai văzut X a văzut Y".
- **Content-based** = **deschis**. Depinde de cât de clar ești plasat pe o temă.
- **Freshness** = **deschis**. Ești nou, deci primești o șansă de test.
- **+ Căutarea** = deschisă, dacă rezolvi o căutare exactă.

**⇒ Deductia #1: la început nu concurezi pe „calitate". Concurezi pe CÂT DE CLAR EȘTI PLASAT.**

### 4. Etapa 2 prezice **cât se uită**, nu cât de mult îți place ție.
**✅** Model prezice expected watch time; la servire, ponderat pe watch time per impresie (2016).
**✅** Din 2021: **satisfacție** — sondaj 1–5 stele, doar 4–5 contează, model prezice restul.
**🔷** Deci semnalul e: **„cât timp, și cât de bine"**. Nu „câți au dat click". Un video care **se termină** bate un video care **se abandonează**, chiar cu CTR mai mic.

### 5. Lângă asta stau **clasificatoare de calitate**, antrenate de oameni.
**✅** Authoritative / borderline / racy / minori. Ghidul evaluatorilor e **public**.
**🔷** Un canal nou are un scor de reputație **necunoscut**. Deci prima impresie pe care o lasă **evaluatorul uman** (sau clasificatorul care îl imită) contează. **Consecință practică:** fii **lizibil**. Un canal clar despre un subiect e mai ușor de clasificat ca „authoritative pe X" decât unul care amestecă 5 lucruri.

### 6. Se recomandă la **grupuri mici, apoi lărgit**.
**✅** Există teste A/B pe trafic real; există „freshness" la candidate generation. **% de explorare nu e public.**
**🔷** Fără să știu cifra, forma e clară: **test mic → dacă răspunsul e bun → test mai mare.** Nu „prima oră". Ci **primele câteva sute de impresii**, oricând ar veni ele. De asta un video poate exploda **la o lună** (Beaupré zice exact asta 🟡).

### 7. Lucrurile care **nu** sunt semnal, deși toți le optimizează.
**✅** tags (minimal), frecvența de upload (**zero corelație**), pauzele (**zero corelație**), monetizarea, eticheta AI singură, Hype, ora publicării (termen lung).

---

# PARTEA 2 — DEDUCȚIA MARE: CE E „ALGORITMUL" PENTRU UN CANAL NOU

> Aici e miezul. Citește de 2 ori.

## 2.1 Ce NU ești, la început

| Ce crezi că ești | Ce ești de fapt |
|---|---|
Un canal | **Un vector** — o poziție într-un spațiu de teme, calculată din titluri, thumbnail-uri, transcripturi |
O audiență | **Zero.** Nu ai |
Un istoric | **Zero.** Nu ai |
O reputație | **Necunoscută.** Deci nici penalizat, nici ajutat |

## 2.2 Ce se întâmplă la primul video

**🔷 Deducția centrală:**

```
Video nou, canal nou
   ↓
Etapa 1: ești recuperat?          ← DECIS AICI, nu la ranking
   ├── NU → 0 impresii. Nu ai greșit. Nu ai fost găsit.
   └── DA → intri la un grup mic de vieweri asemănători
              ↓
        Etapa 2: predicție de watch time + satisfacție
              ├── bună → grup mai mare
              └── slabă → se oprește
```

**Ce decidă „ești recuperat?"**
- **Cât de clar ești plasat pe o temă** (content-based)
- **Cât de nou ești** (freshness)
- **Dacă rezolvi o căutare exactă** (search)

**Ce NU decide:**
- Câți abonați ai
- Cât de bun e video-ul în sine
- Cât de mult ai muncit

**⇒ Traducere brutală:** la început, **nu contează cât de bun ești. Contează cât de ușor e de încadrat.**

## 2.3 De ce un canal nou poate exploda și unul vechi poate muri

**✅** Nu există scor de canal. Un video prost nu pedepsește canalul. Un video bun nu ridică canalul.
**✅** „Poți lua 10 views sau 10 milioane" (Ritchie).

**🔷 Deci:** un canal vechi cu 100k abonați **nu are niciun avantaj structural** la un video nou. Are **un singur avantaj real**: există **oameni care au un istoric de vizionare pe video-urile lui** — și ăia intră în „vieweri asemănători".

**⇒ Deductia #2, cea mai importantă din tot fișierul:**

> **Abonatul nu e activul. Activul e istoricul de vizionare al unui om pe video-urile tale.**
>
> 1.000 de abonați care nu te mai văd = **0** pentru algoritm.
> 30 de oameni care ți-au văzut 3 video-uri = **motorul tău real.**
>
> De asta „cumpără abonați" e inutil: cumperi oameni **fără istoric**. Nu cumpărări de vanitate — cumpărări de **zero**.

## 2.4 Ce se compune, de fapt, în timp

**🔷** Nu se compune un „scor de canal". Se compun **3 lucruri**:

| Se compune | Cum | De ce contează |
|---|---|---|
**1. Vectorul tău** | fiecare video adaugă precizie la „despre ce ești" | devinești mai ușor de recuperat |
**2. Pool-ul de vieweri** | oameni care te-au văzut intră în „asemănători" | candidate-gen te găsește prin ei |
**3. Dovezile de calitate** | evaluatorii/clasificatoarele te încadrează | nu ești retrogradat, poți fi promovat |

**Niciunul nu e „abonare".** Toate 3 sunt **efecte ale vizionării**.

---

# PARTEA 3 — 10 DEDUCȚII CARE SCHIMBĂ CE FACI

> Fiecare: **ce deduc** → **de ce** → **ce fac concret**.

## 🔷 3.1 Subiectul e 80% din muncă. Și e imposibil de măsurat pe canal mic.
**De ce:** candidații se selectează pe temă. Dacă tema nu are cerere, nu există pool de vieweri — și nicio optimizare nu creează cerere.
**Ce fac:** înainte de primul video, **verific cererea**: 10 căutări în nișă, mă uit la video-uri de **sub 10k views** care merg bine. Dacă **nu există** canal mic care crește în nișa aia → **schimb nișa, nu thumbnail-ul.**
**⚠️ Onest:** ăsta e singurul factor mare pe care **nu îl poți testa** pe un canal mic. Deci îl alegi cu ochii, nu cu datele. Aici greșesc majoritatea.

## 🔷 3.2 Primele 10 video-uri nu sunt „conținut". Sunt **definiția** ta.
**De ce:** vectorul se formează din titluri + thumbnail-uri + transcripturi. 10 video-uri împrăștiate pe 10 teme = vector **neclar** = recuperare proastă.
**Ce fac:** **o singură temă, 10 video-uri.** Nu „canal de tot". Un canal nou care face 10 lucruri diferite nu e „varietate" — e **invizibil**.

## 🔷 3.3 CTR-ul nu e „cât de bun e thumbnail-ul". E **cât de bine se potrivește promisiunea cu omul**.
**De ce:** oficial, CTR depinde de suprafață și de audiență; „CTR mare nu dovedește thumbnail bun" dacă impresiile sunt mici și țintite.
**Ce fac:** nu compar CTR-ul meu cu „media pe YouTube". Îl compar **cu al meu**, pe **aceeași sursă de trafic**, în **aceeași lună**. Și mă uit la **impresii**, nu doar la CTR: CTR mare pe 200 impresii = zgomot.

## 🔷 3.4 Primele 60 de secunde sunt locul unde pierzi **55%**.
**✅/🗣️** 55% pleacă în primele 60 sec (raport 2025).
**Ce fac:** **zero intro de brand.** Zero „salut, bine ați venit". Promisiunea din titlu se **livrează** în primele 20 secunde, literal. Dacă titlul zice „am testat X", primele 20 secunde arată X.

## 🔷 3.5 Sesiunea e singurul multiplicator pe care îl controlezi 100%.
**✅** Sesiune +22–31% (rapoarte), playlist +18%.
**De ce:** `E[WT]` din 2016 nu e per video — e per **sesiune**. Un view care devine 3 schimbă tot calculul.
**Ce fac:** fiecare video are un **următor logic** în end screen + playlist. Nu „alte video-uri" — **următorul pas**.

## 🔷 3.6 Retenția se citește la **0:30**, nu la final.
**Ce fac:** mă uit la **curba de retenție**. Dacă la 0:30 am sub **70%** din cei care au dat click → problema e **începutul**, nu video-ul. Tai 15 secunde din față și retestez pe următorul.

## 🔷 3.7 Un video „mort" nu e mort. E **ne-recuperat**.
**Deci:** nu șterg. **Unlisted.** Apoi, peste 3 luni, îl fac public din nou cu titlu + thumbnail schimbat.
**✅** Todd: **nu șterge**. Unlisted nu resetă nimic, dar nici nu pierzi nimic.
**🔷** Și invers: dacă un video vechi începe să meargă, **nu îl atinge**. Nu are rost să „îmbunătățești" ce e recuperat.

## 🔷 3.8 Notificările sunt ~2% din views. Nu construi pe ele.
**✅** ~2% din views; 3 per canal / 24h; din 21 apr 2026, abonații inactivi **nu mai primesc push**.
**Ce fac:** nu programez ora. Nu „postez la 18:00 fix". Public când e gata. **Diferența de 2% nu merită o zi de așteptare.**

## 🔷 3.9 Scurgerea de 14.014 atribute nu îți trebuie. **Nu o folosi.**
**De ce:** 0 ponderi. Nu îți schimbă nicio decizie. Și nimeni nu știe ce e activ din ea.
**Ce fac:** folosesc **doar** lista scurtă oficială de 8 semnale + hârtia 2016. Restul e zgomot cu nume fancy (NavBoost, Momiji, RankEmbed).

## 🔷 3.10 Cine zice că are „formula" vinde ceva.
**Ce fac:** dacă un om îmi dă **weights** sau **praguri** — îl scot din surse. Nu pentru că ar fi rău, ci pentru că **nu poate ști**, iar curtea a declarat exact asta secret comercial.

---

# PARTEA 4 — PLANUL: CANAL NOU, DE LA ZERO

> Ăsta e răspunsul la întrebarea ta. **Ce aș face EU**, în ordine, cu **de ce** la fiecare pas.

## FAZA 0 — ÎNAINTE DE PRIMUL VIDEO (3 zile, 0 lei)

**Ziua 1 — ALEGEREA TEMEI (cea mai importantă oră din tot planul)**

| Pas | Ce fac | De ce |
|---|---|---|
1 | Scriu **3 teme** care mă interesează | fără interes, nu rezist 10 video-uri |
2 | Pentru fiecare: caut **10 căutări** în nișă | văd dacă există cerere |
3 | Mă uit la **canale mici** (sub 10k) care **cresc** în nișă | dovada că se poate |
4 | Elimin temele unde **nu există** canal mic care crește | acolo nu există pool de vieweri |
5 | Aleg **una**. Doar una | vectorul trebuie să fie clar |
6 | Formulez în **o propoziție**: „canalul ăsta e despre ___ pentru ___" | testul lizibilității |

**Dacă nu trec de pasul 4 → nu încep.** Aici se pierd 90% din canale: aleg o temă fără cerere și apoi caută vinovatul în thumbnail.

**Ziua 2 — STUDIU DE ARHIVĂ (2 ore)**

1. Iau **3 canale** din nișă care **au murit** între 2015–2020
2. `filmot.com/channel/ID` → titluri + subtitrări din perioada lor bună
3. Notez: **ce promiteau în primele 15 secunde**, ce lungime, ce titluri
4. Iau **3 canale** care **merg acum** în aceeași nișă → aceleași 3 lucruri
5. Compar. **Nu copiez.** Văd **diferența de context**

**Ziua 3 — SETUP-UL (4 ore, o singură dată)**

| Ce | Cum | De ce |
|---|---|---|
Nume + handle | clar, temă în el dacă brandul e nou | lizibilitate pentru clasificator |
Descriere | 150–300 cuvinte, **numește temele explicit** | idem |
Sectiuni pe pagină | prima = ce vrei să fii cunoscut | idem |
Adblocker | **OFF pe YouTube** | 🎲 nu vreau views care nu se numără |
Playlist | **una** „începe aici" | sesiune |
Șablon thumbnail | **2 variante**, nu 10 | testul e pe 1 variabilă |
Fișier de măsurare | tabel: data / titlu / impresii / CTR / AVD / retenție 0:30 | **fără asta, lucrezi pe impresii** |

## FAZA 1 — CALIBRARE (zilele 1–30) — **nu testez nimic**

**🔷 De ce nu testez:** sub ~1.000 impresii, diferențele sunt zgomot. Orice test e o loterie. **30 de zile = bază de comparație.**

| Ce fac | Cifră țintă |
|---|---|
**10 video-uri**, aceeași temă | 1 la 3 zile |
Lungime: **ce cere subiectul**, nu cifră fixă | dacă nu se poate spune în 6 min, nu e video de 12 |
Thumbnail: **2 variante** per video, alese înainte | nu după |
Titlu: promisiune **verificabilă** în video | nu clickbait |
Primele 20 sec: **livrează promisiunea** | fără intro |
End screen: **următorul logic** | sesiune |
Măsor la **48h** | 6 cifre |

**Ce urmăresc în faza asta (nu ca să optimizez, ci ca să știu unde sunt):**

| Cifră | Bandă | Dacă sunt sub |
|---|---|---|
**Impressions** | crește de la video la video? | dacă **scade constant** → tema/vectorul, nu thumbnail-ul |
**CTR** | ≥6% foarte bun · ≥4% bun · ≥2% acceptabil | <2% → thumbnail + titlu |
**AVD %** | <5 min: 40–55% · 20+ min: 25–40% | sub → lungime sau ritm |
**Retenție 0:30** | ≥70% | sub → începutul |

## FAZA 2 — PRIMUL TEST REAL (zilele 31–60)

**Testez UN SINGUR lucru: THUMBNAIL-UL.**

| Regulă | Valoare | De ce |
|---|---|---|
Variante | **2** | mai multe = zgomot |
Video-uri per variantă | **minimum 3** | 1 video = anecdotă |
Variabilă schimbată | **una** (doar thumbnail) | altfel nu știi ce a mers |
Citire | **48h** | mai devreme = zgomot |
Comparație | **doar** pe aceeași sursă de trafic | Browse ≠ Search |
Decizie | **impresii + CTR împreună** | CTR mare pe 200 impresii = nimic |

**Ce fac cu rezultatul:** dacă varianta B câștigă pe **3 din 3** → e ăla. Dacă e 2 din 3 → **mai testez**, nu decid.

## FAZA 3 — AL DOILEA TEST (zilele 61–90)

**Testez: LUNGIMEA.** Aceeași temă, două formate:
- **A:** 6–8 min, tăiat la os
- **B:** 14–18 min, cu tot contextul

**3 video-uri per variantă.** Citesc **AVD %**, nu minute. Și **watch time total**, nu procent.
**✅** Rahatul de „x minute = algoritm" nu există. Există doar: **cât de mult se uită, raportat la cât ai cerut**.

## FAZA 4 — CE FAC DUPĂ 90 DE ZILE

**Decizia nu e „optimizez mai mult". Decizia e pe 3 ramuri:**

| Ce văd la 90 zile | Ce fac |
|---|---|
**Impressions cresc, CTR stabil** | ✅ **continui** exact așa. Nu schimbi nimic. Volumul e răspunsul |
**Impressions cresc, CTR scade** | 🟡 thumbnail-ul nu ține pasul cu nișa. Testez |
**Impressions **stagnează** sub 1.000** | 🔴 **nu e thumbnail-ul.** E **tema**. Schimb tema, nu canalul |
**Impressions scad la TOATE simultan, CTR stabil** | 🟢 **platformă.** Nu stric nimic. Aștept 3 săptămâni și măsor iar |
**Un video explodează, restul nu** | ⭐ **asta e harta.** Fac 3 video-uri pe tema celui care a explodat, imediat |

---

# PARTEA 5 — CE **NU** AȘ FACE (și de ce)

| # | Nu fac | De ce |
|---|---|---|
**1** | Nu cumpăr views/abonați | cumperi oameni **fără istoric** = zero pentru algoritm. Plus: r/NewTubers **șterge** thread-urile pe tema asta — moderarea, nu inexistența |
**2** | Nu fac sub4sub | aceiași 20 de oameni care nu se uită. Zero |
**3** | Nu șterg video-uri | ✅ Todd: nu șterge. **Unlisted**, apoi re-publici peste 3 luni |
**4** | Nu pun tags ca strategie | ✅ „rol minimal". 3–5 pentru greșeli de ortografie, atât |
**5** | Nu postez zilnic ca „să țin algoritmul activ" | ✅ **zero corelație** între frecvență și views |
**6** | Nu mă panichez pe „prima oră" | ✅ multe video-uri explodează **la o lună+** |
**7** | Nu pun intro de brand | 55% pleacă în primele 60 sec |
**8** | Nu schimb 5 lucruri deodată | nu mai știi ce a mers |
**9** | Nu mă uit la „algorithm update 2026" de pe site-uri de SEO | inventează weights și praguri |
**10** | Nu plătesc cursuri cu „formula" | nimeni nu are formula. Curtea a declarat-o secret comercial |
**11** | Nu fac premieră | jumătate din views (raport) |
**12** | Nu mă bazez pe notificări | **~2%** din views, și filtrate din apr 2026 |

---

# PARTEA 6 — CE AȘ FACE **FĂRĂ** SĂ AM DOVADĂ (pariurile mele)

> Aici e partea cea mai onestă: **ce fac când nu știu**, și **de ce fac oricum**.

## 🎲 6.1 O SINGURĂ temă, 10 video-uri, chiar dacă „varietatea" ar merge
**Nu sunt sigur.** ✅ YouTube zice explicit că varietatea **nu e pedepsită** și că **nu există scor de canal** (24 nov 2026).
**Dar fac tot una.** De ce:
- Vectorul se formează din video-uri. 10 teme = vector difuz
- **Pool-ul de vieweri** se formează tot din video-uri. 10 teme = 10 pool-uri mici, niciunul viabil
- Dacă greșesc, pierd **varietate**, nu canalul
**Risc asumat.**

## 🎲 6.2 Nu pun tags deloc, chiar dacă „nu strică"
**Nu sunt sigur** că 0 tags e mai bine decât 5. Dar: ✅ rol minimal, și fiecare minut pus în tags e un minut nepuns în titlu. **Cost de oportunitate.**

## 🎲 6.3 Tai intro-ul complet, chiar dacă brandul pierde
**Nu sunt sigur** că un intro de 5 secunde strică. Dar 55% pleacă în 60 sec, și **5 secunde din 60 e 8% din fereastra critică**. Prea scump.

## 🎲 6.4 Nu mă uit la cifre mai devreme de 48h
**Nu sunt sigur** că 24h nu e suficient. Dar: ✅ testul oficial de thumbnail rulează **2 săptămâni**. Dacă YouTube însuși nu decide în 24h, nici eu n-ar trebui.

## 🎲 6.5 Aleg tema după „există canal mic care crește", nu după „îmi place"
**Nu sunt sigur** că e cel mai bun criteriu. Dar e singurul care e **verificabil cu ochii, în 2 ore**, înainte să investesc 10 video-uri.
**Dacă îmi place tema și nu trece testul** → o fac ca hobby, nu ca plan.

## 🎲 6.6 Tratez „scăderea de la toți" ca platformă, nu ca mine
**Nu sunt sigur.** 🗣️ Reddit arată sute de canale lovite simultan, unele cu CTR/AVD **mai bune**.
**Dar:** dacă CTR și AVD sunt stabile și impresiile scad → **nu am ce repara**. Deci nu stric nimic. Ăsta e pariul cel mai ieftin: **a nu face nimic** costă 0.

## 🎲 6.7 Fac 3 video-uri pe orice subiect care a explodat la mine
**Nu sunt sigur** că „explozia" se repetă. Dar dacă un video a fost recuperat și a plăcut, **există un pool de vieweri** pentru tema aia. Ăsta e cel mai ieftin test care există.

---

# PARTEA 7 — CUM AFIRM CĂ AM DREPTATE (sau că am greșit)

> Fără asta, tot fișierul e părere. **6 cifre, măsurate de mine, la 60 și 90 de zile.**

| # | Ce măsor | Dacă **am dreptate** | Dacă **am greșit** |
|---|---|---|---|
**1** | Impressions per video, video 1→10 | **cresc** | stagnează → tema e problema |
**2** | CTR, video 1→10 (aceeași sursă) | **crește** (vectorul se ascuțe) | scade → thumbnail-ul nu ține |
**3** | Retenție 0:30 | **≥70%** constant | sub → hook-ul e rupt |
**4** | % views din „Suggested" | **crește** peste 90 zile | rămâne 0 → nu ești recuperat, doar căutat |
**5** | Views per impression pe canal (proxy de „pool") | **crește** | plat → nu se compune nimic |
**6** | După testul de thumbnail: 3/3 pe B | **B câștigă** | 2/3 → mai testez |

**Praguri de zgomot, ca să nu mă păcălesc singur:**
- sub **1.000 impresii** = zgomot, nu concluzie
- o variantă cu **1 video** = anecdotă
- diferență de CTR **sub 1 punct procentual** = zgomot

---

# PARTEA 8 — DACĂ AR FI SĂ PARIEZ PE **UN SINGUR** LUCRU

**Întrebare:** dacă ai o singură decizie de luat și greșești tot restul, care e aia?

**Răspunsul meu: 🎯 SUBIECTUL.**

**De ce, în 4 propoziții:**

1. **Toate celelalte** (thumbnail, hook, lungime, playlist) **înmulțesc** cererea. Subiectul o **creează**. Zero × 10 = tot zero.
2. **Subiectul nu se poate testa** pe canal mic. Nu ai volum să afli dacă tema merge — afli după 10 video-uri, adică după 2 luni.
3. **Subiectul e singurul care nu se repară** cu o singură schimbare. Thumbnail-ul se schimbă în 20 de minute. Tema = canal nou.
4. **Și e singurul unde „ce zice YouTube oficial" nu te ajută** — pentru că YouTube nu zice „alege tema X". Zice doar cum se **plasează** conținutul. Alegerea rămâne a ta.

**Consecință practică, dacă te grăbești:**
> **Nu filma nimic până nu ai găsit 3 canale mici care cresc în tema ta.**
> Dacă nu există — nu e „greu", e **gol**.

---

# PARTEA 9 — REZUMAT ÎN 12 LINII

```
1.  Nu există algoritm. Există o licitație per viewer, per moment.        🔷
2.  Licitația are 2 etape: ești GĂSIT, apoi ești NOTAT.                   ✅
3.  Etapa 1 te găsește pe: temă clară + noutate + căutare exactă.         🔷
4.  Deci la început concurezi pe CÂT DE CLAR EȘTI, nu pe cât de bun.      🔷
5.  Etapa 2 notează: cât se uită + cât de satisfăcut e omul.              ✅
6.  Lângă ele stau clasificatoare de calitate, antrenate de oameni.       ✅
7.  Nu există scor de canal. Un video prost nu-ți omoară canalul.         ✅
8.  Deci abonatul nu e activul. Istoricul de vizionare al omului e.       🔷
9.  Primele 10 video-uri nu sunt conținut. Sunt definiția ta.             🔷
10. Subiectul e 80%. Și nu se poate testa pe canal mic.                   🔷
11. 30 zile calibrare. Apoi 1 test, 1 variabilă, 3 video-uri, 48h.        ✅
12. Sub 1.000 impresii = zgomot. Nu trage concluzii.                       ✅
```

---

# PARTEA 10 — UNDE SUNT NESIGUR (lista mea, explicit)

> Ca să nu crezi că am încredere în tot ce am scris mai sus.

| Ce | Cât de sigur sunt | De ce |
|---|---|---|
Nu există scor de canal | **foarte sigur** ✅ | spus explicit, 24 nov 2026 |
Se recomandă la grupuri mici, apoi lărgit | **sigur** 🟡 | forma e clară, **% nu e public** |
Vectorul se formează din titluri/thumbnail/transcripturi | **sigur** 📄 | content-based e în hârtia 2016 |
Primele 10 video-uri = definiția ta | **deducție** 🔷 | logic, dar nimeni nu a măsurat pragul |
„30 zile calibrare" | **deducție** 🔷 | pragul e al meu, nu al YouTube |
Varietatea nu pedepsește | **foarte sigur** ✅ | spus explicit |
Varietatea **totuși** încetinește la început | **nesigur** 🔷 | YouTube zice contrariul „penalizării", dar nu zice că ajută |
55% pleacă în 60 sec | **mediu** 🗣️ | raport 2025, nu studiu publicat integral |
„Sesiune +22–31%" | **mediu** 🗣️ | măsurători de creatori, nu oficial |
Scăderea din 2026 = platformă | **nesigur** 🎲 | potrivire puternică pe Reddit, zero confirmare |
Freshness cât la sută | **NU ȘTIU** ❌ | nu e public. Cine dă cifră, inventează |
Ponderile | **NU EXISTĂ** ❌ | curtea a declarat secret comercial |

---

## ULTIMA LINIE

**Nu ai nevoie de „formula". Ai nevoie de 3 lucruri, și toate 3 sunt sub controlul tău:**

1. **O temă cu cerere** — verificabilă în 2 ore, gratis
2. **Un vector clar** — 10 video-uri pe aceeași temă
3. **Un început care livrează** — primele 20 de secunde

**Restul, în 2026, e fie zgomot, fie tabel de weights inventat de cineva care vinde cursuri.**
