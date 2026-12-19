# Muhammad Omer Tech Wala — Personal Portfolio

A modern, responsive, English-only personal portfolio for
Muhammad Omer Tech Wala, a student exploring artificial
intelligence, modern technology, and digital project development.

The portfolio features a public website and a private,
Supabase-backed Admin Dashboard for managing content without
editing the website's HTML files.

Built with HTML, CSS, JavaScript, Supabase, GitHub, and Render.

## Live Website

- [Visit Portfolio](https://muhammad-omer-portfolio.onrender.com/index.html)
- [Admin Dashboard](https://muhammad-omer-portfolio.onrender.com/admin.html)

## Website Sections

### Home
- Personal branding and introduction
- Customizable hero heading and subtitle
- View My Work button
- Follow My Socials button

### About
- Personal introduction
- Interests in AI and technology
- Digital project development
- Customizable biography

### My Work
- Digital projects and products
- Project descriptions and images
- Project and useful links
- Admin-controlled publishing
- Draft and published content

### Education
- Educational background
- School and learning information

### Certificates & Achievements
- Certificates and credentials
- Achievements and milestones
- Admin-managed content

### Socials
- Social media profiles
- External profile links
- Admin-managed social links

## Project Structure

| File | Purpose |
|------|---------|
| `index.html` | Public portfolio website |
| `admin.html` | Private Admin Dashboard |
| `config.js` | Shared Supabase configuration |
| `supabase-setup.sql` | Database setup, policies, storage, and initial content |
| `README.md` | Project documentation and deployment guide |

## Admin Dashboard

The Admin Dashboard allows the owner to manage portfolio
content from a browser.

### Dashboard Features

- Admin login
- Dashboard statistics
- Work item management
- Project live preview
- Draft and published projects
- JSON backup import
- Social profile management
- Site settings
- Linktree contact URL

### Site Settings

| Setting | Purpose |
|---------|---------|
| Brand Name | Public portfolio brand |
| Hero Heading | Main homepage heading |
| Hero Subtitle | Supporting introduction |
| About Text | Personal biography |
| Linktree URL | Destination for public Contact buttons |
| SEO Title | Search engine page title |
| SEO Description | Search engine page description |

## Technology Stack

- **Frontend:** HTML, CSS, JavaScript
- **Database:** Supabase
- **Authentication:** Supabase Auth
- **Image Storage:** Supabase Storage
- **Hosting:** Render
- **Version Control:** GitHub

## Step 1: Set Up Supabase

1. Create a project at [Supabase](https://supabase.com).
2. Open the SQL Editor.
3. Paste the contents of `supabase-setup.sql`.
4. Click Run.

The setup script creates:

- `site_settings`
- `social_profiles`
- `work_items`
- Row-Level Security (RLS) policies
- `portfolio-images` storage bucket
- Four initial social profiles
- Fourteen initial backup projects as drafts

5. Open Authentication settings and disable public user
   signups.
6. Create an admin user with your email and password.
7. Find your Project URL and public anon key in the
   Supabase project settings.

Never expose the `service_role` key in frontend files.

## Step 2: Configure Supabase

Open `config.js` and replace the placeholders:

​```js
window.PORTFOLIO_CONFIG = {
  SUPABASE_URL: 'https://your-project-id.supabase.co',
  SUPABASE_ANON_KEY: 'your-anon-public-key'
};
​```

Use only the public anon key in this file.

## Step 3: Deploy on Render

1. Push the project files to your GitHub repository.
2. Open [Render](https://render.com).
3. Create a new Static Site.
4. Connect your GitHub repository.
5. Configure the deployment:

   - **Build Command:** Leave empty
   - **Publish Directory:** `.`

6. Create the Static Site.

### Optional Admin URL Rewrite

To access the dashboard through `/admin`, add a rewrite
rule in Render:

- **Source:** `/admin`
- **Destination:** `/admin.html`
- **Action:** Rewrite

## Step 4: Configure Portfolio Content

1. Open `/admin.html` on your deployed website.
2. Sign in with your Supabase admin account.
3. Open Site Settings.
4. Update your brand name, hero heading, subtitle,
   biography, Linktree URL, and SEO settings.
5. Save your settings.

## Step 5: Manage Projects

1. Open Work Items in the Admin Dashboard.
2. Add a new project or edit an existing draft.
3. Enter the project title, description, image,
   and relevant links.
4. Review the project using Live Preview.
5. Click Publish Now when the project is ready.

Only publish projects that you want visitors to see.

### Initial Draft Review

Before publishing imported projects:

- Review the Number Guessing Game description.
- Complete the Calculator with GUI description.
- Check that all project links work.
- Replace CodePen editor links with suitable public
  project links where possible.
- Remove unnecessary tracking parameters from URLs.

## Step 6: Manage Social Profiles

1. Open Socials in the Admin Dashboard.
2. Add or edit your social media profiles.
3. Save the changes.
4. Check the public Socials section.

## Security

- Disable public account registration.
- Use a strong admin password.
- Keep Row-Level Security enabled.
- Never put the Supabase service role key in frontend code.
- Do not commit private passwords or secret keys to GitHub.
- Verify database policies before publishing content.

## Maintenance

- Update portfolio content through the Admin Dashboard.
- Keep project descriptions accurate and up to date.
- Publish only completed and reviewed projects.
- Check external links regularly.
- Keep a backup of your project data.
- Push code changes to GitHub for Render deployment.

## Owner

**Muhammad Omer Tech Wala**

Exploring AI. Building digital projects. Sharing ideas.

## Copyright

© Muhammad Omer Tech Wala. All rights reserved.
