const origins = new Set([
  'https://sinav-defterim-2027.netlify.app',
  'https://fanciful-jelly-336f18.netlify.app',
  'capacitor://localhost',
]);
const url = Deno.env.get('SUPABASE_URL');
const adminKey = Deno.env.get('SUPABASE_SERVICE_ROLE_KEY')!;
const anonKey = Deno.env.get('SUPABASE_ANON_KEY')!;
const baseHeaders = {
  'Content-Type': 'application/json',
  'Cache-Control': 'no-store',
  'Vary': 'Origin',
  'Access-Control-Allow-Methods': 'POST, OPTIONS',
  'Access-Control-Allow-Headers': 'authorization, apikey, content-type, x-client-info',
};
const adminHeaders = {apikey: adminKey, Authorization: 'Bearer ' + adminKey};

Deno.serve(async (req) => {
  const origin = req.headers.get('origin');
  const allowed = !origin || origins.has(origin);
  const headers: Record<string, string> = {
    ...baseHeaders,
    ...(origin && allowed ? {'Access-Control-Allow-Origin': origin} : {}),
  };
  const reply = (status: number, body: unknown) =>
    new Response(JSON.stringify(body), {status, headers});
  if (!allowed) return reply(403, {code:'origin'});
  if (req.method === 'OPTIONS') return new Response(null, {status: 204, headers});
  if (req.method !== 'POST') return reply(405, {code:'method'});
  const input = await req.json().catch(() => ({}));
  const name = input?.username;
  const password = input?.password;
  if (typeof name !== 'string' || !/^[a-z0-9_]{3,24}$/.test(name) ||
      typeof password !== 'string' || password.length === 0 || password.length > 1024) {
    return reply(400, {code:'invalid'});
  }
  try {
    const profile = await fetch(url + '/rest/v1/defter_profilleri?select=sahip&kullanici_adi=eq.' + name,
      {headers:adminHeaders});
    if (!profile.ok) return reply(503, {code:'unavailable'});
    const [owner] = await profile.json();
    let email = 'unknown-account@defter.invalid';
    if (owner) {
      const user = await fetch(url + '/auth/v1/admin/users/' + encodeURIComponent(owner.sahip), {headers:adminHeaders});
      if (!user.ok) return reply(503, {code:'unavailable'});
      email = (await user.json()).email;
    }
    const login = await fetch(url + '/auth/v1/token?grant_type=password', {
      method:'POST', headers:{apikey:anonKey, 'Content-Type':'application/json'},
      body:JSON.stringify({email,password}),
    });
    if (login.status === 429) return reply(429, {code:'rate_limit'});
    if (login.status >= 500) return reply(503, {code:'unavailable'});
    if (!login.ok || !owner) return reply(401, {code:'invalid'});
    const session = await login.json();
    if (session.user?.id !== owner.sahip) return reply(401, {code:'invalid'});
    return reply(200, {access_token:session.access_token, refresh_token:session.refresh_token});
  } catch {
    return reply(503, {code:'unavailable'});
  }
});
