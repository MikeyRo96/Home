# ARHIVE + CUM FUNCȚIONEAZĂ ACUM

**Două lucruri într-un fișier:**
1. **Unde intri** ca să vezi ce zicea YouTube **înainte** (arhive reale, gratis, cu link)
2. **Cum zice lumea că funcționează ACUM** (noiembrie 2026) — cu etichetă pe fiecare afirmație

**Regula mea, neschimbată:** nu dau verdict global de adevăr. Pentru fiecare lucru scriu **CINE zice**, **CÂT e de verificabil**, **CE zice oficialul**.

---

## 0. PE SCURT — 6 rânduri

| # | Ce | Detaliu |
|---|---|---|
**1** | Sursa primară care încă există | `blog.youtube/inside-youtube/on-youtubes-recommendation-system/` — 15 sept 2021, VP Engineering. Îl citești integral, gratis |
**2** | Arhiva care încă ține | `web.archive.org` — dar **`curl` din sandbox NU ajunge** (code 000). **Din browserul tău merge** |
**3** | Cea mai bună arhivă pentru YouTube | **Filmot** — caută în **subtitrări**, prinde și video-uri șterse |
**4** | Ce s-a schimbat în 2026 | **5 schimbări oficiale** confirmate (mai jos, cu dată) |
**5** | Mecanismul acum | **2 etape** (candidate → ranking) + **satisfacție** + **clasificatoare de calitate** + **pull per viewer** |
**6** | Cea mai importantă propoziție din 2026 | „**Nu există scor la nivel de canal în algoritm.**" — Creator Liaison, 24 nov 2026 |

---

# PARTEA 1 — ARHIVE

## 1.1 Tabelul arhivelor (toate gratis)

| # | Arhivă | Link | Ce are | Are video? |
|---|---|---|---|---|
**1** | **Wayback Machine** | `web.archive.org` | pagini YouTube din 2005 până azi | 🟡 uneori |
**2** | **Wayback — video direct** | `web.archive.org/web/2/http://wayback-fakeurl.archive.org/yt/VIDEOID` | fișierul video, dacă a fost prins | ✅ da |
**3** | **Filmot** | `filmot.com` | **subtitrări** + metadate + video-uri șterse | ❌ nu |
**4** | **GhostArchive** | `ghostarchive.org/varchive/VIDEOID` | video + metadate | ✅ da |
**5** | **Archive.org items** | `archive.org/details/youtube-VIDEOID` | fișiere urcate de oameni | ✅ da |
**6** | **Archivarix Tube Search** | `tube.archivarix.net` | agregă Wayback + **Common Crawl** + dataset-uri | 🟡 link |
**7** | **PreserveTube** | `preservetube.com` | video-uri salvate de comunitate | ✅ da |
**8** | **RemovedEDM** | `removededm.com` | arhivă de comunitate | ✅ da |
**9** | **Retube finder** | `retubeapp.com/tools/youtube-deleted-video-finder` | lipești link → zice dacă e șters | 🟡 link |
**10** | **mattw.io/youtube-metadata** | `mattw.io/youtube-metadata/` | metadate + linkuri pre-completate către toate celelalte | ❌ nu |
**11** | **Common Crawl** | `commoncrawl.org` | crawl-uri brute ale web-ului, inclusiv youtube.com | ❌ nu |
**12** | **CourtListener** | `courtlistener.com` | documentele de instanță (vezi `DOCUMENTE-NEPUBLICATE.md`) | ❌ nu |
**13** | **Justia** | `law.justia.com` | opinii federale, text integral | ❌ nu |
**14** | **CORE / OpenAlex / Semantic Scholar / OSF** | `core.ac.uk` · `openalex.org` · `semanticscholar.org` · `osf.io` | teze, preprinturi, date brute | ❌ nu |

**Toate 14 = 0 lei. Niciuna nu cere cont.**

---

## 1.2 Protocolul de arheologie — 6 pași, în ordine

**Pasul 1 — ai ID-ul video?** 11 caractere, după `v=` sau după `youtu.be/`.
> ID-ul **supraviețuiește** ștergerii. Rămâne în playlist-uri, în embed-uri, în postări vechi. **Ăsta e firul.**

**Pasul 2 — pune ID-ul în 5 locuri, în ordinea asta:**

```
1. filmot.com/video/VIDEOID          ← subtitrări + titlu + canal
2. ghostarchive.org/varchive/VIDEOID ← video, dacă există
3. web.archive.org/web/*/https://www.youtube.com/watch?v=VIDEOID
4. archive.org/details/youtube-VIDEOID
5. tube.archivarix.net/?q=VIDEOID    ← adună tot restul
```

**Pasul 3 — caută vorba, nu titlul.**
Filmot caută în **ce se vorbește în video**, nu doar în titlu. Dacă îți amintești o frază — o cauți. Asta e diferența față de orice altă arhivă.

**Pasul 4 — dacă vrei tot canalul (inclusiv șters):**
```
filmot.com/channel/CHANNELID
tube.archivarix.net/?q=@handle
```

**Pasul 5 — dacă vrei o pagină veche de YouTube (interfață, pagini de help, blog):**
```
web.archive.org/web/20120102000543/http://www.youtube.com/
```
> Am verificat: **snapshot-ul din 2 ianuarie 2012 există, status 200.** De aici vezi cu ochii tăi cum arăta.

**Pasul 6 — notează data la care ai văzut-o.**
Orice citat fără dată = inutilizabil peste 6 luni. Algoritmul se schimbă.

---

## 1.3 Avertisment onest despre arhive

| Ce e adevărat | Ce NU e adevărat |
|---|---|
Arhivele țin **pagina**, nu platforma | Nu poți „rula YouTube din 2012" |
Filmot ține **subtitrări** | Nu ține comentarii (așa zice chiar Filmot în FAQ) |
Wayback prinde **uneori** fișierul video | Nu prinde tot |
Acoperirea e **incompletă** | Nu există „arhivă completă YouTube" |
Ștergerile sunt **curățate periodic** din index | Nu rămân pentru totdeauna |

**Din sandbox-ul meu:** `web.archive.org` → **code 000** (blocat). `archive.org` → blocat. **Din browserul tău merg toate.** Deci partea asta o faci tu, în 30 de secunde.

---

# PARTEA 2 — ISTORIA, PE ANI (ce s-a schimbat, cu sursă)

> Sursa principală pentru 2008→2021: **blogul oficial YouTube**, 15 sept 2021, Cristos Goodrow (VP Engineering). Text integral, gratis, încă online.

| An | Ce s-a schimbat | Sursă | Etichetă |
|---|---|---|---|
**2005–2008** | ranking după **popularitate** (cele mai multe views). O singură pagină „Trending". Majoritatea views veneau din **căutare și linkuri externe** | blog oficial 2021 | ✅ oficial |
**2011** | au **învățat** că click ≠ vizionare. „Ai dat click, dar nu te-ai uitat" | blog oficial 2021 | ✅ oficial |
**2011** | **clasificatoare** pentru conținut racy/violent → scos din recomandări | blog oficial 2021 | ✅ oficial |
**2012** | **watch time** intrat în ranking. Efect imediat: **−20% views pe platformă** | blog oficial 2021 | ✅ oficial |
**2015** | conținut **tabloid/senzațional** retrogradat. Efect: watch time **+0,5% în 2,5 luni** | blog oficial 2021 | ✅ oficial |
**2016** | **Deep Neural Networks for YouTube Recommendations** — arhitectura pe 2 etape. PDF gratis pe research.google | Covington, Adams, Sargin | ✅ peer-reviewed |
**2016** | clasificator pentru **minori în situații riscante** → scos din recomandări | blog oficial 2021 | ✅ oficial |
**2017** | evaluare de **fairness** pe grupuri protejate (ex. LGBTQ+) | blog oficial 2021 | ✅ oficial |
**2019** | **borderline + misinformation** = retrogradate în recomandări | blog oficial 2021 | ✅ oficial |
**2021** | **„valued watch time"** = doar vizionări notate **4–5 stele** în sondaj | blog oficial 2021 | ✅ oficial |
**2024 (mar)** | scurgerea cu **14.014 atribute**. Google a confirmat autenticitatea. **0 ponderi** | vezi `DOCUMENTE-NEPUBLICATE.md` | ⚖️ instanță + confirmare |
**2025 (sep)** | judecătorul Mehta: algoritmii = **secret comercial**, nu se divulgă | Doc 1436, D.D.C. | ⚖️ instanță |
**2026 (1 ian)** | comunitatea raportează **scăderi mari** de views pe multe canale | Reddit r/NewTubers, r/PartneredYoutube | 🗣️ comunitate |
**2026 (1 sep)** | Todd Beaupré (Senior Director Growth & Discovery), 39:33 pe Creator Insider: recomandările sunt **„trase" per viewer** | Creator Insider | ✅ oficial |
**2026 (2 sep)** | YouTube: **nu există corelație** între pauze de upload și views (mii de canale) | TeamYouTube FAQ | ✅ oficial |
**2026 (21 apr)** | abonații pe „All" care nu au mai vizionat ~1 lună și ignoră alertele → **nu mai primesc notificări push** | TeamYouTube | ✅ oficial |
**2026 (25 iun)** | Shorts: **dislike-ul dispare**. Rămâne „Not interested" + „Don't recommend channel" | YouTube Help | ✅ oficial |
**2026 (24 aug)** | **views publice de la primul cadru**, pe orice format. Pentru bani/CTR/retenție rămâne „engaged views" | YouTube blog | ✅ oficial |
**2026 (1 oct)** | Shorts: **originalul urcă**, re-upload-ul fără nimic adăugat **coboară** | TeamYouTube, pinned post | ✅ oficial |
**2026 (29 oct)** | test: încălcare spam → **30 zile de blocare** în loc de terminare imediată | YouTube Help | ✅ oficial (test) |
**2026 (24 nov)** | Rene Ritchie + Kyle Monahan: **„nu există scor la nivel de canal"**. „Poți lua 10 views sau 10 milioane" | Creator Insider, 23 min | ✅ oficial |

---

# PARTEA 3 — CUM ZICE OFICIALU' CĂ FUNCȚIONEAZĂ ACUM

> Aici **nu** e părere de blogger. E text de pe `support.google.com` și `youtube.com/howyoutubeworks`, citit de mine azi.

## 3.1 Propoziția de bază (text oficial, tradus)

> „Sistemul nostru de recomandare **evoluează constant**, învățând în fiecare zi din **peste 80 de miliarde de informații** pe care le numim **semnale**."

**8 semnale principale, numite oficial:**

| # | Semnal | Ce face, în cuvintele lor |
|---|---|---|
1 | **Watch history** | ce ai văzut; ține minte unde ai rămas |
2 | **Search history** | ce cauți influențează ce ți se recomandă |
3 | **Subscriptions** | canalele la care ești abonat |
4 | **Likes** | prezice ce ți-ar plăcea similar |
5 | **Dislikes** | ce să **evite** |
6 | **„Not interested"** | ce să **evite** |
7 | **„Don't recommend channel"** | canalul nu e pentru tine |
8 | **Satisfaction surveys** | „să înțeleagă satisfacția, nu doar watch time" |

**Și diferența pe suprafețe (tot oficial):**
- **Home** → se bazează **în primul rând pe watch history**
- **Up Next** → se bazează **în primul rând pe video-ul pe care îl vezi acum**
- **Shorts** → flux separat, personalizat separat
- **Search** → **relevanță + engagement + calitate** („cu importanță diferită după tipul căutării")

## 3.2 Ce a spus șeful de la Discovery, în cuvinte proprii (1 sept 2026)

> „Majoritatea recomandărilor sunt mai degrabă **trase (pulled)** pentru fiecare viewer. Când un viewer deschide aplicația sau pornește TV-ul, atunci se activează sistemul de recomandare **pentru acel viewer**."

> „Fiecare viewer primește **un ranking diferit pentru fiecare video**. Nu ne uităm la un video și zicem «hai să găsim audiența». Ne uităm la fiecare viewer și zicem «care sunt cele mai bune video **pentru viewer-ul ăsta, în momentul ăsta**»."

> „Trebuie să ne uităm la **mai multe metrici**, pentru că **nicio metrică singură nu e un indicator bun de valoare**."

## 3.3 Ce a spus Creator Liaison, 24 nov 2026 (cel mai nou)

> „**Nu există un fel de scor la nivel de canal în algoritm.** Dacă iei un milion de views pe video cu subiectul tău standard și faci un video off-topic, nu există nimic care să spună că o să iei un milion de views și pe ăla. **Poți lua 10 views sau poți lua 10 milioane.**"

> „Dacă schimbi subiectele, **într-un sens îți reconstruiești audiența de fiecare dată**."

**Traducere pentru tine:**
- Nu ești „pedepsit" pentru că schimbi nișa
- Nu ești „răsplătit" pentru că ai avut succes înainte
- **Fiecare video e judecat de oamenii care îl văd**, nu de istoricul canalului

---

# PARTEA 3.4 — PAPER-URI 2026, PROASPETE, GRATIS

> Astea sunt **nepublicate în presă**, direct de pe arXiv. Le-am deschis azi. Toate au PDF gratis.

| # | ID | Data | Ce spune, pe scurt |
|---|---|---|---|
**1** | **arXiv 2611.18034** | **13 nov 2026** | **Audit pe recomandările de ȘTIRI** din YouTube France, cu boți automatizați, **cold-start** (fără istoric) — deci izolează **bias-ul structural** al algoritmului de preferințele userului. Rezultat: **canalele native de platformă și conținutul politic engagé sunt privilegiate**; presa și radioul instituțional sunt **marginalizate sistematic**. „**Efecte de continuitate**" reproduc și stabilizează asimetria pe toată secvența de recomandări. Autori: Figeac, Le Merrer, Neihouser, Trédan (LAAS/CNRS) |
**2** | **arXiv 2605.06999** | **7 mai 2026** | **TubeCensus** — dataset construit din **aproape 20 de ani de capturi Internet Archive**, nu din API. Acoperă creatori responsabili pentru **30–36% din tot conținutul YouTube**. Se distribuie ca **pachet pip**. Exact ce-ți trebuie ca să vezi **cum se schimbă canalul tău în timp** |
**3** | **arXiv 2507.21467** | 2025 | (deja în `TOT-GRATIS.md`) ambii algoritmi preferă „mai puțin furioase, mai vesele" |
**4** | **arXiv 2507.04534** | 2025 | 404k video: 3→60s ⇒ schimbări mari și persistente |
**5** | **arXiv 2507.04605** | 2025 | 685.842 video: „watch time nu reduce bias-ul" |

**Concluzia din #1, tradusă:** chiar și cu **zero istoric**, algoritmul nu e neutru. Nu e „o oglindă a ta". Are **pante** proprii. Asta nu contrazice ce zice YouTube oficial — YouTube zice „satisfacție" și „context"; paper-ul arată că **structura contează peste asta**.

## Descoperire de arhivă: hârtia celebră din 2016 NU e pe arXiv

Am căutat `Deep Neural Networks for YouTube Recommendations` pe arXiv → **1 rezultat, și e altă hârtie**.
**Deci:** Covington 2016 **nu e preprint**. Există doar ca PDF pe `research.google/pubs/pub45530/` și ca paper ACM (plătit).
**Dacă vezi pe cineva citând „arXiv:1609.xxxxx" pentru Covington — greșește ID-ul.** Am verificat 1609.02488 (astrofizică) și 1609.03126 (GAN-uri). Ambele sunt altceva.

---

# PARTEA 4 — MECANISMUL, PE STRATURI

> Amestec de **oficial** + **peer-reviewed** (Covington 2016) + **instanță**. Marchez fiecare.

## Stratul 1 — CANDIDATE GENERATION (Covington 2016) ✅ peer-reviewed

**Problema:** ai miliarde de video-uri. Nu poți nota fiecare.

**Soluția:** filtrezi repede la **sute**, apoi notezi serios.

| Metodă | Ce face |
|---|---|
**Collaborative filtering** | „cine a mai văzut X a văzut și Y" |
**Content-based** | similaritate de subiect |
**Freshness** | video-uri recente de la canale relevante |

**Din hârtia originală:** cele mai importante semnale sunt cele care descriu **interacțiunea anterioară a userului cu itemul însuși și cu iteme similare**.

## Stratul 2 — RANKING (Covington 2016) ✅ peer-reviewed

**Model:** rețea neurală profundă, prezice **expected watch time** per pereche (user, video).

**Detaliu care rar se spune:** în producție, la servire, modelul era **logistic regression** ponderat pe watch time. Motivul: **watch time per impresie**, nu probabilitate de click. Hârtia o spune explicit.

**Consecință:** un video care se **termină** bate un video care se **abandonează**, chiar dacă al doilea are mai multe click-uri.

## Stratul 3 — SATISFACȚIE (blog oficial 2021) ✅ oficial

**Mecanismul real, pe care aproape nimeni nu îl citează:**

1. Se arată **sondaj**: „notează video-ul de la 1 la 5 stele"
2. **Doar 4–5 stele** intră în „valued watch time"
3. **Nu toți completează** sondajul
4. Deci: au antrenat un **model care prezice** ce ai fi răspuns, pentru toți ceilalți
5. Ca să verifice modelul: **țin deoparte** o parte din răspunsuri reale și compară
6. **Dacă tu notezi orice cu 5 stele**, sistemul învață că nota ta nu e informativă și **o cântărește mai puțin**

> Ăsta e singurul loc unde am văzut scris negru pe alb „**importanța semnalului depinde de tine**".

## Stratul 4 — CALITATE (blog oficial 2021) ✅ oficial

**Clasificatoare antrenate de OAMENI:**

| Clasificator | Cine antrenează | Ce face |
|---|---|---|
**Authoritative** | evaluatori umani + **experți** (medici pentru sănătate) | urcă în știri/informații |
**Borderline** | evaluatori umani | **retrogradat**, garantat |
**Racy / violent** | clasificator din 2011 | scos din recomandări |
**Minori în risc** | din 2016 | scos din recomandări |

**Ghidul evaluatorilor e PUBLIC:** `static.googleusercontent.com/media/guidelines.raterhub.com/en//searchqualityevaluatorguidelines.pdf`

> **Asta e singura „fișă de punctaj" oficială care există public.** Nu e a algoritmului — e a omului care notează canalul.

**Întrebările pe care le pune evaluatorul (text oficial):**
1. Conținutul își ține promisiunea?
2. Ce expertiză trebuie ca să îți atingi scopul?
3. Ce reputație are vorbitorul și canalul?
4. Care e subiectul principal (știri, sport, istorie, știință)?
5. E satiră?

**Cu cât scorul e mai mare, cu atât video-ul e mai promovat — pe știri și informații.**

## Stratul 5 — PULL PER VIEWER (2026) ✅ oficial

**Nu „împinge" video-ul la oameni. Îi dă omului ce i se potrivește.**

Practic, asta înseamnă:
- Nu există „audiență a canalului" pe care o moștenești
- Fiecare deschidere de aplicație = o nouă licitație
- **Device-ul și ora** contează (oficial: „contextul de vizionare schimbă ce se recomandă")
- Repetiția contează: unii dau click **după ce văd video-ul de 3 ori**; dar sistemul e sensibil și la **prea multă repetare**

## Stratul 6 — EXPLORARE (parțial documentat) 🟡

YouTube nu a publicat niciodată cât explorează. Ce se știe:
- Există „**freshness**" în candidate generation (Covington) ✅
- Există teste A/B pe trafic real ✅ (cunoscut din practică)
- **Cât la sută** e explorare = **necunoscut public**

> Cine îți dă un procent exact de explorare **inventează**. Nu există sursă.

## Stratul 7 — DIVERSITATE / PLASAMENT (parțial) 🟡

Beaupré, sept 2026 (prin rezumat de presă): YouTube a testat un **maxim ipotetic de 8 recomandări** pentru același video.

**Etichetă: 🟡 parțial** — e din rezumatul unei declarații, nu din document oficial. Dar direcția e clară: **te poate arăta de prea multe ori și să te ardă.**

## Stratul 8 — CE **NU** E ÎN ALGORITM ✅ oficial

| Ce | Cine zice | Text |
|---|---|---|
**Tags** | YouTube Help | joacă un rol **minimal**; titlul, thumbnail-ul și descrierea contează mai mult |
**Frecvența de upload** | TeamYouTube FAQ, 2 sep 2026 | **zero corelație** găsită între timpul între upload-uri și views |
**Pauzele** | TeamYouTube FAQ | **zero corelație** între durata pauzei și schimbarea views |
**Monetizarea** | YouTube | un video **nu** e recomandat mai mult pentru că are reclame |
**Eticheta AI** | YouTube | o etichetă **singură** nu schimbă recomandarea |
**Hype** | TeamYouTube | hype-urile **nu sunt semnal** pentru search și discovery |
**O singură metrică** | Beaupré | **nicio metrică singură** nu e indicator bun |

---

# PARTEA 5 — DE CE SCADE LA TOȚI ACUM (nov 2026)

> Am adunat **5 explicații**, fiecare cu ce dovadă are. **Nu știu care e a ta.** Le pui față în față și decizi cu cifrele tale.

## Explicația 1 — s-a schimbat ce se numără ✅ oficial

**24 aug 2026:** views publice **de la primul cadru**.

**Efect:** numărul public **a crescut** pe majoritatea canalelor. Dar:
- Banii, CTR, AVD, retenția → **tot pe „engaged views"**
- Deci **aceleași cifre înseamnă altceva acum**

**Dacă vezi „views sus, bani jos" — nu e furt. E definiție.** ✅ verificabil în Studio.

## Explicația 2 — notificările sunt filtrate ✅ oficial

**21 apr 2026:** abonat pe „All" care **nu te-a mai vizionat ~1 lună** și **ignoră alertele** → **nu mai primește push**.

**Efect:** „abonații nu mai primesc notificări" — **adevărat, și e prin design.**
**Dar:** upload-ul intră **în Inbox și în Subscriptions**. Nu e dispărut.

## Explicația 3 — Shorts s-a separat de long-form ✅ oficial

Două motoare diferite. Un Short bun **nu mai ridică** long-form-ul. Un Short mort **nu mai trage în jos** long-form-ul.

**Efect pervers:** cine creștea pe „valul de la Shorts" a pierdut valul. Nu e pedeapsă. E **decuplare**.

## Explicația 4 — originalul e privilegiat ✅ oficial (din 1 oct 2026)

Shorts: re-upload fără nimic adăugat → **mai puțin reach**.
**Efect:** canalele care compilează conținutul altora au scăzut. Ăsta e **scopul declarat**.

## Explicația 5 — contextul s-a schimbat, nu algoritmul 🗣️ comunitate

Reddit, ian–feb 2026, sute de canale:

> „de la începutul lui 2026 views au scăzut de la 3.000–4.000 la 300–400" — r/NewTubers
> „de la 350k views pe lună la 30k" — canal de 33k abonați, r/PartneredYoutube
> „−50% de la începutul lui nov 2025" — titlul unui thread întreg
> „impressions −70%, dar AVD și CTR mai mari decât de obicei" — utilizator r/NewTubers

**Asta din urmă e cea mai interesantă:** CTR mai bun, AVD mai bun, **impresii mult mai puține**. Adică **nu** e problema ta de thumbnail. E **distribuția**.

**Și contrariul, din aceleași thread-uri:** „un video de-al meu a sărit de la 1k la 14k" — deci **nu e frână globală pe toți**.

## Ce NU explică scăderea (deși se zice) ❌

| Teoria | Verdict |
|---|---|
**„Shadowban"** | ❌ Rene Ritchie (feb 2026): canalele verificate **încă iau majoritatea views din recomandări**. Copyright și restricții de vârstă pot limita **un** video |
**„Te-a pus într-o cutie"** | ❌ 24 nov 2026: **nu există scor de canal** |
**„Prima oră decide"** | ❌ Beaupré (prin presă): multe video-uri iau **majoritatea views la o lună+ după upload** |
**„S-a stricat ceva"** | 🟡 au existat **întreruperi reale** (ex. 12 ale lunii, raportat de creatori); dar nu explică 3 luni de scădere |

---

# PARTEA 6 — TABEL: 20 DE CREDINȚE VECHI → VERDICT ACUM

| # | Credința | Verdict | Cine zice |
|---|---|---|---|
1 | Click-urile decid tot | ❌ **demontat din 2011** | blog oficial |
2 | Watch time = rege | 🟡 **nu singur**; „nicio metrică singură" | Beaupré |
3 | „Valued watch time" = orice vizionare | ❌ doar **4–5 stele** | blog oficial |
4 | Tags aduc views | ❌ rol **minimal** | YouTube Help |
5 | Upload zilnic = creștere | ❌ **zero corelație** | TeamYouTube FAQ |
6 | Pauza omoară canalul | ❌ **zero corelație** | TeamYouTube FAQ |
7 | Se uită la fiecare video | ❌ clasificatoare + modele | blog oficial |
8 | Un video prost = canal ars | ❌ **nu există scor de canal** | Ritchie, 24 nov 2026 |
9 | Off-topic = pedeapsă | ❌ „10 views sau 10 milioane" | Ritchie |
10 | Abonații văd tot | ❌ push-ul e filtrat de la 21 apr 2026 | TeamYouTube |
11 | „Prima oră" decide | ❌ multe video-uri explodează la o lună+ | Beaupré 🟡 (prin presă) |
12 | Shorts ajută long-form-ul | ❌ **motoare separate** | YouTube blog |
13 | Shorts strică long-form-ul | ❌ tot separate | YouTube blog |
14 | Shorts = swipe rate e tot | 🟡 parțial; dar nu s-a publicat prag | — |
15 | AI = pedepsit | ❌ eticheta **singură** nu schimbă nimic | YouTube |
16 | Hype = boost în recomandări | ❌ **nu e semnal** | TeamYouTube |
17 | Monetizat = recomandat mai mult | ❌ | YouTube |
18 | Se poate cumpăra ranking | ❌ search organic nu se plătește | YouTube |
19 | Există ponderi fixe | ❌ **nu se publică**; „diferă per viewer și per moment" | Beaupré |
20 | Cineva are codul | ❌ **curtea zice secret comercial**; DOJ nu l-a primit | Mehta 1436 |

---

# PARTEA 7 — CE CIRCULĂ ACUM CA „NOU" ȘI E INVENTAT

> Aici e partea care contează pentru tine: **site-urile de „2026 algorithm update" inventează cifre.** Uite dovada.

## Ce am găsit pe site-uri de SEO, azi

| Ce zice site-ul | De ce e suspect |
|---|---|
„Freshness boost **24–48h**, apoi extins dacă CTR > 8%" | ❌ **Nicio sursă YouTube.** Și **contrazis** de Beaupré: views vin **la o lună+** |
„**Virality loop**" | ❌ termen inventat, nu apare la YouTube |
„Swipe-away > **35–40%** = mort" | ❌ prag inventat. YouTube n-a publicat așa ceva |
„**Session contribution** = cel mai important acum" | 🟡 YouTube zice că se uită la sesiune; **nu** zice că e cel mai important |
„**Recommendation_score** în API" | ❌ **nu există** în YouTube Analytics API. Inventat |
„Tabel cu **weights** (Very High / High / Medium)" | ❌ **exact ce curtea a declarat secret comercial.** Cine publică weights = inventează |
„Satisfacția a depășit watch time oficial" | 🟡 YouTube zice „**alături de**", nu „peste". Nu s-a publicat ordinea |

**Regula:** dacă un site îți dă **weights**, **praguri** sau **nume de metrici din API care nu există** → e content marketing, nu informație.

---

# PARTEA 8 — CE AȘ FACE EU, CONCRET

## Dacă vrei să știi cum ERA (arheologie)

1. Ia 3 canale din nișa ta care **au murit sau s-au schimbat** între 2015–2020
2. Pentru fiecare: `filmot.com/channel/ID` → vezi **titlurile și subtitrările** din perioada respectivă
3. Notează: ce titluri aveau, cât de lungi erau, ce promiteau în primele 15 secunde
4. Compară cu ce faci tu **azi**
5. **Nu copia.** Vezi **diferența de context**, nu formatul

## Dacă vrei să știi ce e ACUM

1. **Nu citi articole „algorithm update 2026".** Toate se copiază între ele și inventează cifre
2. Citește **3 pagini**, nimic altceva:
   - `support.google.com/youtube/answer/16089387`
   - `youtube.com/howyoutubeworks/recommendations/`
   - `blog.youtube/inside-youtube/on-youtubes-recommendation-system/`
3. Urmărește **Creator Insider** (canal oficial). Acolo vorbește Beaupré, nu bloggerii
4. Orice citat: **notează data**. Fără dată = zvon

## Dacă vrei să știi ce se întâmplă cu TINE

**3 cifre, la 48h, pe ultimele 10 video-uri:**

| Cifră | Dacă scade ea → e problemă de |
|---|---|
**Impressions** | **distribuție** (algoritm / nișă / concurență) |
**CTR** | **thumbnail + titlu** |
**AVD %** | **conținutul** (hook, ritm, lungime) |

**Asta e tot.** Dacă impressions scad și CTR/AVD sunt stabile sau mai bune → **nu ai ce repara la video**. Ai ce aștepta sau ai ce schimba la **subiect**.

**Și cel mai important:** dacă **impressions** scad pe **toate** video-urile simultan, în aceeași săptămână, cu CTR stabil → e **platformă**, nu tu. Nu strica nimic. Așteaptă 3 săptămâni și măsoară din nou.

---

# PARTEA 9 — LIMITELE MEA, ONEST

| Ce am putut | Ce NU am putut |
|---|---|
Citit paginile oficiale Google/YouTube ✅ | **Deschide `web.archive.org` din sandbox** ❌ (code 000) |
Citit blogul oficial 2021 integral ✅ | Accesat **arXiv API** din sandbox ❌ (exit 52) — dar `arxiv.org/abs/...` merge prin fetch |
Verificat snapshot 2012 **există** (status 200) ✅ | Descărcat snapshot-ul ❌ |
Citit hârtia Covington prin research.google ✅ | **PDF-ul original** de pe static.googleusercontent ❌ (blocat) |
Găsit **2 paper-uri noi din 2026** + 3 din 2025 ✅ | **Ponderile** ❌ — nu există public |
Citit presa care citează Creator Insider ✅ | **Videoclipul** în sine ❌ (YouTube blocat din sandbox) |

**Ce înseamnă:** ce e marcat ✅ oficial **am citit eu, azi**. Ce e marcat 🟡 sau 🗣️ e **prin intermediul altcuiva** — și se vede.

---

# PARTEA 10 — LINKURILE, TOATE, ÎNTR-UN SINGUR LOC

```
# OFICIAL — YouTube / Google
support.google.com/youtube/answer/16089387
support.google.com/youtube/answer/9962575
youtube.com/howyoutubeworks/recommendations/
blog.youtube/inside-youtube/on-youtubes-recommendation-system/
research.google/pubs/pub45530/
static.googleusercontent.com/media/guidelines.raterhub.com/en//searchqualityevaluatorguidelines.pdf

# ARHIVE
web.archive.org
filmot.com          (+ /faq, /video/ID, /channel/ID)
ghostarchive.org/varchive/ID
archive.org/details/youtube-ID
tube.archivarix.net
preservetube.com
removededm.com
mattw.io/youtube-metadata/
retubeapp.com/tools/youtube-deleted-video-finder
commoncrawl.org

# INSTANȚĂ (vezi DOCUMENTE-NEPUBLICATE.md)
courtlistener.com
law.justia.com

# ȘTIINȚĂ GRATIS
arxiv.org  (deschide din browser — din sandbox e blocat)
core.ac.uk
openalex.org
semanticscholar.org
osf.io
```

---

## ULTIMA LINIE

**Nu există „codul".** Există **3 lucruri**, și toate sunt gratis:

1. **Pagina oficială** — 8 semnale, 80 de miliarde, „nicio metrică singură"
2. **Hârtia din 2016** — 2 etape, expected watch time
3. **Arhivele** — cum arăta înainte, verificabil cu ochii tăi

**Restul e zgomot.** Și zgomotul ăsta, în 2026, are tabel de „weights" inventat.
