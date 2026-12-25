# Dashboard v2 — Theme + Login Reference (for humans and AI)

Source file: `website/public/dashboard-v2.html` (single file, no build step).
Local URL: http://127.0.0.1:8788/dashboard-v2
The live dashboard served by the Worker is `infra/worker/public/index.html` and it is NOT changed.
This file is part of the public repository; local working copies live at `website/`.

---

## 1. How theming works (short)

- The `<html>` element carries two attributes: `data-mode` (`dark` | `light`) and `data-accent` (`royal` | `teal` | `amber` | `rose` | `violet`).
- All colours are CSS variables on `html[data-mode="dark"]` and `html[data-mode="light"]`.
- Accent variables are on `html[data-accent="..."]`; light mode overrides `--acc` and `--acc-solid`.
- Saved choices are in `localStorage`:
  - `lm_theme` = `dark` | `light` | `system`
  - `lm_accent` = `royal` | `teal` | `amber` | `rose` | `violet`
- `system` resolves to the OS colour scheme and updates when the OS changes.
- Default is `dark` + `royal`.

### 1.1 Anti-flash script (must stay in `<head>` before the stylesheet)

```html
<script>
(function(){
  try{
    var pref = localStorage.getItem('lm_theme') || 'dark';
    pref = pref.replace(/^"|"$/g,'');
    var mode = pref === 'system' ? (window.matchMedia('(prefers-color-scheme: dark)').matches ? 'dark' : 'light') : pref;
    var acc = (localStorage.getItem('lm_accent') || 'royal').replace(/^"|"$/g,'');
    document.documentElement.dataset.mode = mode;
    document.documentElement.dataset.accent = acc;
  }catch(e){}
})();
</script>
```

### 1.2 DARK theme CSS (copy as-is)

```css
html[data-mode="dark"]{
  color-scheme:dark;
  --bg:#060911;
  --surface:rgba(255,255,255,.038);
  --surface-solid:#0c1220;
  --surface-2:rgba(255,255,255,.055);
  --surface-3:rgba(255,255,255,.085);
  --border:rgba(255,255,255,.085);
  --border-strong:rgba(255,255,255,.17);
  --text:#f2f5fb;
  --text-2:#c3ccdc;
  --muted:#8b97ad;
  --faint:#66738a;
  --pass:#34d399; --pass-bg:rgba(52,211,153,.12); --pass-border:rgba(52,211,153,.32);
  --fail:#fb7185; --fail-bg:rgba(251,113,133,.12); --fail-border:rgba(251,113,133,.34);
  --warn:#fbbf24; --warn-bg:rgba(251,191,36,.12); --warn-border:rgba(251,191,36,.32);
  --shadow-sm:0 1px 0 rgba(255,255,255,.04) inset,0 10px 24px -16px rgba(0,0,0,.8);
  --shadow-md:0 18px 40px -22px rgba(0,0,0,.85);
  --shadow-lg:0 32px 70px -30px rgba(0,0,0,.9);
  --topbar-bg:rgba(6,9,17,.72);
  --scrim:rgba(2,4,9,.66);
  --input-bg:rgba(255,255,255,.045);
}
```

### 1.3 LIGHT theme CSS (copy as-is)

```css
html[data-mode="light"]{
  color-scheme:light;
  --bg:#f4f6fb;
  --surface:#ffffff;
  --surface-solid:#ffffff;
  --surface-2:#f7f9fc;
  --surface-3:#eef2f8;
  --border:#e3e8f1;
  --border-strong:#cfd7e6;
  --text:#0e1729;
  --text-2:#3b475c;
  --muted:#64708a;
  --faint:#939db3;
  --pass:#059669; --pass-bg:#e7f8f1; --pass-border:#b5e6d3;
  --fail:#dc2626; --fail-bg:#fdecec; --fail-border:#f3c1c1;
  --warn:#b45309; --warn-bg:#fdf3e2; --warn-border:#f0d6a8;
  --shadow-sm:0 1px 2px rgba(15,23,42,.05),0 10px 26px -18px rgba(15,23,42,.18);
  --shadow-md:0 18px 40px -24px rgba(15,23,42,.28);
  --shadow-lg:0 30px 70px -30px rgba(15,23,42,.35);
  --topbar-bg:rgba(244,246,251,.8);
  --scrim:rgba(15,23,42,.42);
  --input-bg:#ffffff;
}
```

### 1.4 Accent colours + derived variables

```css
html[data-accent="royal"]{--acc-rgb:59,130,246;--acc-solid:#3b82f6;--acc-grad:linear-gradient(135deg,#3b82f6,#6366f1);--acc:#7db2ff;}
html[data-mode="light"][data-accent="royal"]{--acc:#2563eb;--acc-solid:#2563eb;}
html[data-accent="teal"]{--acc-rgb:20,184,166;--acc-solid:#14b8a6;--acc-grad:linear-gradient(135deg,#14b8a6,#0ea5e9);--acc:#5eead4;}
html[data-mode="light"][data-accent="teal"]{--acc:#0f766e;--acc-solid:#0d9488;}
html[data-accent="amber"]{--acc-rgb:245,158,11;--acc-solid:#f59e0b;--acc-grad:linear-gradient(135deg,#f59e0b,#f97316);--acc:#fcd34d;}
html[data-mode="light"][data-accent="amber"]{--acc:#b45309;--acc-solid:#d97706;}
html[data-accent="rose"]{--acc-rgb:244,63,94;--acc-solid:#f43f5e;--acc-grad:linear-gradient(135deg,#f43f5e,#ec4899);--acc:#fda4af;}
html[data-mode="light"][data-accent="rose"]{--acc:#be123c;--acc-solid:#e11d48;}
html[data-accent="violet"]{--acc-rgb:139,92,246;--acc-solid:#8b5cf6;--acc-grad:linear-gradient(135deg,#8b5cf6,#d946ef);--acc:#c4b5fd;}
html[data-mode="light"][data-accent="violet"]{--acc:#6d28d9;--acc-solid:#7c3aed;}

:root{
  --acc-soft:rgba(var(--acc-rgb),.13);
  --acc-border:rgba(var(--acc-rgb),.38);
  --acc-glow:rgba(var(--acc-rgb),.28);
}
```

### 1.5 Theme switcher JavaScript

```js
function lsGet(k,d){ try{ var v=localStorage.getItem(k); return v==null?d:v.replace(/^"|"$/g,''); }catch(e){ return d; } }
function lsSet(k,v){ try{ localStorage.setItem(k,v); }catch(e){} }

function resolveMode(pref){
  return pref==='system'
    ? (window.matchMedia('(prefers-color-scheme: dark)').matches ? 'dark' : 'light')
    : pref;
}
function applyAppearance(){
  var pref = lsGet('lm_theme','dark');
  var acc = lsGet('lm_accent','royal');
  document.documentElement.dataset.mode = resolveMode(pref);
  document.documentElement.dataset.accent = acc;
  document.querySelectorAll('#theme-seg [data-theme-pref]').forEach(function(b){
    b.classList.toggle('active', b.dataset.themePref===pref);
  });
  document.querySelectorAll('#swatches [data-accent-pick]').forEach(function(b){
    b.classList.toggle('active', b.dataset.accentPick===acc);
  });
}
function setThemePref(p){ lsSet('lm_theme', p); applyAppearance(); }
function setAccentPick(a){ lsSet('lm_accent', a); applyAppearance(); }

// React to OS dark/light change while pref = system
if(window.matchMedia){
  var mq = window.matchMedia('(prefers-color-scheme: dark)');
  var onMq = function(){ if(lsGet('lm_theme','dark')==='system') applyAppearance(); };
  if(mq.addEventListener) mq.addEventListener('change', onMq);
  else if(mq.addListener) mq.addListener(onMq);
}
```

Theme chooser markup lives in `<div class="popover" id="pop-appearance">`:

```html
<button type="button" data-theme-pref="dark">Midnight</button>
<button type="button" data-theme-pref="light">Pearl</button>
<button type="button" data-theme-pref="system">System</button>

<button class="swatch" data-accent-pick="royal"  style="--sw:linear-gradient(135deg,#3b82f6,#6366f1)"></button>
<button class="swatch" data-accent-pick="teal"   style="--sw:linear-gradient(135deg,#14b8a6,#0ea5e9)"></button>
<button class="swatch" data-accent-pick="amber"  style="--sw:linear-gradient(135deg,#f59e0b,#f97316)"></button>
<button class="swatch" data-accent-pick="rose"   style="--sw:linear-gradient(135deg,#f43f5e,#ec4899)"></button>
<button class="swatch" data-accent-pick="violet" style="--sw:linear-gradient(135deg,#8b5cf6,#d946ef)"></button>
```

Click handling is one delegated listener on `document`:

```js
document.addEventListener('click', function(e){
  var th = e.target.closest('[data-theme-pref]');
  if(th){ setThemePref(th.dataset.themePref); return; }
  var ac = e.target.closest('[data-accent-pick]');
  if(ac){ setAccentPick(ac.dataset.accentPick); return; }
});
```

---

## 2. Login / auth

Backend: same origin Cloudflare Worker.
- `POST /api/auth/login` body `{ "email": "...", "password": "..." }` -> `{ access_token, token_type, user }`, or `401 { detail: "Invalid credentials" }`
- `POST /api/auth/register` body `{ full_name, official_email, employee_id, password, state, district, role: "INSPECTOR" }` -> same shape; `409` if email exists.
- No auth header is required by the Worker API. The token is stored for future use only.
- `user` fields used by UI: `full_name`, `role` (`CONTROLLER` | `INSPECTOR`), `email`, `id`.

`localStorage` keys:
- `lm_user` = user JSON (presence means "signed in")
- `lm_token` = access token string

### 2.1 Helper

```js
function api(path, opts){
  return fetch(path, opts).then(function(r){
    if(!r.ok) return r.text().then(function(t){ throw new Error('HTTP '+r.status+(t?' — '+t.slice(0,120):'')); });
    return r.json();
  });
}
```

### 2.2 Login screen HTML (structure and ids)

```html
<div class="auth" id="auth">
  <div class="auth-card">
    <div class="auth-brand">... brand panel ...</div>
    <div class="auth-form">
      <div class="seg af-seg">
        <button type="button" id="tab-login" class="active" data-auth-tab="login">Sign in</button>
        <button type="button" id="tab-register" data-auth-tab="register">Register inspector</button>
      </div>

      <form id="form-login" autocomplete="on">
        <input class="input" id="login-email" type="email" value="admin@gmail.com" autocomplete="username" required>
        <input class="input" id="login-password" type="password" value="admin1234" autocomplete="current-password" required>
        <div id="login-error" class="auth-error hidden"></div>
        <button class="btn btn-primary" type="submit" id="btn-login">Sign in to control room</button>
        <button class="btn" type="button" id="btn-demo">Quick demo access</button>
      </form>

      <form id="form-register" class="hidden">
        <input class="input" id="reg-name" required>
        <input class="input" id="reg-email" type="email" required>
        <input class="input" id="reg-empid" required>
        <input class="input" id="reg-password" type="password" required>
        <input class="input" id="reg-state">
        <input class="input" id="reg-district">
        <div id="reg-error" class="auth-error hidden"></div>
        <button class="btn btn-primary" type="submit" id="btn-register">Create inspector account</button>
      </form>
    </div>
  </div>
</div>
```

### 2.3 Auth JavaScript (verbatim behaviour)

```js
function showAuth(){
  document.getElementById('auth').classList.remove('hidden');
  document.getElementById('app').classList.add('hidden');
}
function renderUser(){
  var u = S.user || {};
  var name = u.full_name || 'Officer';
  var initials = name.split(/\s+/).map(function(w){ return w[0]; }).slice(0,2).join('').toUpperCase() || 'O';
  document.getElementById('user-avatar').textContent = initials;
  document.getElementById('user-name').textContent = name;
  document.getElementById('user-role').textContent = u.role || 'OFFICER';
}
function enterApp(){
  document.getElementById('auth').classList.add('hidden');
  document.getElementById('app').classList.remove('hidden');
  renderUser();
  navigate(S.view || 'overview');
  loadCore();
  connectWS();
}
function saveSession(d){
  S.user = d.user || d;
  localStorage.setItem('lm_user', JSON.stringify(S.user));
  if(d.access_token) localStorage.setItem('lm_token', d.access_token);
  enterApp();
}
function logout(){
  localStorage.removeItem('lm_user');
  localStorage.removeItem('lm_token');
  if(S.ws){ try{ S.ws.close(); }catch(e){} S.ws = null; }
  S.user = null; S.audits = []; S.tasks = []; S.stats = null;
  closePopovers();
  document.body.classList.remove('nav-open');
  showAuth();
}
function switchAuthTab(tab){
  var login = tab === 'login';
  document.getElementById('form-login').classList.toggle('hidden', !login);
  document.getElementById('form-register').classList.toggle('hidden', login);
  document.getElementById('tab-login').classList.toggle('active', login);
  document.getElementById('tab-register').classList.toggle('active', !login);
}
async function doLogin(ev){
  if(ev) ev.preventDefault();
  var btn = document.getElementById('btn-login'), err = document.getElementById('login-error');
  err.classList.add('hidden');
  var email = document.getElementById('login-email').value.trim();
  var password = document.getElementById('login-password').value;
  btn.disabled = true;
  btn.innerHTML = '<i class="fa-solid fa-circle-notch fa-spin"></i> Signing in…';
  try{
    var data = await api('/api/auth/login', {
      method:'POST', headers:{'Content-Type':'application/json'},
      body: JSON.stringify({ email: email, password: password })
    });
    saveSession(data);
  }catch(e){
    err.textContent = (e.message === 'Invalid credentials' || /HTTP 401/.test(e.message))
      ? 'Invalid email or password. Check the details and try again.'
      : ('Sign in failed: ' + e.message);
    err.classList.remove('hidden');
  }finally{
    btn.disabled = false;
    btn.innerHTML = '<i class="fa-solid fa-arrow-right-to-bracket"></i> Sign in to control room';
  }
}
async function doRegister(ev){
  if(ev) ev.preventDefault();
  var btn = document.getElementById('btn-register'), err = document.getElementById('reg-error');
  err.classList.add('hidden');
  var payload = {
    full_name: document.getElementById('reg-name').value.trim(),
    official_email: document.getElementById('reg-email').value.trim(),
    employee_id: document.getElementById('reg-empid').value.trim(),
    password: document.getElementById('reg-password').value,
    state: document.getElementById('reg-state').value.trim(),
    district: document.getElementById('reg-district').value.trim(),
    role: 'INSPECTOR'
  };
  btn.disabled = true;
  btn.innerHTML = '<i class="fa-solid fa-circle-notch fa-spin"></i> Creating account…';
  try{
    var data = await api('/api/auth/register', {
      method:'POST', headers:{'Content-Type':'application/json'},
      body: JSON.stringify(payload)
    });
    saveSession(data);
  }catch(e){
    err.textContent = /409/.test(e.message)
      ? 'This email is already registered. Try signing in.'
      : ('Registration failed: ' + e.message);
    err.classList.remove('hidden');
  }finally{
    btn.disabled = false;
    btn.innerHTML = '<i class="fa-solid fa-user-plus"></i> Create inspector account';
  }
}
// Demo bypass: skips the API. Use only for demos.
function demoLogin(){
  saveSession({ user:{ id:'ctrl-admin-001', email:'admin@gmail.com', full_name:'Controller General of Legal Metrology', role:'CONTROLLER' } });
}

// Wiring
document.getElementById('form-login').addEventListener('submit', doLogin);
document.getElementById('form-register').addEventListener('submit', doRegister);
document.getElementById('btn-demo').addEventListener('click', demoLogin);
document.getElementById('btn-logout').addEventListener('click', logout);
document.addEventListener('click', function(e){
  var at = e.target.closest('[data-auth-tab]');
  if(at){ switchAuthTab(at.dataset.authTab); return; }
});

// Startup: restore session from localStorage
S.user = JSON.parse(localStorage.getItem('lm_user') || 'null');
if(S.user && S.user.role){ enterApp(); } else { showAuth(); }
```

### 2.4 Local test accounts (local KV copy only)

| Role | Email | Password |
|---|---|---|
| Controller | `admin@gmail.com` | `admin1234` |
| Inspector | `inspector.sharma@gov.in` | `admin1234` |

These are demo accounts already public in the app. Never add real credentials here.

---

## 3. PROMPT FOR AI (copy-paste into your AI)

```text
You are working on the PakkaCheck / Legal Metrology Control Room website.

FILES
- Edit ONLY: website/public/dashboard-v2.html (single-file dashboard: HTML + CSS + JS, no build step).
- Local dev server: run "cd website && npx --yes wrangler@3 dev --ip 127.0.0.1 --port 8788" then open http://127.0.0.1:8788/dashboard-v2
- Do NOT edit repo/ (that is the public GitHub repo copy). Do NOT push, deploy, or copy files into repo/ unless I ask.
- Do NOT edit website/public/index.html (old dashboard, kept as reference).
- Backend API runs on the same origin (Cloudflare Worker + KV); local dev uses a local KV copy.

THEME SYSTEM (already built — reuse it, do not invent new colour systems)
- html has data-mode="dark|light" and data-accent="royal|teal|amber|rose|violet".
- All colours are CSS variables in :root, html[data-mode="dark"], html[data-mode="light"], html[data-accent="..."].
  Main tokens: --bg --surface --surface-solid --surface-2 --surface-3 --border --border-strong --text --text-2 --muted --faint
  Semantic: --pass --pass-bg --pass-border --fail --fail-bg --fail-border --warn --warn-bg --warn-border
  Shadow/overlay: --shadow-sm --shadow-md --shadow-lg --topbar-bg --scrim --input-bg
  Accent: --acc (text/icon accent), --acc-solid, --acc-grad (button/gradient), --acc-rgb (for rgba()), --acc-soft, --acc-border, --acc-glow
- NEVER hardcode hex colours in components. Use var(--...). If you need a new colour, add a token to BOTH dark and light blocks.
- Theme preference is saved in localStorage: lm_theme = dark|light|system, lm_accent = royal|teal|amber|rose|violet.
- JS functions: applyAppearance(), setThemePref(p), setAccentPick(a). An anti-flash script in <head> sets the attributes before paint. Keep it.
- The appearance popover (#pop-appearance) has [data-theme-pref] buttons and [data-accent-pick] swatches. Click handling is delegated on document.
- "system" theme follows prefers-color-scheme and listens for changes.

LOGIN / AUTH (already built — keep the same IDs, storage keys and flow)
- Login screen: #auth (overlay), forms #form-login, #form-register, tabs #tab-login/#tab-register with data-auth-tab.
- Fields: #login-email #login-password #login-error #btn-login #btn-demo; register: #reg-name #reg-email #reg-empid #reg-password #reg-state #reg-district #reg-error #btn-register.
- API: POST /api/auth/login {email,password} -> {access_token, token_type, user}; 401 = invalid credentials.
       POST /api/auth/register {full_name,official_email,employee_id,password,state,district,role:"INSPECTOR"} -> same shape; 409 = email exists.
- user has: id, full_name, email, role ("CONTROLLER" or "INSPECTOR"), employee_id, jurisdiction, status.
- Session: localStorage lm_user (JSON of user) and lm_token. Presence of lm_user = signed in. Restore on load, else show #auth.
- Functions to reuse: api(path, opts), saveSession(data), enterApp(), showAuth(), logout(), doLogin(ev), doRegister(ev), demoLogin(), renderUser().
- App shell is #app. Logout is #btn-logout. Demo bypass #btn-demo is for demos only.
- Auth errors show inline in #login-error / #reg-error; do not use alert().

DESIGN RULES
- Keep it premium and calm: Inter font, mono for numbers/IDs, 12-13.5px body text, subtle borders, rounded corners from the radius tokens, soft shadows.
- Dark mode is the default accent look; every new element must work in BOTH dark and light, in all 5 accents, on desktop (>=1024px), tablet and mobile (390px).
- Touch targets >= 44px; inputs min-height 46px; no horizontal overflow at 390px; modals are bottom sheets on phones.
- Use existing classes: .card, .btn, .btn-primary, .btn-sm, .btn-icon, .chip (pass/fail/warn/acc/plain), .field, .input, .seg, .popover, .modal, .modal-sheet, .record, .empty, etc.
- Animations: short (150-250ms), respect prefers-reduced-motion, never hide values if a tab is hidden (finish state must be set directly).
- Escape all dynamic data with esc() before putting it in innerHTML; use data-* attributes + delegated clicks instead of inline onclick with raw values.

LOCAL TEST LOGINS (local KV copy): admin@gmail.com / admin1234 (CONTROLLER), inspector.sharma@gov.in / admin1234 (INSPECTOR).
When done: check JS syntax with node --check on the extracted script, reload the preview, and report what you changed.
```

---

## 4. Quick file map of `dashboard-v2.html`

| What | Where |
|---|---|
| Anti-flash theme script | `<head>`, first `<script>` |
| Design tokens + dark/light + acc CSS | `<style>` top (`/* TOKENS */` … accents) |
| Theme chooser popover | `<div class="popover" id="pop-appearance">` |
| Login overlay | `<div class="auth" id="auth">` |
| App shell (sidebar, topbar, views) | `<div class="app" id="app">` |
| Theme + auth JS | script block: `/* APPEARANCE */`, `/* AUTH */` |
| Event wiring + startup | end of the main `<script>` (`/* EVENTS */`, `/* START */`) |
