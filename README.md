# Traditional Khmer Recipes (Battambang Province)

**Live Application:** https://traditionalfoods.vercel.app

---

## 1. What this is

This is a community archive of traditional Khmer dishes from Battambang province. Anyone can browse and search the published collection without an account; registered contributors can submit a family or village recipe with a photo, and a small team of kitchen reviewers checks each submission before it goes public. It started as a static list of nine heritage dishes in Sprint 1 and has grown, sprint by sprint, into a full contribute → review → publish pipeline backed by Supabase.

## 2. Who it's for

The primary audience is Cambodians — in Battambang and beyond — who want to find or pass down a dish the way their family or village actually makes it, plus anyone researching or teaching Khmer food culture. Decisions made with that audience in mind:

- **Khmer first, with a real language switcher.** The whole interface ships in both Khmer and English, and a ខ្មែរ / EN toggle in the header switches between them. Khmer is the default for every first-time visitor; the choice is remembered in `localStorage`. Dish titles are still required in Khmer script (validated against the `ក-៿` Unicode range), and contributors may optionally add English translations of the ingredients and steps — where no translation exists, English readers see the Khmer original rather than a blank. The one deliberate exception is the `/review` 403 screen and the error/404 boundaries, which stay bilingual in a single view because they render outside the language context.
- **Phones first.** The layout is a single-column, card-based grid that reflows at `sm`/`lg` breakpoints rather than a desktop table; images lazy-load; the archive is paginated at 6 recipes per page instead of shipping the whole dataset to a mobile connection at once.
- **Slow connections.** Client-side data fetching is scoped to exactly what the screen needs (`select('*').eq('status', 'published')` for the public list, not the whole table), and uploaded photos are capped at 5 MB.
- **Sources are named, not anonymized by default.** Every entry carries a "Source / Contributor Name" field, shown on the recipe card, the detail page, the review queue, and the contributor's own dashboard — so a dish stays attached to the person or place it came from. If a contributor leaves it blank, it falls back to their account name rather than going uncredited.

## 3. How it works

**Stack:** Next.js (App Router) deployed on Vercel for the site; Supabase for auth, the Postgres database, and photo storage.

**Data model** (the base tables and RLS policies were created in the Supabase dashboard; the policies are recorded in `000`, and later schema changes live in [`db/migrations/`](./db/migrations/) and are run by hand in the SQL editor):

- `entries` — one row per recipe: `id`, `title` (Khmer), `title_en`, `ingredients`, `steps`, `ingredients_en`, `steps_en`, `source` (provenance/contributor, Khmer), `source_en`, `photo_url`, `owner` (→ `auth.users`), `status`, `created_at`.
- `reviewers` — the allowlist of accounts permitted to approve or return submissions.

`ingredients_en` and `steps_en` are nullable English translations added by [`001_bilingual_entries.sql`](./db/migrations/001_bilingual_entries.sql). By design the Khmer text in `ingredients` / `steps` is required and authoritative, and a null translation simply means the English reader sees the Khmer original. The app also tolerates those columns not existing yet, saving without them if `001` has not been run.

**Three entry statuses**, surfaced everywhere with bilingual badges:

| Status      | Meaning                                     | Who sees it                                                             |
| ----------- | ------------------------------------------- | ----------------------------------------------------------------------- |
| `pending`   | Just submitted, waiting in the review queue | The owner (`/my-entries`, detail page banner) and reviewers (`/review`) |
| `returned`  | A reviewer sent it back for changes         | The owner only, with an edit-and-resubmit prompt                        |
| `published` | Approved and live                           | Everyone, via the public archive and search                             |

**Who can read/write what** (enforced as Postgres Row-Level Security policies on `entries` and the `photos` storage bucket, plus one RPC — see Section 4):

- `SELECT`: anyone can read `status = 'published'`. A signed-in owner can also read their own rows in any status, and a reviewer (`is_reviewer()`) can read every row, which is how `/review` lists pending entries.
- `INSERT`: signed-in users only, with `auth.uid() = owner` and `status = 'pending'`, so nobody can insert an already-published entry.
- `UPDATE`: owner only, and the row must stay `pending` after the edit, so editing a returned or published entry sends it back for review. A reviewer may save their own entry with another status. Reviewing other people's entries goes only through `review_entry` (see Section 4).
- `DELETE`: owner only (`auth.uid() = owner`); a logged-out caller has no `uid` and can delete nothing.
- The exact policies are recorded in [`000_rls_policies.sql`](./db/migrations/000_rls_policies.sql).
- Storage reads are public (so recipe photos render for visitors); storage writes/deletes are restricted to the uploader's own `{user_id}/...` folder path.

**Not yet in the repo:** the `review_entry` and `is_reviewer()` function bodies and the `photos` storage policies were created in the Supabase dashboard and live only there. Only the `entries` policies are recorded (in `000`). Recording these in a migration the same way is the next step.

**Search** (`app/recipes/page.tsx`). The page loads the published entries once, then filters them in the browser as the user types. A recipe matches if the typed text appears anywhere inside its Khmer or English title, its Khmer or English source, its category, or its Khmer or English ingredients (`String.includes`). Substring matching suits Khmer, which is written without spaces between words, so typing អាម៉ុក finds អាម៉ុកត្រី; and because English ingredients are searched too, an English query like "fish" still finds a Khmer-titled entry. Known limits: text is not Unicode-normalised, so the same Khmer word stored with a different character order or a zero-width space will not match; there is no typo or spelling-variant tolerance ("amoc" does not find "amok"); and filtering in the browser is fine for the current 10 entries but would need to move into a database query at a larger size.

## 4. Security decisions

**The gate: `review_entry`.** Publishing is not a client-side status update. The review queue calls a single Postgres RPC, `review_entry(entry_id, decision)`, and only that function is allowed to move an entry out of `pending`. The function itself checks the caller against the `reviewers` table (via `is_reviewer()`) before touching the row, so the decision of _who may publish_ is enforced in the database, not in the browser.

**What the "Publish" button does and doesn't protect.** The Approve/Reject buttons in `ReviewQueue.tsx` are only rendered after the server (`app/review/page.tsx`) has already confirmed `is_reviewer()` is `true` for that session — a non-reviewer is shown a 403 screen before the buttons ever exist. That gate is a UX convenience, not the security boundary: even if someone found the button in dev tools, or called `supabase.rpc('review_entry', …)` directly from the console, the RPC re-checks reviewer status itself and returns `false`/an error instead of publishing. The client additionally requires the RPC to return `data === true` before it treats an entry as published, so a network hiccup can't be misread as a successful review. Hiding the button prevents confusion; the database grant is what prevents abuse.

**Decisions the briefs left to us:**

- **What a returned entry tells its author.** Rather than a generic "not found" or silence, a returned recipe shows a bilingual banner on its own detail page explaining a curator asked for changes, with a direct link to edit and resubmit. We chose transparency over silently hiding it, since a contributor with no feedback has no way to improve a submission.
- **Reviewers cannot take down an already-published entry.** `/review` only ever lists `status = 'pending'` rows, and there is no "unpublish" action anywhere in the UI. This was a deliberate scope limit for this sprint: the RPC and UI were built to gate _new_ submissions, not to moderate content that's already live. A takedown path (a dedicated RPC + confirmation UI, separate from `review_entry`) is the natural next addition if that need comes up.
- **What search shows a contributor about their own pending work.** The public search/browse page (`/recipes`) queries `status = 'published'` only — a contributor's own pending or returned entries never appear there, even to themselves. They see that status exclusively on `/my-entries` and on the entry's own detail page. We kept search strictly "what's public is public" so the archive's search results can't be used to infer what's sitting in the queue.

## 5. AI use

### Which models, and through what

Two AI tools were used, one after the other:

1. **Gemini Flash 3.8 in Antigravity** (Sprint 1 to 2026-11-07). Antigravity does not add a model trailer. From 2026-10-16 the Gemini commits are marked `[AI-assisted]` or `(AI-assisted)` in the subject line. Earlier ones (Sprint 1 and early Sprint 2) were not tagged, so they cannot be counted from the git log.
2. **Claude Code** in the terminal and the VS Code extension (from 2026-11-10). Each commit records the model in a `Co-Authored-By` trailer.

The tagged split can be checked with:

```sh
git log --format='%s' | grep -ci 'ai-assisted'          # Gemini commits
git log --format='%(trailers:key=Co-Authored-By,valueonly)' | sed 's/ <.*//' | grep . | sort | uniq -c   # Claude commits
```

| Model                          | Tool        | Commits                                  | What it was used for                                                                                                                                                                                                                                                                                                                                                          | Keep using it?                                                                                    |
| ------------------------------ | ----------- | ---------------------------------------- | ----------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- | ------------------------------------------------------------------------------------------------- |
| **Gemini Flash 3.8**           | Antigravity | 16 tagged, plus untagged Sprint 1–2 work | Sprint 1: CSS design tokens, layout scaffolding, the heritage recipe dataset. Sprint 2: Supabase schema, auth, photo upload and RLS policies. Sprint 2–3: the review queue and `pending` status flow, resubmitting edited entries, contributor attribution on cards, the detail page, the queue and the forms, guest navigation, plus the development journal and Sprint docs | **No.** Replaced by Claude Code from 2026-11-10                                                   |
| **Claude Opus 5 (1M context)** | Claude Code | 11                                       | Multi-step work where the cause could be in the code, the database or the font metrics: the bilingual architecture, the headless-browser audit, the database forensics, the five migrations, the Khmer translations                                                                                                                                                           | **Yes.** Held the whole codebase plus live DB state across long chases that crossed several files |
| **Claude Fable 5**             | Claude Code | 3                                        | Small scoped edits and quick factual answers: font swaps, "which font is this", one-line diagnoses                                                                                                                                                                                                                                                                            | **Yes, for that only.** Fast and cheap when the change is one or two lines                        |
| **Claude Sonnet 5**            | Claude Code | 2                                        | Mechanical, well-specified work: the README rewrite, deleting dead files and dependencies                                                                                                                                                                                                                                                                                     | **Yes.** Fine when the task is clear and the risk is low                                          |
| **Claude Opus 5.5**            | Claude Code | 5                                        | Checking the live site against the submission checklist, filling in this README and rewriting this section, recording the live RLS policies in `000`, documenting search                                                                                                                                                                                                       | **Yes.**                                                                                          |

The Khmer recipe text and source credits in migrations `003` and `005` were translated by Claude and then checked by a native Khmer speaker.

## 6. Sources and credits

Each entry in the archive carries a "Source / Contributor Name" field, shown on its card, detail page, and in the review queue, so every dish stays attributed to where it came from rather than the app.

The 10 published entries credit their sources by **place, not by named individual**. These are the credits as stored in the live `source_en` / `source` columns (checked 2026-12-01):

| Dish          | Source (English)                     | Source (Khmer)                 |
| ------------- | ------------------------------------ | ------------------------------ |
| Khor Mam      | Battambang                           | បាត់ដំបង                       |
| Kralan        | Roadside stalls on National Road 5   | តូបលក់តាមដងផ្លូវជាតិលេខ ៥      |
| Song Vak      | Sangkae riverside kitchens           | ផ្ទះបាយតាមមាត់ទន្លេសង្កែ       |
| Lort Jrouk    | Psar Boeung Chhouk noodle stalls     | តូបលក់មីនៅផ្សារបឹងឈូក          |
| Larb Khmer    | Family tables across Battambang town | តុបាយគ្រួសារក្នុងក្រុងបាត់ដំបង |
| Mee Kola      | Psar Boeung Chhouk noodle stalls     | តូបលក់មីនៅផ្សារបឹងឈូក          |
| Teuk Kreung   | Ek Phnom village homes               | ផ្ទះអ្នកភូមិឯកភ្នំ             |
| Num Banh Chok | Psar Nath morning market             | ផ្សារណាត់ពេលព្រឹក              |
| Prahok Ktis   | Battambang town family tables        | តុបាយគ្រួសារក្រុងបាត់ដំបង      |
| Amok Trey     | Sangkae riverside kitchens           | ផ្ទះបាយតាមមាត់ទន្លេសង្កែ       |

## 7. Running it locally

### Prerequisites

- **Node.js 20 or newer** (developed on v24.15.0). Next.js 16 will not run on Node 18.
- **npm** (developed on 11.12.1). The repo has a `package-lock.json`; there is no bun or pnpm lockfile.
- A **Supabase project** — either your own, or access to the existing one.

### Clone, install, run

```sh
git clone https://github.com/MONYROTH007/Traditional_Food.git
cd Traditional_Food
npm install

# create .env.local first (see below), then:
npm run dev           # http://localhost:3000
```

Other scripts:

```sh
npm run build         # production build
npm run start         # serve the production build
npm run lint          # eslint
npm run format        # prettier --write .
npx tsc --noEmit      # type-check without emitting
```

### Environment variables

Create `.env.local` in the repo root. It is already covered by `.gitignore` (`.env*`) and has never been committed — verify with `git log --all --diff-filter=A --name-only | grep '^\.env'`, which returns nothing.

| Variable                        | Where to find it                                            |
| ------------------------------- | ----------------------------------------------------------- |
| `NEXT_PUBLIC_SUPABASE_URL`      | Supabase dashboard → Project Settings → API → _Project URL_ |
| `NEXT_PUBLIC_SUPABASE_ANON_KEY` | Same screen → Project API keys → **`anon` / publishable**   |

No value is printed anywhere in this repo.

**The anon key is public by design.** It is Supabase's _publishable_ client key, meant to ship to the browser — every page here is a client component that talks to Supabase directly, so it is in the served JavaScript by necessity. It is safe only because every table it can reach is behind the Row-Level Security policies in Section 3 and the `review_entry` gate in Section 4. Do **not** add the `service_role` key to this project: it bypasses RLS entirely, and prefixing anything with `NEXT_PUBLIC_` would publish it to every visitor.

### Deploying

This is a stock Next.js App Router project, so any Next-capable host works. On Vercel: import the repo and set the same two `NEXT_PUBLIC_SUPABASE_*` variables. Note that the project was migrated from a Vite/TanStack Start setup earlier in the semester, so a host still serving that older build will need a fresh deploy from `main`.

## 8. Submission checklist

- Live URL loads logged out and shows published entries only: ✅ https://traditionalfoods.vercel.app — logged out, the API returns 10 rows, all `published` (checked 2026-12-01)
- A stranger cannot publish their own entry through the page or the console: ✅ logged out, `/review` shows the 403 screen and the `reviewers` table returns nothing; calling `review_entry` from the console as a non-reviewer was refused (tested 2026-12-01)
- Logged out, the API returns nothing pending or returned: ✅ yes, `?status=in.(pending,returned)` returns `[]` (tested 2026-12-01)
- Contributors can edit and delete only their own entries: ✅ tested with two accounts: neither could edit or delete the other's entry (2026-12-01)
- No secrets anywhere in the repo history: ✅ `git log --all --diff-filter=A --name-only | grep .env` finds no files, and `git log --all -p` contains no Supabase keys or JWTs (checked 2026-12-01)
- At least eight real entries, each with a credited source: ✅ 10 published, each with a source in Khmer and English (see Section 6)
- Khmer renders on every screen a user meets, including the queue: ✅ `/`, `/recipes`, `/login`, `/contribute`, `/my-entries` and `/review` all render Khmer in Siemreap/Moul with no missing-glyph characters; `ReviewQueue.tsx` labels are Khmer
- Works at phone width: ✅ headless Edge at 375 px and 1280 px, no horizontal overflow on any main page (2026-12-01)
- No test entries, lorem ipsum or TODO comments in shipped pages: ✅ no lorem/TODO/FIXME in `app/` or `src/`; none of the 10 published entries is a test entry (the stray test entry noted in the development journal is not public)
- No console errors on the main pages: ✅ none on the six main pages at either width (headless Edge, 2026-12-01)
- `jesseorndorff` is a collaborator on this repo: ✅
- Supabase project restored and awake on: ✅ 2026-12-01 (the API answered)
- Demo video link opens in a private window: ✅
- Reflection pasted in the Canvas submission: ✅
- Posted in the Show Your Archive discussion: ✅
- Q&A slot booked: ✅
