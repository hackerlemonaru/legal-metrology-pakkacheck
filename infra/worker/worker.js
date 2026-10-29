// Legal Metrology Control Room — self-contained Worker backend
// Data: Workers KV (binding DB) • Auth: PBKDF2 in KV • Files: Supabase storage (public bucket)
// No external backend dependency. Replaces dead Modal/VPS chain (2026-10).

const J = (o, s = 200, h = {}) =>
  new Response(JSON.stringify(o), {
    status: s,
    headers: { "content-type": "application/json", "access-control-allow-origin": "*", "cache-control": "no-store", ...h },
  });

const CORS = {
  "access-control-allow-origin": "*",
  "access-control-allow-methods": "GET,POST,PUT,DELETE,OPTIONS",
  "access-control-allow-headers": "content-type,authorization,apikey",
};

async function kvGet(env, key, fallback) {
  const v = await env.DB.get(key, "json");
  return v === null || v === undefined ? fallback : v;
}
const kvPut = (env, key, val) => env.DB.put(key, JSON.stringify(val));

// ---------- password hashing (PBKDF2-SHA256) ----------
const hex = (buf) => [...new Uint8Array(buf)].map((b) => b.toString(16).padStart(2, "0")).join("");
async function hashPassword(password, saltHex) {
  const salt = saltHex
    ? Uint8Array.from(saltHex.match(/.{2}/g).map((x) => parseInt(x, 16)))
    : crypto.getRandomValues(new Uint8Array(16));
  const keyMaterial = await crypto.subtle.importKey("raw", new TextEncoder().encode(password), "PBKDF2", false, ["deriveBits"]);
  const bits = await crypto.subtle.deriveBits({ name: "PBKDF2", salt, iterations: 100000, hash: "SHA-256" }, keyMaterial, 256);
  return { salt: hex(salt.buffer ? salt.buffer : salt), hash: hex(bits) };
}
async function verifyPassword(password, saltHex, hashHex) {
  const { hash } = await hashPassword(password, saltHex);
  return hash === hashHex;
}
const token = () => hex(crypto.getRandomValues(new Uint8Array(24)).buffer);

const publicUser = (u) => ({
  id: u.id, full_name: u.full_name, email: u.email, role: u.role,
  employee_id: u.employee_id, jurisdiction: u.jurisdiction, status: u.status,
});

function fmtINR(n) {
  return "₹" + Number(n || 0).toLocaleString("en-IN");
}

async function computeStats(env) {
  const audits = await kvGet(env, "audits", []);
  const users = await kvGet(env, "users", []);
  const compliant = audits.filter((a) => a.overall_verdict === "COMPLIANT").length;
  const non = audits.filter((a) => a.overall_verdict && a.overall_verdict !== "COMPLIANT").length;
  let compounding = 0;
  for (const a of audits) compounding += Number(a.indicative_compounding_inr || 0);
  return {
    total_audits: audits.length,
    compliant_count: compliant,
    non_compliant_count: non,
    compliance_rate_pct: audits.length ? Math.round((compliant / audits.length) * 100) : 100,
    active_inspectors: users.filter((u) => u.role === "INSPECTOR" && u.status === "ACTIVE").length,
    indicative_compounding_inr: fmtINR(compounding),
    last_refreshed: new Date().toISOString().replace("T", " ").slice(0, 19) + " UTC",
  };
}

export default {
  async fetch(request, env) {
    const url = new URL(request.url);
    const p = url.pathname;
    const method = request.method;

    if (method === "OPTIONS") return new Response(null, { status: 204, headers: CORS });

    // ---------- realtime websocket (status endpoint; events arrive via polling) ----------
    if (p === "/ws/control-room") {
      if (request.headers.get("Upgrade") !== "websocket") return new Response("expected websocket", { status: 426 });
      const pair = new WebSocketPair();
      const [client, server] = Object.values(pair);
      server.accept();
      server.send(JSON.stringify({ event: "CONNECTED", ts: Date.now() }));
      server.addEventListener("message", (m) => {
        try { if (m.data === "ping") server.send("pong"); } catch (e) {}
      });
      return new Response(null, { status: 101, webSocket: client });
    }

    if (p === "/health" || p === "/ready" || p === "/api/health")
      return J({ status: "ok", backend: "cloudflare-worker-kv", ts: new Date().toISOString() });

    if (p.startsWith("/api/")) {
      try {
        // ---------- auth ----------
        if (p === "/api/auth/login" && method === "POST") {
          const { email, password } = await request.json();
          const users = await kvGet(env, "users", []);
          const u = users.find((x) => x.email.toLowerCase() === String(email || "").toLowerCase());
          if (!u || !(await verifyPassword(password || "", u.salt, u.pass_hash)))
            return J({ detail: "Invalid credentials" }, 401);
          return J({ access_token: token(), token_type: "bearer", user: publicUser(u) });
        }
        if (p === "/api/auth/register" && method === "POST") {
          const b = await request.json();
          const users = await kvGet(env, "users", []);
          if (users.find((x) => x.email.toLowerCase() === String(b.official_email || "").toLowerCase()))
            return J({ detail: "Email already registered" }, 409);
          const { salt, hash } = await hashPassword(b.password || token());
          const u = {
            id: crypto.randomUUID(), full_name: b.full_name || "Inspector",
            email: b.official_email, role: b.role || "INSPECTOR",
            employee_id: b.employee_id || "LM-NEW", status: "ACTIVE",
            jurisdiction: [b.district, b.state].filter(Boolean).join(", ") || "Delhi",
            salt, pass_hash: hash, created_at: new Date().toISOString(),
          };
          users.push(u);
          await kvPut(env, "users", users);
          return J({ access_token: token(), token_type: "bearer", user: publicUser(u) });
        }

        // ---------- dashboard ----------
        if (p === "/api/dashboard/stats") return J(await computeStats(env));

        if (p === "/api/audits" && method === "GET") {
          const audits = await kvGet(env, "audits", []);
          return J({ audits: audits.slice().reverse() });
        }
        if (p === "/api/audits" && method === "POST") {
          // mobile-app sync: store the sealed audit as-is
          const b = await request.json();
          const audits = await kvGet(env, "audits", []);
          const rec = {
            id: b.id || crypto.randomUUID(),
            audit_number: b.audit_number || "AUD-" + new Date().getFullYear() + "-" + Math.floor(100000 + Math.random() * 899999),
            created_at: b.created_at || new Date().toISOString(),
            created_from: b.created_from || "FIELD_INSPECTION",
            ...b,
          };
          const i = audits.findIndex((a) => a.id === rec.id || a.audit_number === rec.audit_number);
          if (i >= 0) audits[i] = rec; else audits.push(rec);
          await kvPut(env, "audits", audits);
          return J({ ok: true, id: rec.id, audit_number: rec.audit_number }, 201);
        }

        // ---------- tasks ----------
        if (p === "/api/tasks" && method === "GET") return J({ tasks: await kvGet(env, "tasks", []) });
        if (p === "/api/tasks" && method === "POST") {
          const b = await request.json();
          const tasks = await kvGet(env, "tasks", []);
          const t = {
            id: crypto.randomUUID(),
            task_number: "TASK-" + new Date().getFullYear() + "-DEL-" + String(tasks.length + 1).padStart(3, "0"),
            status: "ASSIGNED", created_at: new Date().toISOString(), ...b,
          };
          tasks.push(t);
          await kvPut(env, "tasks", tasks);
          return J(t, 201);
        }
        const mTask = p.match(/^\/api\/tasks\/([A-Za-z0-9-]+)$/);
        if (mTask && method === "PUT") {
          const b = await request.json();
          const tasks = await kvGet(env, "tasks", []);
          const t = tasks.find((x) => x.id === mTask[1] || x.task_number === mTask[1]);
          if (!t) return J({ detail: "task not found" }, 404);
          Object.assign(t, b, { updated_at: new Date().toISOString() });
          await kvPut(env, "tasks", tasks);
          return J(t);
        }

        // ---------- notifications ----------
        if (p === "/api/notifications") {
          const n = await kvGet(env, "notifications", []);
          return J({ unread_count: n.filter((x) => !x.is_read).length, notifications: n.slice().reverse().slice(0, 50) });
        }

        // ---------- e-commerce image/price audit (Rule 18(2) arithmetic check) ----------
        if (p === "/api/image-audit" && method === "POST") {
          const b = await request.json();
          const listing = parseFloat(b.listing_price || 0);
          const mrp = parseFloat(b.pack_mrp || 0);
          const violation = listing > mrp && mrp > 0;
          const auditNumber = "ECOM-" + new Date().getFullYear() + "-" + Math.floor(10000 + Math.random() * 89999);
          const audits = await kvGet(env, "audits", []);
          audits.push({
            id: crypto.randomUUID(), audit_number: auditNumber,
            product_name: b.seller ? "E-commerce listing — " + b.seller : "E-commerce listing",
            gtin: "-", created_from: "E-COMMERCE",
            inspector_name: "Controller (URL audit)",
            overall_verdict: violation ? "NON_COMPLIANT" : "COMPLIANT",
            indicative_compounding_band: violation ? "₹2,000–₹5,000" : "₹0",
            indicative_compounding_inr: violation ? 2000 : 0,
            source_url: b.url || "", listing_price: listing, pack_mrp: mrp,
            check_results: [{
              check_name: "Selling price vs declared MRP",
              rule_reference: "Rule 18(2), LM(PC) Rules 2011",
              status: violation ? "FAIL" : "PASS",
              observed_value: "listing ₹" + listing.toFixed(2) + " vs MRP ₹" + mrp.toFixed(2),
            }],
            created_at: new Date().toISOString(),
          });
          await kvPut(env, "audits", audits);
          return J({
            audit_number: auditNumber, is_price_violation: violation,
            listing_price: listing, pack_mrp: mrp,
            excess_inr: Math.max(0, listing - mrp),
          });
        }

        // ---------- repeat offenders (grouped from audits) ----------
        if (p === "/api/repeat-offenders") {
          const audits = await kvGet(env, "audits", []);
          const by = {};
          for (const a of audits) {
            const k = a.manufacturer_name || a.seller || a.product_name || "Unknown entity";
            by[k] = by[k] || { entity_name: k, total_audits: 0, violations: 0, compliant: 0 };
            by[k].total_audits++;
            if (a.overall_verdict === "COMPLIANT") by[k].compliant++; else if (a.overall_verdict) by[k].violations++;
          }
          const dossiers = Object.values(by).map((d) => ({
            ...d, risk_level: d.violations >= 2 ? "REPEAT OFFENDER" : d.violations === 1 ? "WATCHLIST" : "CLEAN",
          }));
          return J({ dossiers });
        }

        // ---------- statutory configuration ----------
        if (p === "/api/law/config") return J(await kvGet(env, "law_config", { laws_version: "v7", rule7_table1_rows: [], first_schedule_mpe_rows: [] }));

        // ---------- users ----------
        if (p === "/api/users") {
          const users = await kvGet(env, "users", []);
          return J({ users: users.map(publicUser) });
        }

        return J({ detail: "not found" }, 404);
      } catch (e) {
        return J({ detail: "server error", error: String(e) }, 500);
      }
    }

    // ---------- static frontend ----------
    const assetResp = await env.ASSETS.fetch(request);
    const headers = new Headers(assetResp.headers);
    if ((headers.get("content-type") || "").includes("text/html")) headers.set("cache-control", "no-store");
    return new Response(assetResp.body, { status: assetResp.status, headers });
  },

  async scheduled(event, env) {
    // keep the HF demo space warm
    try { await fetch("https://crazylemonade-legal-mythology.hf.space", { method: "GET" }); } catch (e) {}
  },
};
