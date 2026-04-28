# Left Panel Audit & Improvement Plan

## Goal
Napraviti sistematičan plan unapređenja levog panela (`EditorSidebarView`) koji je:
- jasan za praćenje po sekcijama,
- prioritizovan po uticaju i riziku,
- povezan sa konkretnim acceptance kriterijumima,
- spreman za iterativnu implementaciju kroz manje PR-ove.

---

## Scope
Audit obuhvata sekcije levog panela:
1. Project
2. Device
3. Workspace
4. Content
5. Design
6. Position & Size
7. Export
8. Final Check

Izvan scope-a za ovaj dokument:
- kompletan Inspector redesign,
- central workspace redesign (osim ako direktno utiče na duplikaciju kontrole),
- refaktori koji ne utiču na UX levog panela.

---

## Audit Rubric (za svaku sekciju)
Svaku sekciju ocenjujemo kroz sledeće dimenzije:
- **Funkcionalna ispravnost** (da li radi tačno i konzistentno)
- **Jasnoća UX toka** (da li je korisniku jasno šta se dešava)
- **Informaciona hijerarhija** (bitno vs. sekundarno)
- **Konzistentnost UI jezika** (stil, spacing, tekst, ikonografija)
- **Greške i edge-case ponašanje** (disable stanja, empty state, rollback)
- **Brzina rada korisnika** (broj klikova, discoverability, shortcut-hint)

Skala:
- `OK` – bez blokera, eventualno minor polish
- `Improve` – ima prostora za vidljivo unapređenje
- `Issue` – konkretan UX/funkcionalni problem koji treba ispraviti

---

## Prioritization Model
- **P0**: blokira korisnika ili dovodi do pogrešnog rezultata
- **P1**: značajan UX friction, ali postoji workaround
- **P2**: quality polish / consistency improvements

Procena implementacije:
- **S** (small): < 0.5 dana
- **M** (medium): 0.5 - 1.5 dana
- **L** (large): > 1.5 dana

---

## Current Audit Status

| Section | Status | Priority | Notes |
|---|---|---:|---|
| Project | Improve | P2 | Funkcionalno stabilno; ima nekoliko UX polish tačaka |
| Device | Improve | P1 | Funkcionalno dobro, ali ima nekoliko UX clarity i frame-control edge-case tačaka |
| Workspace | Improve | P1 | Snažna funkcionalnost, ali visoka gustina kontrole i nekoliko potencijalno konfuznih tokova |
| Content | Improve | P1 | Funkcionalno bogata sekcija, ali meša core tok i napredne kontrole što povećava cognitive load |
| Design | Improve | P1 | Dobra pokrivenost style kontrole, ali sekcija je duboka i traži bolju progresivnu hijerarhiju |
| Position & Size | Improve | P1 | Stabilna sekcija, ali treba bolji guardrail za opsege i jasniji “fit vs transform” mental model |
| Export | Improve | P1 | Funkcionalno snažan, ali treba jasnija progresija “safe export” toka i bolji feedback pre/posle izvoza |
| Final Check | Improve | P1 | Dobar safety sloj, ali treba bolja prioritizacija nalaza i direktniji “fix-next” tok |

---

## Findings: Project Section (initial)

### What is good
- Akcije su jasne i očekivane (`New`, `Open`, `Save`, `Save As`).
- Sekcija je vizuelno konzistentna sa ostatkom novog sidebar stila.
- Tok kreiranja projekta je unapređen (ime + lokacija čuvanja).

### Improvement candidates
1. **Disable `Save Project` kada nema izmena**  
   - Type: UX clarity  
   - Priority: P2  
   - Effort: S  
   - Benefit: smanjuje konfuziju oko trenutnog “dirty/clean” stanja.

2. **Dodati shortcut hint (`Cmd+N/O/S`) kroz `.help` ili desni metadata tekst**  
   - Type: speed/discoverability  
   - Priority: P2  
   - Effort: S  
   - Benefit: brži onboarding power-user workflow-a.

3. **Semantički jasnija ikonica za `Save Project As...`**  
   - Type: micro-clarity  
   - Priority: P2  
   - Effort: S  
   - Benefit: bolja mentalna mapa akcije.

4. **(Opcionalno) `Open Recent...` u okviru Project Actions**  
   - Type: productivity  
   - Priority: P2  
   - Effort: M  
   - Benefit: manje oslanjanje na Welcome/OS file picker tok.

---

## Findings: Device Section (initial)

### What is good
- Preset picker je značajno unapređen i sada pokriva App Store screenshot display klase.
- Orientation i resolution su odmah vidljivi (brz sanity-check pre exporta).
- Device frame podsekcija ima dobar skup kontrola: auto-match, manual override, scale, shadow, corner radius.

### Improvement candidates
1. **Skraćivanje preset labela u picker listi (trenutno predugački stringovi)**  
   - Type: information hierarchy  
   - Priority: P1  
   - Effort: S  
   - Benefit: brže skeniranje liste i manje truncation problema na užim panelima.

2. **Jasnija separacija `Display class` i `resolution variant`**  
   - Type: UX clarity  
   - Priority: P1  
   - Effort: M  
   - Benefit: korisnik lakše razume da npr. 6.9" ima više validnih dimenzija.

3. **Conditional disable + hint za `Manual override` kada je `Auto match official frame` uključen**  
   - Type: edge-case behavior  
   - Priority: P1  
   - Effort: S  
   - Benefit: sprečava konfuziju “zašto ručni izbor ne utiče”.

4. **Contextual warning za frame kontrole kada preset nema smislen frame (npr. Mac/Apple TV)**  
   - Type: functional clarity  
   - Priority: P1  
   - Effort: M  
   - Benefit: izbegava pogrešno očekivanje da će iPhone/iPad frame logika raditi za sve porodice.

5. **Podesiti help tekst da eksplicitno kaže šta ulazi u export folder naming**  
   - Type: workflow transparency  
   - Priority: P2  
   - Effort: S  
   - Benefit: korisnik razume vezu `preset -> export folder`.

6. **(Opcionalno) Grouped picker UX po familiji (`iPhone`, `iPad`, `Mac`, `Apple TV`)**  
   - Type: discoverability  
   - Priority: P2  
   - Effort: M  
   - Benefit: brži odabir u velikoj listi preset-a.

---

## Findings: Workspace Section (initial)

### What is good
- App Profile izbor i operacije (`Add / Duplicate / Delete`) su centralizovane i funkcionalno potpune.
- `Mode` tok (`Screenshot` vs `Video`) je jasno postavljen i povezan sa odgovarajućim import akcijama.
- App profile detalji imaju dobru dubinu za realan produkcioni workflow (default color/template/export/text category).

### Improvement candidates
1. **Smanjiti vizuelnu gustinu u `App Profile Details` bloku**  
   - Type: information hierarchy  
   - Priority: P1  
   - Effort: M  
   - Benefit: lakše skeniranje i manji cognitive load u svakodnevnom radu.

2. **Jasniji tok između `Mode` i import akcija**  
   - Type: UX clarity  
   - Priority: P1  
   - Effort: S  
   - Benefit: korisnik odmah razume koji import je validan za aktivni mode.

3. **Bolje disabled objašnjenje za akcije koje zavise od selekcije**  
   - Type: edge-case behavior  
   - Priority: P1  
   - Effort: S  
   - Benefit: manje “zašto ovo ne radi” trenutaka.

4. **Konzistentniji naming/terminologija (`Profile`, `Set`, `Page`) u okviru iste sekcije**  
   - Type: consistency  
   - Priority: P2  
   - Effort: S  
   - Benefit: bolja mentalna mapa sistema i manje onboarding frikcije.

5. **(Opcionalno) `Quick Actions` sub-grupa za najčešće workflow operacije**  
   - Type: productivity  
   - Priority: P2  
   - Effort: M  
   - Benefit: brži pristup top 2-3 akcije bez skrolovanja kroz detalje.

6. **Provera da li je deo App Profile kontrole logičnije premešten u zasebnu sekciju/panel**  
   - Type: information architecture  
   - Priority: P2  
   - Effort: L  
   - Benefit: čistija podela odgovornosti između globalnih i trenutnih kontekstualnih kontrola.

---

## Findings: Content Section (initial)

### What is good
- Dobar “core content” tok: `Mode` + import (`Image/Video`) + osnovni `Title/Subtitle`.
- Video kontrole pokrivaju realne potrebe (play/pause/restart, trim start/end, mute, duration feedback).
- Lokalizacija i presets su već integrisani i funkcionalno dostupni bez menjanja panela.

### Improvement candidates
1. **Odvojiti “core flow” od “advanced flow” unutar Content sekcije**  
   - Type: information hierarchy  
   - Priority: P1  
   - Effort: M  
   - Benefit: početnik brže završava osnovni zadatak bez preopterećenja.

2. **Jasniji empty-state guidance za video mode kada video nije importovan**  
   - Type: UX clarity  
   - Priority: P1  
   - Effort: S  
   - Benefit: smanjuje confusion kada su trim/play kontrole disabled.

3. **Unifikovati import CTA naming (`Import Image` / `Import Video`) uz kratki context hint**  
   - Type: consistency  
   - Priority: P2  
   - Effort: S  
   - Benefit: konzistentniji jezik i manja semantička buka.

4. **Lokalizacija kao “task-oriented” mini flow (Select language -> edit -> apply/reset)**  
   - Type: workflow clarity  
   - Priority: P1  
   - Effort: M  
   - Benefit: manje grešaka pri radu sa više jezika.

5. **Text Presets UX: jača veza između `Category` i realnih preset rezultata**  
   - Type: discoverability  
   - Priority: P2  
   - Effort: M  
   - Benefit: korisnik brže bira pravi preset umesto trial-and-error.

6. **Dodati mikro validaciju za title/subtitle dužinu (soft warning, ne hard stop)**  
   - Type: quality safety  
   - Priority: P2  
   - Effort: S  
   - Benefit: bolja priprema sadržaja pre exporta.

---

## Findings: Design Section (initial)

### What is good
- Sekcija pokriva ključne vizuelne slojeve: template, color presets, background i typography.
- Typography je pravilno tretiran kao istaknut blok (elevated group + dedicated header).
- Kontrole su već povezane na semantične bindinge i tooltip sistem.

### Improvement candidates
1. **Progresivna hijerarhija za Design tok (`Template -> Colors -> Typography fine tune`)**  
   - Type: workflow clarity  
   - Priority: P1  
   - Effort: M  
   - Benefit: korisnik prirodnije prolazi kroz style pipeline bez skakanja.

2. **Smanjiti preklapanje između `Template Style` i `Color Presets` očekivanja**  
   - Type: mental model clarity  
   - Priority: P1  
   - Effort: M  
   - Benefit: manje konfuzije šta konkretno menja template, a šta color preset.

3. **Typography micro-layout polish (posebno Title vs Subtitle sekcije)**  
   - Type: information hierarchy  
   - Priority: P2  
   - Effort: S  
   - Benefit: brže uređivanje bez “visual noise”.

4. **Contextual summary linija za trenutno aktivan style stack**  
   - Type: feedback/awareness  
   - Priority: P2  
   - Effort: S  
   - Benefit: korisnik uvek vidi koji su trenutno aktivni template/color/font izbori.

5. **Background controls: jasnija relacija između `Color`, `Gradient`, i `Gradient second color`**  
   - Type: UX clarity  
   - Priority: P1  
   - Effort: S  
   - Benefit: smanjuje trial-and-error kada korisnik radi sa gradijentom.

6. **(Opcionalno) Preset preview chips za brže biranje boja/template-a**  
   - Type: discoverability/speed  
   - Priority: P2  
   - Effort: M  
   - Benefit: manje otvaranja menu-a i brži art-direction loop.

---

## Typography Deep-Dive (inside Design)

### Status
- **Da, Typography je auditiran** kao deo Design sekcije, i ovde je sada eksplicitno izdvojen.

### What is good
- Jasna podela na `Title` i `Subtitle` kontrole (font, size, color, weight, y-offset).
- Već postoje tooltip-ovi za ključne kontrole.
- Sekcija je vizuelno izdvojena i tretirana kao važan deo style pipeline-a.

### Improvement candidates
1. **Brži workflow za tipične kombinacije (npr. “Hero”, “Balanced”, “Compact”)**  
   - Type: speed  
   - Priority: P2  
   - Effort: M  
   - Benefit: manje ručnog podešavanja više slider/picker kontrola.

2. **Bolja zaštita od ekstremnih vrednosti koje kvare čitljivost**  
   - Type: quality guardrails  
   - Priority: P1  
   - Effort: S  
   - Benefit: manje neupotrebljivih layout ishoda.

3. **Uskladiti prikaz Title/Subtitle parametara sa live preview feedback-om**  
   - Type: feedback loop  
   - Priority: P1  
   - Effort: M  
   - Benefit: korisnik brže “zaključa” tipografiju bez trial-and-error.

4. **(Opcionalno) Link/lock opcija za određene tipografske parametre**  
   - Type: productivity  
   - Priority: P2  
   - Effort: M  
   - Benefit: brže globalne izmene kada korisnik želi konzistentan odnos title/subtitle.

---

## Findings: Position & Size Section (initial)

### What is good
- Osnovne transform kontrole su kompletne i očekivane (`Scale`, `X`, `Y`).
- Brze akcije (`Fit Width`, `Fit Height`, `Center`, `Reset`) pokrivaju najčešće workflow potrebe.
- Disable logika je već prisutna kada nema selektovane stranice/slike.

### Improvement candidates
1. **Jasnija semantika između ručnog transformisanja i “fit” akcija**  
   - Type: UX clarity  
   - Priority: P1  
   - Effort: S  
   - Benefit: manje konfuzije kada korisnik kombinuje slider + fit dugmad.

2. **Dodati soft indikator kada je sadržaj van bezbedne vidljive zone**  
   - Type: safety feedback  
   - Priority: P1  
   - Effort: M  
   - Benefit: sprečava export sa slučajno odsečenim sadržajem.

3. **Fine-step kontrole (npr. modifier-based) za preciznije pomeranje**  
   - Type: precision workflow  
   - Priority: P2  
   - Effort: M  
   - Benefit: bolji pro workflow kod pixel-level korekcija.

4. **Bolji reset model (`Reset Position`, `Reset Scale`, `Reset All`)**  
   - Type: control granularity  
   - Priority: P2  
   - Effort: S  
   - Benefit: korisnik ne mora uvek full reset ako želi samo jednu osu.

5. **Vizuelna hijerarhija “sliders first, actions second”**  
   - Type: information hierarchy  
   - Priority: P2  
   - Effort: S  
   - Benefit: sekcija se brže skenira i deluje predvidljivije.

6. **(Opcionalno) Prikaz trenutnog transform summary (`Scale 1.00, X 0, Y 0`)**  
   - Type: awareness  
   - Priority: P2  
   - Effort: S  
   - Benefit: brzi snapshot stanja pre exporta.

---

## Findings: Export Section (initial)

### What is good
- Podržani su ključni export tokovi: single page, all pages in set, all sets, plus video export kada je mode video.
- Integrisana je validacija pre bulk export-a sa potvrdom kada postoje blocking issues.
- Export profile je već povezan i koristi se dosledno u naming/output logici.

### Improvement candidates
1. **Jasniji “preflight” blok pre export akcija**  
   - Type: workflow clarity  
   - Priority: P1  
   - Effort: M  
   - Benefit: korisnik pre klika zna da li je spreman za clean export.

2. **Vidljiviji status poslednjeg export rezultata direktno u Export sekciji**  
   - Type: feedback loop  
   - Priority: P1  
   - Effort: S  
   - Benefit: brži uvid da li je export uspeo bez odlaska u Final Check.

3. **Precizniji tekst za confirmation dialog kod blocking issues**  
   - Type: risk communication  
   - Priority: P2  
   - Effort: S  
   - Benefit: korisnik lakše razume posledice “Continue”.

4. **Konzistentniji disabled reasons za svaki export button**  
   - Type: edge-case behavior  
   - Priority: P1  
   - Effort: S  
   - Benefit: manje konfuzije “zašto je dugme disabled”.

5. **(Opcionalno) Export destination summary pre samog izvoza**  
   - Type: transparency  
   - Priority: P2  
   - Effort: M  
   - Benefit: korisnik zna folder strukturu pre potvrde.

6. **Ujednačiti vizuelnu hijerarhiju između PNG i video export akcija**  
   - Type: UI consistency  
   - Priority: P2  
   - Effort: S  
   - Benefit: sekcija deluje predvidljivije i profesionalnije.

---

## Findings: Final Check Section (initial)

### What is good
- Sekcija već ima checklist + severity prikaz (`Errors`, `Warnings`) i ručno `Run Checklist`.
- Postoji pregled `Last Export Report` sa korisnim post-export akcijama (`Reveal`, `Copy Report Summary`).
- Integracija sa export flow-om već postoji kroz “continue despite blocking issues” tok.

### Improvement candidates
1. **Prioritetno grupisanje nalaza (critical first, quick wins second)**  
   - Type: information hierarchy  
   - Priority: P1  
   - Effort: M  
   - Benefit: korisnik brže rešava najbitnije probleme.

2. **Direktniji “next step” UX za svaku stavku (navigacija ka sekciji gde se fix radi)**  
   - Type: workflow acceleration  
   - Priority: P1  
   - Effort: M  
   - Benefit: kraći put od detekcije problema do rešavanja.

3. **Jasniji state kada nema nalaza posle checklist run-a**  
   - Type: confidence feedback  
   - Priority: P2  
   - Effort: S  
   - Benefit: veće poverenje pre izvoza.

4. **Bolja diferencijacija export warning vs validation warning**  
   - Type: semantic clarity  
   - Priority: P2  
   - Effort: S  
   - Benefit: korisnik zna da li je problem u sadržaju ili u export procesu.

5. **(Opcionalno) “Pre-export readiness score”**  
   - Type: decision support  
   - Priority: P2  
   - Effort: M  
   - Benefit: brza procena da li je set spreman za finalni export.

6. **Prikaz poslednje checklist timestamp informacije**  
   - Type: auditability  
   - Priority: P2  
   - Effort: S  
   - Benefit: korisnik zna da li gleda svež rezultat provere.

---

## Implementation Backlog (tracked)

| ID | Section | Task | Priority | Effort | Owner | Status |
|---|---|---|---:|---:|---|---|
| LP-001 | Project | Disable `Save Project` when clean | P2 | S | TBD | Proposed |
| LP-002 | Project | Add keyboard shortcut hints in Project actions | P2 | S | TBD | Proposed |
| LP-003 | Project | Improve `Save As` icon semantics | P2 | S | TBD | Proposed |
| LP-004 | Project | Add `Open Recent...` quick access | P2 | M | TBD | Proposed |
| LP-005 | Device | Shorten preset labels for narrow sidebar readability | P1 | S | TBD | Proposed |
| LP-006 | Device | Separate display class and resolution variant in UI | P1 | M | TBD | Proposed |
| LP-007 | Device | Disable/manual-override hint when auto-match is enabled | P1 | S | TBD | Proposed |
| LP-008 | Device | Add frame compatibility hint for non-phone/tablet presets | P1 | M | TBD | Proposed |
| LP-009 | Device | Add export-folder naming helper text in Device section | P2 | S | TBD | Proposed |
| LP-010 | Device | Group preset picker options by device family | P2 | M | TBD | Proposed |
| LP-011 | Workspace | Reduce control density in App Profile details block | P1 | M | TBD | Proposed |
| LP-012 | Workspace | Clarify mode-to-import action mapping | P1 | S | TBD | Proposed |
| LP-013 | Workspace | Add disabled-state helper hints for selection-dependent actions | P1 | S | TBD | Proposed |
| LP-014 | Workspace | Normalize terminology for Profile/Set/Page labels | P2 | S | TBD | Proposed |
| LP-015 | Workspace | Add optional quick-actions subgroup for common workflows | P2 | M | TBD | Proposed |
| LP-016 | Workspace | Evaluate moving part of App Profile controls to separate section | P2 | L | TBD | Proposed |
| LP-017 | Content | Separate core content actions from advanced controls | P1 | M | TBD | Proposed |
| LP-018 | Content | Improve video-mode empty state and disabled control guidance | P1 | S | TBD | Proposed |
| LP-019 | Content | Normalize import CTA naming and context hints | P2 | S | TBD | Proposed |
| LP-020 | Content | Restructure localization into clearer task flow | P1 | M | TBD | Proposed |
| LP-021 | Content | Strengthen category-to-preset discoverability | P2 | M | TBD | Proposed |
| LP-022 | Content | Add soft character-length warnings for title/subtitle | P2 | S | TBD | Proposed |
| LP-023 | Design | Establish progressive style hierarchy (Template -> Colors -> Typography) | P1 | M | TBD | Proposed |
| LP-024 | Design | Clarify overlap between template and color preset behavior | P1 | M | TBD | Proposed |
| LP-025 | Design | Improve typography subgroup layout for faster scanning | P2 | S | TBD | Proposed |
| LP-026 | Design | Add compact active style summary line | P2 | S | TBD | Proposed |
| LP-027 | Design | Clarify gradient control relationship and visibility rules | P1 | S | TBD | Proposed |
| LP-028 | Design | Explore optional preset preview chips for faster style selection | P2 | M | TBD | Proposed |
| LP-029 | Position & Size | Clarify fit actions vs manual transform behavior | P1 | S | TBD | Proposed |
| LP-030 | Position & Size | Add soft out-of-bounds visibility indicator | P1 | M | TBD | Proposed |
| LP-031 | Position & Size | Add fine-step precision adjustments for transform controls | P2 | M | TBD | Proposed |
| LP-032 | Position & Size | Split reset actions (position/scale/all) | P2 | S | TBD | Proposed |
| LP-033 | Position & Size | Reinforce slider-first visual hierarchy | P2 | S | TBD | Proposed |
| LP-034 | Position & Size | Add compact transform summary line | P2 | S | TBD | Proposed |
| LP-035 | Export | Add explicit preflight block before export actions | P1 | M | TBD | Proposed |
| LP-036 | Export | Surface last export result summary in Export section | P1 | S | TBD | Proposed |
| LP-037 | Export | Improve blocking-issue confirmation copy | P2 | S | TBD | Proposed |
| LP-038 | Export | Add per-button disabled-state reason hints | P1 | S | TBD | Proposed |
| LP-039 | Export | Show optional destination/folder-structure summary before export | P2 | M | TBD | Proposed |
| LP-040 | Export | Normalize visual hierarchy across PNG and video export actions | P2 | S | TBD | Proposed |
| LP-041 | Typography | Add quick typography profile presets for common use cases | P2 | M | TBD | Proposed |
| LP-042 | Typography | Add readability guardrails for extreme typography values | P1 | S | TBD | Proposed |
| LP-043 | Typography | Improve live preview feedback coupling for typography edits | P1 | M | TBD | Proposed |
| LP-044 | Typography | Explore optional linked controls for title/subtitle parameters | P2 | M | TBD | Proposed |
| LP-045 | Final Check | Group issues by severity and fix priority | P1 | M | TBD | Proposed |
| LP-046 | Final Check | Add direct navigation hints/actions to relevant fix sections | P1 | M | TBD | Proposed |
| LP-047 | Final Check | Improve explicit “all clear” state after checklist run | P2 | S | TBD | Proposed |
| LP-048 | Final Check | Differentiate validation warnings from export warnings | P2 | S | TBD | Proposed |
| LP-049 | Final Check | Add optional pre-export readiness score | P2 | M | TBD | Proposed |
| LP-050 | Final Check | Surface last checklist run timestamp | P2 | S | TBD | Proposed |

---

## Acceptance Criteria Template (per task)
Za svaki task pre “Done”:
1. Funkcija radi u Light i Dark temi.
2. Ne menja business logiku osim eksplicitno definisane.
3. Build prolazi bez novih lint problema.
4. UX ponašanje je provereno u najmanje 2 relevantna edge-case scenarija.

---

## Work Plan (recommended sequence)
1. Završiti audit svih sekcija (bez implementacije).
2. Zaključati backlog sa P0/P1/P2 prioritetima.
3. Implementirati prvo P0/P1 u malim PR-ovima.
4. P2 polish grupisati u jedan ili dva “UI consistency” PR-a.

---

## Top 10 P1 Roadmap (proposal)

### Sprint 1 (stabilnost + jasnoća glavnog toka)
1. **LP-012 (Workspace)** – Clarify mode-to-import action mapping  
2. **LP-013 (Workspace)** – Add disabled-state helper hints for selection-dependent actions  
3. **LP-017 (Content)** – Separate core content actions from advanced controls  
4. **LP-018 (Content)** – Improve video-mode empty state and disabled control guidance  
5. **LP-027 (Design)** – Clarify gradient control relationship and visibility rules

**Sprint 1 cilj:** smanjiti konfuziju u osnovnom workflow-u i učiniti primarne tokove predvidljivim.

### Sprint 2 (navigacija, guardrails, final quality)
6. **LP-029 (Position & Size)** – Clarify fit actions vs manual transform behavior  
7. **LP-030 (Position & Size)** – Add soft out-of-bounds visibility indicator  
8. **LP-035 (Export)** – Add explicit preflight block before export actions  
9. **LP-038 (Export)** – Add per-button disabled-state reason hints  
10. **LP-045 (Final Check)** – Group issues by severity and fix priority

**Sprint 2 cilj:** povećati sigurnost izvoza i skratiti put od “problem detektovan” do “problem rešen”.

### Notes
- Ovaj predlog je složen tako da prvo rešava UX tačke koje najviše utiču na svakodnevni rad.
- P2 taskovi ostaju za polish wave nakon ova dva sprinta.
- Ako se pojavi blocker u implementaciji, prioritet zadržati na `LP-012`, `LP-017`, `LP-035`.

---

## Implementation Order by PR (proposal)

### PR-01: Workspace Mode + Disabled Clarity
- LP-012 (Workspace): Clarify mode-to-import action mapping
- LP-013 (Workspace): Add disabled-state helper hints for selection-dependent actions

**Why together:** isti UI kontekst i minimalan rizik po ostatak panela.  
**Expected size:** S-M

### PR-02: Content Core Flow Split
- LP-017 (Content): Separate core content actions from advanced controls
- LP-018 (Content): Improve video-mode empty state and disabled control guidance

**Why together:** oba taska rešavaju primarni friction u Content sekciji.  
**Expected size:** M

### PR-03: Design Gradient Clarity
- LP-027 (Design): Clarify gradient control relationship and visibility rules

**Why standalone:** mali, fokusiran PR sa jasnim QA scenarijima.  
**Expected size:** S

### PR-04: Position & Size Semantics + Safety
- LP-029 (Position & Size): Clarify fit actions vs manual transform behavior
- LP-030 (Position & Size): Add soft out-of-bounds visibility indicator

**Why together:** ista mentalna mapa transform kontrole + safety feedback.  
**Expected size:** M

### PR-05: Export Preflight UX
- LP-035 (Export): Add explicit preflight block before export actions
- LP-038 (Export): Add per-button disabled-state reason hints

**Why together:** čini export tok samodokumentovanim i predvidljivim.  
**Expected size:** M

### PR-06: Final Check Prioritization
- LP-045 (Final Check): Group issues by severity and fix priority

**Why standalone:** omogućava čist UX review i brzu evaluaciju efekta na checklist tok.  
**Expected size:** S-M

### PR-07: Navigation from Findings to Fixes (optional extension)
- LP-046 (Final Check): Add direct navigation hints/actions to relevant fix sections

**Why optional:** može zahtevati dodatne odluke oko panel navigation pattern-a.  
**Expected size:** M

### PR-08: Typography Quality Guardrails (optional extension)
- LP-042 (Typography): Add readability guardrails for extreme typography values
- LP-043 (Typography): Improve live preview feedback coupling for typography edits

**Why optional:** zavisi od dogovora oko UX granica i vizuelnog feedback intenziteta.  
**Expected size:** M

### PR sequencing notes
- Posle svakog PR-a: build + quick regression na `Project`, `Device`, `Export`.
- Ako neki PR naraste iznad planiranog scope-a, podeliti ga pre merge-a.
- P2 polish taskove grupisati nakon zatvaranja svih P1 stavki.

---

## Definition of Done (PR Template)

Koristi ovaj blok kao copy/paste checklist u svakom PR-u:

```md
## Scope
- [ ] PR pokriva samo planirane task ID-jeve (bez scope creep-a)
- [ ] Nema neplaniranih refaktora van target sekcije

## Functional
- [ ] Primarni user flow radi end-to-end
- [ ] Edge case ponašanja su proverena (disabled states / empty states)
- [ ] Nije promenjena business logika van eksplicitno dogovorenog scope-a

## UI/UX
- [ ] Light i Dark mode provereni
- [ ] Vizuelna hijerarhija ostaje konzistentna sa premium panel stilom
- [ ] Tekst/labeling/tooltip terminologija je konzistentna

## Safety & Regressions
- [ ] Nema regresije u Project sekciji
- [ ] Nema regresije u Device sekciji
- [ ] Nema regresije u Export toku

## Technical
- [ ] Build prolazi lokalno
- [ ] Nema novih lint warning/error problema
- [ ] Kod je čitljiv i bez duplirane logike

## Evidence
- [ ] Dodati pre/posle screenshot-e (kada je UX promena vizuelna)
- [ ] Kratko navesti šta je testirano ručno
- [ ] Navesti koji task ID-jevi su zatvoreni (npr. LP-012, LP-013)
```

### Manual QA quick matrix (recommended)
- [ ] Fresh project (no content)
- [ ] Existing project (with content)
- [ ] Screenshot mode
- [ ] Video mode (ako sekcija to dotiče)
- [ ] Export single page
- [ ] Export all pages / all sets (ako PR dotiče export/final check)

---

## Change Log
- `v0.1` – inicijalna struktura plana + početni nalazi za Project sekciju.
- `v0.2` – dodat detaljan audit za Device sekciju + proširen backlog (`LP-005` do `LP-010`).
- `v0.3` – dodat inicijalni audit za Workspace sekciju + backlog (`LP-011` do `LP-016`).
- `v0.4` – dodat inicijalni audit za Content sekciju + backlog (`LP-017` do `LP-022`).
- `v0.5` – dodat inicijalni audit za Design sekciju + backlog (`LP-023` do `LP-028`).
- `v0.6` – dodat inicijalni audit za Position & Size sekciju + backlog (`LP-029` do `LP-034`).
- `v0.7` – dodat inicijalni audit za Export sekciju + backlog (`LP-035` do `LP-040`).
- `v0.8` – dodat eksplicitan Typography deep-dive + inicijalni audit za Final Check sekciju + backlog (`LP-041` do `LP-050`).
- `v0.9` – dodat Top 10 P1 roadmap sa sprint podelom (Sprint 1 / Sprint 2).
- `v1.0` – dodat predlog implementacije po PR-ovima (PR-01 do PR-08) sa sequencing smernicama.
- `v1.1` – dodat Definition of Done PR template + manual QA quick matrix.
