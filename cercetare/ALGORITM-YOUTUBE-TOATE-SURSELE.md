# ALGORITMUL YOUTUBE — TOATE SURSELE, NEFILTRAT

**Regulă: zero monetizare.** Nu apare nimic despre bani, CPM, reclame, venituri, ads, sponsorizări.
Doar **mecanica**: cum decide YouTube ce video îți arată.

Ce e în fișier: **toate** sursele găsite, inclusiv cele slabe, inactive, moarte sau contrafăcute.
Nu am tăiat nimic pe criteriul „nu e bun". Am tăiat doar ce vorbea despre bani.

---

# PARTEA 1 — SURSE PRIMARE (singurele care spun chiar mecanismul)

Astea nu-s „secrete găsite pe net". Sunt documente ale celor care au construit sistemul.

## 1.1 Covington, Adams, Sargin — „Deep Neural Networks for YouTube Recommendations" (RecSys 2016)

- PDF oficial: https://research.google.com/pubs/archive/45530.pdf
- PDF oglindă (UCSD): https://cseweb.ucsd.edu/classes/fa17/cse291-b/reading/p191-covington.pdf
- ACM: https://dl.acm.org/doi/10.1145/2959100.2959190
- ResearchGate: https://www.researchgate.net/publication/307573656_Deep_Neural_Networks_for_YouTube_Recommendations

**Ce spune exact (cifrele din hârtie):**

- Sistemul = **două rețele neurale separate**, nu una.
- **Etapa 1 — candidate generation**: ia istoricul userului → scoate **sute** de candidați dintr-un corpus de **miliarde**. Aici e doar collaborative filtering grosier. Similaritatea între useri e exprimată prin ID-uri de video vizionate, tokeni de căutare, demografie.
- **Etapa 2 — ranking**: punctează **sute** de video-uri cu features bogate (user × video), scoate **zeci**. Aici intră și „cine a nominalizat candidatul" + scorul sursei.
- **Funnel-ul**: milioane → sute → zeci.
- **Obiectivul de ranking NU e CTR.** E **expected watch time per impression**.
  - Motivul scris negru pe alb: „Ranking by click-through rate often promotes deceptive videos that the user does not complete (**clickbait**), whereas watch time better captures engagement."
- **Trucul matematic**: weighted logistic regression. Pozitivele se ponderă cu durata vizionării, negativele cu 1. Asta face ca `odds ≈ E[watch time]`, deci `E[WT] = P(click) × durata`. **O singură ieșire prezice ambele.**
- **Feature-ul cel mai important**: „**time since last watch**" pe un video **semantic similar** — modelul învață **cadence** (ritmul în care un user consumă un canal/topic). Dacă ai lipsit 3 zile de la un canal, asta contează.
- **Feature-uri cheie din ranking**: „time since last impression" pe canal, „frequency of past impressions", „video age" (`example age` = vârsta exemplarului de training, ca să nu favorizeze trecutul).
- **Churn intenționat**: feature-uri de frecvență a impresiilor trecute ⇒ liste succesive **nu** sunt identice. Dacă ți-a arătat un video și nu l-ai deschis, **îl retrogradează** la următorul refresh.
- **Sampled softmax**: 100 de negative per pozitiv ⇒ ~100× mai rapid.
- **Serving**: approximate nearest neighbor (hashing) pe embedding-ul userului, nu softmax complet.
- **Adâncimea contează**: hârtia arată experimental că straturi mai multe + features heterogene ⇒ MAP holdout mai bun.
- **Concluzia lor**: „There is **more art than science** in selecting the surrogate problem for recommendations" — adică nici ei nu au o formulă, aleg o problemă-proxy („va fi vizionat?") și o optimizează.

**De ce contează**: ăsta e **singurul** document public în care YouTube își descrie arhitectura. Tot restul e derivat din el.

## 1.2 Implementarea hârtiei în cod

- https://github.com/hyez/Deep-Youtube-Recommendations — TensorFlow 2, 109★, dataset MovieLens (nu date YouTube). Rulezi și vezi cum se comportă candidate generation.
- https://github.com/chenxingqiang/YouTube-DNN-RecSys — Python + Scala.
- https://github.com/ogerhsou/Youtube-Recommendation-Tensorflow — 168 forks.

## 1.3 Declarații oficiale YouTube (oameni cu nume, nu „un guru")

### Todd Beaupré — Sr. Director, Growth & Discovery

- Interviu 39 min, 13 capitole: https://ppc.land/ (transcript)
- Beaupré × Rene Ritchie 2025: https://www.searchenginejournal.com/538379/
- **Ce spune:**
  - Recomandările se calculează **per viewer, per sesiune**, la momentul deschiderii — e **pull**, nu **push**. YouTube nu „împinge" video-ul tău în feed-uri.
  - Contează **contextul**: ora, dispozitivul, ce ai făcut în sesiunea respectivă.
  - **Nu există ponderi fixe.** Nu există tabel cu „CTR 20%, AVD 25%". E un model care învață.
  - Cohorte **abonați vs non-abonați** sunt învățate separat — algoritmul tratează diferit un video arătat unui abonat față de unui străin.
  - **Abonații sar ~90% din uploaduri.** CTR în traficul de abonați e ≤10% în mod normal.
  - Jumătate din canale au CTR între **2–10%**. Cifrele „normale" sunt mici.
  - A/B testul de thumbnail se decide pe **watch time**, nu pe CTR.

### „Valued watch time" — Goodrow, 2021

- Sursa: declarații publice + sinteza https://oogw.ai/
- **Ce spune:** obiectivul nu e orice secundă. E timpul din vizionările pe care userii le notează **4–5 stele** în survey. Secundele din vizionările de 1–2 stele **nu** se pun.
- Asta e diferența dintre „watch time" și „**valued** watch time", și e motivul pentru care clickbait-ul funcționează pe termen scurt și moare pe termen lung.

### Shorts = sistem complet separat

- Sursa: Todd Sherman (YouTube), Creator Insider.
- **Ce spune:** Shorts are propriul sistem de recomendare, propriile semnale, propriul „feed". Un video Shorts nu „concurează" cu un video lung în același clasament.
- Consecință: performanța pe Shorts **nu** transferă pe long-form și invers. Sunt două motoare.

### Rene Ritchie — YouTube Liaison

- Activ direct în thread-urile de „shadowban" de pe r/PartneredYoutube, cere exemple concrete.
- Profil: https://www.reddit.com/user/reneritchie
- **Ce spune:** YouTube nu aplică „shadowban"; scăderile sunt din distribuție, nu din pedeapsă. Cere cazuri ca să le ducă înăuntru.

## 1.4 BREVETUL — „Watch Time Based Ranking"

Ăsta e cel mai aproape de „codul sursă" care e public legal.

- US10133809B1: https://patents.google.com/patent/US10133809B1/en
- US9098511B1 (original, granted 4 aug 2015, filed 6 mar 2013): https://patents.google.com/patent/US9098511B1/en
- Inventatori: James Lawry, Bryan M. Kressler, Stanislav Plamenov Angelov, David Elson, Christian Kaiserlian, David Agraz, Jeremy Hylton, Phong Thanh Pham. Asignat: Google.

**Ce descrie exact:**

- Se identifică **sesiuni** pentru un query și se asociază **watch times** ale resurselor vizionate în sesiune cu query-ul.
- Se calculează **watch time signals** pentru resursă × query.
- Scorul `S` al rezultatului devine `S'` printr-o **funcție de watch time**: `S' = f(S, watch time signals)`.
- **Boost** dacă lumea se uită mult, **demote** dacă lumea pleacă repede.
- Watch time-ul se colectează prin **pings** în timpul redării — fiecare ping raportează **punctul din video** la care a ajuns userul. De aici se poate reconstrui **curba de retenție** exactă, nu doar media.
- Sesiunea = lanțul de navigări: rezultate → video 1 → video 2 → video 3. **Se numără toată cascada**, nu doar primul video.
- Brevetul e scris pentru Google Search, dar spune explicit că se aplică și resurselor video și descrie exact YouTube.

**De ce e important**: e singurul loc unde vezi **formula** (chiar dacă generică) a modului în care watch time-ul modifică un scor.

---

# PARTEA 2 — REDDIT (toate firele găsite, cu ID)

## 2.1 Subreddit-urile — cifre reale

| Subreddit | Membri | Stare | Ce e acolo |
|---|---|---|---|
| r/youtube | ~3.3M | activ | news, schimbări, speculație, dar 90% plângeri de useri |
| r/NewTubers | **708k** (+162k/an) | foarte activ | cel mai bun raport semnal/zgomot pentru mecanica de distribuție |
| r/PartneredYoutube | mare | activ | **canal partener obligatoriu** — oameni cu date reale din Studio |
| r/VideoEditing | 520k (+59k/an) | activ | tehnic, nu algoritm |
| r/videography | 450k | activ | tehnic |
| r/youtubers | **341k** (+46k/an) | activ | discuții de canal |
| r/VideoEditors | 72k | activ | tehnic |
| r/editing | 57k | activ | tehnic |
| r/YoutubeAlgorithm | **325** (3 online) | ⚠️ **inactiv** | nume bun, conținut zero. Creat 4 feb 2019, restricted |
| r/Filmmakers | mare | activ | producție |
| r/editors | 110k | activ | tehnic |

Sursă pentru cifre: https://gummysearch.com/tools/subreddit-finder/video-editors/ , https://painonsocial.com/subreddits/video-editors

## 2.2 Firele — r/NewTubers

- **https://www.reddit.com/comments/1cxk572/** — „An unpopular Truth" — mecanica de distribuție explicată fără perdea.
- **https://www.reddit.com/comments/155mfw0/** — „Can someone explain the algorithm" — **cel mai util fir din toate**. Descrie faza **ziua 1 → ziua 2**: YouTube testează pe un eșantion mic, măsoară CTR × AVD, apoi lărgește audiența. Zgomotul din ziua 1 nu prezice ziua 2.
- **https://www.reddit.com/comments/1q9x3ax/** — ian 2026 — discuție recentă despre schimbări.
- **https://www.reddit.com/comments/1oi9m88/** — oct 2025 — „suggested & browsing": **canalele noi primesc test de 100–500 impresii** înainte de orice lărgire. Sub 100 impresii = nu ai fost testat, nu ai fost respins.

## 2.3 Firele — r/PartneredYoutube

- **https://www.reddit.com/comments/1o3iibn/** — perspectiva viewerului, nu a creatorului. Util pentru că arată ce simte cel din fața feed-ului.
- **https://www.reddit.com/comments/1jvyswy/** — „algoritmului nu-i pasă" — contra-narativul la gurii care vând „secrete".
- **https://www.reddit.com/comments/1sz75yo/** — shadowban — val de scăderi **septembrie 2025**.
- **https://www.reddit.com/comments/1nw5euy/** — shadowban — val **august 2025**.
- **https://www.reddit.com/comments/1n43jfe/** — shadowban — discuție apr 2026.
- **https://www.reddit.com/comments/1mt664v/** — shadowban — mărturii multiple, aceleași simptome.
- **https://www.reddit.com/comments/1rgz3tp/** — „impressions flatline" — feb 2026, impresii blocate la zero peste noapte.
- **https://www.reddit.com/comments/1jbvpy6/** — discuție despre distribuție.
- **https://www.reddit.com/comments/1lf5p0r/** — discuție despre distribuție.

**Pattern-ul din toate firele de shadowban** (identic la toți): impresii cad brusc 80–95%, views rămân de la abonați, nimic în Studio nu apare ca „restricție". YouTube neagă. Rene Ritchie colectează exemple.

## 2.4 Cum au fost găsite

Căutare pe: „explain youtube algorithm reddit", „shadowban partneredyoutube", „impressions dropped to zero reddit", „new channel 100 impressions", „youtube algorithm truth reddit".

---

# PARTEA 3 — GITHUB (toate repo-urile găsite, grupate)

## 3.1 Implementări ale hârtiei Google
- https://github.com/hyez/Deep-Youtube-Recommendations — TF2, 109★
- https://github.com/chenxingqiang/YouTube-DNN-RecSys — Python + Scala
- https://github.com/ogerhsou/Youtube-Recommendation-Tensorflow — 168 forks

## 3.2 Reverse engineering pe aplicația YouTube (cel mai „deep" nivel tehnic)
- **https://github.com/NebelNidas/yt-re** — suită de reverse engineering pe **APK-ul YouTube**: mapping-uri de deobfuscation, proto definitions, patch-uri. Ăsta e nivelul la care vezi **ce cheamă aplicația**, nu ce zice presa.
- **https://github.com/inov8ing/youtube-channel-reverse-engineer** — `SKILL.md` care analizează un canal și scoate blueprint de distribuție.
- **https://github.com/Shanecode6/Youtube-Algorithm-** — XGBoost + agenți „viewer" simulați.
- **https://github.com/iciamyplant/Youtube_algorithm_analyse** — disertație (FR), analiză de algoritm.

## 3.3 Scrapere de recomandări (date reale, nu teorie)
- **https://github.com/ErikSandvik/youtube_algorithm_data_scraper** — Playwright + PostgreSQL. Deschide YouTube, **click pe recomandări în buclă**, salvează video/channel/categorie + **poziția în listă** pe fiecare eveniment. Ăsta e modul corect de a măsura algoritmul: urmărești ce ți se recomandă **și pe ce loc**.
- **https://github.com/GregoryStar/Youtube-Recommended-Scraper** — BeautifulSoup, merge din recomandare în recomandare. Autorul notează corect: **bottleneck-ul e timpul de încărcare a paginii**.
- **https://github.com/Video-Recommendation-System/youtube-scraper** — scraper prin API oficial, vechi (2018).

## 3.4 Cercetare academică pe bias și bule
- **https://github.com/Xiaoyu-Xing/youtube-algorithmic-bias** — **University of Iowa**. Creează profile automate, le antrenează pe teme diferite și măsoară ce recomandă YouTube. Automatizare browser + cookie-uri. Ăsta e cel mai apropiat lucru de „experiment controlat pe algoritm" care e public.
- **https://github.com/martinhilbert/YouTube-recommender-bias** — **UC Davis**. 3 studii publicate. Fișierul cheie: `yt_fillhistory.py` — cum să construiești un istoric sintetic ca să testezi ce iese.

## 3.5 Alternative la algoritmul YouTube (îl înlocuiești)
- **https://github.com/NeskireDK/iv-suggest** — motor de recomandare pentru **Invidious** self-hosted. Îți construiește playlist-uri din istoricul tău ⇒ **algoritm sub controlul tău**.
- **https://github.com/tournesol-app/tournesol** — platformă open-source de recomandare video prin **vot comparativ** (Bradley-Terry), nu prin watch time.

## 3.6 Cu ce seamănă
- Topic GitHub: https://github.com/topics/recommendation-engine (315+ repo-uri)

---

# PARTEA 4 — TELEGRAM (verificat, rezultat slab)

## 4.1 Ce există
- **https://t.me/s/algrowww_official** — canal de creator (india, hindi) cu videouri „broke the algorithm". **Nu conține mecanica.** E conținut promo.
- **https://telegragrouplink.com/youtube-subscriber-telegram-group-link/** — listă de **200+ grupuri sub4sub**.

## 4.2 Concluzia onestă
**Nu există grup Telegram serios despre algoritmul YouTube.** Am căutat: „youtube algorithm telegram group", „youtube secrets telegram", „algo youtube telegram channel".

Ce există în loc:
- **sub4sub** — schimb de abonări. Periculos: YouTube detectează engagement neautentic și distribuția scade. Nu e „secret", e rețetă de înmormântare a canalului.
- **canale de „growth"** — reciclează exact ce e în hârtia din 2016 și în declarațiile Beaupré, fără să citeze sursa.

**De ce nu există**: Telegram e mediu închis, fără arhivă publică indexabilă. Discuțiile tehnice reale stau pe GitHub (cod), Reddit (arhivă), HN (arhivă). Pe Telegram nu rămâne nimic căutabil.

---

# PARTEA 5 — DISCORD

| Server | Membri | Ce e |
|---|---|---|
| Small Creators Community | **17.286** | creatori mici, schimb de experiență, discuții de distribuție |
| Creator's Hub | **16.937** | generalist |
| What is Algorithm | **~20** | ⚠️ poartă de intrare: 1K views + 100 subs. Practic gol |
| ~~Gaming the YouTube Algorithm~~ (Aliensrock, 10.7K) | 10.7K | ⚠️ **NU e despre algoritm**. E comunitate de **puzzle games**. Nu confunda |

---

# PARTEA 6 — HACKER NEWS (arhivă tehnică, discuții reale de ingineri)

- **https://news.ycombinator.com/item?id=50319510** — „HackerTube: YouTube built from videos recommended by HN" (oct 2026). Karpathy a strâns date despre ce recomandă HN, nu YouTube. Discuția din comentarii despre **de ce recomandările YouTube par proaste** e cea mai bună parte: utilizatori cu 80–90 de abonamente spun că li se recomandă lucruri deja văzute și vechi de ani.
- **https://news.ycombinator.com/item?id=19523415** — „YouTube's Product Chief on Online Radicalization and Algorithmic Rabbit Holes" (New York Times, 2019). Comentariul cheie (`yuliyp`): recomandările sunt „**ce alte video-uri au vizionat oamenii care au vizionat acest video**" ⇒ efectul de tunel e o consecință a collaborative filtering, nu o decizie.
- **https://news.ycombinator.com/item?id=23859548** — „Mozilla project exposes YouTube's recommendation bubbles" (2020). Comentariul `powersnail` descrie cele **3 strategii** observate: 1) repetă ce ai văzut, 2) recomandă de la canalele pe care le-ai văzut, 3) recomandă video-uri foarte populare. Comentariul `Avamander`: metoda „reverse train" — refresh, marchează topicuri ca plictisitoare, click pe topicuri noi.
- **https://news.ycombinator.com/item?id=21902416** — „YouTube's Rabbit Hole of Radicalization" (arXiv, 2019). Critica din comentarii (`minimaxir`) e importantă: studiul folosește **recomandări logged-out**, deci nu măsoară personalizarea, și încearcă să infirme algoritmi din 2018 cu date 2019 — invalid metodologic.
- **https://news.ycombinator.com/item?id=31385220** — „I Trained My TikTok" (2022). Comentariul `throwaway290`: homepage-ul YouTube se schimbă **imediat** după un video vizionat; YouTube încearcă să listeze **topicurile pe care crede că le preferi** și face câte un homepage separat pentru fiecare.

---

# PARTEA 7 — AUDITURI INDEPENDENTE (date măsurate, nu păreri)

## 7.1 Mozilla RegretsReporter — cel mai mare audit independent

- Raport PDF: https://assets.mofoprod.net/network/documents/Mozilla-Report-YouTube-User-Controls.pdf
- Metodologie cantitativă: https://www.mozillafoundation.org/en/research/library/user-controls/report/meager-and-inadequate-a-quantitative-analysis-of-youtubes-user-controls/
- TechCrunch: https://techcrunch.com/2021/07/07/youtubes-recommender-ai-still-a-horrorshow-finds-major-crowdsourced-study/
- Extensie: RegretsReporter (Firefox + Chrome)
- TechCentral: https://www.techcentral.ie/mozillas-regretsreporter-browser-extension-will-try-to-learn-why-youtube-is-awful/

**Cifre exacte:**
- **22.722** de oameni au donat date. **567.880.195** recomandări colectate (dec 2021 – iun 2022).
- **37.000+** au instalat extensia; **1.162** voluntari din **91 de țări** au raportat **3.362** video-uri „regret".
- Eșantion de **40.000 perechi** de video-uri etichetate manual de asistenți, apoi model ML antrenat pe ele pentru restul.
- **Bad recommendation rate la control: 2,3%.**
- **Niciun control al userului nu oprește nici măcar jumătate** din recomandările nedorite. Cele mai bune (dislike / don't recommend / not interested / remove from history) sunt toate sub 50% eficacitate.
- **43,6%** din recomandările raportate erau **complet nelegate** de video-ul precedent.
- **~9%** din video-urile „regret" fuseseră deja șterse de YouTube.
- **Descoperire cheie**: „remove from history" e semnalul cel mai puternic dintre cele patru — dar tot nu ajunge.

## 7.2 arXiv — „YouTube's Rabbit Hole of Radicalization" (2019)

- https://arxiv.org/abs/1912.11211
- Metoda: scrape pe cont **anonim, logged-out**, query-uri în sesiune nouă, fără istoric.
- **Concluzia lor**: algoritmul **nu** promovează sistematic conținut inflamator peste mainstream.
- **Limita (spusă de critici)**: logged-out ≠ personalizat. Nu măsoară ce vede un user real cu istoric.

---

# PARTEA 8 — „SCURGERI" (verificat: nicio scurgere YouTube)

## 8.1 Ce s-a scurs REAL — și nu e YouTube

- **Google Search API leak, mai 2024** — 2.596 module, 14.014 atribute. 7.414 pagini de documentație internă.
- Sursa: Rand Fishkin (SparkToro), primit de la Erfan Azimi (fost Google). Postat public de botul `yoshi-code-bot` pe 13 mar 2024.
- https://gigazine.net/gsc_news/en/20240529-google-internal-documents-api-content-warehouse/
- https://williejiang.com/en/blog/author/willjiang0407/
- **Conține YouTube?** Aproape deloc. Conform analizelor, **NU** acoperă: algoritmi de personalizare, ad quality scores, **YouTube ranking systems**, SGE/AI Overviews.
- **Singura legătură cu YouTube**: **transcripturile YouTube cu mențiuni de brand** contează ca factor pentru Google Search (nu pentru YouTube).
- Conține: `siteAuthority`, `ChromeInTotal` (date Chrome în ranking), `isElectionAuthority`, `isCovidLocalAuthority`, `smallPersonalSite`, `titlematchScore`.
- **Ce NU conține**: ponderile. Ai lista de ingrediente, nu rețeta.

## 8.2 Ce e FAKE

- **„Claude Code just LEAKED YouTube's Algorithm"** — https://sozai.app/transcript/claude-code-leaked-youtube-algorithm/ — **clickbait**. Nu e scurgere. E un video care rezumă teorii publice. Titlul minte.
- **„Google Algorithm LEAKED: Ranking Factors REVEALED"** — https://www.youtube.com/watch?v=Kr-mdWshPjU — e despre **Google Search**, nu YouTube.
- **Ponderi numerice** („CTR 20%, AVD 25%, likes 10%") — **inventate**. Beaupré a spus explicit că nu există ponderi fixe.
- **„Trust score" / „channel authority score"** — nu există nicio sursă primară. E folclor din comunitatea de creatori.

## 8.3 Concluzia
**Nu s-a scurs niciodată nimic despre algoritmul YouTube.** Zero. Niciun document intern, nicio schemă, nicio pondere.

---

# PARTEA 9 — CE E PUBLIC vs CE NU E

## Public și verificabil
- Arhitectura pe 2 etape (2016) — hârtie
- Obiectivul `E[watch time] = P(click) × durată` — hârtie
- Watch time ca funcție de scor — brevet
- Sistem separat pentru Shorts — declarație
- „Valued watch time" = doar 4–5 stele — declarație
- Per-viewer, per-sesiune, cu context — declarație
- Fără ponderi fixe — declarație
- Eficacitatea controalelor de user < 50% — audit Mozilla

## Necunoscut (și va rămâne)
- Ponderile reale ale fiecărui semnal
- Arhitectura din 2019+ (mixture of experts) — nu e publicată, doar dedusă
- Cum arată exact embedding-urile și „semantic IDs" în 2026
- Ce anume cauzează valurile de scăderi (shadowban)
- Cum se calculează „satisfacția" în afara survey-urilor

---

# PARTEA 10 — ORDINEA DE CITIRE, DACĂ VREI SĂ INTRI ADÂNC

1. Hârtia 2016 (PDF, 12 pagini, se citește în 40 min) — **singura sursă care explică mecanismul de la zero**
2. Brevetul US10133809B1 — vezi formula de modificare a scorului
3. Mozilla RegretsReporter — vezi ce se întâmplă în realitate cu 567 de milioane de recomandări
4. Repo-urile de scraping (ErikSandvik) — vezi cum se măsoară
5. Firele r/NewTubers 155mfw0 + 1oi9m88 — vezi faza de test 100–500 impresii
6. Repo-urile NebelNidas/yt-re — vezi nivelul de reverse engineering pe APK

---

**Total surse în fișier:** 11 subreddit-uri · 14 fire Reddit · 14 repo-uri GitHub · 2 surse Telegram · 4 servere Discord · 5 fire HN · 1 brevet · 1 hârtie academică · 2 rapoarte de audit · 1 scurgere reală (Google Search, nu YouTube) · 3 surse oficiale YouTube.
