# Implementation Plan — Muhammad Omer Tech Wala Personal Portfolio

**Date:** 16 December 2026  
**Source of Truth:** PRD (15 December 2026) & `rehan-project-backup-2026-12-12(1).json`  
**Status:** Plan Only (No code written yet)

---

## 1. What We Understand

### 1.1 Product Goal
Build a **brand-new, modern, polished, English-only** personal portfolio website for **Muhammad Omer Tech Wala**, paired with a **private, authenticated Admin Dashboard** so the owner can manage all projects, products, links, social profiles, and site settings without editing code.

### 1.2 Non-Negotiable Rules & Constraints
- **Brand Name:** Always **Muhammad Omer Tech Wala**.
- **Public Access:** Open to anyone on the internet; **no visitor login** or sign-up.
- **Fresh Visual Design:** Do **not** copy, imitate, or reskin the legacy site (`https://coding-projects-0c0g.onrender.com/`).
- **Ease of Understanding:** Visitors must immediately see who the site belongs to, what it is about, and where to click—no complex layouts, jargon, or long biographies.
- **Strict Authenticity:**
  - Only admin-created or admin-approved **Published** items appear publicly.
  - **No** fake projects, fake screenshots, fake testimonials, fake stats, or empty/dead buttons.
  - Missing `source_code_url` = no source-code button rendered.
- **Navigation (Exact Scope):** `Home`, `About`, `Work`, `Education`, `Socials`, `Contact` (Linktree button).
  - **No Content section** (no blog, video feed, TEDx catalogue, or media library).
- **Education:** Display **Rehan School** only. Never show Foundation Level, Batch 11, Roll No 535, or day/task numbers.
- **Socials:** Show each enabled platform individually with its recognizable icon, platform name as text, handle/label, and clickable link (initial 4: Facebook, YouTube `@MuhammadOmerTechWala`, LinkedIn `muhammad-omer-tech-wala`, Instagram `@muhammad_omer_2012`).
- **Contact:** Opens the owner's **Linktree URL** in a new tab. No contact form, no private email/phone displayed. If Linktree URL is not yet configured in Admin Settings, hide the empty CTA rather than showing a broken button.

### 1.3 Backup Data Understanding (`rehan-project-backup-2026-12-12(1).json`)
- Contains **14 project records** exported on `2026-12-12T04:11:33.589Z`.
- All 14 records must be imported into the database as **`draft`** (never auto-published, including ID 1 which has `featured: 1`).
- HTML descriptions must be **sanitized into plain text** (never executed as raw HTML).
- `day_number` is stored only as internal migration metadata and **never shown publicly**.
- `source_code_url` is empty on all 14 records and must remain empty until the owner adds one.
- **Known issues to flag in Admin for owner review:**
  1. **ID 8 (`Number Guessing Game`):** Description incorrectly describes a To-Do List app.
  2. **ID 10 (`Calculator with GUI`):** Description ends with an incomplete fragment (`"Ad"`).
  3. **CodePen `/editor/` URLs (IDs 5–14)** and **URLs with `fbclid` tracking parameters (IDs 2–4, 11–13):** Flagged for link testing/cleanup before publishing.

---

## 2. Recommended Technical Architecture

To keep the system simple, secure, persistent, and easy to maintain:

| Layer | Recommended Choice | Why |
|---|---|---|
| **Frontend & Routing** | **Next.js (App Router) + TypeScript + Tailwind CSS** | Fast, mobile-first, clean SEO/Open Graph support, server-side rendering for public pages, and built-in API/server actions for admin security. |
| **Database & Auth** | **Supabase (PostgreSQL + Auth + Storage)** | Persistent storage, built-in secure email/password admin login (with public sign-up disabled), Row-Level Security (RLS) so public visitors can only read `published` rows, and image upload storage. |
| **Icons & UI** | **Lucide Icons + custom clean components** | Crisp, recognizable platform/UI icons, zero bloat, accessible keyboard focus states, and `prefers-reduced-motion` support. |
| **Deployment** | **Vercel (or Render)** | Environment variables for secrets (`SUPABASE_URL`, `SUPABASE_ANON_KEY`, `SUPABASE_SERVICE_ROLE_KEY`), zero-downtime deploys. |

---

## 3. Data Model Plan

### 3.1 `work_items`
| Column | Type | Notes |
|---|---|---|
| `id` | `uuid` (PK) | Internal unique ID |
| `type` | `enum('project','product','link')` | Displayed as a badge on public cards |
| `title` | `text` | Required |
| `description` | `text` | Sanitized, owner-approved short text |
| `category` | `text` | Optional (e.g., `Webapp`, `Tools`, `Game`) |
| `image_url` | `text` | Optional real screenshot/image URL |
| `destination_url` | `text` | Primary external link |
| `source_code_url` | `text` | Optional; button hidden if empty |
| `featured` | `boolean` | Default `false` |
| `status` | `enum('draft','published','unpublished')` | Default `draft` |
| `sort_order` | `integer` | Controls display order |
| `legacy_backup_id` | `integer` | Nullable; traceability for imported items |
| `legacy_day_number` | `integer` | Nullable; internal only, never rendered publicly |
| `migration_warning` | `text` | Nullable; flags known issues (e.g., ID 8, ID 10) |
| `created_at` / `updated_at` | `timestamptz` | Auto-managed |

### 3.2 `social_profiles`
`id`, `platform`, `handle`, `profile_url`, `icon_key`, `enabled` (`boolean`), `sort_order` (`integer`), `created_at`, `updated_at`.

### 3.3 `site_settings`
`id`, `brand_name` (default: `Muhammad Omer Tech Wala`), `hero_heading`, `hero_subtitle`, `about_text`, `linktree_url`, `seo_title`, `seo_description`, `updated_at`.

---

## 4. Implementation Phases

1. **Phase 1 — Foundation & Design System**
   - Initialize Next.js + Tailwind project, configure Supabase client/auth/RLS, and create DB tables.
   - Build responsive layout shell, accessible navigation bar, mobile drawer, typography scale, and restrained modern color palette.
2. **Phase 2 — Public Portfolio (`/`)**
   - **Home/Hero:** Brand name, short headline, primary CTA (`View Work`), secondary CTA (`Connect` / `Socials`).
   - **Featured Work:** Shown only if published + featured items exist.
   - **About:** Concise, authentic intro.
   - **Work (`My Work`):** Grid of `published` cards with type badge, optional screenshot (or neutral placeholder), description, primary action button, and optional source-code button.
   - **Education:** Displays **Rehan School** only.
   - **Socials:** Individual cards/buttons with icon + platform name + handle.
   - **Contact:** Opens configured Linktree URL in a new tab (hidden if unconfigured).
3. **Phase 3 — Private Admin Dashboard (`/admin`) & Migration**
   - Protected `/admin/login` (no public sign-up, `noindex` meta tag).
   - Dashboard stats (Total, Published, Draft/Unpublished — real DB counts only).
   - Work CRUD form + live card preview + link validation warnings + Publish/Unpublish/Delete confirmation.
   - Social profiles manager (add, edit, toggle enable, reorder).
   - Site Settings manager (Hero copy, Linktree URL, SEO).
   - One-time idempotent import script for the 14 backup records into `draft` status with HTML sanitization and migration warnings on ID 8, ID 10, and `/editor/` or `fbclid` links.
4. **Phase 4 — QA, Accessibility & Launch Readiness**
   - Test responsive widths (`320px`, `375px`, `390px`, `430px`, `768px`, `1366px`, `1440px`).
   - Verify keyboard navigation, reduced motion, link safety (`rel="noopener noreferrer"`), and RLS security.
   - Hand off launch checklist (Linktree URL, admin credentials, review & publish approved drafts).

---

## 5. Sample Screens & How It Works

Below are visual wireframes and functional walkthroughs of the key screens.

### 5.1 Screen 1: Public Portfolio — Home, Hero & Featured Work (Desktop)

```text
+-----------------------------------------------------------------------------+
|  Muhammad Omer Tech Wala          Home  About  Work  Education  Socials  [Contact ->] |
+-----------------------------------------------------------------------------+
|                                                                             |
|   MUHAMMAD OMER TECH WALA                                                   |
|   Exploring AI. Building digital projects. Sharing ideas.                   |
|                                                                             |
|   Welcome to my online space — explore the projects and ideas               |
|   I have brought to life.                                                   |
|                                                                             |
|   [ View My Work ]    [ Connect on Linktree -> ]                            |
|                                                                             |
+-----------------------------------------------------------------------------+
|  FEATURED WORK (Shown only when admin publishes & features items)           |
|                                                                             |
|  +-----------------------------------+  +--------------------------------+  |
|  | [Screenshot: Quiz Challenge]      |  | (Next featured item if any)    |  |
|  |                                   |  |                                |  |
|  | [Project] [Webapp]                |  |                                |  |
|  | Muhammad Omer Tech Wala Quiz      |  |                                |  |
|  | Challenge                         |  |                                |  |
|  | Interactive quiz platform with    |  |                                |  |
|  | Easy, Medium & Hard tiers...      |  |                                |  |
|  |                                   |  |                                |  |
|  | [ Open Project -> ]               |  |                                |  |
|  +-----------------------------------+  +--------------------------------+  |
+-----------------------------------------------------------------------------+
```

**How it works:**
1. A visitor lands on `/` with **no login required**.
2. They immediately see the brand **Muhammad Omer Tech Wala**, a 1-sentence value proposition, and two clear actions: **View My Work** (scrolls to `#work`) and **Connect on Linktree** (only shown if `linktree_url` is set in Admin Settings).
3. On mobile (`320px–430px`), the top nav collapses into a clean `[Menu]` button with a full-width drawer, and cards stack into 1 column.

---

### 5.2 Screen 2: Public Portfolio — Work, About, Education & Socials

```text
+-----------------------------------------------------------------------------+
|  ABOUT                                                                      |
|  Hi, I'm Muhammad Omer Tech Wala. I'm interested in AI, technology,         |
|  and building practical digital projects and web tools.                     |
+-----------------------------------------------------------------------------+
|  MY WORK                                       Filter: [All] [Project] ...  |
|                                                                             |
|  +------------------------+  +------------------------+  +----------------+ |
|  | [Real Screenshot]      |  | [Real Screenshot]      |  | [Neutral Card] | |
|  | [Project]  Tools       |  | [Project]  Game        |  | [Link]         | |
|  | Simple Alarm Clock     |  | Tic-Tac-Toe Game       |  | Useful AI Tool | |
|  | Multi-alarm clock with |  | Classic two-player 3x3 |  | Curated link   | |
|  | snooze & 12/24h mode.  |  | strategy game.         |  | description.   | |
|  | [ Open Project -> ]    |  | [ Open Project -> ]    |  | [ Visit Link ] | |
|  +------------------------+  +------------------------+  +----------------+ |
|  (Note: Source Code button is hidden when source_code_url is empty)         |
+-----------------------------------------------------------------------------+
|  EDUCATION                                                                  |
|  +-----------------------------------------------------------------------+  |
|  |  [School Icon]  Rehan School                                          |  |
|  +-----------------------------------------------------------------------+  |
+-----------------------------------------------------------------------------+
|  SOCIALS                                                                    |
|  +------------------+ +------------------+ +--------------+ +-------------+ |
|  | [f] Facebook     | | [>] YouTube      | | [in] LinkedIn| | [o] Instagram |
|  | Facebook profile | | @MuhammadOmer... | | muhammad-omer| | @muhammad.. |
|  +------------------+ +------------------+ +--------------+ +-------------+ |
+-----------------------------------------------------------------------------+
|  Muhammad Omer Tech Wala                       [ Contact via Linktree -> ]  |
+-----------------------------------------------------------------------------+
```

**How it works:**
- **My Work:** Queries only `status = 'published'` rows ordered by `sort_order`. If zero items are published yet, it displays a clean, honest empty state (*"Projects are currently being reviewed and will appear here soon."*)—never fake cards.
- **Education:** Hard-scoped to display **Rehan School** only.
- **Socials:** Renders only `enabled = true` profiles, each showing icon + platform name + handle, opening safely in a new tab (`target="_blank" rel="noopener noreferrer"`).

---

### 5.3 Screen 3: Private Admin Login (`/admin/login`)

```text
+-----------------------------------------------------------------------------+
|                                                                             |
|                   +-------------------------------------+                   |
|                   |  Muhammad Omer Tech Wala — Admin    |                   |
|                   |  Sign in to manage your portfolio.  |                   |
|                   |                                     |                   |
|                   |  Email                              |                   |
|                   |  [ admin@example.com              ] |                   |
|                   |                                     |                   |
|                   |  Password                           |                   |
|                   |  [ ••••••••••••••••               ] |                   |
|                   |                                     |                   |
|                   |  [ Sign In ]                        |                   |
|                   +-------------------------------------+                   |
|                                                                             |
+-----------------------------------------------------------------------------+
```

**How it works:**
- Protected by Supabase Auth; public sign-up is disabled.
- Route includes `<meta name="robots" content="noindex, nofollow">`.
- Unauthenticated requests to `/admin` or write APIs are rejected on the server.

---

### 5.4 Screen 4: Private Admin Dashboard (`/admin`)

```text
+-----------------------------------------------------------------------------+
|  Admin: Muhammad Omer Tech Wala     [Work] [Socials] [Settings]   [Log Out] |
+-----------------------------------------------------------------------------+
|  Total Entries: 14    |    Published: 0    |    Draft / Unpublished: 14     |
+-----------------------------------------------------------------------------+
|  [!] Migration Review Needed (2 content issues, 10 editor URLs to verify)   |
+-----------------------------------------------------------------------------+
|  WORK ITEMS                                              [ + Add New Work ] |
|                                                                             |
|  Title                          Type     Status   Warning        Actions    |
|  -------------------------------------------------------------------------- |
|  1. Quiz Challenge       (*)    Project  Draft    -              [Edit][Pub]|
|  2. Basic Quiz App              Project  Draft    fbclid URL     [Edit][Pub]|
|  ...                                                                        |
|  8. Number Guessing Game        Project  Draft    [!] Wrong desc [Edit][Pub]|
|  10. Calculator with GUI        Project  Draft    [!] Ends "Ad"  [Edit][Pub]|
+-----------------------------------------------------------------------------+
```

**How it works:**
1. Displays real counts from `work_items`.
2. Shows clear warning badges on imported backup items that need fixing (e.g., ID 8's To-Do List description, ID 10's `"Ad"` fragment, and CodePen `/editor/` URLs).
3. Clicking **[Edit]** opens the Editor + Live Preview; clicking **[Pub]** opens a preview confirmation before making the item visible on `/`.
4. Clicking **[Unpublish]** immediately hides a published item from `/` without deleting it.

---

### 5.5 Screen 5: Admin Work Editor & Live Preview

```text
+--------------------------------------+--------------------------------------+
|  EDIT WORK ITEM                      |  LIVE VISITOR PREVIEW                |
|                                      |                                      |
|  Type:    (•) Project ( ) Product    |  +--------------------------------+  |
|           ( ) Link                   |  | [Screenshot Preview]           |  |
|  Title:   [ Number Guessing Game   ] |  |                                |  |
|  Category:[ Game                   ] |  | [Project]  Game                |  |
|  Description:                        |  | Number Guessing Game           |  |
|  [ Guess the secret number in as   ] |  | Guess the secret number in as  |  |
|  [ few tries as possible...        ] |  | few tries as possible...       |  |
|                                      |  |                                |  |
|  Destination URL:                    |  | [ Open Project -> ]            |  |
|  [ https://codepen.io/...          ] |  +--------------------------------+  |
|  [!] Note: URL uses /editor/ path    |                                      |
|                                      |  Status: [ Draft v ]                 |
|  Source Code URL (optional):         |  [x] Feature on Home page            |
|  [                                 ] |                                      |
|                                      |  [ Save Draft ]   [ Publish Now ]    |
|  Screenshot URL or Upload:           |  [ Delete Item ] (with confirmation) |
|  [ https://i.ibb.co/...  ] [Upload]  |                                      |
+--------------------------------------+--------------------------------------+
```

**How it works:**
- Left side edits fields with real-time URL validation and clear warnings.
- Right side shows the **exact card** a public visitor will see—if `Source Code URL` is empty, the Source Code button is not rendered in the preview.
- Saving as **Draft** keeps it private; clicking **Publish Now** asks for confirmation and immediately makes it live on the public portfolio.

---

### 5.6 Screen 6: Admin Socials & Site Settings

```text
+-----------------------------------------------------------------------------+
|  SITE SETTINGS                                                              |
|  Brand Name:    [ Muhammad Omer Tech Wala          ] (Default locked)       |
|  Hero Heading:  [ Exploring AI. Building digital... ]                       |
|  Hero Subtitle: [ Welcome to my online space...     ]                       |
|  Linktree URL:  [ https://linktr.ee/...             ]  [!] Required for CTA |
|  [ Save Settings ]                                                          |
+-----------------------------------------------------------------------------+
|  SOCIAL PROFILES                                         [ + Add Social ]   |
|  Order | Platform  | Handle                   | URL              | Enabled  |
|  1     | Facebook  | Facebook profile         | facebook.com/... | [x] On   |
|  2     | YouTube   | @MuhammadOmerTechWala    | youtube.com/...  | [x] On   |
|  3     | LinkedIn  | muhammad-omer-tech-wala  | linkedin.com/... | [x] On   |
|  4     | Instagram | @muhammad_omer_2012      | instagram.com/.. | [x] On   |
+-----------------------------------------------------------------------------+
```

**How it works:**
- Updating **Linktree URL** and saving immediately enables the **Contact** button in the public navbar, hero, and footer.
- Toggling **Enabled** or reordering rows updates the public **Socials** section immediately.

---

## 6. Open Launch Blockers (Owner Action Needed Before Public Launch)

1. **Linktree URL:** Not provided yet—must be entered in Admin Settings to enable the Contact CTA.
2. **Admin Credentials:** Owner email/password to be configured in Supabase Auth (never committed to code).
3. **Backup Review:** Owner reviews the 14 imported `Draft` items (especially IDs 8 & 10 and CodePen `/editor/` URLs) and publishes only approved items.
4. **Social Links Check:** Owner verifies the 4 initial social URLs in Admin before launch.
