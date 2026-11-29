# CINE ZICE CĂ ȘTIE CODUL + TOATE SITE-URILE + TOATE GRUPURILE

**Regula:** nu confirm, nu infirm. Arăt **cine pretinde ce**, **ce e verificabil**, și **unde e granița**.

---

# PARTEA 1 — GRANIȚA CARE TREBUIE ÎNȚELEASĂ PRIMA

**Asta e cel mai important lucru din fișier. Citește-l de două ori.**

YouTube are **două lucruri complet diferite**:

| | Ce e | Poți citi codul? |
|---|---|---|
**CLIENTUL** | aplicația, site-ul, player-ul, API-ul | ✅ **DA.** E JavaScript/APK. Se decomfilează. |
**RANKING-UL** | ce decide ce vezi în Home, Suggested, Search | ❌ **NU.** Rulează pe serverele Google. Nu iese niciodată. |

**Traducere brutală:**

> **Nimeni nu are codul algoritmului de recomandare.** Nu e ascuns — **nu e la vedere niciodată**. Nu pleacă din datacenter.

**Ce poți citi din client:**
- cum se descifrează streamurile (semnătura)
- ce endpoint-uri există (`/youtubei/v1/player`, `/youtubei/v1/browse`)
- ce **câmpuri** trimite clientul către server (view, watch time, like, etc.)
- ce **răspunsuri** primește (lista de video-uri recomandate)

**Ce NU poți citi:**
- **de ce** un video e pe poziția 3 și altul pe 40

**Ce poți face cu ce citești:** vezi **ce semnale trimite** clientul. Asta e aproape de „ce contează". Dar **ponderile** le știe doar serverul.

**Asta e granița.** Tot ce urmează e fie **sub** graniță (real), fie **peste** (speculație).

---

# PARTEA 2 — CINE PRETINDE CĂ A SPART ALGORITMUL

## 2.1 ⭐ MATT GIELEN — cel mai serios

**Cine e:** fost VP Programming la **Frederator Networks** (cea mai mare rețea de animație din lume). Consultant pentru **Netflix, Nickelodeon, MTV, Comedy Central**.

**Ce a făcut:** o serie de 3 părți, „Reverse Engineering The YouTube Algorithm", publicată în **Tubefilter** (2016–2018), plus rapoarte „Cracking YouTube" (2017, 2020).

**Sursa primară (academică, peer-reviewed, GRATIS):**
`jgillenw.com/cikm2018.pdf` — **„Practical Diversified Recommendations on YouTube with Determinantal Point Processes"** — CIKM 2018

### Ce a găsit, concret

**1. Algoritmul promovează CANALE, nu video-uri.**
> „Algoritmul YouTube e proiectat să promoveze **CANALE, nu video-uri individuale**. Dar folosește **VIDEO-URI** ca să promoveze **CANALE**."

**2. „View Velocity" — cel mai important semnal descoperit de el**
> „Când analizam view velocity, am găsit că viewership-ul total crește **exponențial** cu procentul de abonați care se uită în primele 48h."

> „Cu o acuratețe de **92%** puteam prezice dacă un video va merge bine, bazat pe View Velocity."

**3. Fereastra de evaluare: 1 zi, 2 zile, 7 zile, 30 de zile**
> „Corelație puternică între views la 7 zile și performanța la 30 de zile. Asta sugerează că algoritmul se uită la **mai multe perioade**: 1 zi, 2 zile, 7 zile, 30 de zile."

**4. DPP Optimizer — al treilea filtru mare**
> „Am văzut introducerea **DPP optimizer**, încercarea Google de a crea 'diversitate' în feed. **E o schimbare structurală masivă.**"

Ce face DPP, în cuvinte simple: **nu-ți dă 10 video-uri la fel de bune. Îți dă 3 bune și diferite.** Pentru că te plictisești de 10 la fel, chiar dacă fiecare e bun.

**5. Semnalele explicite sunt proaste. În afară de sondaje.**
> „În lucrare ei spun că **semnalele explicite nu sunt foarte bune** de la vieweri, **cu excepția sondajelor**. Nu poți fi sigur de acuratețea răspunsului lor. Deci caută semnalele pe care **nu crezi conștient că le trimiți** — pe ce ai dat click, pe ce thumbnail."

**6. Butonul Dislike n-a fost folosit pentru ce crezi**
> „M-au întrebat: luați în calcul like-uri și dislike-uri? Ei zic 'da, luăm în calcul ce le place și ce nu'. Dar **ce înseamnă** like/dislike — engagement explicit sau **semnale implicite**?"

**7. „Algorithm Score" — 15 semnale, cu ponderi estimate**
A construit un scor din 15 factori, cu cele mai bune estimări de ponderi. **Nu sunt ponderile reale** — sunt estimate. El o spune.

### ⚠️ Critica academică a lui Gielen — CEA MAI VALOROASĂ PARTE

Există o lucrare academică despre oameni ca el: **„Algorithmic Experts: Selling Algorithmic Lore on YouTube"**.

> „**algorithmic lore: un amestec de presupuneri informate de date, țesute într-o narațiune subiectivă.**"
>
> „Experții se văd pe ei înșiși ca **adversari ai YouTube**, pentru că pretind că dezvăluie semnale algoritmice ascunse. **Dar există o tensiune**: munca lor îi învață pe creatori să fie **complici** cu YouTube și cu modelul lui de business."

> „Gielen observă că poate **cerni** îndrumările YouTube și determina care afirmații sunt adevărate: **'pun o mulțime de informații, unele dezinformare, cum le place lor să facă'**."

> „Afirmațiile de genul ăsta sunt **strategii de auto-branding**."

> „Datele sunt trase dintr-un **colț foarte specific al YouTube** — unul simbolic alb și masculin."

**Traducere, fără menajamente:**

| Ce face Gielen | Ce zice academia |
|---|---|
Date reale ✅ | Dar dintr-un **singur** canal/rețea |
Corelații reale ✅ | Prezentate ca **reguli** |
Critică YouTube ✅ | Dar **vinde consultanță** |
92% acuratețe ✅ | Pe **datele lui**, pe **canalul lui** |

**El e cel mai bun din categorie. Și tot e „lore".**

## 2.2 MATPAT (Game Theorists) — celălalt „expert"

**Cine e:** canal cu **11.014.692** abonați. Rulează **Theorist Media**, firmă de consultanță pe algoritm.

**Ce face:** videoclipuri despre algoritm, cu milioane de views. Analize pe „thinking person's gaming".

**Aceeași critică academică îl include.** La fel: date reale + narațiune + consultanță plătită.

**Diferența față de Gielen:** Gielen publică în **Tubefilter** și are paper CIKM. MatPat publică **videoclipuri**.

## 2.3 CINE A SPART CODUL REAL — aici e cinstit

Ăștia **nu pretind** că știu ranking-ul. Decodifică **clientul**.

| ⭐ | Repo / Om | Ce a spart |
|---|---|---|
**211.433** | `yt-dlp/yt-dlp` | tot clientul. Extrage stream, semnătură, formate |
**5.447** | `LuanRT/YouTube.js` | **InnerTube** — API-ul intern al YouTube |
**601** | `zerodytrash/YouTube-Internal-Clients` | ⭐ **„descoperă CLIENȚI API ASCUNȘI ai YouTube"** — research pur |
**518** | `tombulled/innertube` | InnerTube în Python |
**26** | `NebelNidas/yt-re` | **„suite de reverse engineering pentru aplicația Android YouTube"** |
**6.151** | `z-huang/InnerTune` | client YouTube Music |
**3.840** | `Flow-Tube/Flow` | client cu **recomandări LOCALE** (nu ale YouTube) |

### Blogul care explică MECANISMUL

`tyrrrz.me/blog/reverse-engineering-youtube-revisited`

> „Când rulează în browser, procesul de descifrare e făcut de player, folosind instrucțiunile din el. **Setul exact de operații de cifrare și ordinea lor se schimbă cu fiecare versiune**, deci singura cale de a reproduce procesul e să descarci codul sursă al player-ului și să extragi implementarea."

> „Caută `a=a.split("")` — te duce la primul pas al procesului de descifrare."

> „YouTube nu se bazează pe versiunea player-ului, ci pe o valoare specială numită **`signatureTimestamp`**. Valoarea asta e folosită ca **sămânță aleatoare** pentru a genera algoritmul de cifrare."

**Ce e fascinant aici:** YouTube **cifrează** chiar și linkul către video, cu o cheie derivată dintr-un număr care se schimbă. Și comunitatea îl sparge la fiecare versiune.

**Dar atenție:** asta e despre **livrarea video-ului**. **Nu are nicio legătură cu ranking-ul.**

## 2.4 CINE A SPART DATELE, NU CODUL — cel mai aproape de adevăr

### STA 6 — cel mai serios studiu găsit

**Cine:** un dev care a publicat pe dev.to, 21 noiembrie 2026.

**Ce a făcut:**
- **2.193 Shorts** de pe **137 canale**
- **139 perechi** viral vs. flop **în același canal** (elimină bias-ul de abonați)
- **18 Shorts de aur** (100K–11M views)
- **475 video-uri long-form**

**Rezultate, cu cifre:**
| Model | Date | Performanță |
|---|---|---|
**A** (packaging & timing) | 2.193 Shorts / 137 canale | **ROC-AUC 0.7768** (95% CI: 0.726–0.825) |
**B** (pairwise rank) | 139 perechi / 37 canale | **64,1–64,9%** win rate pe canal nevăzut |
**C** (centroid de aur) | 18 Shorts virale | audit pe fiecare mp4 |

**Ce a găsit concret:**
> „**Climax Cold-Open** (hook de 2,6s + sub-bass): tai cel mai tare moment vizual/audio la **t=0.00s** — crește retenția."
>
> „**Zero Dead Air**: chiar și **0,8 secunde** de tăcere scad durata medie de vizionare."
>
> „Normalizează crest factor la **~2,3–2,5**, **−18 LUFS**, loop-uri de 24–34s."

**De ce e ăsta mai credibil decât un guru:** are **ROC-AUC**, are **interval de încredere**, are **grup de control** (perechi în același canal). Ăsta e limbaj de om care știe ce face.

**Dar:** e **Shorts**, nu long-form. Și **0,78 AUC** nu e 0,95. Adică **ghicește bine, nu perfect**.

### HookLab — spargerea unei unelte, nu a YouTube

**Cine:** Samin Yasar, pe X, 2 noiembrie 2026.

> „M-am oprit din plătit **$360 pe an** pentru o unealtă YouTube. **Am făcut reverse engineering cu AI** și acum oricine o poate rula pe propriul calculator. Se numește **HookLab**."

> „Am desfăcut unealta plătită cu REA (reverse engineering assistat) și am reconstruit-o cu agenți AI. **Nu conține cod, active sau date din unealta originală.**"

**Ce face:** bibliotecă de video-uri „outlier", scor vs. media canalului, titluri modelate pe outlieri reali.

**GitHub:** `Samin12/hooklab`

**De ce e relevant pentru tine:** ăsta e **modelul**. Dacă o unealtă costă $360/an și folosește doar date publice, **poți să o reconstruiești**. Nu-ți trebuie codul YouTube — îți trebuie **datele publice + logică**.

## 2.5 CINE DOAR PRETINDE — fără date

| Cine | Ce pretinde | Ce are |
|---|---|---|
**„YouTube Hustlers"** (Discord, 319) | „viral niches, YouTube guides, **behind-the-scenes algorithm tricks**" | nimic |
**„What is Algorithm"** (Discord, 20) | „dedicat algoritmului YouTube" | 20 de oameni |
**Orice video „SECRETS THEY DON'T WANT YOU TO KNOW"** | secrete | „fă video bun, thumbnail bun, fii interesant" |
**Orice curs „0 → 1000 în 30 zile"** | sistem | generic |

**Citatul care le definește pe toate:**
> „**Nu există 'SFATURI SECRETE'. E doar ce ai listat acolo**, dar nu sunt noi sau secrete."
> — JaYesJaYesJa, r/NewTubers

---

# PARTEA 3 — CE E CHIAR VERIFICABIL (documente reale)

**Astea sunt lucruri pe care le poți deschide și citi. Nu teorii.**

| Document | Ce e | Link |
|---|---|---|
⭐ **CIKM 2018 DPP** | paper peer-reviewed despre diversitatea în feed | `jgillenw.com/cikm2018.pdf` |
⭐ **Deep Neural Networks for YouTube Recommendations** | paper-ul Google din 2016, **baza a tot** | `research.google.com/pubs/archive/45530.pdf` |
**Reverse Engineering Part I** | Tubefilter 2016 | `tubefilter.com/2016/06/23/reverse-engineering-youtube-algorithm/` |
**Cracking YouTube 2017** | slide-uri cu date | `slideshare.net/MattGielen/cracking-you-tube-in-2017` |
**Algorithmic Experts (critica)** | paper academic despre guru | ResearchGate 338730674 |
**Brevet US10133809B1** | brevet Google pe ranking | Google Patents |
**yt-dlp / YouTube.js** | cod real, citibil | GitHub |

**Paper-ul Google din 2016 zice, textual:**
> „Cele mai importante semnale sunt cele care descriu **interacțiunea anterioară a utilizatorului cu item-ul** și cu item-uri similare... De exemplu, **istoricul utilizatorului cu canalul care a urcat video-ul** — câte video-uri a văzut de la canalul ăsta?"

> „Exemplele de training sunt generate din **toate vizionările YouTube** (chiar și cele embedded pe alte site-uri), nu doar din recomandările noastre. Altfel ar fi foarte greu ca **conținut nou să apară**."

> „Observăm constant că utilizatorii preferă **conținut proaspăt**, deși nu în detrimentul **RELEVANȚEI**."

**Astea sunt citate directe din paper-ul Google.** Nu interpretări.

**Și brevetul** — `US10133809B1` — e tot Google. Brevetele sunt **publice prin lege**.

---

# PARTEA 4 — TOATE SITE-URILE (complete)

## 4.1 OFICIAL — gratis, cel mai important

| Site | Ce dă |
|---|---|
**studio.youtube.com** | ⭐ datele tale reale. **Singurul adevăr.** |
**youtube.com/analytics** | |
**Creator Insider** (canal) | schimbările, de la echipa YouTube |
**support.google.com/youtube** | documentația |
**research.google** | paper-urile Google |

## 4.2 GRATIS — date publice

| Site | Ce e | Verdict |
|---|---|---|
**socialblade.com** | cel mai vechi, istoric pe zile | ✅ istoric. ❌ estimări de bani (pure ghiciri) |
**viewstats.com** | ⭐ **făcut de echipa MrBeast.** outleri, thumbnails | ✅ cel mai bun gratis |
**playboard.co** | top-uri, leaderboards, VTuber | ✅ |
**livecounts.io** | contor în timp real | ✅ |
**livecounts.org** | widget-uri embeddable | ✅ |
**1of10.com** | ⭐ **outlieri** — video-uri care bat media canalului | ✅ free tier real, paid de la $19 |
**nox influencer** | influencer marketing | 🟡 |
**disboard.org** | directoare Discord | ✅ |

## 4.3 CU BANI — în ordinea raportului calitate/preț

| Site | Preț | Ce dă | Verdict |
|---|---|---|---|
**Morningfame** | **$4,90/lună** | keyword research pentru canale mici | ✅ **cel mai ieftin util** |
**1of10** | **$19/lună** | outlieri, monitorizare | ✅ |
**vidIQ** | gratis / **$19/lună** | keyword, trend, audit | 🟡 repetitiv |
**TubeBuddy** | gratis / paid | A/B, bulk edit | 🟡 |
**OutlierKit** | **$49/lună** | outlieri + titluri scorat | 🟡 |
**ViewStats Pro** | **$49,99/lună** | outlieri, istoric thumbnail | 🟡 |
**Social Blade Bronze** | **$59,99/an** | API | ✅ ieftin |
**OverseerOS** | **$79/lună** | strategie din research | ❌ prea scump la faza ta |
**ChannelCrawler** | **$99/lună** | găsești creatori + emailuri | ❌ |
**Spotter Studio** | — | idei, outlieri | 🟡 pentru canale stabilite |
**Influessque** | **$249/lună** | sponsori | ❌ |
**Thumblytics** | **$999/lună** | 4 teste | ❌ absurd |
**HypeAuditor** | custom | fraud detection | ❌ enterprise |
**Tubular Labs** | custom | enterprise | ❌ |
**ChannelMeter** | custom | MCN-uri | ❌ |

**Regula mea:** sub $50/lună = poate. Peste = nu la faza ta.

## 4.4 SITE-URI CARE MERITĂ CITITE (bloguri cu date, nu vând vise)

| Site | De ce |
|---|---|
**outlierkit.com/resources** | ⭐ au comparații oneste între unelte, inclusiv ale lor |
**1of10.com/blog** | ⭐ „how to see analytics of other channels" — onest despre limite |
**gyre.pro/blog** | articole tehnice bune |
**thehiveindex.com** | ⭐ **director de comunități** — 33 servere content creation, actualizat |
**disboard.org** | director Discord, cu tag-uri și număr de membri |
**dev.to** | ⭐ oameni care publică studii reale (STA 6) |
**tyrrrz.me/blog** | reverse engineering explicat |
**reddit.guide** | hartă de subreddit-uri înrudite |

## 4.5 SITE-URI DE EVITAT

| Tip | De ce |
|---|---|
**„Buy views / subs"** | Partea 3 din fișierul anterior |
**„TubeBuddy vs vidIQ"** de pe site-ul lor | fiecare se declară câștigător |
**Cursuri „0 → 1000"** | generic, $247 |
**„Hack-uri" cu nume de brand** | reclamă ascunsă |

---

# PARTEA 5 — TOATE GRUPURILE (complet, cu cifre)

## 5.1 DISCORD — mari (5.000+)

| Grup | Membri | Link |
|---|---|---|
**OBS Community** | **250.000** | — |
**YouTube Creator Café** | **73.785** | `discordbotlist.com/servers/youtubers/join` |
**StreamScheme** | **69.000** | — |
**discord.gg/youtube** | **59.854** | `discord.gg/youtube` |
**YouTube Product Community** | **53.000** | — |
**Content Creators** | **43.739** | `discordbotlist.com/servers/contentcreators/join` |
**YouTube Creator Lounge** | — | disboard |

## 5.2 DISCORD — medii (500–5.000) ⭐ cele mai utile

| Grup | Membri | Link | De ce |
|---|---|---|---|
**Content Creators Cabin** | **3.830** | — | „locul unde se învață" |
**Small Creator Club** | **3.011** | `discord.gg/scclub` | feedback, nu s4s |
**Small Youtubers Support** | **3.023** | `discord.gg/MZcKu7yG74` | review la canal |
**YouTube Squad** | — | disboard | îmbunătățire, nu spam |
**Youtube Meetup** | — | disboard | creatori mici |
**Underrated Content Creators** | — | disboard | începători |
**Youtube Gamers Alliance** | **1.962** | — | gaming, promo după level 3 |
**Streamers Evolved** | **898** | — | streameri mici |
**TagMango CreatorPad** | **491** | — | sesiuni cu creatori mari |

## 5.3 ⭐ DISCORD — mici (sub 500). Aici e marfa.

| Grup | Membri | De ce e mai bun |
|---|---|---|
**Kan Do Creators (KDCC)** | **2.500+** | Andrew Kan: 6k → 530k, **13 butoane** |
**YouTube Hustlers** | **319** | ⚠️ dar e „algorithm tricks" |
**TheSyndicateGG** | **208** | creatori + designeri |
**The Zenoh Army** | **119** | începători |
**Sludge Island** | **80** | „wholesome", 80 oameni |
**CreatorFix** | **63** | |
**What is Algorithm** | **20** | 20 oameni, doar algoritm. Rol @YouTuber = 100+ subs |
**locked in youtubers** | **11** | ⭐ **11 oameni.** Exact ce zicea tipul cu „sub 10" |

**Regula:** **11 oameni activi > 73.785 inactivi.**

## 5.4 REDDIT — TOATE, cu cifre

| Sub | Membri | Verdict |
|---|---|---|
**r/youtubers** | **351.394** | 🟡 zgomot |
**r/NewTubers** | **213.000** | 🟡 „o glumă" |
**r/SmallYTChannel** | **209.020** | ✅ |
**r/letsplay** | **156.150** | 🟡 |
**r/youtubegaming** | **117.035** | 🟡 |
**r/unknownvideos** | **60.000** | 🟡 descoperire |
**r/CreatorServices** | **63.657** | ⚠️ vânzători |
**r/YTuniversity** | — | ✅ |
**r/YouTube_startups** | **36.000** | ✅ |
**r/aitubers** | **33.948** | 🟡 |
**r/newStreamers** | **26.711** | 🟡 |
**r/GetMoreViewsYT** | **17.000** | 🟡 |
**r/PartneredYoutube** | **15.000** | ✅ **cele mai bune cifre** |
**r/Creator** | **11.575** | 🟡 |
**r/LetsPlayCritiques** | **6.720** | ✅ critici reale |
**r/letsplaycollab** | **6.285** | ✅ colab |
**r/SmallYTChannels** | **3.000** | ✅ **doar sub 3.000 subs** |
**r/youtubestartups** | **3.000** | ✅ |
**r/Sub4Sub** | **11.000** | ❌ **evită** |
**r/PromoteGamingVideos** | — | ❌ |
**r/HighEffortYouTube** | mic | ⭐ **calitatea discuției** |
**r/SmallYoutuber** | **2.000** | ✅ |
**r/DeepIntoYouTube** | — | 🟡 |
**r/ObscureMedia** | — | 🟡 |
**r/findaYouTube** | mic | 🟡 |
**r/ifyoulikeblank** | — | 🟡 |

**Subreddit-urile lor-surori (din bookmark-urile r/NewTubers):**
`r/CreatorServices` (63.657) · `r/Creator` (11.575) · `r/NewTubersEspanol` (2.185) · `r/newStreamers` (26.711) · `r/aitubers` (33.948)

## 5.5 🔒 INVITE-ONLY — cum intri

| Ce | Cum |
|---|---|
**YouTube Creator Community** | 📄 `support.google.com/youtube/answer/12182593` — **te caută ei**, banner în Studio, CPM te contactează |
**YouTube Communities** | invite-only, banner pe canalul tău |
**Skool streaming** | cerere + review, **limitat 300** |
**The Studio** | gratis, cu cerere |
**Grupuri Discord private** | **doar de la un membru**. Stai 2 săptămâni, ajuți, te observă |

**Cum intri unde e cu invitație:**
```
1. Intri în public
2. Stai 2 săptămâni. Nu ceri nimic.
3. Ajuți pe cineva concret (o părere, un screenshot)
4. Te observă
5. Îți dă invitație
```
**Altă cale nu există.**

## 5.6 X / TWITTER — unde se adună creatorii

**📄 Algoritmul X e open-source din ianuarie 2026** (xAI, Phoenix). **Poți citi codul.**

| Semnal | Greutate |
|---|---|
**Like** | ×1 |
**Reply** | **×13,5** |
**Retweet** | **×20** |
**Reply chain cu autorul** | **×75** |
**Dwell 2+ min** | +10 |
**Video nativ** | ×3,4–5 |
**Cont Premium** | ×4–8 reach |
**Link extern** | **deprioritizat** |

**Deci:** nu pui link YouTube în tweet. Îl pui în bio.

**Formule de urmat:** 60% reply-uri la conturi mai mari · 30% postări proprii · 10% quote posts

**Pe cine urmărești:**
- **@SaminXD** — a spart HookLab
- **Paddy Galloway** — „Discord solid pentru data nerds" (dar nu mai urcă pe YouTube)
- oamenii din **comentariile** conturilor mari din nișa ta

## 5.7 TELEGRAM — mort. Confirmat.

---

# PARTEA 6 — TEORIILE: CINE CREde CĂ CONTROLEAZĂ

**Toate, fără verdict.**

| # | Teoria | Cine o susține | Verificabil? |
|---|---|---|---|
**1** | Algoritmul promovează **canale**, nu video-uri | Gielen, 2016 | 🟡 corelație pe 1 canal |
**2** | **View Velocity** = % abonați în primele 48h prezice cu **92%** | Gielen | 🟡 pe datele lui |
**3** | Fereastra e **1, 2, 7, 30 zile** | Gielen | 🟡 |
**4** | **DPP optimizer** = al treilea filtru | Gielen + paper CIKM | ✅ **paper public** |
**5** | Semnalele explicite sunt **proaste**. Doar sondajele bune. | Gielen | 🟡 |
**6** | YouTube zice adevărul + **dezinformare amestecată** | Gielen | ❌ nimeni nu poate dovedi |
**7** | 15 semnale, cu ponderi **estimate** | Gielen „Algorithm Score" | ❌ **sunt estimări** |
**8** | Algoritmul e **AI auto-învățat din 2015**, nici YouTube nu-l înțelege | rezumat video 2h | 🧪 |
**9** | Doar **graficul istoric** contează. Canal nou = catch-22. | RTXBurner25, sept 2026 | 🧪 |
**10** | **Micro-nișe**, nu categorii | raportat 2026 | 🧪 |
**11** | Satisfacția **>** watch time | raportat feb 2026 | 🧪 |
**12** | Impresie = **1,5 secunde** vizibil | raportat 2026 | 🧪 |
**13** | CTR **72h → 24h** | raportat 2026 | 🧪 |
**14** | Homepage **6 → 3** sloturi | raportat 2026 | 🧪 |
**15** | **Gemini** citește frame cu frame | raportat 2026 | 🧪 |
**16** | Scăderea din august = **uBlock Origin** | un tech youtuber | 🧪 foarte specific |
**17** | **Trust score** | 🧪 | 🧪 mecanism plauzibil, nume inventat |
**18** | **Shadowban** | 📄 nu apare oficial | ❌ |
**19** | YouTube poate **prezice** câte views vei lua | Gielen | 🧪 |
**20** | **Toți guru sunt „algorithmic lore"** | paper academic | ✅ **publicat** |

**Ce e comun la 1–7:** sunt de la **aceeași persoană**. Nu e confirmare independentă.

---

# PARTEA 7 — CE AȘ FACE EU CU ASTA

## 7.1 Ce folosesc din Gielen (fără să-l cred)

**Filtrul meu: ce e acțiune, nu credință.**

| Ce zice | Ce fac | De ce |
|---|---|---|
**View Velocity** — % abonați în 48h | măsor asta în Studio, pe canalul meu | **dacă e real, e cel mai bun semnal. Dacă nu, e un număr în plus** |
**Fereastra 1/2/7/30 zile** | mă uit la 7 zile, nu doar 48h | **nu costă nimic** |
**Canale, nu video-uri** | tratez canalul ca un activ, nu video-ul | **are sens indiferent de algoritm** |
**DPP: diversitate** | nu fac 10 video-uri identice la rând | **dacă DPP e real, e crucial. Dacă nu, e oricum o practică bună** |
**Semnalele explicite proaste** | mă bazez pe ce **fac** oamenii, nu pe ce **zic** | **corect metodologic** |
**15 semnale estimate** | **nu le folosesc ca ponderi** | **sunt estimări, el o spune** |

**Ce NU iau de la el:** ponderile. Sunt estimate. El o recunoaște.

## 7.2 Ce iau de la STA 6 (cel mai solid)

| Ce | De ce e credibil |
|---|---|
**Climax la t=0.00** | are **ROC-AUC 0.7768**, interval de încredere |
**Zero dead air, 0,8s** | testat pe 2.193 Shorts |
**−18 LUFS, crest 2,3–2,5** | parametri concreți, măsurabili |
**24–34s loop** | specific |

**Dar:** e **Shorts**. Nu long-form. Și 0,78 AUC = **ghicește bine, nu perfect**.

## 7.3 Ce iau de la HookLab

**Cel mai important lucru din tot fișierul, practic:**

> O unealtă de $360/an folosește **doar date publice**. Un om a reconstruit-o cu AI.

**Traducere:** nu ai nevoie de codul YouTube. Ai nevoie de:
1. **date publice** (viewstats, socialblade, API)
2. **logică** (outlier = video care bate media canalului)
3. **timp**

**Poți construi propriul „outlier finder"** cu `youtube/api-samples` + `yt-dlp`. Nu-ți trebuie abonament.

## 7.4 Ce NU fac

| Nu fac | De ce |
|---|---|
**Nu cumpăr uneltele de $79–999** | plătești pentru date publice + un UI |
**Nu cred ponderile nimănui** | nimeni nu le are. Nici Gielen. |
**Nu intru în „algorithm tricks"** | nimic în spate |
**Nu confund codul clientului cu ranking-ul** | **e granița din Partea 1** |
**Nu învăț din canale care nu mai urcă** | Video Creators, Paddy Galloway — 1 an |

---

# PARTEA 8 — RĂSPUNSUL LA ÎNTREBAREA TA

> **„Cine crede că controlează algoritmul / știe codul sursă?"**

**Nimeni nu are codul de ranking.** Nu e ascuns — **nu pleacă din server**.

**Ce există, în ordinea seriozității:**

```
1. PAPER-UL GOOGLE (2016)          ← citat direct, public
2. PAPER-UL DPP (CIKM 2018)        ← peer-reviewed
3. BREVETUL US10133809B1           ← public prin lege
4. MATT GIELEN                     ← date reale, 1 canal, + narațiune
5. STA 6 (dev.to)                  ← 2.193 Shorts, ROC-AUC, cel mai solid
6. CLIENTUL (yt-dlp, YouTube.js)   ← cod real, dar NU ranking
7. TOȚI CEILALȚI                    ← „algorithmic lore"
```

**Și citatul academic care închide subiectul:**
> „**algorithmic lore: un amestec de presupuneri informate de date, țesute într-o narațiune subiectivă.**"

**Asta se aplică la tot ce ai citit în toate fișierele mele.** Inclusiv la Gielen. Inclusiv la mine.

---

# PARTEA 9 — LINKURI

## Cod real
- github.com/yt-dlp/yt-dlp — 211.433 ⭐
- github.com/LuanRT/YouTube.js — 5.447 ⭐ InnerTube
- github.com/zerodytrash/YouTube-Internal-Clients — 601 ⭐ **clienți API ascunși**
- github.com/NebelNidas/yt-re — 26 ⭐ reverse engineering Android
- github.com/tombulled/innertube — 518 ⭐
- github.com/Samin12/hooklab — unealtă de $360 spartă
- tyrrrz.me/blog/reverse-engineering-youtube-revisited — mecanismul, explicat

## Documente
- research.google.com/pubs/archive/45530.pdf — ⭐ **paper-ul Google 2016**
- jgillenw.com/cikm2018.pdf — ⭐ **DPP, peer-reviewed**
- tubefilter.com/2016/06/23/reverse-engineering-youtube-algorithm/
- slideshare.net/MattGielen/cracking-you-tube-in-2017
- researchgate.net/publication/338730674 — ⭐ **critica academică a guru**
- dev.to/hrlpavan — ⭐ **STA 6: 2.193 Shorts, ROC-AUC**
- support.google.com/youtube/answer/12182593 — invite-only oficial

## Site-uri
- studio.youtube.com — singurul adevăr
- viewstats.com · socialblade.com · playboard.co · 1of10.com
- livecounts.io · livecounts.org
- thehiveindex.com/topics/content-creation/platform/discord/
- disboard.org/servers/tag/youtube-growth
- outlierkit.com/resources
