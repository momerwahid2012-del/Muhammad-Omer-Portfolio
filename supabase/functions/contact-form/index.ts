type ContactPayload = {
  name?: unknown;
  email?: unknown;
  message?: unknown;
  website?: unknown;
  turnstileToken?: unknown;
};

const encoder = new TextEncoder();
const maxBodyBytes = 12_000;

function jsonResponse(
  body: Record<string, unknown>,
  status: number,
  origin: string,
  allowedOrigins: Set<string>,
): Response {
  const headers = new Headers({
    'Content-Type': 'application/json; charset=utf-8',
    'Cache-Control': 'no-store',
    Vary: 'Origin',
  });

  if (allowedOrigins.has(origin)) {
    headers.set('Access-Control-Allow-Origin', origin);
    headers.set('Access-Control-Allow-Methods', 'POST, OPTIONS');
    headers.set('Access-Control-Allow-Headers', 'authorization, apikey, content-type');
    headers.set('Access-Control-Max-Age', '86400');
  }

  return new Response(JSON.stringify(body), { status, headers });
}

function getClientIp(request: Request): string {
  const forwarded = request.headers.get('x-forwarded-for')?.split(',').pop()?.trim();
  return (
    request.headers.get('cf-connecting-ip')?.trim() ||
    request.headers.get('x-real-ip')?.trim() ||
    forwarded ||
    ''
  );
}

async function readLimitedBody(request: Request, limit: number): Promise<string | null> {
  const reader = request.body?.getReader();
  if (!reader) return '';

  const chunks: Uint8Array[] = [];
  let totalBytes = 0;
  try {
    while (true) {
      const { done, value } = await reader.read();
      if (done) break;
      totalBytes += value.byteLength;
      if (totalBytes > limit) {
        await reader.cancel();
        return null;
      }
      chunks.push(value);
    }
  } finally {
    reader.releaseLock();
  }

  const bodyBytes = new Uint8Array(totalBytes);
  let offset = 0;
  for (const chunk of chunks) {
    bodyBytes.set(chunk, offset);
    offset += chunk.byteLength;
  }
  return new TextDecoder().decode(bodyBytes);
}

async function digestClientIp(ip: string, secret: string): Promise<string> {
  const key = await crypto.subtle.importKey(
    'raw',
    encoder.encode(secret),
    { name: 'HMAC', hash: 'SHA-256' },
    false,
    ['sign'],
  );
  const signature = await crypto.subtle.sign('HMAC', key, encoder.encode(ip));
  return Array.from(new Uint8Array(signature), (byte) => byte.toString(16).padStart(2, '0')).join('');
}

Deno.serve(async (request: Request): Promise<Response> => {
  const allowedOrigins = new Set(
    (Deno.env.get('CONTACT_ALLOWED_ORIGINS') || '')
      .split(',')
      .map((origin) => origin.trim())
      .filter(Boolean),
  );
  const origin = request.headers.get('origin') || '';

  if (request.method === 'OPTIONS') {
    if (!allowedOrigins.has(origin)) return new Response(null, { status: 403 });
    return new Response(null, {
      status: 204,
      headers: {
        'Access-Control-Allow-Origin': origin,
        'Access-Control-Allow-Methods': 'POST, OPTIONS',
        'Access-Control-Allow-Headers': 'authorization, apikey, content-type',
        'Access-Control-Max-Age': '86400',
        Vary: 'Origin',
      },
    });
  }

  if (request.method !== 'POST') {
    return jsonResponse({ ok: false, message: 'Method not allowed.' }, 405, origin, allowedOrigins);
  }
  if (!origin || !allowedOrigins.has(origin)) {
    return jsonResponse({ ok: false, message: 'This request is not allowed.' }, 403, origin, allowedOrigins);
  }

  const supabaseUrl = Deno.env.get('SUPABASE_URL') || '';
  const serviceRoleKey = Deno.env.get('SUPABASE_SERVICE_ROLE_KEY') || '';
  const resendApiKey = Deno.env.get('RESEND_API_KEY') || '';
  const contactToEmail = Deno.env.get('CONTACT_TO_EMAIL') || '';
  const contactFromEmail = Deno.env.get('CONTACT_FROM_EMAIL') || '';
  const turnstileSecret = Deno.env.get('TURNSTILE_SECRET_KEY') || '';
  const rateLimitSecret = Deno.env.get('CONTACT_RATE_LIMIT_SECRET') || '';

  if (
    !supabaseUrl ||
    !serviceRoleKey ||
    !resendApiKey ||
    !contactToEmail ||
    !contactFromEmail ||
    !turnstileSecret ||
    rateLimitSecret.length < 32
  ) {
    return jsonResponse(
      { ok: false, message: 'The contact form is temporarily unavailable.' },
      503,
      origin,
      allowedOrigins,
    );
  }

  let supabaseBaseUrl: string;
  try {
    const parsedUrl = new URL(supabaseUrl);
    if (parsedUrl.protocol !== 'https:') throw new Error('Supabase URL must use HTTPS.');
    supabaseBaseUrl = parsedUrl.origin;
  } catch {
    return jsonResponse(
      { ok: false, message: 'The contact form is temporarily unavailable.' },
      503,
      origin,
      allowedOrigins,
    );
  }

  if (!request.headers.get('content-type')?.toLowerCase().includes('application/json')) {
    return jsonResponse({ ok: false, message: 'Send the form as JSON.' }, 415, origin, allowedOrigins);
  }

  const contentLength = Number(request.headers.get('content-length') || 0);
  if (Number.isFinite(contentLength) && contentLength > maxBodyBytes) {
    return jsonResponse({ ok: false, message: 'The message is too large.' }, 413, origin, allowedOrigins);
  }

  const rawBody = await readLimitedBody(request, maxBodyBytes);
  if (rawBody === null) {
    return jsonResponse({ ok: false, message: 'The message is too large.' }, 413, origin, allowedOrigins);
  }

  let payload: ContactPayload;
  try {
    const parsedBody: unknown = JSON.parse(rawBody);
    if (!parsedBody || typeof parsedBody !== 'object' || Array.isArray(parsedBody)) {
      return jsonResponse({ ok: false, message: 'The form data is invalid.' }, 400, origin, allowedOrigins);
    }
    payload = parsedBody as ContactPayload;
  } catch {
    return jsonResponse({ ok: false, message: 'The form data is invalid.' }, 400, origin, allowedOrigins);
  }

  const name = typeof payload.name === 'string' ? payload.name.trim() : '';
  const email = typeof payload.email === 'string' ? payload.email.trim() : '';
  const message = typeof payload.message === 'string' ? payload.message.trim() : '';
  const website = typeof payload.website === 'string' ? payload.website.trim() : '';
  const turnstileToken = typeof payload.turnstileToken === 'string' ? payload.turnstileToken.trim() : '';
  const invalidHeaderControls = /[\u0000-\u001F\u007F]/;
  const invalidMessageControls = /[\u0000-\u0008\u000B\u000C\u000E-\u001F\u007F]/;

  if (website) {
    return jsonResponse({ ok: false, message: 'The form submission is invalid.' }, 400, origin, allowedOrigins);
  }
  if (
    name.length < 2 ||
    name.length > 100 ||
    invalidHeaderControls.test(name) ||
    email.length > 254 ||
    invalidHeaderControls.test(email) ||
    !/^[^\s@]+@[^\s@]+\.[^\s@]{2,}$/.test(email) ||
    message.length < 10 ||
    message.length > 3000 ||
    invalidMessageControls.test(message) ||
    !turnstileToken ||
    turnstileToken.length > 4096
  ) {
    return jsonResponse({ ok: false, message: 'Check the form fields and try again.' }, 400, origin, allowedOrigins);
  }

  const clientIp = getClientIp(request);
  if (!clientIp || clientIp.length > 64) {
    return jsonResponse(
      { ok: false, message: 'The request could not be verified. Please try again.' },
      400,
      origin,
      allowedOrigins,
    );
  }

  let originHost: string;
  try {
    originHost = new URL(origin).hostname;
  } catch {
    return jsonResponse({ ok: false, message: 'This request is not allowed.' }, 403, origin, allowedOrigins);
  }

  let turnstileResponse: Response;
  try {
    turnstileResponse = await fetch('https://challenges.cloudflare.com/turnstile/v0/siteverify', {
      method: 'POST',
      headers: { 'Content-Type': 'application/x-www-form-urlencoded' },
      body: new URLSearchParams({
        secret: turnstileSecret,
        response: turnstileToken,
        remoteip: clientIp,
      }),
    });
  } catch {
    return jsonResponse(
      { ok: false, message: 'Spam protection is temporarily unavailable. Please try again.' },
      503,
      origin,
      allowedOrigins,
    );
  }

  if (!turnstileResponse.ok) {
    return jsonResponse(
      { ok: false, message: 'Spam protection is temporarily unavailable. Please try again.' },
      503,
      origin,
      allowedOrigins,
    );
  }

  let verification: { success?: boolean; hostname?: string; action?: string };
  try {
    verification = await turnstileResponse.json();
  } catch {
    return jsonResponse(
      { ok: false, message: 'Spam protection is temporarily unavailable. Please try again.' },
      503,
      origin,
      allowedOrigins,
    );
  }

  if (
    verification.success !== true ||
    verification.hostname !== originHost ||
    verification.action !== 'contact'
  ) {
    return jsonResponse(
      { ok: false, message: 'The security check did not pass. Please try again.' },
      400,
      origin,
      allowedOrigins,
    );
  }

  let requesterHash: string;
  try {
    requesterHash = await digestClientIp(clientIp, rateLimitSecret);
  } catch {
    return jsonResponse(
      { ok: false, message: 'The contact form is temporarily unavailable.' },
      503,
      origin,
      allowedOrigins,
    );
  }

  let rateLimitResponse: Response;
  try {
    rateLimitResponse = await fetch(`${supabaseBaseUrl}/rest/v1/rpc/consume_contact_rate_limit`, {
      method: 'POST',
      headers: {
        apikey: serviceRoleKey,
        Authorization: `Bearer ${serviceRoleKey}`,
        'Content-Type': 'application/json',
      },
      body: JSON.stringify({ p_requester_hash: requesterHash }),
    });
  } catch {
    return jsonResponse(
      { ok: false, message: 'The contact form is temporarily unavailable.' },
      503,
      origin,
      allowedOrigins,
    );
  }

  if (!rateLimitResponse.ok) {
    console.error('Contact form rate-limit check failed with status:', rateLimitResponse.status);
    return jsonResponse(
      { ok: false, message: 'The contact form is temporarily unavailable.' },
      503,
      origin,
      allowedOrigins,
    );
  }

  let rateLimitAllowed = false;
  try {
    rateLimitAllowed = await rateLimitResponse.json() === true;
  } catch {
    return jsonResponse(
      { ok: false, message: 'The contact form is temporarily unavailable.' },
      503,
      origin,
      allowedOrigins,
    );
  }

  if (!rateLimitAllowed) {
    return jsonResponse(
      { ok: false, message: 'You have reached the message limit. Please try again later.' },
      429,
      origin,
      allowedOrigins,
    );
  }

  const controller = new AbortController();
  const timeout = setTimeout(() => controller.abort(), 10_000);
  let deliveryResponse: Response;
  try {
    deliveryResponse = await fetch('https://api.resend.com/emails', {
      method: 'POST',
      signal: controller.signal,
      headers: {
        Authorization: `Bearer ${resendApiKey}`,
        'Content-Type': 'application/json',
      },
      body: JSON.stringify({
        from: contactFromEmail,
        to: [contactToEmail],
        reply_to: email,
        subject: 'New portfolio contact message',
        text: `Name: ${name}\nEmail: ${email}\n\nMessage:\n${message}`,
      }),
    });
  } catch {
    return jsonResponse(
      { ok: false, message: 'Your message could not be delivered right now. Please try again later.' },
      502,
      origin,
      allowedOrigins,
    );
  } finally {
    clearTimeout(timeout);
  }

  if (!deliveryResponse.ok) {
    console.error('Contact form email delivery failed with status:', deliveryResponse.status);
    return jsonResponse(
      { ok: false, message: 'Your message could not be delivered right now. Please try again later.' },
      502,
      origin,
      allowedOrigins,
    );
  }

  return jsonResponse({ ok: true }, 200, origin, allowedOrigins);
});
