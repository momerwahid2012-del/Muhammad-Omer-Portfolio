-- ============================================================================
-- Muhammad Omer Portfolio — Portfolio Database, Security (RLS) & Backup Seed
-- Run this once in your Supabase Project -> SQL Editor.
-- ============================================================================

-- 1. SITE SETTINGS
create table if not exists public.site_settings (
  id integer primary key default 1 check (id = 1),
  brand_name text not null default 'Muhammad Omer Portfolio',
  hero_heading text not null default 'Exploring AI. Building Ideas. Creating With Technology.',
  hero_subtitle text not null default 'I''m a student passionate about Artificial Intelligence, technology and digital innovation. I enjoy exploring new tools, experimenting with ideas and building useful digital projects.',
  about_text text not null default 'Hi! I''m Muhammad Omer, a student with a passion for Artificial Intelligence, technology, and innovation. I enjoy exploring AI tools, experimenting with new ideas, and creating practical digital projects. I believe technology gives us amazing opportunities to learn, solve problems, and bring creative ideas to life. Through this portfolio, I share my projects, learning experiences, achievements, and progress as I continue developing my skills. My goal is to keep learning, keep creating, and use technology to make a positive difference.',
  linktree_url text not null default '',
  seo_title text not null default 'Muhammad Omer | Official Portfolio',
  seo_description text not null default 'Explore the official portfolio of Muhammad Omer, featuring AI experiments, technology projects, skills and his digital learning journey.',
  updated_at timestamptz not null default now()
);

ALTER TABLE public.site_settings
  ADD COLUMN IF NOT EXISTS brand_name text NOT NULL DEFAULT 'Muhammad Omer Portfolio',
  ADD COLUMN IF NOT EXISTS hero_heading text NOT NULL DEFAULT 'Exploring AI. Building Ideas. Creating With Technology.',
  ADD COLUMN IF NOT EXISTS hero_subtitle text NOT NULL DEFAULT 'I''m a student passionate about Artificial Intelligence, technology and digital innovation. I enjoy exploring new tools, experimenting with ideas and building useful digital projects.',
  ADD COLUMN IF NOT EXISTS about_text text NOT NULL DEFAULT 'Hi! I''m Muhammad Omer, a student with a passion for Artificial Intelligence, technology, and innovation. I enjoy exploring AI tools, experimenting with new ideas, and creating practical digital projects. I believe technology gives us amazing opportunities to learn, solve problems, and bring creative ideas to life. Through this portfolio, I share my projects, learning experiences, achievements, and progress as I continue developing my skills. My goal is to keep learning, keep creating, and use technology to make a positive difference.',
  ADD COLUMN IF NOT EXISTS linktree_url text NOT NULL DEFAULT '',
  ADD COLUMN IF NOT EXISTS seo_title text NOT NULL DEFAULT 'Muhammad Omer | Official Portfolio',
  ADD COLUMN IF NOT EXISTS seo_description text NOT NULL DEFAULT 'Explore the official portfolio of Muhammad Omer, featuring AI experiments, technology projects, skills and his digital learning journey.',
  ADD COLUMN IF NOT EXISTS updated_at timestamptz NOT NULL DEFAULT now();

ALTER TABLE public.site_settings
  ALTER COLUMN seo_title SET DEFAULT 'Muhammad Omer | Official Portfolio',
  ALTER COLUMN seo_description SET DEFAULT 'Explore the official portfolio of Muhammad Omer, featuring AI experiments, technology projects, skills and his digital learning journey.';

UPDATE public.site_settings
SET brand_name = 'Muhammad Omer Portfolio',
    seo_title = 'Muhammad Omer | Official Portfolio',
    updated_at = now()
WHERE id = 1;

UPDATE public.site_settings
SET seo_description = 'Explore the official portfolio of Muhammad Omer, featuring AI experiments, technology projects, skills and his digital learning journey.'
WHERE id = 1 AND seo_description IN (
  'Explore the official portfolio of Muhammad Omer Portfolio, featuring AI experiments, technology projects, skills and his digital learning journey.',
  'Personal portfolio of Muhammad Omer Portfolio. Explore genuine projects, tools, and social profiles.'
);

UPDATE public.site_settings
SET about_text = 'Hi! I''m Muhammad Omer, a student with a passion for Artificial Intelligence, technology, and innovation. I enjoy exploring AI tools, experimenting with new ideas, and creating practical digital projects. I believe technology gives us amazing opportunities to learn, solve problems, and bring creative ideas to life. Through this portfolio, I share my projects, learning experiences, achievements, and progress as I continue developing my skills. My goal is to keep learning, keep creating, and use technology to make a positive difference.',
    updated_at = now()
WHERE id = 1;

ALTER TABLE public.site_settings
  ALTER COLUMN hero_heading SET DEFAULT 'Exploring AI. Building Ideas. Creating With Technology.',
  ALTER COLUMN hero_subtitle SET DEFAULT 'I''m a student passionate about Artificial Intelligence, technology and digital innovation. I enjoy exploring new tools, experimenting with ideas and building useful digital projects.';

-- 2. SOCIAL PROFILES
create table if not exists public.social_profiles (
  id uuid primary key default gen_random_uuid(),
  platform text not null,
  handle text not null default '',
  profile_url text not null,
  icon_key text not null default 'link',
  custom_icon_url text not null default '',
  enabled boolean not null default true,
  sort_order integer not null default 0,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

alter table public.social_profiles
  add column if not exists custom_icon_url text not null default '';

-- 2b. EDUCATION ITEMS
create table if not exists public.education_items (
  id uuid primary key default gen_random_uuid(),
  institution text not null,
  program text not null default '',
  start_date text not null default '',
  end_date text not null default '',
  is_current boolean not null default false,
  description text not null default '',
  enabled boolean not null default true,
  sort_order integer not null default 0,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

-- 2c. CERTIFICATES, DEGREES & ACHIEVEMENTS
create table if not exists public.certificates (
  id uuid primary key default gen_random_uuid(),
  title text not null,
  issuer text not null default '',
  category text not null default 'Certificate' check (category in ('Certificate', 'Degree', 'Achievement')),
  issue_date text not null default '',
  credential_url text not null default '',
  image_url text not null default '',
  description text not null default '',
  enabled boolean not null default true,
  sort_order integer not null default 0,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

-- 2d. SKILLS & TOOLS
create table if not exists public.skills (
  id uuid primary key default gen_random_uuid(),
  name text not null unique,
  category text not null check (category in (
    'AI & AI Tools',
    'Frontend Development',
    'Development Tools',
    'Automation & Platforms',
    'Currently Learning'
  )),
  status text not null check (status in ('Exploring', 'Learning', 'Used in Projects')),
  description text not null default '',
  icon_key text not null default 'code',
  enabled boolean not null default true,
  sort_order integer not null default 0,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

-- 2e. CONTACT FORM RATE LIMITS (stores HMAC IP digests only)
create table if not exists public.contact_rate_limits (
  requester_hash text not null check (requester_hash ~ '^[a-f0-9]{64}$'),
  window_start timestamptz not null,
  request_count smallint not null check (request_count between 1 and 5),
  primary key (requester_hash, window_start)
);

alter table public.contact_rate_limits enable row level security;
revoke all on table public.contact_rate_limits from public, anon, authenticated;
grant all on table public.contact_rate_limits to service_role;

create or replace function public.consume_contact_rate_limit(p_requester_hash text)
returns boolean
language plpgsql
security definer
set search_path = pg_catalog, public, pg_temp
as $$
declare
  request_allowed boolean;
begin
  if p_requester_hash is null or p_requester_hash !~ '^[a-f0-9]{64}$' then
    return false;
  end if;

  delete from public.contact_rate_limits
  where window_start < date_trunc('hour', now()) - interval '24 hours';

  insert into public.contact_rate_limits (requester_hash, window_start, request_count)
  values (p_requester_hash, date_trunc('hour', now()), 1)
  on conflict (requester_hash, window_start)
  do update set request_count = public.contact_rate_limits.request_count + 1
  where public.contact_rate_limits.request_count < 5
  returning true into request_allowed;

  return coalesce(request_allowed, false);
end;
$$;

revoke all on function public.consume_contact_rate_limit(text) from public, anon, authenticated;
grant execute on function public.consume_contact_rate_limit(text) to service_role;

-- 3. WORK ITEMS (Projects, Products, Links)
create table if not exists public.work_items (
  id uuid primary key default gen_random_uuid(),
  type text not null default 'project' check (type in ('project', 'product', 'link')),
  title text not null,
  description text not null default '',
  category text not null default '',
  image_url text not null default '',
  destination_url text not null default '',
  source_code_url text not null default '',
  featured boolean not null default false,
  status text not null default 'draft' check (status in ('draft', 'published', 'unpublished')),
  sort_order integer not null default 0,
  legacy_backup_id integer unique,
  legacy_day_number integer,
  migration_warning text not null default '',
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

-- 4. ROW-LEVEL SECURITY (RLS)
alter table public.site_settings enable row level security;
alter table public.social_profiles enable row level security;
alter table public.work_items enable row level security;
alter table public.education_items enable row level security;
alter table public.certificates enable row level security;
alter table public.skills enable row level security;

-- Public read-only policies
drop policy if exists "Public read site_settings" on public.site_settings;
create policy "Public read site_settings"
  on public.site_settings for select
  to anon, authenticated
  using (true);

drop policy if exists "Public read enabled social_profiles" on public.social_profiles;
create policy "Public read enabled social_profiles"
  on public.social_profiles for select
  to anon
  using (enabled = true);

drop policy if exists "Public read published work_items" on public.work_items;
create policy "Public read published work_items"
  on public.work_items for select
  to anon
  using (status = 'published');

drop policy if exists "Public read enabled education_items" on public.education_items;
create policy "Public read enabled education_items"
  on public.education_items for select
  to anon
  using (enabled = true);

drop policy if exists "Public read enabled certificates" on public.certificates;
create policy "Public read enabled certificates"
  on public.certificates for select
  to anon
  using (enabled = true);

drop policy if exists "Public read enabled skills" on public.skills;
create policy "Public read enabled skills"
  on public.skills for select
  to anon
  using (enabled = true);

-- Admin writes require a trusted app_metadata claim and AAL2.
-- Set app_metadata.portfolio_admin = true using a trusted Supabase admin process.
-- Provision the claim and verify MFA before applying this policy update to production.
drop policy if exists "Admin full access site_settings" on public.site_settings;
drop policy if exists "Admin AAL2 access site_settings" on public.site_settings;
create policy "Admin AAL2 access site_settings"
  on public.site_settings for all
  to authenticated
  using (
    auth.jwt() -> 'app_metadata' ->> 'portfolio_admin' = 'true'
    and auth.jwt() ->> 'aal' = 'aal2'
  )
  with check (
    auth.jwt() -> 'app_metadata' ->> 'portfolio_admin' = 'true'
    and auth.jwt() ->> 'aal' = 'aal2'
  );

drop policy if exists "Admin full access social_profiles" on public.social_profiles;
drop policy if exists "Admin AAL2 access social_profiles" on public.social_profiles;
create policy "Admin AAL2 access social_profiles"
  on public.social_profiles for all
  to authenticated
  using (
    auth.jwt() -> 'app_metadata' ->> 'portfolio_admin' = 'true'
    and auth.jwt() ->> 'aal' = 'aal2'
  )
  with check (
    auth.jwt() -> 'app_metadata' ->> 'portfolio_admin' = 'true'
    and auth.jwt() ->> 'aal' = 'aal2'
  );

drop policy if exists "Admin full access work_items" on public.work_items;
drop policy if exists "Admin AAL2 access work_items" on public.work_items;
create policy "Admin AAL2 access work_items"
  on public.work_items for all
  to authenticated
  using (
    auth.jwt() -> 'app_metadata' ->> 'portfolio_admin' = 'true'
    and auth.jwt() ->> 'aal' = 'aal2'
  )
  with check (
    auth.jwt() -> 'app_metadata' ->> 'portfolio_admin' = 'true'
    and auth.jwt() ->> 'aal' = 'aal2'
  );

drop policy if exists "Admin full access education_items" on public.education_items;
drop policy if exists "Admin AAL2 access education_items" on public.education_items;
create policy "Admin AAL2 access education_items"
  on public.education_items for all
  to authenticated
  using (
    auth.jwt() -> 'app_metadata' ->> 'portfolio_admin' = 'true'
    and auth.jwt() ->> 'aal' = 'aal2'
  )
  with check (
    auth.jwt() -> 'app_metadata' ->> 'portfolio_admin' = 'true'
    and auth.jwt() ->> 'aal' = 'aal2'
  );

drop policy if exists "Admin full access certificates" on public.certificates;
drop policy if exists "Admin AAL2 access certificates" on public.certificates;
create policy "Admin AAL2 access certificates"
  on public.certificates for all
  to authenticated
  using (
    auth.jwt() -> 'app_metadata' ->> 'portfolio_admin' = 'true'
    and auth.jwt() ->> 'aal' = 'aal2'
  )
  with check (
    auth.jwt() -> 'app_metadata' ->> 'portfolio_admin' = 'true'
    and auth.jwt() ->> 'aal' = 'aal2'
  );

drop policy if exists "Admin full access skills" on public.skills;
drop policy if exists "Admin AAL2 access skills" on public.skills;
create policy "Admin AAL2 access skills"
  on public.skills for all
  to authenticated
  using (
    auth.jwt() -> 'app_metadata' ->> 'portfolio_admin' = 'true'
    and auth.jwt() ->> 'aal' = 'aal2'
  )
  with check (
    auth.jwt() -> 'app_metadata' ->> 'portfolio_admin' = 'true'
    and auth.jwt() ->> 'aal' = 'aal2'
  );

-- 5. OPTIONAL STORAGE BUCKET FOR SCREENSHOT UPLOADS
insert into storage.buckets (id, name, public)
values ('portfolio-images', 'portfolio-images', true)
on conflict (id) do nothing;

drop policy if exists "Public view portfolio images" on storage.objects;
create policy "Public view portfolio images"
  on storage.objects for select
  to anon, authenticated
  using (bucket_id = 'portfolio-images');

drop policy if exists "Admin upload portfolio images" on storage.objects;
create policy "Admin upload portfolio images"
  on storage.objects for insert
  to authenticated
  with check (
    bucket_id = 'portfolio-images'
    and auth.jwt() -> 'app_metadata' ->> 'portfolio_admin' = 'true'
    and auth.jwt() ->> 'aal' = 'aal2'
  );

drop policy if exists "Admin delete portfolio images" on storage.objects;
create policy "Admin delete portfolio images"
  on storage.objects for delete
  to authenticated
  using (
    bucket_id = 'portfolio-images'
    and auth.jwt() -> 'app_metadata' ->> 'portfolio_admin' = 'true'
    and auth.jwt() ->> 'aal' = 'aal2'
  );

-- 6. SEED INITIAL SITE SETTINGS
insert into public.site_settings (id, brand_name)
values (1, 'Muhammad Omer Portfolio')
on conflict (id) do nothing;

-- 6b. SEED INITIAL EDUCATION (Rehan School)
insert into public.education_items (institution, program, start_date, end_date, is_current, description, enabled, sort_order)
select 'Rehan School', '', '', '', false, '', true, 1
where not exists (select 1 from public.education_items);

-- 6c. SEED EVIDENCED SKILLS (safe to rerun; preserves existing rows)
insert into public.skills (name, category, status, description, icon_key, enabled, sort_order)
values
  ('ChatGPT', 'AI & AI Tools', 'Exploring', 'Exploring AI-assisted ideas and ways to use them in projects.', 'sparkles', true, 1),
  ('Claude', 'AI & AI Tools', 'Exploring', 'Experimenting with AI-assisted prototypes and project ideas.', 'sparkles', true, 2),
  ('HTML', 'Frontend Development', 'Used in Projects', 'Building the structure of interactive web pages.', 'code', true, 3),
  ('CSS', 'Frontend Development', 'Used in Projects', 'Styling web interfaces, layouts, and responsive pages.', 'layers', true, 4),
  ('JavaScript', 'Frontend Development', 'Used in Projects', 'Adding interactive behavior to web projects and games.', 'terminal', true, 5),
  ('Antigravity', 'Development Tools', 'Exploring', 'Exploring an AI-assisted environment for building projects.', 'sparkles', true, 6),
  ('Supabase', 'Automation & Platforms', 'Used in Projects', 'Connecting portfolio content to a hosted database and authentication.', 'database', true, 7),
  ('Render', 'Automation & Platforms', 'Used in Projects', 'Publishing the portfolio as a static website.', 'cloud', true, 8),
  ('GitHub', 'Development Tools', 'Used in Projects', 'Hosting project source code and published project pages.', 'code', true, 9)
on conflict (name) do nothing;

-- 7. SEED INITIAL 4 SOCIAL PROFILES (only if table is empty)
insert into public.social_profiles (platform, handle, profile_url, icon_key, enabled, sort_order)
select * from (
  values
    ('Facebook', 'Facebook profile', 'https://www.facebook.com/profile.php?id=61583906326508', 'facebook', true, 1),
    ('YouTube', '@MuhammadOmerTechWala', 'https://www.youtube.com/@MuhammadOmerTechWala', 'youtube', true, 2),
    ('LinkedIn', 'muhammad-omer-tech-wala', 'https://www.linkedin.com/in/muhammad-omer-tech-wala/', 'linkedin', true, 3),
    ('Instagram', '@muhammad_omer_2012', 'https://www.instagram.com/muhammad_omer_2012/', 'instagram', true, 4)
) as seed(platform, handle, profile_url, icon_key, enabled, sort_order)
where not exists (select 1 from public.social_profiles);

-- 8. IMPORT 14 BACKUP RECORDS AS DRAFTS (idempotent, sanitized plain text)
insert into public.work_items (
  type, title, description, category, image_url, destination_url, source_code_url,
  featured, status, sort_order, legacy_backup_id, legacy_day_number, migration_warning,
  created_at, updated_at
) values
(
  'project',
  'Muhammad Omer Portfolio Quiz Challenge',
  'A timed tech quiz with Easy, Medium, and Hard levels. It collects student details and shows a score, percentage, and grade.',
  'Webapp',
  'https://i.ibb.co/HLVx1p8v/image.png',
  'https://momerwahid2012-del.github.io/Quiz-App',
  '',
  true,
  'draft',
  1,
  1,
  0,
  '',
  '2026-10-12 16:37:17+00',
  '2026-11-23 07:36:06+00'
),
(
  'project',
  'Basic Quiz Application',
  'A simple quiz application where users can answer questions, check their answers, and see their score.',
  'Webapp',
  'https://i.ibb.co/YTtKp50p/image.png',
  'https://claude.ai/public/artifacts/0b9ba259-7e7d-42d9-adb9-9fb1ba60a4e9?fbclid=IwY2xjawU59stleHRuA2FlbQIxMABwZG9mBWJyaWQRMTZFVGxON0oxZVRtSk8weU1zcnRjBmFwcF9pZBAyMjIwMzkxNzg4MjAwODkyAAEep2-cFv1LMnwslyaM5-Y7FqMgUmIzFZnDABAh-Wq7zKerlMYab8b37cT5bfw_aem_jejnBQP_epCm6EpIiMiBCA',
  '',
  false,
  'draft',
  2,
  2,
  75,
  'Demo URL contains fbclid tracking parameter; verify and clean URL before publishing.',
  '2026-10-12 17:24:02+00',
  '2026-11-17 09:23:31+00'
),
(
  'project',
  'Simple Alarm Clock',
  'Manage multiple alarms with repeat days, sound options, snooze, and 12- or 24-hour time.',
  'Tools',
  'https://i.ibb.co/234dvFkj/image.png',
  'https://claude.ai/public/artifacts/608d5b9d-cc64-47a5-ae74-2466186d6f21?fbclid=IwY2xjawU591lleHRuA2FlbQIxMABwZG9mBWJyaWQRMTZFVGxON0oxZVRtSk8weU1zcnRjBmFwcF9pZBAyMjIwMzkxNzg4MjAwODkyAAEep2-cFv1LMnwslyaM5-Y7FqMgUmIzFZnDABAh-Wq7zKerlMYab8b37cT5bfw_aem_jejnBQP_epCm6EpIiMiBCA',
  '',
  false,
  'draft',
  3,
  3,
  68,
  'Demo URL contains fbclid tracking parameter; verify and clean URL before publishing.',
  '2026-10-12 17:26:07+00',
  '2026-11-17 09:24:13+00'
),
(
  'project',
  'Countdown Timer',
  'A dynamic Countdown Timer built as a coding challenge to practice time management, loops, and real-time timer updates.',
  'Tools',
  'https://i.ibb.co/7x7j81Ts/image.png',
  'https://claude.ai/public/artifacts/a3604b0b-5e79-4f83-8855-b2387ae5c295?fbclid=IwY2xjawU598RleHRuA2FlbQIxMABwZG9mBWJyaWQRMTZFVGxON0oxZVRtSk8weU1zcnRjBmFwcF9pZBAyMjIwMzkxNzg4MjAwODkyAAEep4u189MTXl2J_xgDYTWNPr9eczjTHPUr0vbtKpJQy01-7-Dl1Rj8YcKK09k_aem_QqOQhYp4dM1kLIru2MQvww',
  '',
  false,
  'draft',
  4,
  4,
  61,
  'Demo URL contains fbclid tracking parameter; verify and clean URL before publishing.',
  '2026-10-12 17:27:48+00',
  '2026-11-17 09:24:59+00'
),
(
  'project',
  'Basic Calculator',
  'A calculator for addition, subtraction, multiplication, and division. Building it helped me practise handling button input and displaying results.',
  'Tools',
  'https://i.ibb.co/GbqCCtz/image.png',
  'https://codepen.io/editor/Muhammad-Omer-Tech-Wala/pen/01a13131-eba0-7c68-9044-9ba4f1a70994',
  '',
  false,
  'draft',
  5,
  5,
  27,
  'Demo URL uses CodePen /editor/ path; test and replace with public view URL if needed.',
  '2026-10-13 12:41:26+00',
  '2026-10-13 13:12:51+00'
),
(
  'project',
  'Tic-Tac-Toe Game',
  'A two-player Tic-Tac-Toe game on a 3-by-3 grid. I practised tracking turns and checking the board for a winning line.',
  'Game',
  'https://i.ibb.co/fGdCkGNX/image.png',
  'https://codepen.io/editor/Muhammad-Omer-Tech-Wala/pen/01a13133-4837-7cdf-8fa4-404226816797',
  '',
  false,
  'draft',
  6,
  6,
  29,
  'Demo URL uses CodePen /editor/ path; test and replace with public view URL if needed.',
  '2026-10-13 12:46:19+00',
  '2026-10-13 13:13:36+00'
),
(
  'project',
  'To-Do List App',
  'A task list for adding tasks and marking them complete. Building it helped me practise responding to user input and updating the page.',
  'Tools',
  'https://i.ibb.co/yBZFqSfY/image.png',
  'https://codepen.io/editor/Muhammad-Omer-Tech-Wala/pen/01a13562-7a53-7d88-84db-d438774afd29',
  '',
  false,
  'draft',
  7,
  7,
  47,
  'Demo URL uses CodePen /editor/ path; test and replace with public view URL if needed.',
  '2026-10-13 13:11:45+00',
  '2026-10-13 13:13:58+00'
),
(
  'project',
  'Number Guessing Game',
  'A number-guessing game where players try to find the hidden number.',
  'Tools',
  'https://i.ibb.co/cXSHfkx2/image.png',
  'https://codepen.io/editor/Muhammad-Omer-Tech-Wala/pen/01a13567-e96e-74ad-affd-7c67b0cbe2b9',
  '',
  false,
  'draft',
  8,
  8,
  54,
  'Demo URL uses CodePen /editor/ path; test and replace with public view URL if needed.',
  '2026-10-13 13:24:18+00',
  '2026-10-13 13:24:18+00'
),
(
  'project',
  'Rock, Paper, Scissors Game',
  'An interactive game where players compete against the computer using Rock, Paper, or Scissors with different game modes and challenges.',
  'Game',
  'https://i.ibb.co/NndrgBtd/Screenshot-2026-11-17-133657.png',
  'https://codepen.io/editor/Muhammad-Omer-Tech-Wala/pen/01a1e4b5-2a97-7e00-aebb-7aa7c05c0527',
  '',
  false,
  'draft',
  9,
  9,
  117,
  'Demo URL uses CodePen /editor/ path; test and replace with public view URL if needed.',
  '2026-11-17 09:54:09+00',
  '2026-11-17 09:54:09+00'
),
(
  'project',
  'Calculator with GUI',
  'A graphical calculator interface for carrying out calculations.',
  'Tools',
  'https://i.ibb.co/5Ds2PHG/Screenshot-2026-11-17-132955.png',
  'https://codepen.io/editor/Muhammad-Omer-Tech-Wala/pen/01a1e4b5-1d79-74fb-ae18-c098349d6556',
  '',
  false,
  'draft',
  10,
  10,
  110,
  'Demo URL uses CodePen /editor/ path; test and replace with public view URL if needed.',
  '2026-11-17 09:58:41+00',
  '2026-11-17 09:58:41+00'
),
(
  'project',
  'Contact Book',
  'A digital contact management application that helps users keep their contact information organized in one place for easy storing, finding, and managing.',
  'Tools',
  'https://i.ibb.co/QvtHKjgb/Screenshot-2026-11-17-132546.png',
  'https://codepen.io/editor/Muhammad-Omer-Tech-Wala/pen/01a1e4b5-12fe-7dfa-9d99-28e39643fa9b?fbclid=IwZXh0bgNhZW0CMTAAcGRvZgVicmlkETFOTFkyMERNM3lha0NYU1dGc3J0YwZhcHBfaWQQMjIyMDM5MTc4ODIwMDg5MgABH4Yahvs7r6gWLqgd5WPxXA1TwvfulPhT8hijWBuJvDy-q25iN9maeg3XJmwj_aem_zG749xTNBYCkDv6KbQ5GBQ',
  '',
  false,
  'draft',
  11,
  11,
  96,
  'Demo URL uses CodePen /editor/ path and contains fbclid tracking parameter; verify before publishing.',
  '2026-11-17 09:59:57+00',
  '2026-11-17 09:59:57+00'
),
(
  'project',
  'Unit Converter',
  'A measurement conversion application that makes it easy to convert values between different everyday units.',
  'Tools',
  'https://i.ibb.co/wNrPyNx8/Screenshot-2026-11-16-193549.png',
  'https://codepen.io/editor/Muhammad-Omer-Tech-Wala/pen/01a1e4b5-08f6-74e5-9ec8-877b8f687b5c?fbclid=IwZXh0bgNhZW0CMTAAcGRvZgVicmlkETFOTFkyMERNM3lha0NYU1dGc3J0YwZhcHBfaWQQMjIyMDM5MTc4ODIwMDg5MgABH4Yahvs7r6gWLqgd5WPxXA1TwvfulPhT8hijWBuJvDy-q25iN9maeg3XJmwj_aem_zG749xTNBYCkDv6KbQ5GBQ',
  '',
  false,
  'draft',
  12,
  12,
  89,
  'Demo URL uses CodePen /editor/ path and contains fbclid tracking parameter; verify before publishing.',
  '2026-11-17 10:01:09+00',
  '2026-11-17 10:01:09+00'
),
(
  'project',
  'Currency Converter',
  'A currency conversion application that helps users check exchange rates and calculate the value of one currency in another.',
  'Tools',
  'https://i.ibb.co/0pk8m09J/Screenshot-2026-11-16-193202.png',
  'https://codepen.io/editor/Muhammad-Omer-Tech-Wala/pen/01a1e4b4-f955-7df5-af43-c45e3ae66a43?fbclid=IwZXh0bgNhZW0CMTAAcGRvZgVicmlkETFOTFkyMERNM3lha0NYU1dGc3J0YwZhcHBfaWQQMjIyMDM5MTc4ODIwMDg5MgABH2aPtOQfGspayCE0OiZhPAl-3Lml-A-ffbUxsX8kJBRWudKfQqMRreDgcC5__aem_mHNnxEHC_JzcVhvjXm5aCA',
  '',
  false,
  'draft',
  13,
  13,
  82,
  'Demo URL uses CodePen /editor/ path and contains fbclid tracking parameter; verify before publishing.',
  '2026-11-17 10:02:33+00',
  '2026-11-17 10:02:33+00'
),
(
  'project',
  'Prime Number Checker',
  'An interactive web application designed to make exploring prime numbers simple and interesting. Users can test numbers, find primes within a range, explore factors, and view an interactive prime spiral.',
  'Tools',
  'https://i.ibb.co/xKPrvqCn/image.png',
  'https://codepen.io/editor/Muhammad-Omer-Tech-Wala/pen/01a20498-0a06-7e41-bb97-63d0a1ccee25',
  '',
  false,
  'draft',
  14,
  14,
  180,
  'Demo URL uses CodePen /editor/ path; test and replace with public view URL if needed.',
  '2026-11-22 19:01:07+00',
  '2026-11-22 19:01:07+00'
)
on conflict (legacy_backup_id) do nothing;

-- 9. CORRECT LEGACY COPY WITHOUT REMOVING ANY WORK ITEMS
update public.work_items
set description = case legacy_backup_id
  when 1 then 'A timed tech quiz with Easy, Medium, and Hard levels. It collects student details and shows a score, percentage, and grade.'
  when 3 then 'Manage multiple alarms with repeat days, sound options, snooze, and 12- or 24-hour time.'
  when 5 then 'A calculator for addition, subtraction, multiplication, and division. Building it helped me practise handling button input and displaying results.'
  when 6 then 'A two-player Tic-Tac-Toe game on a 3-by-3 grid. I practised tracking turns and checking the board for a winning line.'
  when 7 then 'A task list for adding tasks and marking them complete. Building it helped me practise responding to user input and updating the page.'
  when 8 then 'A number-guessing game where players try to find the hidden number.'
  when 9 then 'Play Rock, Paper, Scissors against the computer in different modes and challenges.'
  when 10 then 'A graphical calculator interface for carrying out calculations.'
  when 11 then 'Store, find, and manage contact details in one place.'
  when 14 then 'Check primes, explore factors and number ranges, or view the interactive prime spiral.'
  else description
end,
updated_at = now()
where legacy_backup_id in (1, 3, 5, 6, 7, 8, 9, 10, 11, 14);

update public.work_items
set description = 'Scan a website for SSL, uptime, broken links, speed, and DNS, then review its score and plain-English results.',
    updated_at = now()
where title = 'SitePulse';

-- Update only the previous defaults; preserve any copy customized in Admin.
update public.site_settings
set hero_heading = 'Exploring AI. Building Ideas. Creating With Technology.',
    updated_at = now()
where id = 1
  and hero_heading = 'Exploring AI. Building digital projects. Sharing ideas.';

update public.site_settings
set hero_subtitle = 'I''m a student passionate about Artificial Intelligence, technology and digital innovation. I enjoy exploring new tools, experimenting with ideas and building useful digital projects.',
    updated_at = now()
where id = 1
  and hero_subtitle = 'Welcome to my online space — explore the projects and ideas I have brought to life.';
