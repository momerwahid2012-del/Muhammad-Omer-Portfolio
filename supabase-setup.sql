-- ============================================================================
-- Muhammad Omer Tech Wala — Portfolio Database, Security (RLS) & Backup Seed
-- Run this once in your Supabase Project -> SQL Editor.
-- ============================================================================

-- 1. SITE SETTINGS
create table if not exists public.site_settings (
  id integer primary key default 1 check (id = 1),
  brand_name text not null default 'Muhammad Omer Tech Wala',
  hero_heading text not null default 'Exploring AI. Building digital projects. Sharing ideas.',
  hero_subtitle text not null default 'Welcome to my online space — explore the projects and ideas I have brought to life.',
  about_text text not null default 'I am Muhammad Omer Tech Wala. I enjoy exploring artificial intelligence, learning modern technology, and turning practical ideas into working digital projects.',
  linktree_url text not null default '',
  seo_title text not null default 'Muhammad Omer Tech Wala — Portfolio',
  seo_description text not null default 'Personal portfolio of Muhammad Omer Tech Wala. Explore genuine projects, tools, and social profiles.',
  updated_at timestamptz not null default now()
);

ALTER TABLE public.site_settings
  ADD COLUMN IF NOT EXISTS brand_name text NOT NULL DEFAULT 'Muhammad Omer Tech Wala',
  ADD COLUMN IF NOT EXISTS hero_heading text NOT NULL DEFAULT 'Exploring AI. Building digital projects. Sharing ideas.',
  ADD COLUMN IF NOT EXISTS hero_subtitle text NOT NULL DEFAULT 'Welcome to my online space — explore the projects and ideas I have brought to life.',
  ADD COLUMN IF NOT EXISTS about_text text NOT NULL DEFAULT 'I am Muhammad Omer Tech Wala. I enjoy exploring artificial intelligence, learning modern technology, and turning practical ideas into working digital projects.',
  ADD COLUMN IF NOT EXISTS linktree_url text NOT NULL DEFAULT '',
  ADD COLUMN IF NOT EXISTS seo_title text NOT NULL DEFAULT 'Muhammad Omer Tech Wala — Portfolio',
  ADD COLUMN IF NOT EXISTS seo_description text NOT NULL DEFAULT 'Personal portfolio of Muhammad Omer Tech Wala. Explore genuine projects, tools, and social profiles.',
  ADD COLUMN IF NOT EXISTS updated_at timestamptz NOT NULL DEFAULT now();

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

-- Authenticated admin full-access policies
drop policy if exists "Admin full access site_settings" on public.site_settings;
create policy "Admin full access site_settings"
  on public.site_settings for all
  to authenticated
  using (true)
  with check (true);

drop policy if exists "Admin full access social_profiles" on public.social_profiles;
create policy "Admin full access social_profiles"
  on public.social_profiles for all
  to authenticated
  using (true)
  with check (true);

drop policy if exists "Admin full access work_items" on public.work_items;
create policy "Admin full access work_items"
  on public.work_items for all
  to authenticated
  using (true)
  with check (true);

drop policy if exists "Admin full access education_items" on public.education_items;
create policy "Admin full access education_items"
  on public.education_items for all
  to authenticated
  using (true)
  with check (true);

drop policy if exists "Admin full access certificates" on public.certificates;
create policy "Admin full access certificates"
  on public.certificates for all
  to authenticated
  using (true)
  with check (true);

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
  with check (bucket_id = 'portfolio-images');

drop policy if exists "Admin delete portfolio images" on storage.objects;
create policy "Admin delete portfolio images"
  on storage.objects for delete
  to authenticated
  using (bucket_id = 'portfolio-images');

-- 6. SEED INITIAL SITE SETTINGS
insert into public.site_settings (id, brand_name)
values (1, 'Muhammad Omer Tech Wala')
on conflict (id) do nothing;

-- 6b. SEED INITIAL EDUCATION (Rehan School)
insert into public.education_items (institution, program, start_date, end_date, is_current, description, enabled, sort_order)
select 'Rehan School', '', '', '', false, '', true, 1
where not exists (select 1 from public.education_items);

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
  'Muhammad Omer Tech Wala Quiz Challenge',
  'Test your technical expertise and benchmark your skills with the Muhammad Omer Tech Wala Quiz Challenge! Designed for tech enthusiasts of all backgrounds, this interactive quiz platform allows you to evaluate your knowledge across Easy, Medium, and Hard difficulty tiers with instant performance feedback and personalized Certificate of Achievement generation.',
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
  'A Simple Alarm Clock with multiple alarms, repeat days, custom labels, sound selection with volume control, snooze and stop options, alarm enable/disable toggles, 12-hour and 24-hour formats, and a countdown showing the next upcoming alarm. Alarms are saved automatically.',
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
  'A simple and interactive calculator app created using Claude.ai that performs addition, subtraction, multiplication, and division through an easy-to-use interface.',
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
  'A classic two-player Tic-Tac-Toe game created using Claude.ai where players take turns placing X and O marks on a 3x3 grid to get three in a row.',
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
  'A simple and interactive To-Do List app created using AI to help users add new tasks, view their task list, mark tasks as completed, and stay organized.',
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
  'A simple and interactive To-Do List app created using AI to help users organize their daily tasks and manage their activities. Users can add new tasks, view their task list, mark tasks as completed, and keep track of the work they need to do.',
  'Tools',
  'https://i.ibb.co/cXSHfkx2/image.png',
  'https://codepen.io/editor/Muhammad-Omer-Tech-Wala/pen/01a13567-e96e-74ad-affd-7c67b0cbe2b9',
  '',
  false,
  'draft',
  8,
  8,
  54,
  'CRITICAL: Backup description describes a To-Do List app instead of Number Guessing Game. Fix description and verify CodePen /editor/ URL before publishing.',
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
  'A user-friendly calculator with a graphical interface designed to make mathematical calculations simple and convenient. It supports both basic arithmetic and advanced mathematical operations. Ad',
  'Tools',
  'https://i.ibb.co/5Ds2PHG/Screenshot-2026-11-17-132955.png',
  'https://codepen.io/editor/Muhammad-Omer-Tech-Wala/pen/01a1e4b5-1d79-74fb-ae18-c098349d6556',
  '',
  false,
  'draft',
  10,
  10,
  110,
  'CRITICAL: Description ends with incomplete fragment "Ad". Fix description and verify CodePen /editor/ URL before publishing.',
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
