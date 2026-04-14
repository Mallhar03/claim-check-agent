# CONTEXT.md — ClaimCheck
## Principal Architect's Master Coordination Document

> **Every AI model, every teammate, every coding session starts here.**
> This document governs who owns what, what "done" means, and how we collaborate without stepping on each other.
> **Do not edit Sections 1–5 without Mallhar's approval.**
> Last updated: 2026-04-14 | Author: Lead Architect (Mallhar)

---

## ⚠️ IF YOU ARE AN AI MODEL — READ THIS FIRST, BEFORE ANYTHING ELSE

These rules apply to **every AI coding assistant** (Gemini, Claude, GPT, Cursor, Copilot, or any other) working with any member of this team.

**Step 1 — Identify your user.**
Look up your user's real name in Section 6.1. Find their row. That row defines everything you are allowed to do.

**Step 2 — Know your boundary.**
The "AI Authorization Scope" column in Section 6.1 is your hard limit. You may only read/write files inside that scope. If the user asks you to edit a file outside it, you must explain the boundary and ask them to get sign-off first.

**Step 3 — The three things you NEVER do, regardless of who asks:**
1. Modify `data/atomberg_demo.csv` — this is the frozen demo dataset. Touching it breaks the demo.
2. Modify `contracts.py` — unless the user is Mallhar (row 1) OR a PR with explicit team sign-off exists.
3. Commit to or push to `main` directly — always feature branch → PR → squash merge.

**Step 4 — Before writing any inter-layer code:**
Read `contracts.py` at the repo root. All data shapes are defined there. Do not invent new shapes.

**Step 5 — When in doubt, stop and ask.** Do not guess across layer boundaries.

Full AI operating rules are in Section 10. Full ownership map is in Section 6.

---

## 0. TL;DR — Read This If You Read Nothing Else

| Question | Answer |
|---|---|
| What are we building? | A temporal claim-decay detector for Indian appliance reviews |
| What is the demo story? | Atomberg Renesa+ noise score falls from 91 → 47 over 18 months |
| What is the output judges see? | A live dashboard with a decay curve + CIS score + a fired alert |
| What can break the demo? | Touching `data/atomberg_demo.csv`, changing `contracts.py` without announcing it, working on `main` directly |
| What git protocol do we follow? | Feature branch → PR → squash merge. No direct main commits. Ever. |
| How do AI models know their user? | Section 6 maps each user's real name to their role, layer, and branch pattern |

---

## 1. Mission & Winning Criteria

### 1.1 What We Are Building
ClaimCheck is an **AI-powered post-purchase claim integrity monitor**.
It answers one question that no existing tool in the Indian market answers:

> *"Does this brand's marketed promise survive the first 18 months of real-world use?"*

We do this by:
1. Ingesting Amazon + Flipkart reviews tagged with purchase-to-review time delta
2. Running BERT-based Aspect-Based Sentiment Analysis (ABSA) on 8 feature tags
3. Computing a Confidence Interval Score (CIS, 0–100) per feature per monthly cohort
4. Detecting 2-sigma drops in the CIS time series as **decay events**
5. Surfacing those decay events as alerts in a live dashboard

### 1.2 The Winning Criteria — Internalized, Not Just Listed

**We will win if and only if judges walk away believing:**

1. **The number is real.** The Atomberg Renesa+ noise decay (91 → 47 over 18 months) must come from real data, real NLP, real statistics. Zero faked or hardcoded output. Judges in PS2 have explicitly said they will throw a surprise review batch at the system.

2. **The demo never breaks.** Every feature we add must leave the end-to-end pipeline working. A broken demo on presentation day is an automatic loss.

3. **The idea is novel.** No other tool treats Month 1 and Month 18 as categorically different signals. Our narrative: "everyone else pools reviews into a blur; we see time." Make sure every README, slide, and spoken word lands on this distinction.

4. **The system is architected, not hacked.** Clean layer separation, type-annotated code, contract-driven interfaces. Judges who are engineers will read the code. Slop is disqualifying.

5. **The team was coordinated.** One coherent product, not three disconnected modules. The `contracts.py` file and this document are the proof.

### 1.3 The Demo Moment We Are Building Toward

The single most important 60 seconds of the presentation:

> A judge asks: *"Can you run this on a new review right now?"*
> We drop a fresh review into the system. The pipeline runs. The noise CIS score updates. An alert fires (or doesn't). The decay curve refreshes.

Everything we build must support that 60 seconds.

---

## 2. Product Architecture (Locked)

```
[Amazon / Flipkart]
        ↓
   [ scraper/ ]       ← produces Review objects
        ↓
    [ nlp/ ]          ← consumes Review, produces FeatureSentiment
        ↓
   [ decay/ ]         ← consumes FeatureSentiment, produces MonthlyFeatureScore + DecayAlert
        ↓
    [ api/ ]          ← serves JSON over HTTP
        ↓
 [ frontend/ ]        ← React + Chart.js dashboard (HTTP only, never imports Python)
        ↑
  [ alerts/ ]         ← consumes DecayAlert, triggers notifications
```

### 2.1 Strict Data Flow Rules

```
scraper  → Review
nlp      → FeatureSentiment
decay    → MonthlyFeatureScore, DecayAlert
api      → JSON HTTP responses
frontend → visual output only
alerts   → notification dispatch only
```

**No layer skips a step. No layer touches another layer's directory without the owner's explicit sign-off.**

### 2.2 The 8 Feature Tags (Immutable)

| Tag | What it tracks |
|---|---|
| COOLING | Cooling speed, consistency, satisfaction |
| NOISE | Compressor/motor noise, vibration complaints |
| POWER | Energy bill reality vs claim, voltage handling |
| DURABILITY | Build quality, wear over time |
| INSTALLATION | Setup friction, technician experience |
| SERVICE | Brand responsiveness post-purchase |
| RELIABILITY | Breakdowns, defects, consistency |
| VALUE | Price-to-experience match |

### 2.3 Month Buckets (Immutable)

`[1, 3, 6, 9, 12, 18]` — fixed bins, not sliding windows. A review at month 7 → M6 bucket. After M18 → M18. Do not invent new buckets.

### 2.4 Architecture Decisions Already Locked

| ID | Decision |
|---|---|
| ADR-01 | Python everywhere for backend. No Node.js. No Go. |
| ADR-02 | FastAPI for the API layer. Not Flask, not Django. |
| ADR-03 | Fixed month bins, not sliding windows. |
| ADR-04 | CIS = Wilson/Clopper-Pearson confidence interval on sentiment proportion. Not star rating average. |
| ADR-05 | Demo-first, not scale-first. Optimize for local live demo, not production throughput. |
| ADR-06 | No database in v1. CSV/JSON files only. A DB is a v2 decision. |
| ADR-07 | Single demo product: Atomberg Renesa+ BLDC Fan. Code must accept `product_id` as a param everywhere — never hardcode the product name in logic. |

Revisiting any ADR requires Mallhar's explicit approval and an update to this file.

---

## 3. Output Quality Standards — What "Done" Means

This is a hackathon. But "hackathon quality" does NOT mean messy quality. It means **minimal but correct and defensible**. Every deliverable must pass all four bars below.

### Bar 1: Correctness
- The output of every function is deterministic and matches expected values on the canonical demo data.
- CIS scores for known inputs must be reproducible within floating-point tolerance.
- Decay alerts must fire on the correct bucket transition, not earlier or later.

### Bar 2: Type Safety
- Every Python function has full type annotations — parameters AND return type.
- No bare `def foo(x):`. No bare `-> None` when the function actually returns data.
- Dataclasses from `contracts.py` for all inter-layer data. No raw dicts, no tuples.

### Bar 3: Logging, Not Printing
- Zero `print()` for debugging. Use Python `logging` from day one.
- Minimum log coverage: INFO on startup, INFO on each pipeline milestone, WARNING on low data, ERROR on failures.
- Silent failures are disqualifying. Fail loud, fail fast.

### Bar 4: Testability
- Every layer has at least one test file: `tests/test_<layer>.py`
- **Critical tests that block demo day:**
  - `decay/` → CIS score for known input gives known output
  - `decay/` → 2-sigma alert fires on the canonical Atomberg noise decay data
  - `api/` → `/health` returns 200
  - `api/` → `/v1/scores` returns correct schema
  - `contracts.py` → all 4 dataclasses constructable with minimal fields

### Bar 5: Demo Integrity
- The canonical Atomberg Renesa+ noise decay (M1: 91, M6: 87, M12: 71, M18: 47) must be reproducible at any time from `data/atomberg_demo.csv`.
- **`data/atomberg_demo.csv` is frozen and read-only.** If you need to experiment, copy it with your name prefix.
- The pipeline must run end-to-end with one command.

---

## 4. Git Workflow — Production Discipline in a Hackathon

### 4.1 Branch Strategy

```
main              ← always deployable, always demo-ready. Judges see this.
feature/<name>    ← your working branch. All development happens here.
hotfix/<name>     ← emergency fixes only. Rare. Needs lead approval.
```

### 4.2 Rules (Zero Exceptions)

**Rule 1: Never commit directly to `main`.**
All changes go through a feature branch and a PR. If you commit to main directly, you're overwriting someone else's squash merge order and the history becomes unreadable.

**Rule 2: Start every session by syncing with upstream.**
```bash
bash scripts/start_session.sh
```
This script fetches origin, checks your working tree, and reminds you of layer ownership. Run it. Every time.

**Rule 3: Feature branch naming is `feature/<your-username>-<what-youre-building>`.**
Examples:  
`feature/mallhar-decay-cis`  
`feature/username2-bert-tagger`  
`feature/username3-react-dashboard`

**Rule 4: Open a PR before merging to main.**
Even in a hackathon. A quick verbal "LGTM" from one other teammate is enough. But the PR must exist. It creates a record of what changed and why.

**Rule 5: Squash-merge PRs into `main`.**
One PR → one commit on main. Clean history.

**Rule 6: Keep your feature branch up to date with main.**
```bash
git fetch origin
git rebase origin/main
# resolve any conflicts, then force-push your feature branch
git push origin feature/<your-branch> --force-with-lease
```
Do this **before opening a PR**. Never open a PR that is 10 commits behind main.

**Rule 7: Never push `wip` commits to main.**
`wip` type commits are allowed on your feature branch. Never on main.

**Rule 8: Run pre-commit checks before every commit.**
```bash
bash scripts/pre_commit_check.sh
```

### 4.3 Full Session Workflow

```bash
# 1. Start session (fetches upstream, checks state)
bash scripts/start_session.sh

# 2. Ensure you're on your feature branch
git checkout feature/<your-branch>
# Or create it if first time:
git checkout -b feature/<your-branch>

# 3. Rebase on latest main before new work
git fetch origin
git rebase origin/main

# 4. Do your work. Commit frequently on the feature branch.
git add -p                                    # stage specific hunks, not blindly `git add .`
git commit -m "feat(nlp): add noise keyword tagger"

# 5. Before opening PR: sync again, rebase, run checks
bash scripts/pre_commit_check.sh
git fetch origin
git rebase origin/main
git push origin feature/<your-branch> --force-with-lease

# 6. Open PR on GitHub → get at least one verbal LGTM → squash merge
```

### 4.4 Commit Message Format (Enforced)

Format: `<type>(<scope>): <message>`

| Type | When |
|---|---|
| `feat` | New feature |
| `fix` | Bug fix |
| `chore` | Build, infra, tooling |
| `data` | Data file changes |
| `test` | Tests |
| `docs` | Documentation only |
| `refactor` | No behavior change |
| `wip` | Work in progress (feature branch only) |

Examples:
```
feat(nlp): add BERT-based feature tagger for NOISE and COOLING
fix(decay): handle empty month bucket gracefully in CIS computation
data(scraper): add atomberg_renesa_raw_v2.csv
test(api): add schema test for /v1/scores endpoint
```

Rejected commit messages: `"fix"`, `"update"`, `"changes"`, `"wip"` alone.

### 4.5 What NEVER Goes on Git

| Excluded | Why |
|---|---|
| `.env` | Credentials |
| `data/*.csv`, `data/*.json`, `data/*.parquet` | Large data, gitignored |
| `*.bin`, `*.pt`, `*.safetensors` | Model weights |
| `__pycache__/`, `.venv/` | Local artifacts |
| `CONTEXT.md` (this file) | Architect decision — Master coordination file |

---

## 5. The Contracts File — Sacred Law

**File: `contracts.py` at repo root.**

All cross-layer data shapes live here and ONLY here. The four dataclasses are:
- `Review` — scraper output
- `FeatureSentiment` — NLP output
- `MonthlyFeatureScore` — decay output
- `DecayAlert` — alert trigger

### Rules for `contracts.py`

1. `from contracts import Review` — never redefine these shapes in your module.
2. Never add a field without announcing it in the team chat first. Even `Optional[str] = None` can break serialization in another layer.
3. Never remove or rename a field. Deprecate with a comment, wait for all layers to update, then delete.
4. CIS score is always 0–100. Do not change the scale.
5. Confidence threshold is 0.6. Below this, `FeatureSentiment.confidence` is low — the decay layer must honor this.
6. Low-confidence aggregation threshold is 10 reviews. `review_count < 10` → `MonthlyFeatureScore.low_confidence = True`.

---

## 6. User → Role → AI Ownership Map

> **This section is the coordination backbone.**
> Each user who works on this repo will be listed here with their real name, their GitHub username, their layer ownership, and their assigned feature branch pattern.
> **When an AI model is invoked by a user, the model MUST check this section to determine which layer it is authorized to touch.** If the AI's user is not listed or the requested change is outside their layer, the AI must request clarification rather than proceeding.

### 6.1 Ownership Registry

> ⚠️ **PENDING TEAM SYNC** — Mallhar will fill in each team member's details after the role assignment meeting. Until then, only Mallhar (Lead / Integration) is authorized to work across all layers.

| # | Real Name | GitHub Username | Role | Primary Layer(s) | Feature Branch Pattern | AI Authorization Scope |
|---|---|---|---|---|---|---|
| 1 | Mallhar | `Mallhar03` | Lead / Integration Architect | ALL layers (integration & review only) | `feature/mallhar-*` | All layers — read/review any, write with team sign-off |
| 2 | *(to be assigned)* | *(pending)* | ML / NLP Owner | `nlp/`, `decay/` | `feature/<username>-*` | `nlp/` and `decay/` only; cross-layer changes require Mallhar approval |
| 3 | *(to be assigned)* | *(pending)* | Backend / Data Owner | `scraper/`, `api/`, `alerts/`, `db/` | `feature/<username>-*` | `scraper/`, `api/`, `alerts/` only; `contracts.py` changes need team sign-off |
| 4 | *(to be assigned)* | *(pending)* | Frontend Owner | `frontend/` | `feature/<username>-*` | `frontend/` only; API schema changes require Backend owner approval first |

**Update instruction for Mallhar:** Replace each `*(to be assigned)*` row with the teammate's real name and GitHub username after the role sync. AI models will use this table to self-enforce layer isolation.

### 6.2 Rules for AI Models Based on This Table

1. **Identify your user.** At the start of a session, determine which row in 6.1 matches the person invoking you.
2. **Respect the AI Authorization Scope column.** If the user asks you to edit a file outside their scope, explain the boundary and suggest they announce the cross-layer change in the team chat first.
3. **Never touch `contracts.py`** unless the user is in row 1 (Mallhar) OR the change has explicit approval from all affected layer owners (noted in the PR description).
4. **Never touch `data/atomberg_demo.csv`** regardless of who is asking.
5. **When in doubt, stop and ask.** Do not guess and generate code that crosses layer boundaries silently.

---

## 7. Layer Rules — DO and DON'T

### Scraper (`scraper/`)

**DO:**
- Output only `Review` objects (from `contracts.py`)
- Compute `months_since_purchase` if purchase date is available
- Use `review_id = f"{platform}_{url_hash}"` for deterministic IDs
- Store raw scraped data in `data/` with your name prefix before processing
- Handle platform-specific quirks silently (log warnings, don't crash)

**DON'T:**
- Do NLP, tagging, or scoring inside the scraper
- Commit any raw CSV with >1000 rows to git (gitignored, but stay vigilant)
- Hit production rate limits — add delays, use headers responsibly
- Invent a new `Review` schema — extend `contracts.py` with team approval

**Definition of Done:**
- [ ] Produces `Review` objects from `contracts.py`
- [ ] Computes `months_since_purchase` from available dates
- [ ] Uses deterministic `review_id`
- [ ] Handles platform quirks via logging — no crashes
- [ ] Has `tests/test_scraper.py` with a mock HTTP test

---

### NLP (`nlp/`)

**DO:**
- Accept `list[Review]`, return `list[FeatureSentiment]`
- Set `confidence` honestly — low confidence beats false confidence
- Log which model/approach you're using at INFO level on startup
- Keep model weights outside the repo (HuggingFace Hub or local path via `.env`)
- Handle the case where a review mentions NO scoreable feature (`Sentiment.NONE`)

**DON'T:**
- Use the scraper or decay modules — your inputs come from `contracts.Review`
- Load model weights at import time (lazy-load inside functions)
- Hardcode feature keywords — must be driven by `FeatureTag` enum
- Assume `purchase_date` is never None — always check `months_since_purchase`

**Definition of Done:**
- [ ] Accepts `list[Review]`, returns `list[FeatureSentiment]`
- [ ] Sets `confidence` honestly
- [ ] Logs model/approach at INFO on startup
- [ ] Handles `Sentiment.NONE` for reviews mentioning no feature
- [ ] Has `tests/test_nlp.py` with at least one known-input → known-output test
- [ ] Model weights lazy-loaded inside functions, not at import time

---

### Decay (`decay/`)

**DO:**
- Accept `list[FeatureSentiment]`, produce `list[MonthlyFeatureScore]`
- Apply the fixed month bins: `[1, 3, 6, 9, 12, 18]`
- Set `low_confidence = True` if `review_count < 10`
- Fire `DecayAlert` only when a ≥2-sigma drop is detected between consecutive buckets
- Treat `Sentiment.NONE` as excluded from scoring (do not count toward denominator)

**DON'T:**
- Average ratings directly (stars ≠ CIS score)
- Fire alerts for noisy buckets with < 5 reviews
- Implement your own data shapes — use `contracts.py`
- Return partial results silently — raise if input is empty

**Definition of Done:**
- [ ] Accepts `list[FeatureSentiment]`, produces `list[MonthlyFeatureScore]`
- [ ] Applies fixed month bins `[1, 3, 6, 9, 12, 18]`
- [ ] Sets `low_confidence = True` when `review_count < 10`
- [ ] Fires `DecayAlert` ONLY for ≥ 2-sigma drops between consecutive buckets
- [ ] Has `tests/test_decay.py` with: CIS known-input test + alert-fires test on Atomberg data

---

### API (`api/`)

**DO:**
- Wrap `MonthlyFeatureScore` and `DecayAlert` in Pydantic response models
- Auto-generate and expose `/docs` (FastAPI default) — this is how frontend discovers the API
- Version all routes: `/v1/scores`, `/v1/alerts`
- Return meaningful HTTP status codes (422 for validation, 404 for unknown product, 200 for success)
- Implement a `/health` endpoint that returns `{"status": "ok", "version": "..."}`

**DON'T:**
- Implement business logic in routes — routes are thin wrappers
- Import from `nlp/` or `scraper/` directly in routes
- Return raw exceptions to the client — always wrap in JSON error shapes
- Change API response schema without updating the frontend team first

**Definition of Done:**
- [ ] Wraps `MonthlyFeatureScore` and `DecayAlert` in Pydantic response models
- [ ] Exposes `/health`, `/v1/scores`, `/v1/alerts` with correct schemas
- [ ] Routes are thin wrappers — no business logic
- [ ] Auto-exposes `/docs`
- [ ] Has `tests/test_api.py` with health check + schema tests

---

### Frontend (`frontend/`)

**DO:**
- Consume the API only via HTTP — never import Python modules
- Display the decay curve for each feature per product as the primary UI
- Clearly mark low-confidence data points (grey out or add ⚠️)
- Show `DecayAlert` as a distinct visual element — this is the hero feature
- Default view: Atomberg Renesa+, all features, M1–M18 timeline

**DON'T:**
- Hardcode data — always fetch from the API
- Implement scoring or business logic in JavaScript
- Change the API response format — talk to the API owner instead
- Over-engineer the frontend — a clean, readable chart beats a fancy broken one

**Definition of Done:**
- [ ] Primary view: decay curve per feature, M1–M18 timeline
- [ ] CIS score cards per product visible on load
- [ ] `DecayAlert` shown as a distinct, visually striking element
- [ ] Low-confidence data points visually marked
- [ ] Fetches all data via HTTP — zero Python imports
- [ ] Does NOT hardcode any score values

---

### Alerts (`alerts/`)

**DO:**
- Consume `list[DecayAlert]` from the decay layer
- Log every alert at INFO level with full details
- Keep alert triggering logic stateless — same input → same output always

**DON'T:**
- Re-implement decay detection — trust `DecayAlert` from `contracts.py`
- Send live notifications in v1 (no email/Slack/push — that's v2)
- Store alert state in memory between runs

**Definition of Done:**
- [ ] Consumes `list[DecayAlert]`
- [ ] Logs every alert at INFO level with full structured details
- [ ] Alert triggering is stateless
- [ ] In v1: dashboard-only, no live Slack/email (v2 scope)

---

## 8. Open Questions (Pre-Code, Needs Decision)

| # | Question | Status | Owner |
|---|---|---|---|
| OD-01 | Scraping: live vs pre-collected dataset for demo? | ❓ Open | Backend Owner |
| OD-02 | NLP model: fine-tuned BERT vs zero-shot ABSA? | ❓ Open | ML Owner |
| OD-03 | CIS formula: Wilson vs Clopper-Pearson vs Bayesian? | ❓ Open | ML / Data Owner |
| OD-04 | Frontend framework: Vanilla JS + Chart.js vs React vs Svelte? | ❓ Open | Frontend Owner |
| OD-05 | Demo scope: one product (Atomberg) or three? | ❓ Open | Mallhar |
| OD-06 | Demo serving: local only vs deploy to Render / Railway / HF Spaces? | ❓ Open | Mallhar |

Do not implement anything touching an open decision without explicit sign-off in team chat.

---

## 9. Coding Standards (Non-Negotiable)

### Python
- Python 3.10+ — use `match/case`, `|` union types freely
- Type annotations mandatory on every function — parameters AND return type
- `contracts.py` dataclasses for all inter-layer data — no raw dicts, no tuples between layers
- No global mutable state
- No `print()` — use `logging` (DEBUG for verbose, INFO for milestones, WARNING for anomalies, ERROR for failures)
- No `except Exception: pass` — log, re-raise, or convert to domain error; silent failures kill demos
- `python-dotenv` for all environment variables — zero hardcoded credentials
- `requirements.txt` pinned versions (`==`) — update after every `pip install`

### Files and Modules
- Python files: `snake_case.py`
- Test files: `test_<module>.py` inside `tests/`
- Per-layer config: `config.py` inside the layer directory — never a global config imported by all layers

---

## 10. For AI Models — Operating Instructions

If you are an AI coding assistant (Gemini, Claude, GPT, Cursor, etc.) helping a teammate, follow these rules in order:

1. **Read `contracts.py` first.** Before writing any function that touches inter-layer data, read the contracts file.
2. **Check Section 6** to identify your user's role and authorized layers.
3. **Do not edit files outside your user's authorized scope** without announcing it in the team chat first.
4. **Do not modify `data/atomberg_demo.csv`.** Under any circumstances.
5. **Do not modify `contracts.py`** unless your user is Mallhar or explicit team sign-off is documented.
6. **Always add type annotations.** Never suggest code without them.
7. **Always use `logging` over `print`.** Fix any `print()` you encounter in passing.
8. **Month buckets are `[1, 3, 6, 9, 12, 18]`.** Do not suggest other windows.
9. **Do not propose a database schema** for v1. File-based only.
10. **Do not suggest deploying to production** unless explicitly asked. Make the local demo work first.
11. **Run `pytest` mentally** before submitting a suggestion. If your change would break existing tests, say so before writing it.
12. **When unsure about a cross-layer interface, stop and ask.** Do not guess.
13. **The demo product is Atomberg Renesa+.** Never hardcode its name in logic — always use `product_id` as a parameter.

---

## 11. Environment Setup (Every Teammate, Once)

```bash
# 1. Clone
git clone git@github.com:Mallhar03/claim-check-agent.git claimcheck
cd claimcheck

# 2. Python env
python3 -m venv .venv
source .venv/bin/activate     # Windows: .venv\Scripts\activate

# 3. Install dependencies
pip install -r requirements.txt

# 4. Create local .env
cp .env.example .env
# Fill in your own values — never commit .env

# 5. Verify contracts
python3 -c "from contracts import FeatureTag; print('OK:', FeatureTag.NOISE)"

# 6. Run tests
pytest tests/ -v

# 7. Verify CONTEXT.md is gitignored
git status    # CONTEXT.md must NOT appear
```

---

## 12. Session Checklist — Every Coding Session

Before you write a line:
- [ ] `bash scripts/start_session.sh` — syncs with upstream, checks working tree
- [ ] You are on `feature/<your-branch>`, NOT main
- [ ] You have rebased on `origin/main` with `git rebase origin/main`
- [ ] You have loaded CONTEXT.md into your AI session

Before you commit:
- [ ] `bash scripts/pre_commit_check.sh`
- [ ] `pytest tests/ -v` passes
- [ ] Commit message follows Conventional Commits format
- [ ] You have NOT staged `data/atomberg_demo.csv` or any `.env` file

Before you open a PR:
- [ ] Rebased on latest `origin/main`
- [ ] Pushed with `--force-with-lease`
- [ ] PR description explains WHAT changed and WHY
- [ ] At least one teammate has given verbal LGTM

---

*This document is maintained by the lead architect.*
*Sections 1–5 and Section 9 are locked — changes require Mallhar's approval.*
*Section 6 (User → Role → AI map) will be updated by Mallhar after the team role sync.*
*Section 8 (Open Questions) decisions must be logged here when resolved.*
*Current status: Pre-coding. Infrastructure complete. Role assignments pending.*
