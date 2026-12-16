# Muhammad Omer Tech Wala — Personal Portfolio

A modern, minimalist, English-only personal portfolio with a private Supabase-backed Admin Dashboard, built in **5 clean files** for **GitHub + Render + Supabase**.

## Files in This Project
1. `index.html` — Public portfolio (`Home`, `About`, `My Work`, `Education: Rehan School`, `Socials`, `Contact via Linktree`).
2. `admin.html` — Private admin dashboard (login, stats, Work CRUD + Live Preview, Backup JSON importer, Socials manager, Site Settings).
3. `config.js` — Shared Supabase URL & Anon Key configuration.
4. `supabase-setup.sql` — Database tables, Row-Level Security (RLS) policies, Storage bucket, initial 4 social profiles, and 14 backup projects imported as `draft`.
5. `README.md` — Setup & deployment guide.

---

## Step 1: Set Up Supabase (Database + Auth)
1. Create a project at [supabase.com](https://supabase.com).
2. Open **SQL Editor**, paste the contents of `supabase-setup.sql`, and click **Run**.
   - This creates `site_settings`, `social_profiles`, `work_items`, RLS policies, the `portfolio-images` storage bucket, your 4 initial socials, and all 14 backup projects as **Drafts**.
3. Go to **Authentication -> Providers -> Email** (or **User Signups**) and **disable "Allow new users to sign up"** so no public visitor can create an admin account.
4. Go to **Authentication -> Users -> Add User** and create your single admin email + password.
5. Go to **Project Settings -> API** and copy:
   - **Project URL**
   - **anon / public key** *(never use `service_role` in `config.js`)*

---

## Step 2: Configure `config.js`
Open `config.js` and replace the placeholders:
```js
window.PORTFOLIO_CONFIG = {
  SUPABASE_URL: 'https://your-project-id.supabase.co',
  SUPABASE_ANON_KEY: 'your-anon-public-key'
};
```

---

## Step 3: Deploy via GitHub + Render
1. Push this folder to a GitHub repository.
2. In [Render](https://render.com), click **New + -> Static Site** and connect your GitHub repo.
3. Settings:
   - **Build Command:** *(leave empty)*
   - **Publish Directory:** `.`
4. *(Optional)* Under **Redirects/Rewrites**, add a Rewrite rule:
   - Source: `/admin` -> Destination: `/admin.html` -> Action: `Rewrite`
5. Click **Create Static Site**.

---

## Step 4: Review & Publish Your Content
1. Open `https://your-site.onrender.com/admin.html` (or `/admin`) and sign in with your Supabase admin email & password.
2. Go to **Site Settings** and add your **Linktree URL** to enable the public **Contact** buttons.
3. Go to **Work Items** and review the 14 imported `Draft` projects:
   - Fix **Number Guessing Game** (ID 8 — backup description described a To-Do List app).
   - Fix **Calculator with GUI** (ID 10 — backup description ended with `"Ad"`).
   - Test/clean any CodePen `/editor/` or `fbclid=` links.
   - Preview each item and click **Publish Now** only for entries you want visible publicly.
