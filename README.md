# Muhammad Omer Portfolio — Personal Portfolio

A modern, responsive personal portfolio with a Supabase-backed Admin Dashboard and a Supabase Edge Function for contact delivery.

## Files in This Project
The project also includes a custom `404.html` page and optimized `assets/` for the portrait, favicon, and social-sharing preview.
1. `index.html` — Public portfolio (`Home`, `About`, `Skills & Tools`, `Projects: Featured Work + More Experiments`, `Education`, `Certificates`, `Social Profiles`, and `Contact`).
2. `admin.html` — Admin dashboard (login, overview, Projects/Skills/Education/Certificates/Social/Site Settings managers, password recovery, TOTP MFA, and session controls).
3. `config.js` — Public Supabase URL, Anon Key, and Cloudflare Turnstile site key configuration.
4. `supabase-setup.sql` — Database tables, Row-Level Security (RLS) policies, contact rate limits, Storage bucket, evidenced starter skills, initial social profiles, and backup projects imported as `draft`.
5. `supabase/functions/contact-form/index.ts` — Contact form Edge Function with validation, Turnstile verification, rate limiting, and Resend delivery.
6. `README.md` — Setup & deployment guide.

---

## Step 1: Set Up Supabase (Database + Auth)
1. Create a project at [supabase.com](https://supabase.com).
2. Review `supabase-setup.sql` before applying it. The updated script replaces its known broad authenticated-write policies with administrator-claim and MFA checks, but **do not apply it to production until the claim is provisioned, staging checks pass, and you approve the production change**; see [Admin Authentication & Security](#admin-authentication--security).
   - This creates `site_settings`, `social_profiles`, `work_items`, `education_items`, `certificates`, `skills`, the private contact rate-limit table/function, RLS policies, the `portfolio-images` storage bucket, initial skills/socials, and all 14 backup projects as **Drafts**.
   - For an existing portfolio, rerun the updated SQL to add the contact rate limiter. The statements are idempotent and do not delete portfolio records.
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
  SUPABASE_ANON_KEY: 'your-anon-public-key',
  TURNSTILE_SITE_KEY: 'your-cloudflare-turnstile-site-key'
};
```
The Turnstile site key is public. Do not put email addresses, provider API keys, Turnstile secret keys, or the Supabase `service_role` key in this file.

## Admin Authentication & Security

The dashboard refuses to initialize Auth until `SUPABASE_URL`, `SUPABASE_ANON_KEY`, and `TURNSTILE_SITE_KEY` are configured. It sends Turnstile tokens with sign-in and password-recovery requests, supports TOTP authenticator enrollment/challenges, and offers global sign-out. In Supabase, enable CAPTCHA for Auth and configure the matching Turnstile secret there; configuring only the browser site key does not enable server-side CAPTCHA checks. Add the deployed admin URL to Supabase Auth's allowed redirect URLs for password recovery. Set suitable Auth rate limits in the Supabase dashboard and verify those settings for the deployed project.

**Existing deployed databases may still have the former broad policies.** The updated SQL removes the known `Admin full access ...` policies and grants table and storage operations only when the JWT has `app_metadata.portfolio_admin = true` and `aal = aal2`. The dashboard also hides itself for accounts without that claim, but this client-side check is only a usability gate; RLS is the actual authorization boundary. Disabling public sign-ups alone is not an administrator authorization check, and browser MFA alone does not enforce database access.

Before applying the updated policies, set `portfolio_admin: true` in the designated administrator's **app_metadata** through a trusted Supabase admin-side process, enroll and verify that account's TOTP factor, then sign out and back in to refresh the JWT. Never place a service-role key in browser code. Use a staging project to test that anonymous public reads still work, an ordinary authenticated account cannot read/write private records or mutate content, an admin without AAL2 is denied, and the claimed admin at AAL2 can manage records and images. Check the live `pg_policies` inventory for additional permissive policies: PostgreSQL combines permissive policies, so an unreviewed broad policy could bypass these predicates. Applying the updated SQL before provisioning the claim/MFA can lock out dashboard CRUD; obtain approval before applying it to production. This workspace change does not apply or alter live Supabase policies.

For a Render Static Site, add response headers to the existing service configuration (or set them in the Render dashboard) rather than creating a second service. Render Blueprint static-site `headers` supports entries such as:

```yaml
headers:
  - path: /*
    name: X-Frame-Options
    value: DENY
  - path: /*
    name: X-Content-Type-Options
    value: nosniff
  - path: /*
    name: Referrer-Policy
    value: strict-origin-when-cross-origin
  - path: /*
    name: Permissions-Policy
    value: camera=(), microphone=(), geolocation=()
  - path: /*
    name: Strict-Transport-Security
    value: max-age=31536000
```

Apply HSTS only when the site is served exclusively over HTTPS. A Content-Security-Policy is not included here: this static page currently uses inline scripts/styles and third-party CDNs, so a guessed restrictive policy could break the site; first migrate to nonce/hash-based or external assets and test a report-only policy. Verify headers from the deployed site before claiming they are active. This repository does not contain production Render or Supabase credentials, and no live security settings have been changed or tested.

---

## Step 3: Deploy via GitHub + Render
1. Push this folder to a GitHub repository.
2. In [Render](https://render.com), click **New + -> Static Site** and connect your GitHub repo.
3. Settings:
   - **Build Command:** *(leave empty)*
   - **Publish Directory:** `.`
   - Keep `404.html` and the `assets/` directory in the publish directory. Render Static Sites use `404.html` for unknown paths.
4. *(Optional)* Under **Redirects/Rewrites**, add a Rewrite rule:
   - Source: `/admin` -> Destination: `/admin.html` -> Action: `Rewrite`
5. Click **Create Static Site**.

---

## Step 4: Review & Publish Your Content
1. Open `https://your-site.onrender.com/admin.html` (or `/admin`) and sign in with your Supabase admin email & password.
2. Go to **Site Settings** and add your **Linktree URL** to show the optional Linktree links in the Contact section and footer.
3. Go to **Work Items** and review the 14 imported `Draft` projects:
   - Test/clean any CodePen `/editor/` or `fbclid=` links.
   - Preview each item and click **Publish Now** only for entries you want visible publicly.
   - To apply the updated hero copy and descriptions to an existing database, run the final correction statements from `supabase-setup.sql` in the Supabase SQL Editor. The hero migration only replaces the previous defaults; custom Admin settings and work items are preserved.
4. To add the Skills & Tools section to an existing deployment, run the updated `supabase-setup.sql` in Supabase SQL Editor before publishing the site files. The skills table and starter rows are created idempotently; existing skills are preserved. Manage skills, categories, display status, and order from the new **Skills** tab in Admin.

---

## Step 5: Enable Secure Contact Delivery

The public form sends messages through a Supabase Edge Function and [Resend](https://resend.com). The recipient address and delivery credentials stay on the server; form messages are not saved to the portfolio database. Until these steps are complete, the form clearly reports that it is unavailable and directs visitors to the public profiles.

1. Create a Cloudflare Turnstile widget for the portfolio domain. Put its **site key** in `config.js` as `TURNSTILE_SITE_KEY`.
2. Verify a sender domain with Resend and choose a sender address on that domain for `CONTACT_FROM_EMAIL`.
3. In **Supabase Dashboard → Edge Functions → Secrets**, add:
   - `RESEND_API_KEY` — Resend API key.
   - `CONTACT_TO_EMAIL` — private recipient address for messages.
   - `CONTACT_FROM_EMAIL` — sender identity on the verified Resend domain.
   - `TURNSTILE_SECRET_KEY` — Turnstile secret key.
   - `CONTACT_RATE_LIMIT_SECRET` — random secret of at least 32 characters used to HMAC client IPs before rate-limit hashes are stored.
   - `CONTACT_ALLOWED_ORIGINS` — comma-separated exact origins, for example `https://muhammad-omer-portfolio.onrender.com`.
   - Supabase provides `SUPABASE_URL` and `SUPABASE_SERVICE_ROLE_KEY` to Edge Functions. Never copy the service-role key into `config.js`.
4. Link the Supabase CLI to the project and deploy the public function:
   ```sh
   supabase link --project-ref YOUR_PROJECT_REF
   supabase functions deploy contact-form --no-verify-jwt
   ```
   The function is intentionally callable without a user login; it enforces the allowed origin, server-verified Turnstile challenge, strict field validation, and a five-message-per-hour limit per HMAC-protected client IP.
5. Publish the updated static site and `config.js`. Keep provider secrets only in Supabase Edge Function secrets, never in the browser or repository.

---

## Step 6: SEO and Google Search Console

- The homepage and each featured project page have distinct titles, descriptions, canonical URLs, and crawlable HTML. The homepage contains `WebSite` and `Person` structured data.
- The homepage and featured project pages include Open Graph and Twitter/X card tags in their initial HTML. They use the public image `https://muhammad-omer-portfolio.onrender.com/assets/social-preview.png` (1200 × 627 PNG); keep the `assets` folder in Render's published directory so social crawlers can fetch it without authentication.
- `robots.txt` advertises `sitemap.xml`. The sitemap lists the canonical homepage and the SitePulse, Quiz Challenge, and Prime Number Checker detail pages. Admin remains protected by its existing authentication; `admin.html` is marked `noindex, nofollow` and is intentionally not disallowed in `robots.txt`, so search crawlers can read that directive.
- The public portfolio records still load from Supabase in the browser. Google can render JavaScript, but that rendering happens after crawling and can be delayed; the three featured projects also have static detail pages so their main descriptions and internal links are in the initial HTML. Keep the Supabase public-read RLS policies and public browser configuration working for the remaining dynamic sections.
- `/` and `/index.html` serve the same static homepage. Both responses contain a canonical link to `/`, and only `/` is listed in the sitemap. Render serves an existing static `index.html` directly, so a Render static redirect rule cannot reliably issue a 301 for that file. A strict redirect would need a redirect-capable proxy/CDN in front of the site; the canonical link is the current duplicate-URL signal.

To prepare Google Search Console:

1. Add a URL-prefix property for `https://muhammad-omer-portfolio.onrender.com/`.
2. Choose the HTML-tag verification option and add the exact `google-site-verification` meta tag supplied by Google to the homepage `<head>`. No verification token is included in this project; do not substitute a guessed value.
3. After the site is deployed, submit `https://muhammad-omer-portfolio.onrender.com/sitemap.xml`.
4. Use URL Inspection to test the homepage and the three project pages, and confirm the canonical URL Google selected. Search Console can report crawling/indexing status but does not guarantee rankings.

To check share previews after deployment:

1. Open `https://www.linkedin.com/post-inspector/`, enter the homepage or a project-page URL, and inspect it. Use **Scrape Again** after updating the page if LinkedIn shows cached metadata.
2. Confirm `https://muhammad-omer-portfolio.onrender.com/assets/social-preview.png` opens directly and returns a PNG image. The page source should contain the Open Graph and Twitter image tags without running JavaScript.
3. Paste the homepage or a project-page URL into a WhatsApp chat and wait for its link preview before sending. Test on a chat where link previews are enabled; WhatsApp may cache previews, so a newly deployed image may not appear immediately.

After updating an existing Supabase database, rerun the updated `supabase-setup.sql` to apply the SEO title/description defaults. The migration only changes the old default values; custom SEO settings are preserved.
