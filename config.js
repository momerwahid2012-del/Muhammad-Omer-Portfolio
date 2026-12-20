// Shared configuration for Public Portfolio (index.html) and Admin Dashboard (admin.html).
// Set your Supabase URL, Anon (public) Key, and public Cloudflare Turnstile site key.
// Never put your Supabase service_role key here.

window.PORTFOLIO_CONFIG = {
  SUPABASE_URL: 'YOUR_SUPABASE_URL',
  SUPABASE_ANON_KEY: 'YOUR_SUPABASE_ANON_KEY',
  TURNSTILE_SITE_KEY: 'YOUR_CLOUDFLARE_TURNSTILE_SITE_KEY'
};
